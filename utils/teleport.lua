---Teleport of the player, for the features of the Teleport section.
---
---The game moves an object at once (TeleportationFacility), but the world of the new place is streamed in after
---the player has got there: for a moment there is no floor. So the player is kept in place (teleported again on
---every update) until a raycast finds the ground, and the place itself may be picked only then:
--- - "exact": the place is known, the player only waits for its floor;
--- - "surface": only the place on the map is known for sure, the player is put on the surface which is the
---   nearest to the given height;
--- - "near": the player is put some way off the place, where the ground is and nothing stands between the two.
---
---The player who sits in a vehicle goes together with it.

require 'notifications';
require 'utils/log';

---@alias TeleportKind "exact" | "surface" | "near"

---@class TeleportTarget
---@field name string What the place is called in the notification
---@field x number
---@field y number
---@field z number
---@field yaw number? Which way the player faces there, in degrees: the way they face now when it is not given
---@field kind TeleportKind? "exact" when it is not given
---@field distance number? For "near": how far from the place the player is put, in meters

---@class TeleportRequest
---@field title string Title of the notifications
---@field getTarget fun(): TeleportTarget?, string? Asks the game for the place. Without one, the text says why.

---@class TeleportJob
---@field title string
---@field target TeleportTarget
---@field kind TeleportKind
---@field holdX number Where the player is kept
---@field holdY number
---@field holdZ number
---@field yaw number
---@field time number Seconds since the teleport
---@field settledTime number Seconds the place which was found has stayed the same
---@field lastZ number? Height of the surface which was found on the previous update
---@field awayX number? For "near": the way from the place to where the player came from, along the ground
---@field awayY number?

local logSource = "teleport";

---The game casts a ray at the things of one collision group at a time: these two are the walls and the ground
local solidGroups = { "Static", "Terrain" };

---The player is let go after this long, whether the ground was found or not, in seconds
local holdTimeout = 8;

---What was found should stay the same for this long: the world comes in piece by piece
local settleSeconds = 0.4;

---The floor of an exact place is looked for from this high above it and this far below, in meters
local floorAbove = 1;
local floorBelow = 2.5;

---The surfaces of a place on the map are looked for this far above and below the height of the place, and,
---when there is none, between these two heights of the world
local surfaceReach = 80;
local worldTop = 1500;
local worldBottom = -300;

---A surface the player stands on has this much room above it
local headroom = 1.9;

---How far below a surface the next one is looked for, and how many of them at most
local surfaceStep = 0.3;
local maxSurfaces = 40;

---The player is put this high above the surface which was found, a vehicle this high
local playerLift = 0.05;
local vehicleLift = 0.5;

---Eyes of a standing person, above the ground
local eyeHeight = 1.2;

---For "near": the ground is looked for from this high above the place and this far below
local nearAbove = 1.5;
local nearBelow = 4;

---For "near": the turns away from the way the player came from, in degrees, and the parts of the distance
---which are tried when the whole of it leads into a wall
local nearAngles = { 0, 30, -30, 60, -60, 90, -90, 120, -120, 150, -150, 180 };
local nearScales = { 1, 0.66, 0.33 };
local nearMinDistance = 1.5;

---@type TeleportRequest?
local pendingRequest = nil;

---@type TeleportJob?
local job = nil;

---Where the player is, as of the last update
local place = { isKnown = false, x = 0, y = 0, z = 0, yaw = 0 };

---@param fromX number
---@param fromY number
---@param fromZ number
---@param toX number
---@param toY number
---@param toZ number
---@return number? z Height of the nearest thing on the way: nothing when the way is free
local function CastRay(fromX, fromY, fromZ, toX, toY, toZ)
    local from = Vector4.new(fromX, fromY, fromZ, 1);
    local to = Vector4.new(toX, toY, toZ, 1);
    local spatialQueries = Game.GetSpatialQueriesSystem();
    local nearestWay, nearestZ = nil, nil;

    for _, group in ipairs(solidGroups) do
        local isHit, trace = spatialQueries:SyncRaycastByCollisionGroup(from, to, group, false, false);

        if isHit and trace then
            local position = trace.position;
            local way = (position.x - fromX) ^ 2 + (position.y - fromY) ^ 2 + (position.z - fromZ) ^ 2;

            if not nearestWay or way < nearestWay then
                nearestWay, nearestZ = way, position.z;
            end
        end
    end

    return nearestZ;
end

---@param x number
---@param y number
---@param fromZ number
---@param toZ number
---@return number? z Height of the first surface below `fromZ`
local function CastDown(x, y, fromZ, toZ)
    return CastRay(x, y, fromZ, x, y, toZ);
end

---@param x number
---@param y number
---@param topZ number
---@param bottomZ number
---@return number[] surfaces Heights of the surfaces between the two, from the top one down
local function FindSurfaces(x, y, topZ, bottomZ)
    local surfaces = {};
    local fromZ = topZ;

    while #surfaces < maxSurfaces and fromZ > bottomZ do
        local z = CastDown(x, y, fromZ, bottomZ);

        if not z then
            break;
        end

        table.insert(surfaces, z);
        fromZ = z - surfaceStep;
    end

    return surfaces;
end

---@param surfaces number[] From the top one down
---@param wantedZ number
---@return number? z The surface with room to stand on which is the nearest to the wanted height
local function PickSurface(surfaces, wantedZ)
    local best = nil;

    for index, z in ipairs(surfaces) do
        local hasRoom = index == 1 or surfaces[index - 1] - z >= headroom;

        if hasRoom and (not best or math.abs(z - wantedZ) < math.abs(best - wantedZ)) then
            best = z;
        end
    end

    return best;
end

---@param player PlayerPuppet
---@return GameObject object What is moved: the vehicle the player sits in, or the player
---@return boolean isVehicle
local function GetMovedObject(player)
    local vehicle = player:GetMountedVehicle();

    if vehicle then
        return vehicle, true;
    end

    return player, false;
end

---@param player PlayerPuppet
---@param x number
---@param y number
---@param z number Height of the ground, or of the place the player is kept at
---@param yaw number
---@param isOnGround boolean Is it the ground the player is put on? They are put a little above it.
local function Put(player, x, y, z, yaw, isOnGround)
    local object, isVehicle = GetMovedObject(player);

    -- The heights are the ones of a person's feet: a vehicle needs more room under it
    if isVehicle then
        z = z + vehicleLift;
    elseif isOnGround then
        z = z + playerLift;
    end

    Game.GetTeleportationFacility():Teleport(object, Vector4.new(x, y, z, 1), EulerAngles.new(0, 0, yaw));
end

---@param player PlayerPuppet
---@param x number
---@param y number
---@param z number
---@param isOnGround boolean
---@param outcome string For the log
local function Finish(player, x, y, z, isOnGround, outcome)
    local finished = job;

    job = nil;

    if not finished then
        return;
    end

    Put(player, x, y, z, finished.yaw, isOnGround);

    LogDebug(logSource, "%s: %s after %.2f s, at %.2f %.2f %.2f (asked for %.2f %.2f %.2f, %s).", finished.target.name,
             outcome, finished.time, x, y, z, finished.target.x, finished.target.y, finished.target.z, finished.kind);
end

---Yaw of the one who looks along the given direction: with no yaw they look along Y, and it grows to the left
---@param x number
---@param y number
---@return number degrees
local function GetYaw(x, y)
    local atan2 = math.atan2 or math.atan;

    return math.deg(atan2(-x, y));
end

---@param target TeleportTarget
---@param awayX number The way from the place to where the player came from
---@param awayY number
---@return number? x A spot some way off the place: nothing when there is no good one
---@return number? y
---@return number? z Height of the ground there
local function FindSpotNear(target, awayX, awayY)
    for _, scale in ipairs(nearScales) do
        local distance = target.distance * scale;

        if distance >= nearMinDistance then
            for _, angle in ipairs(nearAngles) do
                local turn = math.rad(angle);
                local directionX = awayX * math.cos(turn) - awayY * math.sin(turn);
                local directionY = awayX * math.sin(turn) + awayY * math.cos(turn);
                local x = target.x + directionX * distance;
                local y = target.y + directionY * distance;
                local groundZ = CastDown(x, y, target.z + nearAbove, target.z - nearBelow);

                -- There is ground, room to stand on it, and the place can be seen from there
                if groundZ
                    and not CastRay(x, y, groundZ + 0.2, x, y, groundZ + headroom)
                    and not CastRay(target.x, target.y, target.z + eyeHeight, x, y, groundZ + eyeHeight) then
                    return x, y, groundZ;
                end
            end
        end
    end

    return nil, nil, nil;
end

---@param player PlayerPuppet
---@param deltaTime number
local function ContinueExact(player, deltaTime)
    local floorZ = CastDown(job.holdX, job.holdY, job.holdZ + floorAbove, job.holdZ - floorBelow);

    if floorZ then
        -- A place which is a little under its floor (a rounded number) is taken up to the floor
        if floorZ > job.holdZ then
            Finish(player, job.holdX, job.holdY, floorZ, true, "the floor is there");
        else
            Finish(player, job.holdX, job.holdY, job.holdZ, false, "the floor is there");
        end
    elseif job.time >= holdTimeout then
        Finish(player, job.holdX, job.holdY, job.holdZ, false, "no floor was found");
    end
end

---@param player PlayerPuppet
---@param deltaTime number
local function ContinueSurface(player, deltaTime)
    local target = job.target;
    local surfaceZ = PickSurface(FindSurfaces(target.x, target.y, target.z + surfaceReach, target.z - surfaceReach),
                                 target.z);

    if not surfaceZ then
        -- Nothing around the height of the place: the top surface of the world there
        surfaceZ = FindSurfaces(target.x, target.y, worldTop, worldBottom)[1];
    end

    if surfaceZ and job.lastZ and math.abs(surfaceZ - job.lastZ) < 0.1 then
        job.settledTime = job.settledTime + deltaTime;
    else
        job.settledTime = 0;
    end

    job.lastZ = surfaceZ;

    if surfaceZ and job.settledTime >= settleSeconds then
        Finish(player, target.x, target.y, surfaceZ, true, "a surface was found");
    elseif job.time >= holdTimeout then
        if surfaceZ then
            Finish(player, target.x, target.y, surfaceZ, true, "the surface did not settle");
        else
            Finish(player, job.holdX, job.holdY, job.holdZ, false, "no surface was found");
        end
    end
end

---@param player PlayerPuppet
---@param deltaTime number
local function ContinueNear(player, deltaTime)
    local target = job.target;
    local isLoaded = CastDown(target.x, target.y, target.z + nearAbove, target.z - nearBelow) ~= nil
        or CastDown(job.holdX, job.holdY, target.z + nearAbove, target.z - nearBelow) ~= nil;

    if isLoaded then
        job.settledTime = job.settledTime + deltaTime;
    else
        job.settledTime = 0;
    end

    if isLoaded and job.settledTime >= settleSeconds then
        local x, y, z = FindSpotNear(target, job.awayX, job.awayY);

        if x then
            job.yaw = GetYaw(target.x - x, target.y - y);
            Finish(player, x, y, z, true, "a spot was found");
        else
            -- No room around: the place itself
            local groundZ = CastDown(target.x, target.y, target.z + nearAbove, target.z - nearBelow);

            Finish(player, target.x, target.y, groundZ or target.z, groundZ ~= nil, "no spot around, the place itself");
        end
    elseif job.time >= holdTimeout then
        Finish(player, job.holdX, job.holdY, job.holdZ, false, "the place did not load");
    end
end

local continueByKind = {
    exact = ContinueExact,
    surface = ContinueSurface,
    near = ContinueNear
};

---@param request TeleportRequest
---@param player PlayerPuppet
local function Start(request, player)
    local isAsked, target, reason = pcall(request.getTarget);

    if not isAsked then
        local message = string.format("[MenuMod] %s: could not find the place: %s", logSource, tostring(target));

        print(message);
        spdlog.error(message);
        ShowNotification(CreateNotification(request.title, "Something went wrong. See menu_mod.log", "error"));

        return;
    end

    if not target then
        ShowNotification(CreateNotification(request.title, reason or "There is no such place."));
        return;
    end

    local kind = target.kind or "exact";

    if kind == "near" and (target.distance or 0) < nearMinDistance then
        kind = "exact";
    end

    job = {
        title = request.title,
        target = target,
        kind = kind,
        holdX = target.x,
        holdY = target.y,
        holdZ = target.z,
        yaw = target.yaw or player:GetWorldYaw(),
        time = 0,
        settledTime = 0
    };

    if kind == "surface" then
        job.holdZ = target.z + 1;
    elseif kind == "near" then
        local position = player:GetWorldPosition();
        local awayX, awayY = position.x - target.x, position.y - target.y;
        local length = math.sqrt(awayX * awayX + awayY * awayY);

        if length < 0.5 then
            -- The player stands right there: back the way they look
            local forward = player:GetWorldForward();

            awayX, awayY = -forward.x, -forward.y;
            length = math.max(math.sqrt(awayX * awayX + awayY * awayY), 0.001);
        end

        job.awayX, job.awayY = awayX / length, awayY / length;
        job.holdX = target.x + job.awayX * target.distance;
        job.holdY = target.y + job.awayY * target.distance;
        job.holdZ = target.z + 1;
    end

    Put(player, job.holdX, job.holdY, job.holdZ, job.yaw, false);
    ShowNotification(CreateNotification(request.title, target.name));

    LogDebug(logSource, "%s: asked for %.2f %.2f %.2f (%s), kept at %.2f %.2f %.2f.", target.name, target.x, target.y,
             target.z, kind, job.holdX, job.holdY, job.holdZ);
end

---Asks for a teleport. The game is asked for the place, and the player is moved, on the next update.
---@param title string Title of the notifications
---@param getTarget fun(): TeleportTarget?, string? Returns the place, or nothing and the text which says why
function RequestTeleport(title, getTarget)
    pendingRequest = { title = title, getTarget = getTarget };
end

---Where the player is, as of the last update
---@return number? x Nothing before the first update of a session
---@return number? y
---@return number? z
---@return number? yaw
function GetPlayerPlace()
    if not place.isKnown then
        return nil, nil, nil, nil;
    end

    return place.x, place.y, place.z, place.yaw;
end

---Should be called when a save is loaded: what was going on belongs to the previous session
function ResetTeleport()
    pendingRequest = nil;
    job = nil;
    place.isKnown = false;
end

---Should be called on every update while a save is loaded, by one feature
---@param deltaTime number
function UpdateTeleport(deltaTime)
    local player = Game.GetPlayer();

    if not player then
        return;
    end

    local position = player:GetWorldPosition();

    place.isKnown = true;
    place.x, place.y, place.z, place.yaw = position.x, position.y, position.z, player:GetWorldYaw();

    if pendingRequest then
        local request = pendingRequest;

        pendingRequest = nil;
        job = nil;
        Start(request, player);

        return;
    end

    if not job then
        return;
    end

    local current = job;

    current.time = current.time + (deltaTime or 0);
    continueByKind[current.kind](player, deltaTime or 0);

    -- Still waiting: kept in place, the ground may not be there yet
    if job == current then
        Put(player, current.holdX, current.holdY, current.holdZ, current.yaw, false);
    end
end
