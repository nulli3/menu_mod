require 'features';
require 'utils/stat_pools';
require 'utils/player_modifiers';

local feature = NewFeature("infinitestamina", "Infinite stamina");

feature.group = "Survival";

feature.description = {
    "Stamina is not spent and stays full, whatever you do."
};

feature.needsEnabling = true;

-- The game has a stat for this: its own scripts do not take stamina away while it is there
local addModifiers, removeModifiers = NewPlayerStatModifiers(function ()
    return {
        gameRPGManager.CreateStatModifier(gamedataStatType.CanIgnoreStamina, gameStatModifierType.Additive, 1)
    };
end);

feature.onEnable = function ()
    addModifiers();
end

feature.onDisable = function ()
    removeModifiers();
end

-- Not everything asks the stat above before spending stamina
feature.onUpdate = NewStatPoolRefill({ "Stamina" });

RegisterFeature("Player", feature);
