require 'features';
require 'utils/stat_pools';
require 'utils/player_modifiers';

local feature = NewFeature("infiniteoxy", "Infinite oxygen");

feature.group = "Survival";

feature.description = {
    "Oxygen is not spent underwater, so you can stay there for as long as you like."
};

feature.needsEnabling = true;

-- The game has a stat for this: with it oxygen is not spent underwater
local addModifiers, removeModifiers = NewPlayerStatModifiers(function ()
    return {
        gameRPGManager.CreateStatModifier(gamedataStatType.CanBreatheUnderwater, gameStatModifierType.Additive, 1)
    };
end);

---The game decides if oxygen should be spent only when player goes underwater or comes back
local function ReevaluateOxygenConsumption()
    local player = Game.GetPlayer();

    if player then
        ScriptedPuppet.ReevaluateOxygenConsumption(player);
    end
end

feature.onEnable = function ()
    addModifiers();
    ReevaluateOxygenConsumption();
end

feature.onDisable = function ()
    removeModifiers();
    ReevaluateOxygenConsumption();
end

-- Just in case something else takes oxygen away
feature.onUpdate = NewStatPoolRefill({ "Oxygen" });

RegisterFeature("Player", feature);
