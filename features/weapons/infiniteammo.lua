require 'features';
require 'utils/weapon_modifiers';

local feature = NewFeature("infiniteammo", "Infinite ammo");

feature.description = {
    "The weapon you hold does not use up ammo, so there is no need to reload.",
    "",
    "Tip: if a weapon keeps infinite ammo while the feature is off (after a save was loaded,",
    "for example), keep the feature off and switch to each of your weapons once."
};

feature.needsEnabling = true;

UseWeaponStatModifiers(feature, function ()
    return {
        gameRPGManager.CreateStatModifier(gamedataStatType.NumShotsToFire, gameStatModifierType.Multiplier, 0)
    };
end);

RegisterFeature("Weapons", feature);
