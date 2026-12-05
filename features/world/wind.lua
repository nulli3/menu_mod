require 'features';
require 'settings';
require 'utils/mod_native';
require 'utils/native_setting';

local feature = NewFeature("wind", "Wind");

feature.group = "Custom weather";

feature.description = {
    "Sets how strong the wind is and where it blows.",
    "",
    "It needs the native library of the mod (RED4ext)."
};

feature.needsEnabling = true;

-- The game's own weather has a strength of 0 to 0.6
local minStrength = 0;
local maxStrength = 20;

local maxDirection = 360;

---@return number strength
local function GetStrength()
    return math.max(minStrength, math.min(maxStrength, GetSettingFloat("wind.strength", 0.5)));
end

---@return integer degrees Clockwise from north
local function GetDirection()
    return math.max(0, math.min(maxDirection, math.floor(GetSettingFloat("wind.direction", 0))));
end

feature.getSettingsDescription = function ()
    return string.format("%.2f", GetStrength());
end

local keeper = KeepNativeSetting(feature, {
    isAvailable = IsEnvironmentOverridable,
    set = function (isOn)
        return SetWindOverride(isOn, GetStrength(), GetDirection());
    end,
    failure = "the wind was not overridden",
    what = "what blends the weather",
    describe = function ()
        return string.format("applied %d times", GetEnvironmentPatchCount());
    end
});

feature.onDraw = function ()
    if not feature.enabled or keeper.drawWarning() then return end;

    local strength, isStrengthChanged = ImGui.SliderFloat("Strength", GetStrength(), minStrength, maxStrength, "%.2f");

    if isStrengthChanged then
        SetSetting("wind.strength", strength);
        keeper.send();
    end

    local direction, isDirectionChanged = ImGui.SliderInt("Direction", GetDirection(), 0, maxDirection, "%d deg");

    if isDirectionChanged then
        SetSetting("wind.direction", direction);
        keeper.send();
    end
end

RegisterFeature("World", feature);
