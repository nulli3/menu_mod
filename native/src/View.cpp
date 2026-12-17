#include "View.hpp"

#include "Common.hpp"

#include <RED4ext/Scripting/Natives/Generated/Vector4.hpp>
#include <RED4ext/Scripting/Natives/Generated/anim/AnimFeature_FPPCamera.hpp>
#include <RED4ext/Scripting/Natives/Generated/game/FPPCameraComponent.hpp>

#include <Windows.h>

#include <cmath>
#include <cstdint>
#include <cstring>
#include <mutex>

namespace MenuMod
{
namespace
{
// game::FPPCameraComponent::Rotate(float, float, float, float, float, bool): rotates the first-person camera.
// RED4ext resolves it by this hash through the address list that ships with the game, so the hash does not depend
// on the game build.
constexpr uint32_t kRotateCameraHash = 2531201123u;

// The function that calls Rotate for the player: it takes the look input of the current frame and applies it.
// It has no name in the address list; it was found as the caller of Rotate.
constexpr uint32_t kUpdateLookHash = 4250476093u;

// Offsets into game objects, read from the disassembly of UpdateLook in build 3.0.88.65183 (patch 2.51):
//  - kCameraAnimFeature: in the camera component, the pointer to its anim::AnimFeature_FPPCamera;
//  - kLookBodyProvider: in the object UpdateLook runs on, the pointer to the provider of the player's body movement
//    input. The provider's first virtual returns a holder, the holder points to the input block (kBodyInputBlock),
//    and the block stores the body's yaw change for the current frame, in degrees (kBodyInputYaw).
// The library is built for a single game build (see build.ps1), so the offsets are right wherever it gets loaded.
constexpr size_t kCameraAnimFeature = 0x360;
constexpr size_t kLookBodyProvider = 0xC8;
constexpr size_t kBodyInputBlock = 0x8;
constexpr size_t kBodyInputYaw = 0x9C;

// A requested turn is applied the next time the game updates the view. If that does not happen within this many
// milliseconds, the request is dropped so that a stale turn cannot fire later.
constexpr uint64_t kTurnLifetime = 150;

// The largest turn accepted in one call, in degrees
constexpr float kMaxTurn = 180.0f;

// The view stays held only while MenuModHoldView keeps being called. If no call arrives within this many
// milliseconds, the hold is released, so the view cannot stay locked after the caller has gone away.
constexpr uint64_t kHoldLifetime = 150;

// How the game turns the player's view. Every frame, UpdateLook takes the look input accumulated since the previous
// frame (mouse or stick), in degrees, and routes it:
//  - pitch always goes to the first-person camera, through Rotate;
//  - yaw goes to the camera too while the camera turns independently of the body (the heading is locked, e.g. in
//    a seat). On foot the body turns and the camera follows it, so yaw is written into the body movement input
//    instead and the camera receives none.
// The view direction is not stored anywhere as a value that could simply be overwritten: the camera component's
// angles are recomputed every frame. So the library adds its own turn to the player's input in those same two
// places. The game then handles it exactly like player input, which keeps the view, the body and the weapon in sync.
//
// Measured in the game: the view turns by exactly the number of degrees added (tested up to 90 in a single frame),
// and the result is visible on the next frame.
using RotateCamera_t = uint64_t (*)(void* aCamera, float aDeltaTime, float aDeltaYaw, float aDeltaPitch,
                                    float aDeltaYawExternal, float aDeltaPitchExternal, bool aFlag);
using UpdateLook_t = void* (*)(void* aLook, void* aContext, void* a3, void* a4);

RotateCamera_t g_rotateCameraOriginal = nullptr;
UpdateLook_t g_updateLookOriginal = nullptr;

// True when both hooks are installed, i.e. the view can be turned
bool g_isViewHooked = false;

// The object UpdateLook is currently running on, per thread. Rotate is called from inside UpdateLook and needs
// this object to reach the body movement input.
thread_local void* t_look = nullptr;

// The game may update the view on a different thread from the one that runs the Lua code
std::mutex g_viewMutex;

// A turn waiting to be applied on the game's next view update
struct ViewTurn
{
    bool isWaiting = false;
    const void* camera = nullptr;
    float yaw = 0.0f;
    float pitch = 0.0f;
    uint64_t askedAt = 0;
} g_viewTurn;

// A held view: the player's look input is withheld from the game and accumulated for the caller instead
// (see MenuModHoldView)
struct ViewHold
{
    bool isOn = false;
    const void* camera = nullptr;

    // Look input withheld since the last MenuModHoldView call, in degrees
    float yaw = 0.0f;
    float pitch = 0.0f;
    uint64_t askedAt = 0;
} g_viewHold;

// Returns true if the camera yaws independently of the body. This mirrors the game's own check, which reads
// the same two flags.
bool IsHeadingLocked(const void* aCamera)
{
    const auto camera = static_cast<const RED4ext::game::FPPCameraComponent*>(aCamera);
    const auto animFeature = *reinterpret_cast<const RED4ext::anim::AnimFeature_FPPCamera* const*>(
        static_cast<const uint8_t*>(aCamera) + kCameraAnimFeature);

    return camera->headingLocked || (animFeature && animFeature->sceneTransitioningToGameplay);
}

// Returns a pointer to the body's yaw change for the current frame, or nullptr if it cannot be reached. The game
// writes the player's input there just before calling Rotate (see UpdateLook), so this is only valid when called
// from inside UpdateLook.
uint8_t* FindBodyTurn(void* aLook)
{
    if (!aLook)
    {
        return nullptr;
    }

    void* const provider = *reinterpret_cast<void**>(static_cast<uint8_t*>(aLook) + kLookBodyProvider);

    if (!provider)
    {
        return nullptr;
    }

    using GetBodyInput_t = void* (*)(void* aProvider);

    const auto getBodyInput = reinterpret_cast<GetBodyInput_t>((*reinterpret_cast<void***>(provider))[0]);
    void* const holder = getBodyInput(provider);
    uint8_t* const block = holder ? *reinterpret_cast<uint8_t**>(static_cast<uint8_t*>(holder) + kBodyInputBlock)
                                  : nullptr;

    return block ? block + kBodyInputYaw : nullptr;
}

// Adds aYaw degrees to the body's yaw change for the current frame
void TurnBody(void* aLook, float aYaw)
{
    uint8_t* const place = FindBodyTurn(aLook);

    if (!place)
    {
        return;
    }

    float yaw = 0.0f;

    std::memcpy(&yaw, place, sizeof(float));
    yaw += aYaw;
    std::memcpy(place, &yaw, sizeof(float));
}

// Zeroes the body's yaw change for the current frame and returns what it was
float TakeBodyTurn(void* aLook)
{
    uint8_t* const place = FindBodyTurn(aLook);

    if (!place)
    {
        return 0.0f;
    }

    const float none = 0.0f;
    float yaw = 0.0f;

    std::memcpy(&yaw, place, sizeof(float));
    std::memcpy(place, &none, sizeof(float));

    return yaw;
}

// Detour for FPPCameraComponent::Rotate: applies a held view and a pending turn, then calls the original
uint64_t RotateCamera(void* aCamera, float aDeltaTime, float aDeltaYaw, float aDeltaPitch, float aDeltaYawExternal,
                      float aDeltaPitchExternal, bool aFlag)
{
    {
        std::lock_guard<std::mutex> lock(g_viewMutex);

        // While the view is held, the player's input is taken out. A pending turn of the mod is added after that,
        // so it still goes through.
        if (g_viewHold.isOn)
        {
            if (GetTickCount64() - g_viewHold.askedAt > kHoldLifetime)
            {
                g_viewHold.isOn = false;
            }
            else if (aCamera == g_viewHold.camera)
            {
                float yaw = aDeltaYaw;

                if (IsHeadingLocked(aCamera))
                {
                    aDeltaYaw = 0.0f;
                }
                else
                {
                    yaw = TakeBodyTurn(t_look);
                }

                if (std::isfinite(yaw))
                {
                    g_viewHold.yaw += yaw;
                }

                if (std::isfinite(aDeltaPitch))
                {
                    g_viewHold.pitch += aDeltaPitch;
                }

                aDeltaPitch = 0.0f;
            }
        }

        if (g_viewTurn.isWaiting)
        {
            if (GetTickCount64() - g_viewTurn.askedAt > kTurnLifetime)
            {
                g_viewTurn.isWaiting = false;
            }
            else if (aCamera == g_viewTurn.camera)
            {
                if (g_viewTurn.yaw != 0.0f)
                {
                    if (IsHeadingLocked(aCamera))
                    {
                        aDeltaYaw += g_viewTurn.yaw;
                    }
                    else
                    {
                        TurnBody(t_look, g_viewTurn.yaw);
                    }
                }

                aDeltaPitch += g_viewTurn.pitch;
                g_viewTurn.isWaiting = false;
            }
        }
    }

    return g_rotateCameraOriginal(aCamera, aDeltaTime, aDeltaYaw, aDeltaPitch, aDeltaYawExternal, aDeltaPitchExternal,
                                  aFlag);
}

// Detour for UpdateLook: remembers the object it runs on in t_look for the duration of the call
void* UpdateLook(void* aLook, void* aContext, void* a3, void* a4)
{
    void* const outer = t_look;

    t_look = aLook;

    void* const result = g_updateLookOriginal(aLook, aContext, a3, a4);

    t_look = outer;

    return result;
}

// Returns true if the value is an acceptable turn: finite, and no more than half a revolution either way
bool IsTurn(float aValue)
{
    return std::isfinite(aValue) && aValue >= -kMaxTurn && aValue <= kMaxTurn;
}

// MenuModTurnView(camera: IScriptable, yaw: Float, pitch: Float) -> Bool
//
// Turns the player's view by the given angles, in degrees: positive yaw is to the left, positive pitch is up.
// The turn is added to the player's look input on the next frame. 'camera' is the player's first-person camera
// component (GetFPPCameraComponent). A turn that is still pending is replaced by the new one.
//
// Returns false if the view cannot be turned (see MenuModCanTurnView) or an angle is not an acceptable turn.
void TurnView(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut, const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::Handle<RED4ext::IScriptable> camera;
    float yaw = 0.0f;
    float pitch = 0.0f;

    RED4ext::GetParameter(aFrame, &camera);
    RED4ext::GetParameter(aFrame, &yaw);
    RED4ext::GetParameter(aFrame, &pitch);

    aFrame->code++; // skip ParamEnd

    const bool isTaken = g_isViewHooked && camera && IsTurn(yaw) && IsTurn(pitch);

    if (isTaken)
    {
        std::lock_guard<std::mutex> lock(g_viewMutex);

        g_viewTurn.isWaiting = true;
        g_viewTurn.camera = camera.GetPtr();
        g_viewTurn.yaw = yaw;
        g_viewTurn.pitch = pitch;
        g_viewTurn.askedAt = GetTickCount64();
    }

    if (aOut)
    {
        *aOut = isTaken;
    }
}

// MenuModHoldView(camera: IScriptable, isHeld: Bool) -> Vector4
//
// Holds the player's view still, or releases it. While the view is held, the player's look input (mouse or stick)
// does not reach the game. It is accumulated instead, and each call returns what has built up since the previous
// call, in degrees: X is yaw to the left, Y is pitch up. W is 1 while the view is held. 'camera' is the player's
// first-person camera component (GetFPPCameraComponent).
//
// Call it every frame for as long as the view should stay held: the hold releases itself shortly after the last
// call (see kHoldLifetime).
//
// If the view cannot be turned (see MenuModCanTurnView), nothing is held and the result is all zeros.
void HoldView(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, RED4ext::Vector4* aOut,
              const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::Handle<RED4ext::IScriptable> camera;
    bool isHeld = false;

    RED4ext::GetParameter(aFrame, &camera);
    RED4ext::GetParameter(aFrame, &isHeld);

    aFrame->code++; // skip ParamEnd

    RED4ext::Vector4 taken{0.0f, 0.0f, 0.0f, 0.0f};

    if (g_isViewHooked && camera)
    {
        std::lock_guard<std::mutex> lock(g_viewMutex);

        // Only input withheld for this camera during an active hold is reported; anything else is stale
        if (g_viewHold.isOn && g_viewHold.camera == camera.GetPtr())
        {
            taken.X = g_viewHold.yaw;
            taken.Y = g_viewHold.pitch;
        }

        taken.W = isHeld ? 1.0f : 0.0f;

        g_viewHold.isOn = isHeld;
        g_viewHold.camera = camera.GetPtr();
        g_viewHold.yaw = 0.0f;
        g_viewHold.pitch = 0.0f;
        g_viewHold.askedAt = GetTickCount64();
    }

    if (aOut)
    {
        *aOut = taken;
    }
}

// MenuModCanTurnView() -> Bool
//
// Returns true if the view can be turned, i.e. both game functions it relies on were found and hooked.
void CanTurnView(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                 const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    aFrame->code++; // skip ParamEnd

    if (aOut)
    {
        *aOut = g_isViewHooked;
    }
}
} // namespace

bool HookView(RED4ext::v1::PluginHandle aHandle, const RED4ext::v1::Sdk* aSdk)
{
    // Both hooks are needed: with either one missing, the view functions stay disabled
    g_isViewHooked = Hook(aHandle, aSdk, kRotateCameraHash, &RotateCamera,
                          reinterpret_cast<void**>(&g_rotateCameraOriginal)) &&
                     Hook(aHandle, aSdk, kUpdateLookHash, &UpdateLook,
                          reinterpret_cast<void**>(&g_updateLookOriginal));

    return g_isViewHooked;
}

void RegisterViewFunctions()
{
    auto rtti = RED4ext::CRTTISystem::Get();
    const RED4ext::CBaseFunction::Flags flags = {.isNative = true, .isStatic = true};

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModTurnView", "MenuModTurnView", &TurnView);

        func->flags = flags;
        func->AddParam("handle:IScriptable", "camera");
        func->AddParam("Float", "yaw");
        func->AddParam("Float", "pitch");
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModHoldView", "MenuModHoldView", &HoldView);

        func->flags = flags;
        func->AddParam("handle:IScriptable", "camera");
        func->AddParam("Bool", "isHeld");
        func->SetReturnType("Vector4");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModCanTurnView", "MenuModCanTurnView", &CanTurnView);

        func->flags = flags;
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }
}
} // namespace MenuMod
