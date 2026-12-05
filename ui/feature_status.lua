require 'features';
require 'settings';
require 'ui/theme';
require 'ui/widgets';

local shownSetting = "menu.showFeatureStatus";

---Is the list of what is turned on shown over the game? It is not, until it is asked for in the main section
---of the menu.
---@return boolean
function IsFeatureStatusShown()
    return GetSettingBool(shownSetting, false);
end

---@param shown boolean
function SetFeatureStatusShown(shown)
    SetSetting(shownSetting, shown);
end

---@return boolean
local function IsAnythingEnabled()
    for _, feature in ipairs(Features) do
        if feature.needsEnabling and feature.enabled then
            return true;
        end
    end

    return false;
end

---Draws the features of the section which are turned on, under the name of the section
---@param section string
---@param isFirst boolean Is there nothing above it in the list?
---@return boolean isDrawn Was anything of the section turned on?
local function DrawSection(section, isFirst)
    local isDrawn = false;

    for _, feature in ipairs(Sections[section]) do
        if feature.needsEnabling and feature.enabled then
            if not isDrawn then
                isDrawn = true;

                -- An empty line between the sections
                if not isFirst then
                    ImGui.NewLine();
                end

                DrawColoredText(Theme.accent, section);

                ImGui.PushStyleColor(ImGuiCol.Separator, Theme.accent[1], Theme.accent[2], Theme.accent[3], 0.6);
                ImGui.Separator();
                ImGui.PopStyleColor();
            end

            local text = feature.name;
            local settings = feature:getSettingsDescription();

            if settings ~= nil then
                text = text .. " (" .. settings .. ")";
            end

            DrawColoredText(Theme.on, text);
        end
    end

    return isDrawn;
end

---Draws 'Features' window: the list of what is turned on, which is always on the screen.
---While the menu is closed, it is just text over the game. While the menu is open, the list can be moved and closed,
---so it gets a title bar with a cross in it, and a border which shows where the list is.
---@param playerIsInGame boolean
---@param isMenuShown boolean
function DrawFeatureStatus(playerIsInGame, isMenuShown)
    if not IsFeatureStatusShown() or not playerIsInGame then
        return;
    end

    -- With the menu open the list is there even when it is empty: this is when it is put to its place
    if not isMenuShown and not IsAnythingEnabled() then
        return;
    end

    local windowFlags = ImGuiWindowFlags.NoCollapse + ImGuiWindowFlags.AlwaysAutoResize;

    if isMenuShown then
        -- There is no border without the background, that is why the background is there, but it can't be seen
        ImGui.PushStyleColor(ImGuiCol.WindowBg, 0, 0, 0, 0);
        ImGui.PushStyleColor(ImGuiCol.Border, Theme.accent[1], Theme.accent[2], Theme.accent[3], 0.5);
    else
        windowFlags = windowFlags + ImGuiWindowFlags.NoTitleBar + ImGuiWindowFlags.NoBackground;

        -- Room of the title bar is kept empty, otherwise the list would jump every time the menu is opened or closed.
        -- It is done with the padding, not with an item: this way the window does not have to be measured again.
        ImGui.PushStyleVar(ImGuiStyleVar.WindowPadding, Theme.padding, Theme.padding + ImGui.GetFrameHeight());
    end

    -- 'true' gives the title bar its cross: 'isOpen' is false once it was pressed
    local isOpen, isVisible = ImGui.Begin("Features", true, GetWindowFlags(windowFlags));

    if isMenuShown then
        ImGui.PopStyleColor(2);
    else
        ImGui.PopStyleVar();
    end

    if isVisible then
        local isEmpty = true;

        for _, section in ipairs(SectionKeys) do
            if DrawSection(section, isEmpty) then
                isEmpty = false;
            end
        end

        if isEmpty then
            DrawColoredText(Theme.textDim, "Nothing is turned on.");
        end
    end

    ImGui.End();

    -- It is brought back with the switch in the main section of the menu
    if not isOpen then
        SetFeatureStatusShown(false);
    end
end
