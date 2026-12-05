require 'features'
require 'settings'
require 'utils/interval'
require 'utils/vehicle'

local feature = NewFeature("lightsbrightness", "Custom vehicle lights brightness");

feature.group = "Lights";

feature.description = {
    "Changes how bright the lights of the vehicle you are in are:",
    "turn it on, then use the 'Brightness' slider which shows up under the switch.",
    "Brightness goes back to normal when the feature is turned off."
}

feature.needsEnabling = true;

local isUpdateNeeded = NewInterval(1);
local getController, restoreVehicles = NewVehicleTracker();

local brightness = 1;

feature.onInit = function ()
    brightness = GetSettingFloat("lightsbrightness.brightness", 1);
end

feature.onUpdate = function ()
    if not isUpdateNeeded() then
        return;
    end

    local controller = getController();

    if controller then
        controller:SetLightStrength(vehicleELightType.Default, brightness, 0);
    end
end

feature.onDraw = function ()
    if not feature.enabled then return end;

    local newBrightness, changed = ImGui.SliderFloat("Brightness", brightness, 1, 1000);

    if changed then
        brightness = newBrightness;
        SetSetting("lightsbrightness.brightness", newBrightness);
    end

    ImGui.SameLine();

    if ImGui.Button(" + ") then
        brightness = math.min(brightness + 1.0, 1000);
    end

    ImGui.SameLine();

    if ImGui.Button(" - ") then
        brightness = math.max(brightness - 1.0, 0);
    end
end

feature.onDisable = function()
    restoreVehicles(function (controller)
        controller:ResetLightStrength(vehicleELightType.Default, 0);
    end);
end

RegisterFeature("Vehicles", feature)
