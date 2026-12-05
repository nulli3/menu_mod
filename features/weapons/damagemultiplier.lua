require 'features';
require 'settings';

local feature = NewFeature("damagemultiplier", "Damage multiplier");

feature.description = {
    "Hits which you land deal more damage: how many times more is picked under the switch.",
    "It counts for everything you hit with: guns, melee weapons, grenades, quickhacks, weapons of vehicles.",
    "",
    "A boss still can't lose more than a part of its health to one hit: the game keeps that limit."
};

feature.needsEnabling = true;

local minMultiplier = 2;
local maxMultiplier = 100;

---@return integer multiplier How many times more damage a hit deals
local function GetMultiplier()
    return math.max(minMultiplier, math.min(maxMultiplier, math.floor(GetSettingFloat("damagemultiplier.value", 2))));
end

feature.getSettingsDescription = function ()
    return string.format("x%i", GetMultiplier());
end

feature.onInit = function ()
    -- The game has counted the damage of a hit by now (armor, critical hit and the rest of it) and is about
    -- to take it away from the health of the target. What a boss may lose to one hit is limited after this.
    ObserveBefore("StatPoolsManager", "ApplyDamage;gameHitEventBoolarray<SDamageDealt>",
    ---@param hitEvent gameHitEvent
    function (hitEvent, _)
        if not feature.enabled then return end;

        local instigator = hitEvent.attackData:GetInstigator();

        -- What player does to themselves (a grenade of their own) stays as it is
        if not instigator or not instigator:IsPlayer() or hitEvent.target:IsPlayer() then
            return;
        end

        local multiplier = GetMultiplier();

        -- A value per damage type
        local values = hitEvent.attackComputed:GetAttackValues();

        for index, value in ipairs(values) do
            values[index] = value * multiplier;
        end

        hitEvent.attackComputed:SetAttackValues(values);
    end);
end

feature.onDraw = function ()
    if not feature.enabled then return end;

    local multiplier, isChanged = ImGui.SliderInt("Damage", GetMultiplier(), minMultiplier, maxMultiplier, "x%d");

    if isChanged then
        SetSetting("damagemultiplier.value", multiplier);
    end
end

RegisterFeature("Weapons", feature);
