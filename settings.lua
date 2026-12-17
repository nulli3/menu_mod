---@type table<string, any>
UserSettings = {};

local fileName = "settings.json";

---Were the settings changed since they were written to the file, and when was the last change?
local hasUnsavedChanges = false;
local lastChangeTime = 0;

---Settings are written to the file when they were not touched for this long.
---A slider which is being dragged changes its setting on every frame, the file should not be written that often.
local saveDelaySeconds = 1;

-- Special thanks to anygoodname on NexusMods/Discord <3
function LoadUserSettings()
    local file = io.open(fileName, "r");

    if not file then
        return;
    end

    local jsonText = file:read("*a");
    file:close();

    local result, settings = pcall(
        function()
            return json.decode(jsonText);
        end);

    if result and type(settings) == 'table' then
        for k, v in pairs(settings) do
            UserSettings[k] = v;
        end

        return;
    end

    print("Failed to load user settings! Default settings will apply.");
end

function SaveUserSettings()
    -- Whatever happens to the file, the same changes are not written again and again
    hasUnsavedChanges = false;

    local file = io.open(fileName, "w");

    if not file then
        return;
    end

    local jsonText = json.encode(UserSettings);
    file:write(jsonText);
    file:close();
end

---Writes settings to the file when they were changed and the changes have stopped coming.
---Should be called on every frame: this way settings survive when the game does not get to close properly.
function SaveChangedSettings()
    if hasUnsavedChanges and os.clock() - lastChangeTime >= saveDelaySeconds then
        SaveUserSettings();
    end
end

---Asserts that specified value has expected type
---@param value any Value
---@param t string Type
local function AssertTypeIsValid(value, t)
    if type(value) == t then return end;

    error("Value expected to be " .. t .. ", got: " .. type(value));
end

---Returns boolean from the user settings
---@param key string
---@param default boolean Default value
---@return boolean
function GetSettingBool(key, default)
    local value = UserSettings[key];

    if value == nil then
        return default;
    end

    AssertTypeIsValid(value, "boolean");

    return value;
end

---Returns number from the user settings
---@param key string
---@param default number Default value
---@return number
function GetSettingFloat(key, default)
    local value = UserSettings[key];

    if value == nil then
        return default;
    end

    AssertTypeIsValid(value, "number");

    return value;
end

---Returns string from the user settings
---@param key string
---@param default string Default value
---@return string
function GetSettingString(key, default)
    local value = UserSettings[key];

    if value == nil then
        return default;
    end

    AssertTypeIsValid(value, "string");

    return value;
end

---Returns table from the user settings: a list or a map, the file keeps it as an array or an object.
---To change it, give a new table to SetSetting: a change inside of the same table is not noticed.
---@param key string
---@param default table Default value
---@return table
function GetSettingTable(key, default)
    local value = UserSettings[key];

    if value == nil then
        return default;
    end

    AssertTypeIsValid(value, "table");

    return value;
end

---Sets setting to any value
---@param key string
---@param value any
function SetSetting(key, value)
    if UserSettings[key] == value then
        return;
    end

    UserSettings[key] = value;

    hasUnsavedChanges = true;
    lastChangeTime = os.clock();
end
