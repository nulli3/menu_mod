require 'features';
require 'utils/weapon_modifiers';

local feature = NewFeature("nospreadrecoil", "No spread/recoil");

feature.description = {
    "The weapon you hold has no bullet spread and no recoil, both from the hip and while aiming."
};

feature.needsEnabling = true;

UseWeaponStatModifiers(feature, function ()
    return {
        RPGManager.CreateStatModifier(gamedataStatType.SpreadMinX, gameStatModifierType.Multiplier, 0),
        RPGManager.CreateStatModifier(gamedataStatType.SpreadMinY, gameStatModifierType.Multiplier, 0),
        RPGManager.CreateStatModifier(gamedataStatType.SpreadMaxX, gameStatModifierType.Multiplier, 0),
        RPGManager.CreateStatModifier(gamedataStatType.SpreadMaxY, gameStatModifierType.Multiplier, 0),
        RPGManager.CreateStatModifier(gamedataStatType.SpreadAdsMinX, gameStatModifierType.Multiplier, 0),
        RPGManager.CreateStatModifier(gamedataStatType.SpreadAdsMinY, gameStatModifierType.Multiplier, 0),
        RPGManager.CreateStatModifier(gamedataStatType.SpreadAdsMaxX, gameStatModifierType.Multiplier, 0),
        RPGManager.CreateStatModifier(gamedataStatType.SpreadAdsMaxY, gameStatModifierType.Multiplier, 0),
        RPGManager.CreateStatModifier(gamedataStatType.RecoilKickMin, gameStatModifierType.Multiplier, 0),
        RPGManager.CreateStatModifier(gamedataStatType.RecoilKickMax, gameStatModifierType.Multiplier, 0),
        RPGManager.CreateStatModifier(gamedataStatType.RecoilUseDifferentStatsInADS, gameStatModifierType.Multiplier, 0)
    };
end);

RegisterFeature("Weapons", feature);
