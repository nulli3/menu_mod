require 'features'
require 'utils/interval'
require 'utils/vehicle'

local feature = NewFeature("rainbowlights", "Rainbow vehicle lights")

feature.group = "Lights";

feature.description = {
    "Lights of the vehicle you are in keep changing colour, going through the whole rainbow.",
    "They go back to normal when the feature is turned off."
}

feature.needsEnabling = true;

local r = 255;
local g = 0;
local b = 0;
local isUpdateNeeded = NewInterval(0.01);
local getController, restoreVehicles = NewVehicleTracker();

local function getNextColor()
    if r > 0 and b == 0 then
        r = r - 1;
        g = g + 1;
    elseif g > 0 and r == 0 then
        g = g - 1;
        b = b + 1;
    elseif b > 0 and g == 0 then
        r = r + 1;
        b = b - 1;
    end

    local color = Color.new();
    color.Red = r;
    color.Green = g;
    color.Blue = b;
    color.Alpha = 255;

    return color;
end

feature.onUpdate = function ()
    if not isUpdateNeeded() then
        return;
    end

    local controller = getController();

    if controller then
        controller:SetLightColor(vehicleELightType.Default, getNextColor(), 0);
    end
end

feature.onDisable = function ()
    restoreVehicles(function (controller)
        controller:ResetLightColor(vehicleELightType.Default, 0);
    end);
end

RegisterFeature("Vehicles", feature)
