// Player view: turning the first-person view by a given angle and holding it still.
// Script functions: MenuModTurnView, MenuModHoldView, MenuModCanTurnView. See View.cpp for how it works.

#pragma once

#include <RED4ext/RED4ext.hpp>

namespace MenuMod
{
// Hooks the two game functions that turn the player's view. Returns true if both hooks are in place; without them
// the view functions do nothing.
bool HookView(RED4ext::v1::PluginHandle aHandle, const RED4ext::v1::Sdk* aSdk);

// Registers this part's script functions with the game
void RegisterViewFunctions();
} // namespace MenuMod
