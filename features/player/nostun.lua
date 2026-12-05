require 'features';
require 'utils/player_modifiers';

local feature = NewFeature("nostun", "No stun");

feature.group = "Survival";

feature.description = {
    "Nothing takes the control away from you: a car which hits you, an explosion or an enemy",
    "does not stun you or knock you down, and a hard landing does not make you stop.",
    "Damage is taken as usual.",
};

feature.needsEnabling = true;

-- The game has stats for this. It gives them to the player by itself while a body is carried
-- and while 'Unstoppable' is on (see CarryEvents and UnstoppableEffector in its scripts):
-- attacks do not apply the effects to those who have them.
local addModifiers, removeModifiers = NewPlayerStatModifiers(function ()
    return {
        gameRPGManager.CreateStatModifier(gamedataStatType.KnockdownImmunity, gameStatModifierType.Additive, 1),
        gameRPGManager.CreateStatModifier(gamedataStatType.StunImmunity, gameStatModifierType.Additive, 1)
    };
end);

---Types of the status effects which take the control away from the player: names of gamedataStatusEffectType values
---@type table<string, boolean>
local blockedTypes = {
    Stunned = true,
    Knockdown = true,
    VehicleKnockdown = true
};

---The effects the game starts together with a knockdown it forces (player is thrown off a bike or pushed off something
---they climb on). That knockdown goes on with or without the effect, and it needs the effect to end the way it should.
---@type table<string, boolean>
local forcedEffects = {
    ["BaseStatusEffect.BikeKnockdown"] = true,
    ["BaseStatusEffect.ClimbingKnockdown"] = true
};

---@param effect StatusEffect_Record
---@return boolean
local function IsBlocked(effect)
    return blockedTypes[effect:StatusEffectType():Type().value] == true
        and not forcedEffects[effect:GetID().value];
end

---Takes the effect away from the player if it is one of those which stun or knock down
---@param player PlayerPuppet
---@param effect StatusEffect_Record
---@return boolean isRemoved
local function RemoveIfBlocked(player, effect)
    if not IsBlocked(effect) then
        return false;
    end

    Game.GetStatusEffectSystem():RemoveStatusEffect(player:GetEntityID(), effect:GetID());

    return true;
end

local isFailureReported = false;

---@param err any
local function ReportFailure(err)
    if isFailureReported then
        return;
    end

    isFailureReported = true;

    local message = string.format("[MenuMod] %s could not check a status effect: %s", feature.id, tostring(err));

    print(message);
    spdlog.error(message);
end

feature.onInit = function ()
    -- Not everything asks the stats above, so the effects which got through are taken away as soon as they arrive.
    -- The game gets rid of the effects player should never have in the same way, at the top of this very function.
    Override("PlayerPuppet", "OnStatusEffectApplied",
    ---@param this PlayerPuppet
    ---@param evt ApplyStatusEffectEvent
    function (this, evt, wrappedMethod)
        if feature.enabled then
            -- Every status effect of the player comes through here: a failure should not take them all down
            local succeeded, result = pcall(RemoveIfBlocked, this, evt.staticData);

            if not succeeded then
                ReportFailure(result);
            elseif result then
                return true;
            end
        end

        return wrappedMethod(evt);
    end);

    -- An effect can be there for a moment before it is taken away.
    -- That should not be enough for the player to start falling down or staggering.
    Override("StatusEffectDecisions", "EnterCondition",
    function (this, stateContext, scriptInterface, wrappedMethod)
        if feature.enabled then
            return false;
        end

        return wrappedMethod(stateContext, scriptInterface);
    end);

    -- After a hard landing player can't move until this function says so (it takes a couple of seconds).
    -- The landing itself stays as it is: it still hurts and it still can be heard.
    -- The landing which kills asks the same function: those who live through it (invulnerable ones) are let go as well.
    Override("FailedLandingAbstractDecisions", "ToStand",
    function (this, stateContext, scriptInterface, wrappedMethod)
        if feature.enabled then
            return true;
        end

        return wrappedMethod(stateContext, scriptInterface);
    end);
end

feature.onEnable = function ()
    addModifiers();
end

feature.onDisable = function ()
    removeModifiers();
end

RegisterFeature("Player", feature);
