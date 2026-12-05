require 'features';
require 'notifications';
require 'settings';
require 'ui/theme';
require 'ui/widgets';
require 'utils/interval';
require 'utils/log';
require 'utils/mod_native';

local feature = NewFeature("weather", "Weather");

feature.group = "Weather";

feature.description = {
    "Changes the weather to the one you pick.",
    "The game changes it again later: 'Freeze weather' keeps it.",
    "",
    "It needs the native library of the mod (RED4ext)."
};

feature.needsEnabling = false;

---What the weather states of the base game are called in the menu, by the engine's name. The list itself comes
---from the game: a state which is not here gets a label made from its name (see MakeLabel).
---@type table<string, string>
local labels = {
    ["24h_weather_sunny"] = "Sunny",
    ["24h_weather_light_clouds"] = "Light clouds",
    ["24h_weather_cloudy"] = "Cloudy",
    ["24h_weather_heavy_clouds"] = "Heavy clouds",
    ["24h_weather_fog"] = "Fog",
    ["24h_weather_rain"] = "Rain",
    ["24h_weather_toxic_rain"] = "Toxic rain",
    ["24h_weather_pollution"] = "Pollution",
    ["24h_weather_sandstorm"] = "Sandstorm"
};

local minTransition = 0;
local maxTransition = 60;

---@class WeatherChoice
---@field index integer The state's number in the engine's list
---@field name CName
---@field label string

---The weather states of the loaded world: empty until they are read
---@type WeatherChoice[]
local choices = {};

---True until the states are asked for in this session
local isFirstRead = true;

---A list which could not be read is asked for again, and written to the log once per session
local isRetryNeeded = NewInterval(1);
local isFailureLogged = false;

---@return integer seconds How long the weather takes to change
local function GetTransition()
    return math.max(minTransition, math.min(maxTransition, math.floor(GetSettingFloat("weather.transition", 5))));
end

---Makes a label from the engine's name of a weather state: "24h_weather_light_clouds" becomes "Light clouds",
---and "q302_light_rain", a state made for a quest, becomes "Light rain (q302)"
---@param name string
---@return string label
local function MakeLabel(name)
    local text = string.gsub(name, "^24h_weather_", "");
    local quest, rest = string.match(text, "^(q%d+)_(.+)$");

    text = string.gsub(rest or text, "_", " ");
    text = string.upper(string.sub(text, 1, 1)) .. string.sub(text, 2);

    return quest and string.format("%s (%s)", text, quest) or text;
end

---@return WeatherChoice[] choices
local function ReadChoices()
    local read = {};

    ---@type table<string, boolean>
    local taken = {};

    for _, state in ipairs(GetWeatherStates()) do
        local name = state.name.value;
        local label = nil;

        if type(name) == "string" and name ~= "" then
            label = labels[name] or MakeLabel(name);
        end

        -- Two buttons can't share a label
        if not label or taken[label] then
            label = string.format("Weather %d", state.index + 1);
        end

        taken[label] = true;
        read[#read + 1] = { index = state.index, name = state.name, label = label };
    end

    LogDebug(feature.id, "%d weather states", #read);

    return read;
end

---@param choice WeatherChoice
local function Pick(choice)
    local transition = GetTransition();
    local index = SetWeather(choice.name, transition);

    LogDebug(feature.id, "%s in %d s: %s", choice.label, transition, tostring(index));

    if index then
        ShowNotification(CreateNotification(feature.name, string.format("Changing to %s.", string.lower(choice.label))));
    else
        ShowNotification(CreateNotification(feature.name, "The game did not change the weather.", "error"));
    end
end

-- Another world may have other weather states
feature.onSessionStart = function ()
    choices = {};
    isFirstRead = true;
    isFailureLogged = false;
end

feature.onDraw = function ()
    if not IsWeatherSettable() then
        DrawWrappedText(Theme.warning, GetModNativeAdvice("what sets the weather"));

        return;
    end

    if #choices == 0 and (isFirstRead or isRetryNeeded()) then
        isFirstRead = false;
        choices = ReadChoices();

        if #choices == 0 and not isFailureLogged then
            isFailureLogged = true;
            spdlog.error(string.format("[MenuMod] %s: the weather states were not read.", feature.id));
        end
    end

    if #choices == 0 then
        DrawWrappedText(Theme.warning, GetModNativeAdvice("the weather states"));

        return;
    end

    local current = GetWeather();

    for index, choice in ipairs(choices) do
        if DrawRowRadioButton(index == 1, choice.label, choice.index == current) and choice.index ~= current then
            Pick(choice);
        end
    end

    local transition, isChanged = ImGui.SliderInt("Transition", GetTransition(), minTransition, maxTransition, "%d s");

    if isChanged then
        SetSetting("weather.transition", transition);
    end
end

RegisterFeature("World", feature);
