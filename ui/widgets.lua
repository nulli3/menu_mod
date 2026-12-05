require 'ui/theme';

---Controls of the menu which ImGui does not have. They are drawn by hand on top of an invisible button.

---@param height number Height of the area the text is put in the middle of
---@return number offset
local function CenterText(height)
    return math.floor((height - Theme.fontSize) / 2);
end

---@return number width Width of the bar which marks selected items and titles
local function GetMarkerWidth()
    return math.max(3, ThemeSize(0.2));
end

---Draws an invisible button. The next item goes right under it, with no gap in between.
---@param id string
---@param width number
---@param height number
---@return boolean pressed
function DrawHitArea(id, width, height)
    ImGui.PushStyleVar(ImGuiStyleVar.ItemSpacing, 0, 0);
    -- A button can't have no size: the window may be too small to leave any room for it
    local pressed = ImGui.InvisibleButton(id, math.max(width, 1), math.max(height, 1));
    ImGui.PopStyleVar();

    return pressed;
end

---Draws an on/off switch: cyan with the knob on the right when it is on, grey with the knob on the left when it is off
---@param drawList ImDrawList
---@param x number
---@param y number
---@param width number
---@param height number
---@param enabled boolean
local function DrawSwitch(drawList, x, y, width, height, enabled)
    local gap = math.max(2, ThemeSize(0.17));
    local knobSize = height - gap * 2;

    if enabled then
        ImGui.ImDrawListAddRectFilled(drawList, x, y, x + width, y + height, ThemeU32(Theme.on, 0.22));
        ImGui.ImDrawListAddRect(drawList, x, y, x + width, y + height, ThemeU32(Theme.on));
        ImGui.ImDrawListAddRectFilled(drawList, x + width - gap - knobSize, y + gap, x + width - gap, y + height - gap, ThemeU32(Theme.on));
    else
        ImGui.ImDrawListAddRectFilled(drawList, x, y, x + width, y + height, ThemeU32(Theme.raised));
        ImGui.ImDrawListAddRect(drawList, x, y, x + width, y + height, ThemeU32(Theme.textDim, 0.6));
        ImGui.ImDrawListAddRectFilled(drawList, x + gap, y + gap, x + gap + knobSize, y + height - gap, ThemeU32(Theme.textDim));
    end
end

---Draws a row with the label on the left and an on/off switch on the right. The whole row can be clicked.
---@param id string
---@param label string
---@param enabled boolean
---@param width number
---@return boolean pressed
function DrawToggleRow(id, label, enabled, width)
    local height = ThemeSize(1.75);
    local x, y = ImGui.GetCursorScreenPos();
    local pressed = DrawHitArea(id, width, height);
    local drawList = ImGui.GetWindowDrawList();

    if ImGui.IsItemHovered() then
        ImGui.ImDrawListAddRectFilled(drawList, x, y, x + width, y + height, ThemeU32(Theme.text, 0.06));
    end

    ImGui.ImDrawListAddText(drawList, x + Theme.padding, y + CenterText(height), ThemeU32(Theme.text), label);

    local switchWidth = ThemeSize(2.1);
    local switchHeight = ThemeSize(1);
    local switchX = x + width - Theme.padding - switchWidth;
    local switchY = y + math.floor((height - switchHeight) / 2);

    DrawSwitch(drawList, switchX, switchY, switchWidth, switchHeight, enabled);

    return pressed;
end

---@return number width Space an icon of the navigation bar takes, the gap after it included
local function GetNavigationIconWidth()
    return ThemeSize(1.6);
end

---@param label string
---@param hasIcon boolean
---@return number width Width a navigation item needs for its label to fit
function GetNavigationItemWidth(label, hasIcon)
    local width = ImGui.CalcTextSize(label) + ThemeSize(0.8) * 2;

    if hasIcon then
        width = width + GetNavigationIconWidth();
    end

    return math.floor(width + 0.5);
end

---Draws an item of the navigation bar. The selected one is yellow and has a bar on its left side.
---@param label string
---@param icon string? Icon glyph which is drawn in front of the label
---@param selected boolean
---@param width number
---@return boolean pressed
function DrawNavigationItem(label, icon, selected, width)
    local height = ThemeSize(2);
    local x, y = ImGui.GetCursorScreenPos();
    local pressed = DrawHitArea(label, width, height);
    local drawList = ImGui.GetWindowDrawList();
    local textColor = Theme.text;
    local iconColor = Theme.textDim;

    if selected then
        textColor = Theme.accent;
        iconColor = Theme.accent;

        ImGui.ImDrawListAddRectFilled(drawList, x, y, x + width, y + height, ThemeU32(Theme.accent, 0.12));
        ImGui.ImDrawListAddRectFilled(drawList, x, y, x + GetMarkerWidth(), y + height, ThemeU32(Theme.accent));
    elseif ImGui.IsItemHovered() then
        ImGui.ImDrawListAddRectFilled(drawList, x, y, x + width, y + height, ThemeU32(Theme.text, 0.06));
    end

    local textX = x + ThemeSize(0.8);
    local textY = y + CenterText(height);

    if icon then
        ImGui.ImDrawListAddText(drawList, textX, textY, ThemeU32(iconColor), icon);
        textX = textX + GetNavigationIconWidth();
    end

    ImGui.ImDrawListAddText(drawList, textX, textY, ThemeU32(textColor), label);

    return pressed;
end

---Draws a thin line between two parts of the navigation bar. It is as long as the labels of the items are wide.
---@param width number Width of the bar
function DrawNavigationSeparator(width)
    local height = ThemeSize(0.9);
    local inset = ThemeSize(0.8);
    local x, y = ImGui.GetCursorScreenPos();
    local lineY = y + math.floor(height / 2);

    ImGui.ImDrawListAddLine(ImGui.GetWindowDrawList(), x + inset, lineY, x + width - inset, lineY, ThemeU32(Theme.line));

    -- The next item goes right under it, the same as it does under an item of the bar
    ImGui.PushStyleVar(ImGuiStyleVar.ItemSpacing, 0, 0);
    ImGui.Dummy(width, height);
    ImGui.PopStyleVar();
end

---Draws a strip with a title: this is how a block of controls starts
---@param title string
---@param width number
function DrawBlockHeader(title, width)
    local height = ThemeSize(1.75);
    local x, y = ImGui.GetCursorScreenPos();
    local drawList = ImGui.GetWindowDrawList();

    ImGui.ImDrawListAddRectFilled(drawList, x, y, x + width, y + height, ThemeU32(Theme.raised));
    ImGui.ImDrawListAddRectFilled(drawList, x, y, x + GetMarkerWidth(), y + height, ThemeU32(Theme.accent));
    ImGui.ImDrawListAddText(drawList, x + Theme.padding, y + CenterText(height), ThemeU32(Theme.accent), title);

    ImGui.Dummy(width, height);
end

---Draws the title of a group of features, with a thin line from the title to the right side
---@param title string
---@param width number
function DrawGroupHeader(title, width)
    local height = ThemeSize(1.5);
    local x, y = ImGui.GetCursorScreenPos();
    local drawList = ImGui.GetWindowDrawList();
    local lineX = x + Theme.padding + ImGui.CalcTextSize(title) + ThemeSize(0.6);
    local lineY = y + math.floor(height / 2);

    ImGui.ImDrawListAddText(drawList, x + Theme.padding, y + CenterText(height), ThemeU32(Theme.textDim), title);

    if lineX < x + width then
        ImGui.ImDrawListAddLine(drawList, lineX, lineY, x + width, lineY, ThemeU32(Theme.line));
    end

    -- Features of the group go right under the title
    ImGui.PushStyleVar(ImGuiStyleVar.ItemSpacing, 0, 0);
    ImGui.Dummy(width, height);
    ImGui.PopStyleVar();
end

---Draws the title of a part of the controls of a feature, with a thin line from the title to the right side.
---The title starts where the controls do, and the line ends where the switch of the feature does.
---@param title string
function DrawControlsHeader(title)
    local width = math.max(ImGui.GetContentRegionAvail() - Theme.padding, 1);
    local height = ThemeSize(1.4);
    local x, y = ImGui.GetCursorScreenPos();
    local drawList = ImGui.GetWindowDrawList();
    local lineX = x + ImGui.CalcTextSize(title) + ThemeSize(0.6);
    local lineY = y + math.floor(height / 2);

    ImGui.ImDrawListAddText(drawList, x, y + CenterText(height), ThemeU32(Theme.textDim), title);

    if lineX < x + width then
        ImGui.ImDrawListAddLine(drawList, lineX, lineY, x + width, lineY, ThemeU32(Theme.line));
    end

    ImGui.Dummy(width, height);
end

---Draws a field for a whole number. The number can be typed in or changed with '-' and '+' buttons of the field.
---@param label string
---@param value integer
---@param min integer
---@param max integer
---@param step integer? What the buttons change the number by: 1 when it is not given
---@return integer value
function DrawNumberInput(label, value, min, max, step)
    step = step or 1;

    local newValue, changed = ImGui.InputInt(label, value, step, step * 10);

    if not changed then
        return value;
    end

    return math.max(min, math.min(max, newValue));
end

---Makes room for the next checkbox or radio button of a row of them: on the same line with the previous ones,
---or on the next line when it does not fit there.
---@param isFirst boolean Is it the first one of the row?
---@param label string
local function PlaceRowItem(isFirst, label)
    if isFirst then
        return;
    end

    ImGui.SameLine();

    -- A checkbox is the box, the gap after it (see ItemInnerSpacing of the theme) and the label.
    -- A radio button takes as much.
    if ImGui.GetContentRegionAvail() < ImGui.GetFrameHeight() + ThemeSize(0.35) + ImGui.CalcTextSize(label) then
        ImGui.NewLine();
    end
end

---Draws a checkbox of a row of them. The row goes on to the next line when there is no room for the checkbox.
---@param isFirst boolean Is it the first checkbox of the row?
---@param label string
---@param value boolean
---@return boolean value
---@return boolean isChanged
function DrawRowCheckbox(isFirst, label, value)
    PlaceRowItem(isFirst, label);

    return ImGui.Checkbox(label, value);
end

---Draws a radio button of a row of them: the row is for picking one thing out of a few.
---The row goes on to the next line when there is no room for the button.
---@param isFirst boolean Is it the first button of the row?
---@param label string
---@param isPicked boolean Is it the one which is picked now?
---@return boolean isPressed
function DrawRowRadioButton(isFirst, label, isPicked)
    PlaceRowItem(isFirst, label);

    return ImGui.RadioButton(label, isPicked);
end

---Draws a row of colour boxes to pick one of. The one which is picked has a frame around it.
---The row is as high as a checkbox or a slider is, so it can go on the same line with them.
---@param id string
---@param colors ThemeColor[]
---@param selected integer Index of the colour which is picked now
---@return integer? pressed Index of the box which was clicked, nothing when none was
function DrawColorChoice(id, colors, selected)
    local size = ImGui.GetFrameHeight();
    local gap = math.max(2, ThemeSize(0.2));
    local startX = ImGui.GetCursorPosX();
    local drawList = ImGui.GetWindowDrawList();
    local pressed = nil;

    for index, color in ipairs(colors) do
        if index > 1 then
            ImGui.SameLine(startX + (index - 1) * (size + gap));
        end

        local x, y = ImGui.GetCursorScreenPos();

        if ImGui.InvisibleButton(id .. index, size, size) then
            pressed = index;
        end

        ImGui.ImDrawListAddRectFilled(drawList, x + gap, y + gap, x + size - gap, y + size - gap, ThemeU32(color));

        if index == selected then
            ImGui.ImDrawListAddRect(drawList, x, y, x + size, y + size, ThemeU32(Theme.text));
        elseif ImGui.IsItemHovered() then
            ImGui.ImDrawListAddRect(drawList, x, y, x + size, y + size, ThemeU32(Theme.textDim));
        end
    end

    return pressed;
end

---Creates a function which tells if what calls it on every frame has just come to the screen:
---it says 'true' when it was not called for a while.
---@return fun(): boolean
function NewAppearanceCheck()
    ---@type number?
    local lastTime = nil;

    return function()
        local now = os.clock();
        local hasAppeared = lastTime == nil or (now - lastTime) > 0.5;

        lastTime = now;

        return hasAppeared;
    end
end

---Draws a thin frame, the same one the panels have
---@param minX number
---@param minY number
---@param maxX number
---@param maxY number
function DrawFrame(minX, minY, maxX, maxY)
    ImGui.ImDrawListAddRect(ImGui.GetWindowDrawList(), minX, minY, maxX, maxY, ThemeU32(Theme.line));
end

---Draws a line of text in the given colour
---@param color ThemeColor
---@param text string
function DrawColoredText(color, text)
    ImGui.TextColored(color[1], color[2], color[3], color[4], text);
end

---Draws text in the given colour, wrapped to the width it has
---@param color ThemeColor
---@param text string
function DrawWrappedText(color, text)
    ImGui.PushStyleColor(ImGuiCol.Text, color[1], color[2], color[3], color[4]);
    ImGui.TextWrapped(text);
    ImGui.PopStyleColor();
end
