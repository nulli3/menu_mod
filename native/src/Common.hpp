// Shared by every part of the library: the plugin handle and SDK (used for logging), address resolution and hooking
// through RED4ext, guarded memory reads, and small helpers for checking and clamping vectors.

#pragma once

#include <RED4ext/RED4ext.hpp>
#include <RED4ext/Scripting/Natives/Generated/Vector4.hpp>

#include <cstddef>
#include <cstdint>

namespace MenuMod
{
// The plugin handle and SDK that RED4ext passes to Main on load (see Main.cpp). Null until then. All logging goes
// through them. Apart from one line at startup, everything is logged at debug level, which RED4ext only writes
// with level = "debug" in its config.ini.
extern RED4ext::v1::PluginHandle g_handle;
extern const RED4ext::v1::Sdk* g_sdk;

// Returns the address of the game function with the given hash, or 0 (which is logged) if RED4ext does not know
// that function in the running game build.
uintptr_t Resolve(RED4ext::v1::PluginHandle aHandle, const RED4ext::v1::Sdk* aSdk, uint32_t aHash);

// Hooks the game function with the given hash: aDetour is called in its place, and *aOriginal receives a pointer
// for calling the original. Returns false if the function could not be resolved or hooked.
bool Hook(RED4ext::v1::PluginHandle aHandle, const RED4ext::v1::Sdk* aSdk, uint32_t aHash, void* aDetour,
          void** aOriginal);

// Copies aSize bytes at aAddress to aOut. Returns false if that memory cannot be read.
bool ReadMemory(uintptr_t aAddress, void* aOut, size_t aSize);

// Returns true if X, Y and Z are all finite. W is ignored.
bool IsFinite(const RED4ext::Vector4& aValue);

// Writes X, Y and Z of aValue to aPlace as three floats, scaling the vector down if it is longer than aLimit
void WriteLimited(uint8_t* aPlace, const RED4ext::Vector4& aValue, float aLimit);
} // namespace MenuMod
