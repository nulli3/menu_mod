require 'features';
require 'settings';
require 'ui/theme';
require 'ui/widgets';
require 'utils/interval';
require 'utils/log';
require 'utils/npc_filters';
require 'utils/screen_projection';

local feature = NewFeature("boxes", "Boxes");

feature.group = "ESP";

feature.description = {
    "People around you get a box around them, which is seen through the walls as well.",
    "Its colour tells their attitude towards you. Who gets a box, in which colour and how far away",
    "is picked under the switch.",
    "Civilians (pedestrians and everybody else who does not fight), police and machines (drones, robots, mechs)",
    "can be left out: they get no box then, even when they turn on you.",
    "The box follows the body: it gets lower when somebody crouches and wider when the arms are spread.",
    "Dead and knocked out ones get none, and there are no boxes while the game is paused.",
    "",
    "Next to the box there may be the name (above), the health (a bar on the left with the points next to it),",
    "the weapon which is held and how far away they are (below)."
};

feature.needsEnabling = true;

---@class BoxCategory NPCs which get the boxes of one colour
---@field attitude string Attitude of the NPCs towards the player: name of EAIAttitude value
---@field name string
---@field key string Setting which tells if the NPCs get the boxes
---@field default boolean
---@field colorKey string Setting which keeps the colour, as '#rrggbb'
---@field defaultColor string
---@field colorText string? What 'color' was made of
---@field color ThemeColor? The colour of the setting, kept here so that the text is not read on every frame

---@type BoxCategory[]
local categories = {
    { attitude = "AIA_Hostile", name = "Hostile", key = "boxes.hostile", default = true, colorKey = "boxes.hostile.color", defaultColor = "#ff3b30" },
    { attitude = "AIA_Neutral", name = "Neutral", key = "boxes.neutral", default = false, colorKey = "boxes.neutral.color", defaultColor = "#ffd60a" },
    { attitude = "AIA_Friendly", name = "Friendly", key = "boxes.friendly", default = false, colorKey = "boxes.friendly.color", defaultColor = "#32d74b" }
};

---@type table<string, BoxCategory>
local categoriesByAttitude = {};

for _, category in ipairs(categories) do
    categoriesByAttitude[category.attitude] = category;
end

---@class BodyJoint A place of the body the box has to go around
---@field slot string Name of the slot the game has there
---@field radius number How far around the place the body goes, in meters
---@field farRadius number? The same for somebody who is far away: only the joints which have it are looked at then

---The game has no box of an NPC to ask for. What it has are slots: named places which follow the bones.
---These are the slots of 'Item_Attachment_Slot' component, which every body type of the game has
---(base\characters\base_entities\*\*.ent of the game archives), and the radiuses are a bit more than what
---the hit shapes of the game have around the same bones (npc_base.hitrepresentation).
---@type BodyJoint[]
local bodyJoints = {
    { slot = "Head", radius = 0.18, farRadius = 0.18 },
    { slot = "Chest", radius = 0.2 },
    { slot = "Hips", radius = 0.18, farRadius = 0.28 },
    { slot = "LeftArm", radius = 0.1 },
    { slot = "RightArm", radius = 0.1 },
    { slot = "LeftForeArm", radius = 0.08 },
    { slot = "RightForeArm", radius = 0.08 },
    { slot = "LeftHand", radius = 0.1 },
    { slot = "RightHand", radius = 0.1 },
    { slot = "LegLeft", radius = 0.1 },
    { slot = "LegRight", radius = 0.1 },
    { slot = "LeftFoot", radius = 0.14, farRadius = 0.14 },
    { slot = "RightFoot", radius = 0.14, farRadius = 0.14 }
};

---Those who are further than this (in meters) are a few pixels wide: a few joints are enough for their boxes.
---Every joint is a few calls to the game, and that is what takes the time here.
local detailDistance = 25;

---No more than this many of those who are the closest get the boxes
local maxTracked = 40;

---What the box of somebody who has none of the slots is put around: places above the ground they stand on
---@type table<integer, { height: number, radius: number }>
local fallbackBody = {
    { height = 0.3, radius = 0.35 },
    { height = 1.5, radius = 0.35 }
};

local minRange = 10;
local maxRange = 100;

---@return integer meters How far from the player NPCs are looked for
local function GetRange()
    return math.max(minRange, math.min(maxRange, math.floor(GetSettingFloat("boxes.range", 50))));
end

---@param category BoxCategory
---@return boolean
local function IsCategoryShown(category)
    return GetSettingBool(category.key, category.default);
end

---@class BoxLabel Something which can be shown next to a box
---@field id string
---@field name string
---@field key string Setting which tells if it is shown

---@type BoxLabel[]
local labels = {
    { id = "name", name = "Name", key = "boxes.name" },
    { id = "health", name = "Health", key = "boxes.health" },
    { id = "weapon", name = "Weapon", key = "boxes.weapon" },
    { id = "distance", name = "Distance", key = "boxes.distance" }
};

---@param label BoxLabel
---@return boolean
local function IsLabelShown(label)
    return GetSettingBool(label.key, true);
end

---Which of the labels are shown, by 'id': the settings are read once per update, not for every box
---@type table<string, boolean>
local shown = {};

---@param text string '#rrggbb'
---@return ThemeColor? color Nothing when the text is not a colour
local function ParseColor(text)
    local red, green, blue = string.match(text, "^#(%x%x)(%x%x)(%x%x)$");

    if not red then
        return nil;
    end

    return { tonumber(red, 16) / 255, tonumber(green, 16) / 255, tonumber(blue, 16) / 255, 1 };
end

---@param color number[] Red, green and blue, 0..1 each
---@return string text '#rrggbb'
local function FormatColor(color)
    local parts = {};

    for index = 1, 3 do
        parts[index] = math.floor(math.max(0, math.min(1, color[index])) * 255 + 0.5);
    end

    return string.format("#%02x%02x%02x", parts[1], parts[2], parts[3]);
end

---@param category BoxCategory
---@return ThemeColor
local function GetColor(category)
    local text = GetSettingString(category.colorKey, category.defaultColor);

    if category.colorText ~= text or category.color == nil then
        -- The settings may have something which is not a colour: the default one is used then
        category.color = ParseColor(text) or ParseColor(category.defaultColor);
        category.colorText = text;
    end

    return category.color;
end

---Kinds of people who get no box, whatever their attitude is
local filters = NewNpcFilters("boxes");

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

---@class TrackedNpc Somebody who gets a box
---@field key string Hash of the identifier of the NPC
---@field id EntityID
---@field npc NPCPuppet
---@field color ThemeColor
---@field distance number How far from the player they were when the people around were looked at, squared
---@field slots SlotComponent? What tells where the joints are. Some NPCs may have none.
---@field joints BodyJoint[]? Joints of 'bodyJoints' the NPC has. Nothing when it has none of them.
---@field farJoints BodyJoint[]? The ones of them which are enough when the NPC is far away
---@field name (string|false)? Nothing while the game was not asked about it, false when the NPC has no name
---@field weapon string? Name of the weapon the NPC holds. Nothing when the hands are empty or weapons are not shown.
---@field maxHealth number? Health of the NPC when it is full, in points. Nothing when the health is not shown.

---Those who may get a box now, the closest ones first
---@type TrackedNpc[]
local tracked = {};

---The same ones by the hash of their identifier
---@type table<string, TrackedNpc>
local trackedByKey = {};

---@class ScreenBox A box which is drawn
---@field minX number
---@field minY number
---@field maxX number
---@field maxY number
---@field color ThemeColor
---@field distance number Meters between the camera and the NPC
---@field name string? Nothing when there is no name to show
---@field weapon string?
---@field health number? How much of the health is left, 0..1. Nothing when the health is not shown.
---@field healthPoints integer? The same in points

---Boxes of the last update. The tables are used again on the next one, 'boxCount' tells how many of them are in use.
---@type ScreenBox[]
local boxes = {};
local boxCount = 0;

---When the boxes were counted: the ones which were not counted for a while are not drawn
local boxesTime = 0;
local boxLifetime = 0.25;

---Height of the screen the boxes were counted for: the lines get thicker on a bigger screen
local screenHeight = 1080;

---Nothing is drawn over the pause menu, the inventory and the like
local isGamePaused = false;

---Game functions which are called for every joint. Game types are not there yet when the mod is being loaded,
---so these are taken on the first update.
local getWorldPosition;
local toVector4;

---The same goes for the kind of the stat pool the health is
---@type gamedataStatPoolType
local healthPool;

---What tells the health: it is asked for once per update
---@type StatPoolsSystem
local statPoolsSystem;

---@param npc NPCPuppet
---@return string? name Nothing when the NPC has no name
local function GetNpcName(npc)
    -- The name the scanner of the game shows. It may come as a key of a text ('LocKey#123') instead of the text.
    local name = npc:GetTweakDBFullDisplayName(true);

    if type(name) ~= "string" or name == "" then
        return nil;
    end

    local text = Game.GetLocalizedText(name);

    if type(text) == "string" and text ~= "" then
        return text;
    end

    return name;
end

---Names of the weapons by the keys of their texts, false for the ones which have no name.
---There are not many weapons, so the game is asked about each name once.
---A key is a number of 64 bits which the game hands over as a CName: it has no text to tell it by ('value' of it
---is the same for every key), and Lua can't hold the number in one piece, so the names are kept by its two halves.
---@type table<integer, table<integer, string|false>>
local weaponNames = {};

---@param npc NPCPuppet
---@return string? name Nothing when the NPC holds nothing
local function GetWeaponName(npc)
    -- The weapon of the right hand, or of the left one when the right one is empty: what is holstered is not there
    local weapon = npc:GetActiveWeapon();
    local record = weapon and weapon:GetWeaponRecord();

    if not record then
        return nil;
    end

    local textKey = record:DisplayName();
    local names = weaponNames[textKey.hash_hi];

    if not names then
        names = {};
        weaponNames[textKey.hash_hi] = names;
    end

    local name = names[textKey.hash_lo];

    if name == nil then
        name = Game.GetLocalizedItemNameByCName(textKey);

        if type(name) ~= "string" or name == "" then
            name = false;
        end

        names[textKey.hash_lo] = name;
    end

    return name or nil;
end

---@param id EntityID
---@return number points Health of the NPC when it is full
local function GetMaxHealth(id)
    return statPoolsSystem:GetStatPoolMaxPointValue(id, healthPool);
end

---Labels the game has failed to tell, by 'id'. They are not asked for again until the feature is turned on again.
---The labels are extras: the boxes should stay where they are when the game does not tell a name.
---@type table<string, boolean>
local failedLabels = {};

---Asks the game for a label of an NPC
---@param labelId string
---@param ask function One of the functions above
---@param subject any What the function is called with
---@return any result Nothing when the game has failed to tell
local function AskForLabel(labelId, ask, subject)
    if failedLabels[labelId] then
        return nil;
    end

    local isSucceeded, result = pcall(ask, subject);

    if isSucceeded then
        return result;
    end

    failedLabels[labelId] = true;

    local message = string.format("[MenuMod] %s: the game does not tell the %s, so it is not shown: %s",
                                  feature.id, labelId, tostring(result));

    print(message);
    spdlog.error(message);

    return nil;
end

---Finds out what is written next to the box of the NPC. It is done when the people around are looked at,
---not on every frame: a name does not change, and a weapon is not changed often.
---@param entry TrackedNpc
local function UpdateLabels(entry)
    if shown.name and entry.name == nil then
        entry.name = AskForLabel("name", GetNpcName, entry.npc) or false;
    end

    entry.weapon = shown.weapon and AskForLabel("weapon", GetWeaponName, entry.npc) or nil;
    entry.maxHealth = shown.health and AskForLabel("health", GetMaxHealth, entry.id) or nil;
end

---What was written to the log already: it is done once, to tell if the game has the slots the mod looks for
local isJointsLogged = false;
local isNoJointsLogged = false;

---Finds out which of the joints the NPC has
---@param entry TrackedNpc
local function FindJoints(entry)
    local slots = entry.slots;
    local missing = {};

    entry.joints = nil;
    entry.farJoints = nil;

    if not slots then
        return;
    end

    local joints = {};
    local farJoints = {};

    for _, joint in ipairs(bodyJoints) do
        if slots:GetSlotTransform(joint.slot) then
            table.insert(joints, joint);

            if joint.farRadius then
                table.insert(farJoints, joint);
            end
        else
            table.insert(missing, joint.slot);
        end
    end

    -- Somebody who has just appeared may have nothing yet: they are looked at again the next time
    if #joints == 0 then
        if not isNoJointsLogged then
            isNoJointsLogged = true;
            LogDebug("boxes", "an NPC has none of the body slots, its box is put around the place where it stands.");
        end

        return;
    end

    entry.joints = joints;
    entry.farJoints = farJoints;

    if not isJointsLogged then
        isJointsLogged = true;
        LogDebug("boxes", "an NPC has %i of %i body slots%s", #joints, #bodyJoints,
                 #missing > 0 and (", missing: " .. table.concat(missing, ", ") .. ".") or ".");
    end
end

---@param first TrackedNpc
---@param second TrackedNpc
---@return boolean
local function IsCloser(first, second)
    return first.distance < second.distance;
end

---Looks at the people around: who of them gets a box and of which colour
---@param player PlayerPuppet
local function Refresh(player)
    local previous = trackedByKey;
    local playerPosition = player:GetWorldPosition();

    tracked = {};
    trackedByKey = {};

    -- Everybody in the range is returned, whether the player sees them or not
    for _, npc in ipairs(player:GetNPCsAroundObject(GetRange())) do
        local category = npc:IsActive() and categoriesByAttitude[npc:GetAttitudeTowards(player).value];

        if category and IsCategoryShown(category) and not filters.IsIgnored(npc) then
            local id = npc:GetEntityID();
            local key = tostring(id.hash);
            local position = npc:GetWorldPosition();
            local dx, dy, dz = position.x - playerPosition.x, position.y - playerPosition.y, position.z - playerPosition.z;

            -- What is known about the joints and the name of the NPC is kept
            local entry = previous[key] or { key = key };

            entry.id = id;
            entry.npc = npc;
            entry.color = GetColor(category);
            entry.distance = dx * dx + dy * dy + dz * dz;
            entry.slots = npc:GetSlotComponent();

            if entry.joints == nil or not entry.slots then
                FindJoints(entry);
            end

            table.insert(tracked, entry);
            trackedByKey[key] = entry;
        end
    end

    table.sort(tracked, IsCloser);

    for index = #tracked, maxTracked + 1, -1 do
        trackedByKey[tracked[index].key] = nil;
        tracked[index] = nil;
    end

    for _, entry in ipairs(tracked) do
        UpdateLabels(entry);
    end
end

-- The box which is being counted: what the joints of the body take on the screen
local minX, minY, maxX, maxY = 0, 0, 0, 0;
local pointCount = 0;

---Makes the box go around a place of the body
---@param projection ScreenProjection
---@param x number
---@param y number
---@param z number
---@param radius number How far around the place the body goes, in meters
local function AddPoint(projection, x, y, z, radius)
    local screenX, screenY, depth = ProjectToScreen(projection, x, y, z);

    -- The ones which are behind the camera are left out: the box is cut there
    if not screenX then
        return;
    end

    local radiusX = radius * projection.scaleX / depth;
    local radiusY = radius * projection.scaleY / depth;

    if pointCount == 0 then
        minX, maxX = screenX - radiusX, screenX + radiusX;
        minY, maxY = screenY - radiusY, screenY + radiusY;
    else
        minX = math.min(minX, screenX - radiusX);
        maxX = math.max(maxX, screenX + radiusX);
        minY = math.min(minY, screenY - radiusY);
        maxY = math.max(maxY, screenY + radiusY);
    end

    pointCount = pointCount + 1;
end

---How far from the place where an NPC stands its body may get, in meters: that much around the place is looked at
---to tell if the NPC is on the screen at all
local bodyReach = 2;

---Counts the box of the NPC and adds it to the ones which are drawn, if the NPC is on the screen
---@param entry TrackedNpc
---@param projection ScreenProjection
local function AddBox(entry, projection)
    local npc = entry.npc;

    -- Those who went too far away are taken out of the game before the people around are looked at again
    if not npc:IsAttached() then
        return;
    end

    local position = npc:GetWorldPosition();
    local x, y, z = position.x, position.y, position.z;
    local dx, dy, dz = x - projection.x, y - projection.y, z - projection.z;
    local depth = dx * projection.forwardX + dy * projection.forwardY + dz * projection.forwardZ;

    if depth < -bodyReach then
        return;
    end

    -- The joints are not asked for when the NPC is clearly not on the screen: this is what most of the people around
    -- are like. It can't be told this way for the ones who are right next to the camera.
    if depth > bodyReach then
        local reachX = bodyReach * projection.scaleX / depth;
        local reachY = bodyReach * projection.scaleY / depth;
        local screenX = projection.centerX + (dx * projection.rightX + dy * projection.rightY + dz * projection.rightZ) * projection.scaleX / depth;
        local screenY = projection.centerY - (dx * projection.upX + dy * projection.upY + dz * projection.upZ) * projection.scaleY / depth;

        if screenX + reachX < 0 or screenX - reachX > projection.width or screenY + reachY < 0 or screenY - reachY > projection.height then
            return;
        end
    end

    pointCount = 0;

    if entry.joints then
        -- Somebody who has none of the joints which are enough from far away is looked at in full
        local isFar = depth > detailDistance and #entry.farJoints > 0;
        local isAnyFound = false;

        for _, joint in ipairs(isFar and entry.farJoints or entry.joints) do
            local isFound, transform = entry.slots:GetSlotTransform(joint.slot);

            if isFound then
                local place = toVector4(getWorldPosition(transform));

                isAnyFound = true;
                AddPoint(projection, place.x, place.y, place.z, isFar and joint.farRadius or joint.radius);
            end
        end

        -- The joints are gone: they are looked for again when the people around are looked at the next time
        if not isAnyFound then
            entry.joints = nil;
            entry.farJoints = nil;
        end
    else
        for _, part in ipairs(fallbackBody) do
            AddPoint(projection, x, y, z + part.height, part.radius);
        end
    end

    if pointCount == 0 or maxX < 0 or minX > projection.width or maxY < 0 or minY > projection.height then
        return;
    end

    boxCount = boxCount + 1;

    local box = boxes[boxCount];

    if not box then
        box = {};
        boxes[boxCount] = box;
    end

    -- Somebody who is right at the camera may have a box of any size: it does not have to go far past the screen
    box.minX = math.max(minX, -projection.width);
    box.maxX = math.min(maxX, projection.width * 2);
    box.minY = math.max(minY, -projection.height);
    box.maxY = math.min(maxY, projection.height * 2);
    box.color = entry.color;
    box.distance = math.sqrt(dx * dx + dy * dy + dz * dz);
    box.name = shown.name and entry.name or nil;
    box.weapon = entry.weapon;
    box.health = nil;

    -- The health changes fast in a fight, so it is asked for on every frame, but only for those who are on the screen.
    -- Somebody who can't be hurt at all may have no health: there is nothing to show then.
    if entry.maxHealth and entry.maxHealth > 0 then
        local health = math.max(0, math.min(1, statPoolsSystem:GetStatPoolValue(entry.id, healthPool, true) / 100));

        box.health = health;
        box.healthPoints = math.floor(entry.maxHealth * health + 0.5);
    end
end

local isRefreshNeeded = NewInterval(0.25);

---What is changed in the menu should be seen right away, not when the people around are looked at the next time
local isRefreshForced = true;

-- How long the feature takes, for the menu: time of the updates of the last second
local spentTime = 0;
local spentUpdates = 0;
local spentSince = 0;
local averageTime = 0;

---@param startTime number When the update has started
local function CountTime(startTime)
    local now = os.clock();

    spentTime = spentTime + (now - startTime);
    spentUpdates = spentUpdates + 1;

    if now - spentSince >= 1 then
        averageTime = spentTime / spentUpdates;
        spentTime = 0;
        spentUpdates = 0;
        spentSince = now;
    end
end

local function Reset()
    tracked = {};
    trackedByKey = {};
    failedLabels = {};
    boxCount = 0;
    isRefreshForced = true;
end

-- This is called when a save is loaded as well: the people of the previous session are gone
feature.onEnable = Reset;
feature.onDisable = Reset;

-- The game is asked about everything here, drawing only draws what was counted
feature.onUpdate = function ()
    local startTime = os.clock();
    local player = Game.GetPlayer();

    boxCount = 0;

    if not player then
        return;
    end

    if not getWorldPosition then
        getWorldPosition = WorldTransform.GetWorldPosition;
        toVector4 = WorldPosition.ToVector4;
        healthPool = gamedataStatPoolType.Health;
    end

    for _, label in ipairs(labels) do
        shown[label.id] = IsLabelShown(label);
    end

    statPoolsSystem = Game.GetStatPoolsSystem();

    if isRefreshForced or isRefreshNeeded() then
        isRefreshForced = false;
        isGamePaused = GetSingleton("inkMenuScenario"):GetSystemRequestsHandler():IsGamePaused();

        Refresh(player);
    end

    if not isGamePaused and #tracked > 0 then
        local projection = GetScreenProjection();

        if projection then
            for _, entry in ipairs(tracked) do
                AddBox(entry, projection);
            end

            screenHeight = projection.height;
            boxesTime = os.clock();
        end
    end

    CountTime(startTime);
end

---Dark line under the coloured one: the box is seen on anything
---@type ThemeColor
local outlineColor = { 0, 0, 0, 0.7 };

---Draws a line of text over the game, with a dark copy under it: the text is seen on anything
---@param drawList ImDrawList
---@param x number Where the text starts
---@param y number Top of the text
---@param color integer
---@param shadow integer
---@param text string
local function DrawScreenText(drawList, x, y, color, shadow, text)
    x, y = math.floor(x), math.floor(y);

    ImGui.ImDrawListAddText(drawList, x + 1, y + 1, shadow, text);
    ImGui.ImDrawListAddText(drawList, x, y, color, text);
end

---Colours of the health: when there is none of it, a half and all of it. The ones in between are mixed of these.
local emptyHealthColor = { 1, 0.23, 0.19 };
local halfHealthColor = { 1, 0.84, 0.04 };
local fullHealthColor = { 0.2, 0.84, 0.29 };

---@param health number 0..1
---@return integer color From red through yellow to green
local function GetHealthColor(health)
    local from, to, share = emptyHealthColor, halfHealthColor, health * 2;

    if health > 0.5 then
        from, to, share = halfHealthColor, fullHealthColor, health * 2 - 1;
    end

    return ImGui.GetColorU32(from[1] + (to[1] - from[1]) * share, from[2] + (to[2] - from[2]) * share,
                             from[3] + (to[3] - from[3]) * share, 1);
end

feature.onScreenDraw = function ()
    -- Updates stop when a save is being loaded, and the boxes of the last one would stay on the screen
    if boxCount == 0 or os.clock() - boxesTime > boxLifetime then
        return;
    end

    local drawList = ImGui.GetBackgroundDrawList();
    local thickness = math.max(1, math.floor(screenHeight / 720 + 0.5));
    local outline = ThemeU32(outlineColor);

    -- Space between the line of a box and what is next to it: the dark line goes a bit out of the box
    local gap = thickness + 2;
    local barWidth = thickness + 2;

    for index = 1, boxCount do
        local box = boxes[index];
        local color = ThemeU32(box.color);
        local centerX = (box.minX + box.maxX) / 2;

        ImGui.ImDrawListAddRect(drawList, box.minX, box.minY, box.maxX, box.maxY, outline, 0, 0, thickness + 2);
        ImGui.ImDrawListAddRect(drawList, box.minX, box.minY, box.maxX, box.maxY, color, 0, 0, thickness);

        -- The name is above the box
        if box.name then
            local width, height = ImGui.CalcTextSize(box.name);

            DrawScreenText(drawList, centerX - width / 2, box.minY - gap - height, color, outline, box.name);
        end

        -- The weapon and the distance are under it, one under another
        local textY = box.maxY + gap;

        if box.weapon then
            local width, height = ImGui.CalcTextSize(box.weapon);

            DrawScreenText(drawList, centerX - width / 2, textY, color, outline, box.weapon);
            textY = textY + height;
        end

        if shown.distance then
            local text = string.format("%i m", math.floor(box.distance + 0.5));

            DrawScreenText(drawList, centerX - ImGui.CalcTextSize(text) / 2, textY, color, outline, text);
        end

        -- The health is a bar on the left, as high as the box: it is filled from the bottom.
        -- The points are on the left of its top.
        if box.health then
            local barRight = math.floor(box.minX) - gap;
            local barLeft = barRight - barWidth - 2;
            local healthColor = GetHealthColor(box.health);
            local text = tostring(box.healthPoints);

            ImGui.ImDrawListAddRectFilled(drawList, barLeft, box.minY - 1, barRight, box.maxY + 1, outline);

            if box.health > 0 then
                ImGui.ImDrawListAddRectFilled(drawList, barLeft + 1, box.maxY - (box.maxY - box.minY) * box.health,
                                              barRight - 1, box.maxY, healthColor);
            end

            DrawScreenText(drawList, barLeft - gap - ImGui.CalcTextSize(text), box.minY - 1, healthColor, outline, text);
        end
    end
end

feature.onDraw = function ()
    if not feature.enabled then return end;

    -- Colours of every category start at the same place: after the box of the checkbox, the longest name and a gap
    local nameWidth = 0;

    for _, category in ipairs(categories) do
        nameWidth = math.max(nameWidth, (ImGui.CalcTextSize(category.name)));
    end

    local colorsX = ImGui.GetCursorPosX() + ImGui.GetFrameHeight() + nameWidth + ThemeSize(1.2);

    -- Only the box of the colour is there: a click on it opens the picker
    local colorFlags = ImGuiColorEditFlags.NoInputs + ImGuiColorEditFlags.NoLabel;

    for _, category in ipairs(categories) do
        local isShown, isChanged = ImGui.Checkbox(category.name, IsCategoryShown(category));

        if isChanged then
            SetSetting(category.key, isShown);
            isRefreshForced = true;
        end

        ImGui.SameLine(colorsX);

        local color = GetColor(category);
        local picked, isPicked = ImGui.ColorEdit3(category.name .. " colour", { color[1], color[2], color[3] }, colorFlags);

        if isPicked then
            SetSetting(category.colorKey, FormatColor(picked));
            isRefreshForced = true;
        end
    end

    if filters.Draw() then
        isRefreshForced = true;
    end

    local range, isRangeChanged = ImGui.SliderInt("Range", GetRange(), minRange, maxRange, "%d m");

    if isRangeChanged then
        SetSetting("boxes.range", range);
        isRefreshForced = true;
    end

    DrawColoredText(Theme.textDim, "Next to the box:");

    for index, label in ipairs(labels) do
        local isShown, isLabelChanged = DrawRowCheckbox(index == 1, label.name, IsLabelShown(label));

        if isLabelChanged then
            SetSetting(label.key, isShown);
            isRefreshForced = true;
        end
    end

    -- The clock of Lua counts in milliseconds, so this is an average of what it has caught in a second
    DrawColoredText(Theme.textDim, string.format("%i on the screen, about %.2f ms per frame", boxCount, averageTime * 1000));
end

RegisterFeature("Visuals", feature);
