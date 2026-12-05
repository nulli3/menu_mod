require 'features';
require 'utils/mod_native';
require 'utils/native_setting';

local feature = NewFeature("freezetime", "Freeze time");

feature.group = "Time";

feature.description = {
    "The time of day stands still.",
    "",
    "It needs the native library of the mod (RED4ext)."
};

feature.needsEnabling = true;

local keeper = KeepNativeSetting(feature, {
    isAvailable = IsClockFreezable,
    set = SetClockFrozen,
    failure = "the game clock was not frozen",
    what = "what runs the game clock"
});

feature.onDraw = function ()
    keeper.drawWarning();
end

RegisterFeature("World", feature);
