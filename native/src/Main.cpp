// MenuMod native library: the things that neither the mod's Lua code nor the game's scripts can do.
//
// It is a RED4ext plugin (https://github.com/wopss/RED4ext).
//
// The library registers a handful of global script functions, which the Lua code calls through Cyber Engine Tweaks
// (Game.MenuModTurnView and so on, see utils/mod_native.lua). Each group of them lives in its own file:
//  - View: turns the player's view by a given angle and holds it still (Aimbot, Gravity gun);
//  - Vehicles: sets a vehicle's velocity, detaches it from traffic and freezes it in place (Gravity gun);
//  - Bodies: reads the position, rotation and bounding box of a physics prop, sets its velocity and freezes it
//    in place (Gravity gun);
//  - Spawning: spawns a vehicle or an NPC from a TweakDB record the way the game does it, so that the vehicle
//    can be entered (spawn menu);
//  - Placement: moves an entity the physics does not simulate, which is how Gravity gun carries spawned props;
//  - DebugView: selects one of the engine's debug view modes, such as wireframe (Debug view);
//  - World: lists, sets and freezes the weather, freezes the game clock, and overrides the wind, the fog and
//    the colour grading (Weather, Freeze weather, Freeze time, Wind, Fog, Colours);
//  - Common: what the parts share.
// This file is the plugin's entry point: it reports the library version and sets the parts up.

#include "Bodies.hpp"
#include "Common.hpp"
#include "DebugView.hpp"
#include "Placement.hpp"
#include "Spawning.hpp"
#include "Vehicles.hpp"
#include "View.hpp"
#include "World.hpp"

#include <RED4ext/RED4ext.hpp>

#include <cstdint>

namespace
{
// Library version. The Lua code reads it to check that the library is present and recent enough.
// 19 iterations of the first native version.
constexpr int32_t kNativeVersion = 19;

// MenuModNativeVersion() -> Int32
//
// Returns the library version (kNativeVersion).
void NativeVersion(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, int32_t* aOut,
                   const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    aFrame->code++; // skip ParamEnd

    if (aOut)
    {
        *aOut = kNativeVersion;
    }
}

void RegisterTypes()
{
}

// Registers the script functions of every part, once the game's own types are registered
void PostRegisterTypes()
{
    auto rtti = RED4ext::CRTTISystem::Get();
    const RED4ext::CBaseFunction::Flags flags = {.isNative = true, .isStatic = true};

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModNativeVersion", "MenuModNativeVersion", &NativeVersion);

        func->flags = flags;
        func->SetReturnType("Int32");
        rtti->RegisterFunction(func);
    }

    MenuMod::RegisterViewFunctions();
    MenuMod::RegisterVehicleFunctions();
    MenuMod::RegisterBodyFunctions();
    MenuMod::RegisterSpawnFunctions();
    MenuMod::RegisterPlacementFunctions();
    MenuMod::RegisterDebugViewFunctions();
    MenuMod::RegisterWorldFunctions();
}
} // namespace

RED4EXT_C_EXPORT bool RED4EXT_CALL Main(RED4ext::v1::PluginHandle aHandle, RED4ext::v1::EMainReason aReason,
                                        const RED4ext::v1::Sdk* aSdk)
{
    if (aReason == RED4ext::v1::EMainReason::Load)
    {
        auto rtti = RED4ext::CRTTISystem::Get();

        rtti->AddRegisterCallback(RegisterTypes);
        rtti->AddPostRegisterCallback(PostRegisterTypes);

        MenuMod::g_handle = aHandle;
        MenuMod::g_sdk = aSdk;

        const bool isViewHooked = MenuMod::HookView(aHandle, aSdk);
        const MenuMod::VehicleAbilities vehicles = MenuMod::FindVehicleFunctions(aHandle, aSdk);
        const bool canMoveBodies = MenuMod::FindBodyFunctions(aHandle, aSdk);
        const bool canPlaceEntities = MenuMod::FindPlacementFunctions(aHandle, aSdk);
        const MenuMod::WorldAbilities world = MenuMod::FindWorldFunctions(aHandle, aSdk);

        // The only line written at the default log level; everything else is logged at debug level
        aSdk->logger->InfoF(aHandle, "MenuMod native library v%d initialized.", kNativeVersion);
        aSdk->logger->DebugF(aHandle,
                             "Available: view turning %s, vehicle velocity %s, traffic detach %s, "
                             "vehicle freezing %s, props %s, entity placement %s, weather setting %s, "
                             "weather freezing %s, clock freezing %s, environment overrides %s.",
                             isViewHooked ? "yes" : "no", vehicles.canMove ? "yes" : "no",
                             vehicles.canLeaveTraffic ? "yes" : "no", vehicles.canFreeze ? "yes" : "no",
                             canMoveBodies ? "yes" : "no", canPlaceEntities ? "yes" : "no",
                             world.canSetWeather ? "yes" : "no", world.canFreezeWeather ? "yes" : "no",
                             world.canFreezeClock ? "yes" : "no", world.canOverrideEnvironment ? "yes" : "no");
    }

    return true;
}

RED4EXT_C_EXPORT void RED4EXT_CALL Query(RED4ext::v1::PluginInfo* aInfo)
{
    aInfo->name = L"MenuMod";
    aInfo->author = L"MenuMod";
    aInfo->version = RED4EXT_V1_SEMVER(2, 1, 0);
    aInfo->runtime = RED4EXT_V1_RUNTIME_VERSION_LATEST;
    aInfo->sdk = RED4EXT_V1_SDK_VERSION_CURRENT;
}

RED4EXT_C_EXPORT uint32_t RED4EXT_CALL Supports()
{
    return RED4EXT_API_VERSION_1;
}
