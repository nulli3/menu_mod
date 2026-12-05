require 'features';
require 'notifications';
require 'ui/theme';
require 'ui/widgets';
require 'ui/ink';
require 'utils/item_catalog';
require 'utils/log';

local feature = NewFeature("itemshop", "Item shop");

feature.description = {
    "A shop which has every item of the game: weapons, clothes, cyberware, mods, consumables and the rest.",
    "Press 'Open' (or the key you have bound to it) and close this menu.",
    "Pick a kind of items on the left, then click an item to get it. Keep the cursor over an item to read about it.",
    "Search: click the field at the top left of the shop and type. Only the items which have every word you typed, " ..
        "in their name or in the name of one of their records, stay, in every group.",
    "Rarity: pick one at the left of the shop, and every weapon and piece of clothes you get is made of that " ..
        "rarity. The other items are of the rarity of their template: cyberware, mods and quickhacks have a record " ..
        "for each one.",
    "Hold Shift while clicking to get 10 of it, Ctrl to get 100. " ..
        "Esc leaves the search or closes the list of templates, then closes the shop."
};

feature.needsEnabling = false;

---The vendor menu of the game is what the shop is shown in. The menu is asked for with this instead of a vendor:
---this is how the request of the shop is told from a real vendor.
local shopVendorId = "MenuMod.ItemShop";

---How long the game has to show the menu after it was asked for, in seconds
local requestTimeout = 3;

---How many of an item which does not stack are given at once, at most: every one of them is an item of its own
local maxUniqueAmount = 10;

---How many characters can be typed into the search
local maxQueryLength = 40;

---The setting which keeps the rarity the weapons and the clothes are made of: a name of a quality, or an empty text
local raritySetting = "itemshop.rarity";

---Where things are. The screen of the game's interface is 3840 by 2160 units at any resolution,
---and the top of it is taken by the header of the vendor menu.
local layout = {
    left = 180,
    top = 330,
    width = 3480,
    height = 1720,

    headerHeight = 80,
    ---Where the lists and the items start, from the top of the shop
    contentTop = 110,

    groupWidth = 520,
    groupHeight = 70,
    groupCount = 8,

    kindLeft = 560,
    kindWidth = 580,
    kindHeight = 44,
    kindCount = 36,

    gridLeft = 1180,
    columns = 5,
    rows = 4,
    cellWidth = 444,
    cellHeight = 360,
    cellGap = 20,

    footerTop = 1630,
    footerHeight = 70,
    pageButtonWidth = 320,

    ---The list of the templates of an item: it is shown in the middle of the shop, over everything else
    pickerWidth = 1800,
    ---Where its lines start, from its top
    pickerRowsTop = 150,
    pickerRowHeight = 60,
    pickerRowCount = 14,

    ---The field of the search: in the header, over the groups
    searchTop = 6,
    searchHeight = 68,
    ---Where the status starts, right of the search, and where the hint about the keys takes over
    statusLeft = 560,
    hintLeft = 2100,

    ---The rarities to pick from: under the groups
    rarityGap = 40,
    rarityTitleHeight = 44,
    rarityHeight = 48,

    ---What tells about the item under the cursor: it is shown next to the cell of the item
    popupWidth = 820,
    popupPadding = 28,
    popupGap = 12,
    ---How many characters of the name and of the description fit a line of it, about, and how high the lines are.
    ---The game does not tell how long a text comes out, so its height is made of these.
    popupNameLength = 34,
    popupNameLineHeight = 50,
    popupTextLength = 50,
    popupTextLineHeight = 37,
    popupTextLineCount = 14
};

---How the qualities of items are shown, by the names the game has for them. The templates of an item are listed
---in the order of this list. The first ones, up to 'tierCount', are the rarities an item can be made of, from the
---worst one to the best one: the names are what 'RPGManager.ForceItemTier' of the game takes.
local tierCount = 11;

local qualities = {
    { name = "Common", label = "Common", color = { 0.85, 0.85, 0.85 } },
    { name = "CommonPlus", label = "Common+", color = { 0.85, 0.85, 0.85 } },
    { name = "Uncommon", label = "Uncommon", color = { 0.11, 0.86, 0.52 } },
    { name = "UncommonPlus", label = "Uncommon+", color = { 0.11, 0.86, 0.52 } },
    { name = "Rare", label = "Rare", color = { 0.17, 0.61, 1.0 } },
    { name = "RarePlus", label = "Rare+", color = { 0.17, 0.61, 1.0 } },
    { name = "Epic", label = "Epic", color = { 0.78, 0.33, 1.0 } },
    { name = "EpicPlus", label = "Epic+", color = { 0.78, 0.33, 1.0 } },
    { name = "Legendary", label = "Legendary", color = { 1.0, 0.61, 0.11 } },
    { name = "LegendaryPlus", label = "Legendary+", color = { 1.0, 0.61, 0.11 } },
    { name = "LegendaryPlusPlus", label = "Legendary++", color = { 1.0, 0.61, 0.11 } },
    { name = "Iconic", label = "Iconic", color = InkColors.yellow },
    { name = "Random", label = "Random", color = { 0.6, 0.6, 0.6 } }
};

---@type table<string, { rank: integer, label: string, color: InkColorValue, isTier: boolean }>
local qualitiesByName = {};

for rank, quality in ipairs(qualities) do
    qualitiesByName[quality.name] = {
        rank = rank, label = quality.label, color = quality.color, isTier = rank <= tierCount
    };
end

---The colour of the iconic items
local iconicColor = InkColors.yellow;

---What the list of templates is made of: these can be clicked while the list is open, see 'ShopTarget.kind'
local pickerKinds = { pickerBack = true, pickerBox = true, pickerClose = true, template = true, templatePage = true };

---@class ShopTarget Something in the shop which can be clicked
---@field kind string 'group', 'kind', 'cell', 'page', 'rarity', 'search' (the field of the search) or 'searchClear'.
---In the list of templates: 'template', 'templatePage', 'pickerClose', 'pickerBox' (the list itself) and
---'pickerBack' (what is around it).
---@field index integer Which one of its kind it is. For a page button: how many pages it turns.
---For a rarity: which of 'qualities' it is, 0 for the one which leaves the items as they are.
---@field box inkCanvas
---@field fill inkRectangle? What shows that the cursor is over it, or that it is the picked one
---@field text inkText?
---@field isSelected boolean
---@field isHovered boolean
---@field isFlashing boolean?
---@field item CatalogItem? What a cell shows
---@field icon inkImage? Of a cell
---@field frame inkRectangle? Of a cell: it is of the colour of the rarity of the item
---@field tint inkRectangle? Of a cell: a touch of the same colour all over it
---@field name inkText? Of a cell
---@field key inkText? Of a cell
---@field template CatalogTemplate? What a line of the list of templates shows
---@field quality inkText? Of a line of the list of templates

---@class ShopRarity What the templates of an item tell about its rarity
---@field worst string? Name of the worst quality its templates are of, nothing when none of them tells
---@field best string? Name of the best one
---@field isIconic boolean Is it an iconic item?

---@class ShopSearch The field of the search
---@field target ShopTarget The field itself: a click on it gives it the keyboard
---@field frame inkRectangle
---@field input inkTextInput What is typed into
---@field hint inkText What the field says while it is empty
---@field clear ShopTarget The button which empties it
---@field isFocused boolean Does it have the keyboard?
---@field clickedAt number When it was clicked for the last time
---@field typed string What was in it when it was looked at for the last time

---@class ShopPopup What tells about the item under the cursor
---@field box inkCanvas
---@field frame inkRectangle
---@field name inkText
---@field nameBox inkCanvas
---@field kind inkText
---@field kindBox inkCanvas
---@field description inkText
---@field descriptionBox inkCanvas
---@field record inkText
---@field recordBox inkCanvas
---@field action inkText
---@field actionBox inkCanvas
---@field cell ShopTarget? The cell whose item it tells about, nothing while it is hidden
---@field item CatalogItem?
---@field rarity string? The rarity the items were made of when it was filled

---@class ShopPicker The list of the templates of an item
---@field root inkCanvas Shown while the list is open
---@field title inkText
---@field count inkText
---@field rows ShopTarget[]
---@field previous ShopTarget
---@field next ShopTarget
---@field pageText inkText
---@field item CatalogItem? Whose templates are listed. Nothing while the list is closed.
---@field cell ShopTarget? The cell which was clicked
---@field templates CatalogTemplate[] In the order they are listed in
---@field page integer

---@class ShopView The widgets of the shop which is on the screen
---@field root inkCompoundWidget
---@field targets table<string, ShopTarget> By the keys of the names of their widgets, see 'GetInkNameKey'
---@field groups ShopTarget[]
---@field kinds ShopTarget[]
---@field cells ShopTarget[]
---@field previous ShopTarget
---@field next ShopTarget
---@field status inkText
---@field pageText inkText
---@field picker ShopPicker
---@field search ShopSearch
---@field popup ShopPopup
---@field rarities ShopTarget[]
---@field kindNames string[] Names of the kinds which are listed: the ones with nothing found are left out by a search
---@field hoveredCell ShopTarget? The cell the cursor is over
---@field message string? What is shown in place of the status for a while
---@field messageUntil number?
---@field flashing ShopTarget? The cell which was clicked a moment ago
---@field flashUntil number?

local shop = {
    ---The shop was asked for from the menu or with the key: it is opened on the next update
    isPending = false,
    ---The game was asked for the vendor menu and has not shown it yet
    isRequested = false,
    requestedAt = 0,

    ---@type ShopView?
    view = nil,

    ---What is picked: the group, the kind inside of it (by its name, nothing for every kind of the group) and the page
    group = 1,
    ---@type string?
    kindName = nil,
    page = 1,

    ---What is searched for: only the items which have every word of it are shown
    query = "",

    ---What the templates of the items tell about their rarity. Kept while the items are.
    ---@type table<CatalogItem, ShopRarity>
    rarities = setmetatable({}, { __mode = "k" }),

    ---What the widgets tell about clicks to
    ---@type { proxy: any, target: any, release: any, hoverOver: any, hoverOut: any }?
    listener = nil,

    ---'back' (Esc) has closed the list of templates, and the game tells about the same press in one more place:
    ---which place is left to hear of it, and until when it is waited for. See 'HoldBack'.
    ---@type { place: string, untilTime: number }?
    heldBack = nil,

    ---@type table<string, boolean>
    reportedErrors = {}
};

---@param message string
local function Log(message)
    LogDebug(feature.id, message);
end

---Writes an error to the log, once
---@param message string
local function Report(message)
    if shop.reportedErrors[message] then
        return;
    end

    shop.reportedErrors[message] = true;
    spdlog.error(string.format("[MenuMod] %s: %s", feature.id, message));
end

---Does something the shop can go on without. A failure is reported and is not passed on.
---@param what string What is being done, for the log
---@param action function
---@param ... any Its arguments
---@return any result What the action has returned, nothing when it has failed
local function Try(what, action, ...)
    local succeeded, result = pcall(action, ...);

    if succeeded then
        return result;
    end

    Report(string.format("%s did not work: %s", what, tostring(result)));

    return nil;
end

---@param value number
---@param min number
---@param max number
---@return number
local function Clamp(value, min, max)
    return math.max(min, math.min(max, value));
end

---@param target ShopTarget
local function UpdateHighlight(target)
    -- Not everything which can be clicked shows it
    if not target.fill then
        return;
    end

    local opacity = 0;

    if target.isFlashing then
        opacity = 0.5;
    elseif target.isSelected then
        opacity = 0.3;
    elseif target.isHovered then
        opacity = 0.14;
    end

    target.fill:SetOpacity(opacity);
end

---Shows or hides something which can be clicked
---@param target ShopTarget
---@param isShown boolean
local function SetShown(target, isShown)
    target.box:SetVisible(isShown);

    -- The game does not tell that the cursor has left a widget which is gone from under it
    if not isShown then
        target.isHovered = false;
    end
end

---Shows the icon of the item in the cell
---@param cell ShopTarget
---@param item CatalogItem
local function ShowIcon(cell, item)
    local isShown = item.icon ~= nil and Try("showing an icon", SetInkIcon, cell.icon, item.icon) == true;

    cell.icon:SetVisible(isShown);
end

---@return string? rarity Name of the quality the weapons and the clothes are made of, nothing when they are left as
---the game makes them
local function GetForcedRarity()
    local quality = qualitiesByName[GetSettingString(raritySetting, "")];

    return quality and quality.isTier and qualities[quality.rank].name or nil;
end

---Tells if the rarity of the item can be picked. The game sets the rarity of a weapon and of a piece of clothes on
---the thing itself, and its vendors do the same to what they sell. The other items have a record for each rarity.
---@param item CatalogItem
---@return boolean
local function CanForceRarity(item)
    local prefix = item.type:sub(1, 4);

    return not item.isRecipe and (prefix == "Wea_" or prefix == "Clo_");
end

---Tells what the templates of the item say about its rarity. The game is asked once for an item.
---@param item CatalogItem
---@return ShopRarity
local function GetRarity(item)
    local rarity = shop.rarities[item];

    if rarity then
        return rarity;
    end

    rarity = { isIconic = false };

    local worstRank, bestRank;

    for _, template in ipairs(item.templates) do
        local name, isIconic = GetItemTemplateQuality(template);
        local quality = qualitiesByName[name or ""];

        if isIconic or name == "Iconic" then
            rarity.isIconic = true;
        end

        -- The other qualities tell nothing: 'Random' is made a rarity of when the item is given
        if quality and quality.isTier then
            if not worstRank or quality.rank < worstRank then
                worstRank = quality.rank;
                rarity.worst = name;
            end

            if not bestRank or quality.rank > bestRank then
                bestRank = quality.rank;
                rarity.best = name;
            end
        end
    end

    shop.rarities[item] = rarity;

    return rarity;
end

---@param rarity ShopRarity?
---@return InkColorValue? color Nothing for an item of no rarity
local function GetRarityColor(rarity)
    if not rarity then
        return nil;
    end

    if rarity.isIconic then
        return iconicColor;
    end

    local quality = qualitiesByName[rarity.best or ""];

    return quality and quality.color or nil;
end

---@param rarity ShopRarity
---@return string? text 'Rare to Legendary++', nothing for an item of no rarity
local function GetRarityText(rarity)
    local text;

    if rarity.best and rarity.worst ~= rarity.best then
        text = string.format("%s to %s", qualitiesByName[rarity.worst].label, qualitiesByName[rarity.best].label);
    elseif rarity.best then
        text = qualitiesByName[rarity.best].label;
    end

    if rarity.isIconic then
        text = text and "Iconic, " .. text or "Iconic";
    end

    return text;
end

---Gives the frame of the cell the colour of the rarity of the item: of the best one its templates are of
---@param cell ShopTarget
---@param item CatalogItem
local function ShowRarity(cell, item)
    local color = GetRarityColor(Try("telling the rarity of an item", GetRarity, item));
    local tint = NewInkColor(color or InkColors.blue);

    cell.frame:SetTintColor(tint);
    cell.frame:SetOpacity(color and 0.9 or 0.3);
    cell.tint:SetTintColor(tint);
    cell.tint:SetOpacity(color and 0.07 or 0);
end

---@param index integer Which cell of the grid it is
---@return number x Where its top left corner is, from the one of the shop
---@return number y
local function GetCellPlace(index)
    local column = (index - 1) % layout.columns;
    local row = math.floor((index - 1) / layout.columns);

    return layout.gridLeft + column * (layout.cellWidth + layout.cellGap),
           layout.contentTop + row * (layout.cellHeight + layout.cellGap);
end

---@param text string
---@return integer length In characters: a character of the texts of the game takes a few bytes when it is not a
---Latin one
local function GetLength(text)
    local _, length = text:gsub("[^\128-\191]", "");

    return length;
end

---@param text string
---@param length integer
---@return string start The first characters of the text, the given number of them at most
local function Cut(text, length)
    local count = 0;

    for position = 1, #text do
        local byte = text:byte(position);

        -- A byte which starts a character
        if byte < 128 or byte > 191 then
            count = count + 1;

            if count > length then
                return text:sub(1, position - 1);
            end
        end
    end

    return text;
end

---Cuts a text so that it takes the given number of lines at most. The game does not tell how long a text comes
---out, so a line is taken to be of the given number of characters: fewer than what fits, as the lines break at words.
---@param text string
---@param lineLength integer
---@param maxLineCount integer
---@return string text
---@return integer lineCount How many lines it takes, about
local function FitText(text, lineLength, maxLineCount)
    local lines = {};
    local count = 0;

    for line in (text .. "\n"):gmatch("(.-)\r?\n") do
        local lineCount = math.max(1, math.ceil(GetLength(line) / lineLength));
        local room = maxLineCount - count;

        if lineCount > room then
            if room > 0 then
                table.insert(lines, Cut(line, room * lineLength - 3) .. "...");
                count = maxLineCount;
            end

            break;
        end

        table.insert(lines, line);
        count = count + lineCount;
    end

    return table.concat(lines, "\n"), math.max(1, count);
end

---Shows what is known about the item under the cursor, next to the cell of the item.
---Hides it when the cursor is over no item, and while the list of templates is open.
---@param view ShopView
local function RefreshPopup(view)
    local popup = view.popup;
    local cell = view.hoveredCell;
    local item = cell and cell.isHovered and cell.item or nil;

    if not cell or not item or view.picker.item then
        if popup.cell then
            popup.cell = nil;
            popup.item = nil;
            popup.box:SetVisible(false);
        end

        return;
    end

    local forced = GetForcedRarity();

    -- It tells about this item already
    if popup.cell == cell and popup.item == item and popup.rarity == forced then
        return;
    end

    popup.cell = cell;
    popup.item = item;
    popup.rarity = forced;

    local rarity = Try("telling the rarity of an item", GetRarity, item) or { isIconic = false };
    local color = GetRarityColor(rarity) or InkColors.blue;
    local templateCount = #item.templates;
    local padding = layout.popupPadding;
    local width = layout.popupWidth - padding * 2;
    local y = padding - 8;

    local name, nameLineCount = FitText(item.name, layout.popupNameLength, 3);
    local nameHeight = nameLineCount * layout.popupNameLineHeight;

    popup.name:SetText(name);
    popup.name:SetTintColor(NewInkColor(color));
    MoveInk(popup.nameBox, padding, y, width, nameHeight);
    y = y + nameHeight + 4;

    local kindText = GetItemKindLabel(item);
    local rarityText = GetRarityText(rarity);

    if rarityText then
        kindText = string.format("%s   |   %s", kindText, rarityText);
    end

    popup.kind:SetText(kindText);
    MoveInk(popup.kindBox, padding, y, width, 40);
    y = y + 40 + 14;

    local description = Try("reading about an item", GetItemDescription, item);

    popup.descriptionBox:SetVisible(description ~= nil);

    if description then
        local text, lineCount = FitText(description, layout.popupTextLength, layout.popupTextLineCount);
        local height = lineCount * layout.popupTextLineHeight;

        popup.description:SetText(text);
        MoveInk(popup.descriptionBox, padding, y, width, height);
        y = y + height + 14;
    end

    popup.record:SetText(templateCount == 1 and item.templates[1].key
                         or string.format("%i templates, the first one is %s", templateCount, item.templates[1].key));
    MoveInk(popup.recordBox, padding, y, width, 34);
    y = y + 34 + 6;

    local action = templateCount == 1 and "Click to get it" or "Click to pick one of its templates";

    if forced and CanForceRarity(item) then
        action = string.format("%s   |   It is made %s", action, qualitiesByName[forced].label);
    end

    popup.action:SetText(action);
    MoveInk(popup.actionBox, padding, y, width, 38);

    local height = y + 38 + padding - 8;
    local cellLeft, cellTop = GetCellPlace(cell.index);
    -- Right of the cell while there is room for it there, left of the cell otherwise
    local left = cellLeft + layout.cellWidth + layout.popupGap;

    if left + layout.popupWidth > layout.width then
        left = cellLeft - layout.popupGap - layout.popupWidth;
    end

    MoveInk(popup.box, left, Clamp(cellTop, 0, math.max(0, layout.height - height)), layout.popupWidth, height);
    popup.frame:SetTintColor(NewInkColor(color));
    popup.box:SetVisible(true);
end

---Shows whether the search has the keyboard, and what goes with it being empty or not
---@param view ShopView
local function RefreshSearch(view)
    local search = view.search;
    local isEmpty = shop.query == "";

    search.frame:SetOpacity(search.isFocused and 0.9 or 0.3);
    search.hint:SetVisible(isEmpty and not search.isFocused);
    SetShown(search.clear, not isEmpty);
    UpdateHighlight(search.clear);
end

---@param text string
---@return string text With no spaces around it
local function Trim(text)
    return (text:gsub("^%s+", ""):gsub("%s+$", ""));
end

---@param state string State of the catalog
---@param progress number
---@param group CatalogGroup? The picked one
---@param kind CatalogKind? The picked one
---@param isSearched boolean? Are only the items which were searched for shown?
---@return string
local function GetStatusText(state, progress, group, kind, isSearched)
    if state == "failed" then
        return "The items of the game could not be read, see menu_mod.log";
    end

    if state ~= "ready" then
        return string.format("Reading the items of the game: %i%%", math.floor(progress * 100));
    end

    if not group or not kind then
        return "The game has no items to show";
    end

    local place = group.name;

    if kind ~= group.kinds[1] then
        place = string.format("%s / %s", group.name, kind.name);
    end

    if isSearched and #kind.items == 0 then
        return string.format("'%s': nothing found in %s", Trim(shop.query), place);
    end

    local count = string.format("%i item%s", #kind.items, #kind.items == 1 and "" or "s");

    -- How many records of the game are behind the items, when some of the items are a few records each
    if kind.templateCount > #kind.items then
        count = string.format("%s (%i templates)", count, kind.templateCount);
    end

    if isSearched then
        return string.format("'%s' in %s: %s", Trim(shop.query), place, count);
    end

    return string.format("%s: %s", place, count);
end

---Shows what is picked: the groups, the kinds of the picked group and a page of its items
local function RefreshView()
    local view = shop.view;

    if not view then
        return;
    end

    local state, progress = GetItemCatalogState();
    local groups, isSearched = {}, false;

    if state == "ready" then
        groups, isSearched = GetItemCatalogGroups(shop.query);
    end

    shop.group = Clamp(shop.group, 1, math.max(1, #groups));

    local group = groups[shop.group];
    local kinds = group and group.kinds or {};
    local kindIndex = 1;

    view.kindNames = {};

    for index, shown in ipairs(kinds) do
        view.kindNames[index] = shown.name;

        -- The first kind has every item of the group. It is the one which is shown when no kind is picked,
        -- and when the picked one is not listed: a search leaves out the kinds it has found nothing of.
        if index > 1 and shown.name == shop.kindName then
            kindIndex = index;
        end
    end

    local kind = kinds[kindIndex];
    local items = kind and kind.items or {};
    local pageCount = math.max(1, math.ceil(#items / #view.cells));

    shop.page = Clamp(shop.page, 1, pageCount);

    for index, row in ipairs(view.groups) do
        local shown = groups[index];

        SetShown(row, shown ~= nil);
        row.isSelected = index == shop.group;

        if shown then
            local count = #shown.kinds[1].items;

            -- A search tells how much it has found in every group
            row.text:SetText(isSearched and string.format("%s  (%i)", shown.name, count) or shown.name);
            row.text:SetOpacity(isSearched and count == 0 and 0.35 or 1.0);
        end

        UpdateHighlight(row);
    end

    for index, row in ipairs(view.kinds) do
        local shown = kinds[index];

        -- A group of one kind has nothing to pick from
        SetShown(row, shown ~= nil and #kinds > 1);
        row.isSelected = index == kindIndex;

        if shown then
            row.text:SetText(string.format("%s  (%i)", shown.name, #shown.items));
        end

        UpdateHighlight(row);
    end

    local firstIndex = (shop.page - 1) * #view.cells;

    for index, cell in ipairs(view.cells) do
        local item = items[firstIndex + index];

        cell.item = item;
        SetShown(cell, item ~= nil);

        if item then
            cell.name:SetText(item.name);
            -- The record of the item, or how many of them there are to pick from
            cell.key:SetText(#item.templates == 1 and item.templates[1].key
                             or string.format("%i templates", #item.templates));
            ShowIcon(cell, item);
            ShowRarity(cell, item);
        end

        UpdateHighlight(cell);
    end

    SetShown(view.previous, pageCount > 1);
    SetShown(view.next, pageCount > 1);
    UpdateHighlight(view.previous);
    UpdateHighlight(view.next);
    view.pageText:SetText(pageCount > 1 and string.format("Page %i of %i", shop.page, pageCount) or "");

    if not view.message then
        view.status:SetText(GetStatusText(state, progress, group, kind, isSearched));
    end

    local forced = GetForcedRarity();

    for _, row in ipairs(view.rarities) do
        if row.index == 0 then
            row.isSelected = forced == nil;
        else
            row.isSelected = qualities[row.index].name == forced;
        end

        UpdateHighlight(row);
    end

    RefreshSearch(view);
    RefreshPopup(view);
end

---Makes the shop show only the items which have every word of the text. When the picked group has none of them,
---the first group which has some is picked.
---@param query string
---@return boolean isChanged Is it another text than the one which was searched for?
local function SetQuery(query)
    if query == shop.query then
        return false;
    end

    shop.query = query;
    shop.page = 1;

    -- What was found is told about at once, not after what was given a moment ago
    if shop.view then
        shop.view.message = nil;
    end

    if GetItemCatalogState() ~= "ready" then
        return true;
    end

    local groups, isSearched = GetItemCatalogGroups(query);
    local group = groups[shop.group];

    if isSearched and group and #group.kinds[1].items == 0 then
        for index, other in ipairs(groups) do
            if #other.kinds[1].items > 0 then
                shop.group = index;
                shop.kindName = nil;
                break;
            end
        end
    end

    return true;
end

---Puts what is searched for into the field of the search
---@param view ShopView
local function ShowQuery(view)
    local search = view.search;

    Try("showing what is searched for", function ()
        search.input:SetText(shop.query);
        -- What the field has now is not something which was typed
        search.typed = search.input:GetText();
    end);
end

---Looks at what was typed into the field of the search: the game does the typing, the shop follows it
---@param view ShopView
local function ReadSearch(view)
    local search = view.search;
    local typed = search.input:GetText();

    if type(typed) ~= "string" or typed == search.typed then
        return;
    end

    search.typed = typed;

    if SetQuery(typed) then
        RefreshView();
    end
end

---Gives the keyboard to the search: what is typed goes into its field
---@param view ShopView
local function FocusSearch(view)
    local search = view.search;

    search.clickedAt = os.clock();

    if search.isFocused then
        return;
    end

    search.isFocused = Try("giving the keyboard to the search", function ()
        search.input:RequestFocus();
        return true;
    end) == true;

    RefreshSearch(view);
end

---Takes the keyboard from the search
---@param view ShopView
local function UnfocusSearch(view)
    local search = view.search;

    if not search.isFocused then
        return;
    end

    search.isFocused = false;

    Try("taking the keyboard from the search", function ()
        search.input:RequestUnfocus();
    end);

    RefreshSearch(view);
end

---How many of the item a click gives: it depends on the keys which are held
---@param evt inkPointerEvent
---@return integer
local function GetClickAmount(evt)
    if evt:IsControlDown() then
        return 100;
    end

    if evt:IsShiftDown() then
        return 10;
    end

    return 1;
end

---@param itemId ItemID
---@return boolean isUnique Is every item of this kind an item of its own (a weapon, a piece of clothes),
---not a part of a stack?
local function IsUnique(itemId)
    return ItemID.GetStructure(itemId).value == "Unique";
end

---Makes an item the player has of the given rarity, the way the vendors of the game do it to what they sell
---@param player PlayerPuppet
---@param itemId ItemID
---@param rarity string Name of the quality
---@return boolean
local function ForceRarity(player, itemId, rarity)
    local itemData = Game.GetTransactionSystem():GetItemData(player, itemId);

    if not itemData then
        error("the game does not have the item it has just given");
    end

    RPGManager.ForceItemTier(player, itemData, rarity);

    return true;
end

---Gives the player what the template makes
---@param template CatalogTemplate
---@param amount integer
---@param rarity string? Name of the quality the items are made of. As the game makes them when it is not given.
---@return integer given How many were given
---@return integer forced How many of them were made of the rarity
local function GiveItem(template, amount, rarity)
    local player = Game.GetPlayer();
    local transactionSystem = Game.GetTransactionSystem();
    local itemId = ItemID.FromTDBID(template.id);
    local isUnique = false;

    -- An item which does not stack is told by its ID. Only such an item has a rarity of its own.
    if amount > 1 or rarity then
        isUnique = Try("telling if an item stacks", IsUnique, itemId) == true;
    end

    if not isUnique then
        if transactionSystem:GiveItem(player, itemId, amount) then
            return amount, 0;
        end

        return 0, 0;
    end

    local given = 0;
    local forced = 0;

    for index = 1, math.min(amount, maxUniqueAmount) do
        -- These do not stack: every one of them is made anew
        if index > 1 then
            itemId = ItemID.FromTDBID(template.id);
        end

        if transactionSystem:GiveItem(player, itemId, 1) then
            given = given + 1;

            if rarity and Try("setting the rarity of an item", ForceRarity, player, itemId, rarity) then
                forced = forced + 1;
            end
        end
    end

    return given, forced;
end

---Gives the item and tells about it
---@param view ShopView
---@param item CatalogItem
---@param template CatalogTemplate Which of its templates the item is made by
---@param cell ShopTarget? The cell the item was clicked in
---@param evt inkPointerEvent The click: the keys held with it tell how many are given
local function TakeItem(view, item, template, cell, evt)
    local amount = Try("reading the keys held with a click", GetClickAmount, evt) or 1;
    local rarity = CanForceRarity(item) and GetForcedRarity() or nil;
    local given, forced = GiveItem(template, amount, rarity);
    local text;

    if given == 0 then
        text = string.format("The game did not give %s", item.name);
    elseif given == 1 then
        text = string.format("Got %s", item.name);
    else
        text = string.format("Got %i of %s", given, item.name);
    end

    if rarity and given > 0 then
        if forced == given then
            text = string.format("%s, made %s", text, qualitiesByName[rarity].label);
        else
            text = string.format("%s, the rarity could not be set", text);
        end
    end

    Log(string.format("%s (%s).", text, template.key));
    ShowNotification(CreateNotification(feature.name, text .. ".", given > 0 and "info" or "error"));

    -- An item of a few templates: which one of them it was
    view.message = #item.templates > 1 and string.format("%s  (%s)", text, template.key) or text;
    view.messageUntil = os.clock() + 3;
    view.status:SetText(view.message);

    -- The cell blinks: a click should be seen
    if view.flashing then
        view.flashing.isFlashing = false;
        UpdateHighlight(view.flashing);
        view.flashing = nil;
    end

    if cell then
        cell.isFlashing = true;
        view.flashing = cell;
        view.flashUntil = os.clock() + 0.15;
        UpdateHighlight(cell);
    end
end

---The game does not tell that the cursor has left a widget which was hidden, or covered, under it
---@param view ShopView
local function ForgetCursor(view)
    for _, target in pairs(view.targets) do
        if target.isHovered then
            target.isHovered = false;
            UpdateHighlight(target);
        end
    end

    view.hoveredCell = nil;
    RefreshPopup(view);
end

---Where the template goes in the list: the ones of no quality first, then from the worst quality to the best one
---@param template CatalogTemplate
---@return integer
local function GetQualityRank(template)
    local quality = qualitiesByName[template.quality or ""];

    return quality and quality.rank or 0;
end

---Shows a page of the list of templates
---@param view ShopView
local function RefreshPicker(view)
    local picker = view.picker;
    local templates = picker.templates;
    local pageCount = math.max(1, math.ceil(#templates / #picker.rows));

    picker.page = Clamp(picker.page, 1, pageCount);

    local firstIndex = (picker.page - 1) * #picker.rows;

    for index, row in ipairs(picker.rows) do
        local template = templates[firstIndex + index];

        row.template = template;
        SetShown(row, template ~= nil);

        if template then
            local quality = qualitiesByName[template.quality or ""];

            row.text:SetText(template.key);
            row.quality:SetText(quality and quality.label or "");

            if quality then
                row.quality:SetTintColor(NewInkColor(quality.color));
            end
        end

        UpdateHighlight(row);
    end

    SetShown(picker.previous, pageCount > 1);
    SetShown(picker.next, pageCount > 1);
    UpdateHighlight(picker.previous);
    UpdateHighlight(picker.next);
    picker.pageText:SetText(pageCount > 1 and string.format("Page %i of %i", picker.page, pageCount) or "");
end

---Lists the templates of the item of the cell over the shop: the one which is clicked there is what is given
---@param view ShopView
---@param cell ShopTarget
local function OpenPicker(view, cell)
    local picker = view.picker;
    local item = cell.item;

    if not item then
        return;
    end

    local templates = {};

    for index, template in ipairs(item.templates) do
        templates[index] = template;
        -- The quality is kept by the template: the game is asked once
        Try("telling the quality of a template", GetItemTemplateQuality, template);
    end

    table.sort(templates, function (first, second)
        local firstRank = GetQualityRank(first);
        local secondRank = GetQualityRank(second);

        if firstRank ~= secondRank then
            return firstRank < secondRank;
        end

        return first.key < second.key;
    end);

    picker.item = item;
    picker.cell = cell;
    picker.templates = templates;
    picker.page = 1;

    ForgetCursor(view);

    picker.title:SetText(item.name);
    picker.count:SetText(string.format("%i templates of the game make this item. Click the one to get.", #templates));
    picker.root:SetVisible(true);

    RefreshPicker(view);
end

---@param view ShopView
local function ClosePicker(view)
    local picker = view.picker;

    picker.item = nil;
    picker.cell = nil;
    picker.templates = {};
    picker.root:SetVisible(false);

    ForgetCursor(view);
end

---Finds what the event has happened to
---@param evt inkPointerEvent
---@return ShopTarget?
local function GetEventTarget(evt)
    local view = shop.view;

    if not view then
        return nil;
    end

    local widget = evt:GetCurrentTarget();

    if not widget then
        return nil;
    end

    return view.targets[GetInkNameKey(widget:GetName())];
end

---A click while the list of templates is open
---@param view ShopView
---@param target ShopTarget
---@param evt inkPointerEvent
local function OnPickerRelease(view, target, evt)
    local picker = view.picker;

    if target.kind == "template" then
        local item = picker.item;
        local cell = picker.cell;
        local template = target.template;

        if item and template then
            ClosePicker(view);
            TakeItem(view, item, template, cell, evt);
        end
    elseif target.kind == "templatePage" then
        picker.page = picker.page + target.index;
        RefreshPicker(view);
    elseif target.kind ~= "pickerBox" then
        -- The button which closes the list, or a click outside of the list
        ClosePicker(view);
    end
end

---@param evt inkPointerEvent
local function OnRelease(evt)
    if not evt:IsAction("click") then
        return;
    end

    local view = shop.view;
    local target = GetEventTarget(evt);

    if not view or not target then
        return;
    end

    if view.picker.item then
        OnPickerRelease(view, target, evt);
        return;
    end

    if target.kind == "search" then
        FocusSearch(view);
        return;
    end

    -- A click on anything else takes the keyboard from the search
    UnfocusSearch(view);

    if target.kind == "cell" then
        local item = target.item;

        if item and #item.templates > 1 then
            OpenPicker(view, target);
        elseif item then
            TakeItem(view, item, item.templates[1], target, evt);
        end

        return;
    end

    if target.kind == "group" then
        shop.group = target.index;
        shop.kindName = nil;
        shop.page = 1;
    elseif target.kind == "kind" then
        -- The first one of the list is every kind of the group
        shop.kindName = target.index > 1 and view.kindNames[target.index] or nil;
        shop.page = 1;
    elseif target.kind == "page" then
        shop.page = shop.page + target.index;
    elseif target.kind == "rarity" then
        SetSetting(raritySetting, target.index > 0 and qualities[target.index].name or "");
    elseif target.kind == "searchClear" then
        SetQuery("");
        ShowQuery(view);
    else
        -- A click the game tells about once more: what the list of templates is made of hears of a click on its line
        return;
    end

    RefreshView();
end

---@param evt inkPointerEvent
---@param isHovered boolean
local function OnHover(evt, isHovered)
    local view = shop.view;
    local target = GetEventTarget(evt);

    if not view or not target then
        return;
    end

    -- What is under the list of templates is not lit while the list is open
    if isHovered and view.picker.item and not pickerKinds[target.kind] then
        return;
    end

    target.isHovered = isHovered;
    UpdateHighlight(target);

    if target.kind == "cell" then
        if isHovered then
            view.hoveredCell = target;
        elseif view.hoveredCell == target then
            view.hoveredCell = nil;
        end

        RefreshPopup(view);
    end
end

---The game closes the vendor menu on 'back' (Esc), and it is told to in two places: the vendor screen and the header
---of the menu both hear of the press. While the list of templates is open, 'back' closes the list and not the shop,
---and while the search has the keyboard, 'back' takes the keyboard from it. So both places are kept from answering:
---the one which hears first does that, the other one is held back once.
---@param place string 'screen' or 'header': which of the two has heard of 'back'
---@return boolean isHeld Should the game be kept from closing the menu?
local function HoldBack(place)
    local view = shop.view;
    local now = os.clock();
    local isTaken = false;

    if view and view.picker.item then
        ClosePicker(view);
        isTaken = true;
    elseif view and view.search.isFocused then
        UnfocusSearch(view);
        isTaken = true;
    end

    if isTaken then
        shop.heldBack = { place = place == "screen" and "header" or "screen", untilTime = now + 2 };

        return true;
    end

    local held = shop.heldBack;

    shop.heldBack = nil;

    return held ~= nil and held.place == place and now < held.untilTime;
end

---A key or a mouse button was let go of while the vendor menu is open: the header of the menu hears of every one
---of them, wherever the cursor is. The menu closes on 'back' and goes through its tabs on the keys of that.
---@param evt inkPointerEvent
---@return boolean isHeld Should the game be kept from doing what it does about the key in a vendor menu?
local function OnMenuRelease(evt)
    local view = shop.view;

    if evt:IsAction("back") then
        return HoldBack("header");
    end

    if not view or not view.search.isFocused then
        return false;
    end

    -- A click outside of the field of the search takes the keyboard from it. The click which has given it the
    -- keyboard is told about here as well, after the field has heard of it.
    if evt:IsAction("click") and os.clock() - view.search.clickedAt > 0.25 then
        UnfocusSearch(view);
    end

    -- What is typed into the search is not a key of the menu
    return true;
end

---Creates what the widgets of the shop tell about clicks to, once: an object of the game which calls into Lua
---@return { proxy: any, target: any, release: any, hoverOver: any, hoverOut: any }
local function GetListener()
    if shop.listener then
        return shop.listener;
    end

    local arguments = { "handle:inkPointerEvent" };

    local proxy = NewProxy({
        OnRelease = {
            args = arguments,
            callback = function (evt) Try("handling a click", OnRelease, evt) end
        },
        OnHoverOver = {
            args = arguments,
            callback = function (evt) Try("handling the cursor", OnHover, evt, true) end
        },
        OnHoverOut = {
            args = arguments,
            callback = function (evt) Try("handling the cursor", OnHover, evt, false) end
        }
    });

    -- The proxy is kept: the object of the game lives as long as it does
    shop.listener = {
        proxy = proxy,
        target = proxy:Target(),
        release = proxy:Function("OnRelease"),
        hoverOver = proxy:Function("OnHoverOver"),
        hoverOut = proxy:Function("OnHoverOut")
    };

    Log(string.format("the listener of clicks is made: %s, %s, %s.", tostring(shop.listener.release),
                      tostring(shop.listener.hoverOver), tostring(shop.listener.hoverOut)));

    return shop.listener;
end

---Makes the widget tell the shop about the clicks on it and about the cursor over it
---@param view ShopView
---@param target ShopTarget
local function Listen(view, target)
    local listener = GetListener();
    local name = string.format("%s_%i", target.kind, target.index);

    target.box:SetName(name);
    target.box:SetInteractive(true);
    target.box:RegisterToCallback("OnRelease", listener.target, listener.release);
    target.box:RegisterToCallback("OnHoverOver", listener.target, listener.hoverOver);
    target.box:RegisterToCallback("OnHoverOut", listener.target, listener.hoverOut);

    view.targets[GetInkNameKey(name)] = target;
end

---Creates a line of text which can be clicked
---@param view ShopView
---@param parent inkCompoundWidget
---@param kind string
---@param index integer
---@param x number
---@param y number
---@param width number
---@param height number
---@param textOptions InkTextOptions
---@return ShopTarget
local function NewRow(view, parent, kind, index, x, y, width, height, textOptions)
    local box = NewInkCanvas(kind, parent, x, y, width, height);

    ---@type ShopTarget
    local row = {
        kind = kind,
        index = index,
        box = box,
        fill = NewInkFill("fill", box, InkColors.red, 0),
        text = NewInkText("text", box, textOptions),
        isSelected = false,
        isHovered = false
    };

    Listen(view, row);

    return row;
end

---Creates a cell of the grid: an icon with the name of the item and the name of its record under it
---@param view ShopView
---@param parent inkCompoundWidget
---@param index integer
---@return ShopTarget
local function NewCell(view, parent, index)
    local x, y = GetCellPlace(index);
    local box = NewInkCanvas("cell", parent, x, y, layout.cellWidth, layout.cellHeight);
    local textWidth = layout.cellWidth - 32;

    -- A thin frame: a bright rectangle with a dark one, a bit smaller, on top of it.
    -- The frame and the touch of colour over the dark one are of the colour of the rarity of the item.
    local frame = NewInkFill("frame", box, InkColors.blue, 0.3);

    NewInkFill("background", box, InkColors.dark, 0.95, 3);

    ---@type ShopTarget
    local cell = {
        kind = "cell",
        index = index,
        box = box,
        frame = frame,
        tint = NewInkFill("tint", box, InkColors.blue, 0, 3),
        fill = NewInkFill("fill", box, InkColors.blue, 0, 3),
        icon = NewInkIcon("icon", box, layout.cellWidth / 2, 120),
        isSelected = false,
        isHovered = false
    };

    cell.name = NewInkLabel("name", box, 16, 232, textWidth, 84, {
        size = 30, color = InkColors.blue, horizontal = "Center", vertical = "Top", wrapWidth = textWidth
    });

    cell.key = NewInkLabel("key", box, 16, 318, textWidth, 30, {
        size = 22, color = InkColors.white, opacity = 0.4, horizontal = "Center"
    });

    Listen(view, cell);

    return cell;
end

---Creates the list of the templates of an item. It is hidden until an item of a few templates is clicked.
---@param view ShopView
---@param panel inkCanvas The shop: the list covers all of it
---@return ShopPicker
local function NewPicker(view, panel)
    local root = NewInkCanvas("picker", panel, 0, 0, layout.width, layout.height);

    ---@type ShopPicker
    local picker = { root = root, rows = {}, templates = {}, page = 1 };

    -- What is around the list: it dims the shop and takes the clicks which miss the list. It is not what the list
    -- is put on: the game tells about a click on a widget to the widgets it is put on as well.
    local back = NewInkCanvas("pickerBack", root, 0, 0, layout.width, layout.height);

    NewInkFill("shade", back, InkColors.dark, 0.85);
    Listen(view, { kind = "pickerBack", index = 0, box = back, isSelected = false, isHovered = false });

    local rowsHeight = layout.pickerRowCount * layout.pickerRowHeight;
    local footerTop = layout.pickerRowsTop + rowsHeight + 20;
    local height = footerTop + layout.footerHeight + 24;
    local box = NewInkCanvas("pickerBox", root, (layout.width - layout.pickerWidth) / 2, (layout.height - height) / 2,
                             layout.pickerWidth, height);

    NewInkFill("frame", box, InkColors.blue, 0.6);
    NewInkFill("background", box, InkColors.dark, 1.0, 2);
    -- A click between the lines of the list is not a click outside of it
    Listen(view, { kind = "pickerBox", index = 0, box = box, isSelected = false, isHovered = false });

    picker.title = NewInkLabel("title", box, 40, 20, layout.pickerWidth - 380, 70, {
        size = 44, color = InkColors.yellow
    });

    picker.count = NewInkLabel("count", box, 40, 90, layout.pickerWidth - 80, 44, {
        size = 28, color = InkColors.white, opacity = 0.6
    });

    NewRow(view, box, "pickerClose", 0, layout.pickerWidth - 300, 24, 280, 60, {
        text = "Close", size = 34, color = InkColors.red, horizontal = "Center", upperCase = true
    });

    for index = 1, layout.pickerRowCount do
        local row = NewRow(view, box, "template", index, 20,
                           layout.pickerRowsTop + (index - 1) * layout.pickerRowHeight,
                           layout.pickerWidth - 40, layout.pickerRowHeight,
                           { size = 32, color = InkColors.blue, padding = 20 });

        row.quality = NewInkText("quality", row.box, {
            size = 30, color = InkColors.white, horizontal = "Right", padding = 20
        });

        picker.rows[index] = row;
    end

    local pageOptions = { size = 34, color = InkColors.red, horizontal = "Center", upperCase = true };

    pageOptions.text = "Previous";
    picker.previous = NewRow(view, box, "templatePage", -1, 20, footerTop,
                             layout.pageButtonWidth, layout.footerHeight, pageOptions);

    pageOptions.text = "Next";
    picker.next = NewRow(view, box, "templatePage", 1, layout.pickerWidth - 20 - layout.pageButtonWidth, footerTop,
                         layout.pageButtonWidth, layout.footerHeight, pageOptions);

    picker.pageText = NewInkLabel("page", box, 20 + layout.pageButtonWidth, footerTop,
                                  layout.pickerWidth - 40 - layout.pageButtonWidth * 2, layout.footerHeight,
                                  { size = 34, color = InkColors.red, horizontal = "Center" });

    root:SetVisible(false);

    return picker;
end

---Creates the field of the search: a frame with a line which is typed into, and a button which empties it
---@param view ShopView
---@param panel inkCanvas
---@return ShopSearch
local function NewSearch(view, panel)
    local clearWidth = 64;
    local box = NewInkCanvas("search", panel, 0, layout.searchTop, layout.groupWidth, layout.searchHeight);
    local frame = NewInkFill("frame", box, InkColors.blue, 0.3);

    NewInkFill("background", box, InkColors.dark, 0.95, 3);

    ---@type ShopTarget
    local target = {
        kind = "search",
        index = 0,
        box = box,
        fill = NewInkFill("fill", box, InkColors.blue, 0, 3),
        isSelected = false,
        isHovered = false
    };

    -- The text ends where the button which empties the field starts
    local line = NewInkCanvas("line", box, 20, 0, layout.groupWidth - 20 - clearWidth, layout.searchHeight);

    ---@type ShopSearch
    local search = {
        target = target,
        frame = frame,
        hint = NewInkText("hint", line, { text = "Search", size = 34, color = InkColors.white, opacity = 0.4 }),
        input = NewInkTextInput("input", line, { size = 34, color = InkColors.white }, maxQueryLength),
        isFocused = false,
        clickedAt = 0,
        typed = ""
    };

    Listen(view, target);

    -- The line hears of the cursor itself, as the one of the game does: a click on it is a click on the field,
    -- whether the game tells the field about it or not
    local listener = GetListener();

    search.input:RegisterToCallback("OnRelease", listener.target, listener.release);
    view.targets[GetInkNameKey("input")] = target;

    -- The button is not put on the field: a click on it would be a click on the field as well
    search.clear = NewRow(view, panel, "searchClear", 0, layout.groupWidth - clearWidth, layout.searchTop + 4,
                          clearWidth - 4, layout.searchHeight - 8,
                          { text = "X", size = 34, color = InkColors.red, horizontal = "Center" });

    return search;
end

---Creates the list of the rarities the weapons and the clothes can be made of, under the groups
---@param view ShopView
---@param panel inkCanvas
---@return ShopTarget[]
local function NewRarities(view, panel)
    local top = layout.contentTop + layout.groupCount * (layout.groupHeight + 6) + layout.rarityGap;

    NewInkLabel("rarityTitle", panel, 0, top, layout.groupWidth, layout.rarityTitleHeight, {
        text = "Rarity of weapons and clothes", size = 28, color = InkColors.white, opacity = 0.6,
        upperCase = true, padding = 20
    });

    top = top + layout.rarityTitleHeight;

    ---@type ShopTarget[]
    local rows = {};

    -- The first one leaves the items as the game makes them, the other ones are the rarities
    for index = 0, tierCount do
        local quality = qualities[index];

        table.insert(rows, NewRow(view, panel, "rarity", index, 0, top + index * layout.rarityHeight,
                                  layout.groupWidth, layout.rarityHeight, {
            text = quality and quality.label or "As the game makes them",
            size = 32,
            color = quality and quality.color or InkColors.white,
            padding = 20
        }));
    end

    return rows;
end

---Creates what tells about the item under the cursor. It is hidden until the cursor is over an item, and it does
---not hear of the cursor itself: what is under it does.
---@param panel inkCanvas
---@return ShopPopup
local function NewPopup(panel)
    local box = NewInkCanvas("popup", panel, 0, 0, layout.popupWidth, 400);
    local width = layout.popupWidth - layout.popupPadding * 2;

    ---@type ShopPopup
    local popup = { box = box, frame = NewInkFill("frame", box, InkColors.blue, 0.9) };

    NewInkFill("background", box, InkColors.dark, 1.0, 3);

    -- Where the texts are and how high they are is set when they are filled: see 'RefreshPopup'
    popup.name, popup.nameBox = NewInkLabel("name", box, 0, 0, width, 50, {
        size = 40, color = InkColors.blue, vertical = "Top", wrapWidth = width
    });

    popup.kind, popup.kindBox = NewInkLabel("kind", box, 0, 0, width, 40, {
        size = 28, color = InkColors.white, opacity = 0.7
    });

    popup.description, popup.descriptionBox = NewInkLabel("description", box, 0, 0, width, 40, {
        size = 28, color = InkColors.white, vertical = "Top", wrapWidth = width
    });

    popup.record, popup.recordBox = NewInkLabel("record", box, 0, 0, width, 34, {
        size = 24, color = InkColors.white, opacity = 0.4
    });

    popup.action, popup.actionBox = NewInkLabel("action", box, 0, 0, width, 38, {
        size = 28, color = InkColors.red
    });

    box:SetVisible(false);

    return popup;
end

---Builds the shop inside of the vendor screen of the game
---@param controller FullscreenVendorGameController
---@return ShopView
local function BuildView(controller)
    local root = controller:GetRootCompoundWidget();
    local hidden = {};

    -- What the vendor screen is made of stays where it is, out of sight: the screen takes itself apart when closed
    for index = 0, root:GetNumChildren() - 1 do
        local child = root:GetWidgetByIndex(index);

        table.insert(hidden, tostring(child:GetName().value));
        child:SetVisible(false);
    end

    Log(string.format("the vendor screen is here, %i widgets of it were hidden: %s.", #hidden,
                      table.concat(hidden, ", ")));

    -- The screen shows itself with an animation which is not played for the shop
    Try("showing the screen", function ()
        root:SetVisible(true);
        root:SetOpacity(1.0);
    end);

    ---@type ShopView
    local view = { root = root, targets = {}, groups = {}, kinds = {}, cells = {}, kindNames = {} };
    local panel = NewInkCanvas("menu_mod_item_shop", root, layout.left, layout.top, layout.width, layout.height);

    -- The game is seen through the menu: the texts need something dark behind them
    NewInkFill("backdrop", panel, InkColors.dark, 0.7);

    view.search = NewSearch(view, panel);

    view.status = NewInkLabel("status", panel, layout.statusLeft, 0, layout.hintLeft - layout.statusLeft,
                              layout.headerHeight, { size = 40, color = InkColors.yellow });

    NewInkLabel("hint", panel, layout.hintLeft, 0, layout.width - layout.hintLeft, layout.headerHeight, {
        text = "Click: get the item   |   Shift: 10   |   Ctrl: 100   |   Esc: close",
        size = 32, color = InkColors.red, opacity = 0.7, horizontal = "Right"
    });

    for index = 1, layout.groupCount do
        view.groups[index] = NewRow(view, panel, "group", index, 0,
                                    layout.contentTop + (index - 1) * (layout.groupHeight + 6),
                                    layout.groupWidth, layout.groupHeight,
                                    { size = 44, color = InkColors.red, upperCase = true, padding = 20 });
    end

    for index = 1, layout.kindCount do
        view.kinds[index] = NewRow(view, panel, "kind", index, layout.kindLeft,
                                   layout.contentTop + (index - 1) * layout.kindHeight,
                                   layout.kindWidth, layout.kindHeight,
                                   { size = 32, color = InkColors.red, padding = 16 });
    end

    for index = 1, layout.columns * layout.rows do
        view.cells[index] = NewCell(view, panel, index);
    end

    local gridWidth = layout.width - layout.gridLeft;
    local pageOptions = { size = 38, color = InkColors.red, horizontal = "Center", upperCase = true };

    pageOptions.text = "Previous";
    view.previous = NewRow(view, panel, "page", -1, layout.gridLeft, layout.footerTop,
                           layout.pageButtonWidth, layout.footerHeight, pageOptions);

    pageOptions.text = "Next";
    view.next = NewRow(view, panel, "page", 1, layout.width - layout.pageButtonWidth, layout.footerTop,
                       layout.pageButtonWidth, layout.footerHeight, pageOptions);

    view.pageText = NewInkLabel("page", panel, layout.gridLeft + layout.pageButtonWidth, layout.footerTop,
                                gridWidth - layout.pageButtonWidth * 2, layout.footerHeight,
                                { size = 38, color = InkColors.red, horizontal = "Center" });

    view.rarities = NewRarities(view, panel);

    -- The last ones: what is made later is shown over what was made before it
    view.popup = NewPopup(panel);
    view.picker = NewPicker(view, panel);

    -- What was searched for before the shop was closed is searched for still
    ShowQuery(view);

    return view;
end

---Tells if the vendor screen was opened for the shop, not for a vendor
---@param userData IScriptable? What the screen was opened with
---@return boolean
local function IsShopRequest(userData)
    if userData == nil then
        return false;
    end

    local succeeded, vendorId = pcall(function () return userData.vendorData.data.vendorId end);

    if succeeded and type(vendorId) == "string" then
        return vendorId == shopVendorId;
    end

    -- What it was opened with cannot be read: the screen which shows up right after the shop was asked for is taken
    return shop.isRequested;
end

---Asks the game for its vendor menu, with the player in place of a vendor. The shop is built when the menu shows up.
local function OpenShop()
    local player = Game.GetPlayer();

    if not player then
        return;
    end

    -- The widgets of a shop which is gone are gone as well
    if shop.view and not IsDefined(shop.view.root) then
        shop.view = nil;
    end

    if shop.view or shop.isRequested then
        return;
    end

    -- Clothes have an icon for each body
    local isMale = Try("telling the body of the player", function ()
        return player:GetResolvedGenderName().value == "Male";
    end) == true;

    -- Both take a while when done for the first time. They are done here, not in the middle of the menu being built.
    GetListener();
    StartItemCatalog(isMale);

    local panelData = VendorPanelData.new();
    -- A structure which belongs to an object is handed over as a copy: it is changed and put back
    local vendorData = panelData.data;

    vendorData.vendorId = shopVendorId;
    vendorData.entityID = player:GetEntityID();
    vendorData.isActive = true;
    panelData.data = vendorData;

    shop.isRequested = true;
    shop.requestedAt = os.clock();

    Game.GetUISystem():RequestVendorMenu(panelData);
    Log("the game was asked for the vendor menu.");
end

---Forgets the widgets of the shop: the screen they were on is gone
local function CloseView()
    shop.view = nil;
    shop.heldBack = nil;
end

feature.onInit = function ()
    -- The vendor screen fills itself when it is told who the vendor is. For the shop it is filled by the mod.
    Override("FullscreenVendorGameController", "OnSetUserData", function (this, userData, wrappedMethod)
        if not IsShopRequest(userData) then
            return wrappedMethod(userData);
        end

        shop.isRequested = false;

        local succeeded, view = pcall(BuildView, this);

        if succeeded then
            shop.view = view;

            Try("showing the items", RefreshView);
            Log("the shop is open.");
        else
            Report(string.format("the shop could not be built: %s", tostring(view)));
            ShowNotification(CreateNotification(feature.name,
                "The shop could not be shown, see menu_mod.log. Esc closes the empty screen.", "error"));
        end

        return false;
    end);

    -- What the vendor screen does about the keys of selling and comparing is of no use without a vendor
    Override("FullscreenVendorGameController", "OnHandleGlobalRelease", function (this, evt, wrappedMethod)
        if shop.view then
            return false;
        end

        return wrappedMethod(evt);
    end);

    -- 'back' (Esc) closes the list of templates while it is open, or takes the keyboard from the search, and closes
    -- the shop only after that, see 'HoldBack'. The vendors of the game go through these as well: they are left
    -- to the game.
    Override("FullscreenVendorGameController", "OnBack", function (this, userData, wrappedMethod)
        if shop.view and Try("handling 'back' on the vendor screen", HoldBack, "screen") then
            return false;
        end

        return wrappedMethod(userData);
    end);

    -- The menu is told about every key and about the cursor moving
    Override("VendorHubMenuGameController", "OnButtonRelease", function (this, evt, wrappedMethod)
        if shop.view and Try("handling a key in the vendor menu", OnMenuRelease, evt) then
            return false;
        end

        return wrappedMethod(evt);
    end);

    Observe("FullscreenVendorGameController", "OnUninitialize", function ()
        if shop.view then
            CloseView();
            Log("the shop was closed.");
        end
    end);

    -- The header of the vendor menu has the name of the vendor in it
    ObserveAfter("VendorHubMenuGameController", "OnSetUserData", function (this)
        -- The menu may have shown the vendor screen already: then the shop is built by now
        if shop.isRequested or shop.view then
            Try("naming the menu", function ()
                inkTextRef.SetText(this.vendorShopLabel, "ITEM SHOP");
            end);
        end
    end);
end

feature.setupHotkeys = function ()
    registerInput("itemshop_open", "Open item shop", function (pressed)
        if pressed then
            shop.isPending = true;
        end
    end);
end

-- Another save: nothing of the previous one is on the screen
feature.onSessionStart = function ()
    shop.isPending = false;
    shop.isRequested = false;
    CloseView();
end

feature.onUpdate = function ()
    local now = os.clock();

    if shop.isPending then
        shop.isPending = false;
        OpenShop();
    end

    if shop.isRequested and now - shop.requestedAt > requestTimeout then
        shop.isRequested = false;

        Log("the game did not show the vendor menu.");
        ShowNotification(CreateNotification(feature.name,
            "The game did not open the shop. It opens while you play, not from another menu.", "error"));
    end

    local view = shop.view;

    if GetItemCatalogState() == "reading" then
        UpdateItemCatalog();

        -- The shop shows how far the reading is, and the items once it is over
        if view then
            local state, progress = GetItemCatalogState();

            if state == "reading" then
                view.status:SetText(GetStatusText(state, progress));
            else
                RefreshView();
            end
        end
    end

    if not view then
        return;
    end

    Try("reading what was typed into the search", ReadSearch, view);

    if view.message and now >= view.messageUntil then
        view.message = nil;
        RefreshView();
    end

    if view.flashing and now >= view.flashUntil then
        view.flashing.isFlashing = false;
        UpdateHighlight(view.flashing);
        view.flashing = nil;
    end
end

feature.onDraw = function ()
    if ImGui.Button("Open") then
        shop.isPending = true;
    end

    local state, progress = GetItemCatalogState();

    if state == "ready" then
        DrawColoredText(Theme.textDim, string.format("%i items (%i templates) are in the shop.", GetItemCatalogCount()));
    elseif state == "reading" then
        DrawColoredText(Theme.textDim, string.format("Reading the items of the game: %i%%", math.floor(progress * 100)));
    elseif state == "failed" then
        DrawWrappedText(Theme.warning, "The items of the game could not be read, see menu_mod.log");
    else
        DrawWrappedText(Theme.textDim, "The items of the game are read when the shop is opened for the first time.");
    end
end

RegisterFeature("Economy", feature);
