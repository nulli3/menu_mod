require 'features';
require 'utils/vehicle';

---Vehicles which were made invulnerable by this feature.
---They stay this way after player leaves them, until the feature gets disabled.
---@type table<number, EntityID>
local protectedVehicles = {};

local feature = NewFeature("vehiclegodmode", "Invulnerable vehicles");

feature.group = "Driving";

feature.description = {
    "Every vehicle you get in becomes invulnerable.",
    "It stays this way after you leave it, until the feature is turned off or a save is loaded."
};

feature.needsEnabling = true;

---Makes the vehicle player is in invulnerable
local function ProtectPlayerVehicle()
    local vehicle = GetPlayerVehicle();

    if not vehicle then
        return;
    end

    local gms = Game.GetGodModeSystem();
    local vId = vehicle:GetEntityID();

    -- Vehicle is skipped when it is invulnerable already, be it because of this feature or because of the game itself
    if gms:GetGodModeCount(vId, gameGodModeType.Invulnerable) > 0 then
        return;
    end

    gms:AddGodMode(vId, gameGodModeType.Invulnerable, "");
    table.insert(protectedVehicles, vId);
end

local function UnprotectVehicles()
    local gms = Game.GetGodModeSystem();

    for _, vId in ipairs(protectedVehicles) do
        gms:RemoveGodMode(vId, gameGodModeType.Invulnerable, "");
    end

    protectedVehicles = {};
end

feature.onInit = function ()
    ObserveAfter("PlayerPuppet", "OnMountingEvent",
    function ()
        if not feature.enabled then
            return;
        end

        ProtectPlayerVehicle();
    end);
end

-- Vehicles of the previous session are gone
feature.onSessionStart = function ()
    protectedVehicles = {};
end

feature.onEnable = function()
    ProtectPlayerVehicle();
end

feature.onDisable = function ()
    UnprotectVehicles();
end

RegisterFeature("Vehicles", feature);
