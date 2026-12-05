require 'features';
require 'notifications';
require 'ui/widgets';

local feature = NewFeature("time", "Time");

feature.group = "Time";

feature.description = {
    "Sets the time of day: pick the hour and the minute and press 'Set', or press one of the times.",
    "The clock goes forward to that time, like the game's time skip."
};

feature.needsEnabling = false;

---@class TimePreset
---@field name string
---@field hour integer

---@type TimePreset[]
local presets = {
    { name = "Morning", hour = 6 },
    { name = "Noon", hour = 12 },
    { name = "Evening", hour = 18 },
    { name = "Midnight", hour = 0 }
};

local minutesPerDay = 24 * 60;

---How long the game is given to change the time before it is checked, in seconds: the time system takes
---the request on its next update
local checkDelay = 1;

---How far past the requested time the clock may be when it is checked, in minutes of game time: it keeps running
---after it is set
local checkTolerance = 2;

---What the sliders show
local hour = 12;
local minute = 0;

---The time which was asked for and not checked yet
---@type { hour: integer, minute: integer, wait: number }?
local pending = nil;

local hasAppeared = NewAppearanceCheck();

---@return integer? hour Nil if the game does not tell the time
---@return integer? minute
local function GetTime()
    local time = Game.GetTimeSystem():GetGameTime();

    if not time then
        return nil, nil;
    end

    return GameTime.Hours(time), GameTime.Minutes(time);
end

---@param newHour integer
---@param newMinute integer
local function SetTime(newHour, newMinute)
    -- The engine moves the clock forward to the next time it shows this hour and minute: the day count and
    -- everything scheduled by game time stay consistent. The game's time skip makes the same call.
    Game.GetTimeSystem():SetGameTimeByHMS(newHour, newMinute, 0);

    hour, minute = newHour, newMinute;
    pending = { hour = newHour, minute = newMinute, wait = checkDelay };
end

feature.onSessionStart = function ()
    pending = nil;
end

feature.onUpdate = function (_, deltaTime)
    if not pending then
        return;
    end

    pending.wait = pending.wait - deltaTime;

    if pending.wait > 0 then
        return;
    end

    local nowHour, nowMinute = GetTime();
    local isSet = false;

    if nowHour and nowMinute then
        local passed = (nowHour * 60 + nowMinute - pending.hour * 60 - pending.minute) % minutesPerDay;

        isSet = passed <= checkTolerance;
    end

    if isSet then
        ShowNotification(CreateNotification(feature.name,
                                            string.format("Set to %02d:%02d.", pending.hour, pending.minute)));
    else
        ShowNotification(CreateNotification(feature.name, "The game did not change the time.", "error"));
    end

    pending = nil;
end

feature.onDraw = function ()
    local nowHour, nowMinute = GetTime();

    -- The sliders start from the time it is now
    if hasAppeared() and nowHour and nowMinute then
        hour, minute = nowHour, nowMinute;
    end

    if nowHour and nowMinute then
        ImGui.Text(string.format("It is %02d:%02d", nowHour, nowMinute));
    end

    local newHour, isHourChanged = ImGui.SliderInt("Hour", hour, 0, 23);

    if isHourChanged then
        hour = newHour;
    end

    local newMinute, isMinuteChanged = ImGui.SliderInt("Minute", minute, 0, 59);

    if isMinuteChanged then
        minute = newMinute;
    end

    if ImGui.Button("Set") then
        SetTime(hour, minute);
    end

    for _, preset in ipairs(presets) do
        ImGui.SameLine();

        if ImGui.Button(preset.name) then
            SetTime(preset.hour, 0);
        end
    end
end

RegisterFeature("World", feature);
