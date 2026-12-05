---Keeps the view on a place of the game world by turning the view itself.
---
---The native library of the mod can add a turn to what the game takes for the turn of the player on a frame
---(TurnGameView of utils/mod_native.lua). The game turns the view by exactly as many degrees as it is asked for,
---whatever the sensitivity of the mouse and the zoom of the weapon are, and the view shows all of it
---on the next frame: this was measured in the game. So there is nothing to find out and nothing to wait for:
---the view is put on the place in one step, by turning it by what is left to turn.
---
---The place is taken where it will be on the next frame, when the turn is seen, from how it has moved against
---the camera so far: this is what keeps the view on somebody who runs, and while the player jumps.
---
---The view can be given a time to get to the place instead (a turn time): then it is put not on the place,
---but as far from it as is left of the way at that moment. The way gets shorter gently at both ends, and the place
---is followed all along, so the view does not fall behind somebody who moves. When the time is over,
---the view is on the place and is kept there the same way as without a turn time.
---
---What is here only counts the turn: the one who uses it gives the turn to the game.

---Lua of Cyber Engine Tweaks has this function, the newer ones took its job to math.atan
local atan2 = math.atan2 or math.atan;

---How much of the newest speed of the place its speed is made of: the rest is what the speed was
local speedRate = 0.8;

---A place which went further than this (meters) in one frame is another place, not a fast one
local maxStep = 3;

---@param degrees number
---@return number degrees The same angle, between -180 and 180
local function WrapAngle(degrees)
    return (degrees + 180) % 360 - 180;
end

---@param x number From the camera to the place
---@param y number
---@param z number
---@return number? yaw Degrees to the left of the Y axis the place is at. Nothing when it is where the camera is.
---@return number? pitch Degrees up
local function GetAngles(x, y, z)
    local flat = math.sqrt(x * x + y * y);

    if flat < 0.01 and math.abs(z) < 0.01 then
        return nil, nil;
    end

    return math.deg(atan2(-x, y)), math.deg(atan2(z, flat));
end

---@param passed number Seconds since the view has started to turn to the place
---@param turnTime number Seconds it is given to get there
---@return number share How much of the way is still left then. The view starts and stops gently: it is slow at both ends.
local function GetTurnLeft(passed, turnTime)
    if turnTime <= 0 or passed >= turnTime then
        return 0;
    end

    local done = math.max(0, passed / turnTime);

    return 1 - done * done * (3 - 2 * done);
end

---@class ViewAim
---@field Reset fun() Should be called when the view is taken: how the place has moved before means nothing anymore
---@field Retarget fun() Should be called when the place is another one now (somebody else is followed): the view turns to the new place from where it is
---@field Update fun(forwardX: number, forwardY: number, forwardZ: number, x: number, y: number, z: number, deltaTime: number, turnTime: number?): number?, number? Should be called on every frame the view is held, with where the camera looks, the way from the camera to the place, the seconds since the previous frame and the seconds the view is given to get to the place (none: it is put there at once). Tells the degrees the view is to be turned by on this frame, to the left and up: nothing when the place is where the camera is.

---@return ViewAim
function NewViewAim()
    ---The way to the place on the previous frame
    ---@type number?
    local lastX = nil;
    local lastY, lastZ = 0, 0;

    ---How fast the place goes against the camera, meters per second
    local speedX, speedY, speedZ = 0, 0, 0;

    ---How long a frame takes, seconds
    ---@type number?
    local frameTime = nil;

    ---The turn to the place, when the view is given a time to get there. A turn starts when the view is taken
    ---and when the place becomes another one: 'isDue' tells that. 'passed' is the seconds since it has started,
    ---'yaw' and 'pitch' are where the view was from the place then.
    local turn = { isDue = true, passed = 0, yaw = 0, pitch = 0 };

    local aim = {};

    function aim.Reset()
        lastX = nil;
        speedX, speedY, speedZ = 0, 0, 0;
        turn.isDue = true;
    end

    function aim.Retarget()
        aim.Reset();
    end

    function aim.Update(forwardX, forwardY, forwardZ, x, y, z, deltaTime, turnTime)
        local yaw = math.deg(atan2(-forwardX, forwardY));
        local pitch = math.deg(math.asin(math.max(-1, math.min(1, forwardZ))));

        ---Seconds this frame is taken to have lasted
        local passed = frameTime or 0;

        if deltaTime and deltaTime > 0.0005 and deltaTime < 0.5 then
            frameTime = frameTime and frameTime + (deltaTime - frameTime) * 0.2 or deltaTime;
            passed = deltaTime;

            if lastX then
                local dx, dy, dz = x - lastX, y - lastY, z - lastZ;

                if dx * dx + dy * dy + dz * dz > maxStep * maxStep then
                    speedX, speedY, speedZ = 0, 0, 0;
                    turn.isDue = true;
                else
                    speedX = speedX + (dx / deltaTime - speedX) * speedRate;
                    speedY = speedY + (dy / deltaTime - speedY) * speedRate;
                    speedZ = speedZ + (dz / deltaTime - speedZ) * speedRate;
                end
            end
        end

        lastX, lastY, lastZ = x, y, z;

        -- Where the place is now, and a frame later, when the turn is seen
        local ahead = frameTime or 0;
        local nowYaw, nowPitch = GetAngles(x, y, z);
        local wantYaw, wantPitch = GetAngles(x + speedX * ahead, y + speedY * ahead, z + speedZ * ahead);

        if not nowYaw or not wantYaw then
            turn.isDue = true;

            return nil, nil;
        end

        if turnTime and turnTime > 0 then
            if turn.isDue then
                -- A turn starts from where the view is
                turn.isDue = false;
                turn.passed = 0;
                turn.yaw, turn.pitch = WrapAngle(yaw - nowYaw), pitch - nowPitch;
            else
                turn.passed = turn.passed + passed;
            end

            -- The view is wanted not on the place, but as far from it as is left of the way by then
            local left = GetTurnLeft(turn.passed + ahead, turnTime);

            wantYaw, wantPitch = wantYaw + turn.yaw * left, wantPitch + turn.pitch * left;
        else
            -- A turn time which is picked later is for the next one who is followed: the view is on this one already
            turn.isDue = false;
            turn.passed = math.huge;
        end

        return WrapAngle(wantYaw - yaw), wantPitch - pitch;
    end

    return aim;
end
