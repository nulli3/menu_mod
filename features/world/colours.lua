require 'features';
require 'settings';
require 'utils/mod_native';
require 'utils/native_setting';

local feature = NewFeature("colours", "Colours");

feature.group = "Custom weather";

feature.description = {
    "Changes the saturation, the contrast and the brightness of the picture.",
    "",
    "It needs the native library of the mod (RED4ext)."
};

feature.needsEnabling = true;

local minFactor = 0;
local maxFactor = 2;

---@class ColourControl
---@field label string
---@field key string The setting which holds the factor

---What the colour grading values of the game are multiplied by: 1 leaves a value as it is
---@type ColourControl[]
local controls = {
    { label = "Saturation", key = "colours.saturation" },
    { label = "Contrast", key = "colours.contrast" },
    { label = "Brightness", key = "colours.brightness" }
};

---@param control ColourControl
---@return number factor
local function GetFactor(control)
    return math.max(minFactor, math.min(maxFactor, GetSettingFloat(control.key, 1)));
end

local keeper = KeepNativeSetting(feature, {
    isAvailable = IsEnvironmentOverridable,
    set = function (isOn)
        return SetColorOverride(isOn, GetFactor(controls[1]), GetFactor(controls[2]), GetFactor(controls[3]));
    end,
    failure = "the colour grading was not overridden",
    what = "what blends the weather",
    describe = function ()
        return string.format("applied %d times", GetEnvironmentPatchCount());
    end
});

feature.onDraw = function ()
    if not feature.enabled or keeper.drawWarning() then return end;

    for _, control in ipairs(controls) do
        local factor, isChanged = ImGui.SliderFloat(control.label, GetFactor(control), minFactor, maxFactor, "x%.2f");

        if isChanged then
            SetSetting(control.key, factor);
            keeper.send();
        end
    end

    if ImGui.Button("Reset") then
        for _, control in ipairs(controls) do
            SetSetting(control.key, 1);
        end

        keeper.send();
    end
end

RegisterFeature("World", feature);
