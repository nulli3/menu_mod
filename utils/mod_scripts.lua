---Scripts of the mod: scripts\menu_mod.reds of the repository, which goes to 'r6\scripts\menu_mod' folder of the game.
---They do what Lua can't do through Cyber Engine Tweaks. The game compiles them when it starts, and only when
---redscript is installed, so the features which need them have to ask if they are there.

---Version of the scripts the Lua code is written for: MenuModScriptsVersion of the scripts has to tell this much or more
local neededVersion = 1;

---What the game has said. The scripts can't appear or go away while the game runs, so it is asked once.
---@type integer|false|nil Nothing while the game was not asked, false when it has no scripts of the mod
local installedVersion = nil;

---@return integer|false version
local function GetInstalledVersion()
    if installedVersion == nil then
        -- Cyber Engine Tweaks raises an error for a function the game does not have
        local isFound, version = pcall(function ()
            return Game.MenuModScriptsVersion();
        end);

        installedVersion = isFound and type(version) == "number" and version or false;

        spdlog.info(string.format("[MenuMod] scripts of the mod: %s.",
                                  installedVersion and ("version " .. installedVersion) or "not found"));
    end

    return installedVersion;
end

---@return boolean isReady Tells if the game has the scripts of the mod, and they are not older than the mod needs
function AreModScriptsReady()
    local version = GetInstalledVersion();

    return version ~= false and version >= neededVersion;
end

---@return string text What has to be done to get the scripts, for the menu
function GetModScriptsAdvice()
    if GetInstalledVersion() then
        return "The scripts of the mod are older than the rest of it. Put menu_mod.reds of the mod into "
            .. "'r6\\scripts\\menu_mod' folder of the game and restart the game.";
    end

    return "This needs the scripts of the mod, which the game does not have. Install redscript, "
        .. "put menu_mod.reds of the mod into 'r6\\scripts\\menu_mod' folder of the game and restart the game.";
end
