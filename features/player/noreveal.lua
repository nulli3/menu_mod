require 'features';

local feature = NewFeature("noreveal", "No netrunning reveal");

feature.group = "Stealth";

feature.description = {
    "Enemy netrunners can't trace your position anymore.",
    "(the trace starts when you upload a non-covert quickhack while nobody is fighting you yet)",
    "It is about netrunning only: enemies still see and hear you as usual.",
    "",
    "Feature suggested by Sunray14"
};

feature.needsEnabling = true;

feature.onInit = function()
    -- The trace enemies start when player's quickhack is noticed
    Override("NPCPuppet", "RevealPlayerPositionIfNeeded;ScriptedPuppetEntityIDBool",
    ---@param ownerPuppet ScriptedPuppet
    ---@param playerID EntityID
    ---@param isPrevention boolean
    function(ownerPuppet, playerID, isPrevention, wrappedMethod)
        if not feature.enabled then
            return wrappedMethod(ownerPuppet, playerID, isPrevention);
        end

        return isPrevention or false;
    end);

    -- Every trace (including the ones enemy netrunners and MaxTac start by themselves) comes to player as this event
    Override("PlayerPuppet", "OnHackTargetEvent",
    ---@param this PlayerPuppet
    ---@param evt HackTargetEvent
    function(this, evt, wrappedMethod)
        if feature.enabled and evt.settings.isRevealPositionAction then
            return false;
        end

        return wrappedMethod(evt);
    end);
end;

RegisterFeature("Player", feature);
