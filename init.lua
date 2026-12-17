require 'features';
require 'settings';
require 'notifications';

require 'ui/theme';
require 'ui/menu';
require 'ui/feature_status';

-- The menu shows everything in the order of this list: the sections, the groups of a section
-- (a group goes where its first feature is) and the features of a group.

-- Player
require 'features/player/godmode';
require 'features/player/nostun';
require 'features/player/infinitestamina';
require 'features/player/infiniteoxygen';
require 'features/player/noclip';
require 'features/player/infiniteram';
require 'features/player/infiniteconsumables';
require 'features/player/cwcapacity';
require 'features/player/noreveal';
require 'features/player/invisibility';
require 'features/player/neverwanted';
require 'features/player/wantedlevel';

-- Weapons
require 'features/weapons/infiniteammo';
require 'features/weapons/nospreadrecoil';
require 'features/weapons/rapidfire';
require 'features/weapons/meleespeed';
require 'features/weapons/damagemultiplier';

-- Aimbot
require 'features/aimbot/aimbot';
require 'features/aimbot/aimassist';

-- Vehicles
require 'features/vehicles/infinitevehicleammo';
require 'features/vehicles/infinitevehiclerockets';
require 'features/vehicles/vehiclegodmode';
require 'features/vehicles/instantvehicle';
require 'features/vehicles/repair';
require 'features/vehicles/instantenterexit';
require 'features/vehicles/rainbowlights';
require 'features/vehicles/customvehiclelights';
require 'features/vehicles/lightsbrightness';
require 'features/vehicles/garage';

-- Visuals
require 'features/visuals/chams';
require 'features/visuals/boxes';
require 'features/visuals/johnnyui';
require 'features/visuals/debugview';

-- Economy
require 'features/economy/money';
require 'features/economy/itemshop';

-- Progress
require 'features/progress/level';
require 'features/progress/points';
require 'features/progress/proficiency';

-- World
require 'features/world/time';
require 'features/world/freezetime';
require 'features/world/weather';
require 'features/world/freezeweather';
require 'features/world/wind';
require 'features/world/fog';
require 'features/world/colours';

-- Teleport
require 'features/teleport/coordinates';
require 'features/teleport/waypoint';
require 'features/teleport/questobjective';
require 'features/teleport/locations';

-- Sandbox
require 'features/sandbox/gravitygun';
require 'features/sandbox/spawnmenu';

local playerIsInGame = false;

---Tells if a save is loaded right now.
---Main menu has a player of its own, that's why the player being there is not enough.
---@return boolean
local function IsSaveLoaded()
    local player = Game.GetPlayer();

    if not player or not player:IsAttached() then
        return false;
    end

    return not GetSingleton("inkMenuScenario"):GetSystemRequestsHandler():IsPreGame();
end

---@param inGame boolean
local function SetPlayerInGame(inGame)
    playerIsInGame = inGame;

    -- Features are started again on the next update, see below
    StopFeatures();
end

-- Setting up hotkeys
for _, feature in ipairs(Features) do

    if(feature.needsEnabling) then
        registerInput("toggle_" .. feature.id, "Toggle " .. feature.name, function (pressed)
            if not pressed then return end;
            SetFeatureEnabled(feature, not feature.enabled);
        end)
    end

    feature:setupHotkeys();
end

-- Settings load/save
registerForEvent("onInit", function ()
    LoadUserSettings();

    -- Quest tracker is a part of HUD, which is created when a save is loaded and destroyed when the session is over.
    -- HUD may also be recreated in the middle of the session: that is not a new session.
    Observe('QuestTrackerGameController', 'OnInitialize',
    function()
        if not playerIsInGame then
            SetPlayerInGame(true);
        end
    end);

    Observe('QuestTrackerGameController', 'OnUninitialize',
    function()
        if Game.GetPlayer() == nil then
            SetPlayerInGame(false);
        end
    end);

    -- The mod may be (re)loaded in the middle of the game
    SetPlayerInGame(IsSaveLoaded());

    for _, feature in ipairs(Features) do
        feature.enabled = GetSettingBool(feature.id .. ".enabled", false);
        feature:onInit();
    end
end);

registerForEvent("onShutdown", function ()
    SaveUserSettings();
    ShutdownFeatures();
end);

-- Menu handling
registerForEvent("onOverlayOpen", function()
    SetMenuShown(true);
end);

registerForEvent("onOverlayClose", function()
    SetMenuShown(false);
end);

local function DrawEverything()
    -- What the features draw over the game goes first: the windows of the mod are on top of it
    if playerIsInGame then
        DrawFeaturesOnScreen();
    end

    OnToastDraw();
    DrawFeatureStatus(playerIsInGame, IsMenuShown());

    if IsMenuShown() then
        DrawMenu(playerIsInGame);
    end
end

registerForEvent("onDraw", function ()
    DrawThemed(DrawEverything);
end)

-- Updates handling
registerForEvent("onUpdate", function (deltaTime)
    SaveChangedSettings();

    if not playerIsInGame or Game.GetPlayer() == nil then return end;

    if not AreFeaturesStarted() then
        StartFeatures();
    end

    UpdateFeatures(deltaTime);
end)
