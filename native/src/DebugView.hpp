// DebugView: selects one of the engine's debug view modes (wireframe, overdraw and so on) for the game world
// (Debug view).
// Script functions: MenuModSetDebugView, MenuModGetDebugView. See DebugView.cpp.

#pragma once

namespace MenuMod
{
// Registers this part's script functions with the game
void RegisterDebugViewFunctions();
} // namespace MenuMod
