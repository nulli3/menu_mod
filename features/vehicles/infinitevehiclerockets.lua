require 'features';
require 'utils/stat_pools';

local feature = NewFeature("infinitevehiclerockets", "Infinite vehicle rockets");

feature.group = "Driving";

feature.description = {
    "Vehicle missile launcher never runs out of rockets."
};

feature.needsEnabling = true;

feature.onUpdate = NewStatPoolRefill({ "VehicleMissileLauncherCharges" });

RegisterFeature("Vehicles", feature);
