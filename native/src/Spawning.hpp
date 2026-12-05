// Spawning: creating a vehicle or an NPC from a TweakDB record the same way the game creates its own, and removing
// it again. Script functions: MenuModSpawnRecord, MenuModDespawn, MenuModHasStub, MenuModForgetSpawned.
// See Spawning.cpp for how it works.

#pragma once

namespace MenuMod
{
// Registers this part's script functions with the game. There is nothing to resolve first: the game systems it uses
// are looked up by name.
void RegisterSpawnFunctions();
} // namespace MenuMod
