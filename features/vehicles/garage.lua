require 'features';
require 'settings';
require 'ui/theme';

local updateNeeded = true;
---@type table<number, VehicleCacheEntry> | nil
local playerVehicles = nil;

---Is vehicle manager on the screen at the moment, and was it there on the previous frame?
local managerShown = false;
local managerWasShown = false;

local yesNoMap = {
    [true] = "yes",
    [false] = "no"
};

local ownedMap = {
    [true] = "was added to the garage",
    [false] = "was removed from the garage"
};

---@class VehicleCacheEntry
---@field id TweakDBID
---@field displayName string
---@field modelType string
---@field isArmored boolean
---@field type string
---@field owned boolean
local function NewVehicleCacheEntry(id, displayName, modelType, isArmored, type, owned)
    return {
        id = id,
        displayName = displayName,
        modelType = modelType,
        isArmored = isArmored,
        type = type,
        owned = owned
    };
end

local feature = NewFeature("allvehicles", "Garage");

feature.description = {
    "Adds vehicles to your garage or removes them from it.",
    "Tick 'Show vehicle manager' to open the list of every vehicle which can be owned:",
    "the highlighted ones are yours, the greyed out ones are not.",
    "'Copy ID' puts TweakDB ID of the vehicle to the clipboard."
};

feature.needsEnabling = false;

---@param vehicle VehicleCacheEntry
---@param enabled boolean
local function SetVehicleEnabled(vehicle, enabled)
    local vehicleSystem = Game.GetVehicleSystem();

    if vehicleSystem:EnablePlayerVehicle(vehicle.id.value, enabled, false) then
        ShowNotification(CreateNotification(feature.name, string.format("%s %s.", vehicle.displayName, ownedMap[enabled])));
        updateNeeded = true;
    end
end

local function LockAllVehicles()
    local vehicleSystem = Game.GetVehicleSystem();
    local ownedVehicles = vehicleSystem:GetPlayerUnlockedVehicles();

    for _, v in pairs(ownedVehicles) do
        vehicleSystem:EnablePlayerVehicle(v.recordID.value, false, false);
    end

    ShowNotification(CreateNotification(feature.name, string.format("Removed %i vehicles from the garage.", #ownedVehicles)));
    updateNeeded = true;
end

local function UnlockAllVehicles()
    Game.GetVehicleSystem():EnableAllPlayerVehicles();
    ShowNotification(CreateNotification(feature.name, "All vehicles were added to the garage."));
    updateNeeded = true;
end

---Draws a cell of the vehicle list. Text is greyed out for the vehicles player does not own.
---@param text string
---@param owned boolean
local function DrawVehicleCell(text, owned)
    ImGui.TableNextColumn();

    if owned then
        ImGui.Text(text);
    else
        ImGui.TextDisabled(text);
    end
end

---@param vehicle VehicleCacheEntry
local function DrawVehicleRow(vehicle)
    ImGui.TableNextRow();

    -- Vehicles player owns are highlighted
    if vehicle.owned then
        ImGui.TableSetBgColor(ImGuiTableBgTarget.RowBg0, ThemeU32(Theme.on, 0.14));
    end

    DrawVehicleCell(vehicle.displayName, vehicle.owned);
    DrawVehicleCell(vehicle.type, vehicle.owned);
    DrawVehicleCell(vehicle.modelType, vehicle.owned);
    DrawVehicleCell(yesNoMap[vehicle.isArmored], vehicle.owned);

    ImGui.TableNextColumn();

    if not vehicle.owned then
        if ImGui.Button("Add##"..vehicle.id.value) then
            SetVehicleEnabled(vehicle, true);
        end
    else
        if ImGui.Button("Remove##"..vehicle.id.value) then
            SetVehicleEnabled(vehicle, false);
        end
    end

    ImGui.SameLine();

    if ImGui.Button("Copy ID##"..vehicle.id.value) then
        ImGui.SetClipboardText(vehicle.id.value);
    end
end

local function DrawVehicleManager()
    if playerVehicles == nil then
        ImGui.Text("Reading the list of vehicles...");
        return;
    end

    if ImGui.Button("Refresh") then
        updateNeeded = true;
    end

    ImGui.SameLine();

    if ImGui.Button("Add all") then
        UnlockAllVehicles();
    end

    ImGui.SameLine();

    if ImGui.Button("Remove all") then
        LockAllVehicles();
    end

    if not ImGui.BeginTable("VehicleListTable", 5, ImGuiTableFlags.Borders) then
        return;
    end

    ImGui.TableSetupColumn("Name");
    ImGui.TableSetupColumn("Type");
    ImGui.TableSetupColumn("Model");
    ImGui.TableSetupColumn("Armored");
    ImGui.TableSetupColumn("Action");

    ImGui.TableHeadersRow();

    for _, vehicle in ipairs(playerVehicles) do
        DrawVehicleRow(vehicle);
    end

    ImGui.EndTable();
end

feature.onDraw = function()
    local menuEnabled = GetSettingBool("allvehicles.showMenu", false);
    local value, changed = ImGui.Checkbox("Show vehicle manager", menuEnabled);

    if changed then
        SetSetting("allvehicles.showMenu", value);
    end

    if not menuEnabled then
        return;
    end

    managerShown = true;

    -- NoCollapse is here because collapsing of this window was crashing the game.
    -- 'true' gives the window a cross in its title bar: 'isOpen' is false once it was pressed.
    local isOpen, isVisible = ImGui.Begin("All vehicles", true, GetWindowFlags(ImGuiWindowFlags.NoCollapse));

    if isVisible then
        DrawVehicleManager();
    end

    ImGui.End();

    if not isOpen then
        SetSetting("allvehicles.showMenu", false);
    end
end

-- Another save means another garage
feature.onSessionStart = function ()
    playerVehicles = nil;
    updateNeeded = true;
end

feature.onUpdate = function ()
    -- Vehicles are bought and given by quests while the manager is closed, so the list is built again every time it shows up
    if managerShown and not managerWasShown then
        updateNeeded = true;
    end

    managerWasShown = managerShown;
    managerShown = false;

    if not updateNeeded then return end;

    updateNeeded = false;

    local vehicleSystem = Game.GetVehicleSystem();
    local allVehicles = vehicleSystem:GetPlayerVehicles();

    local vehicleKeys = {};
    local vehicles = {};

    for _, vehicle in ipairs(allVehicles) do
        local vehicleRecord = TweakDB:GetRecord(vehicle.recordID);

        local displayName = Game.GetLocalizedTextByKey(vehicleRecord:DisplayName());
        local manufacturer = vehicleRecord:Manufacturer():EnumName();
        local model = vehicleRecord:Model():EnumName();
        local isArmored = vehicleRecord:IsArmoredVehicle();
        local type = vehicleRecord:Type():EnumName();
        local vehicleName = manufacturer .. " " .. displayName;

        local cacheEntry = NewVehicleCacheEntry(vehicle.recordID, vehicleName, model, isArmored, type, vehicle.isUnlocked);

        table.insert(vehicleKeys, vehicleName);
        vehicles[vehicleName] = cacheEntry;
    end

    table.sort(vehicleKeys);
    playerVehicles = {};

    for _, vehicleKey in ipairs(vehicleKeys) do
        table.insert(playerVehicles, vehicles[vehicleKey]);
    end
end

RegisterFeature("Vehicles", feature);
