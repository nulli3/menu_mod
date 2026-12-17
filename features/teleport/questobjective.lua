require 'features';
require 'settings';
require 'utils/log';
require 'utils/teleport';

local feature = NewFeature("teleportquest", "Quest objective");

feature.description = {
    "Takes you to the marker of the quest objective you track: the nearest one when there are a few.",
    "You are put some way off the marker, so that what waits for you there starts as it should.",
    "It has a hotkey as well (see 'Bindings' in CET).",
    "",
    "Suggested by asad_55119_72800, code snippet by TheAssMonke on Discord"
};

feature.needsEnabling = false;

local maxDistance = 30;

---@return number distance How far from the marker the player is put, in meters
local function GetDistance()
    return math.max(0, math.min(maxDistance, GetSettingFloat("teleportquest.distance", 8)));
end

---@return TeleportTarget?
---@return string? reason
local function GetObjective()
    local journal = Game.GetJournalManager();
    local entry = journal:GetTrackedEntry();

    if not entry then
        return nil, "No quest is tracked.";
    end

    -- The journal gives the hash as a signed number, the mappin system takes an unsigned one
    local hash = journal:GetEntryHash(entry);

    if hash < 0 then
        hash = hash + 4294967296;
    end

    -- The positions come in an 'out' parameter: the second result
    local _, positions = Game.GetMappinSystem():GetQuestMappinPositionsByObjective(hash);
    local player = Game.GetPlayer():GetWorldPosition();
    local nearest, nearestDistance = nil, nil;

    for _, position in ipairs(positions or {}) do
        local distance = (position.x - player.x) ^ 2 + (position.y - player.y) ^ 2 + (position.z - player.z) ^ 2;

        if not nearestDistance or distance < nearestDistance then
            nearest, nearestDistance = position, distance;
        end
    end

    if not nearest then
        return nil, "The objective has no marker.";
    end

    LogDebug(feature.id, "%d markers, the nearest one is at %.2f %.2f %.2f.", #positions, nearest.x, nearest.y,
             nearest.z);

    return { name = "Quest objective", x = nearest.x, y = nearest.y, z = nearest.z, kind = "near",
             distance = GetDistance() };
end

local function Teleport()
    RequestTeleport(feature.name, GetObjective);
end

feature.setupHotkeys = function ()
    registerInput("teleport_quest", "Teleport to quest objective", function (isDown)
        if isDown and AreFeaturesStarted() then
            Teleport();
        end
    end);
end

feature.onDraw = function ()
    if ImGui.Button("Teleport to objective") then
        Teleport();
    end

    local distance, isChanged = ImGui.SliderFloat("Distance", GetDistance(), 0, maxDistance, "%.0f m");

    if isChanged then
        SetSetting("teleportquest.distance", math.floor(distance + 0.5));
    end
end

RegisterFeature("Teleport", feature);
