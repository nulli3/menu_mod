--- Notifications: cards which show up in the bottom right corner of the screen for a moment.
--- They are not windows. They are drawn right on top of everything, so they can't be dragged,
--- they take no clicks away from what is under them and nothing about them gets into the layout CET saves.

require 'ui/theme';

---@enum NotificationType Type of the toast
local NotificationType = {
    ["Notification"] = 1,
    ["Progress"] = 2
};

---@alias NotificationKind
---| "info" Something was done
---| "on" Something was turned on
---| "off" Something was turned off
---| "error" Something went wrong

NotificationSettings = {
    NotificationExpirationSeconds = 2,
    ---Errors stay for longer: there is more to read and it is more important
    ErrorExpirationSeconds = 6
};

---Seconds a notification takes to show up and to go away
local appearSeconds = 0.15;
local disappearSeconds = 0.3;

---Notifications which are on the screen, the oldest one goes first
---@type (NotificationToast | ProgressNotification)[]
local currentNotifications = {};

---@type number?
local lastDrawTime = nil;

---@class NotificationLayout What a notification looks like with the current font size
---@field fontSize number
---@field lines string[] Text, split into the lines which fit
---@field width number
---@field height number

---@class NotificationToast Toast notification
---@field type NotificationType Type of the toast - always NotificationType.Notification
---@field kind NotificationKind
---@field title string Title of the notification
---@field text string Text of the notification
---@field created number Creation time
---@field layout NotificationLayout?
---@field y number? Where the notification is on the screen at the moment
---@param title string
---@param text string
---@param kind NotificationKind? "info" when it is not given
---@return NotificationToast
function CreateNotification(title, text, kind)
    return {
        type = NotificationType.Notification,
        kind = kind or "info",
        title = title,
        text = text,
        created = os.clock()
    };
end

---@class ProgressNotification Progress notification
---@field type NotificationType Type of the toast - always NotificationType.Progress
---@field kind NotificationKind
---@field title string Title of the notification
---@field text string Text of the notification
---@field progress number Current progress (0.0 - 1.0). The notification goes away when it gets to 1.
---@field created number Creation time
---@field layout NotificationLayout?
---@field y number? Where the notification is on the screen at the moment
---@param title string
---@param text string
---@return ProgressNotification
function CreateProgressNotification(title, text)
    return {
        type = NotificationType.Progress,
        kind = "info",
        title = title,
        text = text,
        progress = 0,
        created = os.clock()
    };
end

---Shows toast to the user
---@param notification NotificationToast | ProgressNotification
function ShowNotification(notification)
    for index = #currentNotifications, 1, -1 do
        local shown = currentNotifications[index];

        if shown == notification then
            return;
        end

        -- A feature has one thing to say at a time: its new notification takes the place of the previous one.
        -- Otherwise a key which is pressed again and again would fill the screen with them.
        if shown.type == NotificationType.Notification and notification.type == NotificationType.Notification and shown.title == notification.title then
            table.remove(currentNotifications, index);
        end
    end

    table.insert(currentNotifications, notification);
end

---@param kind NotificationKind
---@return ThemeColor
local function GetKindColor(kind)
    if kind == "on" then
        return Theme.on;
    elseif kind == "off" or kind == "error" then
        return Theme.warning;
    end

    return Theme.accent;
end

---@param text string
---@return number width
local function GetTextWidth(text)
    local width = ImGui.CalcTextSize(text);

    return width;
end

---Splits the text into the lines which are not wider than the given width. A word which is wider than that gets a line of its own.
---@param text string
---@param maxWidth number
---@return string[] lines
local function WrapText(text, maxWidth)
    local lines = {};
    local line = "";

    for word in string.gmatch(text, "%S+") do
        if line == "" then
            line = word;
        elseif GetTextWidth(line .. " " .. word) <= maxWidth then
            line = line .. " " .. word;
        else
            table.insert(lines, line);
            line = word;
        end
    end

    if line ~= "" then
        table.insert(lines, line);
    end

    return lines;
end

---@return number width Width of the bar on the left side of a notification
local function GetMarkerWidth()
    return math.max(3, ThemeSize(0.2));
end

---@return number height Height of the strip in the bottom of a notification: time it has left, or the progress
local function GetBarHeight()
    return math.max(2, ThemeSize(0.15));
end

---@param notification NotificationToast | ProgressNotification
---@return NotificationLayout
local function GetLayout(notification)
    local layout = notification.layout;

    -- Text is measured once: it does not change, unlike the font size
    if layout ~= nil and layout.fontSize == Theme.fontSize then
        return layout;
    end

    local lines = WrapText(notification.text, ThemeSize(20));
    local textWidth = GetTextWidth(string.upper(notification.title));

    for _, line in ipairs(lines) do
        textWidth = math.max(textWidth, GetTextWidth(line));
    end

    layout = {
        fontSize = Theme.fontSize,
        lines = lines,
        width = math.max(ThemeSize(13), GetMarkerWidth() + Theme.padding * 2 + math.ceil(textWidth)),
        -- The title, then the lines of the text, then the strip
        height = Theme.padding * 2 + Theme.fontSize + #lines * (Theme.fontSize + ThemeSize(0.2)) + GetBarHeight()
    };

    notification.layout = layout;

    return layout;
end

---@param notification NotificationToast | ProgressNotification
---@param now number
---@return number lifetime Seconds the notification stays for. Progress notifications stay until they are done.
---@return number left Share of the lifetime which is left, 0..1. For progress notifications it is the progress itself.
local function GetLifetime(notification, now)
    if notification.type == NotificationType.Progress then
        return math.huge, math.max(0, math.min(1, notification.progress));
    end

    local lifetime = NotificationSettings.NotificationExpirationSeconds;

    if notification.kind == "error" then
        lifetime = NotificationSettings.ErrorExpirationSeconds;
    end

    return lifetime, math.max(0, 1 - (now - notification.created) / lifetime);
end

---@param notification NotificationToast | ProgressNotification
---@param now number
---@return boolean
local function IsExpired(notification, now)
    if notification.type == NotificationType.Progress then
        return notification.progress >= 1;
    end

    local lifetime = GetLifetime(notification, now);

    return now - notification.created >= lifetime;
end

---Draws a single toast
---@param drawList ImDrawList
---@param notification NotificationToast | ProgressNotification
---@param layout NotificationLayout
---@param right number Where the right side of the notification is
---@param now number
local function DrawToast(drawList, notification, layout, right, now)
    local age = now - notification.created;
    local lifetime, left = GetLifetime(notification, now);
    local appeared = math.min(1, age / appearSeconds);
    local alpha = math.max(0, math.min(appeared, (lifetime - age) / disappearSeconds));

    -- It slides in from the right while it shows up
    local x = right - layout.width + math.floor((1 - appeared) * ThemeSize(1.5));
    local y = math.floor(notification.y);
    local maxX = x + layout.width;
    local maxY = y + layout.height;
    local markerWidth = GetMarkerWidth();
    local color = GetKindColor(notification.kind);
    local textX = x + markerWidth + Theme.padding;
    local textY = y + Theme.padding;

    ImGui.ImDrawListAddRectFilled(drawList, x, y, maxX, maxY, ThemeU32(Theme.panel, 0.96 * alpha));
    ImGui.ImDrawListAddRect(drawList, x, y, maxX, maxY, ThemeU32(Theme.line, alpha));
    ImGui.ImDrawListAddRectFilled(drawList, x, y, x + markerWidth, maxY, ThemeU32(color, alpha));
    ImGui.ImDrawListAddText(drawList, textX, textY, ThemeU32(color, alpha), string.upper(notification.title));

    for _, line in ipairs(layout.lines) do
        textY = textY + Theme.fontSize + ThemeSize(0.2);
        ImGui.ImDrawListAddText(drawList, textX, textY, ThemeU32(Theme.text, alpha), line);
    end

    -- The strip gets shorter as the time goes by. For a progress notification it grows with the progress instead.
    local barWidth = math.floor((layout.width - markerWidth) * left);

    if barWidth > 0 then
        ImGui.ImDrawListAddRectFilled(drawList, x + markerWidth, maxY - GetBarHeight(), x + markerWidth + barWidth, maxY, ThemeU32(color, 0.55 * alpha));
    end
end

---Draws the notifications: the oldest one is in the corner, the newer ones are stacked on top of it
function OnToastDraw()
    local now = os.clock();
    local sinceLastDraw = math.min(now - (lastDrawTime or now), 0.1);

    lastDrawTime = now;

    for index = #currentNotifications, 1, -1 do
        if IsExpired(currentNotifications[index], now) then
            table.remove(currentNotifications, index);
        end
    end

    if #currentNotifications == 0 then
        return;
    end

    local screenWidth, screenHeight = GetDisplayResolution();
    local margin = ThemeSize(0.8);
    local gap = ThemeSize(0.4);
    local drawList = ImGui.GetForegroundDrawList();
    local bottom = screenHeight - margin;

    for _, notification in ipairs(currentNotifications) do
        local layout = GetLayout(notification);
        local targetY = bottom - layout.height;

        -- When a notification goes away, the ones above it do not jump to their new places, they move there
        if notification.y == nil then
            notification.y = targetY;
        else
            notification.y = notification.y + (targetY - notification.y) * math.min(1, sinceLastDraw * 14);
        end

        -- The ones which do not fit on the screen wait for their turn
        if notification.y >= 0 then
            DrawToast(drawList, notification, layout, screenWidth - margin, now);
        end

        bottom = targetY - gap;
    end
end
