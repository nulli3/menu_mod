require 'features';
require 'utils/log';
require 'utils/teleport';

local feature = NewFeature("teleportwaypoint", "Waypoint");

feature.description = {
    "Takes you to the pin you have put on the map, or to the map marker you track.",
    "It has a hotkey as well (see 'Bindings' in CET).",
    "",
    "Suggested by asad_55119_72800, code snippet by TheAssMonke on Discord"
};

feature.needsEnabling = false;

---A marker which is not a pin of the player's own stands for something: a person, a shop, a door.
---The player is put this far from it, in meters.
local markerDistance = 3;

---@param mappin IMappin
---@return boolean
local function IsCustomPin(mappin)
    return mappin:GetVariant() == gamedataMappinVariant.CustomPositionVariant;
end

---The pin the player has put on the map is one of the mappins of the map, told apart by its variant
---@param mappinSystem MappinSystem
---@return IMappin?
local function FindCustomPin(mappinSystem)
    -- The list comes in an 'out' parameter, and the function returns nothing else
    local mappins = mappinSystem:GetMappins(gamemappinsMappinTargetType.Map);

    for _, mappin in ipairs(mappins or {}) do
        if IsCustomPin(mappin) then
            return mappin;
        end
    end

    return nil;
end

---@return TeleportTarget?
---@return string? reason
local function GetWaypoint()
    local mappinSystem = Game.GetMappinSystem();

    -- What the player has picked on the map to be led to
    local mappin = mappinSystem:GetMappin(mappinSystem:GetManuallyTrackedMappinID());

    if not mappin then
        mappin = FindCustomPin(mappinSystem);
    end

    if not mappin then
        return nil, "Put a pin on the map first.";
    end

    local position = mappin:GetWorldPosition();
    local isCustomPin = IsCustomPin(mappin);

    LogDebug(feature.id, "the marker is at %.2f %.2f %.2f, a pin of the player: %s.", position.x, position.y,
             position.z, tostring(isCustomPin));

    if isCustomPin then
        -- Put on the map as it is seen from above: the height is the one of the map, not of a floor
        return { name = "Map pin", x = position.x, y = position.y, z = position.z, kind = "surface" };
    end

    return { name = "Map marker", x = position.x, y = position.y, z = position.z, kind = "near",
             distance = markerDistance };
end

local function Teleport()
    RequestTeleport(feature.name, GetWaypoint);
end

feature.setupHotkeys = function ()
    registerInput("teleport_waypoint", "Teleport to waypoint", function (isDown)
        if isDown and AreFeaturesStarted() then
            Teleport();
        end
    end);
end

feature.onDraw = function ()
    if ImGui.Button("Teleport to waypoint") then
        Teleport();
    end
end

RegisterFeature("Teleport", feature);
