require 'features';
require 'settings';
require 'utils/log';

local feature = NewFeature("meleespeed", "Melee attack speed");

feature.description = {
    "Melee attacks are faster: how many times faster is picked under the switch.",
    "It counts for melee weapons, fists and arm cyberware.",
    "",
    "Suggested by LanMania on Discord"
};

feature.needsEnabling = true;

local minRate = 1;
local maxRate = 10;

---@return number rate How many times faster an attack is, in steps of 0.1
local function GetRate()
    local rate = math.floor(GetSettingFloat("meleespeed.rate", 2) * 10 + 0.5) / 10;

    return math.max(minRate, math.min(maxRate, rate));
end

feature.getSettingsDescription = function ()
    return string.format("x%.1f", GetRate());
end

local isFailureReported = false;

---@param err any
local function ReportFailure(err)
    if isFailureReported then
        return;
    end

    isFailureReported = true;

    local message = string.format("[MenuMod] %s could not speed an attack up: %s", feature.id, tostring(err));

    print(message);
    spdlog.error(message);
end

---The speed the data of an attack was just built with, when it is not the one the game asked for.
---Set while `MeleeTransition.GetAttackDataFromState` runs and taken when it has returned.
---@type number?
local raisedSpeed = nil;

---@param attackRecord Attack_Melee_Record?
---@param attackSpeed number The speed the game asks for
---@return number? raisedSpeed Nothing for an attack which is left as it is
local function GetRaisedSpeed(attackRecord, attackSpeed)
    if not feature.enabled or not attackRecord or attackSpeed <= 0 then
        return nil;
    end

    local rate = GetRate();

    -- The game passes 1 for the attacks of fixed speed, whatever the stat is
    if rate <= 1 or attackRecord:DontScaleWithAttackSpeed() then
        return nil;
    end

    return attackSpeed * rate;
end

feature.onInit = function ()
    -- The native function which builds the data of an attack: it divides the durations of the attack record by
    -- the speed it is given, and those durations are what the attack is timed with. The game takes the speed
    -- from the 'AttackSpeed' stat of the weapon, which can't go above 2 (the `max` of the stat's definition,
    -- and TweakDB:SetFlat does not move the limit of a stat); the function itself has no limit.
    --
    -- Its only caller in the scripts is MeleeTransition.GetAttackDataFromState. That one must not be overridden:
    -- it gives the data back in an 'out' parameter and its callers drop its return value, and CET then takes
    -- the first result of the override for the 'out' parameter (the game crashed on a boolean put into it).
    Override("StateGameScriptInterface", "GetMeleeAttackData",
    ---@param this StateGameScriptInterface
    ---@param attackRecord Attack_Melee_Record?
    ---@param staminaCost number
    ---@param attackSpeed number
    function (this, attackRecord, staminaCost, attackSpeed, wrappedMethod)
        local isChecked, speed = pcall(GetRaisedSpeed, attackRecord, attackSpeed);

        if not isChecked then
            ReportFailure(speed);
            speed = nil;
        end

        raisedSpeed = speed;

        if speed then
            LogDebug(feature.id, "attack speed %.2f -> %.2f", attackSpeed, speed);
        end

        return wrappedMethod(attackRecord, staminaCost, speed or attackSpeed);
    end);

    -- The function returns early when the weapon has no such attack: nothing is built then
    ObserveBefore("MeleeTransition", "GetAttackDataFromState", function ()
        raisedSpeed = nil;
    end);

    -- After the data is built the game keeps the speed it asked for: the animation of the attack is played
    -- that fast. An observer gives no results back, so the 'out' parameter does no harm here.
    ObserveAfter("MeleeTransition", "GetAttackDataFromState",
    ---@param stateContext StateContext
    function (_, stateContext)
        local speed = raisedSpeed;

        raisedSpeed = nil;

        if speed then
            stateContext:SetPermanentFloatParameter("attackSpeed", speed, true);
        end
    end);
end

feature.onDraw = function ()
    if not feature.enabled then return end;

    local rate, isChanged = ImGui.SliderFloat("Attack speed", GetRate(), minRate, maxRate, "x%.1f");

    if isChanged then
        SetSetting("meleespeed.rate", rate);
    end
end

RegisterFeature("Weapons", feature);
