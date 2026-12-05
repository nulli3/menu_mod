require 'features';
require 'utils/mod_native';
require 'utils/native_setting';

local feature = NewFeature("freezeweather", "Freeze weather");

feature.group = "Weather";

feature.description = {
    "The weather stays as it is until you change it.",
    "",
    "It needs the native library of the mod (RED4ext)."
};

feature.needsEnabling = true;

local keeper = KeepNativeSetting(feature, {
    isAvailable = IsWeatherFreezable,
    set = SetWeatherFrozen,
    failure = "the weather cycle was not frozen",
    what = "what changes the weather"
});

feature.onDraw = function ()
    keeper.drawWarning();
end

RegisterFeature("World", feature);
