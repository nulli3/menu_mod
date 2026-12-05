require 'features';
require 'settings';
require 'ui/theme';
require 'ui/widgets';
require 'utils/interval';
require 'utils/log';

local feature = NewFeature("aimassist", "Aim assist for mouse");

feature.description = {
    "The game has an aim assist, which it keeps for gamepads: the crosshair is pulled to the enemies it passes,",
    "the camera turns to the one you start aiming at, and the bullets go a bit closer to them.",
    "This turns it on for the mouse as well: for guns, for melee weapons or for both, as it is picked under the switch.",
    "",
    "How strong it is stays up to the aim assist settings of the game (Settings, Accessibility): the strength for guns,",
    "the one for melee and the snap to the target when you start aiming."
};

feature.needsEnabling = true;

---@class AimAssistGroup What the aim assist can be turned on for
---@field id string
---@field name string
---@field key string Setting which tells if it is turned on for these
---@field default boolean
---@field records string[] Records of the game which tell how the aim assist works in the states of the player the group is about

---The records are 'AimAssist.<name>' of the database of the game (TweakDB). Each of them has 'isEnabledForMouse',
---which is false in the game for all of these: that is what keeps the aim assist away from the mouse.
---The ones of driving have it true already, and the one of the scanner is left alone: it is not about weapons.
---@type AimAssistGroup[]
local groups = {
    {
        id = "guns",
        name = "Guns",
        key = "aimassist.guns",
        default = true,
        -- From the hip and aiming, the same two with the optics which make the aim assist go for the limbs,
        -- aiming from a vehicle, and the projectile launcher of the arm (plain and charged)
        records = {
            "AimAssistCommon_Default", "AimAssistCommon_Aiming",
            "AimAssistCommon_DefaultLimbCyber", "AimAssistCommon_AimingLimbCyber",
            "AimAssistCommon_DriverCombatAiming",
            "AimAssistCommon_LeftHandCyberware", "AimAssistCommon_LeftHandCyberwareCharge"
        }
    },
    {
        id = "melee",
        name = "Melee",
        key = "aimassist.melee",
        default = false,
        records = { "AimAssistCommon_Melee", "AimAssistCommon_QuickMelee" }
    }
};

---@param group AimAssistGroup
---@return boolean
local function IsGroupOn(group)
    return GetSettingBool(group.key, group.default);
end

feature.getSettingsDescription = function ()
    local names = {};

    for _, group in ipairs(groups) do
        if IsGroupOn(group) then
            table.insert(names, string.lower(group.name));
        end
    end

    if #names == 0 then
        return "nothing is picked";
    end

    return table.concat(names, ", ");
end

---What was written to the log already, so that it is not written again every time something is changed
---@type table<string, boolean>
local reported = {};

---@param message string
local function ReportOnce(message)
    if reported[message] then
        return;
    end

    reported[message] = true;
    message = string.format("[MenuMod] %s: %s", feature.id, message);

    print(message);
    spdlog.error(message);
end

---@param record string Name of a record of 'groups'
---@param isOn boolean
---@return boolean isChanged
local function SetForMouse(record, isOn)
    local flat = "AimAssist." .. record .. ".isEnabledForMouse";
    local current = TweakDB:GetFlat(flat);

    -- Another version of the game may have other records
    if type(current) ~= "boolean" then
        ReportOnce(string.format("the game has no '%s', so it is left alone.", flat));

        return false;
    end

    if current == isOn then
        return false;
    end

    if not TweakDB:SetFlat(flat, isOn) then
        ReportOnce(string.format("'%s' could not be changed.", flat));

        return false;
    end

    return true;
end

---Makes the game count the aim assist of the player anew
---@param player PlayerPuppet
local function Recount(player)
    -- The targeting system may skip a config it has already. The game goes from one config to another every time
    -- the player starts or stops aiming, so going through the one which turns everything off is nothing new to it.
    Game.GetTargetingSystem():SetAimAssistConfig(player, TweakDBID.new("AimAssist.AimAssistConfigPreset_Off"));

    -- This is what the game calls when the aim assist is changed in its settings
    -- (AimAssistSettingsListener.OnVarModified): the config of the state the player is in is applied again
    player:ApplyAimAssistSettings(AimAssistSettingConfig.Count);
end

---Makes the records of the game say what the feature and its settings say
local function Apply()
    local changedCount = 0;

    for _, group in ipairs(groups) do
        local isOn = feature.enabled and IsGroupOn(group);

        for _, record in ipairs(group.records) do
            if SetForMouse(record, isOn) then
                changedCount = changedCount + 1;
            end
        end
    end

    -- The records stay as they are until the game is closed, so there is nothing to change when a save is loaded
    if changedCount == 0 then
        return;
    end

    LogDebug(feature.id, "%i records of the game were changed.", changedCount);

    local player = Game.GetPlayer();

    if not player then
        return;
    end

    -- Without it the change is seen the next time the player starts or stops aiming, which is soon enough
    local isSucceeded, problem = pcall(Recount, player);

    if not isSucceeded then
        ReportOnce("the aim assist could not be counted anew, the change is seen once you start or stop aiming: " .. tostring(problem));
    end
end

feature.onEnable = Apply;
feature.onDisable = Apply;

---What the settings of the game say about the aim assist, for the menu
---@type string? Name of EAimAssistLevel value: 'Off', 'Light', 'Standard' or 'Heavy'
local gameLevel = nil;
local isGameSnapOn = false;

local isStatusNeeded = NewInterval(1);

feature.onUpdate = function ()
    if not isStatusNeeded() then
        return;
    end

    local player = Game.GetPlayer();

    if not player then
        return;
    end

    gameLevel = player:GetAimAssistLevel().value;
    isGameSnapOn = player:IsAimSnapEnabled() == true;
end

---What it helps with is in the menu whether the feature is turned on or not, the same as the settings of the aimbot
---which is next to it
feature.onDraw = function ()
    DrawColoredText(Theme.textDim, "Help with:");

    for index, group in ipairs(groups) do
        local isOn, isChanged = DrawRowCheckbox(index == 1, group.name, IsGroupOn(group));

        if isChanged then
            SetSetting(group.key, isOn);
            Apply();
        end
    end

    -- The settings of the game are looked at only while the feature is on
    if not feature.enabled then
        return;
    end

    if gameLevel == "Off" then
        DrawWrappedText(Theme.warning, "The aim assist is turned off in the settings of the game (Accessibility), so guns get no help. Pick its strength there.");
    elseif gameLevel then
        DrawColoredText(Theme.textDim, string.format("In the settings of the game: strength is '%s', snap when aiming is %s.",
                                                     string.lower(gameLevel), isGameSnapOn and "on" or "off"));
    end
end

RegisterFeature("Aimbot", feature);
