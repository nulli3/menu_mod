require 'features';
require 'settings';
require 'ui/menu';
require 'ui/theme';
require 'ui/widgets';
require 'utils/log';
require 'utils/mod_native';
require 'utils/quaternion';
require 'utils/screen_projection';
require 'utils/spawned_things';

local feature = NewFeature("gravitygun", "Gravity gun");

feature.description = {
    "Gun in hand: hold fire to grab a vehicle, a loose object or a spawned prop, release to drop.",
    "Wheel: distance. Aim (right click): hold to rotate, click to freeze. Throw: 'Gravity gun: throw' in CET bindings.",
    "Guns do not shoot while this is on."
};

feature.needsEnabling = true;

---@class GravityGunKind A kind of things which can be grabbed
---@field name string For the log
---@field minDistance number How close to the camera the wheel can bring the thing, in meters

---@type GravityGunKind
local vehicleKind = { name = "vehicle", minDistance = 4 };

---A loose thing of the world: a box, a barrel, a bin, whatever the physics of the game moves
---@type GravityGunKind
local objectKind = { name = "object", minDistance = 1 };

---What the spawn menu has made and the physics of the game does not move: a bench, a sign, a machine
---@type GravityGunKind
local propKind = { name = "prop", minDistance = 1.5 };

---How far from the camera something can be grabbed, and how far the wheel can push it, in meters
local pickDistance = 100;
local maxDistance = 60;

---A notch of the wheel moves the thing by this share of how far away it is, and not by less than this many meters
local reachShare = 0.1;
local minReachStep = 0.25;

---What is held is moved by the physics of the game, so it is not put anywhere: on every update it is given
---the speed which takes it to its place, this many meters per second for a meter of the way (and no more than
---the limit), and the turn which takes it to the way it should be turned, this many radians per second for
---a radian (and no more than the limit). The game has nothing for that, the native library of the mod does it
---(SetVehicleVelocity, SetBodyVelocity). What the game has is a push, and a vehicle takes no more of them
---in a second than what holds 660 kg in the air (PhysicalImpulseEvent).
local carryPull = 5;
local carrySpeed = 40;
local turnPull = 5;
local turnSpeed = 10;

---What the throw strength of 1 means, in meters per second
local throwSpeed = 9;

---The aim button turns what is held while it is down. Let go no later than this after it went down, in seconds,
---it was clicked: what is held is frozen where it is. The physics of the game does not move a frozen thing,
---and what runs into it is still stopped by it, until it is grabbed again (FreezeVehicle, FreezeBody).
local freezeClickTime = 0.25;

---A loose thing is no object for the scripts of the game, so it is looked for with rays, which the game casts
---at the things of one group at a time (the groups and what answers to which are in
---'engine\physics\collision_presets.json' of the game). These groups have what the physics may move: props,
---what breaks and what is left of it. Doors, lifts and machines answer to them as well: the native library
---tells if the thing is one the physics moves on its own.
local looseGroups = { "Dynamic", "Destructible", "Debris" };

---The things of these groups are what the world is made of: nothing is grabbed through them
local solidGroups = { "Static", "Terrain" };

---The bodies of vehicles answer to this group, and to none of the above
local vehicleGroup = "Vehicle";

---What lies on something sinks into it a little: a loose thing is not behind a solid one while it is no more than
---this further away, in meters
local solidMargin = 0.1;

---A part of a vehicle may answer to a group of loose things. The thing is the vehicle itself when it is no further
---than this from where the vehicle is, in meters: nothing else can be there.
local vehicleBodyReach = 1.5;

---A prop the physics does not move is no thing for the rays either. The one which is the nearest to where
---the player looks is taken: no further than this from the middle of the view, in meters, and no further than this
---behind what the world is made of there (the prop itself is, and it is counted from where its middle is).
local propReach = 2;
local propDepth = 4;

---What the physics does not move has no speed to be given: it is put where it is held on every update. By the next
---one it should be where it was put, give or take this many meters. When it was not for this many updates in a row
---while the player kept the view still, it does not follow.
local placedSlack = 0.5;
local placedMisses = 20;

---The game marks things with an outline of one of its colours. This one is the yellow of what a job is about.
local outlineColor = 5;

---A loose thing is no object the game can mark, so the mod draws a frame around it: the lines, the dark ones
---under them, and how long the frame of the last update stays on the screen, in seconds (updates stop while
---a save is being loaded)
local frameColor = Theme.accent;
local frameShadowColor = { 0, 0, 0, 0.7 };
local frameLifetime = 0.2;

---The corners of a box are numbered from 0: the first bit tells if the corner is the far one along X, the second
---one along Y, the third one along Z. These pairs of corners are the edges.
local frameEdges = {
    { 0, 1 }, { 2, 3 }, { 4, 5 }, { 6, 7 },
    { 0, 2 }, { 1, 3 }, { 4, 6 }, { 5, 7 },
    { 0, 4 }, { 1, 5 }, { 2, 6 }, { 3, 7 }
};

local minStrength = 1;
local maxStrength = 10;

---@return number
local function GetStrength()
    return math.max(minStrength, math.min(maxStrength, GetSettingFloat("gravitygun.strength", 3)));
end

feature.getSettingsDescription = function ()
    return string.format("Throw strength: %.1f", GetStrength());
end

---Grid sizes the position of the held object can snap to, in meters, and angle steps its rotation can snap to,
---in degrees
local gridSizes = { 0.1, 0.25, 0.5, 1, 2, 4 };
local angleSteps = { 5, 15, 30, 45, 90 };

---@param values number[]
---@param value number
---@return integer index Index of the list value nearest to the given one
local function GetNearestIndex(values, value)
    local nearest = 1;

    for index, other in ipairs(values) do
        if math.abs(other - value) < math.abs(values[nearest] - value) then
            nearest = index;
        end
    end

    return nearest;
end

---@return boolean isAroundWorldAxes Tells if the aim button rotates the held object around world axes instead of
---the axes of the view
local function IsRotatedAroundWorldAxes()
    return GetSettingBool("gravitygun.worldAxes", false);
end

---@return boolean isKept Tells if the held object keeps its world rotation while the player looks around, instead
---of rotating with the view
local function IsRotationKept()
    return GetSettingBool("gravitygun.keepRotation", false);
end

---@return boolean
local function IsPositionSnapped()
    return GetSettingBool("gravitygun.snapPosition", false);
end

---@return boolean
local function IsRotationSnapped()
    return GetSettingBool("gravitygun.snapRotation", false);
end

---@return integer index Index of the picked grid size in 'gridSizes'
local function GetGridIndex()
    return GetNearestIndex(gridSizes, GetSettingFloat("gravitygun.gridSize", 0.5));
end

---@return integer index Index of the picked angle step in 'angleSteps'
local function GetAngleIndex()
    return GetNearestIndex(angleSteps, GetSettingFloat("gravitygun.angleStep", 45));
end

---@param value number
---@param step number
---@return number value The nearest multiple of the step
local function Snap(value, step)
    return math.floor(value / step + 0.5) * step;
end

---What the gun does is told only while the debug log is on
---@param message string
local function Log(message)
    LogDebug("gravitygun", message);
end

---What has gone wrong is always told
---@param message string
local function LogProblem(message)
    spdlog.error("[MenuMod] gravitygun: " .. message);
end

---@class GravityGunPlacer What puts a thing the physics does not move where it is held
---@field name string For the log
---@field put fun(entity: Entity, x: number, y: number, z: number, turn: GravityGunTurn) Raises an error when it
---does not

---@class GravityGunTarget Something which can be grabbed
---@field kind GravityGunKind
---@field entity Entity? The vehicle or the prop
---@field placer GravityGunPlacer? What puts a prop
---@field trace TraceResult? What the ray has hit when it is a loose thing: the native library knows the thing by it
---@field mass number? What a loose thing weighs, in kilograms
---@field x number? Where a loose thing is
---@field y number?
---@field z number?
---@field way number How far from the camera it is, in meters: a vehicle is counted from where it is, and a loose
---thing from where the ray has hit it

---@class GravityGunTurn How something is turned (see utils/quaternion.lua)
---@field x number
---@field y number
---@field z number
---@field w number

---@class GravityGunGrip What is held. Its position is kept in camera space: it stays where it was on the screen
---when it was grabbed. Its rotation is kept in camera space too (it shows the same side as the view turns), or
---in world space when 'Keeps its rotation' is picked. Snapping is applied to what the object is asked to do
---and not to what is stored here, so mouse movement smaller than a grid step still adds up.
---@field kind GravityGunKind
---@field entityId EntityID? The vehicle or the prop
---@field isOutlined boolean? Set when the game has marked it with an outline
---@field placer GravityGunPlacer? What puts it where it is held, when the physics does not move it: a prop, and
---a vehicle the native library gives no speed to (an AV)
---@field startX number? Where it was when it was grabbed
---@field startY number?
---@field startZ number?
---@field putX number? Where it was put on the last update
---@field putY number?
---@field putZ number?
---@field misses integer? How many updates in a row it was not where it was put
---@field isFollowing boolean? Set once it was seen where it was put, away from where it was grabbed
---@field trace TraceResult? The loose thing (GravityGunTarget)
---@field distance number How far ahead of the camera it is held, in meters
---@field aside number How far to the right of the middle of the view
---@field above number How far above it
---@field turn GravityGunTurn? Its rotation, in camera space or in world space (isTurnInWorld): nothing when the game
---does not tell how it is turned, and then it is only kept from turning
---@field isTurnInWorld boolean? Set when 'turn' is a world rotation, not a rotation in camera space
---@field corners number[]? The corners of the box a loose thing was in when it was grabbed, counted from the thing
---and turned back with it: three numbers for each of the eight

---@type GravityGunGrip?
local grip = nil;

---What the player has asked for since the last update: the game is dealt with there
local input = {
    ---The fire button is down, and it went down since the last update
    isFireHeld = false,
    isFirePressed = false,
    ---The aim button is down, and when it went down (os.clock)
    isTurnHeld = false,
    turnHeldSince = 0,
    ---The aim button was clicked: what is held is to be frozen
    isFreezeAsked = false,
    ---Notches of the wheel: away from the player is more
    reach = 0,
    isThrowAsked = false
};

local state = {
    ---Tells if the game has what moves vehicles and loose things. It is known after the first update since the mod
    ---was loaded: that is where the game can be asked about things.
    ---@type boolean?
    isVehicleMovable = nil,
    ---@type boolean?
    isBodyMovable = nil,
    ---Tells if the player has a gun in their hands which is the gravity gun now: it does not shoot
    isArmed = false,
    ---Tells if the native library was asked to keep the view still, and was not asked to let it go since
    isViewHeld = false,
    ---What the game was never seen to refuse is told to the log once when it does
    isRayProblemLogged = false,
    isPropProblemLogged = false,
    isWeaponProblemLogged = false,
    isOutlineProblemLogged = false
};

---Where the corners of the frame are on the screen: two numbers for each of the eight, false for a corner which
---is behind the camera
local frame = { time = 0, thickness = 1 };

---The game tells about these to those who have asked: the fire and the aim buttons, and the wheel (it is what
---changes the weapon)
local listenedActions = { "RangedAttack", "RangedADS", "NextWeapon", "PreviousWeapon" };

---@param action ListenerAction
local function HandleAction(action)
    local actionType = action:GetType(action).value;
    local isPressed = actionType == "BUTTON_PRESSED";

    if not isPressed and actionType ~= "BUTTON_RELEASED" then
        return;
    end

    local name = Game.NameToString(action:GetName(action));

    if name == "RangedAttack" then
        input.isFireHeld = isPressed;
        input.isFirePressed = input.isFirePressed or isPressed;
    elseif name == "RangedADS" then
        local now = os.clock();

        -- Let go soon after it went down, the button was clicked, and not held to turn something
        if isPressed then
            input.turnHeldSince = now;
        elseif input.isTurnHeld and now - input.turnHeldSince <= freezeClickTime then
            input.isFreezeAsked = true;
        end

        input.isTurnHeld = isPressed;
    elseif isPressed and name == "NextWeapon" then
        input.reach = input.reach + 1;
    elseif isPressed and name == "PreviousWeapon" then
        input.reach = input.reach - 1;
    end
end

---@param player PlayerPuppet
local function ListenToActions(player)
    for _, action in ipairs(listenedActions) do
        -- Unregistering first, so the same action never comes twice
        player:UnregisterInputListener(player, action);
        player:RegisterInputListener(player, action);
    end
end

local function ResetInput()
    input.isFireHeld, input.isFirePressed, input.isTurnHeld = false, false, false;
    input.reach = 0;
    input.isThrowAsked, input.isFreezeAsked = false, false;
end

feature.onInit = function ()
    Observe("PlayerPuppet", "OnAction",
    ---@param action ListenerAction
    function (_, action)
        if feature.enabled then
            HandleAction(action);
        end
    end);

    -- The game asks these when it decides what a weapon and the hands do. A gun which is the gravity gun
    -- does not shoot: every way of shooting asks the first one, and one which is charged starts with the second.
    Override("WeaponTransition", "ShouldShoot", function (_, scriptInterface, wrapped)
        if state.isArmed then
            return false;
        end

        return wrapped(scriptInterface);
    end);

    Override("ChargeDecisions", "EnterCondition", function (_, stateContext, scriptInterface, wrapped)
        if state.isArmed then
            return false;
        end

        return wrapped(stateContext, scriptInterface);
    end);

    -- While something is held, the wheel does not change the weapon and the aim button does not aim
    Override("UpperBodyEventsTransition", "UpdateSwitchItem",
    function (_, timeDelta, stateContext, scriptInterface, wrapped)
        if grip then
            return false;
        end

        return wrapped(timeDelta, stateContext, scriptInterface);
    end);

    Override("AimingStateDecisions", "EnterCondition", function (_, stateContext, scriptInterface, wrapped)
        if grip then
            return false;
        end

        return wrapped(stateContext, scriptInterface);
    end);
end

feature.setupHotkeys = function ()
    registerInput("gravitygun_throw", "Gravity gun: throw", function (isDown)
        if isDown and feature.enabled then
            input.isThrowAsked = true;
        end
    end);
end

---@param first EntityID
---@param second EntityID
---@return boolean
local function IsSameEntity(first, second)
    return tostring(first.hash) == tostring(second.hash);
end

---@param weapon WeaponObject
---@return boolean
local function AskIfRanged(weapon)
    return weapon:IsRanged() == true;
end

---@param player PlayerPuppet
---@return boolean isArmed Tells if the player has a gun in their hands, and there is something it could grab
local function IsArmed(player)
    if not state.isVehicleMovable and not state.isBodyMovable then
        return false;
    end

    local weapon = player:GetActiveWeapon();

    if not weapon then
        return false;
    end

    -- The game has more than one function of this name, and Cyber Engine Tweaks has to tell them apart
    local isAnswered, isRanged = pcall(AskIfRanged, weapon);

    if not isAnswered then
        if not state.isWeaponProblemLogged then
            state.isWeaponProblemLogged = true;
            LogProblem("the game does not tell if the weapon is a gun, so any weapon will do: " .. tostring(isRanged));
        end

        return true;
    end

    return isRanged;
end

---Marks an object of the game with an outline of the game, or takes the outline away
---@param vehicle GameObject
---@param isShown boolean
local function ShowOutline(vehicle, isShown)
    local visionSystem = Game.GetVisionModeSystem();

    if isShown then
        local appearance = VisionAppearance.new();

        appearance.outline = outlineColor;

        visionSystem:ForceVisionAppearance(vehicle, appearance, 0);
    else
        visionSystem:CancelForceVisionAppearance(vehicle, 0);
    end
end

---@param vehicle GameObject
---@param isShown boolean
local function SetOutline(vehicle, isShown)
    -- A thing is held and let go whatever comes of the outline
    local isSucceeded, problem = pcall(ShowOutline, vehicle, isShown);

    if not isSucceeded and not state.isOutlineProblemLogged then
        state.isOutlineProblemLogged = true;
        LogProblem("the game does not outline what is held: " .. tostring(problem));
    end
end

---Lets go of what is held. The physics of the game moves it on: it keeps the speed it had.
---@param entity Entity? The vehicle or the prop which is held, when it is one and it is still there
local function Release(entity)
    if entity and grip and grip.isOutlined then
        SetOutline(entity, false);
    end

    grip = nil;
    frame.time = 0;
end

---The game puts what is an object for its scripts: a vehicle, a device
---@type GravityGunPlacer
local gamePlacer = {
    name = "the game",
    put = function (entity, x, y, z, turn)
        local angles = GetSingleton("Quaternion"):ToEulerAngles(Quaternion.new(turn.x, turn.y, turn.z, turn.w));

        Game.GetTeleportationFacility():Teleport(entity, Vector4.new(x, y, z, 1), angles);
    end
};

---The native library of the mod puts any entity
---@type GravityGunPlacer
local nativePlacer = {
    name = "the native library of the mod",
    put = function (entity, x, y, z, turn)
        if not SetEntityTransform(entity, x, y, z, turn.x, turn.y, turn.z, turn.w) then
            error("it does not take the entity", 0);
        end
    end
};

---@param entity Entity
---@return GravityGunPlacer? placer What puts the thing where it is held: nothing when nothing does
local function GetPlacer(entity)
    if entity:IsA("gameObject") then
        return gamePlacer;
    end

    return IsEntityPlaceable() and nativePlacer or nil;
end

---From now on what is held is put where it is held, and is given no speed
---@param placer GravityGunPlacer
local function StartPlacing(placer)
    grip.placer = placer;
    grip.putX, grip.putY, grip.putZ = nil, nil, nil;
    grip.misses = 0;
    grip.isFollowing = false;
end

---Lets go of what is held when the game is not asked about things on every update anymore
local function ReleaseAnything()
    if not grip then
        return;
    end

    Release(grip.entityId and Game.FindEntityByID(grip.entityId) or nil);
end

---Has the game give up a vehicle of its traffic, so it goes where the speed it is given takes it
---@param vehicle VehicleObject
local function FreeVehicle(vehicle)
    if not vehicle:IsCrowdVehicle() then
        return;
    end

    if TakeVehicleFromTraffic(vehicle) then
        Log("the vehicle is taken from the traffic.");
    else
        LogProblem("the native library of the mod does not take the vehicle from the traffic.");
    end
end

---@param projection ScreenProjection
---@param group string The group of things the ray is cast at
---@return TraceResult? trace What the ray from the camera has hit, when it has hit something
---@return number? way How far from the camera that is, in meters
local function CastRay(projection, group)
    local from = Vector4.new(projection.x, projection.y, projection.z, 1);
    local to = Vector4.new(
        projection.x + projection.forwardX * pickDistance,
        projection.y + projection.forwardY * pickDistance,
        projection.z + projection.forwardZ * pickDistance,
        1);
    local isHit, trace = Game.GetSpatialQueriesSystem():SyncRaycastByCollisionGroup(from, to, group, false, false);

    if not isHit or not trace then
        return nil, nil;
    end

    local position = trace.position;
    local wayX, wayY, wayZ = position.x - projection.x, position.y - projection.y, position.z - projection.z;

    return trace, math.sqrt(wayX * wayX + wayY * wayY + wayZ * wayZ);
end

---@param vehicle VehicleObject
---@param x number Where a loose thing is
---@param y number
---@param z number
---@return boolean isBody Tells if the thing is the vehicle itself
local function IsBodyOf(vehicle, x, y, z)
    local position = vehicle:GetWorldPosition();
    local wayX, wayY, wayZ = x - position.x, y - position.y, z - position.z;

    return wayX * wayX + wayY * wayY + wayZ * wayZ < vehicleBodyReach * vehicleBodyReach;
end

---@param player PlayerPuppet
---@param projection ScreenProjection
---@param vehicle GravityGunTarget? The vehicle the player looks at, when they look at one
---@return GravityGunTarget? target The loose thing the player looks at, when it is what they look at: it is
---the first thing on the way, and the physics moves it on its own
local function PickObject(player, projection, vehicle)
    ---@type TraceResult?
    local trace = nil;
    local way = math.huge;

    for _, group in ipairs(looseGroups) do
        local groupTrace, groupWay = CastRay(projection, group);

        if groupTrace and groupWay < way then
            trace, way = groupTrace, groupWay;
        end
    end

    if not trace then
        return nil;
    end

    for _, group in ipairs(solidGroups) do
        local _, solidWay = CastRay(projection, group);

        if solidWay and solidWay + solidMargin < way then
            return nil;
        end
    end

    local ownVehicle = player:GetMountedVehicle();

    if vehicle then
        local vehicleWay = vehicle.way;

        -- The ray tells how far away the side of the vehicle is. From the inside of another vehicle it tells
        -- of that one, so the vehicle is counted from where it is then.
        if not ownVehicle then
            local _, sideWay = CastRay(projection, vehicleGroup);

            vehicleWay = math.min(vehicleWay, sideWay or vehicleWay);
        end

        if vehicleWay < way then
            return nil;
        end
    end

    local x, y, z, mass = GetBodyPlace(trace);

    if not x then
        return nil;
    end

    if (vehicle and IsBodyOf(vehicle.entity, x, y, z)) or (ownVehicle and IsBodyOf(ownVehicle, x, y, z)) then
        return nil;
    end

    return { kind = objectKind, trace = trace, mass = mass, x = x, y = y, z = z, way = way };
end

---@param player PlayerPuppet
---@param projection ScreenProjection
---@return GravityGunTarget? target The vehicle the player looks at, when there is one
local function PickVehicle(player, projection)
    local targetingSystem = Game.GetTargetingSystem();

    -- What is seen comes first, then whatever is under the crosshair: the scanner of the game asks the same way
    local object = targetingSystem:GetLookAtObject(player, true, true)
        or targetingSystem:GetLookAtObject(player, false, false);

    -- Somebody who sits in a vehicle stays in it, so the vehicle is taken
    if object and object:IsA("NPCPuppet") then
        object = Game['GetMountedVehicle;GameObject'](object);
    end

    if not object or not object:IsA("vehicleBaseObject") then
        return nil;
    end

    local ownVehicle = player:GetMountedVehicle();

    if ownVehicle and IsSameEntity(ownVehicle:GetEntityID(), object:GetEntityID()) then
        return nil;
    end

    local position = object:GetWorldPosition();
    local wayX, wayY, wayZ = position.x - projection.x, position.y - projection.y, position.z - projection.z;

    return { kind = vehicleKind, entity = object, way = math.sqrt(wayX * wayX + wayY * wayY + wayZ * wayZ) };
end

---@param projection ScreenProjection
---@return GravityGunTarget? target The prop of the spawn menu the player looks at, when there is one which can
---be put where it is held: the one which is the nearest to the middle of the view
local function PickProp(projection)
    ---@type Entity?
    local nearest = nil;
    local nearestOff, nearestWay = propReach, 0;

    -- Nothing is taken from far behind what the world is made of
    local limit = pickDistance;

    for _, group in ipairs(solidGroups) do
        local _, solidWay = CastRay(projection, group);

        if solidWay then
            limit = math.min(limit, solidWay + propDepth);
        end
    end

    for _, thing in ipairs(SpawnedThings) do
        local entity = thing.kind.id == "prop" and thing.foundAt and Game.FindEntityByID(thing.id) or nil;

        if entity then
            local position = entity:GetWorldPosition();
            local wayX, wayY, wayZ = position.x - projection.x, position.y - projection.y, position.z - projection.z;
            local way = wayX * projection.forwardX + wayY * projection.forwardY + wayZ * projection.forwardZ;
            local off = math.sqrt(math.max(wayX * wayX + wayY * wayY + wayZ * wayZ - way * way, 0));

            if way > 0 and way <= limit and off < nearestOff then
                nearest, nearestOff, nearestWay = entity, off, way;
            end
        end
    end

    local placer = nearest and GetPlacer(nearest);

    if not placer then
        return nil;
    end

    return { kind = propKind, entity = nearest, placer = placer, way = nearestWay };
end

---@param player PlayerPuppet
---@param projection ScreenProjection
---@return GravityGunTarget? target What the player looks at, when it can be grabbed: a loose thing which is
---in front of everything else, or the vehicle, or a prop of the spawn menu when it is neither
local function Pick(player, projection)
    local vehicle = state.isVehicleMovable and PickVehicle(player, projection) or nil;

    ---@type GravityGunTarget?
    local object = nil;

    if state.isBodyMovable then
        -- Vehicles are grabbed whatever comes of the rays
        local succeeded, found = pcall(PickObject, player, projection, vehicle);

        if succeeded then
            object = found;
        elseif not state.isRayProblemLogged then
            state.isRayProblemLogged = true;
            LogProblem("loose objects could not be looked for: " .. tostring(found));
        end
    end

    if object or vehicle then
        return object or vehicle;
    end

    if #SpawnedThings == 0 then
        return nil;
    end

    local succeeded, prop = pcall(PickProp, projection);

    if not succeeded then
        if not state.isPropProblemLogged then
            state.isPropProblemLogged = true;
            LogProblem("spawned props could not be looked for: " .. tostring(prop));
        end

        return nil;
    end

    return prop;
end

---@param wayX number The way to the place, in meters
---@param wayY number
---@param wayZ number
---@return number x The speed which takes something to its place, in meters per second
---@return number y
---@return number z
local function GetCarrySpeed(wayX, wayY, wayZ)
    local way = math.sqrt(wayX * wayX + wayY * wayY + wayZ * wayZ);
    local pull = math.min(carryPull, carrySpeed / math.max(way, 0.001));

    return wayX * pull, wayY * pull, wayZ * pull;
end

---@param x number How something is turned
---@param y number
---@param z number
---@param w number
---@param wanted GravityGunTurn How it should be turned
---@return number x The turn which takes it there, in radians per second around each axis of the world
---@return number y
---@return number z
local function GetCarrySpin(x, y, z, w, wanted)
    local wayX, wayY, wayZ = GetRotationBetween(x, y, z, w, wanted.x, wanted.y, wanted.z, wanted.w);
    local way = math.sqrt(wayX * wayX + wayY * wayY + wayZ * wayZ);
    local pull = math.min(turnPull, turnSpeed / math.max(way, 0.001));

    return wayX * pull, wayY * pull, wayZ * pull;
end

---@param projection ScreenProjection
---@return number x How the camera is turned
---@return number y
---@return number z
---@return number w
local function GetCameraTurn(projection)
    return GetAxesQuaternion(projection.rightX, projection.rightY, projection.rightZ,
                             projection.forwardX, projection.forwardY, projection.forwardZ);
end

---Converts the stored rotation of the held object between camera space and world space when the 'LOOKING AROUND'
---option does not match the space it is stored in: right after a grab, or when the option changes during a hold
---@param projection ScreenProjection
local function MatchTurnSpace(projection)
    local turn = grip.turn;
    local isInWorld = IsRotationKept();

    if not turn or (grip.isTurnInWorld == true) == isInWorld then
        return;
    end

    local cameraX, cameraY, cameraZ, cameraW = GetCameraTurn(projection);

    -- world = camera * local, so local = inverse of camera * world
    if not isInWorld then
        cameraX, cameraY, cameraZ = -cameraX, -cameraY, -cameraZ;
    end

    turn.x, turn.y, turn.z, turn.w = MultiplyQuaternions(cameraX, cameraY, cameraZ, cameraW,
                                                         turn.x, turn.y, turn.z, turn.w);
    grip.isTurnInWorld = isInWorld;
end

---@param frameX number Rotation of a reference frame
---@param frameY number
---@param frameZ number
---@param frameW number
---@param x number A rotation expressed in that frame
---@param y number
---@param z number
---@param w number
---@return number x The same rotation expressed in the frame's parent: frame * rotation * inverse of frame
---@return number y
---@return number z
---@return number w
local function ChangeRotationFrame(frameX, frameY, frameZ, frameW, x, y, z, w)
    x, y, z, w = MultiplyQuaternions(frameX, frameY, frameZ, frameW, x, y, z, w);

    return MultiplyQuaternions(x, y, z, w, -frameX, -frameY, -frameZ, frameW);
end

---@param trace TraceResult The loose thing
---@param x number Where it is
---@param y number
---@param z number
---@param turnX number How it is turned
---@param turnY number
---@param turnZ number
---@param turnW number
---@return number[]? corners The corners of the box it is in, counted from the thing and turned back with it:
---they stay the same however it is moved and turned afterwards. Nothing when the game does not tell the box.
local function GetCorners(trace, x, y, z, turnX, turnY, turnZ, turnW)
    local minX, minY, minZ, maxX, maxY, maxZ = GetBodyBox(trace);

    if not minX then
        return nil;
    end

    local corners = {};

    for corner = 0, 7 do
        local cornerX = (corner % 2 >= 1) and maxX or minX;
        local cornerY = (corner % 4 >= 2) and maxY or minY;
        local cornerZ = (corner >= 4) and maxZ or minZ;
        local ownX, ownY, ownZ = RotateVector(-turnX, -turnY, -turnZ, turnW, cornerX - x, cornerY - y, cornerZ - z);

        corners[corner * 3 + 1], corners[corner * 3 + 2], corners[corner * 3 + 3] = ownX, ownY, ownZ;
    end

    return corners;
end

---Counts where the frame around a loose thing is on the screen: it is drawn in the screen hook
---@param projection ScreenProjection
---@param corners number[] GetCorners
---@param x number Where the thing is now
---@param y number
---@param z number
---@param turnX number How it is turned now
---@param turnY number
---@param turnZ number
---@param turnW number
local function UpdateFrame(projection, corners, x, y, z, turnX, turnY, turnZ, turnW)
    for corner = 0, 7 do
        local wayX, wayY, wayZ = RotateVector(turnX, turnY, turnZ, turnW, corners[corner * 3 + 1],
                                              corners[corner * 3 + 2], corners[corner * 3 + 3]);
        local screenX, screenY = ProjectToScreen(projection, x + wayX, y + wayY, z + wayZ);

        frame[corner * 2 + 1], frame[corner * 2 + 2] = screenX or false, screenY or false;
    end

    frame.thickness = math.max(1, math.floor(projection.height / 720 + 0.5));
    frame.time = os.clock();
end

---@param player PlayerPuppet
---@param projection ScreenProjection
local function Grab(player, projection)
    local target = Pick(player, projection);

    if not target then
        return;
    end

    local kind = target.kind;
    local x, y, z = target.x, target.y, target.z;
    local turnX, turnY, turnZ, turnW = nil, nil, nil, nil;

    -- The aim button which was down before keeps aiming: it turns the thing once it is pressed again
    input.isTurnHeld = false;

    local entity = target.entity;

    if entity then
        local position, turn = entity:GetWorldPosition(), entity:GetWorldOrientation();

        x, y, z = position.x, position.y, position.z;

        if turn then
            turnX, turnY, turnZ, turnW = NormalizeQuaternion(turn.i, turn.j, turn.k, turn.r);
        end
    else
        turnX, turnY, turnZ, turnW = GetBodyTurn(target.trace);
    end

    local wayX, wayY, wayZ = x - projection.x, y - projection.y, z - projection.z;

    grip = {
        kind = kind,
        distance = wayX * projection.forwardX + wayY * projection.forwardY + wayZ * projection.forwardZ,
        aside = wayX * projection.rightX + wayY * projection.rightY + wayZ * projection.rightZ,
        above = wayX * projection.upX + wayY * projection.upY + wayZ * projection.upZ,
        startX = x,
        startY = y,
        startZ = z
    };

    if turnX then
        grip.turn = { x = turnX, y = turnY, z = turnZ, w = turnW };
        grip.isTurnInWorld = true;

        MatchTurnSpace(projection);
    end

    if entity then
        grip.entityId = entity:GetEntityID();

        if kind == vehicleKind then
            Log(string.format("a vehicle is grabbed (%s, %.0f kg, %.1f m ahead).",
                              tostring(entity:GetClassName().value), entity:GetTotalMass(), grip.distance));

            FreeVehicle(entity);
        else
            StartPlacing(target.placer);

            Log(string.format("a prop is grabbed (%s, %.1f m ahead, %s puts it).",
                              tostring(entity:GetClassName().value), grip.distance, target.placer.name));
        end

        -- The game marks only what is an object for its scripts
        if entity:IsA("gameObject") then
            grip.isOutlined = true;
            SetOutline(entity, true);
        end
    else
        grip.trace = target.trace;

        -- A thing the game does not tell the turn of gets a frame which is not turned
        grip.corners = GetCorners(target.trace, x, y, z, turnX or 0, turnY or 0, turnZ or 0, turnW or 1);

        Log(string.format("an object is grabbed (%.1f kg, %.1f m ahead%s%s).", target.mass, grip.distance,
                          turnX and "" or ", the game does not tell how it is turned",
                          grip.corners and "" or ", the game does not tell its box"));
    end
end

---@param vehicle Entity? The vehicle or the prop which is held, when it is one
---@param isThrown boolean
---@param projection ScreenProjection
local function LetGo(vehicle, isThrown, projection)
    local kind = grip.kind;

    -- Nothing moves on what was put where it is: it stays there
    if grip.placer then
        Release(vehicle);
        Log(string.format("the %s is left where it is.", kind.name));

        return;
    end

    if isThrown then
        local speed = GetStrength() * throwSpeed;
        local x, y, z = projection.forwardX * speed, projection.forwardY * speed, projection.forwardZ * speed;

        if vehicle then
            SetVehicleVelocity(vehicle, x, y, z);

        -- It keeps turning the way it did
        elseif not SetBodyVelocity(grip.trace, x, y, z) then
            Log("the object is not there anymore.");
        end
    end

    Release(vehicle);

    Log(string.format("the %s is %s.", kind.name, isThrown and "thrown" or "dropped"));
end

---Leaves what is held where it is, frozen: it is dropped when the native library does not freeze it
---@param vehicle Entity? The vehicle or the prop which is held, when it is one
local function Freeze(vehicle)
    local kind = grip.kind;
    local isFrozen;

    -- What was put where it is stays there by itself
    if grip.placer then
        Release(vehicle);
        Log(string.format("the %s is left where it is.", kind.name));

        return;
    end

    if vehicle then
        isFrozen = FreezeVehicle(vehicle);
    else
        isFrozen = FreezeBody(grip.trace);
    end

    Release(vehicle);

    if isFrozen then
        Log(string.format("the %s is frozen.", kind.name));
    else
        LogProblem(string.format("the native library of the mod does not freeze the %s.", kind.name));
    end
end

---Puts what the physics of the game does not move where it is held, and looks if it has come where it was put
---the last time
---@param entity Entity The vehicle or the prop
---@param x number Where it should be
---@param y number
---@param z number
---@param wanted GravityGunTurn? How it should be turned
local function CarryPlaced(entity, x, y, z, wanted)
    local kind = grip.kind;
    local placer = grip.placer;

    if not wanted then
        LogProblem(string.format("the game does not tell how the %s is turned: it is left where it is.", kind.name));
        Release(entity);

        return;
    end

    local putX, putY, putZ = grip.putX, grip.putY, grip.putZ;

    -- While the view is turned the thing may be a step behind: it is judged when it is held still
    if putX and (x - putX) ^ 2 + (y - putY) ^ 2 + (z - putZ) ^ 2 <= placedSlack * placedSlack then
        local position = entity:GetWorldPosition();
        local off = math.sqrt((position.x - putX) ^ 2 + (position.y - putY) ^ 2 + (position.z - putZ) ^ 2);

        if off <= placedSlack then
            grip.misses = 0;

            -- One which has not left the place it was grabbed at tells nothing
            if not grip.isFollowing and (putX - grip.startX) ^ 2 + (putY - grip.startY) ^ 2
                + (putZ - grip.startZ) ^ 2 > 4 * placedSlack * placedSlack then
                grip.isFollowing = true;
                Log(string.format("the %s goes where %s puts it.", kind.name, placer.name));
            end
        else
            grip.misses = grip.misses + 1;
        end

        if grip.misses >= placedMisses then
            local className = tostring(entity:GetClassName().value);

            if placer ~= gamePlacer or not IsEntityPlaceable() then
                LogProblem(string.format("the %s (%s) does not go where %s puts it, it is %.1f m away: it is left "
                    .. "alone.", kind.name, className, placer.name, off));
                Release(entity);

                return;
            end

            LogProblem(string.format("the %s (%s) does not go where the game puts it, it is %.1f m away: the native "
                .. "library of the mod puts it from now on.", kind.name, className, off));

            placer = nativePlacer;
            StartPlacing(placer);
        end
    end

    local isPut, problem = pcall(placer.put, entity, x, y, z, wanted);

    if not isPut then
        LogProblem(string.format("%s does not put the %s (%s): %s.", placer.name, kind.name,
                                 tostring(entity:GetClassName().value), tostring(problem)));
        Release(entity);

        return;
    end

    grip.putX, grip.putY, grip.putZ = x, y, z;
end

---@param vehicle VehicleObject
---@param x number Where the vehicle should be
---@param y number
---@param z number
---@param wanted GravityGunTurn? How it should be turned
local function CarryVehicle(vehicle, x, y, z, wanted)
    local position = vehicle:GetWorldPosition();
    local speedX, speedY, speedZ = GetCarrySpeed(x - position.x, y - position.y, z - position.z);
    local spinX, spinY, spinZ = 0, 0, 0;
    local turn = wanted and vehicle:GetWorldOrientation();

    if turn then
        spinX, spinY, spinZ = GetCarrySpin(turn.i, turn.j, turn.k, turn.r, wanted);
    end

    if not SetVehicleVelocity(vehicle, speedX, speedY, speedZ, spinX, spinY, spinZ) then
        -- A vehicle with no body for the physics to move (an AV) takes no speed: the game is told where to put it
        StartPlacing(gamePlacer);
        Log(string.format("the vehicle (%s) takes no speed: it is put where it is held.",
                          tostring(vehicle:GetClassName().value)));

        CarryPlaced(vehicle, x, y, z, wanted);
    end
end

---@param projection ScreenProjection
---@param x number Where the loose thing should be
---@param y number
---@param z number
---@param wanted GravityGunTurn? How it should be turned
local function CarryObject(projection, x, y, z, wanted)
    local trace = grip.trace;
    local placeX, placeY, placeZ = GetBodyPlace(trace);

    -- The game takes away what is far behind the player, and what breaks is another thing since
    if not placeX then
        Log("the object is not there anymore.");
        Release(nil);

        return;
    end

    local speedX, speedY, speedZ = GetCarrySpeed(x - placeX, y - placeY, z - placeZ);
    local turnX, turnY, turnZ, turnW = GetBodyTurn(trace);

    -- A thing the game does not tell the turn of is only kept from turning
    local spinX, spinY, spinZ = 0, 0, 0;

    if wanted and turnX then
        spinX, spinY, spinZ = GetCarrySpin(turnX, turnY, turnZ, turnW, wanted);
    end

    if not SetBodyVelocity(trace, speedX, speedY, speedZ, spinX, spinY, spinZ) then
        LogProblem("the native library of the mod does not take the object.");
        Release(nil);

        return;
    end

    if grip.corners then
        UpdateFrame(projection, grip.corners, placeX, placeY, placeZ, turnX or 0, turnY or 0, turnZ or 0, turnW or 1);
    end
end

---Moves what is held nearer or further
---@param notches number Notches of the wheel: away from the player is more
local function Reach(notches)
    local distance = grip.distance;
    local wanted = distance + notches * math.max(minReachStep, math.abs(distance) * reachShare);

    -- What was grabbed closer or further than the wheel brings things stays there until it is moved the other way
    if notches < 0 then
        grip.distance = math.max(wanted, math.min(distance, grip.kind.minDistance));
    else
        grip.distance = math.min(wanted, math.max(distance, maxDistance));
    end
end

---Keeps the view still, and turns what is held by what the player has tried to turn the view by: the side
---which faces the player goes where the mouse goes
---@param player PlayerPuppet
---@param projection ScreenProjection
---@return boolean isHeld Tells if the view is kept still
local function TurnWithView(player, projection)
    local camera = player:GetFPPCameraComponent();

    if not camera then
        return false;
    end

    local yaw, pitch = HoldGameView(camera, true);

    state.isViewHeld = true;

    if yaw == 0 and pitch == 0 then
        return true;
    end

    -- The view would have turned to the left and up by these: the near side of the thing goes to the left when
    -- the thing turns clockwise as seen from above, and up when it turns clockwise as seen from the right.
    local aroundUp, aroundRight = -math.rad(yaw), -math.rad(pitch);
    local isAroundWorldAxes = IsRotatedAroundWorldAxes();
    local rightX, rightY = 1, 0;

    -- 'World axes': around the world's vertical axis, and around the horizontal world axis (X or Y, either way)
    -- nearest to the right side of the view, so the mouse still moves the near side of the object up and down.
    -- 'View axes': the same two rotations in camera space, where Z is up and X is to the right.
    if isAroundWorldAxes then
        if math.abs(projection.rightX) >= math.abs(projection.rightY) then
            rightX = projection.rightX < 0 and -1 or 1;
        else
            rightX, rightY = 0, projection.rightY < 0 and -1 or 1;
        end
    end

    local upX, upY, upZ, upW = GetAxisQuaternion(0, 0, 1, aroundUp);
    local sideX, sideY, sideZ, sideW = GetAxisQuaternion(rightX, rightY, 0, aroundRight);
    local x, y, z, w = MultiplyQuaternions(upX, upY, upZ, upW, sideX, sideY, sideZ, sideW);
    local turn = grip.turn;

    -- The rotation is in world space for 'World axes' and in camera space for 'View axes': it is converted when
    -- the rotation of the object is stored in the other one
    if isAroundWorldAxes ~= (grip.isTurnInWorld == true) then
        local cameraX, cameraY, cameraZ, cameraW = GetCameraTurn(projection);

        if isAroundWorldAxes then
            cameraX, cameraY, cameraZ = -cameraX, -cameraY, -cameraZ;
        end

        x, y, z, w = ChangeRotationFrame(cameraX, cameraY, cameraZ, cameraW, x, y, z, w);
    end

    x, y, z, w = MultiplyQuaternions(x, y, z, w, turn.x, turn.y, turn.z, turn.w);
    turn.x, turn.y, turn.z, turn.w = NormalizeQuaternion(x, y, z, w);

    return true;
end

---@param player PlayerPuppet?
local function LetViewGo(player)
    if not state.isViewHeld then
        return;
    end

    local camera = player and player:GetFPPCameraComponent();

    -- The native library lets the view go by itself a moment after it was asked to keep it the last time
    if camera then
        HoldGameView(camera, false);
    end

    state.isViewHeld = false;
end

---@return boolean
local function IsGamePaused()
    return GetSingleton("inkMenuScenario"):GetSystemRequestsHandler():IsGamePaused();
end

---@param player PlayerPuppet
---@param isPressed boolean Tells if the fire button went down since the last update
---@param isThrow boolean
---@param isFreeze boolean
---@param notches number Notches of the wheel
---@return boolean isViewHeld Tells if the view is kept still for this update
local function Update(player, isPressed, isThrow, isFreeze, notches)
    state.isArmed = IsArmed(player);

    if not grip and not input.isFireHeld then
        return false;
    end

    -- The game does not always tell that a button was let go while a menu is open: nothing is held there
    if IsMenuShown() or IsGamePaused() then
        input.isFireHeld, input.isTurnHeld = false, false;
        isPressed = false;
    end

    local isHeld = state.isArmed and input.isFireHeld;

    if not grip and not (isHeld and isPressed) then
        return false;
    end

    local projection = GetScreenProjection();

    if not projection then
        return false;
    end

    if not grip then
        Grab(player, projection);

        return false;
    end

    local kind = grip.kind;

    ---The vehicle or the prop
    ---@type Entity?
    local vehicle = nil;

    if grip.entityId then
        vehicle = Game.FindEntityByID(grip.entityId);

        if not vehicle then
            Log(string.format("the %s is not there anymore.", kind.name));
            Release(nil);

            return false;
        end

        local ownVehicle = kind == vehicleKind and player:GetMountedVehicle();

        -- The vehicle is the player's to drive once they are in it
        if ownVehicle and IsSameEntity(ownVehicle:GetEntityID(), grip.entityId) then
            Release(vehicle);

            return false;
        end
    end

    if isThrow or not isHeld then
        LetGo(vehicle, isThrow, projection);

        return false;
    end

    if isFreeze then
        Freeze(vehicle);

        return false;
    end

    if notches ~= 0 then
        Reach(notches);
    end

    MatchTurnSpace(projection);

    local isViewHeld = input.isTurnHeld and grip.turn ~= nil and IsGameViewTurnable()
        and TurnWithView(player, projection);
    local x = projection.x + projection.forwardX * grip.distance + projection.rightX * grip.aside
        + projection.upX * grip.above;
    local y = projection.y + projection.forwardY * grip.distance + projection.rightY * grip.aside
        + projection.upY * grip.above;
    local z = projection.z + projection.forwardZ * grip.distance + projection.rightZ * grip.aside
        + projection.upZ * grip.above;

    -- The grid is fixed to the world: its origin is the world origin
    if IsPositionSnapped() then
        local gridSize = gridSizes[GetGridIndex()];

        x, y, z = Snap(x, gridSize), Snap(y, gridSize), Snap(z, gridSize);
    end

    ---@type GravityGunTurn?
    local wanted = nil;
    local turn = grip.turn;

    if turn then
        local wantedX, wantedY, wantedZ, wantedW = turn.x, turn.y, turn.z, turn.w;

        if not grip.isTurnInWorld then
            local cameraX, cameraY, cameraZ, cameraW = GetCameraTurn(projection);

            wantedX, wantedY, wantedZ, wantedW = MultiplyQuaternions(cameraX, cameraY, cameraZ, cameraW,
                                                                     turn.x, turn.y, turn.z, turn.w);
        end

        if IsRotationSnapped() then
            wantedX, wantedY, wantedZ, wantedW = SnapQuaternion(wantedX, wantedY, wantedZ, wantedW,
                                                                math.rad(angleSteps[GetAngleIndex()]));
        end

        wanted = { x = wantedX, y = wantedY, z = wantedZ, w = wantedW };
    end

    if grip.placer then
        CarryPlaced(vehicle, x, y, z, wanted);
    elseif kind == vehicleKind then
        CarryVehicle(vehicle, x, y, z, wanted);
    else
        CarryObject(projection, x, y, z, wanted);
    end

    return isViewHeld;
end

feature.onUpdate = function ()
    local isPressed, isThrow, notches = input.isFirePressed, input.isThrowAsked, input.reach;
    local isFreeze = input.isFreezeAsked;

    input.isFirePressed, input.isThrowAsked, input.isFreezeAsked, input.reach = false, false, false, 0;

    if state.isVehicleMovable == nil then
        state.isVehicleMovable = IsVehicleMovable();
        state.isBodyMovable = IsBodyMovable();
    end

    local player = Game.GetPlayer();
    local isViewHeld = player ~= nil and Update(player, isPressed, isThrow, isFreeze, notches);

    if not isViewHeld then
        LetViewGo(player);
    end
end

feature.onScreenDraw = function ()
    if os.clock() - frame.time > frameLifetime then
        return;
    end

    local drawList = ImGui.GetBackgroundDrawList();
    local color, shadow = ThemeU32(frameColor), ThemeU32(frameShadowColor);
    local thickness = frame.thickness;

    -- The dark lines go first, so the bright ones are not cut where two of them meet
    for pass = 1, 2 do
        for _, edge in ipairs(frameEdges) do
            local fromX, fromY = frame[edge[1] * 2 + 1], frame[edge[1] * 2 + 2];
            local toX, toY = frame[edge[2] * 2 + 1], frame[edge[2] * 2 + 2];

            if fromX and toX then
                ImGui.ImDrawListAddLine(drawList, fromX, fromY, toX, toY, pass == 1 and shadow or color,
                                        pass == 1 and thickness + 2 or thickness);
            end
        end
    end
end

feature.onEnable = function ()
    local player = Game.GetPlayer();

    ResetInput();

    -- The game tells about the buttons only to those who have asked
    if player then
        ListenToActions(player);
    end
end

-- What is held is let go, and falls
feature.onDisable = function ()
    ResetInput();
    ReleaseAnything();
    LetViewGo(Game.GetPlayer());

    state.isArmed = false;
end

-- What was held is of another save
feature.onSessionStart = function ()
    ResetInput();

    grip = nil;
    frame.time = 0;
    state.isArmed = false;
    state.isViewHeld = false;
end

feature.onDraw = function ()
    if feature.enabled and state.isVehicleMovable == false then
        DrawWrappedText(Theme.warning, "Vehicles are left alone. " .. GetModNativeAdvice("what moves vehicles"));
    elseif feature.enabled and state.isBodyMovable == false then
        DrawWrappedText(Theme.warning, "Objects are left alone. " .. GetModNativeAdvice("what moves loose objects"));
    end

    if not IsBound("gravitygun_throw") then
        DrawWrappedText(Theme.textDim, "The throw key is not bound.");
    end

    local strength, isChanged = ImGui.SliderFloat("Throw strength", GetStrength(), minStrength, maxStrength, "%.1f");

    if isChanged then
        SetSetting("gravitygun.strength", strength);
    end

    local isAroundWorldAxes = IsRotatedAroundWorldAxes();

    DrawControlsHeader("AIM ROTATES AROUND");

    if DrawRowRadioButton(true, "View axes", not isAroundWorldAxes) then
        SetSetting("gravitygun.worldAxes", false);
    end

    if DrawRowRadioButton(false, "World axes", isAroundWorldAxes) then
        SetSetting("gravitygun.worldAxes", true);
    end

    local isRotationKept = IsRotationKept();

    DrawControlsHeader("LOOKING AROUND");

    if DrawRowRadioButton(true, "Rotates the object", not isRotationKept) then
        SetSetting("gravitygun.keepRotation", false);
    end

    if DrawRowRadioButton(false, "Keeps its rotation", isRotationKept) then
        SetSetting("gravitygun.keepRotation", true);
    end

    DrawControlsHeader("SNAP");

    local isPositionSnapped, isPositionChanged = DrawRowCheckbox(true, "Position", IsPositionSnapped());

    if isPositionChanged then
        SetSetting("gravitygun.snapPosition", isPositionSnapped);
    end

    local isRotationSnapped, isRotationChanged = DrawRowCheckbox(false, "Rotation", IsRotationSnapped());

    if isRotationChanged then
        SetSetting("gravitygun.snapRotation", isRotationSnapped);
    end

    -- The sliders go through the lists: the format has no number in it, so they show the picked value as text
    local gridIndex, isGridChanged = ImGui.SliderInt("Grid", GetGridIndex(), 1, #gridSizes,
                                                     string.format("%g m", gridSizes[GetGridIndex()]));

    if isGridChanged then
        SetSetting("gravitygun.gridSize", gridSizes[math.max(1, math.min(#gridSizes, gridIndex))]);
    end

    local angleIndex, isAngleChanged = ImGui.SliderInt("Angle", GetAngleIndex(), 1, #angleSteps,
                                                       string.format("%d deg", angleSteps[GetAngleIndex()]));

    if isAngleChanged then
        SetSetting("gravitygun.angleStep", angleSteps[math.max(1, math.min(#angleSteps, angleIndex))]);
    end
end

RegisterFeature("Sandbox", feature);
