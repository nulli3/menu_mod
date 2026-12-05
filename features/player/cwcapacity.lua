require 'features';
require 'utils/player_modifiers';

local feature = NewFeature("cwcapacity", "Max cyberware capacity");

feature.group = "Cyberware and items";

feature.description = {
    "Raises cyberware capacity to 450. That is the limit of the game: it can't go any higher.",
    "Capacity goes back to your own value when the feature is turned off."
};

feature.needsEnabling = true;

-- Capacity is capped by the game ('BaseStats.Humanity.max' in TweakDB), so the multiplier takes it right to the cap.
-- Raising the cap itself with TweakDB:SetFlat was tried: capacity stayed at 450, even after loading the save again.
local addModifiers, removeModifiers = NewPlayerStatModifiers(function ()
    return {
        gameRPGManager.CreateStatModifier(gamedataStatType.Humanity, gameStatModifierType.Multiplier, 1000)
    };
end);

feature.onEnable = function ()
    addModifiers();
end

feature.onDisable = function ()
    removeModifiers();
end

RegisterFeature("Player", feature);
