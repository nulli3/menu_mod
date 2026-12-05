require 'features';
require 'notifications';
require 'settings';
require 'ui/theme';
require 'ui/widgets';
require 'utils/interval';
require 'utils/mod_native';
require 'utils/mod_scripts';
require 'utils/npc_filters';
require 'utils/screen_projection';
require 'utils/view_aim';

local feature = NewFeature("aimbot", "Aimbot");

feature.description = {
    "The camera turns to the enemy who is the closest to you and follows them, so the shots land.",
    "With a turn time it gets to them smoothly, with none it snaps. Then it stays on them.",
    "It does so while you aim, while a key is held or all the time a weapon is in your hands: this is picked",
    "under the switch, together with what is aimed at (the head or the chest).",
    "The key is 'Aimbot: lock on' in the bindings of Cyber Engine Tweaks, and it works whatever is picked.",
    "",
    "Only those who are inside of the circle around the crosshair are locked on, and (unless it is turned off)",
    "only those who are seen."
};

feature.needsEnabling = true;

---@class AimbotChoice Something which is picked out of a few in the menu
---@field id string What the setting keeps
---@field name string

---When the camera is turned
---@type AimbotChoice[]
local modes = {
    { id = "aiming", name = "While aiming" },
    { id = "key", name = "While the key is held" },
    { id = "always", name = "Always" }
};

---@class AimbotPart: AimbotChoice A place of the body which is aimed at
---@field slot string Name of the slot the game has there (the boxes are put around the same slots)
---@field lift number How much higher than the slot the place is, in meters
---@field height number How high above the ground the place is for somebody who has no such slot, in meters

---The slot of the head follows the bone the head turns around, which is at its bottom: the middle of the head
---(and of its hit shape, see *.hitrepresentation of the game archives) is a few centimeters further.
---@type AimbotPart[]
local parts = {
    { id = "head", name = "Head", slot = "Head", lift = 0.04, height = 1.6 },
    { id = "chest", name = "Chest", slot = "Chest", lift = 0, height = 1.3 }
};

---What is aimed at instead of a head which is not there anymore
local headlessPart = parts[2];

---Those who have lost the head: hashes of their identifiers. Most of them are dead, but a robot fights on,
---and the slot of its head still tells a place: shots which go there hit nothing.
---@type table<string, boolean>
local headless = {};

---@generic T: AimbotChoice
---@param choices T[]
---@param key string Setting which keeps the identifier of what is picked
---@return T choice The first one when the setting has something else
local function GetChoice(choices, key)
    local id = GetSettingString(key, choices[1].id);

    for _, choice in ipairs(choices) do
        if choice.id == id then
            return choice;
        end
    end

    return choices[1];
end

---@return AimbotChoice
local function GetMode()
    return GetChoice(modes, "aimbot.mode");
end

---@return AimbotPart
local function GetPart()
    return GetChoice(parts, "aimbot.part");
end

local minArea = 2;
local maxArea = 50;

---@return integer percents Radius of the circle around the crosshair, in percents of the height of the screen
local function GetArea()
    return math.max(minArea, math.min(maxArea, math.floor(GetSettingFloat("aimbot.area", 10))));
end

local minRange = 10;
local maxRange = 150;

---@return integer meters How far from the player NPCs are looked for
local function GetRange()
    return math.max(minRange, math.min(maxRange, math.floor(GetSettingFloat("aimbot.range", 60))));
end

local minTurnTime = 0;
local maxTurnTime = 0.5;

---The shortest turn the game is asked for, in seconds. It is not asked for no time at all: that is the request
---its own scripts make to put the camera back (MeleeAttackGenericEvents.ResetCameraRotation), so it may turn nothing.
---The game turns the camera smoothly whatever it is asked for, that's why a turn time of zero is not left to it:
---see FollowWithView and SnapCamera. This is for the cases the mod can't put the view on the place itself.
local instantTurnTime = 0.001;

---@return number seconds How long the camera takes to get to the place it is turned to. Zero: it snaps to the place.
local function GetTurnTime()
    return math.max(minTurnTime, math.min(maxTurnTime, GetSettingFloat("aimbot.turnTime", 0.1)));
end

---@return boolean
local function IsVisibleOnly()
    return GetSettingBool("aimbot.visibleOnly", true);
end

---@return boolean
local function IsNeutralTaken()
    return GetSettingBool("aimbot.neutral", false);
end

---@return boolean
local function IsAreaShown()
    return GetSettingBool("aimbot.showArea", true);
end

---Kinds of people who are never locked on
local filters = NewNpcFilters("aimbot");

feature.getSettingsDescription = function ()
    local texts = { string.lower(GetPart().name), string.lower(GetMode().name) };

    if IsNeutralTaken() then
        table.insert(texts, "neutral ones too");
    end

    filters.Describe(texts);
    table.insert(texts, string.format("%i m", GetRange()));

    return table.concat(texts, ", ");
end

---The key which locks on while it is held, whatever is picked in the menu
local isKeyHeld = false;

feature.setupHotkeys = function ()
    registerInput("aimbot_lock", "Aimbot: lock on (hold)", function (isDown)
        isKeyHeld = isDown;
    end);
end

---@class AimCandidate Somebody who can be locked on
---@field key string Hash of the identifier of the NPC
---@field npc NPCPuppet
---@field slots SlotComponent? What tells where the head and the chest are. Some NPCs may have none.

---Those who can be locked on now: they are looked for a few times per second, and only while the camera is to be turned
---@type AimCandidate[]
local candidates = {};

---@type table<string, AimCandidate>
local candidatesByKey = {};

---The one the camera follows
---@type AimCandidate?
local target = nil;

---How the camera is held now, if it is: it has to be let go the same way.
---'view': the mod turns the view itself and keeps it on the place (FollowWithView): this is how it is done on foot
---when the game has the native library of the mod. The rest is for when it can't be:
---'lookAt': the game turns the camera on request of the mod (TurnCamera). 'snap': the mod puts the view on the place
---with what the scripts of the game can do (SnapCamera).
---@type "lookAt"|"snap"|"view"|nil
local hold = nil;

---Was the camera to be turned on the previous update?
local wasWanted = false;

---The people around are looked at again at once when the camera is to be turned, not when the time comes
local isRefreshForced = true;
local isRefreshNeeded = NewInterval(0.25);

---While there is nobody to lock on, the ones around are checked this often: a check asks the game about each of them
local isPickNeeded = NewInterval(0.1);

---Nothing is done over the pause menu, the inventory and the like
local isGamePaused = false;

---In a vehicle the view is not the mod's to put anywhere: the game is asked to turn the camera there
local isOnFoot = true;

---The scripts of the mod are asked for when the feature gets turned on: on the next update, since that is where
---the game can be asked about things
local isScriptCheckNeeded = true;
local isReady = false;

---The native library of the mod, which turns the view, is asked for together with the scripts.
---The feature works without it.
local isViewReady = false;

---Game functions and types which are not there yet when the mod is being loaded: they are taken on the first update
local getWorldPosition;
local toVector4;

---What tells the state of the upper body of the player in the state machine of the game
---@type gamebbScriptID_Int32
local upperBodyStateId;

---The state of the upper body while the player aims: gamePSMUpperBodyStates.Aim.
---The game compares with the number as well (PlayerPuppet.OnUpperBodyStateChange).
local aimingState = 6;

---The request to turn the camera: the same one is used on every frame
---@type AimRequest
local request;

---The turn time the request was made for
---@type number?
local requestTurnTime = nil;

---@type TargetingSystem
local targetingSystem;

---Vectors which are the same on every frame
---@type Vector4
local upDirection;
---@type Vector4
local noPlace;

local function PrepareGameTypes()
    if request then
        return;
    end

    getWorldPosition = WorldTransform.GetWorldPosition;
    toVector4 = WorldPosition.ToVector4;
    upperBodyStateId = GetAllBlackboardDefs().PlayerStateMachine.UpperBody;
    upDirection = Vector4.new(0, 0, 1, 0);
    noPlace = Vector4.new(0, 0, 0, 0);

    -- What the game asks for when it turns the camera to somebody the player lunges at
    -- (DefaultTransition.FillLookAtRequestData of its scripts): no easing, moving the mouse does not break it,
    -- and it is over when its time is out.
    local newRequest = AimRequest.new();

    newRequest.easeIn = false;
    newRequest.easeOut = false;
    newRequest.precision = 0.01;
    newRequest.adjustPitch = true;
    newRequest.adjustYaw = true;
    newRequest.checkRange = false;
    newRequest.endOnCameraInputApplied = false;
    newRequest.endOnTargetReached = false;
    newRequest.endOnTimeExceeded = true;
    newRequest.processAsInput = true;

    request = newRequest;
end

---@param player PlayerPuppet
---@return boolean
local function IsAiming(player)
    local blackboard = player:GetPlayerStateMachineBlackboard();

    return blackboard ~= nil and blackboard:GetInt(upperBodyStateId) == aimingState;
end

---@param player PlayerPuppet
---@return boolean isWanted Tells if the camera is to be turned to somebody now
local function IsWanted(player)
    if isKeyHeld then
        return true;
    end

    local mode = GetMode().id;

    if mode == "aiming" then
        return IsAiming(player);
    end

    -- With empty hands there is nothing to aim
    return mode == "always" and player:GetActiveWeapon() ~= nil;
end

---The game may take the question about who is seen in another way than the mod expects.
---Everybody counts as seen then: it is better than locking on nobody.
local isSightUnknown = false;

---@param player PlayerPuppet
---@param npc NPCPuppet
---@return boolean
local function AskIfSeen(player, npc)
    return targetingSystem:IsVisibleTarget(player, npc);
end

---@param player PlayerPuppet
---@param npc NPCPuppet
---@return boolean isSeen Tells if nothing is in the way between the player and the NPC, as far as the game knows
local function IsSeen(player, npc)
    if isSightUnknown then
        return true;
    end

    local isSucceeded, isSeen = pcall(AskIfSeen, player, npc);

    if isSucceeded then
        return isSeen == true;
    end

    isSightUnknown = true;

    local message = string.format("[MenuMod] %s: the game does not tell who is seen, so everybody counts as seen: %s",
                                  feature.id, tostring(isSeen));

    print(message);
    spdlog.error(message);

    return true;
end

---Looks at the people around: who of them can be locked on
---@param player PlayerPuppet
local function Refresh(player)
    local isNeutralTaken = IsNeutralTaken();

    candidates = {};
    candidatesByKey = {};

    -- Everybody in the range is returned, whether the player sees them or not
    for _, npc in ipairs(player:GetNPCsAroundObject(GetRange())) do
        if npc:IsActive() then
            local attitude = npc:GetAttitudeTowards(player).value;

            if (attitude == "AIA_Hostile" or (isNeutralTaken and attitude == "AIA_Neutral")) and not filters.IsIgnored(npc) then
                local candidate = { key = tostring(npc:GetEntityID().hash), npc = npc, slots = npc:GetSlotComponent() };

                table.insert(candidates, candidate);
                candidatesByKey[candidate.key] = candidate;
            end
        end
    end

    -- The one the camera follows is let go when they can't be locked on anymore: they have calmed down, went too far
    -- away or behind something
    if target then
        target = candidatesByKey[target.key];

        if target and IsVisibleOnly() and not IsSeen(player, target.npc) then
            target = nil;
        end
    end
end

---@param candidate AimCandidate
---@param part AimbotPart
---@return number x Where the part of the body is in the game world
---@return number y
---@return number z
local function GetAimPlace(candidate, part)
    if part.slot == "Head" and headless[candidate.key] then
        part = headlessPart;
    end

    if candidate.slots then
        local isFound, transform = candidate.slots:GetSlotTransform(part.slot);

        if isFound then
            local place = toVector4(getWorldPosition(transform));

            return place.x, place.y, place.z + part.lift;
        end
    end

    -- Somebody who has no such slot: the place is counted from the ground they stand on
    local position = candidate.npc:GetWorldPosition();

    return position.x, position.y, position.z + part.height;
end

---How far from the middle of the body its parts may get, in meters: the parts of those who are clearly not
---in the circle are not asked for
local bodyReach = 1.5;

---Finds the one to lock on: who is inside of the circle and the closest to the player.
---Where in the circle they are does not matter.
---@param player PlayerPuppet
---@param projection ScreenProjection
---@param part AimbotPart
---@param radius number Radius of the circle, in pixels
---@return AimCandidate?
local function Pick(player, projection, part, radius)
    local centerX, centerY = projection.centerX, projection.centerY;
    local playerPosition = player:GetWorldPosition();

    ---Those who are in the circle. The distance is the squared one to the player: it is only compared.
    ---@type table<integer, { candidate: AimCandidate, distance: number }>
    local found = {};

    for _, candidate in ipairs(candidates) do
        local npc = candidate.npc;

        -- Those who went too far away are taken out of the game before the people around are looked at again
        if npc:IsAttached() then
            local position = npc:GetWorldPosition();
            local middleX, middleY, depth = ProjectToScreen(projection, position.x, position.y, position.z + 1);

            if middleX then
                local reach = radius + bodyReach * projection.scaleY / depth;
                local dx, dy = middleX - centerX, middleY - centerY;

                if dx * dx + dy * dy <= reach * reach then
                    local placeX, placeY = ProjectToScreen(projection, GetAimPlace(candidate, part));

                    if placeX then
                        dx, dy = placeX - centerX, placeY - centerY;

                        if dx * dx + dy * dy <= radius * radius then
                            local awayX, awayY = position.x - playerPosition.x, position.y - playerPosition.y;
                            local awayZ = position.z - playerPosition.z;

                            table.insert(found, { candidate = candidate,
                                                  distance = awayX * awayX + awayY * awayY + awayZ * awayZ });
                        end
                    end
                end
            end
        end
    end

    table.sort(found, function (first, second)
        return first.distance < second.distance;
    end);

    local isVisibleOnly = IsVisibleOnly();

    for _, entry in ipairs(found) do
        if not isVisibleOnly or IsSeen(player, entry.candidate.npc) then
            return entry.candidate;
        end
    end

    return nil;
end

---How far up and down the camera of the player can look while nothing changes it, in degrees
local defaultPitchMin = -80;
local defaultPitchMax = 80;

---What these limits were when the mod took the camera: they are put back when it lets the camera go
local savedPitchMin = defaultPitchMin;
local savedPitchMax = defaultPitchMax;

---Lets the camera go, the way it is held
---@param player PlayerPuppet?
local function LetGo(player)
    local heldWith = hold;

    hold = nil;

    -- The view is just not turned anymore: there is nothing to put back
    if not heldWith or heldWith == "view" or not player then
        return;
    end

    if heldWith == "lookAt" then
        Game.GetTargetingSystem():BreakLookAt(player);

        return;
    end

    local camera = player:GetFPPCameraComponent();

    if camera then
        camera.pitchMin = savedPitchMin;
        camera.pitchMax = savedPitchMax;
    end
end

---Tells the game to turn the camera to a place of the world: this is how it is turned in a vehicle,
---and with a turn time when the mod can't turn the view itself (see FollowWithView).
---It is told again on every frame, since the place moves: this is what makes the camera follow somebody.
---The game turns the camera smoothly, so it is a bit behind somebody who moves.
---@param player PlayerPuppet
---@param x number
---@param y number
---@param z number
local function TurnCamera(player, x, y, z)
    local turnTime = GetTurnTime();

    if requestTurnTime ~= turnTime then
        requestTurnTime = turnTime;
        request.duration = math.max(turnTime, instantTurnTime);
        -- If the requests stop coming (the mod is reloaded, say), the game lets the camera go soon by itself
        request.maxDuration = math.max(turnTime * 2, 0.25);
    end

    if hold ~= "lookAt" then
        LetGo(player);
        hold = "lookAt";
        -- The aim assist of the game may be turning the camera to somebody else: the game stops it the same way
        -- before it turns the camera itself
        targetingSystem:BreakAimSnap(player);
    end

    request.lookAtTarget = Vector4.new(x, y, z, 1);

    -- The game function takes the request in a way Cyber Engine Tweaks can't call, so a script of the mod calls it
    Game.MenuModLookAt(player, request);
end

---Lua of Cyber Engine Tweaks has this function, the newer ones took its job to math.atan
local atan2 = math.atan2 or math.atan;

---Counts the frames the view is kept on somebody by SnapCamera
local snapFrame = 0;

---Counts the turns which keep the view on a place
local viewAim = NewViewAim();

---The one the view is kept on by turning it: the key of the candidate. The candidate itself is another table
---every time the people around are looked at.
---@type string?
local viewTargetKey = nil;

---Turns the view to a place of the world and keeps it there: at once, or in the turn time which is picked.
---This is how it is done on foot when the game has the native library of the mod.
---
---The game keeps the direction of the view nowhere it could be set at. What it has is the turn of the player
---on a frame: up and down turns the camera, left and right turns the body, and the camera with it. The library
---adds the turn of the mod to that (see native/src/View.cpp), so the game does with it everything it does
---with a turn of the player: the view, the body and the weapon stay in step, the player can aim and shoot as usual,
---and there is nothing to put back when the view is let go. The game turns by exactly as much as it is asked for,
---so the view is put on the place in one frame, and it is as steady as the place is. The place is followed
---while the view is on its way as well, so with a turn time the view is not behind somebody who moves
---once it has got to them.
---@param player PlayerPuppet
---@param camera FPPCameraComponent
---@param projection ScreenProjection
---@param key string Who the place belongs to: the key of the candidate
---@param x number
---@param y number
---@param z number
---@param deltaTime number Seconds the frame takes
---@param turnTime number Seconds the view is given to get to the place. Zero: it is put there at once.
local function FollowWithView(player, camera, projection, key, x, y, z, deltaTime, turnTime)
    if hold ~= "view" then
        LetGo(player);
        hold = "view";
        viewTargetKey = key;
        viewAim.Reset();
        targetingSystem:BreakAimSnap(player);
    end

    -- Somebody else is followed: the way the one before has moved says nothing about them,
    -- and the view turns to them from where it is
    if viewTargetKey ~= key then
        viewTargetKey = key;
        viewAim.Retarget();
    end

    -- The place is looked at from where the camera is
    local yaw, pitch = viewAim.Update(projection.forwardX, projection.forwardY, projection.forwardZ,
                                      x - projection.x, y - projection.y, z - projection.z, deltaTime, turnTime);

    if yaw and pitch and (yaw ~= 0 or pitch ~= 0) then
        TurnGameView(camera, yaw, pitch);
    end
end

---Out of this many frames, one goes without the request to turn the body while the player does not aim
local snapFramesPerGap = 4;

---Puts the view on a place of the world at once and keeps it there: this is what a turn time of zero is
---when the game does not have the native library of the mod (see FollowWithView for when it has).
---The game has nothing which sets the view, so it is done with what its scripts have for other needs.
---The view is not steady this way: the request to turn the body drags the camera towards level whatever
---it is asked for, and the limits of the camera put it back, so it trembles up and down.
---
---Up and down: the camera is not let to look higher or lower than at the place. It is the camera which looks up
---and down, and the game moves it into its limits on the same frame.
---
---Left and right: it is the body which turns, and the camera turns with it. The states of the player can ask
---for the body to be turned somewhere in a given time (the game does it for somebody who is knocked down,
---StatusEffectEvents.RotateToKnockdownSource). Such a request is a parameter of the state machine of the player,
---and it can be handed to the state machine from the outside with an event.
---The request looks at the place in full, up and down as well: with a level one the view twitched up and down
---in the game, between the frames which had the request and the ones which had not.
---@param player PlayerPuppet
---@param camera FPPCameraComponent
---@param projection ScreenProjection
---@param x number
---@param y number
---@param z number
---@param deltaTime number Seconds the frame takes
---@param isAiming boolean
local function SnapCamera(player, camera, projection, x, y, z, deltaTime, isAiming)
    if hold ~= "snap" then
        LetGo(player);
        hold = "snap";
        snapFrame = 0;
        targetingSystem:BreakAimSnap(player);

        savedPitchMin, savedPitchMax = camera.pitchMin, camera.pitchMax;

        -- The limits are the same when the mod has left them so: it was reloaded while it held the camera
        if type(savedPitchMin) ~= "number" or type(savedPitchMax) ~= "number" or savedPitchMax - savedPitchMin < 1 then
            savedPitchMin, savedPitchMax = defaultPitchMin, defaultPitchMax;
        end
    end

    -- The place is looked at from where the camera is
    local dx, dy, dz = x - projection.x, y - projection.y, z - projection.z;
    local distance = math.sqrt(dx * dx + dy * dy);
    local pitch = math.max(savedPitchMin, math.min(savedPitchMax, math.deg(atan2(dz, distance))));

    camera.pitchMin = pitch;
    camera.pitchMax = pitch;

    snapFrame = snapFrame + 1;

    -- Right above or below: there is no side to turn to.
    -- The game does not let the player start aiming on a frame which has a request to turn the body
    -- (AimingStateDecisions.EnterCondition), so there are frames without it until the player aims.
    local isTurnAsked = distance >= 0.05 and (isAiming or snapFrame % snapFramesPerGap ~= 0);

    if not isTurnAsked then
        return;
    end

    -- Where to look, as high as the camera is let to
    local pitchRadians = math.rad(pitch);
    local flatScale = math.cos(pitchRadians) / distance;
    local direction = Vector4.new(dx * flatScale, dy * flatScale, math.sin(pitchRadians), 0);

    local turn = AdjustTransformWithDurations.new();

    -- The body is not moved anywhere
    turn:SetPosition(noPlace);
    turn:SetSlideDuration(-1);
    turn:SetRotation(Quaternion.BuildFromDirectionVector(direction, upDirection));
    -- The turn takes a frame: it is over by the time the next one is asked for
    turn:SetRotationDuration(math.max(0.001, math.min(0.05, deltaTime)));

    local event = PSMPostponedParameterScriptable.new();

    event.id = "adjustTransform";
    event.value = turn;

    player:QueueEvent(event);
end

---What is drawn over the game: it is counted in the update hook
local screen = {
    ---When it was counted: what was not counted for a while is not drawn
    time = 0,
    centerX = 0,
    centerY = 0,
    height = 1080,
    ---Radius of the circle those who can be locked on are in, in pixels
    radius = 0,
    ---Where the place the camera follows is. Nothing when it follows nobody.
    ---@type number?
    lockX = nil,
    ---@type number?
    lockY = nil
};

local screenLifetime = 0.25;

---Lets the camera go
---@param player PlayerPuppet?
local function Release(player)
    target = nil;
    screen.lockX, screen.lockY = nil, nil;

    LetGo(player);
end

local function ReportMissingScripts()
    local message = GetModScriptsAdvice();

    print(string.format("[MenuMod] %s: %s", feature.id, message));
    spdlog.error(string.format("[MenuMod] %s: %s", feature.id, message));

    ShowNotification(CreateNotification(feature.name, message, "error"));
end

feature.onInit = function ()
    -- A part of a body comes off: the game tells so to the component of the body which does it.
    -- It is listened to whether the feature is on or not: it may be turned on when the head is gone already.
    Observe("DismembermentComponent", "OnDismemberment",
    ---@param this DismembermentComponent
    ---@param evt DismembermentEvent
    function (this, evt)
        -- The field the scripts of the game call 'm_bodyPart': Cyber Engine Tweaks knows the fields of script
        -- classes without that prefix
        local bodyPart = evt and evt.bodyPart;

        if not bodyPart or bodyPart.value ~= "HEAD" then
            return;
        end

        local entity = this:GetEntity();

        if entity then
            headless[tostring(entity:GetEntityID().hash)] = true;
        end
    end);

    -- Whoever leaves the game world is forgotten: the same identifier may come back later with somebody whole
    Observe("NPCPuppet", "OnDetach",
    ---@param this NPCPuppet
    function (this)
        if next(headless) ~= nil then
            headless[tostring(this:GetEntityID().hash)] = nil;
        end
    end);
end

feature.onSessionStart = function ()
    headless = {};
end

-- This is called when a save is loaded as well: the people of the previous session are gone
feature.onEnable = function ()
    candidates = {};
    candidatesByKey = {};
    target = nil;
    -- The player of a new session has a camera of its own, which nobody holds
    hold = nil;
    wasWanted = false;
    isSightUnknown = false;
    isScriptCheckNeeded = true;
    screen.time = 0;
end

feature.onDisable = function ()
    isKeyHeld = false;
    wasWanted = false;
    screen.time = 0;

    Release(Game.GetPlayer());

    candidates = {};
    candidatesByKey = {};
end

-- The mod is being reloaded: the camera would stay as it is held
feature.onShutdown = function ()
    Release(Game.GetPlayer());
end

feature.onUpdate = function (_, deltaTime)
    local player = Game.GetPlayer();

    if not player then
        return;
    end

    if isScriptCheckNeeded then
        isScriptCheckNeeded = false;
        isReady = AreModScriptsReady();
        isViewReady = IsGameViewTurnable();

        if not isReady then
            ReportMissingScripts();
        end
    end

    if not isReady then
        return;
    end

    PrepareGameTypes();

    if not IsWanted(player) then
        wasWanted = false;
        -- The circle is gone at once
        screen.time = 0;
        Release(player);

        return;
    end

    -- It has just started: the people around are looked at right away
    if not wasWanted then
        wasWanted = true;
        isRefreshForced = true;
    end

    targetingSystem = Game.GetTargetingSystem();

    local isPickForced = false;

    if isRefreshForced or isRefreshNeeded() then
        isPickForced = isRefreshForced;
        isRefreshForced = false;
        isGamePaused = GetSingleton("inkMenuScenario"):GetSystemRequestsHandler():IsGamePaused();
        isOnFoot = player:GetMountedVehicle() == nil;

        Refresh(player);
    end

    local projection = not isGamePaused and GetScreenProjection() or nil;

    if not projection then
        screen.time = 0;
        Release(player);

        return;
    end

    local part = GetPart();
    local radius = projection.height * GetArea() / 100;

    -- The one who was followed is dead, knocked out or gone: the next one is looked for at once
    if target and not (target.npc:IsAttached() and target.npc:IsActive()) then
        target = nil;
        isPickForced = true;
    end

    if not target and (isPickForced or isPickNeeded()) then
        target = Pick(player, projection, part, radius);
    end

    screen.time = os.clock();
    screen.centerX, screen.centerY = projection.centerX, projection.centerY;
    screen.height = projection.height;
    screen.radius = radius;

    if not target then
        Release(player);

        return;
    end

    local x, y, z = GetAimPlace(target, part);

    local turnTime = GetTurnTime();

    -- The view is turned by the mod when it can be: on foot only, since in a vehicle the view turns
    -- with the vehicle
    local camera = isOnFoot and player:GetFPPCameraComponent() or nil;

    if camera and isViewReady then
        FollowWithView(player, camera, projection, target.key, x, y, z, deltaTime or 0, turnTime);
    elseif camera and turnTime == 0 then
        -- Without the library the game is asked to turn the camera, which it does smoothly: with no turn time
        -- the view is put on the place with what the scripts can do instead. Not in a vehicle: it is the body
        -- of the player which is turned for that.
        SnapCamera(player, camera, projection, x, y, z, deltaTime or 0, IsAiming(player));
    else
        TurnCamera(player, x, y, z);
    end

    screen.lockX, screen.lockY = ProjectToScreen(projection, x, y, z);
end

---Dark line under the bright one: what is drawn is seen on anything
---@type ThemeColor
local outlineColor = { 0, 0, 0, 0.6 };

feature.onScreenDraw = function ()
    -- Updates stop when a save is being loaded, and what was counted by the last one would stay on the screen
    if os.clock() - screen.time > screenLifetime then
        return;
    end

    local drawList = ImGui.GetBackgroundDrawList();
    local thickness = math.max(1, math.floor(screen.height / 720 + 0.5));
    local outline = ThemeU32(outlineColor);
    local isLocked = screen.lockX ~= nil;

    -- The circle those who can be locked on are in. It is there only while the camera is to be turned.
    if IsAreaShown() then
        local color = isLocked and ThemeU32(Theme.accent, 0.8) or ThemeU32(Theme.text, 0.35);

        ImGui.ImDrawListAddCircle(drawList, screen.centerX, screen.centerY, screen.radius, outline, 64, thickness + 2);
        ImGui.ImDrawListAddCircle(drawList, screen.centerX, screen.centerY, screen.radius, color, 64, thickness);
    end

    -- A mark on the place the camera follows
    if isLocked then
        local size = thickness * 3 + 2;

        ImGui.ImDrawListAddCircle(drawList, screen.lockX, screen.lockY, size, outline, 16, thickness + 2);
        ImGui.ImDrawListAddCircle(drawList, screen.lockX, screen.lockY, size, ThemeU32(Theme.accent), 16, thickness);
    end
end

---Draws a row of radio buttons to pick one of the choices
---@param choices AimbotChoice[]
---@param key string Setting which keeps the identifier of what is picked
---@param picked AimbotChoice
local function DrawChoices(choices, key, picked)
    for index, choice in ipairs(choices) do
        if DrawRowRadioButton(index == 1, choice.name, choice.id == picked.id) then
            SetSetting(key, choice.id);
        end
    end
end

---The settings are in the menu whether the feature is turned on or not: it has a section of the menu for them
feature.onDraw = function ()
    -- What the game has for the feature is known after the first update since the feature was turned on
    local isChecked = feature.enabled and not isScriptCheckNeeded;

    if isChecked and not isReady then
        DrawWrappedText(Theme.warning, GetModScriptsAdvice());
    end

    DrawControlsHeader("WHEN");
    DrawChoices(modes, "aimbot.mode", GetMode());

    DrawControlsHeader("AIM AT");
    DrawChoices(parts, "aimbot.part", GetPart());

    -- At the left end of the slider the camera snaps to the place
    local shownTurnTime = GetTurnTime();
    local turnTime, isTurnTimeChanged = ImGui.SliderFloat("Turn time", shownTurnTime, minTurnTime, maxTurnTime,
                                                          shownTurnTime == 0 and "instant" or "%.2f s");

    if isTurnTimeChanged then
        SetSetting("aimbot.turnTime", turnTime);
    end

    -- What is lost without the library which turns the view
    if isChecked and isReady and not isViewReady then
        local loss = shownTurnTime == 0 and "may tremble when it snaps" or "is a bit behind somebody who moves";

        DrawWrappedText(shownTurnTime == 0 and Theme.warning or Theme.textDim,
                        string.format("The view %s. %s", loss, GetModNativeAdvice()));
    end

    DrawControlsHeader("WHO");

    local area, isAreaChanged = ImGui.SliderInt("Area", GetArea(), minArea, maxArea, "%d%% of the screen");

    if isAreaChanged then
        SetSetting("aimbot.area", area);
    end

    local range, isRangeChanged = ImGui.SliderInt("Range", GetRange(), minRange, maxRange, "%d m");

    if isRangeChanged then
        SetSetting("aimbot.range", range);
        isRefreshForced = true;
    end

    local isVisibleOnly, isVisibleOnlyChanged = DrawRowCheckbox(true, "Only those who are seen", IsVisibleOnly());

    if isVisibleOnlyChanged then
        SetSetting("aimbot.visibleOnly", isVisibleOnly);
    end

    local isNeutralTaken, isNeutralChanged = DrawRowCheckbox(false, "Neutral ones too", IsNeutralTaken());

    if isNeutralChanged then
        SetSetting("aimbot.neutral", isNeutralTaken);
        isRefreshForced = true;
    end

    local isAreaShown, isAreaShownChanged = DrawRowCheckbox(false, "Show the area", IsAreaShown());

    if isAreaShownChanged then
        SetSetting("aimbot.showArea", isAreaShown);
    end

    if filters.Draw() then
        isRefreshForced = true;
    end

    -- While it is locking on: how many are there to pick from
    if feature.enabled and wasWanted then
        DrawColoredText(Theme.textDim, string.format("%i in reach%s.", #candidates, target and ", locked on" or ""));
    end
end

RegisterFeature("Aimbot", feature);
