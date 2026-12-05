require 'utils/log';

---The lists of what the spawn menu makes: the vehicles and the people the game has records of in its database
---(TweakDB), and the props, which are entity files of the game (data/spawn_props.lua). A list is read when it is
---asked for the first time, a bit at a time on the updates of the mod: there are about 1,400 vehicles, 7,300 people
---and 4,900 props.

---@class SpawnEntry Something the spawn menu can make
---@field kind string Which list it is of: 'vehicle', 'npc' or 'prop'
---@field name string What its row shows
---@field hint string What the row shows after the name, dimmed: nothing when it is empty
---@field record string? Name of its record: 'Vehicle.v_sport2_quadra_type66'
---@field path string? Its entity file, for a prop
---@field key string What tells it from every other one: the name of the record, or the file
---@field stem string The name of the record with no type in front, or of the file
---@field parts string[]? What the tree groups it by. For a prop: the names of the folders its file is in, set when
---the list is read. For a record: the parts of 'stem' separated by '_', set once a tree was built from it.
---@field icons string[]? Records of the pictures the game may have of it, the best one first: 'UIIcon.x'
---@field icon string|boolean|nil The one of them the game has, false when it has none: set by the spawn menu once it
---has looked
---@field searchText string What it is found by, in lower case
---@field sortName string? What the list is sorted by. It is there only while the list is being read.

---@class SpawnNode A node of a list's tree: records whose names start the same, or props of one folder
---@field label string What its row shows: the name parts, or the folder names, which the node adds to its parent
---@field prefix string What the names of its records start with, or the path of its folder, in lower case. It
---identifies the node within the tree. Empty for the root, which has every thing.
---@field entries SpawnEntry[] The things of it, sorted by name: the ones of the groups inside of it as well
---@field children SpawnNode[] The groups inside of it, sorted by label

---@class SpawnTree
---@field root SpawnNode
---@field nodes table<string, SpawnNode> By their prefixes

---@class SpawnList
---@field kind string
---@field recordType string? Type of the records of the list: a list with none is the list of the props
---@field prefix string? What the names of the records start with, which the rows leave out
---@field isNamedByText boolean? Set when a row shows the name the game has for the thing, and the record after it
---@field hasIcons boolean? Set when the game has pictures of some of the things
---@field isGroupedByFolder boolean? Set when the tree is built from folders (props) and not from names (records)
---@field tree SpawnTree? The tree of every thing of the list, once it was asked for
---@field foundTree SpawnTree? The tree of what was found the last time
---@field foundTreeOf SpawnEntry[]? What that tree was made of
---@field state string 'idle', 'reading', 'ready' or 'failed'
---@field entries SpawnEntry[]
---@field source table? What is being read: the records of the game, or the folders of the props
---@field index integer How many of them were read
---@field failedCount integer How many could not be read
---@field firstError string?
---@field startedAt number?
---@field foundQuery string? What was searched for the last time
---@field found SpawnEntry[] What was found then

---How many records are read between two looks at the clock
local batchSize = 20;

---@type table<string, SpawnList>
local lists = {};

---The lists, in the order they were asked for: the one which is being read is the first of them which is not ready
---@type SpawnList[]
local readOrder = {};

---A group of this many things or fewer is not split into smaller ones: they fit a page of the spawn menu
local leafSize = 20;

---How many parts of a name a group may be told by
local maxTreeDepth = 6;

---The picture of a vehicle which has none of its own
local defaultIcon = "UIIcon.ItemIcon";

---The game has pictures of some vehicles for its database of the things the player has seen: the records of those
---are named after the records of the vehicles
local journalIconPrefix = "UIJournalIcons.";

---@param kind string
---@param recordType string?
---@param prefix string?
---@param isNamedByText boolean?
---@param hasIcons boolean?
local function AddList(kind, recordType, prefix, isNamedByText, hasIcons)
    lists[kind] = {
        kind = kind,
        recordType = recordType,
        prefix = prefix,
        isNamedByText = isNamedByText,
        hasIcons = hasIcons,
        state = "idle",
        entries = {},
        index = 0,
        failedCount = 0,
        found = {}
    };
end

-- Cyber Engine Tweaks lists the records of the exact type only: these two have every vehicle and everybody.
-- A vehicle is known by its name. People are not: hundreds of them share a name, and most have none.
AddList("vehicle", "gamedataVehicle_Record", "Vehicle.", true, true);
AddList("npc", "gamedataCharacter_Record", "Character.");
AddList("prop");

-- File names of props share prefixes with unrelated props; the folders are how the game itself sorts them
lists.prop.isGroupedByFolder = true;

---@param nameKey CName? The key of a text of the game
---@return string? text Nothing when the game has no text for it
local function GetText(nameKey)
    -- The key is a number which the game hands over as a CName, and a record with no name has the key of zero
    if not nameKey or (nameKey.hash_lo == 0 and nameKey.hash_hi == 0) then
        return nil;
    end

    local text = Game.GetLocalizedTextByKey(nameKey);

    if type(text) ~= "string" or text == "" then
        return nil;
    end

    return text;
end

---@param list SpawnList
---@param record gamedataVehicle_Record|gamedataCharacter_Record
local function ReadRecord(list, record)
    local key = tostring(record:GetID().value);
    local short = key;

    if key:sub(1, #list.prefix) == list.prefix then
        short = key:sub(#list.prefix + 1);
    end

    -- Many records have no name the game shows, and many share one: the name of the record tells them apart
    local isNamed, text = pcall(function ()
        return GetText(record:DisplayName());
    end);

    if not isNamed then
        text = nil;
    end

    local name, hint = short, text or "";

    if text and list.isNamedByText then
        name, hint = text, short;
    end

    local icons = nil;

    if list.hasIcons then
        icons = { journalIconPrefix .. short };

        -- The picture the game shows where the player calls their vehicles: the vehicles they can own have one
        local isRead, icon = pcall(function ()
            return tostring(record:Icon():GetID().value);
        end);

        if isRead and icon ~= "" and icon ~= defaultIcon then
            table.insert(icons, icon);
        end
    end

    table.insert(list.entries, {
        kind = list.kind,
        name = name,
        hint = hint,
        record = key,
        key = key,
        stem = short,
        icons = icons,
        searchText = (key .. " " .. (text or "")):lower(),
        sortName = name:lower()
    });
end

---@param list SpawnList
---@param folder SpawnPropFolder
local function ReadFolder(list, folder)
    local directory = folder[1];

    -- The folder names of the path, shared by every prop of the folder: the tree is built from them
    local parts = {};

    for part in directory:gmatch("[^\\]+") do
        table.insert(parts, part);
    end

    for _, name in ipairs(folder[2]) do
        local path = directory .. "\\" .. name .. ".ent";

        table.insert(list.entries, {
            kind = list.kind,
            name = name,
            hint = directory,
            path = path,
            key = path,
            stem = name,
            parts = parts,
            searchText = path:lower(),
            sortName = name
        });
    end
end

---@param list SpawnList
---@param problem string
local function Fail(list, problem)
    list.state = "failed";
    list.source = nil;
    list.entries = {};

    spdlog.error(string.format("[MenuMod] spawn catalog: the list '%s' could not be read: %s", list.kind, problem));
end

---@param list SpawnList
local function Finish(list)
    local count = list.index;

    list.source = nil;

    if #list.entries == 0 then
        Fail(list, string.format("none of %d could be read (the first one: %s)", count, tostring(list.firstError)));
        return;
    end

    table.sort(list.entries, function (first, second)
        if first.sortName ~= second.sortName then
            return first.sortName < second.sortName;
        end

        return first.key < second.key;
    end);

    for _, entry in ipairs(list.entries) do
        entry.sortName = nil;
    end

    list.state = "ready";

    LogDebug("spawn catalog", "the list '%s' has %d things, read in %.1f s%s.", list.kind, #list.entries,
             os.clock() - list.startedAt,
             list.failedCount > 0 and string.format(", %d could not be read (the first one: %s)", list.failedCount,
                                                    tostring(list.firstError))
             or "");
end

---Asks the game, or the mod, for what the list is made of. It takes a while by itself for the records.
---@param list SpawnList
local function Open(list)
    local isListed, source;

    if list.recordType then
        isListed, source = pcall(TweakDB.GetRecords, TweakDB, list.recordType);
    else
        isListed, source = pcall(require, "data/spawn_props");
    end

    if not isListed or type(source) ~= "table" then
        Fail(list, tostring(source));
        return;
    end

    list.source = source;
    list.index = 0;
end

---Starts reading a list. Does nothing when it was read, or is being read, already.
---@param kind string 'vehicle', 'npc' or 'prop'
function StartSpawnList(kind)
    local list = lists[kind];

    if list.state ~= "idle" then
        return;
    end

    list.state = "reading";
    list.startedAt = os.clock();

    table.insert(readOrder, list);
end

---Reads the next records of the list which is being read. Should be called on every update: it does nothing
---unless a list is being read.
---@param budget number? Seconds it may take, a few milliseconds when it is not given
function UpdateSpawnLists(budget)
    local list = readOrder[1];

    if not list then
        return;
    end

    if list.state ~= "reading" then
        table.remove(readOrder, 1);
        return;
    end

    if not list.source then
        -- Nothing else is done on this update
        Open(list);
        return;
    end

    local deadline = os.clock() + (budget or 0.004);
    local read = list.recordType and ReadRecord or ReadFolder;
    local source = list.source;

    repeat
        local last = math.min(list.index + batchSize, #source);

        for index = list.index + 1, last do
            -- One which is not what it is expected to be should not take the other ones with it
            local isRead, problem = pcall(read, list, source[index]);

            if not isRead then
                list.failedCount = list.failedCount + 1;
                list.firstError = list.firstError or tostring(problem);
            end
        end

        list.index = last;

        if last >= #source then
            Finish(list);
            return;
        end
    until os.clock() >= deadline;
end

---@param kind string
---@return string state 'idle', 'reading', 'ready' or 'failed'
---@return number progress 0..1: how much of the list was read
function GetSpawnListState(kind)
    local list = lists[kind];

    if list.state == "ready" then
        return list.state, 1;
    end

    if list.state ~= "reading" or not list.source or #list.source == 0 then
        return list.state, 0;
    end

    return list.state, list.index / #list.source;
end

---@param kind string
---@param query string? What is searched for: the things which have every word of it in their name, or in the name
---of their record or their file. Every thing of the list when it is not given, or has no words.
---@return SpawnEntry[] entries Sorted by name. There are none until the list was read.
function FindSpawnEntries(kind, query)
    local list = lists[kind];

    if list.state ~= "ready" then
        return {};
    end

    local words = {};

    for word in (query or ""):lower():gmatch("%S+") do
        table.insert(words, word);
    end

    if #words == 0 then
        return list.entries;
    end

    -- The same thing is asked for again and again while it is on the screen
    local foundQuery = table.concat(words, " ");

    if list.foundQuery == foundQuery then
        return list.found;
    end

    local found = {};

    for _, entry in ipairs(list.entries) do
        local hasWords = true;

        for _, word in ipairs(words) do
            if not entry.searchText:find(word, 1, true) then
                hasWords = false;
                break;
            end
        end

        if hasWords then
            table.insert(found, entry);
        end
    end

    list.foundQuery = foundQuery;
    list.found = found;

    return found;
end

---@param entry SpawnEntry
---@return string[] parts The parts of the name the tree groups it by, in lower case
local function GetParts(entry)
    if not entry.parts then
        local parts = {};

        for part in entry.stem:lower():gmatch("[^_]+") do
            table.insert(parts, part);
        end

        entry.parts = parts;
    end

    return entry.parts;
end

---Splits a group into the groups of the things which share one more part of their names. A thing which shares it
---with nothing else stays in the group it is in.
---@param tree SpawnTree
---@param node SpawnNode
---@param depth integer How many parts of their names the things of the group share
local function SplitNode(tree, node, depth)
    if #node.entries <= leafSize or depth >= maxTreeDepth then
        return;
    end

    ---@type table<string, SpawnEntry[]>
    local groups = {};
    local labels = {};

    for _, entry in ipairs(node.entries) do
        local part = GetParts(entry)[depth + 1];

        if part then
            if not groups[part] then
                groups[part] = {};
                table.insert(labels, part);
            end

            table.insert(groups[part], entry);
        end
    end

    table.sort(labels);

    for _, label in ipairs(labels) do
        local entries = groups[label];

        if #entries >= 2 then
            local shared = depth + 1;
            local prefix = node.prefix == "" and label or node.prefix .. "_" .. label;

            -- The parts all of them share go into one group: 'v_sport2' and not 'v' with only 'sport2' in it
            while shared < maxTreeDepth do
                local part = GetParts(entries[1])[shared + 1];
                local isShared = part ~= nil;

                for index = 2, #entries do
                    if not isShared then
                        break;
                    end

                    isShared = GetParts(entries[index])[shared + 1] == part;
                end

                if not isShared then
                    break;
                end

                shared = shared + 1;
                label = label .. "_" .. part;
                prefix = prefix .. "_" .. part;
            end

            ---@type SpawnNode
            local child = { label = label, prefix = prefix, entries = entries, children = {} };

            table.insert(node.children, child);
            tree.nodes[prefix] = child;

            SplitNode(tree, child, shared);
        end
    end
end

---Splits a folder node into nodes for its subfolders. A folder whose props fit a page of the spawn menu is not
---split. A folder which holds nothing but one subfolder is merged with it into a single node
---('city_center\arasaka_tower'). Props which are in the folder itself, next to its subfolders, get no node of their
---own: they are listed when the folder is selected.
---@param tree SpawnTree
---@param node SpawnNode
---@param depth integer Number of folder names in the path of the node
local function SplitFolder(tree, node, depth)
    while #node.entries > leafSize do
        ---@type table<string, SpawnEntry[]>
        local groups = {};
        local labels = {};
        local hasOwnProps = false;

        for _, entry in ipairs(node.entries) do
            local part = entry.parts[depth + 1];

            if not part then
                hasOwnProps = true;
            else
                if not groups[part] then
                    groups[part] = {};
                    table.insert(labels, part);
                end

                table.insert(groups[part], entry);
            end
        end

        if #labels == 0 then
            return;
        end

        -- The root stays the node of every thing, so it is never merged
        if #labels > 1 or hasOwnProps or node == tree.root then
            table.sort(labels);

            for _, label in ipairs(labels) do
                ---@type SpawnNode
                local child = {
                    label = label,
                    prefix = node.prefix == "" and label or node.prefix .. "\\" .. label,
                    entries = groups[label],
                    children = {}
                };

                table.insert(node.children, child);
                tree.nodes[child.prefix] = child;

                SplitFolder(tree, child, depth + 1);
            end

            return;
        end

        tree.nodes[node.prefix] = nil;

        node.label = node.label .. "\\" .. labels[1];
        node.prefix = node.prefix .. "\\" .. labels[1];
        tree.nodes[node.prefix] = node;

        depth = depth + 1;
    end
end

---@param list SpawnList
---@param entries SpawnEntry[]
---@return SpawnTree
local function BuildTree(list, entries)
    ---@type SpawnTree
    local tree = { root = { label = "", prefix = "", entries = entries, children = {} }, nodes = {} };

    tree.nodes[""] = tree.root;

    if list.isGroupedByFolder then
        SplitFolder(tree, tree.root, 0);
    else
        SplitNode(tree, tree.root, 0);
    end

    return tree;
end

---Builds the tree of a list. Records are grouped by what their names start with: the names are made of parts
---with '_' between them ('v_sport2_quadra_type66'). Props are grouped by the folders their files are in.
---@param kind string
---@param query string? What is searched for, see 'FindSpawnEntries'
---@return SpawnTree? tree Nothing until the list was read
function GetSpawnTree(kind, query)
    local list = lists[kind];

    if list.state ~= "ready" then
        return nil;
    end

    local entries = FindSpawnEntries(kind, query);

    if entries == list.entries then
        list.tree = list.tree or BuildTree(list, entries);

        return list.tree;
    end

    -- The same thing is asked for again and again while it is on the screen
    if list.foundTreeOf ~= entries then
        list.foundTree = BuildTree(list, entries);
        list.foundTreeOf = entries;
    end

    return list.foundTree;
end
