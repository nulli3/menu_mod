#include "Bodies.hpp"

#include "Common.hpp"

#include <RED4ext/Scripting/Natives/Generated/Box.hpp>
#include <RED4ext/Scripting/Natives/Generated/Quaternion.hpp>
#include <RED4ext/Scripting/Natives/Generated/Vector3.hpp>
#include <RED4ext/Scripting/Natives/Generated/Vector4.hpp>
#include <RED4ext/Scripting/Natives/Generated/physics/ProxyType.hpp>
#include <RED4ext/Scripting/Natives/Generated/physics/TraceResult.hpp>

#include <Windows.h>

#include <algorithm>
#include <cmath>
#include <compare>
#include <cstdint>
#include <cstring>
#include <map>

namespace MenuMod
{
namespace
{
// A physics prop (a crate, a barrel, a bin: any loose rigid body) is not an object that scripts can hold. What
// scripts do have is a raycast: its result (physicsTraceResult) identifies what was hit by the id of a physics
// proxy and the index of a body within that proxy. The game changes the state of such a body through a single
// function, whatever the proxy type, and reads it through a virtual that every proxy type implements. The library
// does the same, on the script thread, which is where the game does it too.
//
// The functions below were found in the disassembly of build 3.0.88.65183 (patch 2.51). None of them has a name
// in the address list:
//  - kIsProxyThereHash: bool (manager, id), tells whether the proxy manager has a proxy with this id;
//  - kGetProxyHash: void* (id), returns the proxy with this id. The library never calls it: it only reads
//    the location of the proxy manager pointer out of its code;
//  - kTakeProxyHash: (manager, out, id), acquires a reference to a proxy, so the game cannot destroy it in
//    the meantime;
//  - kDropProxyHash: bool (taken), drops that reference and returns true if it was the last one. The game's code
//    then destroys the proxy through its first virtual and returns its memory with kFreeProxyHash: (proxy).
//    This sequence is inlined wherever the game gives a proxy back; GiveProxy below repeats it;
//  - kOpenProxyHash: (out, id), called by the game before it changes a body. It determines whether the change
//    is applied at once or queued until the physics step is over;
//  - kCommitProxyHash: (id, block), hands a block of queued changes over to the proxy manager. The game's code
//    calls it after it has changed a body, if kOpenProxyHash has returned such a block; CloseProxy below
//    repeats that;
//  - kSetProxyStateHash: (id, queue, block, body, shape, what, value, value size, flags), changes a body's state.
constexpr uint32_t kIsProxyThereHash = 3901166127u;
constexpr uint32_t kGetProxyHash = 1570510966u;
constexpr uint32_t kTakeProxyHash = 4224462602u;
constexpr uint32_t kDropProxyHash = 2816742918u;
constexpr uint32_t kFreeProxyHash = 2704938429u;
constexpr uint32_t kOpenProxyHash = 1210388152u;
constexpr uint32_t kCommitProxyHash = 1157372833u;
constexpr uint32_t kSetProxyStateHash = 1403400784u;

// Offsets, read from the same functions:
//  - kGetProxyReadsProxies: in GetProxy, the instruction that loads the proxy manager pointer
//    (mov rcx, [rip + displacement]);
//  - kProxyKind: in a proxy, its type (physicsProxyType).
constexpr size_t kGetProxyReadsProxies = 0xE;
constexpr size_t kProxyKind = 0x34;

// Vtable index of the virtual every proxy type has for reading one state value of a body, addressed by the body's
// index within the proxy: bool (proxy, body, shape, what, out, value size)
constexpr size_t kProxyGetState = 10;

// State values that are read or written (the native physicsStateValue):
//  - position in world space (3 floats);
//  - rotation as a quaternion (4 floats: x, y, z, w);
//  - linear velocity in m/s (3 floats);
//  - angular velocity around the world axes in rad/s (3 floats);
//  - mass;
//  - whether the body is kinematic, i.e. moved by something other than the physics (1 byte);
//  - axis-aligned bounding box in world space (min corner and max corner, 4 floats each).
// The game reports mass and the kinematic flag only for a body the physics simulates at all, and it sets a velocity
// without checking what the body is, so both are queried before a velocity is set. A kinematic body stays where
// it is put but other bodies still collide with it: this is how a prop is frozen.
constexpr uint32_t kStatePosition = 1;
constexpr uint32_t kStateRotation = 2;
constexpr uint32_t kStateLinearVelocity = 4;
constexpr uint32_t kStateAngularVelocity = 5;
constexpr uint32_t kStateMass = 16;
constexpr uint32_t kStateIsKinematic = 21;
constexpr uint32_t kStateBounds = 35;

// Upper limits for the velocities the library sets on a body, in m/s and rad/s; anything above is scaled down
constexpr float kMaxBodySpeed = 95.0f;
constexpr float kMaxBodySpin = 20.0f;

// A bounding box larger than this, in meters, does not belong to anything that could be carried
constexpr float kMaxBodySize = 200.0f;

// What the game returns when a proxy is acquired: the proxy and its reference counter
struct TakenProxy
{
    void* proxy = nullptr;
    void* holders = nullptr;
};

// Filled in by the game before it changes a body
struct OpenedProxy
{
    void* queue = nullptr;
    void* block = nullptr;
    uint32_t id = 0;
    uint32_t unused = 0;
};

using IsProxyThere_t = bool (*)(void* aProxies, uint32_t aId);
using TakeProxy_t = void* (*)(void* aProxies, TakenProxy* aOut, uint32_t aId);
using DropProxy_t = bool (*)(TakenProxy* aTaken);
using FreeProxy_t = void (*)(void* aProxy);
using OpenProxy_t = OpenedProxy* (*)(OpenedProxy* aOut, uint32_t aId);
using CommitProxy_t = void (*)(uint32_t aId, void* aBlock);
using SetProxyState_t = void (*)(uint32_t aId, void* aQueue, void* aBlock, uint32_t aBody, int32_t aShape,
                                 uint32_t aWhat, const void* aValue, uint32_t aSize, uint8_t aFlags);
using GetProxyState_t = bool (*)(void* aProxy, uint32_t aBody, int32_t aShape, uint32_t aWhat, void* aOut,
                                 uint32_t aSize);

// The first virtual of a proxy: its destructor. With 0 for the flags it leaves the memory alone.
using DestroyProxy_t = void* (*)(void* aProxy, uint32_t aFlags);

void** g_physicsProxies = nullptr;
IsProxyThere_t g_isProxyThere = nullptr;
TakeProxy_t g_takeProxy = nullptr;
DropProxy_t g_dropProxy = nullptr;
FreeProxy_t g_freeProxy = nullptr;
OpenProxy_t g_openProxy = nullptr;
CommitProxy_t g_commitProxy = nullptr;
SetProxyState_t g_setProxyState = nullptr;

// True if everything above was found, i.e. props can be moved
bool g_canMoveBodies = false;

// A prop's details are written to the log when it is a different prop from the one logged last, at most this many
// times. Only touched on the script thread.
int32_t g_bodyLogLines = 40;
uint64_t g_loggedBody = ~0ull;

// Reads the location of the proxy manager pointer out of GetProxy's code. Returns nullptr if the instruction
// at the expected offset is not the one that was found there.
void** FindPhysicsProxies(uintptr_t aGetProxy)
{
    const uint8_t* const code = reinterpret_cast<const uint8_t*>(aGetProxy) + kGetProxyReadsProxies;

    // mov rcx, [rip + displacement]
    if (!aGetProxy || code[0] != 0x48 || code[1] != 0x8B || code[2] != 0x0D)
    {
        return nullptr;
    }

    int32_t distance = 0;

    std::memcpy(&distance, code + 3, sizeof(int32_t));

    return reinterpret_cast<void**>(const_cast<uint8_t*>(code) + 7 + distance);
}

// Gives back a proxy acquired with kTakeProxyHash, the way the game's code does it: the reference is dropped, and
// if it was the last one, the proxy is destroyed and its memory returned
void GiveProxy(TakenProxy* aTaken)
{
    if (!g_dropProxy(aTaken) || !aTaken->proxy)
    {
        return;
    }

    void* const proxy = aTaken->proxy;
    const auto destroy = reinterpret_cast<DestroyProxy_t>((*reinterpret_cast<void***>(proxy))[0]);

    destroy(proxy, 0);
    g_freeProxy(proxy);
}

// Ends a change of a body started with kOpenProxyHash, the way the game's code does it: a block of queued changes,
// which begins with the proxy id, is handed over to the proxy manager
void CloseProxy(OpenedProxy* aOpened)
{
    if (!aOpened->block)
    {
        return;
    }

    uint32_t id = 0;

    std::memcpy(&id, aOpened->block, sizeof(uint32_t));
    g_commitProxy(id, aOpened->block);
    aOpened->block = nullptr;
}

// Identifies a physics body: the id of its proxy and the index of the body within that proxy
struct BodyKey
{
    uint32_t proxy = 0;
    uint32_t body = 0;

    auto operator<=>(const BodyKey&) const = default;
};

// A prop the library has frozen. To the game a frozen prop looks exactly like a door or an elevator, which must
// not be carried, so the library keeps track of what it has frozen itself: which body it is, and its mass, which
// reveals when the same ids belong to a different object by now. Only touched on the script thread.
struct FrozenBody
{
    float mass = 0.0f;

    // When it was frozen (GetTickCount64). The game may take a moment to apply the change.
    uint64_t frozenAt = 0;
};

// At most this many frozen props are tracked. Once the limit is reached, the oldest entry is dropped to make room;
// that prop stays frozen.
constexpr size_t kMaxFrozenBodies = 512;

// For this long after a prop was frozen, in milliseconds, its entry is kept even though the physics still
// simulates the body
constexpr uint64_t kFreezeTime = 1000;

std::map<BodyKey, FrozenBody> g_frozenBodies;

void RememberFrozenBody(uint32_t aProxy, uint32_t aBody, float aMass)
{
    const BodyKey key{aProxy, aBody};

    if (g_frozenBodies.size() >= kMaxFrozenBodies && !g_frozenBodies.contains(key))
    {
        const auto isOlder = [](const auto& aLeft, const auto& aRight) {
            return aLeft.second.frozenAt < aRight.second.frozenAt;
        };

        g_frozenBodies.erase(std::min_element(g_frozenBodies.begin(), g_frozenBodies.end(), isOlder));
    }

    g_frozenBodies.insert_or_assign(key, FrozenBody{aMass, GetTickCount64()});
}

// Returns true if the body is one the library has frozen and it is still kinematic (aIsKinematic is its current
// flag). An entry that no longer applies is removed: the ids belong to a different object by now, or the physics
// simulates the body again.
bool IsFrozenBody(uint32_t aProxy, uint32_t aBody, float aMass, bool aIsKinematic)
{
    const auto found = g_frozenBodies.find(BodyKey{aProxy, aBody});

    if (found == g_frozenBodies.end())
    {
        return false;
    }

    const FrozenBody& frozen = found->second;
    const bool isSame = std::fabs(frozen.mass - aMass) <= 0.001f * (frozen.mass > 1.0f ? frozen.mass : 1.0f);

    if (isSame && aIsKinematic)
    {
        return true;
    }

    if (!isSame || GetTickCount64() - frozen.frozenAt > kFreezeTime)
    {
        g_frozenBodies.erase(found);
    }

    return false;
}

// What is known about the body a raycast has hit
struct Body
{
    // True if the body can be carried: the physics simulates it and its proxy type is not excluded, or it is one
    // the library has frozen
    bool isLoose = false;

    // True if the library has frozen it and it is still frozen
    bool isFrozen = false;

    int8_t kind = 0;
    RED4ext::Vector3 place{};
    float mass = 0.0f;

    // Rotation quaternion (x, y, z, w), if known
    bool hasTurn = false;
    float turn[4] = {};

    // World-space bounding box (min corner and max corner), if it was requested and is known
    bool hasBox = false;
    float boxMin[3] = {};
    float boxMax[3] = {};
};

// Proxy types that are never touched, whatever their bodies are: character controllers, ragdolls, particle systems,
// triggers and cloth
bool IsKindLeftAlone(int8_t aKind)
{
    using RED4ext::physics::ProxyType;

    switch (static_cast<ProxyType>(aKind))
    {
    case ProxyType::Invalid:
    case ProxyType::CharacterController:
    case ProxyType::ParticleSystem:
    case ProxyType::Trigger:
    case ProxyType::Cloth:
    case ProxyType::Ragdoll:
        return true;
    default:
        return false;
    }
}

// Returns true if the four floats are a rotation, i.e. a quaternion of roughly unit length
bool IsTurnOfBody(const float* aNumbers)
{
    const float length = aNumbers[0] * aNumbers[0] + aNumbers[1] * aNumbers[1] + aNumbers[2] * aNumbers[2] +
                         aNumbers[3] * aNumbers[3];

    return std::isfinite(length) && length > 0.9f && length < 1.1f;
}

// Returns true if the eight floats are a plausible bounding box (min corner, then max corner): finite, not inverted,
// and no larger than kMaxBodySize along any axis
bool IsBoxOfBody(const float* aNumbers)
{
    for (int axis = 0; axis < 3; axis++)
    {
        const float least = aNumbers[axis];
        const float greatest = aNumbers[4 + axis];

        if (!std::isfinite(least) || !std::isfinite(greatest) || greatest < least ||
            greatest - least > kMaxBodySize)
        {
            return false;
        }
    }

    return true;
}

// Queries the game about the body a raycast has hit. A reference to the proxy is held for the duration, the same
// way the game does it.
Body ReadBody(const RED4ext::physics::TraceResult& aTrace, bool aIsBoxAsked = false)
{
    Body body{};
    void* const proxies = g_canMoveBodies ? *g_physicsProxies : nullptr;

    if (!proxies || !g_isProxyThere(proxies, aTrace.proxyID))
    {
        return body;
    }

    TakenProxy taken{};

    g_takeProxy(proxies, &taken, aTrace.proxyID);

    if (taken.proxy)
    {
        const auto getState =
            reinterpret_cast<GetProxyState_t>((*reinterpret_cast<void***>(taken.proxy))[kProxyGetState]);
        const uint32_t index = aTrace.actorIndex;

        // The game writes at most 32 bytes for a value
        alignas(16) uint8_t isKinematic[32] = {1};
        alignas(16) float place[8] = {};
        alignas(16) float mass[8] = {};

        std::memcpy(&body.kind, static_cast<const uint8_t*>(taken.proxy) + kProxyKind, sizeof(int8_t));

        // If the types differ, the proxy id has been reused: the object the ray hit is gone and this is a new one
        const bool isBody = body.kind == static_cast<int8_t>(aTrace.proxyType) && !IsKindLeftAlone(body.kind) &&
                            getState(taken.proxy, index, 0, kStateIsKinematic, isKinematic, sizeof(bool)) &&
                            getState(taken.proxy, index, 0, kStatePosition, place, sizeof(RED4ext::Vector3)) &&
                            getState(taken.proxy, index, 0, kStateMass, mass, sizeof(float)) &&
                            std::isfinite(place[0]) && std::isfinite(place[1]) && std::isfinite(place[2]) &&
                            std::isfinite(mass[0]) && mass[0] > 0.0f;

        // A kinematic body is a door, an elevator or the like, unless it is a prop the library has frozen
        body.isFrozen = isBody && IsFrozenBody(aTrace.proxyID, index, mass[0], isKinematic[0] != 0);
        body.isLoose = isBody && (isKinematic[0] == 0 || body.isFrozen);
        body.place = RED4ext::Vector3{place[0], place[1], place[2]};
        body.mass = mass[0];

        if (body.isLoose)
        {
            alignas(16) float turn[8] = {};
            alignas(16) float box[8] = {};

            if (getState(taken.proxy, index, 0, kStateRotation, turn, sizeof(RED4ext::Quaternion)) &&
                IsTurnOfBody(turn))
            {
                body.hasTurn = true;
                std::memcpy(body.turn, turn, sizeof(body.turn));
            }

            if (aIsBoxAsked && getState(taken.proxy, index, 0, kStateBounds, box, sizeof(RED4ext::Box)) &&
                IsBoxOfBody(box))
            {
                body.hasBox = true;
                std::memcpy(body.boxMin, box, sizeof(body.boxMin));
                std::memcpy(body.boxMax, box + 4, sizeof(body.boxMax));
            }
        }
    }

    GiveProxy(&taken);

    return body;
}

// Writes a prop's details to the log, unless it is the prop that was logged last
void LogBody(const RED4ext::physics::TraceResult& aTrace, const Body& aBody)
{
    const uint64_t key = (static_cast<uint64_t>(aTrace.proxyID) << 32) | (aTrace.actorIndex << 2) |
                         (aBody.isFrozen ? 2u : 0u) | (aBody.isLoose ? 1u : 0u);

    if (!g_sdk || g_bodyLogLines <= 0 || key == g_loggedBody)
    {
        return;
    }

    g_loggedBody = key;
    g_bodyLogLines--;

    g_sdk->logger->DebugF(g_handle,
                          "Prop: proxy %u of type %d (raycast: type %d, simulation type %d), body %u, %.1f kg "
                          "at (%.1f, %.1f, %.1f), rotation (%.3f, %.3f, %.3f, %.3f) %s; it %s be carried%s.",
                          aTrace.proxyID, aBody.kind, static_cast<int>(aTrace.proxyType),
                          static_cast<int>(aTrace.simulationType), aTrace.actorIndex, aBody.mass, aBody.place.X,
                          aBody.place.Y, aBody.place.Z, aBody.turn[0], aBody.turn[1], aBody.turn[2], aBody.turn[3],
                          aBody.hasTurn ? "known" : "unknown", aBody.isLoose ? "can" : "can't",
                          aBody.isFrozen ? " and is frozen" : "");
}

// Writes a prop's bounding box to the log, a limited number of times
void LogBox(const RED4ext::physics::TraceResult& aTrace, const Body& aBody)
{
    static int32_t lines = 10;

    if (!g_sdk || lines <= 0)
    {
        return;
    }

    lines--;

    g_sdk->logger->DebugF(g_handle, "Bounding box of proxy %u, body %u: %s, (%.1f, %.1f, %.1f) to (%.1f, %.1f, %.1f).",
                          aTrace.proxyID, aTrace.actorIndex, aBody.hasBox ? "known" : "unknown", aBody.boxMin[0],
                          aBody.boxMin[1], aBody.boxMin[2], aBody.boxMax[0], aBody.boxMax[1], aBody.boxMax[2]);
}

// Changes one state value of a body, the same way the game does it
void SetBodyState(const RED4ext::physics::TraceResult& aTrace, uint32_t aWhat, const void* aValue, uint32_t aSize)
{
    OpenedProxy opened{};

    g_openProxy(&opened, aTrace.proxyID);
    g_setProxyState(opened.id, opened.queue, opened.block, aTrace.actorIndex, 0, aWhat, aValue, aSize, 0);
    CloseProxy(&opened);
}

// Sets one of a body's velocities
void SetBodyState(const RED4ext::physics::TraceResult& aTrace, uint32_t aWhat, const RED4ext::Vector3& aValue)
{
    SetBodyState(aTrace, aWhat, &aValue, sizeof(RED4ext::Vector3));
}

// Makes a body kinematic (it then stays where it is), or hands it back to the physics
void SetBodyKinematic(const RED4ext::physics::TraceResult& aTrace, bool aIsKinematic)
{
    // The game reads a single byte; the rest is padding in case it copies the value before using it
    alignas(16) const uint8_t value[16] = {static_cast<uint8_t>(aIsKinematic ? 1 : 0)};

    SetBodyState(aTrace, kStateIsKinematic, value, sizeof(bool));
}

// MenuModGetBodyPlace(trace: physicsTraceResult) -> Vector4
//
// Returns the current world position of the prop a script raycast has hit (the trace comes from
// SpatialQueriesSystem.SyncRaycastByCollisionGroup), with its mass in kilograms in W. W is 0 if the prop cannot be
// carried: the physics does not simulate the body, the object no longer exists, it is a person, or props cannot
// be moved at all (see MenuModCanMoveBodies).
void GetBodyPlace(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, RED4ext::Vector4* aOut,
                  const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::physics::TraceResult trace{};

    RED4ext::GetParameter(aFrame, &trace);

    aFrame->code++; // skip ParamEnd

    const Body body = ReadBody(trace);

    LogBody(trace, body);

    if (aOut)
    {
        *aOut = RED4ext::Vector4{body.place.X, body.place.Y, body.place.Z, body.isLoose ? body.mass : 0.0f};
    }
}

// MenuModGetBodyTurn(trace: physicsTraceResult) -> Quaternion
//
// Returns the current rotation of the prop a script raycast has hit. All four components are 0 if the prop cannot
// be carried (see MenuModGetBodyPlace) or the game does not report a rotation.
void GetBodyTurn(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, RED4ext::Quaternion* aOut,
                 const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::physics::TraceResult trace{};

    RED4ext::GetParameter(aFrame, &trace);

    aFrame->code++; // skip ParamEnd

    const Body body = ReadBody(trace);

    if (aOut)
    {
        aOut->i = body.hasTurn ? body.turn[0] : 0.0f;
        aOut->j = body.hasTurn ? body.turn[1] : 0.0f;
        aOut->k = body.hasTurn ? body.turn[2] : 0.0f;
        aOut->r = body.hasTurn ? body.turn[3] : 0.0f;
    }
}

// MenuModGetBodyBox(trace: physicsTraceResult) -> Box
//
// Returns the current world-space axis-aligned bounding box of the prop a script raycast has hit: its min corner
// and its max corner. W of both corners is 1 if the box is known, and 0 if the prop cannot be carried
// (see MenuModGetBodyPlace) or the game does not report a box.
void GetBodyBox(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, RED4ext::Box* aOut,
                const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::physics::TraceResult trace{};

    RED4ext::GetParameter(aFrame, &trace);

    aFrame->code++; // skip ParamEnd

    const Body body = ReadBody(trace, true);

    LogBox(trace, body);

    if (aOut)
    {
        const float isKnown = body.hasBox ? 1.0f : 0.0f;

        aOut->Min = RED4ext::Vector4{body.boxMin[0], body.boxMin[1], body.boxMin[2], isKnown};
        aOut->Max = RED4ext::Vector4{body.boxMax[0], body.boxMax[1], body.boxMax[2], isKnown};
    }
}

// MenuModSetBodyVelocity(trace: physicsTraceResult, linear: Vector4, angular: Vector4, isSpinSet: Bool) -> Bool
//
// Sets the linear velocity, in m/s, of the prop a script raycast has hit. If isSpinSet is true, its angular
// velocity around the world axes, in rad/s, is set as well; otherwise the prop keeps spinning the way it was.
// The physics takes over from there, so the prop falls and collides as usual. Call it every frame to carry a prop,
// or once to throw it. This also releases a prop frozen with MenuModFreezeBody.
//
// Returns false if the prop cannot be carried (see MenuModGetBodyPlace) or a value is not finite.
void SetBodyVelocity(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                     const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::physics::TraceResult trace{};
    RED4ext::Vector4 linear{};
    RED4ext::Vector4 angular{};
    bool isSpinSet = false;

    RED4ext::GetParameter(aFrame, &trace);
    RED4ext::GetParameter(aFrame, &linear);
    RED4ext::GetParameter(aFrame, &angular);
    RED4ext::GetParameter(aFrame, &isSpinSet);

    aFrame->code++; // skip ParamEnd

    const Body body = ReadBody(trace);
    const bool isTaken = IsFinite(linear) && IsFinite(angular) && body.isLoose;

    if (isTaken)
    {
        RED4ext::Vector3 velocity{};

        // The game does not apply a velocity to a kinematic body, so a frozen prop is released first. Its entry
        // is removed later, once the physics is seen to simulate the body again.
        if (body.isFrozen)
        {
            SetBodyKinematic(trace, false);
        }

        WriteLimited(reinterpret_cast<uint8_t*>(&velocity), linear, kMaxBodySpeed);
        SetBodyState(trace, kStateLinearVelocity, velocity);

        if (isSpinSet)
        {
            RED4ext::Vector3 spin{};

            WriteLimited(reinterpret_cast<uint8_t*>(&spin), angular, kMaxBodySpin);
            SetBodyState(trace, kStateAngularVelocity, spin);
        }
    }

    if (aOut)
    {
        *aOut = isTaken;
    }
}

// MenuModFreezeBody(trace: physicsTraceResult) -> Bool
//
// Freezes the prop a script raycast has hit where it is, even in mid-air: its velocities are zeroed and the body
// is made kinematic. Other objects still collide with it. The freeze ends when the prop is given a velocity with
// MenuModSetBodyVelocity. The game recreates a prop when the player comes back from far away, and a recreated prop
// is no longer frozen.
//
// Returns false if the prop cannot be carried (see MenuModGetBodyPlace).
void FreezeBody(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::physics::TraceResult trace{};

    RED4ext::GetParameter(aFrame, &trace);

    aFrame->code++; // skip ParamEnd

    const Body body = ReadBody(trace);

    if (body.isLoose && !body.isFrozen)
    {
        const RED4ext::Vector3 still{};

        // The velocities are zeroed first: the game no longer changes them once the body is kinematic
        SetBodyState(trace, kStateLinearVelocity, still);
        SetBodyState(trace, kStateAngularVelocity, still);
        SetBodyKinematic(trace, true);
        RememberFrozenBody(trace.proxyID, trace.actorIndex, body.mass);

        static int32_t lines = 10;

        if (g_sdk && lines > 0)
        {
            lines--;
            g_sdk->logger->DebugF(g_handle, "Prop frozen: proxy %u, body %u, %.1f kg. %u frozen props are tracked.",
                                  trace.proxyID, trace.actorIndex, body.mass,
                                  static_cast<uint32_t>(g_frozenBodies.size()));
        }
    }

    if (aOut)
    {
        *aOut = body.isLoose;
    }
}

// MenuModCanMoveBodies() -> Bool
//
// Returns true if props can be moved, i.e. all the game functions it relies on were found.
void CanMoveBodies(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                   const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    aFrame->code++; // skip ParamEnd

    if (aOut)
    {
        *aOut = g_canMoveBodies;
    }
}
} // namespace

bool FindBodyFunctions(RED4ext::v1::PluginHandle aHandle, const RED4ext::v1::Sdk* aSdk)
{
    const uintptr_t getProxy = Resolve(aHandle, aSdk, kGetProxyHash);

    g_physicsProxies = FindPhysicsProxies(getProxy);

    if (getProxy && !g_physicsProxies)
    {
        aSdk->logger->DebugF(aHandle, "Game function %u does not contain the expected code.", kGetProxyHash);
    }

    g_isProxyThere = reinterpret_cast<IsProxyThere_t>(Resolve(aHandle, aSdk, kIsProxyThereHash));
    g_takeProxy = reinterpret_cast<TakeProxy_t>(Resolve(aHandle, aSdk, kTakeProxyHash));
    g_dropProxy = reinterpret_cast<DropProxy_t>(Resolve(aHandle, aSdk, kDropProxyHash));
    g_freeProxy = reinterpret_cast<FreeProxy_t>(Resolve(aHandle, aSdk, kFreeProxyHash));
    g_openProxy = reinterpret_cast<OpenProxy_t>(Resolve(aHandle, aSdk, kOpenProxyHash));
    g_commitProxy = reinterpret_cast<CommitProxy_t>(Resolve(aHandle, aSdk, kCommitProxyHash));
    g_setProxyState = reinterpret_cast<SetProxyState_t>(Resolve(aHandle, aSdk, kSetProxyStateHash));

    // Querying and moving a prop takes every one of them, so it is all or nothing
    g_canMoveBodies = g_physicsProxies && g_isProxyThere && g_takeProxy && g_dropProxy && g_freeProxy &&
                      g_openProxy && g_commitProxy && g_setProxyState;

    return g_canMoveBodies;
}

void RegisterBodyFunctions()
{
    auto rtti = RED4ext::CRTTISystem::Get();
    const RED4ext::CBaseFunction::Flags flags = {.isNative = true, .isStatic = true};

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModGetBodyPlace", "MenuModGetBodyPlace", &GetBodyPlace);

        func->flags = flags;
        func->AddParam("physicsTraceResult", "trace");
        func->SetReturnType("Vector4");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModSetBodyVelocity", "MenuModSetBodyVelocity",
                                                     &SetBodyVelocity);

        func->flags = flags;
        func->AddParam("physicsTraceResult", "trace");
        func->AddParam("Vector4", "linear");
        func->AddParam("Vector4", "angular");
        func->AddParam("Bool", "isSpinSet");
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModGetBodyTurn", "MenuModGetBodyTurn", &GetBodyTurn);

        func->flags = flags;
        func->AddParam("physicsTraceResult", "trace");
        func->SetReturnType("Quaternion");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModGetBodyBox", "MenuModGetBodyBox", &GetBodyBox);

        func->flags = flags;
        func->AddParam("physicsTraceResult", "trace");
        func->SetReturnType("Box");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModCanMoveBodies", "MenuModCanMoveBodies", &CanMoveBodies);

        func->flags = flags;
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModFreezeBody", "MenuModFreezeBody", &FreezeBody);

        func->flags = flags;
        func->AddParam("physicsTraceResult", "trace");
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }
}
} // namespace MenuMod
