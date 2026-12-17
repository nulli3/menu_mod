require 'features';
require 'settings';
require 'ui/feature_status';
require 'ui/theme';
require 'ui/widgets';
require 'utils/log';

local mainSection = "MAIN";

---The section which is made of the features of all the other ones:
---it lists the features which are turned on and finds any feature by a word
local activeSection = "ACTIVE";

local selectedSection = mainSection;
local menuShown = false;

-- The name is not shown anywhere, but CET remembers size and position of a window by it.
-- It is not the one of the old menu, because what was remembered for the old menu does not fit this one.
local windowName = "Menu mod##v2";

---The feature the description panel tells about: the last one the cursor has stopped on
---@type Feature?
local describedFeature = nil;

---How many lines of text the description panel has room for under its title. A longer description is scrolled.
local descriptionLineCount = 5;

---How long the cursor stays in one place over a feature before the description panel tells about it, in seconds.
---The panel is below the features: on its way there (to scroll a long description) the cursor crosses other
---features, and those are not to take the panel over.
local hoverStillTime = 0.12;

---Where the cursor is counted to be staying
local hover = {
    ---The feature the cursor is over
    ---@type Feature?
    feature = nil,
    ---Where the cursor was when it got onto the feature, or when it moved away from where it was staying
    x = 0,
    y = 0,
    ---When that was, by the clock of Lua
    since = 0
};

---What the description panel told about on the last frame: a feature, or the section while there is none.
---The panel is scrolled back to its top when it changes.
---@type Feature|string|nil
local shownDescription = nil;

---Where the window goes on the next frame. It is set while the window is being dragged by its header.
---@type number?
local nextWindowX = nil;
---@type number?
local nextWindowY = nil;

---What is typed into the search field of the active section
local searchQuery = "";

---The longest text the search field takes, in bytes
local searchQueryLength = 64;

---Should the search field take the keyboard on the next frame?
local isSearchFocusNeeded = false;

---Features the active section lists while nothing is searched for: the ones which are turned on,
---and the ones which were turned off while the list is on the screen. The latter stay for the mistake to be undone.
---@type table<Feature, boolean>
local listedFeatures = {};

---Names of the icons, the way they are called in the icon font which comes with CET
---@type table<string, string>
local sectionIcons = {
    MAIN = "Home",
    ACTIVE = "LightningBolt",
    PLAYER = "Account",
    WEAPONS = "Pistol",
    AIMBOT = "Crosshairs",
    VEHICLES = "Car",
    VISUALS = "Eye",
    ECONOMY = "Cash",
    PROGRESS = "TrendingUp",
    WORLD = "Earth",
    TELEPORT = "MapMarker",
    SANDBOX = "ToyBrick"
};

---Menu is shown together with CET overlay. The game gets no input while it is there.
---@param shown boolean
function SetMenuShown(shown)
    menuShown = shown;

    if not shown then
        listedFeatures = {};
    end
end

---@return boolean
function IsMenuShown()
    return menuShown;
end

---@param section string
---@return string? icon Nothing when the section has no icon or CET has no icons
local function GetSectionIcon(section)
    local name = sectionIcons[section];

    if name == nil or type(IconGlyphs) ~= "table" then
        return nil;
    end

    return IconGlyphs[name];
end

---@type table<Feature, string[]>
local paragraphsOfFeatures = setmetatable({}, { __mode = "k" });

---Descriptions are written as lines of a fixed width. This puts the lines back into paragraphs,
---so the text can be wrapped to the width the panel has. An empty line starts a new paragraph.
---@param feature Feature
---@return string[] paragraphs
local function GetParagraphs(feature)
    local paragraphs = paragraphsOfFeatures[feature];

    if paragraphs ~= nil then
        return paragraphs;
    end

    paragraphs = {};

    local isParagraphOpen = false;

    for _, line in ipairs(feature.description) do
        if line == "" then
            isParagraphOpen = false;
        elseif isParagraphOpen then
            paragraphs[#paragraphs] = paragraphs[#paragraphs] .. " " .. line;
        else
            table.insert(paragraphs, line);
            isParagraphOpen = true;
        end
    end

    paragraphsOfFeatures[feature] = paragraphs;

    return paragraphs;
end

---@type table<string, string>
local hintsOfSections = {};

---@param section string
---@return string hint Text of the description panel while no feature was pointed at yet
local function GetSectionHint(section)
    local hint = hintsOfSections[section];

    if hint ~= nil then
        return hint;
    end

    if section == activeSection then
        hint = "Everything which is turned on is listed here. Type a word into the search field to find any feature of the mod.";
    else
        hint = "Point at a feature to see what it does.";

        if #SplitFeatures(Sections[section]) > 0 then
            hint = hint .. " Every switch can be bound to a key: see 'Bindings' in CET.";
        end
    end

    hintsOfSections[section] = hint;

    return hint;
end

---Returns the height of the description panel. It is the same for every section and every feature:
---the panel does not jump, and a description which does not fit is scrolled.
---@return number height
local function GetDescriptionHeight()
    -- Padding, the title, the lines of the text and a bit of spare room, for the text not to end right at the border
    return Theme.padding * 2 + Theme.fontSize + Theme.spacing + Theme.fontSize * descriptionLineCount + ThemeSize(0.4);
end

local navigationWidths = {
    ---@type number?
    width = nil,
    fontSize = 0
};

---@return number width Width of the navigation bar: the one its longest item needs
local function GetNavigationWidth()
    if navigationWidths.width ~= nil and navigationWidths.fontSize == Theme.fontSize then
        return navigationWidths.width;
    end

    local width = math.max(GetNavigationItemWidth(mainSection, GetSectionIcon(mainSection) ~= nil),
                           GetNavigationItemWidth(activeSection, GetSectionIcon(activeSection) ~= nil));

    for _, section in ipairs(SectionKeys) do
        width = math.max(width, GetNavigationItemWidth(section, GetSectionIcon(section) ~= nil));
    end

    navigationWidths.width = width;
    navigationWidths.fontSize = Theme.fontSize;

    return width;
end

---@param playerIsInGame boolean
---@return string status Text for the right side of the header
local function GetStatusText(playerIsInGame)
    if not playerIsInGame then
        return "NO SAVE LOADED";
    end

    local enabledCount = 0;

    for _, feature in ipairs(Features) do
        if feature.needsEnabling and feature.enabled then
            enabledCount = enabledCount + 1;
        end
    end

    return enabledCount .. " ACTIVE";
end

---Draws the header: a yellow strip with the name of the mod. The window has no title bar, it is dragged by the header instead.
---@param width number
---@param playerIsInGame boolean
---@return number height
local function DrawHeader(width, playerIsInGame)
    local height = ThemeSize(2);
    local cut = ThemeSize(0.8);
    local padding = ThemeSize(0.8);
    local x, y = ImGui.GetCursorScreenPos();
    local drawList = ImGui.GetWindowDrawList();
    local stripColor = ThemeU32(Theme.accent);
    local textColor = ThemeU32(Theme.textOnAccent);
    local textY = y + math.floor((height - Theme.fontSize) / 2);
    local status = GetStatusText(playerIsInGame);
    local statusWidth = ImGui.CalcTextSize(status);

    -- The strip has its bottom right corner cut off
    ImGui.ImDrawListAddRectFilled(drawList, x, y, x + width - cut, y + height, stripColor);
    ImGui.ImDrawListAddQuadFilled(drawList, x + width - cut, y, x + width, y, x + width, y + height - cut, x + width - cut, y + height, stripColor);

    ImGui.ImDrawListAddText(drawList, x + padding, textY, textColor, "MENU MOD 2.1");
    ImGui.ImDrawListAddText(drawList, x + width - cut - padding - statusWidth, textY, textColor, status);

    DrawHitArea("header", width, height);

    if ImGui.IsItemActive() then
        local deltaX, deltaY = ImGui.GetMouseDragDelta(0, 0);

        if deltaX ~= 0 or deltaY ~= 0 then
            local windowX, windowY = ImGui.GetWindowPos();

            nextWindowX = windowX + deltaX;
            nextWindowY = windowY + deltaY;

            ImGui.ResetMouseDragDelta(0);
        end
    end

    return height;
end

---@param section string Section the item is for
---@param shownSection string Section which is on the screen
---@param width number
local function DrawSectionItem(section, shownSection, width)
    if DrawNavigationItem(section, GetSectionIcon(section), section == shownSection, width) and section ~= selectedSection then
        selectedSection = section;
        describedFeature = nil;

        -- The section is there to find things in, so whatever is typed next goes to its search field
        isSearchFocusNeeded = section == activeSection;
    end
end

---Draws the navigation bar: the list of sections
---@param width number
---@param height number
---@param shownSection string Section which is on the screen
---@param playerIsInGame boolean
local function DrawNavigation(width, height, shownSection, playerIsInGame)
    -- No padding on the sides: items take the whole width of the bar
    ImGui.PushStyleVar(ImGuiStyleVar.WindowPadding, 0, ThemeSize(0.3));
    local isVisible = ImGui.BeginChild("navigation", width, height, true);
    ImGui.PopStyleVar();

    if isVisible then
        local itemWidth = ImGui.GetContentRegionAvail();

        DrawSectionItem(mainSection, shownSection, itemWidth);

        -- Features need the player, so the rest of the sections is only there when a save is loaded
        if playerIsInGame then
            DrawSectionItem(activeSection, shownSection, itemWidth);

            -- The two above are about the mod as a whole, the ones below are where the features are
            DrawNavigationSeparator(itemWidth);

            for _, section in ipairs(SectionKeys) do
                DrawSectionItem(section, shownSection, itemWidth);
            end
        end
    end

    ImGui.EndChild();
end

---Space between the blocks
local function DrawGap()
    ImGui.Dummy(0, ThemeSize(0.4));
end

---Draws a block: a strip with the title, then the contents in a thin frame
---@param title string
---@param width number
---@param drawContents function
---@param ... any Arguments of the function
---@return boolean hovered Is the cursor over the block?
local function DrawBlock(title, width, drawContents, ...)
    local minX, minY = ImGui.GetCursorScreenPos();

    DrawBlockHeader(title, width);

    ImGui.Indent(Theme.padding);
    ImGui.PushTextWrapPos(ImGui.GetCursorPosX() + width - Theme.padding * 2);

    drawContents(...);

    ImGui.PopTextWrapPos();
    ImGui.Unindent(Theme.padding);

    local _, maxY = ImGui.GetCursorScreenPos();

    DrawFrame(minX, minY, minX + width, maxY);

    return ImGui.IsMouseHoveringRect(minX, minY, minX + width, maxY);
end

local function DrawAboutBlock()
    ImGui.TextWrapped("Thank you for using the mod.");
    ImGui.TextWrapped("Every switch and some of the buttons can be bound to a key: see 'Bindings' in CET.");
    DrawWrappedText(Theme.textDim,
                    "Credits: zeroinvoidptr (me), psiberx, CP2077 modding community on discord.");
end

---@param width number Width of the block
local function DrawSettingsBlock(width)
    local isStatusShown = IsFeatureStatusShown();

    -- The row of the switch has a padding of its own, so it goes from one side of the block to another
    ImGui.Unindent(Theme.padding);

    if DrawToggleRow("showFeatureStatus", "Show what is turned on over the game", isStatusShown, width) then
        SetFeatureStatusShown(not isStatusShown);
    end

    local isDebugLogOn = IsDebugLogOn();

    if DrawToggleRow("debugLog", "Debug log", isDebugLogOn, width) then
        SetDebugLogOn(not isDebugLogOn);
    end

    ImGui.Indent(Theme.padding);
end

---@param playerIsInGame boolean
local function DrawMainSection(playerIsInGame)
    local width = ImGui.GetContentRegionAvail();

    if not playerIsInGame then
        DrawWrappedText(Theme.warning, "Load a save to get to the features.");
        DrawGap();
    end

    DrawBlock("ABOUT", width, DrawAboutBlock);
    DrawGap();
    DrawBlock("SETTINGS", width, DrawSettingsBlock, width);
end

---Draws a feature which can be turned on and off: a row with a switch, then controls of the feature itself (if it has any)
---@param feature Feature
---@param width number
---@return boolean hovered Is the cursor over the feature?
local function DrawToggleFeature(feature, width)
    local minX, minY = ImGui.GetCursorScreenPos();

    ImGui.PushID(feature.name);

    if DrawToggleRow("toggle", feature.name, feature.enabled, width) then
        SetFeatureEnabled(feature, not feature.enabled);
    end

    ImGui.Indent(Theme.padding);
    DrawFeature(feature);
    ImGui.Unindent(Theme.padding);

    local _, maxY = ImGui.GetCursorScreenPos();
    local hovered = ImGui.IsMouseHoveringRect(minX, minY, minX + width, maxY);

    ImGui.PopID();

    return hovered;
end

---Draws a feature which has nothing to turn on: a block with its controls
---@param feature Feature
---@param width number
---@return boolean hovered Is the cursor over the feature?
local function DrawBlockFeature(feature, width)
    ImGui.PushID(feature.name);
    local hovered = DrawBlock(string.upper(feature.name), width, DrawFeature, feature);
    ImGui.PopID();

    return hovered;
end

---@class FeatureGroup
---@field title string? Title of the group. There is none for the features which are in no group.
---@field simpleFeatures Feature[] Features with a switch
---@field complexFeatures Feature[] Features which only have controls of their own

---@type table<string, FeatureGroup[]>
local groupsOfSections = {};

---Returns features of the section, put into the groups they belong to.
---Groups go in the order their first features were registered in.
---@param section string
---@return FeatureGroup[] groups
local function GetGroups(section)
    local groups = groupsOfSections[section];

    if groups ~= nil then
        return groups;
    end

    ---@type string[]
    local names = {};
    ---@type table<string, Feature[]>
    local featuresOfGroups = {};

    for _, feature in ipairs(Sections[section]) do
        local name = feature.group or "";

        if featuresOfGroups[name] == nil then
            featuresOfGroups[name] = {};
            table.insert(names, name);
        end

        table.insert(featuresOfGroups[name], feature);
    end

    groups = {};

    for _, name in ipairs(names) do
        local simpleFeatures, complexFeatures = SplitFeatures(featuresOfGroups[name]);
        local title = nil;

        if name ~= "" then
            title = string.upper(name);
        end

        table.insert(groups, { title = title, simpleFeatures = simpleFeatures, complexFeatures = complexFeatures });
    end

    groupsOfSections[section] = groups;

    return groups;
end

---Draws the features, group by group. In a group the ones with a switch go first, then blocks of the rest.
---@param groups FeatureGroup[]
---@return Feature? hoveredFeature Feature which is under the cursor
local function DrawGroups(groups)
    local width = ImGui.GetContentRegionAvail();
    local isWindowHovered = ImGui.IsWindowHovered();
    local hoveredFeature = nil;

    -- Sliders and inputs take the width which is left after their labels.
    -- The longest label is the one of a number which is being changed: "Attribute points (now 123)"
    ImGui.PushItemWidth(-ThemeSize(14));

    for index, group in ipairs(groups) do
        local isGroupEmpty = true;

        if index > 1 then
            DrawGap();
        end

        if group.title ~= nil then
            DrawGroupHeader(group.title, width);
        end

        for _, feature in ipairs(group.simpleFeatures) do
            if DrawToggleFeature(feature, width) and isWindowHovered then
                hoveredFeature = feature;
            end

            isGroupEmpty = false;
        end

        for _, feature in ipairs(group.complexFeatures) do
            if not isGroupEmpty then
                DrawGap();
            end

            if DrawBlockFeature(feature, width) and isWindowHovered then
                hoveredFeature = feature;
            end

            isGroupEmpty = false;
        end
    end

    ImGui.PopItemWidth();

    return hoveredFeature;
end

---@type table<Feature, string>
local searchTextsOfFeatures = setmetatable({}, { __mode = "k" });

---@param feature Feature
---@param section string Section the feature is in
---@return string text Everything the feature can be found by, in lower case
local function GetSearchText(feature, section)
    local text = searchTextsOfFeatures[feature];

    if text == nil then
        text = table.concat({ feature.name, section, feature.group or "", table.concat(feature.description, " ") }, " ");

        -- Words which are written together are there on their own as well: "NoClip" is found by "clip"
        text = string.lower(text .. " " .. string.gsub(text, "(%l)(%u)", "%1 %2"));
        searchTextsOfFeatures[feature] = text;
    end

    return text;
end

---@param text string
---@param start string
---@return boolean hasWord Does any word of the text start with this?
local function HasWordStartingWith(text, start)
    local from = 1;

    while true do
        local position = string.find(text, start, from, true);

        if position == nil then
            return false;
        end

        -- What is found in the middle of a word does not count: "light" is not there in "highlighted"
        if position == 1 or string.find(string.sub(text, position - 1, position - 1), "%w") == nil then
            return true;
        end

        from = position + 1;
    end
end

---@param query string
---@return string[] words Words of the query, in lower case
local function GetWords(query)
    local words = {};

    for word in string.gmatch(string.lower(query), "%S+") do
        table.insert(words, word);
    end

    return words;
end

---@param feature Feature
---@param section string Section the feature is in
---@param words string[] Words which are searched for
---@return boolean isFound Does every word start a word of the name of the feature, its description, its group or its section?
local function IsFound(feature, section, words)
    local text = GetSearchText(feature, section);

    for _, word in ipairs(words) do
        if not HasWordStartingWith(text, word) then
            return false;
        end
    end

    return true;
end

---Picks features out of all the sections. Every section which has such features becomes a group.
---@param isPicked fun(feature: Feature, section: string): boolean
---@return FeatureGroup[] groups
local function PickFeatures(isPicked)
    local groups = {};

    for _, section in ipairs(SectionKeys) do
        local features = {};

        for _, feature in ipairs(Sections[section]) do
            if isPicked(feature, section) then
                table.insert(features, feature);
            end
        end

        if #features > 0 then
            local simpleFeatures, complexFeatures = SplitFeatures(features);

            table.insert(groups, { title = section, simpleFeatures = simpleFeatures, complexFeatures = complexFeatures });
        end
    end

    return groups;
end

---Draws the search field of the active section, with a button which empties it
---@param width number
local function DrawSearchField(width)
    local clearLabel = "Clear";
    local clearWidth = ImGui.CalcTextSize(clearLabel) + ThemeSize(0.45) * 2;

    if isSearchFocusNeeded then
        ImGui.SetKeyboardFocusHere();
        isSearchFocusNeeded = false;
    end

    -- The button goes after the field, one item spacing away from it
    ImGui.SetNextItemWidth(math.max(width - clearWidth - ThemeSize(0.45), 1));

    local text, changed = ImGui.InputTextWithHint("##search", "Search all features", searchQuery, searchQueryLength);

    if changed then
        searchQuery = text;
    end

    ImGui.SameLine();

    if ImGui.Button(clearLabel) then
        searchQuery = "";
        isSearchFocusNeeded = true;
    end
end

---Draws the active section: the search field, then either the features which were found or the ones which are turned on
---@return Feature? hoveredFeature Feature which is under the cursor
local function DrawActiveSection()
    local width = ImGui.GetContentRegionAvail();

    DrawSearchField(width);
    DrawGap();

    local words = GetWords(searchQuery);
    local groups;

    if #words > 0 then
        groups = PickFeatures(function (feature, section)
            return IsFound(feature, section, words);
        end);

        if #groups == 0 then
            DrawWrappedText(Theme.textDim, "No feature has all of these words in its name or its description.");
        end
    else
        for _, feature in ipairs(Features) do
            if feature.needsEnabling and feature.enabled then
                listedFeatures[feature] = true;
            end
        end

        groups = PickFeatures(function (feature)
            return listedFeatures[feature] == true;
        end);

        if #groups == 0 then
            DrawWrappedText(Theme.textDim, "Nothing is turned on.");
        end
    end

    return DrawGroups(groups);
end

---Picks the feature the description panel tells about, by the one which is under the cursor: it is the one
---the cursor has stopped on. The ones the cursor only goes across are left out, see 'hoverStillTime'.
---@param hoveredFeature Feature? Feature which is under the cursor
local function DescribeHovered(hoveredFeature)
    local x, y = ImGui.GetMousePos();
    local now = os.clock();
    local stillDistance = ThemeSize(0.5);
    local isMoved = math.abs(x - hover.x) > stillDistance or math.abs(y - hover.y) > stillDistance;

    -- The cursor is on another feature, or it is away from where it was staying: the time is counted anew
    if hoveredFeature ~= hover.feature or isMoved then
        hover.feature, hover.x, hover.y, hover.since = hoveredFeature, x, y, now;
    end

    if hoveredFeature == nil or hoveredFeature == describedFeature then
        return;
    end

    -- While nothing is told about, there is nothing to keep in the panel
    if describedFeature == nil or now - hover.since >= hoverStillTime then
        describedFeature = hoveredFeature;
    end
end

---Draws the panel with what is in the section
---@param section string
---@param width number
---@param height number
---@param playerIsInGame boolean
local function DrawContent(section, width, height, playerIsInGame)
    local hoveredFeature = nil;

    -- Every section is a window of its own, so each of them is scrolled on its own
    if ImGui.BeginChild("content_" .. section, width, height, true) then
        if section == mainSection then
            DrawMainSection(playerIsInGame);
        elseif section == activeSection then
            hoveredFeature = DrawActiveSection();
        else
            hoveredFeature = DrawGroups(GetGroups(section));
        end
    end

    ImGui.EndChild();

    DescribeHovered(hoveredFeature);
end

---Draws the panel which tells what the feature does. A text which does not fit is scrolled: with the wheel
---while the cursor is over the panel, or with the bar at its right.
---@param section string
---@param width number
---@param height number
local function DrawDescription(section, width, height)
    if ImGui.BeginChild("description", width, height, true) then
        local described = describedFeature or section;

        -- Another text is read from its start
        if described ~= shownDescription then
            shownDescription = described;
            ImGui.SetScrollY(0);
        end

        if describedFeature ~= nil then
            DrawWrappedText(Theme.accent, string.upper(describedFeature.name));

            for _, paragraph in ipairs(GetParagraphs(describedFeature)) do
                ImGui.TextWrapped(paragraph);
            end
        else
            DrawWrappedText(Theme.accent, section);
            DrawWrappedText(Theme.textDim, GetSectionHint(section));
        end
    end

    ImGui.EndChild();
end

---Draws what is in the window: the header, then navigation on the left and the section on the right,
---then the description panel in the bottom. The window has no padding, so everything is placed by hand.
---@param playerIsInGame boolean
local function DrawWindowContents(playerIsInGame)
    local section = mainSection;

    if playerIsInGame and (selectedSection == activeSection or Sections[selectedSection] ~= nil) then
        section = selectedSection;
    end

    -- The list of what is turned on is put together anew every time the active section comes to the screen
    if section ~= activeSection and next(listedFeatures) ~= nil then
        listedFeatures = {};
    end

    local windowWidth, windowHeight = ImGui.GetWindowSize();
    local margin = Theme.padding;
    local headerHeight = DrawHeader(windowWidth, playerIsInGame);
    local top = headerHeight + margin;
    local width = math.max(windowWidth - margin * 2, 1);
    local height = math.max(windowHeight - top - margin, 1);
    local descriptionHeight = 0;

    -- Main section has nothing to describe
    if section ~= mainSection then
        descriptionHeight = math.min(GetDescriptionHeight(), math.floor(windowHeight * 0.4));
        height = math.max(height - descriptionHeight - margin, 1);
    end

    local navigationWidth = GetNavigationWidth();

    ImGui.SetCursorPos(margin, top);
    DrawNavigation(navigationWidth, height, section, playerIsInGame);

    ImGui.SetCursorPos(margin + navigationWidth + margin, top);
    DrawContent(section, math.max(width - navigationWidth - margin, 1), height, playerIsInGame);

    if descriptionHeight > 0 then
        ImGui.SetCursorPos(margin, top + height + margin);
        DrawDescription(section, width, descriptionHeight);
    end
end

---Draws the menu
---@param playerIsInGame boolean
function DrawMenu(playerIsInGame)
    local windowFlags = GetWindowFlags(ImGuiWindowFlags.NoTitleBar
                                     + ImGuiWindowFlags.NoCollapse
                                     + ImGuiWindowFlags.NoScrollbar
                                     + ImGuiWindowFlags.NoScrollWithMouse);

    -- The longest feature name and its switch still fit in a row when the window is this narrow
    local minWidth, minHeight = ThemeSize(34), ThemeSize(24);
    local screenWidth, screenHeight = GetDisplayResolution();

    ImGui.SetNextWindowSize(ThemeSize(44), ThemeSize(38), ImGuiCond.FirstUseEver);
    ImGui.SetNextWindowSizeConstraints(minWidth, minHeight, math.max(screenWidth, minWidth), math.max(screenHeight, minHeight));

    if nextWindowX ~= nil and nextWindowY ~= nil then
        ImGui.SetNextWindowPos(nextWindowX, nextWindowY, ImGuiCond.Always);

        nextWindowX = nil;
        nextWindowY = nil;
    end

    -- The header goes from one border of the window to another, that is why the window has no padding
    ImGui.PushStyleVar(ImGuiStyleVar.WindowPadding, 0, 0);
    ImGui.PushStyleColor(ImGuiCol.Border, Theme.accent[1], Theme.accent[2], Theme.accent[3], 0.5);

    local isVisible = ImGui.Begin(windowName, windowFlags);

    ImGui.PopStyleColor();
    ImGui.PopStyleVar();

    if isVisible then
        DrawWindowContents(playerIsInGame);
    end

    ImGui.End();
end
