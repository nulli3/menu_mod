#include "DebugView.hpp"

#include "Common.hpp"

#include <RED4ext/RED4ext.hpp>

#include <Windows.h>

#include <cstdint>

namespace MenuMod
{
namespace
{
// The engine has a set of debug view modes, the enum EEnvManagerModifier (EMM_WireframeSolid, EMM_Overdraw,
// EMM_SurfaceAlbedo and so on; EMM_None is the normal picture). The selected mode is a 32-bit field of the
// environment runtime system (worldRuntimeSystemEnvironment). The game sets it from the EMMFilter startup parameter
// and from the script native RenderingFunctionalTests::SetEMMFilter, which the shipping scripts do not declare.
//
// The offsets below were read from the disassembly of that native in build 3.0.88.65183 (patch 2.51): it takes
// the pointer at +0x78 of the game instance, the pointer at +0xE0 of that object, and writes the mode at +0x158
// of the result. The object found through the pointers is only written to when it has the virtual table of
// worldRuntimeSystemEnvironment, which RED4ext's address list knows by kEnvironmentVtableHash.
//
// What the shipping renderer does with the mode (the function that selects the frame graph, at RVA 0x409DD4 in
// build 3.0.88.46235 of patch 2.5, and what was seen in the game with that build):
//  - EMM_WireframeSolid, EMM_WireframeSeethrough, EMM_Overdraw and EMM_OverdrawSeethrough select the debug frame
//    graph: these views are drawn in full, and they are the ones the mod offers;
//  - EMM_DebugHitProxies selects the hit proxy frame graph, whose picture comes out broken (the scene in magenta
//    and black over the top half of the screen), the same as the renderer's safe mode (RM_SafeMode);
//  - EMM_TodvisRuntimePreview and EMM_TodvisBakePreview select a frame graph of their own;
//  - every other mode keeps the normal frame graph. The G-buffer views (albedo, base color, normals, depth) switch
//    lighting and post-processing off there, but the node that should draw the channel
//    (CRenderNode_ApplyDebugPreview) is an empty stub, so only emissive surfaces remain on a black picture.
constexpr uintptr_t kSceneOffset = 0x78;
constexpr uintptr_t kEnvironmentOffset = 0xE0;
constexpr uintptr_t kModeOffset = 0x158;
constexpr uint32_t kEnvironmentVtableHash = 705695411u;

// What the script functions return in place of a mode when they fail
enum Failure : int32_t
{
    kNoGame = -1,        // there is no game instance yet
    kNoScene = -2,       // the game instance has no object at kSceneOffset
    kNoEnvironment = -3, // that object has no environment system: no save is loaded
    kWrongObject = -4,   // the object found is not worldRuntimeSystemEnvironment
    kUnknownMode = -5,   // EEnvManagerModifier has no such option
    kNoEnum = -6,        // the game has no EEnvManagerModifier
    kUnreadable = -7,    // one of the pointers leads to memory that cannot be read
    kNoVtable = -8,      // RED4ext does not know the environment system's virtual table in this game build
};

// Reads a pointer-sized value. Returns false if the memory at aAddress cannot be read.
bool ReadPointer(uintptr_t aAddress, uintptr_t* aOut)
{
    return ReadMemory(aAddress, aOut, sizeof(*aOut));
}

// Returns the address of worldRuntimeSystemEnvironment's virtual table, or 0 if RED4ext does not know it.
// It is resolved once.
uintptr_t GetEnvironmentVtable()
{
    static bool s_isResolved = false;
    static uintptr_t s_vtable = 0;

    if (!s_isResolved && g_sdk)
    {
        s_isResolved = true;
        s_vtable = Resolve(g_handle, g_sdk, kEnvironmentVtableHash);
    }

    return s_vtable;
}

// Finds the environment system. Returns 0 and its address in *aEnvironment, or a Failure.
int32_t FindEnvironment(uintptr_t* aEnvironment)
{
    *aEnvironment = 0;

    const uintptr_t expectedVtable = GetEnvironmentVtable();

    if (!expectedVtable)
    {
        return kNoVtable;
    }

    const auto engine = RED4ext::CGameEngine::Get();

    if (!engine || !engine->framework || !engine->framework->gameInstance)
    {
        return kNoGame;
    }

    const auto game = reinterpret_cast<uintptr_t>(engine->framework->gameInstance);
    uintptr_t scene = 0;
    uintptr_t environment = 0;
    uintptr_t vtable = 0;

    if (!ReadPointer(game + kSceneOffset, &scene))
    {
        return kUnreadable;
    }

    if (!scene)
    {
        return kNoScene;
    }

    if (!ReadPointer(scene + kEnvironmentOffset, &environment))
    {
        return kUnreadable;
    }

    if (!environment)
    {
        return kNoEnvironment;
    }

    if (!ReadPointer(environment, &vtable))
    {
        return kUnreadable;
    }

    if (vtable != expectedVtable)
    {
        if (g_sdk)
        {
            const auto base = reinterpret_cast<uintptr_t>(GetModuleHandleW(nullptr));

            g_sdk->logger->DebugF(g_handle, "Debug view: the object has the virtual table at RVA 0x%llX, not 0x%llX.",
                                  static_cast<unsigned long long>(vtable - base),
                                  static_cast<unsigned long long>(expectedVtable - base));
        }

        return kWrongObject;
    }

    *aEnvironment = environment;

    return 0;
}

// MenuModSetDebugView(mode: CName) -> Int32
//
// Selects a debug view mode by the name of its EEnvManagerModifier option ("EMM_WireframeSolid"; "EMM_None" for
// the normal picture). Returns the mode's number as read back from the environment system, or a Failure.
void SetDebugView(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, int32_t* aOut,
                  const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::CName mode;

    RED4ext::GetParameter(aFrame, &mode);

    aFrame->code++; // skip ParamEnd

    int32_t result = kNoEnum;
    const RED4ext::CEnum* const modes = RED4ext::CRTTISystem::Get()->GetEnum("EEnvManagerModifier");

    if (modes)
    {
        result = kUnknownMode;

        for (uint32_t i = 0; i < modes->hashList.Size() && i < modes->valueList.Size(); i++)
        {
            if (modes->hashList[i] == mode)
            {
                uintptr_t environment = 0;

                result = FindEnvironment(&environment);

                if (result == 0)
                {
                    auto* const field = reinterpret_cast<int32_t*>(environment + kModeOffset);

                    *field = static_cast<int32_t>(modes->valueList[i]);
                    result = *field;
                }

                break;
            }
        }
    }

    if (g_sdk)
    {
        g_sdk->logger->DebugF(g_handle, "Debug view '%s': %d.", mode.ToString(), result);
    }

    if (aOut)
    {
        *aOut = result;
    }
}

// MenuModGetDebugView() -> Int32
//
// Returns the number of the selected debug view mode (0 is EMM_None), or a Failure.
void GetDebugView(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, int32_t* aOut,
                  const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    aFrame->code++; // skip ParamEnd

    uintptr_t environment = 0;
    int32_t result = FindEnvironment(&environment);

    if (result == 0)
    {
        result = *reinterpret_cast<const int32_t*>(environment + kModeOffset);
    }

    if (aOut)
    {
        *aOut = result;
    }
}
} // namespace

void RegisterDebugViewFunctions()
{
    auto rtti = RED4ext::CRTTISystem::Get();
    const RED4ext::CBaseFunction::Flags flags = {.isNative = true, .isStatic = true};

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModSetDebugView", "MenuModSetDebugView", &SetDebugView);

        func->flags = flags;
        func->AddParam("CName", "mode");
        func->SetReturnType("Int32");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModGetDebugView", "MenuModGetDebugView", &GetDebugView);

        func->flags = flags;
        func->SetReturnType("Int32");
        rtti->RegisterFunction(func);
    }
}
} // namespace MenuMod
