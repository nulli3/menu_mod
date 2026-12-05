require 'features';
require 'settings';
require 'ui/theme';
require 'ui/widgets';
require 'utils/interval';
require 'utils/log';
require 'utils/mod_native';

local feature = NewFeature("debugview", "Debug view");

feature.group = "Render";

feature.description = {
    "The world is drawn in one of the engine's debug views.",
    "",
    "It needs the native library of the mod (RED4ext)."
};

feature.needsEnabling = true;

---@class DebugViewMode
---@field id string The setting keeps it
---@field name string
---@field mode string Name of the EEnvManagerModifier option

---The engine has 88 modes. These are the ones the shipping renderer draws in full: they select its debug frame
---graph. Most of the others only switch lighting and post-processing off, and the hit proxies view comes out
---broken (see native\src\DebugView.cpp).
---@type DebugViewMode[]
local modes = {
    { id = "wireframe", name = "Wireframe", mode = "EMM_WireframeSolid" },
    { id = "wireframe_seethrough", name = "Wireframe (see-through)", mode = "EMM_WireframeSeethrough" },
    { id = "overdraw", name = "Overdraw", mode = "EMM_Overdraw" },
    { id = "overdraw_seethrough", name = "Overdraw (see-through)", mode = "EMM_OverdrawSeethrough" }
};

---@type table<string, DebugViewMode>
local modesById = {};

for _, mode in ipairs(modes) do
    modesById[mode.id] = mode;
end

local normalMode = "EMM_None";

---@return DebugViewMode
local function GetMode()
    -- The settings may hold a mode the mod does not have
    return modesById[GetSettingString("debugview.mode", modes[1].id)] or modes[1];
end

feature.getSettingsDescription = function ()
    return string.lower(GetMode().name);
end

---The number of the mode the engine was given: nil while the normal picture is on, and when the mode was not set
---@type integer?
local applied = nil;

---True when the mode could not be set: the menu says so
local isFailed = false;

---The failure is written to the log once per enabling, not on every retry
local isFailureLogged = false;

local isCheckNeeded = NewInterval(1);

local function Apply()
    local mode = GetMode();

    local isSelectable = IsDebugViewSelectable();

    applied = isSelectable and SetDebugView(mode.mode) or nil;
    isFailed = applied == nil;

    LogDebug(feature.id, "%s: %s", mode.mode, tostring(applied));

    -- A missing library is not an error: the menu tells what to install
    if isFailed and isSelectable and not isFailureLogged then
        isFailureLogged = true;
        spdlog.error(string.format("[MenuMod] %s: the debug view %s was not set.", feature.id, mode.mode));
    end
end

local function Restore()
    if applied ~= nil then
        SetDebugView(normalMode);
    end

    applied = nil;
    isFailed = false;
end

-- This is called when a save is loaded as well: the engine starts a loaded world with the normal picture
feature.onEnable = function ()
    isFailureLogged = false;
    Apply();
end

feature.onUpdate = function ()
    if not IsDebugViewSelectable() or not isCheckNeeded() then
        return;
    end

    -- The mode is set again if it could not be set before, or if the engine has dropped it
    if applied == nil or GetDebugView() ~= applied then
        Apply();
    end
end

feature.onDisable = Restore;

-- The mode is the engine's: it would outlive a reload of the mods
feature.onShutdown = Restore;

feature.onDraw = function ()
    if not feature.enabled then return end;

    if isFailed then
        DrawWrappedText(Theme.warning, GetModNativeAdvice("what selects the debug view"));
    end

    local picked = GetMode();

    for index, mode in ipairs(modes) do
        if DrawRowRadioButton(index == 1, mode.name, mode.id == picked.id) and mode.id ~= picked.id then
            SetSetting("debugview.mode", mode.id);
            isFailureLogged = false;
            Apply();
        end
    end
end

RegisterFeature("Visuals", feature);
