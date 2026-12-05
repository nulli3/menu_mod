require 'features';
require 'settings';
require 'notifications';
require 'ui/theme';
require 'ui/widgets';
require 'ui/ink';
require 'ui/ink_screen';
require 'utils/log';
require 'utils/mod_native';
require 'utils/screen_projection';
require 'utils/spawn_catalog';
require 'utils/spawned_things';

---The spawn menu: a screen of its own, made of the game's interface (ui/ink_screen.lua), with the vehicles,
---the people and the props of the game. A list is shown as a tree (vehicles and people are grouped by what their
---names start with, props by their folders), and the picked group is shown as a grid of cells. A click on a cell
---makes the thing where the player looks.
---The game stands still while the screen is open, so what was clicked is made once the screen is closed.
---A vehicle is made by the native library of the mod, the way the game makes its own: the game seats the player
---only into a vehicle it keeps a stub for, and what exEntitySpawner of Cyber Engine Tweaks makes has none. People
---and props are made by exEntitySpawner. Nothing of it is written to a save.

local feature = NewFeature("spawnmenu", "Spawn menu");

feature.description = {
    "Keys: 'Spawn menu: open', 'spawn again' and 'undo' in CET bindings.",
    "Click: spawn where you look. Shift + click: queue more.",
    "Vehicles need the native library of the mod.",
    "Nothing of it is saved."
};

feature.needsEnabling = false;

---@class SpawnKind A list of the menu
---@field id string Which list of the catalog it is: 'vehicle', 'npc' or 'prop'
---@field label string
---@field isNative boolean? Set for what the native library of the mod makes
---@field isWoken boolean? Set for what the game makes asleep: it hangs where it was put until something touches it
---@field margin number How far from what the player looks at the thing is put, in meters: the room it needs
---@field minDistance number How close to the player it may be put, in meters
---@field distance number How far ahead it is put when the player looks at nothing, in meters
---@field height number How high above the ground it is put, in meters
---@field turn number Which way it is turned, in degrees from the way the player is turned
---@field spacing number How far from one another the things which are made at once are put, in meters

---@type SpawnKind[]
local kinds = {
    {
        -- A car lies 0.4 m above the ground it stands on. It is made a little higher than that: one which falls
        -- from high up is damaged when it lands. It comes awake, and falls by itself.
        id = "vehicle",
        label = "Vehicles",
        isNative = true,
        margin = 2.5,
        minDistance = 5,
        distance = 10,
        height = 0.6,
        turn = 0,
        spacing = 3.5
    },
    {
        -- They face the player
        id = "npc",
        label = "NPCs",
        margin = 0.6,
        minDistance = 1.5,
        distance = 6,
        height = 0.05,
        turn = 180,
        spacing = 1.2
    },
    {
        id = "prop",
        label = "Props",
        isWoken = true,
        margin = 0.5,
        minDistance = 1.5,
        distance = 5,
        height = 0.1,
        turn = 0,
        spacing = 2
    }
};

---@type table<string, SpawnKind>
local kindsById = {};

for _, kind in ipairs(kinds) do
    kindsById[kind.id] = kind;
end

---Where the things of the screen are, in the units of the game's interface: see 'InkScreenLayout'
local layout = {
    headerHeight = 80,
    ---Where the lists and the cells start, from the top of the screen
    contentTop = 110,

    searchTop = 6,
    searchHeight = 68,
    ---Where the status starts, right of the search, and where the hint about the keys takes over
    statusLeft = 560,
    hintLeft = 2300,

    kindWidth = 520,
    kindHeight = 70,
    ---'Undo' and 'Despawn all': under the lists
    actionGap = 40,
    actionHeight = 60,

    treeLeft = 560,
    treeWidth = 580,
    treeRowHeight = 44,
    treeRows = 34,
    ---What a line of the tree starts with for each group it is inside of
    indent = "     ",

    gridLeft = 1180,
    columns = 5,
    rows = 4,
    cellWidth = 444,
    cellHeight = 360,
    cellGap = 20,

    footerTop = 1630,
    footerHeight = 70,
    pageButtonWidth = 320
};

---How big the pictures of the game are shown. The ones of the database of the game are 672 by 378 units, the ones
---of the vehicles the player owns 494 by 238, and a cell has 412 by 220 for a picture.
local journalIconPrefix = "UIJournalIcons.";
local journalIconScale = 0.58;
local ownIconScale = 0.8;

---How many characters can be typed into the search
local maxQueryLength = 40;

---How many things can wait for the screen to be closed
local maxQueue = 20;

---The game tells about a roll of the wheel more than once: one roll is taken in this many seconds
local wheelPeriod = 0.04;

---The game makes an entity a few frames after it is asked for. What was asked for is looked for this often,
---in seconds, and one which has not come in 'lateTime' seconds is given up.
local lookPeriod = 0.25;
local lateTime = 10;

---The things of these groups are what the world is made of: a thing is put in front of them, and on top of them
---(the groups are in 'engine\physics\collision_presets.json' of the game)
local solidGroups = { "Static", "Terrain" };

---How far away the player may look at a place for a thing, in meters
local lookReach = 50;

---The ground is looked for from this high above where the thing is put, and this far down, in meters
local dropStart = 0.5;
local dropReach = 100;

---Where the eyes of the player are above their feet, in meters: for when the game does not tell about its camera
local eyeHeight = 1.7;

---Upper limit of the 'Spawn above ground' height, in meters
local maxExtraHeight = 5;

---A body of a prop is woken up with a push down this weak, in newton seconds: the push is given where the prop is
---and not where the body is, and a stronger one would spin a body which is far from there.
local wakeImpulse = 0.01;

---The game pushes one body with one push, and leaves out a body a prop does not have and one which is fixed.
---The scripts are not told how many bodies a prop has, so this many are pushed.
local wakeBodies = 32;

---The body of a prop may come later than the prop itself, and what was done before that is lost then. A prop
---which has moved less than this many meters this many seconds after it was woken up is woken up once more.
local wakeAgainTime = 1;
local stillDistance = 0.05;

---A vehicle is not despawned while the player is mounted to it: the game's unmount handling never runs then,
---and the player is left at the world origin, unable to move (seen in the game on 2026-12-02). The player is
---unmounted first. The vehicle is despawned this many seconds after the player is out of it, so the game finishes
---the unmount while the vehicle still exists, and is kept if the player is still in it this many seconds after
---the unmount request.
local unmountSettleTime = 0.25;
local unmountTimeout = 3;

---@class SpawnRow A line of the tree, as the screen shows it
---@field node SpawnNode
---@field depth integer How many groups it is inside of

---@class SpawnCell: InkTarget A cell of the grid
---@field entry SpawnEntry? What it shows
---@field icon inkImage
---@field name inkText The name under the picture
---@field nameBox inkCanvas
---@field title inkText The name of a thing the game has no picture of: in the middle of the cell
---@field titleBox inkCanvas
---@field key inkText

---@class SpawnMenuWidgets The widgets of the screen while it is shown
---@field kinds InkTarget[]
---@field nodes InkTarget[] The lines of the tree: 'node' of a line is the group it shows
---@field cells SpawnCell[]
---@field up InkTarget
---@field down InkTarget
---@field previous InkTarget
---@field next InkTarget
---@field pageText inkText
---@field status inkText
---@field count inkText
---@field baseStatus string What the status says when nothing else has to be said
---@field hovered InkTarget? What the cursor is over
---@field readStamp string? How far the lists were read when the screen was filled the last time

local state = {
    ---What was taken away before the game has made it: it is despawned when it comes
    ---@type SpawnedThing[]
    unwanted = {},

    ---Vehicles to despawn which had the player in them: they are despawned once the player is out (DespawnVacated)
    ---@type SpawnedThing[]
    occupied = {},

    ---What was made the last time: 'spawn again' makes one more
    ---@type SpawnEntry?
    lastEntry = nil,

    ---What was clicked on the screen: it is made once the screen is closed
    ---@type SpawnEntry[]
    queue = {},

    ---What a button or a key has asked for: it is done on the next update of the game
    ---@type fun(player: PlayerPuppet)?
    request = nil,

    ---The key of the screen was pressed, or its button
    isOpenAsked = false,

    ---Seconds the game has run while the feature has seen it
    clock = 0,
    nextLook = 0,

    ---The node picked in the tree of each list, by its prefix (SpawnNode.prefix): empty for the root
    ---@type table<string, string>
    selected = { vehicle = "", npc = "", prop = "" },

    ---The expanded nodes of each tree, by their prefixes
    ---@type table<string, table<string, boolean>>
    expanded = { vehicle = {}, npc = {}, prop = {} },

    ---How many lines of each tree are above the first one which is shown
    ---@type table<string, integer>
    scroll = { vehicle = 0, npc = 0, prop = 0 },

    page = 1,

    ---@type SpawnMenuWidgets?
    widgets = nil,

    ---Something the screen shows has changed: it is filled again on the next update
    isStale = false,

    ---What the status says for a while
    ---@type string?
    message = nil,
    messageUntil = 0,

    wheelAt = 0,

    ---@type table<string, boolean>
    reported = {}
};

---@type InkScreen
local screen = nil;

---What the menu does is told only while the debug log is on
---@param message string
---@param ... any
local function Log(message, ...)
    LogDebug("spawnmenu", message, ...);
end

---What has gone wrong is always told
---@param message string
---@param ... any
local function LogProblem(message, ...)
    spdlog.error("[MenuMod] spawnmenu: " .. string.format(message, ...));
end

---The game has many records and files it makes nothing from. One of them is no fault of the mod: it is told
---only while the debug log is on.
---@param message string
---@param ... any
local function LogRefusal(message, ...)
    LogDebug("spawnmenu", message, ...);
end

---Does something the screen can go on without. A failure is written to the log once and is not passed on.
---@param what string What is being done, for the log
---@param action function
---@param ... any Its arguments
---@return any result What the action has returned, nothing when it has failed
local function Try(what, action, ...)
    local succeeded, result = pcall(action, ...);

    if succeeded then
        return result;
    end

    if not state.reported[what] then
        state.reported[what] = true;
        LogProblem("%s did not work: %s.", what, tostring(result));
    end

    return nil;
end

---@param text string
---@param kind NotificationKind?
local function Notify(text, kind)
    ShowNotification(CreateNotification(feature.name, text, kind));
end

---@param value number
---@param min number
---@param max number
---@return number
local function Clamp(value, min, max)
    return math.max(min, math.min(max, value));
end

---@return SpawnKind kind The list which is on the screen
local function GetKind()
    return kindsById[GetSettingString("spawnmenu.kind", "vehicle")] or kinds[1];
end

---@return boolean
local function IsSpawnedAboveGround()
    return GetSettingBool("spawnmenu.aboveGround", false);
end

---@return number height The 'Spawn above ground' height, in meters
local function GetAboveGroundHeight()
    return Clamp(GetSettingFloat("spawnmenu.aboveGroundHeight", 1), 0, maxExtraHeight);
end

---@param thing SpawnedThing
---@return Entity? entity Nothing when the game does not have it now
local function Find(thing)
    local isAsked, entity = pcall(function ()
        return Game.FindEntityByID(thing.id);
    end);

    if isAsked and entity then
        return entity;
    end

    return nil;
end

---@param player PlayerPuppet
---@return number x Where the player looks from: the camera of the game, or their head when the game does not
---tell about its camera
---@return number y
---@return number z
---@return number forwardX Which way they look
---@return number forwardY
---@return number forwardZ
local function GetView(player)
    local projection = GetScreenProjection();

    if projection then
        return projection.x, projection.y, projection.z,
               projection.forwardX, projection.forwardY, projection.forwardZ;
    end

    local position = player:GetWorldPosition();
    local forward = player:GetWorldForward();

    return position.x, position.y, position.z + eyeHeight, forward.x, forward.y, forward.z;
end

---Looks for what the world is made of on the way from one place to another
---@param fromX number
---@param fromY number
---@param fromZ number
---@param toX number
---@param toY number
---@param toZ number
---@return number? way How far from the first place the nearest of it is, in meters: nothing when the way is free
---@return number? z How high that is
local function CastRay(fromX, fromY, fromZ, toX, toY, toZ)
    local from = Vector4.new(fromX, fromY, fromZ, 1);
    local to = Vector4.new(toX, toY, toZ, 1);
    local spatialQueries = Game.GetSpatialQueriesSystem();
    local nearestWay, nearestZ = nil, nil;

    -- The game casts a ray at the things of one group at a time
    for _, group in ipairs(solidGroups) do
        local isHit, trace = spatialQueries:SyncRaycastByCollisionGroup(from, to, group, false, false);

        if isHit and trace then
            local position = trace.position;
            local way = math.sqrt((position.x - fromX) ^ 2 + (position.y - fromY) ^ 2 + (position.z - fromZ) ^ 2);

            if not nearestWay or way < nearestWay then
                nearestWay, nearestZ = way, position.z;
            end
        end
    end

    return nearestWay, nearestZ;
end

---Picks the place for a thing: on the ground, in front of what the player looks at
---@param kind SpawnKind
---@param player PlayerPuppet
---@param aside number How far to the right of that place it is put, in meters: for the things which are made at once
---@return number x
---@return number y
---@return number z
local function GetPlace(kind, player, aside)
    local eyeX, eyeY, eyeZ, forwardX, forwardY, forwardZ = GetView(player);
    local way = CastRay(eyeX, eyeY, eyeZ, eyeX + forwardX * lookReach, eyeY + forwardY * lookReach,
                        eyeZ + forwardZ * lookReach);
    local distance = way and math.max(way - kind.margin, 0) or kind.distance;
    local x, y, z = eyeX + forwardX * distance, eyeY + forwardY * distance, eyeZ + forwardZ * distance;

    -- Which way the player looks, along the ground
    local flat = math.sqrt(forwardX * forwardX + forwardY * forwardY);
    local flatX, flatY = forwardX, forwardY;

    if flat < 0.01 then
        -- They look straight up or down
        local forward = player:GetWorldForward();

        flatX, flatY, flat = forward.x, forward.y, 1;
    end

    flatX, flatY = flatX / flat, flatY / flat;

    -- The player looks at something next to them, or at their feet: the thing is not put on top of them
    local position = player:GetWorldPosition();

    if math.sqrt((x - position.x) ^ 2 + (y - position.y) ^ 2) < kind.minDistance then
        x = position.x + flatX * kind.minDistance;
        y = position.y + flatY * kind.minDistance;
        z = eyeZ;
    end

    x = x + flatY * aside;
    y = y - flatX * aside;

    -- With no ground under the place the thing is left in the air there
    local _, groundZ = CastRay(x, y, z + dropStart, x, y, z - dropReach);

    -- 'Spawn above ground' adds to the clearance every kind has anyway
    local extraHeight = IsSpawnedAboveGround() and GetAboveGroundHeight() or 0;

    return x, y, (groundZ or z) + kind.height + extraHeight;
end

---@param entry SpawnEntry
---@param player PlayerPuppet
---@param aside number? How far to the right of where the player looks it is put, in meters
local function Spawn(entry, player, aside)
    local kind = kindsById[entry.kind];
    local source = entry.record or entry.path;

    state.lastEntry = entry;

    if kind.isNative and not IsEntitySpawnable() then
        Notify(entry.name .. ": needs the native library.", "error");
        return;
    end

    local isAsked, id, x, y, z = pcall(function ()
        local placeX, placeY, placeZ = GetPlace(kind, player, aside or 0);
        local yaw = player:GetWorldYaw() + kind.turn;

        if kind.isNative then
            return SpawnEntity(entry.record, placeX, placeY, placeZ, yaw), placeX, placeY, placeZ;
        end

        local transform = player:GetWorldTransform();

        transform:SetPosition(Vector4.new(placeX, placeY, placeZ, 1));
        transform:SetOrientationEuler(EulerAngles.new(0, 0, yaw));

        if entry.record then
            return exEntitySpawner.SpawnRecord(entry.record, transform), placeX, placeY, placeZ;
        end

        return exEntitySpawner.Spawn(entry.path, transform), placeX, placeY, placeZ;
    end);

    if not isAsked then
        LogProblem("%s is not made: %s.", source, tostring(id));
        Notify(entry.name .. ": failed.", "error");
        return;
    end

    -- The game gives no id, or an empty one, for what names no entity
    if not id or tonumber(id.hash) == 0 then
        LogRefusal("%s is not made: the game gave no id.", source);
        Notify(entry.name .. ": failed.", "error");
        return;
    end

    table.insert(SpawnedThings, { entry = entry, kind = kind, id = id, askedAt = state.clock });
    state.isStale = true;

    Log("%s is asked for at %.1f %.1f %.1f.", source, x, y, z);
end

---@param player PlayerPuppet
local function SpawnAgain(player)
    if not state.lastEntry then
        Notify("Nothing was spawned yet.");
        return;
    end

    Spawn(state.lastEntry, player);
end

---Makes what was clicked on the screen: side by side, across the way the player looks
---@param player PlayerPuppet
local function SpawnQueued(player)
    local queue = state.queue;
    local aside = 0;

    state.queue = {};

    for _, entry in ipairs(queue) do
        aside = aside - kindsById[entry.kind].spacing / 2;
    end

    for _, entry in ipairs(queue) do
        local spacing = kindsById[entry.kind].spacing;

        Spawn(entry, player, aside + spacing / 2);
        aside = aside + spacing;
    end
end

---Wakes a prop up with a push to each of its bodies, the way the game gives one
---@param entity Entity
---@param position Vector4 Where the prop is
local function WakeProp(entity, position)
    for index = 0, wakeBodies - 1 do
        local push = PhysicalImpulseEvent.new();

        push.bodyIndex = index;
        push.worldPosition = Vector3.new(position.x, position.y, position.z);
        push.worldImpulse = Vector3.new(0, 0, -wakeImpulse);
        entity:QueueEvent(push);
    end
end

---Wakes up a prop which has come, so it falls
---@param thing SpawnedThing
---@param entity Entity
local function WakeNew(thing, entity)
    -- A device of the game has a fixed body which is apart from what is seen of it: a push takes the two apart.
    -- What the physics moves on its own is an entity of no class of the scripts.
    if entity:GetClassName().value ~= "entEntity" then
        return;
    end

    local position = entity:GetWorldPosition();

    WakeProp(entity, position);

    thing.x, thing.y, thing.z = position.x, position.y, position.z;
    thing.wakeAt = state.clock + wakeAgainTime;
end

---Wakes up once more a prop which has not moved since it was woken up
---@param thing SpawnedThing
---@param entity Entity
local function WakeStill(thing, entity)
    local position = entity:GetWorldPosition();
    local moved = math.sqrt((position.x - thing.x) ^ 2 + (position.y - thing.y) ^ 2 + (position.z - thing.z) ^ 2);

    if moved < stillDistance then
        WakeProp(entity, position);
    end
end

---@param thing SpawnedThing
---@param player PlayerPuppet?
---@return boolean isInside Tells if the player is mounted to the spawned vehicle
local function IsPlayerIn(thing, player)
    if not player or not thing.kind.isNative then
        return false;
    end

    local isAsked, isInside = pcall(function ()
        local vehicle = player:GetMountedVehicle();

        return vehicle ~= nil and tostring(vehicle:GetEntityID().hash) == tostring(thing.id.hash);
    end);

    return isAsked and isInside;
end

---Unmounts the player from the vehicle they are in, without an animation. This is the request the game itself
---makes when there is no room to get out (VehicleEventsTransition.ExitWithTeleport); the game handles it on its
---next tick. The player stays where the seat is.
---@param player PlayerPuppet
local function UnmountPlayer(player)
    local mountingFacility = Game.GetMountingFacility();
    local request = UnmountingRequest.new();
    local mountData = MountEventData.new();

    mountData.isInstant = true;

    request.lowLevelMountingInfo = mountingFacility:GetMountingInfoSingleWithObjects(player);
    request.mountData = mountData;

    mountingFacility:Unmount(request);
end

---Despawns what the native library has spawned
---@param thing SpawnedThing
---@return boolean isRemoved Tells if it was there to take away
local function DespawnNative(thing)
    -- The library takes away one which is not there now as well: the game keeps a stub for it
    local isAsked, isDone = pcall(DespawnEntity, thing.id);

    if not isAsked then
        LogProblem("%s is not taken away: %s.", thing.entry.key, tostring(isDone));
    end

    return isAsked and isDone;
end

---Takes a thing away
---@param thing SpawnedThing
---@return boolean isRemoved Tells if it was there to take away
local function Remove(thing)
    if thing.kind.isNative then
        -- A vehicle with the player in it is despawned once the player is out (DespawnVacated)
        if IsPlayerIn(thing, Game.GetPlayer()) then
            thing.unmountAskedAt, thing.playerLeftAt = nil, nil;
            table.insert(state.occupied, thing);

            return true;
        end

        return DespawnNative(thing);
    end

    local entity = Find(thing);

    if not entity then
        if thing.foundAt then
            return false;
        end

        -- The game has not made it yet: it is taken away when it comes
        table.insert(state.unwanted, thing);

        return true;
    end

    local isRemoved, problem = pcall(function ()
        exEntitySpawner.Despawn(entity);
    end);

    if not isRemoved then
        LogProblem("%s is not taken away: %s.", thing.entry.key, tostring(problem));
    end

    return isRemoved;
end

---@return integer removed How many things were there to take away
local function RemoveAll()
    local removed = 0;

    for _, thing in ipairs(SpawnedThings) do
        if Remove(thing) then
            removed = removed + 1;
        end
    end

    ForgetSpawnedThings();
    state.isStale = true;

    return removed;
end

local function Undo()
    local thing = table.remove(SpawnedThings);

    if not thing then
        Notify("Nothing to undo.");
        return;
    end

    state.isStale = true;

    if Remove(thing) then
        Notify(thing.entry.name .. ": despawned.");
    else
        Notify(thing.entry.name .. ": gone already.");
    end
end

local function DespawnAll()
    Notify(string.format("%d despawned.", RemoveAll()));
end

---Puts a vehicle which could not be despawned back on the list, so it can be despawned later
---@param index integer Its index in 'state.occupied'
local function KeepOccupied(index)
    local thing = table.remove(state.occupied, index);

    thing.unmountAskedAt, thing.playerLeftAt = nil, nil;

    table.insert(SpawnedThings, thing);
    state.isStale = true;

    Notify(thing.entry.name .. ": get out first.", "error");
end

---Handles the vehicles which are to be despawned and had the player in them: unmounts the player, and despawns
---a vehicle once the player has been out of it for 'unmountSettleTime'
---@param player PlayerPuppet
local function DespawnVacated(player)
    local clock = state.clock;

    for index = #state.occupied, 1, -1 do
        local thing = state.occupied[index];

        if not IsPlayerIn(thing, player) then
            thing.playerLeftAt = thing.playerLeftAt or clock;

            if clock - thing.playerLeftAt >= unmountSettleTime then
                table.remove(state.occupied, index);
                DespawnNative(thing);
            end
        elseif not thing.unmountAskedAt then
            local isAsked, problem = pcall(UnmountPlayer, player);

            thing.unmountAskedAt = clock;

            if isAsked then
                Log("the player is unmounted from %s, which is to be despawned.", thing.entry.key);
            else
                LogProblem("the player is not unmounted from %s: %s.", thing.entry.key, tostring(problem));
                KeepOccupied(index);
            end
        else
            thing.playerLeftAt = nil;

            if clock - thing.unmountAskedAt >= unmountTimeout then
                LogProblem("the player is still in %s %d s after the unmount request: it is not despawned.",
                           thing.entry.key, unmountTimeout);
                KeepOccupied(index);
            end
        end
    end
end

---Gives up a thing the game has not made
---@param thing SpawnedThing
local function GiveUp(thing)
    if thing.kind.isNative then
        -- The stub of it is given back to the game
        pcall(DespawnEntity, thing.id);
    end

    LogRefusal("%s has not come in %d s.", thing.entry.key, lateTime);
    Notify(thing.entry.name .. ": did not appear.", "error");
end

---Looks for the things which were asked for and have not come yet, and wakes up the props
local function LookAfter()
    local clock = state.clock;

    for index = #SpawnedThings, 1, -1 do
        local thing = SpawnedThings[index];

        if not thing.foundAt then
            local entity = Find(thing);

            if entity then
                thing.foundAt = clock;

                if thing.kind.isWoken then
                    local isWoken, problem = pcall(WakeNew, thing, entity);

                    if not isWoken then
                        LogProblem("%s is not woken up: %s.", thing.entry.key, tostring(problem));
                    end
                end
            elseif clock - thing.askedAt >= lateTime then
                table.remove(SpawnedThings, index);
                state.isStale = true;
                GiveUp(thing);
            end
        elseif thing.wakeAt and clock >= thing.wakeAt then
            local entity = Find(thing);

            thing.wakeAt = nil;

            if entity then
                pcall(WakeStill, thing, entity);
            end
        end
    end

    for index = #state.unwanted, 1, -1 do
        local thing = state.unwanted[index];
        local entity = Find(thing);

        if entity then
            table.remove(state.unwanted, index);

            pcall(function ()
                exEntitySpawner.Despawn(entity);
            end);
        elseif clock - thing.askedAt >= lateTime then
            table.remove(state.unwanted, index);
        end
    end
end

---@return boolean isPaused Does the game stand still? Nothing comes to the world then.
local function IsGamePaused()
    local isAsked, isPaused = pcall(function ()
        -- Not IsPausedState of the time system: that is the game clock, which quests stop while the game runs
        return GetSingleton("inkMenuScenario"):GetSystemRequestsHandler():IsGamePaused();
    end);

    return isAsked and isPaused == true;
end

---@param text string
---@return string text With no spaces around it
local function Trim(text)
    return (text:gsub("^%s+", ""):gsub("%s+$", ""));
end

---Shows the status of the screen: what was said a moment ago, the thing under the cursor, or what is listed
local function ShowStatus()
    local view = state.widgets;

    if not view then
        return;
    end

    local text = view.baseStatus;
    local hovered = view.hovered;

    if state.message then
        text = state.message;
    elseif hovered and hovered.kind == "cell" and hovered.isHovered and hovered.entry then
        text = hovered.entry.key;
    end

    view.status:SetText(text);
end

---Says something in place of the status for a while
---@param text string
local function SetMessage(text)
    state.message = text;
    state.messageUntil = os.clock() + 3;

    ShowStatus();
end

---Shows how many things there are to take away, and how many wait for the screen to be closed
local function ShowCount()
    local view = state.widgets;

    if not view then
        return;
    end

    local text = string.format("%i spawned", #SpawnedThings);

    if #state.queue > 0 then
        text = string.format("%s, %i queued", text, #state.queue);
    end

    view.count:SetText(text);
end

---@param entry SpawnEntry
---@return string hint What a cell says under the name: what tells the thing from the ones of the same name
local function GetCellHint(entry)
    if not entry.path then
        return entry.hint;
    end

    -- The end of the folder of a prop tells the most about it
    local folders = {};

    for folder in entry.hint:gmatch("[^\\]+") do
        table.insert(folders, folder);
    end

    return table.concat(folders, "\\", math.max(1, #folders - 2));
end

---Shows the picture the game has of the thing in the cell
---@param cell SpawnCell
---@param entry SpawnEntry
---@return boolean isShown False when the game has none
local function ShowIcon(cell, entry)
    local isShown = false;

    -- Which one of the pictures the game has is found once
    if entry.icons and entry.icon ~= false then
        for _, icon in ipairs(entry.icon and { entry.icon } or entry.icons) do
            if Try("showing a picture", SetInkIcon, cell.icon, icon) == true then
                entry.icon = icon;
                isShown = true;
                break;
            end
        end

        if not isShown then
            entry.icon = false;
        end
    end

    if isShown then
        local scale = entry.icon:sub(1, #journalIconPrefix) == journalIconPrefix and journalIconScale or ownIconScale;

        Try("sizing a picture", function ()
            cell.icon:SetScale(Vector2.new({ X = scale, Y = scale }));
        end);
    end

    cell.icon:SetVisible(isShown);

    return isShown;
end

---@param cell SpawnCell
---@param entry SpawnEntry
local function ShowEntry(cell, entry)
    local hasIcon = ShowIcon(cell, entry);
    -- A name of a record is one long word: with spaces in it, it goes on to the next line
    local name = entry.name:gsub("_", " ");

    cell.nameBox:SetVisible(hasIcon);
    cell.titleBox:SetVisible(not hasIcon);

    if hasIcon then
        cell.name:SetText(name);
    else
        cell.title:SetText(name);
    end

    cell.key:SetText(GetCellHint(entry));
end

---Lists the groups of a group which are shown: the ones inside of a group are listed when the group is open
---@param rows SpawnRow[]
---@param node SpawnNode
---@param depth integer
---@param expanded table<string, boolean>
local function AddRows(rows, node, depth, expanded)
    for _, child in ipairs(node.children) do
        table.insert(rows, { node = child, depth = depth });

        if expanded[child.prefix] then
            AddRows(rows, child, depth + 1, expanded);
        end
    end
end

---@param kind SpawnKind
---@param tree SpawnTree? Nothing until the list was read
---@param node SpawnNode? The picked group
---@param query string What is searched for
---@return string
local function GetStatusText(kind, tree, node, query)
    local listState, progress = GetSpawnListState(kind.id);

    if listState == "failed" then
        return "Not read, see menu_mod.log";
    end

    if not tree or not node then
        return string.format("Reading: %i%%", math.floor(progress * 100));
    end

    local place = kind.label;

    if node ~= tree.root then
        place = string.format("%s / %s", kind.label, node.prefix);
    end

    if query == "" then
        return string.format("%s: %i", place, #node.entries);
    end

    if #tree.root.entries == 0 then
        return string.format("'%s': nothing found in %s", query, kind.label);
    end

    return string.format("'%s' in %s: %i", query, place, #node.entries);
end

---Shows what is picked: the lists, the tree of the picked list and a page of the picked group
local function Refresh()
    local view = state.widgets;

    if not view or not screen.view then
        return;
    end

    local kind = GetKind();
    local query = Trim(screen.query);
    local tree = GetSpawnTree(kind.id, query);
    local expanded = state.expanded[kind.id];

    ---@type SpawnRow[]
    local rows = {};
    ---@type SpawnNode?
    local node = nil;

    if tree then
        -- A search may leave nothing of the picked group
        node = tree.nodes[state.selected[kind.id]] or tree.root;

        table.insert(rows, { node = tree.root, depth = 0 });
        AddRows(rows, tree.root, 0, expanded);
    end

    for index, row in ipairs(view.kinds) do
        local other = kinds[index];
        local label = other.label;

        if GetSpawnListState(other.id) == "ready" then
            label = string.format("%s  (%i)", label, #FindSpawnEntries(other.id, query));
        end

        row.text:SetText(label);
        row.isSelected = other == kind;
        UpdateInkHighlight(row);
    end

    local maxScroll = math.max(0, #rows - #view.nodes);
    local scroll = Clamp(state.scroll[kind.id], 0, maxScroll);

    state.scroll[kind.id] = scroll;

    for index, row in ipairs(view.nodes) do
        local shown = rows[scroll + index];

        row.node = shown and shown.node or nil;
        row.isSelected = shown ~= nil and shown.node == node;
        SetInkShown(row, shown ~= nil);

        if shown then
            local label, marker = "All", "";

            if shown.node ~= tree.root then
                label = shown.node.label;
                -- A group with groups inside of it is opened and closed
                marker = #shown.node.children == 0 and "   " or (expanded[shown.node.prefix] and "-  " or "+  ");
            end

            row.text:SetText(string.format("%s%s%s  (%i)", string.rep(layout.indent, shown.depth), marker, label,
                                           #shown.node.entries));
        end

        UpdateInkHighlight(row);
    end

    SetInkShown(view.up, scroll > 0);
    SetInkShown(view.down, scroll < maxScroll);
    UpdateInkHighlight(view.up);
    UpdateInkHighlight(view.down);

    local entries = node and node.entries or {};
    local pageCount = math.max(1, math.ceil(#entries / #view.cells));

    state.page = Clamp(state.page, 1, pageCount);

    local firstIndex = (state.page - 1) * #view.cells;

    for index, cell in ipairs(view.cells) do
        local entry = entries[firstIndex + index];

        cell.entry = entry;
        SetInkShown(cell, entry ~= nil);

        if entry then
            ShowEntry(cell, entry);
        end

        UpdateInkHighlight(cell);
    end

    SetInkShown(view.previous, pageCount > 1);
    SetInkShown(view.next, pageCount > 1);
    UpdateInkHighlight(view.previous);
    UpdateInkHighlight(view.next);
    view.pageText:SetText(pageCount > 1 and string.format("Page %i of %i", state.page, pageCount) or "");

    view.baseStatus = GetStatusText(kind, tree, node, query);

    ShowStatus();
    ShowCount();
end

---Tells how far the lists were read: the screen is filled again when it changes
---@return string
local function GetReadStamp()
    local stamp = "";

    for _, kind in ipairs(kinds) do
        local listState, progress = GetSpawnListState(kind.id);

        stamp = string.format("%s %s %i", stamp, listState, math.floor(progress * 100));
    end

    return stamp;
end

---A cell was clicked: the thing of it is made once the screen is closed
---@param cell SpawnCell
---@param isKept boolean Is the screen left open, for more things?
local function TakeEntry(cell, isKept)
    local entry = cell.entry;

    if not entry then
        return;
    end

    if kindsById[entry.kind].isNative and not IsEntitySpawnable() then
        SetMessage("Vehicles need the native library of the mod");
        return;
    end

    if #state.queue >= maxQueue then
        SetMessage(string.format("%i at once at most", maxQueue));
        return;
    end

    table.insert(state.queue, entry);

    if not isKept and CloseInkScreen(screen) then
        return;
    end

    FlashInkTarget(screen, cell, 0.25);
    SetMessage(string.format("%i queued: Esc spawns", #state.queue));
    ShowCount();
end

---@param target InkTarget
---@param evt inkPointerEvent
local function OnClick(_, target, evt)
    local view = state.widgets;

    if not view then
        return;
    end

    local kind = GetKind();

    if target.kind == "cell" then
        TakeEntry(target, evt:IsShiftDown());
        return;
    end

    if target.kind == "kind" then
        SetSetting("spawnmenu.kind", kinds[target.index].id);
        state.page = 1;
    elseif target.kind == "node" then
        local node = target.node;

        if not node then
            return;
        end

        local expanded = state.expanded[kind.id];

        -- A click opens a group and shows what is in it, one more click closes it
        if node.prefix ~= "" and #node.children > 0 then
            if state.selected[kind.id] == node.prefix and expanded[node.prefix] then
                expanded[node.prefix] = nil;
            else
                expanded[node.prefix] = true;
            end
        end

        state.selected[kind.id] = node.prefix;
        state.page = 1;
    elseif target.kind == "page" then
        state.page = state.page + target.index;
    elseif target.kind == "scroll" then
        state.scroll[kind.id] = state.scroll[kind.id] + target.index * (#view.nodes - 1);
    elseif target.kind == "undo" then
        -- What was not made yet is the last thing which was asked for
        if #state.queue > 0 then
            table.remove(state.queue);
        else
            state.request = Undo;
        end
    elseif target.kind == "despawn" then
        state.queue = {};
        state.request = DespawnAll;
    else
        return;
    end

    Refresh();
end

---@param target InkTarget
---@param isHovered boolean
local function OnHover(_, target, isHovered)
    local view = state.widgets;

    if not view then
        return;
    end

    if isHovered then
        view.hovered = target;
    elseif view.hovered == target then
        view.hovered = nil;
    end

    ShowStatus();
end

---The wheel goes through the tree while the cursor is over it, and through the pages of the grid otherwise
---@param amount number Above zero when the wheel is rolled up
local function OnWheel(_, amount)
    local view = state.widgets;
    local now = os.clock();

    if not view or now - state.wheelAt < wheelPeriod then
        return;
    end

    state.wheelAt = now;

    local step = amount > 0 and -1 or 1;
    local hovered = view.hovered;

    if hovered and (hovered.kind == "node" or hovered.kind == "scroll") then
        local kind = GetKind();

        state.scroll[kind.id] = state.scroll[kind.id] + step * 3;
    else
        state.page = state.page + step;
    end

    Refresh();
end

---What is searched for has changed: every list is shown from its top
local function OnQuery()
    for _, kind in ipairs(kinds) do
        state.selected[kind.id] = "";
        state.scroll[kind.id] = 0;
    end

    state.page = 1;
    state.message = nil;

    Refresh();
end

local function OnClose()
    state.widgets = nil;
    state.message = nil;
end

---Creates a cell of the grid: the picture of a thing with its name under it, or the name alone
---@param panel inkCanvas
---@param index integer
---@return SpawnCell
local function NewCell(panel, index)
    local column = (index - 1) % layout.columns;
    local row = math.floor((index - 1) / layout.columns);
    local box = NewInkCanvas("cell", panel, layout.gridLeft + column * (layout.cellWidth + layout.cellGap),
                             layout.contentTop + row * (layout.cellHeight + layout.cellGap),
                             layout.cellWidth, layout.cellHeight);
    local textWidth = layout.cellWidth - 32;

    -- A thin frame: a bright rectangle with a dark one, a bit smaller, on top of it
    NewInkFill("frame", box, InkColors.blue, 0.3);
    NewInkFill("background", box, InkColors.dark, 0.95, 3);

    ---@type SpawnCell
    local cell = {
        kind = "cell",
        index = index,
        box = box,
        fill = NewInkFill("fill", box, InkColors.blue, 0, 3),
        icon = NewInkIcon("icon", box, layout.cellWidth / 2, 120),
        isSelected = false,
        isHovered = false
    };

    cell.name, cell.nameBox = NewInkLabel("name", box, 16, 232, textWidth, 84, {
        size = 30, color = InkColors.blue, horizontal = "Center", vertical = "Top", wrapWidth = textWidth
    });

    cell.title, cell.titleBox = NewInkLabel("title", box, 16, 24, textWidth, 280, {
        size = 36, color = InkColors.blue, horizontal = "Center", wrapWidth = textWidth
    });

    cell.key = NewInkLabel("key", box, 16, 318, textWidth, 30, {
        size = 22, color = InkColors.white, opacity = 0.4, horizontal = "Center"
    });

    ListenToInkTarget(screen, cell);

    return cell;
end

---Makes the widgets of the screen
---@param panel inkCanvas
local function Build(_, panel)
    local width = InkScreenLayout.width;

    ---@type SpawnMenuWidgets
    local view = { kinds = {}, nodes = {}, cells = {}, baseStatus = "" };

    NewInkSearch(screen, panel, 0, layout.searchTop, layout.kindWidth, layout.searchHeight, maxQueryLength);

    view.status = NewInkLabel("status", panel, layout.statusLeft, 0, layout.hintLeft - layout.statusLeft,
                              layout.headerHeight, { size = 40, color = InkColors.yellow });

    NewInkLabel("hint", panel, layout.hintLeft, 0, width - layout.hintLeft, layout.headerHeight, {
        text = "Click: spawn   |   Shift: queue more   |   Esc: close",
        size = 32, color = InkColors.red, opacity = 0.7, horizontal = "Right"
    });

    for index = 1, #kinds do
        view.kinds[index] = NewInkRow(screen, panel, "kind", index, 0,
                                      layout.contentTop + (index - 1) * (layout.kindHeight + 6),
                                      layout.kindWidth, layout.kindHeight,
                                      { size = 44, color = InkColors.red, upperCase = true, padding = 20 });
    end

    local actionTop = layout.contentTop + #kinds * (layout.kindHeight + 6) + layout.actionGap;
    local actionOptions = { size = 36, color = InkColors.white, padding = 20 };

    actionOptions.text = "Undo";
    NewInkRow(screen, panel, "undo", 0, 0, actionTop, layout.kindWidth, layout.actionHeight, actionOptions);

    actionOptions.text = "Despawn all";
    NewInkRow(screen, panel, "despawn", 0, 0, actionTop + layout.actionHeight + 6, layout.kindWidth,
              layout.actionHeight, actionOptions);

    view.count = NewInkLabel("count", panel, 0, actionTop + 2 * (layout.actionHeight + 6), layout.kindWidth,
                             layout.actionHeight, { size = 30, color = InkColors.white, opacity = 0.6, padding = 20 });

    for index = 1, layout.treeRows do
        view.nodes[index] = NewInkRow(screen, panel, "node", index, layout.treeLeft,
                                      layout.contentTop + (index - 1) * layout.treeRowHeight,
                                      layout.treeWidth, layout.treeRowHeight,
                                      { size = 32, color = InkColors.red, padding = 16 });
    end

    -- What goes through a tree which is longer than its place
    local scrollWidth = (layout.treeWidth - 20) / 2;
    local scrollOptions = { size = 34, color = InkColors.red, horizontal = "Center", upperCase = true };

    scrollOptions.text = "Up";
    view.up = NewInkRow(screen, panel, "scroll", -1, layout.treeLeft, layout.footerTop, scrollWidth,
                        layout.footerHeight, scrollOptions);

    scrollOptions.text = "Down";
    view.down = NewInkRow(screen, panel, "scroll", 1, layout.treeLeft + scrollWidth + 20, layout.footerTop,
                          scrollWidth, layout.footerHeight, scrollOptions);

    for index = 1, layout.columns * layout.rows do
        view.cells[index] = NewCell(panel, index);
    end

    local pageOptions = { size = 38, color = InkColors.red, horizontal = "Center", upperCase = true };

    pageOptions.text = "Previous";
    view.previous = NewInkRow(screen, panel, "page", -1, layout.gridLeft, layout.footerTop,
                              layout.pageButtonWidth, layout.footerHeight, pageOptions);

    pageOptions.text = "Next";
    view.next = NewInkRow(screen, panel, "page", 1, width - layout.pageButtonWidth, layout.footerTop,
                          layout.pageButtonWidth, layout.footerHeight, pageOptions);

    view.pageText = NewInkLabel("page", panel, layout.gridLeft + layout.pageButtonWidth, layout.footerTop,
                                width - layout.gridLeft - layout.pageButtonWidth * 2, layout.footerHeight,
                                { size = 38, color = InkColors.red, horizontal = "Center" });

    state.widgets = view;

    -- The lists are read when the screen is first shown: each of them tells how many things it has
    for _, kind in ipairs(kinds) do
        StartSpawnList(kind.id);
    end

    view.readStamp = GetReadStamp();

    Refresh();
end

screen = NewInkScreen({
    id = feature.id,
    name = feature.name,
    vendorId = "MenuMod.SpawnMenu",
    title = "SPAWN MENU",
    onBuild = Build,
    onClick = OnClick,
    onHover = OnHover,
    onWheel = OnWheel,
    onQuery = OnQuery,
    onClose = OnClose
});

feature.onInit = function ()
    InstallInkScreen(screen);
end

feature.setupHotkeys = function ()
    registerInput("spawnmenu_open", "Spawn menu: open", function (isDown)
        if isDown then
            state.isOpenAsked = true;
        end
    end);

    registerInput("spawnmenu_again", "Spawn menu: spawn again", function (isDown)
        if isDown then
            state.request = SpawnAgain;
        end
    end);

    registerInput("spawnmenu_undo", "Spawn menu: undo", function (isDown)
        if isDown then
            state.request = Undo;
        end
    end);
end

---Follows the screen: what was typed, how far the lists were read, what has changed
local function UpdateScreen()
    UpdateInkScreen(screen);

    local view = state.widgets;

    if not view then
        return;
    end

    if state.message and os.clock() >= state.messageUntil then
        state.message = nil;
        ShowStatus();
    end

    local stamp = GetReadStamp();

    if state.isStale or stamp ~= view.readStamp then
        state.isStale = false;
        view.readStamp = stamp;

        Refresh();
    end
end

feature.onUpdate = function (_, deltaTime)
    UpdateSpawnLists();

    if state.isOpenAsked then
        state.isOpenAsked = false;

        -- The key closes the screen as well, unless it is a letter which is typed into the search
        if not screen.view then
            OpenInkScreen(screen);
        elseif not IsInkScreenTyping(screen) then
            CloseInkScreen(screen);
        end
    end

    local player = Game.GetPlayer();
    local wanted = state.request;

    state.request = nil;

    if player and wanted then
        wanted(player);
    end

    -- After what was asked for is done: the screen shows what is left
    UpdateScreen();

    if not player then
        return;
    end

    -- Nothing comes to a game which stands still, and it does while the screen is open
    if IsInkScreenOpen(screen) or IsGamePaused() then
        return;
    end

    state.clock = state.clock + deltaTime;

    if #state.queue > 0 then
        SpawnQueued(player);
    end

    if #state.occupied > 0 then
        DespawnVacated(player);
    end

    if state.clock >= state.nextLook then
        state.nextLook = state.clock + lookPeriod;

        LookAfter();
    end
end

-- The game of the save has none of the things which were made, and the library should not give their stubs back
-- to a game which is gone
feature.onSessionStart = function ()
    ForgetSpawnedThings();

    state.unwanted = {};
    state.occupied = {};
    state.queue = {};
    state.request = nil;
    state.isOpenAsked = false;

    ResetInkScreen(screen);

    if IsEntitySpawnable() then
        pcall(ForgetSpawnedEntities);
    end
end

-- The mods are reloaded: the menu forgets what it has made, and could not take it away later
feature.onShutdown = function ()
    -- The game is closed, and the world is gone already
    if not Game.GetPlayer() then
        return;
    end

    -- A vehicle the player is in stays in the world: there are no more updates to despawn it on once the player
    -- is out
    RemoveAll();
end

feature.onDraw = function ()
    if not IsEntitySpawnable() then
        DrawWrappedText(Theme.warning, GetModNativeAdvice("what makes vehicles"));
    end

    if ImGui.Button("Open") then
        state.isOpenAsked = true;
    end

    ImGui.SameLine();

    if ImGui.Button("Undo") then
        state.request = Undo;
    end

    ImGui.SameLine();

    if ImGui.Button("Despawn all") then
        state.request = DespawnAll;
    end

    ImGui.SameLine();
    ImGui.AlignTextToFramePadding();
    DrawColoredText(Theme.textDim, string.format("%d spawned", #SpawnedThings));

    local isAboveGround, isAboveGroundChanged = ImGui.Checkbox("Spawn above ground", IsSpawnedAboveGround());

    if isAboveGroundChanged then
        SetSetting("spawnmenu.aboveGround", isAboveGround);
    end

    local height, isHeightChanged = ImGui.SliderFloat("Height", GetAboveGroundHeight(), 0, maxExtraHeight, "%.1f m");

    if isHeightChanged then
        SetSetting("spawnmenu.aboveGroundHeight", height);
    end
end

RegisterFeature("Sandbox", feature);
