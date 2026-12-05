require 'utils/log';

---Helpers which build widgets of the game's own interface (it is called 'ink') from Lua.
---Places and sizes are in the units of that interface: its screen is 3840 by 2160 of them at any resolution.
---A widget is put on a canvas by its top left corner, the way the windows of the mod are.

---The font of the game's menus
local fontFamily = "base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily";

---@alias InkColorValue number[] Red, green and blue. The game takes values above 1 too: those glow.

---Colours of the game's menus
InkColors = {
    ---@type InkColorValue
    red = { 1.1761, 0.3809, 0.3476 },
    ---@type InkColorValue
    blue = { 0.3686, 0.9647, 1.0 },
    ---@type InkColorValue
    yellow = { 1.1192, 0.8441, 0.2565 },
    ---@type InkColorValue Background of the panels
    dark = { 0.0549, 0.0549, 0.0902 },
    ---@type InkColorValue
    white = { 1.0, 1.0, 1.0 }
};

---Things the game would not do, told about already. A page of items makes the same calls again and again.
---@type table<string, boolean>
local reportedErrors = {};

---Does something a widget can live without. A failure is written to the log once and is not passed on.
---@param what string What is being done, for the log
---@param action function
---@param ... any Its arguments
---@return boolean succeeded
local function Optional(what, action, ...)
    local succeeded, err = pcall(action, ...);

    if not succeeded and not reportedErrors[what] then
        reportedErrors[what] = true;
        LogDebug("ink", "%s did not work: %s", what, tostring(err));
    end

    return succeeded;
end

---Gives something to tell a name of the game (a CName) by. A name is a number of 64 bits. The game keeps the text
---only of the names it has made itself: a name which was made here of a text ('SetName' of a widget) has none,
---so 'value' of what 'GetName' gives back is empty. The number is always there.
---@param name CName|string A name, or the text a name was made of
---@return string key The same one for the same name
function GetInkNameKey(name)
    if type(name) == "string" then
        name = CName.new(name);
    end

    return name.hash_hi .. ":" .. name.hash_lo;
end

---@param name CName?
---@return boolean isSet Is it a name at all? The name of nothing is the number zero.
function IsInkNameSet(name)
    return name ~= nil and (name.hash_lo ~= 0 or name.hash_hi ~= 0);
end

---@param color InkColorValue
---@return HDRColor
function NewInkColor(color)
    return HDRColor.new({ Red = color[1], Green = color[2], Blue = color[3], Alpha = 1.0 });
end

---Moves a widget which is on a canvas already: its top left corner goes to the given place
---@param widget inkWidget
---@param x number
---@param y number
---@param width number
---@param height number
function MoveInk(widget, x, y, width, height)
    widget:SetMargin(inkMargin.new({ left = x, top = y, right = 0.0, bottom = 0.0 }));
    widget:SetSize(width, height);
end

---Puts the widget on a canvas: its top left corner goes to the given place
---@param widget inkWidget
---@param parent inkCompoundWidget
---@param x number
---@param y number
---@param width number
---@param height number
local function Place(widget, parent, x, y, width, height)
    widget:SetAnchor(inkEAnchor.TopLeft);
    MoveInk(widget, x, y, width, height);
    widget:Reparent(parent, -1);
end

---Makes the widget cover its parent, the given number of units away from its edges
---@param widget inkWidget
---@param parent inkCompoundWidget
---@param insetX number? From the left and the right edges, 0 when it is not given
---@param insetY number? From the top and the bottom edges, 0 when it is not given
local function Cover(widget, parent, insetX, insetY)
    insetX = insetX or 0;
    insetY = insetY or 0;

    widget:SetAnchor(inkEAnchor.Fill);

    if insetX > 0 or insetY > 0 then
        widget:SetMargin(inkMargin.new({ left = insetX, top = insetY, right = insetX, bottom = insetY }));
    end

    widget:Reparent(parent, -1);
end

---Creates a canvas: a widget the other ones are put on
---@param name string
---@param parent inkCompoundWidget
---@param x number
---@param y number
---@param width number
---@param height number
---@return inkCanvas
function NewInkCanvas(name, parent, x, y, width, height)
    local canvas = inkCanvas.new();

    canvas:SetName(name);
    Place(canvas, parent, x, y, width, height);

    return canvas;
end

---Creates a rectangle of one colour which covers its parent
---@param name string
---@param parent inkCompoundWidget
---@param color InkColorValue
---@param opacity number
---@param inset number? How far from the edges of the parent it is, 0 when it is not given
---@return inkRectangle
function NewInkFill(name, parent, color, opacity, inset)
    local fill = inkRectangle.new();

    fill:SetName(name);
    fill:SetTintColor(NewInkColor(color));
    fill:SetOpacity(opacity);
    fill:SetInteractive(false);
    Cover(fill, parent, inset, inset);

    return fill;
end

---@class InkTextOptions
---@field text string? What it says at first
---@field size integer Font size
---@field color InkColorValue
---@field opacity number? 1 when it is not given
---@field horizontal string? 'Left' (when it is not given), 'Center' or 'Right'
---@field vertical string? 'Top', 'Center' (when it is not given) or 'Bottom'
---@field style string? Style of the font: 'Medium' (when it is not given), 'Semi-Bold', 'Regular'
---@field upperCase boolean? Should it be shown in capitals?
---@field padding number? Space between the text and the left and the right edges of its parent, 0 when it is not given
---@field wrapWidth number? How wide a line gets before the text goes to the next one. One line when it is not given.

---Makes a text look the way it is asked to and puts it on its parent: it takes the whole of the parent
---@param text inkText
---@param name string
---@param parent inkCompoundWidget
---@param options InkTextOptions
local function SetUpText(text, name, parent, options)
    text:SetName(name);
    text:SetFontFamily(fontFamily);
    text:SetFontStyle(options.style or "Medium");
    text:SetFontSize(options.size);
    text:SetLetterCase(options.upperCase and textLetterCase.UpperCase or textLetterCase.OriginalCase);
    text:SetTintColor(NewInkColor(options.color));
    text:SetOpacity(options.opacity or 1.0);
    text:SetHorizontalAlignment(textHorizontalAlignment[options.horizontal or "Left"]);
    text:SetVerticalAlignment(textVerticalAlignment[options.vertical or "Center"]);
    text:SetText(options.text or "");
    text:SetInteractive(false);
    Cover(text, parent, options.padding);

    if options.wrapWidth then
        Optional("wrapping of a text", function ()
            text:SetWrapping(true, options.wrapWidth);
        end);
    end

    -- A text which is too long ends with dots instead of going out of its place
    Optional("cutting of a long text", function ()
        text.textOverflowPolicy = textOverflowPolicy.DotsEnd;
    end);
end

---Creates a text which takes the whole of its parent: the parent is what gives it a place and a size
---@param name string
---@param parent inkCompoundWidget
---@param options InkTextOptions
---@return inkText
function NewInkText(name, parent, options)
    local text = inkText.new();

    SetUpText(text, name, parent, options);

    return text;
end

---Creates a line of text which is typed into: the widget the game has for it (the search of its mod browser is one).
---It takes the whole of its parent. Nothing is typed until it is given the keyboard with its 'RequestFocus',
---and 'RequestUnfocus' takes the keyboard away. What was typed is told by its 'GetText'.
---@param name string
---@param parent inkCompoundWidget
---@param options InkTextOptions
---@param maxLength integer How many characters can be typed
---@return inkTextInput
function NewInkTextInput(name, parent, options, maxLength)
    local input = inkTextInput.new();

    SetUpText(input, name, parent, options);
    input:SetMaxChars(maxLength);
    -- The game's own one is left to hear of the cursor
    input:SetInteractive(true);

    return input;
end

---Creates a text in a place of its own
---@param name string
---@param parent inkCompoundWidget
---@param x number
---@param y number
---@param width number
---@param height number
---@param options InkTextOptions
---@return inkText text
---@return inkCanvas box The canvas which holds the text: this is the one to hide or to move
function NewInkLabel(name, parent, x, y, width, height, options)
    local box = NewInkCanvas(name, parent, x, y, width, height);

    return NewInkText("text", box, options), box;
end

---Creates an image which is as big as the picture it shows. Its middle goes to the given place of the parent.
---It shows nothing until it is given a picture.
---@param name string
---@param parent inkCompoundWidget
---@param centerX number
---@param centerY number
---@return inkImage
function NewInkIcon(name, parent, centerX, centerY)
    local image = inkImage.new();

    image:SetName(name);
    image:SetAnchor(inkEAnchor.TopLeft);
    image:SetAnchorPoint(Vector2.new({ X = 0.5, Y = 0.5 }));
    image:SetMargin(inkMargin.new({ left = centerX, top = centerY, right = 0.0, bottom = 0.0 }));
    image:SetFitToContent(true);
    image:SetInteractive(false);
    image:Reparent(parent, -1);

    return image;
end

---Shows an icon in the image by pointing the image at the picture itself.
---The game has one more way, 'RequestSetImage' of the image: the game loads the picture and puts it there a moment
---later. The two are not to be used on the same image: the images which were asked that way first went on showing
---a wrong picture after they were pointed at another one (seen in the game on 2026-11-29).
---@param image inkImage
---@param icon string Name of a record of an icon: 'UIIcon.x'
---@return boolean found Does the game have such an icon?
function SetInkIcon(image, icon)
    local record = TweakDB:GetRecord(TweakDBID.new(icon));

    if not record then
        return false;
    end

    image:SetAtlasResource(record:AtlasResourcePath());
    image:SetTexturePart(record:AtlasPartName());

    return true;
end
