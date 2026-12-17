require 'features';
require 'ui/theme';
require 'ui/widgets';
require 'utils/teleport';

local feature = NewFeature("teleportcoordinates", "Coordinates");

feature.description = {
    "Shows where you are and takes you to the coordinates you type in: X, Y, Z.",
    "'Copy' puts your coordinates on the clipboard, in the form the field takes.",
    "",
    "Suggested by asad_55119_72800, code snippet by TheAssMonke on Discord"
};

feature.needsEnabling = false;

local typedText = "";
local typedTextLength = 96;

---@param x number
---@param y number
---@param z number
---@return string
local function FormatCoordinates(x, y, z)
    return string.format("%.3f, %.3f, %.3f", x, y, z);
end

---Reads three numbers out of a text, whatever stands between them: "1, 2, 3", "1 2 3", "{x = 1, y = 2, z = 3}"
---@param text string
---@return number? x Nothing when the text does not have three numbers
---@return number? y
---@return number? z
local function ParseCoordinates(text)
    local numbers = {};

    for token in string.gmatch(text, "[-+]?%d*%.?%d+") do
        table.insert(numbers, tonumber(token));
    end

    if #numbers < 3 then
        return nil, nil, nil;
    end

    return numbers[1], numbers[2], numbers[3];
end

local function TeleportToTyped()
    local x, y, z = ParseCoordinates(typedText);

    if not x then
        ShowNotification(CreateNotification(feature.name, "Type three numbers: X, Y, Z."));
        return;
    end

    RequestTeleport(feature.name, function ()
        return { name = FormatCoordinates(x, y, z), x = x, y = y, z = z };
    end);
end

feature.onSessionStart = function ()
    ResetTeleport();
end

-- This feature keeps the teleport of the whole section going: see utils/teleport.lua
feature.onUpdate = function (_, deltaTime)
    UpdateTeleport(deltaTime);
end

feature.onDraw = function ()
    local x, y, z = GetPlayerPlace();

    if x then
        local coordinates = FormatCoordinates(x, y, z);

        ImGui.AlignTextToFramePadding();
        ImGui.Text("You are at");
        ImGui.SameLine();
        DrawColoredText(Theme.accent, coordinates);
        ImGui.SameLine();

        if ImGui.Button("Copy") then
            ImGui.SetClipboardText(coordinates);
        end
    end

    local text, isChanged = ImGui.InputTextWithHint("##coordinates", "X, Y, Z", typedText, typedTextLength);

    if isChanged then
        typedText = text;
    end

    ImGui.SameLine();

    if ImGui.Button("Teleport") then
        TeleportToTyped();
    end
end

RegisterFeature("Teleport", feature);
