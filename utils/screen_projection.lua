require 'utils/interval';
require 'utils/log';

---Tells where on the screen a place of the game world is, for the things which are drawn over the game.
---The game is asked about its camera once per frame, the rest is counted here: asking the game about every place
---would be many times slower.

---@class ScreenProjection What the camera of the game is like at the moment
---@field x number Where the camera is
---@field y number
---@field z number
---@field forwardX number Where it looks
---@field forwardY number
---@field forwardZ number
---@field rightX number
---@field rightY number
---@field rightZ number
---@field upX number
---@field upY number
---@field upZ number
---@field scaleX number How many pixels aside of the middle of the screen a place is drawn when it is as far aside as it is ahead
---@field scaleY number The same for up and down
---@field centerX number Middle of the screen, in pixels
---@field centerY number
---@field width number Size of the screen, in pixels
---@field height number

---A place which is closer to the camera than this (or behind it) has no place on the screen
local minDepth = 0.1;

---The same table is filled on every frame
---@type ScreenProjection
local projection = {};

---@param message string
local function Log(message)
    LogDebug("screen projection", message);
end

---@param position Vector4?
---@return boolean isPlace False for what the game gives when it does not know: nothing or zeros
local function IsPlace(position)
    return position ~= nil and (position.x ~= 0 or position.y ~= 0 or position.z ~= 0);
end

---@type Transform?
local cameraTransform = nil;

---@class CameraPositionSource A way to find out where the camera is
---@field name string
---@field ask fun(cameraSystem: CameraSystem): Vector4?

---The game has one function for it, which fills the transform it is given: its own scripts use it this way.
---The scripts do not tell if CET sees it the same way: it may hand the transform back as one more result instead,
---and then it takes no arguments. So both ways are tried, and the camera of the first person view is the last resort:
---that one is not where the player looks from in a vehicle seen from the outside.
---@type CameraPositionSource[]
local positionSources = {
    {
        name = "transform which is filled",
        ask = function (cameraSystem)
            cameraTransform = cameraTransform or Transform.new();

            if cameraSystem:GetActiveCameraWorldTransform(cameraTransform) then
                return cameraTransform.position;
            end
        end
    },
    {
        name = "transform which is returned",
        ask = function (cameraSystem)
            local isFound, transform = cameraSystem:GetActiveCameraWorldTransform();

            if isFound and transform then
                return transform.position;
            end
        end
    },
    {
        name = "first person camera",
        ask = function ()
            local player = Game.GetPlayer();
            local camera = player and player:GetFPPCameraComponent();

            if camera then
                return Matrix.GetTranslation(camera:GetLocalToWorld());
            end
        end
    }
};

---The way which has worked: the others are not tried anymore
---@type CameraPositionSource?
local positionSource = nil;

---While no way works, they are not tried on every frame
local isSourceSearchDue = NewInterval(1);
local isSourceFailureLogged = false;

---@param cameraSystem CameraSystem
---@return Vector4? position Nothing when the game does not tell where the camera is
local function GetCameraPosition(cameraSystem)
    if positionSource then
        local position = positionSource.ask(cameraSystem);

        if IsPlace(position) then
            return position;
        end

        return nil;
    end

    if not isSourceSearchDue() then
        return nil;
    end

    for _, source in ipairs(positionSources) do
        -- The way which is not the one of CET fails with an error about the arguments
        local isSucceeded, position = pcall(source.ask, cameraSystem);

        if isSucceeded and IsPlace(position) then
            positionSource = source;
            Log(string.format("the camera is found with '%s', it is at %.2f, %.2f, %.2f.", source.name, position.x, position.y, position.z));

            return position;
        end
    end

    if not isSourceFailureLogged then
        isSourceFailureLogged = true;
        Log("the game does not tell where the camera is, so nothing can be drawn over the game for now.");
    end

    return nil;
end

---@param cameraSystem CameraSystem
---@return number degrees
local function GetFov(cameraSystem)
    local fov = cameraSystem:GetActiveCameraFOV();

    -- The scripts of the game use about 51 degrees (0.89 radian) when the camera tells nothing
    if type(fov) ~= "number" or fov < 1 or fov > 179 then
        return 51;
    end

    return fov;
end

---@param cameraSystem CameraSystem
---@param height number Height of the screen, in pixels
---@return number scale The scale counted from the field of view of the camera: the game counts it from top to bottom
local function GetFovScale(cameraSystem, height)
    return height / 2 / math.tan(math.rad(GetFov(cameraSystem)) / 2);
end

---How far ahead of the camera the places the game is asked about are, and how far aside of the first one the others are
local probeDistance = 10;
local probeOffset = 2.5;

---@param cameraSystem CameraSystem
---@param aside number
---@param above number
---@return Vector4? onScreen Where the game says the place is. What the numbers mean is found out by the caller.
local function Probe(cameraSystem, aside, above)
    local p = projection;

    return cameraSystem:ProjectPoint(Vector4.new(
        p.x + p.forwardX * probeDistance + p.rightX * aside + p.upX * above,
        p.y + p.forwardY * probeDistance + p.rightY * aside + p.upY * above,
        p.z + p.forwardZ * probeDistance + p.rightZ * aside + p.upZ * above,
        1));
end

---@param value number
---@return boolean
local function IsUsable(value)
    -- Not a number is not equal to itself
    return type(value) == "number" and value == value and value > 0 and value < math.huge;
end

---What the scale of the last frame was counted from: it is written to the log when it changes, but not forever
---@type string?
local loggedScaleSource = nil;
local scaleLogsLeft = 8;

---How many times bigger than the scale of the field of view the last scale the game has told was.
---It is used when the game tells nothing useful for a frame: the boxes should not change their size for that frame.
---@type number?
local zoomX = nil;
---@type number?
local zoomY = nil;

---The field of view does not tell everything: it is not known if it follows the zoom of a scope, for one.
---The game has a function which tells where on the screen a place is, so three places are shown to it:
---one right ahead of the camera, one to the right of it and one above. How far apart they end up gives the scale.
---What the function counts in is not told anywhere, so it is recognised by where the place right ahead ends up:
---it is the middle of the screen, which is 0 when the screen goes from -1 to 1, 0.5 when it goes from 0 to 1,
---and a half of the screen size when these are pixels.
---@param cameraSystem CameraSystem
---@param fovScale number
---@return number? scaleX Nothing when what the game says makes no sense
---@return number? scaleY
---@return string? details For the log
local function GetProbedScale(cameraSystem, fovScale)
    local middle = Probe(cameraSystem, 0, 0);
    local right = Probe(cameraSystem, probeOffset, 0);
    local top = Probe(cameraSystem, 0, probeOffset);

    if not middle or not right or not top then
        return nil, nil, "the game has told nothing";
    end

    local details = string.format("middle %.4f, %.4f, %.4f, %.4f; right %.4f, %.4f; top %.4f, %.4f",
                                  middle.x, middle.y, middle.z, middle.w, right.x, right.y, top.x, top.y);

    local unitX, unitY;

    if math.abs(middle.x) <= 0.2 and math.abs(middle.y) <= 0.2 then
        unitX, unitY = projection.width / 2, projection.height / 2;
    elseif math.abs(middle.x - 0.5) <= 0.1 and math.abs(middle.y - 0.5) <= 0.1 then
        unitX, unitY = projection.width, projection.height;
    elseif math.abs(middle.x - projection.centerX) <= projection.width * 0.1 and math.abs(middle.y - projection.centerY) <= projection.height * 0.1 then
        unitX, unitY = 1, 1;
    else
        return nil, nil, details;
    end

    local scaleX = math.abs(right.x - middle.x) * unitX * probeDistance / probeOffset;
    local scaleY = math.abs(top.y - middle.y) * unitY * probeDistance / probeOffset;

    if not IsUsable(scaleX) or not IsUsable(scaleY) then
        return nil, nil, details;
    end

    -- Pixels are square, and a scope does not zoom in more than a few times
    local ratio = scaleX / scaleY;
    local zoom = scaleY / fovScale;

    if ratio < 0.8 or ratio > 1.25 or zoom < 0.3 or zoom > 30 then
        return nil, nil, details;
    end

    return scaleX, scaleY, details;
end

---@param cameraSystem CameraSystem
local function UpdateScale(cameraSystem)
    local fovScale = GetFovScale(cameraSystem, projection.height);
    local scaleX, scaleY, details = GetProbedScale(cameraSystem, fovScale);
    local source = "what the game says about three places";

    if scaleX and scaleY then
        zoomX, zoomY = scaleX / fovScale, scaleY / fovScale;
    elseif zoomX and zoomY then
        scaleX, scaleY = fovScale * zoomX, fovScale * zoomY;
        source = "the field of view and what the game has said before";
    else
        scaleX, scaleY = fovScale, fovScale;
        source = "the field of view";
    end

    projection.scaleX = scaleX;
    projection.scaleY = scaleY;

    if loggedScaleSource ~= source and scaleLogsLeft > 0 then
        loggedScaleSource = source;
        scaleLogsLeft = scaleLogsLeft - 1;

        Log(string.format("the scale is counted from %s: %.1f by %.1f pixels on the screen of %d by %d, the field of view gives %.1f (%.2f degrees). The game says: %s.",
                          source, scaleX, scaleY, projection.width, projection.height, fovScale, GetFov(cameraSystem), tostring(details)));
    end
end

---Asks the game about its camera
---@return ScreenProjection? projection Nothing when the game does not tell where its camera is
local function AskForProjection()
    local cameraSystem = Game.GetCameraSystem();

    if not cameraSystem then
        return nil;
    end

    local position = GetCameraPosition(cameraSystem);

    if not position then
        return nil;
    end

    local forward = cameraSystem:GetActiveCameraForward();
    local right = cameraSystem:GetActiveCameraRight();
    local up = cameraSystem:GetActiveCameraUp();
    local width, height = GetDisplayResolution();

    if not forward or not right or not up or not IsUsable(width) or not IsUsable(height) then
        return nil;
    end

    projection.x, projection.y, projection.z = position.x, position.y, position.z;
    projection.forwardX, projection.forwardY, projection.forwardZ = forward.x, forward.y, forward.z;
    projection.rightX, projection.rightY, projection.rightZ = right.x, right.y, right.z;
    projection.upX, projection.upY, projection.upZ = up.x, up.y, up.z;
    projection.width, projection.height = width, height;
    projection.centerX, projection.centerY = width / 2, height / 2;

    UpdateScale(cameraSystem);

    return projection;
end

---When the game was asked about its camera the last time, and what it has told
---@type number?
local askedTime = nil;
---@type ScreenProjection?
local askedProjection = nil;

---Should be called from the update hook, on every frame the camera is needed: this is where the game is asked about it.
---More than one feature may need the camera: the game is asked once for all of them. The clock of Lua counts
---in milliseconds, and a frame takes longer than that, so the same time means the same frame.
---@return ScreenProjection? projection Nothing when the game does not tell where its camera is
function GetScreenProjection()
    local now = os.clock();

    if askedTime ~= now then
        askedTime = now;
        askedProjection = AskForProjection();
    end

    return askedProjection;
end

---@param p ScreenProjection
---@param x number Place in the game world
---@param y number
---@param z number
---@return number? screenX Nothing when the place is behind the camera or right at it
---@return number? screenY
---@return number? depth How far ahead of the camera the place is, in meters
function ProjectToScreen(p, x, y, z)
    local dx, dy, dz = x - p.x, y - p.y, z - p.z;
    local depth = dx * p.forwardX + dy * p.forwardY + dz * p.forwardZ;

    if depth < minDepth then
        return nil;
    end

    return p.centerX + (dx * p.rightX + dy * p.rightY + dz * p.rightZ) * p.scaleX / depth,
           p.centerY - (dx * p.upX + dy * p.upY + dz * p.upZ) * p.scaleY / depth,
           depth;
end
