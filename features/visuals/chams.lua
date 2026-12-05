require 'features';
require 'settings';
require 'ui/theme';
require 'ui/widgets';
require 'utils/interval';
require 'utils/npc_filters';

local feature = NewFeature("chams", "Chams");

feature.group = "ESP";

feature.description = {
    "People around you are seen through the walls: they glow in a colour which tells their attitude towards you.",
    "Who is shown, in which colour and how far away is picked under the switch.",
    "Civilians (pedestrians and everybody else who does not fight), police and machines (drones, robots, mechs)",
    "can be left out: they do not glow then, even when they turn on you.",
    "The glow is drawn over everything, so it does not tell if somebody is behind a wall or in front of it.",
    "Dead and knocked out ones do not glow.",
    "",
    "It needs 'menu_mod.archive' of the mod in 'archive\\pc\\mod' folder of the game,",
    "and the game has to be restarted after the archive is put there."
};

feature.needsEnabling = true;

---The glow is a material which is put over the NPC. Lua can't make one, so the materials come with the archive
---of the mod (see archive/build.py): it adds them to the overlays of this effect set of the game.
local effectName = "loot_highlight";

---Every overlay of the mod is named with this and the name of its colour
local tagPrefix = "menumod_chams_";

---@class ChamsColor A colour the glow can have
---@field id string Name of the colour: the setting keeps it, and the name of the overlay ends with it
---@field color ThemeColor How the colour looks in the menu

---The archive has a material for each of these, so the list has to be the same as COLOURS of archive/build.py.
---There are no shades in between: the shader of the game the glow is drawn with keeps a colour steady
---only when every part of it is either full or not there at all.
---@type ChamsColor[]
local colors = {
    { id = "red", color = { 1, 0, 0, 1 } },
    { id = "yellow", color = { 1, 1, 0, 1 } },
    { id = "green", color = { 0, 1, 0, 1 } },
    { id = "cyan", color = { 0, 1, 1, 1 } },
    { id = "blue", color = { 0, 0, 1, 1 } },
    { id = "magenta", color = { 1, 0, 1, 1 } },
    { id = "white", color = { 1, 1, 1, 1 } }
};

---@type table<string, integer>
local colorIndexes = {};

---What the menu draws the boxes of the colours with
---@type ThemeColor[]
local colorBoxes = {};

for index, color in ipairs(colors) do
    colorIndexes[color.id] = index;
    colorBoxes[index] = color.color;
end

---@class ChamsCategory NPCs which glow in one colour
---@field attitude string Attitude of the NPCs towards the player: name of EAIAttitude value
---@field name string
---@field key string Setting which tells if the NPCs are shown
---@field default boolean
---@field colorKey string Setting which keeps the colour: 'id' of ChamsColor
---@field defaultColor string

---@type ChamsCategory[]
local categories = {
    { attitude = "AIA_Hostile", name = "Hostile", key = "chams.hostile", default = true, colorKey = "chams.hostile.color", defaultColor = "red" },
    { attitude = "AIA_Neutral", name = "Neutral", key = "chams.neutral", default = false, colorKey = "chams.neutral.color", defaultColor = "yellow" },
    { attitude = "AIA_Friendly", name = "Friendly", key = "chams.friendly", default = false, colorKey = "chams.friendly.color", defaultColor = "green" }
};

---@type table<string, ChamsCategory>
local categoriesByAttitude = {};

for _, category in ipairs(categories) do
    categoriesByAttitude[category.attitude] = category;
end

local minRange = 10;
local maxRange = 100;

---@return integer meters How far from the player NPCs are looked for
local function GetRange()
    return math.max(minRange, math.min(maxRange, math.floor(GetSettingFloat("chams.range", 50))));
end

---@param category ChamsCategory
---@return boolean
local function IsCategoryShown(category)
    return GetSettingBool(category.key, category.default);
end

---@param category ChamsCategory
---@return integer index Which of the colours the NPCs of the category glow in
local function GetColorIndex(category)
    -- The settings may have a colour the mod does not have: the default one is used then
    return colorIndexes[GetSettingString(category.colorKey, category.defaultColor)] or colorIndexes[category.defaultColor];
end

---Kinds of people who do not glow, whatever their attitude is
local filters = NewNpcFilters("chams");

feature.getSettingsDescription = function ()
    local parts = {};

    for _, category in ipairs(categories) do
        if IsCategoryShown(category) then
            table.insert(parts, string.lower(category.name));
        end
    end

    filters.Describe(parts);
    table.insert(parts, string.format("%i m", GetRange()));

    return table.concat(parts, ", ");
end

---@class ShownOverlay
---@field id EntityID
---@field tag string

---NPCs which glow now, by the hash of their identifier
---@type table<string, ShownOverlay>
local shown = {};

---The game has no overlays of the mod when the archive is not installed: there is nothing to do then
local isArchiveMissing = false;

local function ReportMissingArchive()
    if isArchiveMissing then
        return;
    end

    isArchiveMissing = true;

    -- An archive of an older version of the mod does it as well: its materials have other names.
    -- The game keeps the archive open while it runs, so it is easy to end up with the old one.
    local message = "The game does not have the materials. menu_mod.archive in 'archive\\pc\\mod' folder of the game is missing or is older than the rest of the mod, or the game was not restarted since it was put there. Close the game, copy the archive (the game does not let replace it while it runs) and start the game.";

    print(string.format("[MenuMod] %s: %s", feature.id, message));
    spdlog.error(string.format("[MenuMod] %s: %s", feature.id, message));

    ShowNotification(CreateNotification(feature.name, message, "error"));
end

---Puts the overlay on the NPC or takes it away. The game does the same for its own overlays (optical camo, loot),
---see ToggleMaterialOverlayEffector in its scripts.
---@param player PlayerPuppet
---@param npc NPCPuppet
---@param tag string
---@param enable boolean
---@return boolean succeeded
local function SetOverlay(player, npc, tag, enable)
    local effect = Game.GetGameEffectSystem():CreateEffectStatic(effectName, tag, player);

    if not effect then
        ReportMissingArchive();

        return false;
    end

    local data = effect:GetSharedData();
    local definitions = GetAllBlackboardDefs().EffectSharedData;

    EffectData.SetEntity(data, definitions.entity, npc);
    EffectData.SetBool(data, definitions.renderMaterialOverride, false);
    EffectData.SetBool(data, definitions.enable, enable);

    effect:Run();

    return true;
end

---@param player PlayerPuppet
---@param npc NPCPuppet
---@return string? tag Overlay the NPC should have. Nothing when it should have none.
local function GetTag(player, npc)
    if not npc:IsActive() then
        return nil;
    end

    local category = categoriesByAttitude[npc:GetAttitudeTowards(player).value];

    if category == nil or not IsCategoryShown(category) or filters.IsIgnored(npc) then
        return nil;
    end

    return tagPrefix .. colors[GetColorIndex(category)].id;
end

---Takes the overlay away from the NPC which should not glow anymore
---@param player PlayerPuppet
---@param npc NPCPuppet
---@param overlay ShownOverlay
local function Hide(player, npc, overlay)
    -- A body with a quest item in it gets an overlay from the game, the same way the mod gives its own ones
    -- (see RPGManager.ToggleLootHighlight in the scripts of the game). That one should not be taken away.
    if not npc:IsActive() and npc:IsQuest() then
        return;
    end

    SetOverlay(player, npc, overlay.tag, false);
end

---Makes everybody around glow the way they should, and takes the glow away from the rest
---@param player PlayerPuppet
local function Refresh(player)
    ---@type table<string, boolean>
    local nearby = {};

    -- Everybody in the range is returned, whether the player sees them or not
    for _, npc in ipairs(player:GetNPCsAroundObject(GetRange())) do
        local id = npc:GetEntityID();
        local key = tostring(id.hash);
        local tag = GetTag(player, npc);
        local overlay = shown[key];

        nearby[key] = true;

        -- Attitude has changed (a fight has started), NPC is dead, or the menu has turned its category off,
        -- given it another colour or left its kind out
        if overlay and overlay.tag ~= tag then
            Hide(player, npc, overlay);

            shown[key] = nil;
            overlay = nil;
        end

        if tag and not overlay and SetOverlay(player, npc, tag, true) then
            shown[key] = { id = id, tag = tag };
        end
    end

    for key, overlay in pairs(shown) do
        if not nearby[key] then
            -- Those who went too far away are still in the game, those who were despawned are not
            local npc = Game.FindEntityByID(overlay.id);

            if npc then
                Hide(player, npc, overlay);
            end

            shown[key] = nil;
        end
    end
end

local isRefreshNeeded = NewInterval(0.5);

---What is changed in the menu should be seen right away, not when the people around are looked at the next time
local isRefreshForced = false;

-- This is called when a save is loaded as well: nobody glows in a new session
feature.onEnable = function ()
    shown = {};
    isArchiveMissing = false;
end

feature.onUpdate = function ()
    if isArchiveMissing then
        return;
    end

    if not isRefreshForced and not isRefreshNeeded() then
        return;
    end

    isRefreshForced = false;

    local player = Game.GetPlayer();

    if player then
        Refresh(player);
    end
end

feature.onDisable = function ()
    local player = Game.GetPlayer();

    if player then
        for _, overlay in pairs(shown) do
            local npc = Game.FindEntityByID(overlay.id);

            if npc then
                Hide(player, npc, overlay);
            end
        end
    end

    shown = {};
end

feature.onDraw = function ()
    if not feature.enabled then return end;

    -- Colours of every category start at the same place: after the box of the checkbox, the longest name and a gap
    local nameWidth = 0;

    for _, category in ipairs(categories) do
        nameWidth = math.max(nameWidth, (ImGui.CalcTextSize(category.name)));
    end

    local colorsX = ImGui.GetCursorPosX() + ImGui.GetFrameHeight() + nameWidth + ThemeSize(1.2);

    for _, category in ipairs(categories) do
        local isShown, isChanged = ImGui.Checkbox(category.name, IsCategoryShown(category));

        if isChanged then
            SetSetting(category.key, isShown);
            isRefreshForced = true;
        end

        ImGui.SameLine(colorsX);

        local picked = DrawColorChoice(category.name .. " colour ", colorBoxes, GetColorIndex(category));

        if picked then
            SetSetting(category.colorKey, colors[picked].id);
            isRefreshForced = true;
        end
    end

    if filters.Draw() then
        isRefreshForced = true;
    end

    local range, isChanged = ImGui.SliderInt("Range", GetRange(), minRange, maxRange, "%d m");

    if isChanged then
        SetSetting("chams.range", range);
    end
end

RegisterFeature("Visuals", feature);
