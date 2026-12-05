require 'feature';
require 'settings';
require 'notifications';

---@type table<string, table<integer, Feature>>
Sections = {};

---Section names, in the order the menu shows them: a section goes where its first feature was registered
---@type table<integer, string>
SectionKeys = {};

---@type table<integer, Feature>
Features = {};

---@type table<string, Feature>
local featuresById = {};

---Registers feature
---@param section string Section name
---@param feature Feature
function RegisterFeature(section, feature)
    -- Settings, key bindings and the log tell features apart by the identifier, so two features can't share one
    if featuresById[feature.id] ~= nil then
        error(string.format("Feature identifier '%s' is taken by '%s', '%s' needs another one.",
                            feature.id, featuresById[feature.id].name, feature.name), 2);
    end

    featuresById[feature.id] = feature;
    section = string.upper(section);

    if Sections[section] == nil then
        Sections[section] = {};

        table.insert(SectionKeys, section);
    end

    table.insert(Features, feature);
    table.insert(Sections[section], feature);
end

---Splits features in two groups: the ones with 'enable' checkbox and the ones that only have their own controls
---@param features table<integer, Feature>
---@return table<integer, Feature> simpleFeatures
---@return table<integer, Feature> complexFeatures
function SplitFeatures(features)
    local simpleFeatures = {};
    local complexFeatures = {};

    for _, feature in ipairs(features) do
        if feature.needsEnabling then
            table.insert(simpleFeatures, feature);
        else
            table.insert(complexFeatures, feature);
        end
    end

    return simpleFeatures, complexFeatures;
end

---Features are running only while a save is loaded
local featuresStarted = false;

---Errors which were reported already. A hook failing on every frame should not flood the log.
---@type table<string, boolean>
local reportedErrors = {};

---Calls a hook of the feature. Failing hook gets reported, but it does not break the other features.
---@param feature Feature
---@param hookName string 'onEnable', 'onUpdate' etc.
---@param ... any Hook arguments
---@return boolean succeeded
local function CallFeature(feature, hookName, ...)
    local succeeded, err = pcall(feature[hookName], feature, ...);

    if not succeeded then
        local message = string.format("[MenuMod] %s.%s failed: %s", feature.id, hookName, tostring(err));

        if not reportedErrors[message] then
            reportedErrors[message] = true;

            print(message);
            spdlog.error(message);
        end
    end

    return succeeded;
end

---@return boolean
function AreFeaturesStarted()
    return featuresStarted;
end

---Should be called when a save is loaded.
---Everything features did to the game is gone together with the previous session, so enabled ones are enabled again.
function StartFeatures()
    local enabledCount = 0;

    featuresStarted = true;

    for _, feature in ipairs(Features) do
        CallFeature(feature, "onSessionStart");

        if feature.needsEnabling and feature.enabled then
            enabledCount = enabledCount + 1;
            CallFeature(feature, "onEnable");
        end
    end

    print(string.format("[MenuMod] Session started, %i features are enabled.", enabledCount));
end

---Should be called when the session is over (player went to the main menu or is loading another save)
function StopFeatures()
    featuresStarted = false;
end

---Should be called when the mod is being unloaded (the game is closed or the mods are reloaded): the features
---which have changed something they would not find again after a reload put it back
function ShutdownFeatures()
    if not featuresStarted then
        return;
    end

    for _, feature in ipairs(Features) do
        if feature.onShutdown and (not feature.needsEnabling or feature.enabled) then
            CallFeature(feature, "onShutdown");
        end
    end
end

---Should be called on every frame while a save is loaded
---@param deltaTime number Seconds since the previous frame
function UpdateFeatures(deltaTime)
    for _, feature in ipairs(Features) do
        if not feature.needsEnabling or feature.enabled then
            CallFeature(feature, "onUpdate", deltaTime);
        end
    end
end

---Lets the features draw over the game. Should be called on every frame while a save is loaded, from the draw event.
function DrawFeaturesOnScreen()
    -- Nothing was updated yet, so there is nothing to draw
    if not featuresStarted then
        return;
    end

    for _, feature in ipairs(Features) do
        if feature.onScreenDraw and (not feature.needsEnabling or feature.enabled) then
            CallFeature(feature, "onScreenDraw");
        end
    end
end

---Draws controls of the feature in the menu. A feature which fails to draw does not take the rest of the menu with it.
---@param feature Feature
function DrawFeature(feature)
    CallFeature(feature, "onDraw");
end

---Helper function for enabling/disabling features
---@param feature Feature
---@param enabled boolean
function SetFeatureEnabled(feature, enabled)
    local state = enabled and "on" or "off";
    local succeeded = true;

    feature.enabled = enabled;
    SetSetting(feature.id .. ".enabled", feature.enabled);

    -- There is nothing to work with in the main menu: the feature will get enabled when a save is loaded
    if featuresStarted then
        succeeded = CallFeature(feature, enabled and "onEnable" or "onDisable");
    end

    if succeeded then
        ShowNotification(CreateNotification(feature.name, "Turned " .. state .. ".", state));
    else
        ShowNotification(CreateNotification(feature.name, "Turned " .. state .. ", but something went wrong. See menu_mod.log", "error"));
    end
end
