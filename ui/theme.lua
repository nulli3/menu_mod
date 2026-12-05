---Look of everything the mod draws: colours, spacing and sizes.
---CET has one style for itself and all the mods, so the theme is put on right before the mod draws
---and taken off right after it is done: nothing else gets restyled.

---@alias ThemeColor number[] Red, green, blue and alpha, 0..1 each

Theme = {
    ---@type ThemeColor Background of the windows
    background = { 0.035, 0.040, 0.055, 0.97 },
    ---@type ThemeColor Background of the panels inside of the windows
    panel = { 0.063, 0.071, 0.094, 1 },
    ---@type ThemeColor Background of sliders, inputs and table headers
    raised = { 0.110, 0.125, 0.160, 1 },
    ---@type ThemeColor
    raisedHovered = { 0.150, 0.170, 0.215, 1 },
    ---@type ThemeColor
    raisedActive = { 0.190, 0.215, 0.270, 1 },
    ---@type ThemeColor Borders and separators
    line = { 0.165, 0.185, 0.230, 1 },
    ---@type ThemeColor
    text = { 0.905, 0.915, 0.930, 1 },
    ---@type ThemeColor Text which is less important
    textDim = { 0.520, 0.550, 0.600, 1 },
    ---@type ThemeColor Text on top of the accent colour
    textOnAccent = { 0.030, 0.030, 0.040, 1 },
    ---@type ThemeColor Yellow: headers, selection and everything which can be grabbed
    accent = { 0.988, 0.933, 0.039, 1 },
    ---@type ThemeColor Cyan: things which are turned on
    on = { 0.369, 0.965, 1.000, 1 },
    ---@type ThemeColor Red: things which are turned off and warnings
    warning = { 1.000, 0.380, 0.345, 1 },
    ---@type ThemeColor
    none = { 0, 0, 0, 0 },

    ---Font size of the current frame. Sizes of the theme are made of it, so the menu follows the font size set in CET.
    fontSize = 18,
    ---Space between the border of a window (or a panel) and what is inside of it
    padding = 11,
    ---Vertical space between two items which go one under another
    spacing = 6
};

local pushedColors = 0;
local pushedVars = 0;

---Errors which were reported already. Drawing happens on every frame, the log should not be flooded.
---@type table<string, boolean>
local reportedErrors = {};

---Adds what every window of the mod needs to the flags of the window: for now it is 'no docking'.
---A docked window is drawn only while its tab is selected, and the windows of the mod are drawn from the menu.
---Docked together with the menu, they hide the menu, which stops drawing them, which brings the menu back, and so on.
---The flag also takes a window out of the dock it is in already.
---@param flags integer ImGuiWindowFlags
---@return integer flags
function GetWindowFlags(flags)
    -- The flag is not there when CET is built without docking
    return flags + (ImGuiWindowFlags.NoDocking or 0);
end

---Returns a size which follows the font size
---@param factor number Size in font heights
---@return number pixels
function ThemeSize(factor)
    return math.floor(Theme.fontSize * factor + 0.5);
end

---Returns the colour in the format draw lists take
---@param color ThemeColor
---@param alpha number? Replaces alpha of the colour
---@return integer
function ThemeU32(color, alpha)
    return ImGui.GetColorU32(color[1], color[2], color[3], alpha or color[4]);
end

---@param index integer ImGuiCol
---@param color ThemeColor
---@param alpha number? Replaces alpha of the colour
local function PushColor(index, color, alpha)
    ImGui.PushStyleColor(index, color[1], color[2], color[3], alpha or color[4]);
    pushedColors = pushedColors + 1;
end

---@param index integer ImGuiStyleVar
---@param x number
---@param y number? Only for the variables which are pairs
local function PushVar(index, x, y)
    if y == nil then
        ImGui.PushStyleVar(index, x);
    else
        ImGui.PushStyleVar(index, x, y);
    end

    pushedVars = pushedVars + 1;
end

local function PushColors()
    PushColor(ImGuiCol.Text, Theme.text);
    PushColor(ImGuiCol.TextDisabled, Theme.textDim);
    PushColor(ImGuiCol.TextSelectedBg, Theme.accent, 0.35);

    PushColor(ImGuiCol.WindowBg, Theme.background);
    PushColor(ImGuiCol.ChildBg, Theme.panel);
    PushColor(ImGuiCol.PopupBg, Theme.panel);
    PushColor(ImGuiCol.Border, Theme.line);
    PushColor(ImGuiCol.BorderShadow, Theme.none);
    PushColor(ImGuiCol.Separator, Theme.line);
    PushColor(ImGuiCol.SeparatorHovered, Theme.accent, 0.6);
    PushColor(ImGuiCol.SeparatorActive, Theme.accent);

    PushColor(ImGuiCol.TitleBg, Theme.panel);
    PushColor(ImGuiCol.TitleBgActive, Theme.raised);
    PushColor(ImGuiCol.TitleBgCollapsed, Theme.panel);

    PushColor(ImGuiCol.FrameBg, Theme.raised);
    PushColor(ImGuiCol.FrameBgHovered, Theme.raisedHovered);
    PushColor(ImGuiCol.FrameBgActive, Theme.raisedActive);

    PushColor(ImGuiCol.Button, Theme.accent, 0.16);
    PushColor(ImGuiCol.ButtonHovered, Theme.accent, 0.32);
    PushColor(ImGuiCol.ButtonActive, Theme.accent, 0.50);

    PushColor(ImGuiCol.Header, Theme.accent, 0.16);
    PushColor(ImGuiCol.HeaderHovered, Theme.accent, 0.26);
    PushColor(ImGuiCol.HeaderActive, Theme.accent, 0.40);

    PushColor(ImGuiCol.CheckMark, Theme.on);
    PushColor(ImGuiCol.SliderGrab, Theme.accent);
    PushColor(ImGuiCol.SliderGrabActive, Theme.text);
    PushColor(ImGuiCol.PlotHistogram, Theme.accent);
    PushColor(ImGuiCol.PlotHistogramHovered, Theme.accent);

    PushColor(ImGuiCol.ScrollbarBg, Theme.none);
    PushColor(ImGuiCol.ScrollbarGrab, Theme.raisedActive);
    PushColor(ImGuiCol.ScrollbarGrabHovered, Theme.textDim);
    PushColor(ImGuiCol.ScrollbarGrabActive, Theme.accent);

    PushColor(ImGuiCol.ResizeGrip, Theme.accent, 0.25);
    PushColor(ImGuiCol.ResizeGripHovered, Theme.accent, 0.60);
    PushColor(ImGuiCol.ResizeGripActive, Theme.accent);

    PushColor(ImGuiCol.TableHeaderBg, Theme.raised);
    PushColor(ImGuiCol.TableBorderStrong, Theme.line);
    PushColor(ImGuiCol.TableBorderLight, Theme.line, 0.6);
    PushColor(ImGuiCol.TableRowBg, Theme.none);
    PushColor(ImGuiCol.TableRowBgAlt, Theme.text, 0.03);
end

local function PushVars()
    -- Square corners everywhere
    PushVar(ImGuiStyleVar.WindowRounding, 0);
    PushVar(ImGuiStyleVar.ChildRounding, 0);
    PushVar(ImGuiStyleVar.PopupRounding, 0);
    PushVar(ImGuiStyleVar.FrameRounding, 0);
    PushVar(ImGuiStyleVar.GrabRounding, 0);
    PushVar(ImGuiStyleVar.ScrollbarRounding, 0);
    PushVar(ImGuiStyleVar.TabRounding, 0);

    -- Thin borders
    PushVar(ImGuiStyleVar.WindowBorderSize, 1);
    PushVar(ImGuiStyleVar.ChildBorderSize, 1);
    PushVar(ImGuiStyleVar.PopupBorderSize, 1);
    PushVar(ImGuiStyleVar.FrameBorderSize, 1);

    PushVar(ImGuiStyleVar.WindowPadding, Theme.padding, Theme.padding);
    PushVar(ImGuiStyleVar.FramePadding, ThemeSize(0.45), ThemeSize(0.22));
    PushVar(ImGuiStyleVar.ItemSpacing, ThemeSize(0.45), Theme.spacing);
    PushVar(ImGuiStyleVar.ItemInnerSpacing, ThemeSize(0.35), ThemeSize(0.25));
    PushVar(ImGuiStyleVar.ScrollbarSize, ThemeSize(0.55));
    PushVar(ImGuiStyleVar.GrabMinSize, ThemeSize(0.6));
end

---Calls the function with the theme put on. Everything it draws, the windows it opens included, gets the look of the mod.
---The theme is taken off even when the function fails: otherwise it would stay on everything CET draws after the mod.
---@param draw function
---@param ... any Arguments of the function
function DrawThemed(draw, ...)
    Theme.fontSize = ImGui.GetFontSize();
    Theme.padding = ThemeSize(0.6);
    Theme.spacing = ThemeSize(0.35);

    PushColors();
    PushVars();

    local succeeded, err = pcall(draw, ...);

    ImGui.PopStyleVar(pushedVars);
    ImGui.PopStyleColor(pushedColors);

    pushedVars = 0;
    pushedColors = 0;

    if not succeeded then
        local message = "[MenuMod] Drawing failed: " .. tostring(err);

        if not reportedErrors[message] then
            reportedErrors[message] = true;

            print(message);
            spdlog.error(message);
        end
    end
end
