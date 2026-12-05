require 'features';
require 'utils/vehicle';

local feature = NewFeature("vehiclerepair", "Repair");

feature.group = "Driving";

feature.description = {
    "Repairs the vehicle you are in at the moment.",
    "Parts which fell off are not put back."
};

feature.needsEnabling = false;

local function Repair()
    local vehicle = GetPlayerVehicle();

    if not vehicle then
        ShowNotification(CreateNotification(feature.name, "You are not in a vehicle."));
        return;
    end

    vehicle.vehicleComponent:RepairVehicle();
    ShowNotification(CreateNotification(feature.name, "The vehicle was repaired."));
end

feature.onDraw = function ()
    if ImGui.Button("Repair current vehicle") then
        Repair();
    end
end

RegisterFeature("Vehicles", feature);
