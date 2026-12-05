require 'features';
require 'ui/theme';
require 'ui/widgets';
require 'utils/interval';
require 'utils/log';
require 'utils/mod_native';

---@class NativeSetting
---@field isAvailable fun(): boolean True if the native library can do this in the running game build
---@field set fun(isOn: boolean): boolean Turns the setting on, with the feature's current values, or off. Returns
---true if it is on now.
---@field failure string What did not happen, for the log: "the game clock was not frozen"
---@field what string What the library has to find in the game, for the menu (GetModNativeAdvice)
---@field describe (fun(): string)? State for the debug log, written when the setting is turned on and a second later

---@class NativeSettingKeeper
---@field send fun() Sends the feature's values to the library again: call it when one of them changes
---@field drawWarning fun(): boolean Draws the advice if the setting could not be turned on. Returns true if it did.

---Makes a feature keep a setting of the native library on while the feature is enabled. The library keeps its
---settings until the game is closed and nothing of them is stored in a save, so the setting is released when
---the feature is disabled, when the mods are reloaded, and at session start if the feature is off: it can be turned
---off while no save is loaded, when no hook is called. A setting which could not be turned on is tried again every
---second, and the failure is logged once per enabling.
---Sets onSessionStart, onEnable, onUpdate, onDisable and onShutdown of the feature.
---@param feature Feature
---@param setting NativeSetting
---@return NativeSettingKeeper keeper
function KeepNativeSetting(feature, setting)
    ---True when the setting could not be turned on: the menu says so
    local isFailed = false;

    local isFailureLogged = false;
    local isRetryNeeded = NewInterval(1);

    ---Seconds until the state is written to the debug log again: nil when there is nothing to write
    ---@type number?
    local reportDelay = nil;

    ---@param isResend boolean True when only the values have changed
    local function Apply(isResend)
        local isAvailable = setting.isAvailable();

        isFailed = not (isAvailable and setting.set(true));

        if not isResend then
            if setting.describe and not isFailed and IsDebugLogOn() then
                LogDebug(feature.id, "on: true, %s", setting.describe());
                reportDelay = 1;
            else
                LogDebug(feature.id, "on: %s", tostring(not isFailed));
            end
        end

        -- A missing library is not an error: the menu tells what to install
        if isFailed and isAvailable and not isFailureLogged then
            isFailureLogged = true;
            spdlog.error(string.format("[MenuMod] %s: %s.", feature.id, setting.failure));
        end
    end

    local function Release()
        if setting.isAvailable() then
            setting.set(false);
        end

        isFailed = false;
        reportDelay = nil;
    end

    feature.onSessionStart = function ()
        if not feature.enabled then
            Release();
        end
    end

    -- This is called when a save is loaded as well
    feature.onEnable = function ()
        isFailureLogged = false;
        Apply(false);
    end

    feature.onUpdate = function (_, deltaTime)
        if isFailed and setting.isAvailable() and isRetryNeeded() then
            Apply(false);
        end

        if reportDelay then
            reportDelay = reportDelay - deltaTime;

            if reportDelay <= 0 then
                reportDelay = nil;
                LogDebug(feature.id, "a second later: %s", setting.describe());
            end
        end
    end

    feature.onDisable = Release;
    feature.onShutdown = Release;

    return {
        send = function ()
            if feature.enabled and AreFeaturesStarted() then
                Apply(true);
            end
        end,

        drawWarning = function ()
            if feature.enabled and isFailed then
                DrawWrappedText(Theme.warning, GetModNativeAdvice(setting.what));

                return true;
            end

            return false;
        end
    };
end
