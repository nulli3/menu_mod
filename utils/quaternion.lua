---How things of the game world are turned, counted without asking the game. A turn is a quaternion: four numbers
---(x, y, z, w), which the game calls i, j, k, r. The functions take and give plain numbers, so nothing is made
---for the game on every frame. The axes are the ones of the game: X is to the right, Y is ahead, Z is up.

---@param x number
---@param y number
---@param z number
---@param w number
---@return number x The same turn, with the length of 1: counting adds up small errors
---@return number y
---@return number z
---@return number w
function NormalizeQuaternion(x, y, z, w)
    local length = math.sqrt(x * x + y * y + z * z + w * w);

    -- Not a turn at all: no turn is given
    if length < 0.000001 then
        return 0, 0, 0, 1;
    end

    return x / length, y / length, z / length, w / length;
end

---@param ax number The turn which is made second
---@param ay number
---@param az number
---@param aw number
---@param bx number The turn which is made first
---@param by number
---@param bz number
---@param bw number
---@return number x Both turns as one
---@return number y
---@return number z
---@return number w
function MultiplyQuaternions(ax, ay, az, aw, bx, by, bz, bw)
    return aw * bx + ax * bw + ay * bz - az * by,
           aw * by - ax * bz + ay * bw + az * bx,
           aw * bz + ax * by - ay * bx + az * bw,
           aw * bw - ax * bx - ay * by - az * bz;
end

---@param axisX number The axis, of the length of 1
---@param axisY number
---@param axisZ number
---@param angle number Radians, counter-clockwise when the axis points at the one who looks
---@return number x The turn around the axis
---@return number y
---@return number z
---@return number w
function GetAxisQuaternion(axisX, axisY, axisZ, angle)
    local sine = math.sin(angle / 2);

    return axisX * sine, axisY * sine, axisZ * sine, math.cos(angle / 2);
end

---@param rightX number Where the right side of something points
---@param rightY number
---@param rightZ number
---@param forwardX number Where its front points
---@param forwardY number
---@param forwardZ number
---@return number x How it is turned
---@return number y
---@return number z
---@return number w
function GetAxesQuaternion(rightX, rightY, rightZ, forwardX, forwardY, forwardZ)
    local length = math.sqrt(forwardX * forwardX + forwardY * forwardY + forwardZ * forwardZ);

    if length < 0.000001 then
        return 0, 0, 0, 1;
    end

    forwardX, forwardY, forwardZ = forwardX / length, forwardY / length, forwardZ / length;

    -- The top is square to both, and the right side is counted again from the two: the three are square
    -- to each other then, whatever was given
    local upX = rightY * forwardZ - rightZ * forwardY;
    local upY = rightZ * forwardX - rightX * forwardZ;
    local upZ = rightX * forwardY - rightY * forwardX;

    length = math.sqrt(upX * upX + upY * upY + upZ * upZ);

    if length < 0.000001 then
        return 0, 0, 0, 1;
    end

    upX, upY, upZ = upX / length, upY / length, upZ / length;
    rightX = forwardY * upZ - forwardZ * upY;
    rightY = forwardZ * upX - forwardX * upZ;
    rightZ = forwardX * upY - forwardY * upX;

    -- The three are the columns of a matrix: the usual way from a matrix to a quaternion, which divides by
    -- the biggest of the four numbers
    local trace = rightX + forwardY + upZ;

    if trace > 0 then
        local scale = math.sqrt(trace + 1) * 2;

        return (forwardZ - upY) / scale, (upX - rightZ) / scale, (rightY - forwardX) / scale, scale / 4;
    end

    if rightX > forwardY and rightX > upZ then
        local scale = math.sqrt(1 + rightX - forwardY - upZ) * 2;

        return scale / 4, (forwardX + rightY) / scale, (upX + rightZ) / scale, (forwardZ - upY) / scale;
    end

    if forwardY > upZ then
        local scale = math.sqrt(1 + forwardY - rightX - upZ) * 2;

        return (forwardX + rightY) / scale, scale / 4, (upY + forwardZ) / scale, (upX - rightZ) / scale;
    end

    local scale = math.sqrt(1 + upZ - rightX - forwardY) * 2;

    return (upX + rightZ) / scale, (upY + forwardZ) / scale, scale / 4, (rightY - forwardX) / scale;
end

---@param qx number The turn
---@param qy number
---@param qz number
---@param qw number
---@param x number A direction, or a place counted from what is turned
---@param y number
---@param z number
---@return number x The same after the turn
---@return number y
---@return number z
function RotateVector(qx, qy, qz, qw, x, y, z)
    local crossX = (qy * z - qz * y) * 2;
    local crossY = (qz * x - qx * z) * 2;
    local crossZ = (qx * y - qy * x) * 2;

    return x + qw * crossX + qy * crossZ - qz * crossY,
           y + qw * crossY + qz * crossX - qx * crossZ,
           z + qw * crossZ + qx * crossY - qy * crossX;
end

---Converts a rotation to yaw, pitch and roll, which are applied in the order roll (around Y, the forward axis),
---pitch (around X, the right axis), yaw (around Z, the up axis). GetAnglesQuaternion is the inverse.
---@param x number
---@param y number
---@param z number
---@param w number
---@return number yaw Radians, -pi..pi
---@return number pitch Radians, -pi/2..pi/2
---@return number roll Radians, -pi..pi. Zero at a pitch of 90 degrees up or down (gimbal lock), where yaw and roll
---turn around the same axis: yaw carries both then.
function GetQuaternionAngles(x, y, z, w)
    -- The third row and the second column of the rotation matrix are enough
    local sine = math.max(-1, math.min(1, 2 * (y * z + w * x)));
    local pitch = math.asin(sine);

    if math.abs(sine) > 0.99999 then
        return math.atan2(2 * (x * y + w * z), 1 - 2 * (y * y + z * z)), pitch, 0;
    end

    return math.atan2(2 * (w * z - x * y), 1 - 2 * (x * x + z * z)), pitch,
           math.atan2(2 * (w * y - x * z), 1 - 2 * (x * x + y * y));
end

---@param yaw number Radians
---@param pitch number
---@param roll number
---@return number x The rotation with these angles (see GetQuaternionAngles)
---@return number y
---@return number z
---@return number w
function GetAnglesQuaternion(yaw, pitch, roll)
    local x, y, z, w = MultiplyQuaternions(math.sin(pitch / 2), 0, 0, math.cos(pitch / 2),
                                           0, math.sin(roll / 2), 0, math.cos(roll / 2));

    return MultiplyQuaternions(0, 0, math.sin(yaw / 2), math.cos(yaw / 2), x, y, z, w);
end

---Snaps a rotation to an angle grid: its yaw, pitch and roll are each rounded to a multiple of the step
---@param x number
---@param y number
---@param z number
---@param w number
---@param step number Radians
---@return number x
---@return number y
---@return number z
---@return number w
function SnapQuaternion(x, y, z, w, step)
    local yaw, pitch, roll = GetQuaternionAngles(x, y, z, w);

    return GetAnglesQuaternion(math.floor(yaw / step + 0.5) * step, math.floor(pitch / step + 0.5) * step,
                               math.floor(roll / step + 0.5) * step);
end

---@param fromX number How something is turned
---@param fromY number
---@param fromZ number
---@param fromW number
---@param toX number How it should be turned
---@param toY number
---@param toZ number
---@param toW number
---@return number x The shortest turn from the first to the second, around the axes of the world: the axis of the turn,
---as long as the angle is, in radians
---@return number y
---@return number z
function GetRotationBetween(fromX, fromY, fromZ, fromW, toX, toY, toZ, toW)
    local x, y, z, w = MultiplyQuaternions(toX, toY, toZ, toW, -fromX, -fromY, -fromZ, fromW);

    -- The same turn the other way round is the longer one
    if w < 0 then
        x, y, z, w = -x, -y, -z, -w;
    end

    local sine = math.sqrt(x * x + y * y + z * z);

    if sine < 0.000001 then
        return 0, 0, 0;
    end

    local scale = 2 * math.atan2(sine, w) / sine;

    return x * scale, y * scale, z * scale;
end
