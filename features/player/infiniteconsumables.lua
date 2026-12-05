require 'features';
require 'utils/stat_pools';

local feature = NewFeature("infinitehotbar", "Infinite hotbar items / cyberware");

feature.group = "Cyberware and items";

feature.description = {
    "Charges of the quick-use items never run out: they are refilled right after they are spent.",
    "Covers healing items, grenades, optical camo, projectile launch system",
    "and Behavioral Imprint-synced Faceplate.",
    "The optical camo lasts as long as it does, and it is ready again when it is over."
};

feature.needsEnabling = true;

---Tags of the status effects the player has while the optical camo is on. The game drains the charges of the camo
---itself for as long as one of these is there (see PlayerPuppet.OnStatusEffectApplied of its scripts): this is how
---it counts the time the camo has left.
local camoTags = { "CamoActiveOnPlayer", "OpticalCamoSlideCoolPerk", "OpticalCamoGrapple" };

---The charges of a camo which is on are not refilled. Every refill tells the game that the camo is ready again
---(OpticalCamoChargeStatListener.OnStatPoolMaxValueReached), and it plays the sound of that: it would do so on every
---frame of the camo. The camo which comes of a perk would also never end: it lasts until its charges are out.
---@param player PlayerPuppet
---@param statPoolName string
---@return boolean
local function IsInUse(player, statPoolName)
    if statPoolName ~= "OpticalCamoCharges" then
        return false;
    end

    for _, tag in ipairs(camoTags) do
        if StatusEffectSystem.ObjectHasStatusEffectWithTag(player, tag) then
            return true;
        end
    end

    return false;
end

feature.onUpdate = NewStatPoolRefill({
    "HealingItemsCharges",
    "OpticalCamoCharges",
    "ProjectileLauncherCharges",
    "CWMaskCharges",
    "GrenadesCharges"
}, IsInUse);

RegisterFeature("Player", feature);
