require 'features';
require 'utils/interval';

local feature = NewFeature("invisibility", "Invisible to the enemies");

feature.group = "Stealth";

feature.description = {
    "Enemies, security cameras and turrets can't see you.",
    "They still hear you and they still react to being attacked:",
    "gunshots, footsteps and bodies they find alert them as usual.",
    "A fight which is going on already ends a moment after it is turned on,",
    "the same way it does when optical camo is used.",
    "",
    "Tip: turn it off if a quest waits for somebody to notice you."
};

feature.needsEnabling = true;

---The game has a switch for this: it is used by optical camo and for a moment after player is spawned.
---Senses of NPCs and devices do not find the player while it is on.
---@param player PlayerPuppet
---@param invisible boolean
local function SetPlayerInvisible(player, invisible)
    if player:IsInvisible() ~= invisible then
        player:SetInvisible(invisible);
    end
end

---Seconds between the moment enemies lose the player and the moment they forget about the fight,
---when the game does not tell how long it should be
local defaultExitCombatDelay = 1.5;

---Ends the fight which is going on. This is what optical camo of the game does when it is turned on in a fight,
---see 'ActiveCamo' in PlayerPuppet.OnStatusEffectApplied: everybody who is after the player loses them at once,
---and a moment later forgets that there was a fight at all.
---@param player PlayerPuppet
local function EndCombat(player)
    if not player:IsInCombat() then
        return;
    end

    local delay = TweakDB:GetFlat("Items.AdvancedOpticalCamoCommon.exitCombatDelay") or defaultExitCombatDelay;
    local delaySystem = Game.GetDelaySystem();
    local threats = player:GetTargetTrackerComponent():GetHostileThreats(false);

    for _, threat in ipairs(threats) do
        local target = threat.entity;

        if target and target:IsA("gameObject") then
            -- Devices have nothing to deactivate, the event below is enough for them
            if target:IsA("ScriptedPuppet") then
                target:GetTargetTrackerComponent():DeactivateThreat(player);
            end

            -- The event is handled by the game itself, in PlayerPuppet.OnActivateOpticalCamoToExitCombatEvent:
            -- the target gets 'MemoryWipeExitCombat' status effect, which takes it out of the fight
            local event = ExitCombatOnOpticalCamoActivatedEvent.new();
            event.npc = target;

            delaySystem:DelayEvent(player, event, delay, false);
        end
    end
end

local isCheckNeeded = NewInterval(1);

feature.onInit = function ()
    -- The game makes player visible again by itself: a moment after player is spawned
    -- and some time after optical camo was used to get out of a fight. Not letting it to, while the feature is enabled.
    Override("PlayerPuppet", "SetInvisible",
    ---@param this PlayerPuppet
    ---@param isInvisible boolean
    function (this, isInvisible, wrappedMethod)
        wrappedMethod(isInvisible or feature.enabled);
    end);
end

feature.onEnable = function ()
    local player = Game.GetPlayer();

    if not player then
        return;
    end

    SetPlayerInvisible(player, true);
    EndCombat(player);
end

-- The override above should be enough, this is for the case when the game has another way to make player visible.
-- Once a second is plenty for that.
feature.onUpdate = function ()
    local player = Game.GetPlayer();

    if player and isCheckNeeded() then
        SetPlayerInvisible(player, true);
    end
end

feature.onDisable = function ()
    local player = Game.GetPlayer();

    if player then
        SetPlayerInvisible(player, false);
    end
end

RegisterFeature("Player", feature);
