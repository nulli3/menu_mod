require 'features';
require 'settings';
require 'ui/menu';
require 'utils/log';

---Speed setting of 1 means this many meters per second
local metersPerSpeedUnit = 10;

---How much faster player flies while sprint is held
local sprintMultiplier = 3;

---Degrees of turn for one unit of mouse movement, at the mouse sensitivity of 1.
---The number is the one freefly mod (by keanuWheeze) came to, so turning feels close to the usual one.
local degreesPerMouseUnit = 0.01;

---Degrees of turn per second for the fully tilted stick, at the stick sensitivity of 1
local degreesPerSecondForStick = 10;

---Frames longer than this are treated as if they were this long, so a hitch does not throw player away
local maxDeltaTime = 0.1;

---The game stops moving player by itself while this effect is there
local movementRestriction = "GameplayRestriction.NoMovement";

---Game actions this feature listens to: movement comes from the game's own controls, no CET bindings needed
local listenedActions = { "MoveX", "MoveY", "Jump", "ToggleCrouch", "Crouch", "ToggleSprint", "Sprint", "CameraMouseX", "CameraX" };

---Buttons and what they mean while flying
local buttons = {
    Jump = "up",
    ToggleCrouch = "down",
    Crouch = "down",
    ToggleSprint = "fast",
    Sprint = "fast"
};

---What player asks for at the moment
local input = {
    right = 0,
    forward = 0,
    up = false,
    down = false,
    fast = false,
    ---Mouse movement since the last update
    mouseX = 0,
    stickX = 0
};

---What the feature has seen since it was turned on. It is told to the log a few seconds later, when the feature
---is turned off and as soon as the player does not go where they are put, so a flight which does not work can be
---looked into: how far the player was asked to go, how far they went and what the game says they are in.
local check = {
    ---When the feature was turned on (os.clock), and when the log is told
    since = 0,
    tellAt = 0,
    updates = 0,
    ---Updates which did nothing: the player sat in a vehicle
    mounted = 0,
    ---Updates with the menu of the mod on the screen: what the player asks for is forgotten there
    menu = 0,
    ---Updates in a row on which the player was not where they were asked to go, and was the log told about it
    failing = 0,
    isFailureTold = false,
    ---How far the player was asked to go, and how far they went, in meters
    asked = 0,
    moved = 0,
    ---The most the player was away from where they were put on the update before, in meters
    off = 0,
    ---Where they were put on the update before
    ---@type Vector4?
    put = nil,
    ---Where they were on the update before
    ---@type Vector4?
    last = nil
};

---Seconds after the feature is turned on the log is told at
local checkTime = 5;

---Updates in a row with the player not where they were asked to go, after which the log is told
local failingUpdates = 10;

local feature = NewFeature("noclip", "NoClip/Fly Mode");

feature.group = "Movement";

feature.description = {
    "Fly wherever you look, right through the walls.",
    "Controls are the ones of the game: movement keys (or left stick) to fly, Jump to go up,",
    "Crouch to go down, hold Sprint to fly faster.",
    "Speed is set with 'Speed' slider or with hotkeys (see 'Bindings' in CET).",
    "It does nothing while you are in a vehicle.",
    "",
    "Tip: if looking around feels wrong while flying, change 'Turning speed'",
    "(0 leaves turning to the game)."
};

feature.needsEnabling = true;

---@return number
local function GetSpeed()
    return GetSettingFloat("noclip.speed", 2);
end

---@return number
local function GetTurnSpeed()
    return GetSettingFloat("noclip.turnSpeed", 1);
end

feature.getSettingsDescription = function ()
    return string.format("Speed: %.2f", GetSpeed());
end

local function ResetInput()
    input.right = 0;
    input.forward = 0;
    input.up = false;
    input.down = false;
    input.fast = false;
    input.mouseX = 0;
    input.stickX = 0;
end

local function ResetCheck()
    check.since = os.clock();
    check.tellAt = check.since + checkTime;
    check.updates, check.mounted, check.menu = 0, 0, 0;
    check.failing, check.isFailureTold = 0, false;
    check.asked, check.moved, check.off = 0, 0, 0;
    check.put, check.last = nil, nil;
end

---@param first Vector4
---@param second Vector4
---@return number
local function GetDistance(first, second)
    return math.sqrt((first.x - second.x) ^ 2 + (first.y - second.y) ^ 2 + (first.z - second.z) ^ 2);
end

---The numbers of the state machine of the player which are told to the log
local stateNames = { "HighLevel", "Locomotion", "LocomotionDetailed", "Vehicle", "SceneTier", "IsInWorkspot" };

---What the game says the player is in: a teleport which is not made has its reason somewhere there.
---Everything is asked for on its own, whatever comes of it.
---@param player PlayerPuppet
---@return string
local function DescribePlayer(player)
    local parts = {};

    ---@param name string
    ---@param read fun(): any
    local function Add(name, read)
        local isRead, value = pcall(read);

        table.insert(parts, string.format("%s %s", name, isRead and tostring(value) or "not told"));
    end

    Add("mounted", function () return Game.GetMountingFacility():IsMountedToAnything(player:GetEntityID()) end);

    Add("to", function ()
        local info = Game.GetMountingFacility():GetMountingInfoSingleWithObjects(player);
        local parent = Game.FindEntityByID(info.parentId);

        return string.format("%s (%s) slot '%s'", tostring(info.parentId.hash),
                             parent and tostring(parent:GetClassName().value) or "not there",
                             tostring(info.slotId.id.value));
    end);

    Add("vehicle of the scripts", function ()
        local vehicle = player:GetMountedVehicle();

        return vehicle and vehicle:GetClassName().value or "none";
    end);

    Add("workspot", function () return Game.GetWorkspotSystem():IsActorInWorkspot(player) end);
    Add("restriction", function ()
        return Game.GetStatusEffectSystem():HasStatusEffect(player:GetEntityID(), movementRestriction);
    end);

    for _, name in ipairs(stateNames) do
        Add(name, function ()
            local defs = Game.GetAllBlackboardDefs().PlayerStateMachine;

            return Game.GetBlackboardSystem():GetLocalInstanced(player:GetEntityID(), defs):GetInt(defs[name]);
        end);
    end

    return table.concat(parts, ", ");
end

---Tells the log what the feature has seen, while the debug log is on
---@param why string
local function TellCheck(why)
    -- Asking the game about the player takes a while, and is of no use when nothing is written
    if not IsDebugLogOn() then
        return;
    end

    local player = Game.GetPlayer();

    LogDebug(feature.id, "%s, %.1f s on: %d updates (%d in a vehicle, %d with the menu shown); asked to go %.1f m, "
             .. "went %.1f m, at most %.2f m from where the player was put; speed %.2f; the player: %s.",
             why, os.clock() - check.since, check.updates, check.mounted, check.menu, check.asked, check.moved,
             check.off, GetSpeed(), player and DescribePlayer(player) or "none");
end

---@param action ListenerAction
local function HandleAction(action)
    local name = Game.NameToString(action:GetName(action));
    local actionType = action:GetType(action).value;

    if name == "MoveX" then
        input.right = action:GetValue(action);
    elseif name == "MoveY" then
        input.forward = action:GetValue(action);
    elseif name == "CameraMouseX" then
        input.mouseX = input.mouseX + action:GetValue(action);
    elseif name == "CameraX" then
        input.stickX = action:GetValue(action);
    elseif buttons[name] ~= nil then
        if actionType == "BUTTON_PRESSED" then
            input[buttons[name]] = true;
        elseif actionType == "BUTTON_RELEASED" then
            input[buttons[name]] = false;
        end
    end
end

---The game sends actions only to those who asked for them
---@param player PlayerPuppet
local function ListenToActions(player)
    for _, action in ipairs(listenedActions) do
        -- Unregistering first, so the same action never comes twice
        player:UnregisterInputListener(player, action);
        player:RegisterInputListener(player, action);
    end
end

---Reads sensitivity from the game settings
---@param group string
---@param name string
---@return number
local function GetSensitivity(group, name)
    local settingVar = Game.GetSettingsSystem():GetVar(group, name);

    if not settingVar then
        return 1;
    end

    return settingVar:GetValue();
end

---Teleport sets the direction player faces as well, so the turn the game makes by itself may get lost on the way.
---That's why turning is done here; turning speed of 0 leaves it to the game.
---@param deltaTime number
---@return number degrees How far player turned since the last update
local function TakeTurn(deltaTime)
    local turnSpeed = GetTurnSpeed();
    local degrees = 0;

    if turnSpeed > 0 and input.mouseX ~= 0 then
        degrees = degrees - input.mouseX * degreesPerMouseUnit * GetSensitivity("/controls/fppcameramouse", "FPP_MouseX");
    end

    if turnSpeed > 0 and input.stickX ~= 0 then
        degrees = degrees - input.stickX * degreesPerSecondForStick * GetSensitivity("/controls/fppcamerapad", "FPP_PadX") * deltaTime;
    end

    input.mouseX = 0;

    return degrees * turnSpeed;
end

feature.onInit = function ()
    Observe("PlayerPuppet", "OnAction",
    ---@param action ListenerAction
    function (_, action)
        if feature.enabled then
            HandleAction(action);
        end
    end);
end

feature.onEnable = function ()
    local player = Game.GetPlayer();

    ResetInput();
    ResetCheck();
    ListenToActions(player);

    Game.GetStatusEffectSystem():ApplyStatusEffect(player:GetEntityID(), movementRestriction, player:GetRecordID(), player:GetEntityID());
end

feature.onDisable = function ()
    ResetInput();
    TellCheck("turned off");

    Game.GetStatusEffectSystem():RemoveStatusEffect(Game.GetPlayer():GetEntityID(), movementRestriction);
end

-- Hotkeys
feature.setupHotkeys = function (_)
    registerInput("noclip_increase_speed", "Increase NoClip speed", function (pressed)
        if not pressed then return end;

        SetSetting("noclip.speed", GetSpeed() + 0.5);
    end)

    registerInput("noclip_decrease_speed", "Decrease NoClip speed", function (pressed)
        if not pressed then return end;

        SetSetting("noclip.speed", math.max(GetSpeed() - 0.5, 0));
    end)
end

---@param deltaTime number
feature.onUpdate = function (_, deltaTime)
    local player = Game.GetPlayer();

    if check.tellAt > 0 and os.clock() >= check.tellAt then
        check.tellAt = 0;
        TellCheck("checked");
    end

    check.updates = check.updates + 1;

    -- Vehicle moves player by itself
    if not player or player:GetMountedVehicle() ~= nil then
        check.mounted = check.mounted + 1;
        check.put, check.last = nil, nil;

        return;
    end

    -- Key which was held when the menu got opened would be "held" forever: the game does not see it being released
    if IsMenuShown() then
        check.menu = check.menu + 1;
        ResetInput();
    end

    deltaTime = math.min(deltaTime or 0, maxDeltaTime);

    local distance = GetSpeed() * metersPerSpeedUnit * deltaTime;

    if input.fast then
        distance = distance * sprintMultiplier;
    end

    local vertical = 0;

    if input.up then
        vertical = vertical + 1;
    end

    if input.down then
        vertical = vertical - 1;
    end

    local cameraSystem = Game.GetCameraSystem();
    local forward = cameraSystem:GetActiveCameraForward();
    local right = cameraSystem:GetActiveCameraRight();
    local position = player:GetWorldPosition();

    local newPosition = Vector4.new(
        position.x + (forward.x * input.forward + right.x * input.right) * distance,
        position.y + (forward.y * input.forward + right.y * input.right) * distance,
        position.z + (forward.z * input.forward + right.z * input.right + vertical) * distance,
        position.w
    );

    if check.put and check.last then
        check.moved = check.moved + GetDistance(position, check.last);
        check.off = math.max(check.off, GetDistance(position, check.put));
    end

    -- A flight which does not work is told about while the player is still in what keeps them in place.
    -- What was asked for on the updates before should be made by now: a few updates in a row say it is not.
    if check.asked > 5 and check.moved < check.asked * 0.2 then
        check.failing = check.failing + 1;
    else
        check.failing = 0;
    end

    if not check.isFailureTold and check.failing >= failingUpdates then
        check.isFailureTold = true;
        TellCheck("the player does not go where they are put");
    end

    check.asked = check.asked + GetDistance(newPosition, position);
    check.put, check.last = newPosition, position;

    -- Teleporting is the only way to go through the walls, so it is done on every frame, even when standing still:
    -- this is what keeps player in the air. Distance depends on the frame time, that makes the flight smooth.
    Game.GetTeleportationFacility():Teleport(player, newPosition, EulerAngles.new(0, 0, player:GetWorldYaw() + TakeTurn(deltaTime)));
end

---@param label string
---@param key string Setting key
---@param value number
---@param max number
local function DrawSettingSlider(label, key, value, max)
    local newValue, changed = ImGui.SliderFloat(label, value, 0, max);

    if changed then
        SetSetting(key, newValue);
    end
end

feature.onDraw = function (_)
    DrawSettingSlider("Speed", "noclip.speed", GetSpeed(), 15);
    DrawSettingSlider("Turning speed", "noclip.turnSpeed", GetTurnSpeed(), 3);
end

RegisterFeature("Player", feature);
