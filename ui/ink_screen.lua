require 'notifications';
require 'ui/ink';
require 'utils/log';

---Screens of the mod which are made of the game's own interface ('ink') and not of the overlay of Cyber Engine
---Tweaks: the game shows such a screen with its own cursor while the overlay is closed, and it can show the icons
---of the game.
---A screen is shown in the vendor menu of the game. The menu is asked for with the id of the screen in place of a
---vendor, what the vendor screen is made of is hidden, and the screen puts its own widgets there. The game closes
---the menu on 'back' (Esc) by itself. The item shop (features/economy/itemshop.lua) was the first one made this way
---and has its own code for it: this is that code, for the screens which came after.

---Where a screen is. The screen of the game's interface is 3840 by 2160 units at any resolution, and the top of it
---is taken by the header of the vendor menu.
InkScreenLayout = { left = 180, top = 330, width = 3480, height = 1720 };

---How long the game has to show the menu after it was asked for, in seconds
local requestTimeout = 3;

---@class InkTarget Something on a screen which can be clicked
---@field kind string What it is: a screen tells its targets apart by this
---@field index integer Which one of its kind it is
---@field box inkCanvas
---@field fill inkRectangle? What shows that the cursor is over it, or that it is the picked one
---@field text inkText?
---@field isSelected boolean
---@field isHovered boolean
---@field isFlashing boolean?

---@class InkSearch The field of the search of a screen
---@field target InkTarget The field itself: a click on it gives it the keyboard
---@field frame inkRectangle
---@field input inkTextInput What is typed into
---@field hint inkText What the field says while it is empty
---@field clear InkTarget The button which empties it
---@field isFocused boolean Does it have the keyboard?
---@field clickedAt number When it was clicked for the last time
---@field typed string What was in it when it was looked at for the last time

---@class InkScreenView The widgets of a screen which is shown
---@field controller FullscreenVendorGameController The vendor screen of the game the widgets are on
---@field root inkCompoundWidget
---@field panel inkCanvas What the widgets of the screen are put on
---@field targets table<string, InkTarget> By the keys of the names of their widgets, see 'GetInkNameKey'
---@field search InkSearch?
---@field flashing InkTarget? What was clicked a moment ago
---@field flashUntil number?

---@class InkScreenOptions
---@field id string What the screen is called in the log
---@field name string What it is called in the notifications
---@field vendorId string What the vendor menu is asked for with: it tells the screen from a vendor and from the
---other screens
---@field title string What the header of the menu says
---@field onBuild fun(screen: InkScreen, panel: inkCanvas) Makes the widgets of the screen
---@field onClick fun(screen: InkScreen, target: InkTarget, evt: inkPointerEvent)
---@field onHover fun(screen: InkScreen, target: InkTarget, isHovered: boolean)?
---@field onWheel fun(screen: InkScreen, amount: number)? The wheel of the mouse was rolled: up when it is above zero
---@field onQuery fun(screen: InkScreen, query: string)? What is searched for has changed
---@field onBack fun(screen: InkScreen): boolean? 'back' (Esc) was pressed: tells if the screen has used it up, and
---stays open
---@field onClose fun(screen: InkScreen)? The screen is gone

---@class InkScreen: InkScreenOptions
---@field view InkScreenView? Nothing while the screen is not shown
---@field query string What is searched for
---@field isRequested boolean The game was asked for the vendor menu and has not shown it yet
---@field requestedAt number
---@field listener { proxy: any, target: any, release: any, hoverOver: any, hoverOut: any, relative: any }?
---@field heldBack { place: string, untilTime: number }? See 'HoldBack'
---@field reportedErrors table<string, boolean>

---@param screen InkScreen
---@param message string
local function Log(screen, message)
    LogDebug(screen.id, message);
end

---Writes an error to the log, once
---@param screen InkScreen
---@param message string
local function Report(screen, message)
    if screen.reportedErrors[message] then
        return;
    end

    screen.reportedErrors[message] = true;
    spdlog.error(string.format("[MenuMod] %s: %s", screen.id, message));
end

---Does something the screen can go on without. A failure is reported and is not passed on.
---@param screen InkScreen
---@param what string What is being done, for the log
---@param action function
---@param ... any Its arguments
---@return any result What the action has returned, nothing when it has failed
local function Try(screen, what, action, ...)
    local succeeded, result = pcall(action, ...);

    if succeeded then
        return result;
    end

    Report(screen, string.format("%s did not work: %s", what, tostring(result)));

    return nil;
end

---@param target InkTarget
function UpdateInkHighlight(target)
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
---@param target InkTarget
---@param isShown boolean
function SetInkShown(target, isShown)
    target.box:SetVisible(isShown);

    -- The game does not tell that the cursor has left a widget which is gone from under it
    if not isShown then
        target.isHovered = false;
    end
end

---Lights something up for a moment: a click on it was taken
---@param screen InkScreen
---@param target InkTarget
---@param seconds number
function FlashInkTarget(screen, target, seconds)
    local view = screen.view;

    if not view then
        return;
    end

    if view.flashing then
        view.flashing.isFlashing = false;
        UpdateInkHighlight(view.flashing);
    end

    target.isFlashing = true;
    UpdateInkHighlight(target);

    view.flashing = target;
    view.flashUntil = os.clock() + seconds;
end

---@param screen InkScreen
local function RefreshSearch(screen)
    local search = screen.view and screen.view.search;

    if not search then
        return;
    end

    local isEmpty = screen.query == "";

    search.frame:SetOpacity(search.isFocused and 0.9 or 0.3);
    search.hint:SetVisible(isEmpty and not search.isFocused);
    SetInkShown(search.clear, not isEmpty);
    UpdateInkHighlight(search.clear);
end

---Puts what is searched for into the field of the search
---@param screen InkScreen
local function ShowQuery(screen)
    local search = screen.view and screen.view.search;

    if not search then
        return;
    end

    Try(screen, "showing what is searched for", function ()
        search.input:SetText(screen.query);
        -- What the field has now is not something which was typed
        search.typed = search.input:GetText();
    end);
end

---@param screen InkScreen
---@param query string
local function ChangeQuery(screen, query)
    if query == screen.query then
        return;
    end

    screen.query = query;
    RefreshSearch(screen);

    if screen.onQuery then
        Try(screen, "searching", screen.onQuery, screen, query);
    end
end

---Makes the screen search for another text, as if it was typed
---@param screen InkScreen
---@param query string
function SetInkScreenQuery(screen, query)
    ChangeQuery(screen, query);
    ShowQuery(screen);
end

---Looks at what was typed into the field of the search: the game does the typing, the screen follows it
---@param screen InkScreen
---@param search InkSearch
local function ReadSearch(screen, search)
    local typed = search.input:GetText();

    if type(typed) ~= "string" or typed == search.typed then
        return;
    end

    search.typed = typed;
    ChangeQuery(screen, typed);
end

---Gives the keyboard to the search: what is typed goes into its field
---@param screen InkScreen
---@param search InkSearch
local function FocusSearch(screen, search)
    search.clickedAt = os.clock();

    if search.isFocused then
        return;
    end

    search.isFocused = Try(screen, "giving the keyboard to the search", function ()
        search.input:RequestFocus();
        return true;
    end) == true;

    RefreshSearch(screen);
end

---Takes the keyboard from the search
---@param screen InkScreen
---@param search InkSearch
local function UnfocusSearch(screen, search)
    if not search.isFocused then
        return;
    end

    search.isFocused = false;

    Try(screen, "taking the keyboard from the search", function ()
        search.input:RequestUnfocus();
    end);

    RefreshSearch(screen);
end

---@param screen InkScreen
---@return boolean isTyping Does the search of the screen have the keyboard?
function IsInkScreenTyping(screen)
    local search = screen.view and screen.view.search;

    return search ~= nil and search.isFocused;
end

---Finds what the event has happened to
---@param screen InkScreen
---@param evt inkPointerEvent
---@return InkTarget?
local function GetEventTarget(screen, evt)
    local view = screen.view;

    if not view then
        return nil;
    end

    local widget = evt:GetCurrentTarget();

    if not widget then
        return nil;
    end

    return view.targets[GetInkNameKey(widget:GetName())];
end

---@param screen InkScreen
---@param evt inkPointerEvent
local function OnRelease(screen, evt)
    if not evt:IsAction("click") then
        return;
    end

    local view = screen.view;
    local target = GetEventTarget(screen, evt);

    if not view or not target then
        return;
    end

    local search = view.search;

    if search then
        if target == search.target then
            FocusSearch(screen, search);
            return;
        end

        -- A click on anything else takes the keyboard from the search
        UnfocusSearch(screen, search);

        if target == search.clear then
            SetInkScreenQuery(screen, "");
            return;
        end
    end

    screen.onClick(screen, target, evt);
end

---@param screen InkScreen
---@param evt inkPointerEvent
---@param isHovered boolean
local function OnHover(screen, evt, isHovered)
    local target = GetEventTarget(screen, evt);

    if not target then
        return;
    end

    target.isHovered = isHovered;
    UpdateInkHighlight(target);

    if screen.onHover then
        screen.onHover(screen, target, isHovered);
    end
end

---The mouse was moved or its wheel was rolled while the menu is open
---@param screen InkScreen
---@param evt inkPointerEvent
local function OnRelative(screen, evt)
    if not screen.view or not screen.onWheel or not evt:IsAction("mouse_wheel") then
        return;
    end

    local amount = evt:GetAxisData();

    if type(amount) == "number" and amount ~= 0 then
        screen.onWheel(screen, amount);
    end
end

---The game closes the vendor menu on 'back' (Esc), and it is told to in two places: the vendor screen and the header
---of the menu both hear of the press. While the search has the keyboard, 'back' takes the keyboard from it and does
---not close the screen, and the screen may have a use of its own for it. So both places are kept from answering:
---the one which hears first does that, the other one is held back once.
---@param screen InkScreen
---@param place string 'screen' or 'header': which of the two has heard of 'back'
---@return boolean isHeld Should the game be kept from closing the menu?
local function HoldBack(screen, place)
    local view = screen.view;
    local now = os.clock();
    local isTaken = false;

    if view and view.search and view.search.isFocused then
        UnfocusSearch(screen, view.search);
        isTaken = true;
    elseif view and screen.onBack then
        isTaken = screen.onBack(screen) == true;
    end

    if isTaken then
        screen.heldBack = { place = place == "screen" and "header" or "screen", untilTime = now + 2 };

        return true;
    end

    local held = screen.heldBack;

    screen.heldBack = nil;

    return held ~= nil and held.place == place and now < held.untilTime;
end

---A key or a mouse button was let go of while the vendor menu is open: the header of the menu hears of every one
---of them, wherever the cursor is. The menu closes on 'back' and goes through its tabs on the keys of that.
---@param screen InkScreen
---@param evt inkPointerEvent
---@return boolean isHeld Should the game be kept from doing what it does about the key in a vendor menu?
local function OnMenuRelease(screen, evt)
    if evt:IsAction("back") then
        return HoldBack(screen, "header");
    end

    local search = screen.view and screen.view.search;

    if not search or not search.isFocused then
        return false;
    end

    -- A click outside of the field of the search takes the keyboard from it. The click which has given it the
    -- keyboard is told about here as well, after the field has heard of it.
    if evt:IsAction("click") and os.clock() - search.clickedAt > 0.25 then
        UnfocusSearch(screen, search);
    end

    -- What is typed into the search is not a key of the menu
    return true;
end

---Creates what the widgets of the screen tell about clicks to, once: an object of the game which calls into Lua
---@param screen InkScreen
---@return { proxy: any, target: any, release: any, hoverOver: any, hoverOut: any, relative: any }
local function GetListener(screen)
    if screen.listener then
        return screen.listener;
    end

    local arguments = { "handle:inkPointerEvent" };

    local proxy = NewProxy({
        OnRelease = {
            args = arguments,
            callback = function (evt) Try(screen, "handling a click", OnRelease, screen, evt) end
        },
        OnHoverOver = {
            args = arguments,
            callback = function (evt) Try(screen, "handling the cursor", OnHover, screen, evt, true) end
        },
        OnHoverOut = {
            args = arguments,
            callback = function (evt) Try(screen, "handling the cursor", OnHover, screen, evt, false) end
        },
        OnRelative = {
            args = arguments,
            callback = function (evt) Try(screen, "handling the wheel", OnRelative, screen, evt) end
        }
    });

    -- The proxy is kept: the object of the game lives as long as it does
    screen.listener = {
        proxy = proxy,
        target = proxy:Target(),
        release = proxy:Function("OnRelease"),
        hoverOver = proxy:Function("OnHoverOver"),
        hoverOut = proxy:Function("OnHoverOut"),
        relative = proxy:Function("OnRelative")
    };

    return screen.listener;
end

---Makes the widget tell the screen about the clicks on it and about the cursor over it
---@param screen InkScreen
---@param target InkTarget
function ListenToInkTarget(screen, target)
    local listener = GetListener(screen);
    local name = string.format("%s_%i", target.kind, target.index);

    target.box:SetName(name);
    target.box:SetInteractive(true);
    target.box:RegisterToCallback("OnRelease", listener.target, listener.release);
    target.box:RegisterToCallback("OnHoverOver", listener.target, listener.hoverOver);
    target.box:RegisterToCallback("OnHoverOut", listener.target, listener.hoverOut);

    screen.view.targets[GetInkNameKey(name)] = target;
end

---Creates a line of text which can be clicked
---@param screen InkScreen
---@param parent inkCompoundWidget
---@param kind string
---@param index integer
---@param x number
---@param y number
---@param width number
---@param height number
---@param textOptions InkTextOptions
---@return InkTarget
function NewInkRow(screen, parent, kind, index, x, y, width, height, textOptions)
    local box = NewInkCanvas(kind, parent, x, y, width, height);

    ---@type InkTarget
    local row = {
        kind = kind,
        index = index,
        box = box,
        fill = NewInkFill("fill", box, InkColors.red, 0),
        text = NewInkText("text", box, textOptions),
        isSelected = false,
        isHovered = false
    };

    ListenToInkTarget(screen, row);

    return row;
end

---Creates the field of the search of the screen: a frame with a line which is typed into, and a button which
---empties it. What is typed is told to 'onQuery' of the screen.
---@param screen InkScreen
---@param parent inkCompoundWidget
---@param x number
---@param y number
---@param width number
---@param height number
---@param maxLength integer How many characters can be typed
---@return InkSearch
function NewInkSearch(screen, parent, x, y, width, height, maxLength)
    local view = screen.view;
    local clearWidth = 64;
    local box = NewInkCanvas("search", parent, x, y, width, height);
    local frame = NewInkFill("frame", box, InkColors.blue, 0.3);

    NewInkFill("background", box, InkColors.dark, 0.95, 3);

    ---@type InkTarget
    local target = {
        kind = "search",
        index = 0,
        box = box,
        fill = NewInkFill("fill", box, InkColors.blue, 0, 3),
        isSelected = false,
        isHovered = false
    };

    -- The text ends where the button which empties the field starts
    local line = NewInkCanvas("line", box, 20, 0, width - 20 - clearWidth, height);

    ---@type InkSearch
    local search = {
        target = target,
        frame = frame,
        hint = NewInkText("hint", line, { text = "Search", size = 34, color = InkColors.white, opacity = 0.4 }),
        input = NewInkTextInput("input", line, { size = 34, color = InkColors.white }, maxLength),
        isFocused = false,
        clickedAt = 0,
        typed = ""
    };

    ListenToInkTarget(screen, target);

    -- The line hears of the cursor itself, as the one of the game does: a click on it is a click on the field,
    -- whether the game tells the field about it or not
    local listener = GetListener(screen);

    search.input:RegisterToCallback("OnRelease", listener.target, listener.release);
    view.targets[GetInkNameKey("input")] = target;

    -- The button is not put on the field: a click on it would be a click on the field as well
    search.clear = NewInkRow(screen, parent, "searchClear", 0, x + width - clearWidth, y + 4, clearWidth - 4,
                             height - 8, { text = "X", size = 34, color = InkColors.red, horizontal = "Center" });

    view.search = search;

    return search;
end

---Builds the screen inside of the vendor screen of the game
---@param screen InkScreen
---@param controller FullscreenVendorGameController
local function BuildView(screen, controller)
    local root = controller:GetRootCompoundWidget();
    local hiddenCount = root:GetNumChildren();

    -- What the vendor screen is made of stays where it is, out of sight: the screen takes itself apart when closed
    for index = 0, hiddenCount - 1 do
        root:GetWidgetByIndex(index):SetVisible(false);
    end

    -- The vendor screen shows itself with an animation which is not played here
    Try(screen, "showing the screen", function ()
        root:SetVisible(true);
        root:SetOpacity(1.0);
    end);

    local layout = InkScreenLayout;
    local panel = NewInkCanvas("menu_mod_" .. screen.id, root, layout.left, layout.top, layout.width, layout.height);

    -- The game is seen through the menu: the texts need something dark behind them
    NewInkFill("backdrop", panel, InkColors.dark, 0.7);

    screen.view = { controller = controller, root = root, panel = panel, targets = {} };
    screen.onBuild(screen, panel);

    -- What was searched for before the screen was closed is searched for still
    ShowQuery(screen);
    RefreshSearch(screen);

    if screen.onWheel then
        local listener = GetListener(screen);

        Try(screen, "listening to the wheel of the mouse", function ()
            controller:RegisterToGlobalInputCallback("OnPostOnRelative", listener.target, listener.relative);
        end);
    end

    Log(screen, string.format("the screen is open, %i widgets of the vendor screen were hidden.", hiddenCount));
end

---Tells if the vendor screen was opened for this screen, not for a vendor
---@param screen InkScreen
---@param userData IScriptable? What the vendor screen was opened with
---@return boolean
local function IsRequestOf(screen, userData)
    if userData == nil then
        return false;
    end

    local succeeded, vendorId = pcall(function () return userData.vendorData.data.vendorId end);

    if succeeded and type(vendorId) == "string" then
        return vendorId == screen.vendorId;
    end

    -- What it was opened with cannot be read: the screen which shows up right after this one was asked for is taken
    return screen.isRequested;
end

---Forgets the widgets of the screen: the vendor screen they were on is gone
---@param screen InkScreen
local function ForgetView(screen)
    local wasShown = screen.view ~= nil;

    screen.view = nil;
    screen.heldBack = nil;

    if wasShown and screen.onClose then
        Try(screen, "closing the screen", screen.onClose, screen);
    end
end

---@param options InkScreenOptions
---@return InkScreen
function NewInkScreen(options)
    ---@type InkScreen
    local screen = { query = "", isRequested = false, requestedAt = 0, reportedErrors = {} };

    for key, value in pairs(options) do
        screen[key] = value;
    end

    return screen;
end

---Makes the game tell the screen about its vendor menu. To be called once, when the mod starts ('onInit').
---@param screen InkScreen
function InstallInkScreen(screen)
    -- The vendor screen fills itself when it is told who the vendor is. For this screen it is filled by the mod.
    Override("FullscreenVendorGameController", "OnSetUserData", function (this, userData, wrappedMethod)
        if not IsRequestOf(screen, userData) then
            return wrappedMethod(userData);
        end

        screen.isRequested = false;

        local succeeded, problem = pcall(BuildView, screen, this);

        if not succeeded then
            -- With no widgets of the screen the game is left to close the menu on 'back'
            screen.view = nil;

            Report(screen, string.format("the screen could not be built: %s", tostring(problem)));
            ShowNotification(CreateNotification(screen.name, "Not shown, see menu_mod.log. Esc closes it.", "error"));
        end

        return false;
    end);

    -- What the vendor screen does about the keys of selling and comparing is of no use without a vendor
    Override("FullscreenVendorGameController", "OnHandleGlobalRelease", function (this, evt, wrappedMethod)
        if screen.view then
            return false;
        end

        return wrappedMethod(evt);
    end);

    -- 'back' (Esc) is the screen's before it closes the menu, see 'HoldBack'. The vendors of the game go through
    -- these as well: they are left to the game.
    Override("FullscreenVendorGameController", "OnBack", function (this, userData, wrappedMethod)
        if screen.view and Try(screen, "handling 'back' on the vendor screen", HoldBack, screen, "screen") then
            return false;
        end

        return wrappedMethod(userData);
    end);

    -- The menu is told about every key and about the cursor moving
    Override("VendorHubMenuGameController", "OnButtonRelease", function (this, evt, wrappedMethod)
        if screen.view and Try(screen, "handling a key in the vendor menu", OnMenuRelease, screen, evt) then
            return false;
        end

        return wrappedMethod(evt);
    end);

    Observe("FullscreenVendorGameController", "OnUninitialize", function ()
        if screen.view then
            ForgetView(screen);
            Log(screen, "the screen was closed.");
        end
    end);

    -- The header of the vendor menu has the name of the vendor in it
    ObserveAfter("VendorHubMenuGameController", "OnSetUserData", function (this)
        -- The menu may have shown the vendor screen already: then the screen is built by now
        if screen.isRequested or screen.view then
            Try(screen, "naming the menu", function ()
                inkTextRef.SetText(this.vendorShopLabel, screen.title);
            end);
        end
    end);
end

---@param screen InkScreen
---@return boolean isOpen Is the screen shown, or about to be?
function IsInkScreenOpen(screen)
    return screen.view ~= nil or screen.isRequested;
end

---Asks the game for its vendor menu, with the player in place of a vendor. The screen is built when the menu shows
---up. The game shows the menu while it is played, not over another menu.
---@param screen InkScreen
---@return boolean isAsked False when the screen is open already, or nobody plays
function OpenInkScreen(screen)
    local player = Game.GetPlayer();

    if not player then
        return false;
    end

    -- The widgets of a screen which is gone are gone as well
    if screen.view and not IsDefined(screen.view.root) then
        ForgetView(screen);
    end

    if IsInkScreenOpen(screen) then
        return false;
    end

    -- It takes a while when done for the first time, and is done here, not in the middle of the menu being built
    GetListener(screen);

    local panelData = VendorPanelData.new();
    -- A structure which belongs to an object is handed over as a copy: it is changed and put back
    local vendorData = panelData.data;

    vendorData.vendorId = screen.vendorId;
    vendorData.entityID = player:GetEntityID();
    vendorData.isActive = true;
    panelData.data = vendorData;

    screen.isRequested = true;
    screen.requestedAt = os.clock();

    Game.GetUISystem():RequestVendorMenu(panelData);
    Log(screen, "the game was asked for the vendor menu.");

    return true;
end

---Closes the screen the way 'back' does
---@param screen InkScreen
---@return boolean isAsked False when the screen is not shown, or the game would not close it
function CloseInkScreen(screen)
    local view = screen.view;

    if not view then
        return false;
    end

    return Try(screen, "closing the menu", function ()
        view.controller.menuEventDispatcher:SpawnEvent("OnVendorClose");

        return true;
    end) == true;
end

---To be called at the start of a session: nothing of the previous one is on the screen
---@param screen InkScreen
function ResetInkScreen(screen)
    screen.isRequested = false;
    ForgetView(screen);
end

---To be called on every update of the mod
---@param screen InkScreen
function UpdateInkScreen(screen)
    local now = os.clock();

    if screen.isRequested and now - screen.requestedAt > requestTimeout then
        screen.isRequested = false;

        Log(screen, "the game did not show the vendor menu.");
        ShowNotification(CreateNotification(screen.name, "Not opened. It opens while you play, not from another menu.",
                                            "error"));
    end

    local view = screen.view;

    if not view then
        return;
    end

    if view.search then
        Try(screen, "reading what was typed into the search", ReadSearch, screen, view.search);
    end

    if view.flashing and now >= view.flashUntil then
        view.flashing.isFlashing = false;
        UpdateInkHighlight(view.flashing);
        view.flashing = nil;
    end
end
