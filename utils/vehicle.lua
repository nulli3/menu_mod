---Returns the vehicle player is in (if any)
---@return VehicleObject?
function GetPlayerVehicle()
    local player = Game.GetPlayer();

    if not player then
        return nil;
    end

    return player:GetMountedVehicle();
end

---@param vehicle VehicleObject?
---@return vehicleController?
local function GetVehicleController(vehicle)
    if not vehicle or not vehicle.vehicleComponent then
        return nil;
    end

    return vehicle.vehicleComponent.vehicleController;
end

---Creates a pair of functions for a feature which changes something in the vehicles player drives.
---The first one returns controller of the vehicle player is in (if any) and remembers the vehicle.
---The second one calls the given function for every remembered vehicle which is still there and forgets them all:
---this way the change is undone in the vehicles player has left already, not only in the one player is in.
---@return fun(): vehicleController? getController
---@return fun(restore: fun(controller: vehicleController)) restoreVehicles
function NewVehicleTracker()
    ---@type table<string, EntityID>
    local trackedVehicles = {};

    local function GetController()
        local vehicle = GetPlayerVehicle();
        local controller = GetVehicleController(vehicle);

        if controller then
            local entityId = vehicle:GetEntityID();
            trackedVehicles[tostring(entityId.hash)] = entityId;
        end

        return controller;
    end

    local function RestoreVehicles(restore)
        for _, entityId in pairs(trackedVehicles) do
            -- Vehicle is not there anymore when it was despawned
            local controller = GetVehicleController(Game.FindEntityByID(entityId));

            if controller then
                restore(controller);
            end
        end

        trackedVehicles = {};
    end

    return GetController, RestoreVehicles;
end
