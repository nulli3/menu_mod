// World: lists, sets and freezes the weather, freezes the game clock, and overrides the wind, the fog and the colour
// grading of the weather (Weather, Freeze weather, Freeze time, Wind, Fog, Colours).
// Script functions: MenuModGetWeatherCount, MenuModGetWeatherName, MenuModGetWeather, MenuModSetWeather,
// MenuModSetWeatherFrozen, MenuModSetClockFrozen, MenuModSetWind, MenuModSetFog, MenuModSetColorGrading,
// MenuModGetEnvironmentPatchCount, MenuModCanSetWeather, MenuModCanFreezeWeather, MenuModCanFreezeClock,
// MenuModCanOverrideEnvironment. See World.cpp.

#pragma once

#include <RED4ext/RED4ext.hpp>

namespace MenuMod
{
// Which world features are available in the running game build
struct WorldAbilities
{
    // The weather can be listed and set (MenuModGetWeatherCount, MenuModGetWeatherName, MenuModGetWeather,
    // MenuModSetWeather)
    bool canSetWeather = false;

    // The weather cycle can be frozen (MenuModSetWeatherFrozen)
    bool canFreezeWeather = false;

    // The game clock can be frozen (MenuModSetClockFrozen)
    bool canFreezeClock = false;

    // The wind, the fog and the colour grading can be overridden (MenuModSetWind, MenuModSetFog,
    // MenuModSetColorGrading)
    bool canOverrideEnvironment = false;
};

// Resolves the game functions and virtual tables used for the weather, the clock and the environment, hooks
// the weather tick, the time system's update and the environment fill, and returns which features are available
// as a result
WorldAbilities FindWorldFunctions(RED4ext::v1::PluginHandle aHandle, const RED4ext::v1::Sdk* aSdk);

// Registers this part's script functions with the game
void RegisterWorldFunctions();
} // namespace MenuMod
