require 'settings';

local debugSetting = "menu.debugLog";

---Does the mod write to its log what it does and what the game answers? It does not, until it is asked for in the main
---section of the menu: there are a lot of those lines, and they are of use only to the one who looks for a bug.
---What has gone wrong is written to the log whatever this says.
---@return boolean
function IsDebugLogOn()
    return GetSettingBool(debugSetting, false);
end

---@param isOn boolean
function SetDebugLogOn(isOn)
    SetSetting(debugSetting, isOn);
end

---Writes a line to the log of the mod while the debug log is on. Cyber Engine Tweaks keeps the log in memory until
---the game is closed, and writes it down at once for a warning: the line is said as one, so it can be read while
---the game runs.
---@param source string Who tells it: the id of a feature, or what a part of the mod is called in the log
---@param message string
---@param ... any When given, the message is a format of string.format, and these go into it
function LogDebug(source, message, ...)
    if not IsDebugLogOn() then
        return;
    end

    if select("#", ...) > 0 then
        message = string.format(message, ...);
    end

    spdlog.warning(string.format("[MenuMod] %s: %s", source, message));
end
