require 'features';
require 'settings';
require 'utils/mod_native';
require 'utils/native_setting';

local feature = NewFeature("fog", "Fog");

feature.group = "Custom weather";

feature.description = {
    "Changes how thick the fog of the weather is, its colour and its distances.",
    "",
    "It needs the native library of the mod (RED4ext)."
};

feature.needsEnabling = true;

local minDensity = 0;
local maxDensity = 20;

---@return number density What the fog density of the weather is multiplied by
local function GetDensity()
    return math.max(minDensity, math.min(maxDensity, GetSettingFloat("fog.density", 2)));
end

---@return boolean isTinted True if the fog gets the colour picked in the menu
local function IsTinted()
    return GetSettingBool("fog.tinted", false);
end

---@return number[] color Red, green and blue, 0 to 1
local function GetColor()
    local color = {};

    for index, key in ipairs({ "fog.red", "fog.green", "fog.blue" }) do
        color[index] = math.max(0, math.min(1, GetSettingFloat(key, 1)));
    end

    return color;
end

---@class FogDistance
---@field label string
---@field key string The setting which holds the distance
---@field default integer What the game's own weather has
---@field max integer

---The distances of the distant fog (DistantFogAreaSettings), in the order the library takes them
---@type FogDistance[]
local distances = {
    { label = "Range", key = "fog.range", default = 90, max = 2000 },
    { label = "Near distance", key = "fog.near", default = 150, max = 5000 },
    { label = "Far distance", key = "fog.far", default = 2200, max = 20000 }
};

local minDistance = 1;

---@return boolean areSet True if the distant fog gets the distances picked in the menu
local function AreDistancesSet()
    return GetSettingBool("fog.distances", false);
end

---@param distance FogDistance
---@return integer meters
local function GetDistance(distance)
    return math.max(minDistance, math.min(distance.max, math.floor(GetSettingFloat(distance.key, distance.default))));
end

---@return integer[] meters The range, the near distance and the far distance
local function GetDistances()
    local values = {};

    for index, distance in ipairs(distances) do
        values[index] = GetDistance(distance);
    end

    return values;
end

feature.getSettingsDescription = function ()
    return string.format("x%.1f", GetDensity());
end

local keeper = KeepNativeSetting(feature, {
    isAvailable = IsEnvironmentOverridable,
    set = function (isOn)
        return SetFogOverride(isOn, GetDensity(), IsTinted() and GetColor() or nil,
                              AreDistancesSet() and GetDistances() or nil);
    end,
    failure = "the fog was not overridden",
    what = "what blends the weather",
    describe = function ()
        return string.format("applied %d times", GetEnvironmentPatchCount());
    end
});

feature.onDraw = function ()
    if not feature.enabled or keeper.drawWarning() then return end;

    local density, isDensityChanged = ImGui.SliderFloat("Density", GetDensity(), minDensity, maxDensity, "x%.1f");

    if isDensityChanged then
        SetSetting("fog.density", density);
        keeper.send();
    end

    local isTinted, isTintChanged = ImGui.Checkbox("Colour", IsTinted());

    if isTintChanged then
        SetSetting("fog.tinted", isTinted);
        keeper.send();
    end

    if isTinted then
        ImGui.SameLine();

        -- Only the box of the colour is there: a click on it opens the picker
        local picked, isPicked = ImGui.ColorEdit3("Fog colour", GetColor(),
                                                  ImGuiColorEditFlags.NoInputs + ImGuiColorEditFlags.NoLabel);

        if isPicked then
            SetSetting("fog.red", picked[1]);
            SetSetting("fog.green", picked[2]);
            SetSetting("fog.blue", picked[3]);
            keeper.send();
        end
    end

    local areDistancesSet, areDistancesChanged = ImGui.Checkbox("Distances", AreDistancesSet());

    if areDistancesChanged then
        SetSetting("fog.distances", areDistancesSet);
        keeper.send();
    end

    if not areDistancesSet then return end;

    for _, distance in ipairs(distances) do
        local meters, isChanged = ImGui.SliderInt(distance.label, GetDistance(distance), minDistance, distance.max,
                                                  "%d m");

        if isChanged then
            SetSetting(distance.key, meters);
            keeper.send();
        end
    end
end

RegisterFeature("World", feature);
