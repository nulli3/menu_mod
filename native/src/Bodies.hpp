// Physics props (crates, barrels, bins: any loose rigid body the physics simulates): reading a prop's position,
// rotation and bounding box, setting its velocity and freezing it in place.
// Script functions: MenuModGetBodyPlace, MenuModGetBodyTurn, MenuModGetBodyBox, MenuModSetBodyVelocity,
// MenuModFreezeBody, MenuModCanMoveBodies. See Bodies.cpp for how it works.

#pragma once

#include <RED4ext/RED4ext.hpp>

namespace MenuMod
{
// Resolves the game functions used to query and move props. Returns true if all of them were found; props can
// only be moved in that case.
bool FindBodyFunctions(RED4ext::v1::PluginHandle aHandle, const RED4ext::v1::Sdk* aSdk);

// Registers this part's script functions with the game
void RegisterBodyFunctions();
} // namespace MenuMod
