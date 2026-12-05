---@class Feature
---@field id string Feature identifier. For internal use only.
---@field name string Feature name. Shown in the tab title.
---@field description string[] Feature description. Shown in the menu.
---@field group string? Name of the group the feature is shown in, inside of its section. Features of small sections need none.
---@field needsEnabling boolean Does this feature needs 'enable' checkbox?
---@field enabled boolean Is this feature enabled?
---@field onInit function Init hook. Called once when the mod is loaded, this is the place for Observe/Override.
---@field onSessionStart function Session hook. Called every time a save is loaded, whether the feature is enabled or not.
---@field onEnable function Enable hook. Called when the feature gets enabled, and every time a save is loaded while it is enabled.
---@field onDisable function Disable hook.
---@field getSettingsDescription function This is a function that should return a short text with the current settings of the feature (or nil when there's nothing to show).
---@field setupHotkeys function Setup hotkeys hook.
---@field onDraw function Draw hook. Called while the menu shows the feature: this is the place for its controls.
---@field onScreenDraw function? Screen hook, for the features which draw over the game. Called on every frame while a save is loaded and the feature is enabled, whether the menu is open or not. It should only draw: the game is asked about things in the update hook.
---@field onUpdate fun(self: Feature, deltaTime: number) Update hook. Called on every frame while a save is loaded.
---@field onShutdown function? Shutdown hook, for the features which change something in the game they would not find again. Called when the mod is being unloaded while a save is loaded and the feature is enabled: the mods are reloaded or the game is closed.
---@return Feature
function NewFeature(id, name)
    return {
        id = id,
        name = name,
        description = {},
        needsEnabling = false,
        enabled = true,
        onInit = function() end,
        onSessionStart = function() end,
        onEnable = function() end,
        onDisable = function() end,
        getSettingsDescription = function() end,
        setupHotkeys = function() end,
        onDraw = function() end,
        onUpdate = function() end
    };
end
