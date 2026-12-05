require 'utils/log';

---The list of the items the game knows, read from its database (TweakDB): what every item is called, of which
---kind it is and how it looks. There are about ten thousand records, so they are read a bit at a time, on the
---updates of the mod.
---Many records look the same in the game: they have the same name and the same icon (the same thing of another
---quality, as a rule). Those are one item here, and the records are its templates.

---@class CatalogTemplate A record of the database: what the game makes an item by
---@field id TweakDBID
---@field key string Name of the record: 'Items.Preset_Lexington_Default'
---@field quality string|false|nil Name of its gamedataQuality, false when it has none. Nothing until it was asked for.
---@field isIconic boolean? Is it one of the iconic weapons? Nothing until the quality was asked for.

---@class CatalogItem
---@field name string The name the game shows for the item
---@field sortName string The same name in lower case
---@field type string Name of its gamedataItemType: 'Wea_Handgun'
---@field isRecipe boolean Is it a crafting spec?
---@field icon string? Record of its icon ('UIIcon.x'), nothing when it has none
---@field templates CatalogTemplate[] The records which make it, sorted by their names. There is at least one.
---@field searchText string What the item is found by: its name and the names of its records, in lower case
---@field description string|false|nil What the game tells about it, false when nothing. Nothing until it was asked for.

---@class CatalogKind
---@field name string
---@field items CatalogItem[] Sorted by name
---@field templateCount integer How many templates its items have

---@class CatalogGroup
---@field name string
---@field kinds CatalogKind[] The first one has every item of the group

---Record types of items. Cyber Engine Tweaks lists the records of the exact type only, so each one is asked for.
local recordTypes = {
    "gamedataItem_Record",
    "gamedataWeaponItem_Record",
    "gamedataClothing_Record",
    "gamedataConsumableItem_Record",
    "gamedataGrenade_Record",
    "gamedataGadget_Record",
    "gamedataItemRecipe_Record"
};

local recipeRecordType = "gamedataItemRecipe_Record";

---Groups, in the order they are shown in
local groupNames = {
    "Weapons", "Clothing", "Cyberware", "Mods and attachments", "Consumables", "Gadgets", "Crafting specs", "Other"
};

---Which group an item type goes to, by what its name starts with
local groupByPrefix = {
    Wea = "Weapons",
    Clo = "Clothing",
    Cyb = "Cyberware",
    Prt = "Mods and attachments",
    Con = "Consumables",
    Gad = "Gadgets",
    Fla = "Gadgets",
    Gen = "Other"
};

---Names of the item types which would read badly when made of the name the game has for them
local kindLabels = {
    Invalid = "Unsorted",
    Wea_Fists = "Fists",
    Con_Edible = "Food and drinks",
    Con_Skillbook = "Skill shards",
    Gen_Readable = "Shards",
    Gen_DataBank = "Data banks",
    Grenade_Core = "Grenade cores",
    Prt_Program = "Quickhacks",
    Prt_AR_SMG_LMGMod = "AR, SMG and LMG mods",
    Prt_Precision_Sniper_RifleMod = "Precision and sniper rifle mods"
};

---How many records are read before the clock is looked at
local batchSize = 25;

local catalog = {
    ---'idle', 'reading', 'ready' or 'failed'
    state = "idle",
    ---The body the icons were looked up for: clothes have an icon for each one
    isMale = false,
    ---Which record type is being read, and its records
    typeIndex = 0,
    ---@type table?
    records = nil,
    recordIndex = 0,
    ---What tells the game which icon an item has. Kept while the records are read.
    ---@type IconsNameResolver?
    iconResolver = nil,

    ---@type CatalogItem[]
    items = {},
    ---The same items by what they look like, see 'GetLook'
    ---@type table<string, CatalogItem>
    itemsByLook = {},
    ---@type CatalogGroup[]
    groups = {},
    ---The groups with only the items which were searched for the last time, and what was searched for
    ---@type CatalogGroup[]
    foundGroups = {},
    ---@type string?
    foundQuery = nil,

    recordCount = 0,
    templateCount = 0,
    ---Records which are not shown: the ones with no name, and the ones with a name the game has no text for
    namelessCount = 0,
    untranslatedCount = 0,
    failedCount = 0,
    ---The first record which could not be read: one is enough to see what is wrong
    ---@type string?
    firstError = nil,
    ---The first key of a name, the way the game shows it: tells what the keys are like when the items go missing
    ---@type string?
    firstNameKey = nil,
    startedAt = 0
};

---@param typeName string
---@param isRecipe boolean
---@return string
local function GetGroupName(typeName, isRecipe)
    if isRecipe then
        return "Crafting specs";
    end

    -- These have no prefix of their own
    if typeName:sub(1, 9) == "Cyberware" then
        return "Cyberware";
    end

    if typeName:sub(1, 7) == "Grenade" then
        return "Gadgets";
    end

    return groupByPrefix[typeName:match("^(%a+)_")] or "Other";
end

---'Wea_AssaultRifle' becomes 'Assault rifle'
---@param typeName string
---@return string
local function GetKindLabel(typeName)
    if kindLabels[typeName] then
        return kindLabels[typeName];
    end

    local label = typeName:gsub("^%a+_", "", 1);

    label = label:gsub("_", " ");
    label = label:gsub("(%l)(%u)", "%1 %2");
    -- A word which is not the first one starts with a small letter, unless the whole word is in capitals
    label = label:gsub(" (%u)(%l)", function (first, second) return " " .. first:lower() .. second end);

    return label;
end

---Tells which icon the game shows for the item
---@param record gamedataItem_Record
---@param id TweakDBID
---@return string? icon Name of the record of the icon ('UIIcon.x'), nothing when the item has no icon
local function ReadIcon(record, id)
    local path = record:IconPath();

    if type(path) == "string" and path ~= "" then
        return "UIIcon." .. path;
    end

    -- The way the game does it for the items which do not name their icon.
    -- Its own helper with a 'male' flag ignores the flag, so the resolver is asked directly.
    catalog.iconResolver = catalog.iconResolver or IconsNameResolver.GetIconsNameResolver();

    local name = catalog.iconResolver:TranslateItemToIconName(id, catalog.isMale);
    local nameText = name and name.value;

    if type(nameText) == "string" and nameText ~= "" and nameText ~= "None" then
        return "UIIcon." .. nameText;
    end

    return nil;
end

---What tells the items apart: two records which are the same in all of this are one item
---@param name string
---@param typeName string
---@param isRecipe boolean
---@param icon string?
---@return string
local function GetLook(name, typeName, isRecipe, icon)
    return string.format("%s|%s|%s|%s", isRecipe and "recipe" or "item", typeName, icon or "", name);
end

---Reads one record: it becomes an item, or one more template of the item which looks the same.
---The records which have no name are left out: those are not real items.
---@param record gamedataItem_Record
---@param isRecipe boolean
local function ReadRecord(record, isRecipe)
    local nameKey = record:DisplayName();

    -- The key of a name is a number which the game hands over as a CName. It is not a name the game keeps the text of,
    -- so its 'value' tells nothing: the two halves of the number do. A record with no name has the key of zero.
    if not nameKey or (nameKey.hash_lo == 0 and nameKey.hash_hi == 0) then
        catalog.namelessCount = catalog.namelessCount + 1;
        return;
    end

    catalog.firstNameKey = catalog.firstNameKey or tostring(nameKey);

    local name = Game.GetLocalizedItemNameByCName(nameKey);

    if type(name) ~= "string" or name == "" then
        catalog.untranslatedCount = catalog.untranslatedCount + 1;
        return;
    end

    local id = record:GetID();
    local key = tostring(id.value);

    -- Leftovers of the developers
    if key:sub(1, 5) == "TEST." then
        return;
    end

    local itemType = record:ItemType();
    local typeName = "Invalid";

    if itemType then
        typeName = itemType:Type().value;
    end

    local icon = ReadIcon(record, id);
    local look = GetLook(name, typeName, isRecipe, icon);
    local item = catalog.itemsByLook[look];

    if not item then
        item = {
            name = name,
            sortName = name:lower(),
            type = typeName,
            isRecipe = isRecipe,
            icon = icon,
            templates = {}
        };

        catalog.itemsByLook[look] = item;
        table.insert(catalog.items, item);
    end

    table.insert(item.templates, { id = id, key = key });
    catalog.templateCount = catalog.templateCount + 1;
end

---@param items CatalogItem[]
---@return integer
local function CountTemplates(items)
    local count = 0;

    for _, item in ipairs(items) do
        count = count + #item.templates;
    end

    return count;
end

---Sorts the items and splits them into groups
local function BuildGroups()
    for _, item in ipairs(catalog.items) do
        table.sort(item.templates, function (first, second) return first.key < second.key end);

        local texts = { item.sortName };

        for _, template in ipairs(item.templates) do
            table.insert(texts, template.key:lower());
        end

        item.searchText = table.concat(texts, "\n");
    end

    table.sort(catalog.items, function (first, second)
        if first.sortName ~= second.sortName then
            return first.sortName < second.sortName;
        end

        -- The ones of the same name differ in their icons: they go in the order of their records
        return first.templates[1].key < second.templates[1].key;
    end);

    ---@type table<string, { all: CatalogItem[], byType: table<string, CatalogItem[]> }>
    local found = {};

    -- Items are sorted already, so every list made of them is sorted too
    for _, item in ipairs(catalog.items) do
        local groupName = GetGroupName(item.type, item.isRecipe);
        local group = found[groupName];

        if not group then
            group = { all = {}, byType = {} };
            found[groupName] = group;
        end

        table.insert(group.all, item);

        if not item.isRecipe then
            group.byType[item.type] = group.byType[item.type] or {};
            table.insert(group.byType[item.type], item);
        end
    end

    catalog.groups = {};

    for _, groupName in ipairs(groupNames) do
        local group = found[groupName];

        if group then
            ---@type CatalogKind[]
            local kinds = {};

            for typeName, items in pairs(group.byType) do
                table.insert(kinds, {
                    name = GetKindLabel(typeName), items = items, templateCount = CountTemplates(items)
                });
            end

            table.sort(kinds, function (first, second) return first.name < second.name end);

            -- A group of one kind needs no list of kinds
            if #kinds < 2 then
                kinds = {};
            end

            table.insert(kinds, 1, { name = "All", items = group.all, templateCount = CountTemplates(group.all) });
            table.insert(catalog.groups, { name = groupName, kinds = kinds });
        end
    end
end

local function Finish()
    BuildGroups();

    catalog.records = nil;
    catalog.iconResolver = nil;
    catalog.itemsByLook = {};

    -- What was left out and why: this is what tells what went wrong when the items are not there
    local leftOut = string.format("Left out: %i with no name, %i with a name the game has no text for, " ..
                                  "%i which could not be read%s. The first key of a name: %s.",
                                  catalog.namelessCount, catalog.untranslatedCount, catalog.failedCount,
                                  catalog.firstError and " (the first one: " .. catalog.firstError .. ")" or "",
                                  tostring(catalog.firstNameKey));

    if #catalog.items == 0 then
        catalog.state = "failed";
        spdlog.error(string.format("[MenuMod] item catalog: none of the %i records of the game is an item to show. %s",
                                   catalog.recordCount, leftOut));
        return;
    end

    catalog.state = "ready";

    local counts = {};

    for _, group in ipairs(catalog.groups) do
        table.insert(counts, string.format("%s %i", group.name, #group.kinds[1].items));
    end

    LogDebug("item catalog", "%i items with %i templates were made of %i records in %.1f s (%s). %s", #catalog.items,
             catalog.templateCount, catalog.recordCount, os.clock() - catalog.startedAt, table.concat(counts, ", "),
             leftOut);
end

---Starts reading the items. Does nothing when they were read, or are being read, already.
---@param isMale boolean The body of the player: clothes have an icon for each body, and the icon is a part of what
---tells the items apart. The items are read again when the body is not the one they were read for.
function StartItemCatalog(isMale)
    if catalog.state == "reading" or (catalog.state ~= "idle" and catalog.isMale == isMale) then
        return;
    end

    catalog.state = "reading";
    catalog.isMale = isMale;
    catalog.typeIndex = 0;
    catalog.records = nil;
    catalog.recordIndex = 0;
    catalog.iconResolver = nil;

    catalog.items = {};
    catalog.itemsByLook = {};
    catalog.groups = {};
    catalog.foundGroups = {};
    catalog.foundQuery = nil;

    catalog.recordCount = 0;
    catalog.templateCount = 0;
    catalog.namelessCount = 0;
    catalog.untranslatedCount = 0;
    catalog.failedCount = 0;
    catalog.firstError = nil;
    catalog.firstNameKey = nil;
    catalog.startedAt = os.clock();
end

---Reads the next records. Should be called on every update: it does nothing unless the items are being read.
---@param budget number? Seconds it may take, a few milliseconds when it is not given
function UpdateItemCatalog(budget)
    if catalog.state ~= "reading" then
        return;
    end

    local deadline = os.clock() + (budget or 0.004);

    repeat
        if catalog.records == nil then
            catalog.typeIndex = catalog.typeIndex + 1;

            local recordType = recordTypes[catalog.typeIndex];

            if not recordType then
                Finish();
                return;
            end

            -- Listing the records of a type takes a while by itself: nothing else is done on this update
            local succeeded, records = pcall(TweakDB.GetRecords, TweakDB, recordType);

            if not succeeded or type(records) ~= "table" then
                catalog.state = "failed";
                spdlog.error(string.format("[MenuMod] item catalog: the records of '%s' could not be listed: %s",
                                           recordType, tostring(records)));
                return;
            end

            catalog.records = records;
            catalog.recordIndex = 0;
            catalog.recordCount = catalog.recordCount + #records;

            return;
        end

        local isRecipe = recordTypes[catalog.typeIndex] == recipeRecordType;
        local last = math.min(catalog.recordIndex + batchSize, #catalog.records);

        for index = catalog.recordIndex + 1, last do
            -- A record which is not what it is expected to be should not take the other ones with it
            local succeeded, err = pcall(ReadRecord, catalog.records[index], isRecipe);

            if not succeeded then
                catalog.failedCount = catalog.failedCount + 1;
                catalog.firstError = catalog.firstError or tostring(err);
            end
        end

        catalog.recordIndex = last;

        if last >= #catalog.records then
            catalog.records = nil;
        end
    until os.clock() >= deadline;
end

---@return string state 'idle', 'reading', 'ready' or 'failed' (the items could not be read, or there are none)
---@return number progress 0..1: how much was read
function GetItemCatalogState()
    if catalog.state == "ready" then
        return catalog.state, 1;
    end

    if catalog.state ~= "reading" or catalog.typeIndex == 0 then
        return catalog.state, 0;
    end

    local typeProgress = 1;

    if catalog.records and #catalog.records > 0 then
        typeProgress = catalog.recordIndex / #catalog.records;
    end

    return catalog.state, math.min(1, (catalog.typeIndex - 1 + typeProgress) / #recordTypes);
end

---Splits what is searched for into words, in lower case
---@param query string?
---@return string[]
local function GetWords(query)
    local words = {};

    for word in (query or ""):lower():gmatch("%S+") do
        table.insert(words, word);
    end

    return words;
end

---Makes the groups with only the items which have every one of the words. A group stays where it is when nothing
---of it was found, so the groups are the same ones in the same order. A kind with nothing found is left out,
---but for the first one, the one with every item of the group.
---@param words string[]
---@return CatalogGroup[]
local function FindItems(words)
    ---@type table<CatalogItem, boolean>
    local isFound = {};

    for _, item in ipairs(catalog.items) do
        local hasWords = true;

        for _, word in ipairs(words) do
            if not item.searchText:find(word, 1, true) then
                hasWords = false;
                break;
            end
        end

        isFound[item] = hasWords;
    end

    ---@type CatalogGroup[]
    local groups = {};

    for _, group in ipairs(catalog.groups) do
        ---@type CatalogKind[]
        local kinds = {};

        for index, kind in ipairs(group.kinds) do
            local items = {};

            for _, item in ipairs(kind.items) do
                if isFound[item] then
                    table.insert(items, item);
                end
            end

            if index == 1 or #items > 0 then
                table.insert(kinds, { name = kind.name, items = items, templateCount = CountTemplates(items) });
            end
        end

        table.insert(groups, { name = group.name, kinds = kinds });
    end

    return groups;
end

---Groups of items. There are none until the items were read.
---@param query string? What is searched for: only the items which have every word of it, in their name or in the name
---of one of their records, are in the groups then. Every item when it is not given, or has no words.
---@return CatalogGroup[] groups The same groups in the same order, whatever is searched for
---@return boolean isSearched Was anything searched for?
function GetItemCatalogGroups(query)
    local words = GetWords(query);

    if #words == 0 or catalog.state ~= "ready" then
        return catalog.groups, false;
    end

    -- The same thing is asked for again and again while it is on the screen
    local foundQuery = table.concat(words, " ");

    if catalog.foundQuery ~= foundQuery then
        catalog.foundGroups = FindItems(words);
        catalog.foundQuery = foundQuery;
    end

    return catalog.foundGroups, true;
end

---@return integer items
---@return integer templates
function GetItemCatalogCount()
    return #catalog.items, catalog.templateCount;
end

---@param item CatalogItem
---@return string label What kind of an item it is: 'Assault rifle'
function GetItemKindLabel(item)
    if item.isRecipe then
        return "Crafting spec";
    end

    return GetKindLabel(item.type);
end

---Tells the quality of what the template makes. The game is asked once for a template, the answer is kept.
---@param template CatalogTemplate
---@return string? quality Name of its gamedataQuality: 'LegendaryPlus'. Nothing when it has none.
---@return boolean isIconic Is it one of the iconic weapons?
function GetItemTemplateQuality(template)
    if template.quality ~= nil then
        return template.quality or nil, template.isIconic == true;
    end

    local quality = false;
    local isIconic = false;
    local record = TweakDB:GetRecord(template.id);
    local qualityRecord = record and record:Quality();

    if qualityRecord then
        local name = qualityRecord:Type().value;

        if type(name) == "string" and name ~= "" and name ~= "Invalid" then
            quality = name;
        end
    end

    if record then
        -- The game tells its iconic weapons by this tag
        isIconic = record:TagsContains("IconicWeapon") == true;
    end

    template.quality = quality;
    template.isIconic = isIconic;

    return quality or nil, isIconic;
end

---Tells what the game says about the item. The game is asked once for an item, the answer is kept.
---The items of a few templates are told about by the first one.
---@param item CatalogItem
---@return string? description Nothing when the game says nothing
function GetItemDescription(item)
    if item.description ~= nil then
        return item.description or nil;
    end

    local description = false;
    local record = TweakDB:GetRecord(item.templates[1].id);
    local textKey = record and record:LocalizedDescription();

    -- The key of a text is a number, like the key of a name: see 'ReadRecord'
    if textKey and (textKey.hash_lo ~= 0 or textKey.hash_hi ~= 0) then
        local text = Game.GetLocalizedTextByKey(textKey);

        if type(text) == "string" and text:find("%S") then
            description = text;
        end
    end

    item.description = description;

    return description or nil;
end
