require 'features';

local feature = NewFeature("godmode", "Invulnerability");

feature.group = "Survival";

feature.description = {
    "Hits which land on you deal no damage."
};

feature.needsEnabling = true;

feature.onInit = function()
    ObserveBefore("StatPoolsManager", "ApplyDamage;gameHitEventBoolarray<SDamageDealt>",
    ---@param hitEvent gameHitEvent
    function(hitEvent, _)
        if not feature.enabled then return end;

        if hitEvent.target:IsPlayer() then
            hitEvent.attackComputed:SetAttackValues({0});
        end
    end);
end

RegisterFeature("Player", feature);
