---Creates a function for the things that should not run on every update.
---The returned function says 'true' only when the given time has passed since it said so the last time.
---@param seconds number
---@return fun(): boolean
function NewInterval(seconds)
    local lastTime = 0;

    return function()
        local now = os.clock();

        if (now - lastTime) <= seconds then
            return false;
        end

        lastTime = now;

        return true;
    end
end
