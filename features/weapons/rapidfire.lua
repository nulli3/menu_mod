require 'features';
require 'settings';
require 'utils/weapon_modifiers';

local feature = NewFeature("rapidfire", "Rapid fire");

feature.description = {
    "The weapon you hold fires faster: how many times faster is picked under the switch.",
    "With 'Automatic fire' it also keeps firing while the trigger is held, even when it is a weapon",
    "which fires one shot per press.",
    "",
    "With 'Tech weapons too' a tech weapon is charged at once, so every shot of it is a fully charged one,",
    "and with automatic fire the next one follows while the trigger is held. Without it tech weapons take",
    "as long to charge a shot as they did.",
    "Melee weapons and weapons of vehicles are not changed."
};

feature.needsEnabling = true;

local minRate = 1;
local maxRate = 10;

---@return integer rate How many times faster the weapon fires
local function GetRate()
    return math.max(minRate, math.min(maxRate, math.floor(GetSettingFloat("rapidfire.rate", 3))));
end

---@return boolean
local function IsAutomatic()
    return GetSettingBool("rapidfire.automatic", true);
end

---@return boolean isTechIncluded Tells if tech weapons are charged at once
local function IsTechIncluded()
    return GetSettingBool("rapidfire.tech", false);
end

feature.getSettingsDescription = function ()
    local description = string.format("x%i", GetRate());

    if IsAutomatic() then
        description = description .. ", automatic";
    end

    if IsTechIncluded() then
        description = description .. ", tech weapons too";
    end

    return description;
end

---How fast the charge of a tech weapon grows when it is charged at once, in units per second. A full charge
---is 150 units at most (the limit of 'Charge' stat), so it is there on the next frame whatever the frame rate is.
local instantChargeSpeed = 100000;

---The game does not let the next shot out until "cycle time" of the weapon has passed since the last one.
---Weapons which fire in bursts have more of these: for the shots of a burst.
---@param rate integer
---@return table<number, gameStatModifierData_Deprecated>
local function CreateModifiers(rate)
    -- Nothing is changed at 1: only automatic fire is of use then
    if rate <= 1 then
        return {};
    end

    local statTypes = {
        gamedataStatType.CycleTime,
        gamedataStatType.CycleTime_Burst,
        gamedataStatType.CycleTime_BurstSecondary,
        gamedataStatType.CycleTime_BurstMaxCharge
    };

    local modifiers = {};

    for _, statType in ipairs(statTypes) do
        table.insert(modifiers, RPGManager.CreateStatModifier(statType, gameStatModifierType.Multiplier, 1 / rate));
    end

    return modifiers;
end

local recreateModifiers = UseWeaponStatModifiers(feature,
    function ()
        return CreateModifiers(GetRate());
    end,
    -- A weapon may still have the modifiers of another rate: the mod was reloaded, or they have come with a save
    function ()
        local modifiers = {};

        for rate = minRate, maxRate do
            for _, modifier in ipairs(CreateModifiers(rate)) do
                table.insert(modifiers, modifier);
            end
        end

        return modifiers;
    end);

local initModifiers = feature.onInit;

feature.onInit = function ()
    initModifiers();

    -- A weapon which fires one shot per press asks this when the trigger is still held after a shot.
    -- The game says 'yes' only to the weapons which are held in both hands and (if it is set so) to the ones
    -- which are fired from a vehicle.
    Override("WeaponTransition", "CanHoldToShoot",
    ---@param this WeaponTransition
    function (this, scriptInterface, wrappedMethod)
        if feature.enabled and IsAutomatic() then
            -- Weapons which are charged ask the same thing: to find out if the next charge may start while
            -- the trigger is still held, and if a full charge goes off by itself. They are left alone unless
            -- they are charged at once.
            local isCharged = this:IsA("ChargeDecisions") or this:IsA("ChargeMaxDecisions");

            if not isCharged or IsTechIncluded() then
                return true;
            end
        end

        return wrappedMethod(scriptInterface);
    end);

    -- A tech weapon is charged while the trigger is held, and this is how fast: the game counts it out of
    -- the charge time of the weapon. That time can't be made shorter than half a second with a modifier
    -- (it is the least 'ChargeTime' stat can be), so the speed itself is told here.
    Override("ChargeEvents", "GetChargeValuePerSec",
    ---@param this ChargeEvents
    function (this, scriptInterface, wrappedMethod)
        if feature.enabled and IsTechIncluded() then
            return instantChargeSpeed;
        end

        return wrappedMethod(scriptInterface);
    end);
end

feature.onDraw = function ()
    if not feature.enabled then return end;

    local rate, isRateChanged = ImGui.SliderInt("Fire rate", GetRate(), minRate, maxRate, "x%d");

    if isRateChanged then
        SetSetting("rapidfire.rate", rate);
        recreateModifiers();
    end

    local isAutomatic, isChanged = ImGui.Checkbox("Automatic fire", IsAutomatic());

    if isChanged then
        SetSetting("rapidfire.automatic", isAutomatic);
    end

    local isTechIncluded, isTechChanged = ImGui.Checkbox("Tech weapons too", IsTechIncluded());

    if isTechChanged then
        SetSetting("rapidfire.tech", isTechIncluded);
    end
end

RegisterFeature("Weapons", feature);
