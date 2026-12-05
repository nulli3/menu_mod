// Placement: moving an entity that the physics does not simulate to a given position and rotation.
// Script functions: MenuModSetEntityTransform, MenuModCanPlaceEntities. See Placement.cpp for how it works.

#pragma once

#include <RED4ext/RED4ext.hpp>

namespace MenuMod
{
// Resolves the game function used to place entities. Returns true if it was found; entities can only be placed
// in that case.
bool FindPlacementFunctions(RED4ext::v1::PluginHandle aHandle, const RED4ext::v1::Sdk* aSdk);

// Registers this part's script functions with the game
void RegisterPlacementFunctions();
} // namespace MenuMod
