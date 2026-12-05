require 'features'
require 'settings'
require 'utils/interval'
require 'utils/vehicle'

local feature = NewFeature("customvehiclelights", "Custom vehicle lights")

feature.group = "Lights";

feature.description = {
    "Gives the lights of the vehicle you are in a colour of your choice:",
    "turn it on, then click the colour box which shows up under the switch.",
    "It has no effect while 'Rainbow vehicle lights' is on."
}

feature.needsEnabling = true;

local isUpdateNeeded = NewInterval(1);
local getController, restoreVehicles = NewVehicleTracker();

local r = 255;
local g = 255;
local b = 255;
local a = 255;

feature.onInit = function ()
    r = GetSettingFloat("customvehiclelights.red", 255);
    g = GetSettingFloat("customvehiclelights.green", 255);
    b = GetSettingFloat("customvehiclelights.blue", 255);
    a = GetSettingFloat("customvehiclelights.alpha", 255);
end

feature.onUpdate = function ()
    if not isUpdateNeeded() then
        return;
    end

    local controller = getController();

    if not controller then
        return;
    end

    local color = Color.new();
    color.Red = math.floor(r);
    color.Green = math.floor(g);
    color.Blue = math.floor(b);
    color.Alpha = math.floor(a);

    controller:SetLightColor(vehicleELightType.Default, color, 0);
end

feature.onDraw = function ()
    if not feature.enabled then return end;

    local floats, changed = ImGui.ColorEdit4("Colour",{r/255, g/255, b/255, a/255});

    if changed then
        r = floats[1] * 255;
        g = floats[2] * 255;
        b = floats[3] * 255;
        a = floats[4] * 255;

        SetSetting("customvehiclelights.red", r);
        SetSetting("customvehiclelights.green", g);
        SetSetting("customvehiclelights.blue", b);
        SetSetting("customvehiclelights.alpha", a);
    end
end

feature.onDisable = function()
    restoreVehicles(function (controller)
        controller:ResetLightColor(vehicleELightType.Default, 0);
    end);
end

RegisterFeature("Vehicles", feature)
