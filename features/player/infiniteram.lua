require 'features';
require 'utils/stat_pools';

local feature = NewFeature("infiniteram", "Infinite RAM");

feature.group = "Cyberware and items";

feature.description = {
    "RAM is refilled right after it is spent, so quickhacks can be uploaded one after another.",
    "A quickhack still has to fit in your maximum RAM."
};

feature.needsEnabling = true;

feature.onUpdate = NewStatPoolRefill({ "Memory" });

RegisterFeature("Player", feature);
