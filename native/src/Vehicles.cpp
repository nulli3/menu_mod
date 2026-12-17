#include "Vehicles.hpp"

#include "Common.hpp"

#include <RED4ext/Scripting/Natives/Generated/Vector4.hpp>

#include <atomic>
#include <cmath>
#include <cstdint>
#include <cstring>

namespace MenuMod
{
namespace
{
// vehicle::BaseObject::ForceEnablePhysics: makes the physics simulate a vehicle again, whatever was suppressing it
// (the vehicle is parked, asleep, driven by traffic and so on). The game calls it when a vehicle gets a driver,
// for example.
constexpr uint32_t kEnableVehiclePhysicsHash = 2793083181u;

// bool (vehicle::BaseObject*): detaches a vehicle from traffic. A traffic vehicle is driven along its lane by
// the crowd system (game::ICommunitySystem) and does not follow a velocity it is given, even after
// ForceEnablePhysics. This function makes that system release the vehicle and hands it over to the physics.
// The game calls it for a vehicle that is about to be driven anywhere other than along a lane. It has no name
// in the address list; it was found in build 3.0.88.46235 (patch 2.5), where the vehicle driving tasks call it,
// and is unchanged in build 3.0.88.65183 (patch 2.51).
constexpr uint32_t kLeaveTrafficHash = 2725384453u;

// void (vehicle::BaseObject*, why, isMoved): sets or clears one reason for the physics not to simulate a vehicle.
// Each bit of 'why' is one such reason (parked, asleep, driven by traffic and so on); isMoved = true clears
// the bit, false sets it. The vehicle is simulated only while no bit is set, and ForceEnablePhysics calls this
// function for every bit there is. It has no name in the address list; it was found in build 3.0.88.46235
// (patch 2.5), where the script method VehicleObject.PhysicsWakeUp is this function called with the 'asleep' bit,
// and works the same way in build 3.0.88.65183 (patch 2.51).
constexpr uint32_t kToggleVehiclePhysicsHash = 2592348558u;

// The 'held by a quest or a scene' bit. Only a quest clears it again, and a vehicle with this bit set is not moved
// by anything that runs into it. The script method VehicleObject.IsInQuestOrScenePhysicsState reads this bit,
// and quests set it through the function above.
constexpr uint32_t kVehicleKeptByQuest = 0x80;

// Offsets into a vehicle (vehicle::BaseObject) and into its physics rigid body, read from the disassembly of build
// 3.0.88.65183 (patch 2.51): from the function above, and from the one that advances the body on every physics
// step (it adds accumulated impulses to the velocity and stops a body that is faster than 100 m/s).
//  - vehicle: the pointer through which the traffic function reaches the game's systems (kVehicleGame), the bit
//    mask of reasons it is not simulated (kVehiclePhysicsState, zero while it is simulated), its physics object
//    (kVehiclePhysics), which holds the timer that puts it to sleep (kPhysicsSleepTimer), and its rigid body
//    (kVehicleBody);
//  - body: linear velocity in m/s, angular velocity around the world axes in rad/s, inverse mass and mass.
constexpr size_t kVehicleGame = 0xC0;
constexpr size_t kVehiclePhysicsState = 0x260;
constexpr size_t kVehiclePhysics = 0x2D0;
constexpr size_t kVehicleBody = 0x2D8;
constexpr size_t kPhysicsSleepTimer = 0xA0;
constexpr size_t kBodyVelocity = 0x18;
constexpr size_t kBodyAngularVelocity = 0x24;
constexpr size_t kBodyInverseMass = 0x40;
constexpr size_t kBodyMass = 0x1BC;

// Upper limits for the velocities the library sets on a vehicle, in m/s and rad/s; anything above is scaled down.
// The game stops a body that is faster than 100 m/s, so the linear limit stays just below that.
constexpr float kMaxVehicleSpeed = 95.0f;
constexpr float kMaxVehicleSpin = 30.0f;

using EnableVehiclePhysics_t = void (*)(void* aVehicle);
using LeaveTraffic_t = bool (*)(void* aVehicle);
using ToggleVehiclePhysics_t = void (*)(void* aVehicle, uint32_t aWhy, bool aIsMoved);

// Null if RED4ext cannot resolve the function in this game build: vehicles cannot be moved then
EnableVehiclePhysics_t g_enableVehiclePhysics = nullptr;

// Null if RED4ext cannot resolve the function in this game build: vehicles cannot be frozen then
ToggleVehiclePhysics_t g_toggleVehiclePhysics = nullptr;

// Null if RED4ext cannot resolve the function in this game build: traffic vehicles stay in traffic then
LeaveTraffic_t g_leaveTraffic = nullptr;

// Set once the details of the first vehicle have been written to the log
std::atomic<bool> g_isVehicleLogged = false;

bool IsVehicle(RED4ext::IScriptable* aObject)
{
    static RED4ext::CClass* const vehicleClass = RED4ext::CRTTISystem::Get()->GetClass("vehicleBaseObject");

    return vehicleClass && aObject->GetType()->IsA(vehicleClass);
}

uint32_t GetPhysicsState(const uint8_t* aVehicle)
{
    uint32_t state = 0;

    std::memcpy(&state, aVehicle + kVehiclePhysicsState, sizeof(uint32_t));

    return state;
}

// The physics side of a vehicle
struct VehicleParts
{
    uint8_t* physics = nullptr;
    uint8_t* body = nullptr;
    float mass = 0.0f;
    float inverseMass = 0.0f;

    // True if everything is there and the mass values look like those of a vehicle body. Nothing is written to
    // a body that fails this check.
    bool isBody = false;
};

VehicleParts FindVehicleParts(RED4ext::IScriptable* aVehicle)
{
    VehicleParts parts{};

    if (!IsVehicle(aVehicle))
    {
        return parts;
    }

    uint8_t* const vehicle = reinterpret_cast<uint8_t*>(aVehicle);

    parts.physics = *reinterpret_cast<uint8_t**>(vehicle + kVehiclePhysics);
    parts.body = *reinterpret_cast<uint8_t**>(vehicle + kVehicleBody);

    if (!parts.physics || !parts.body)
    {
        return parts;
    }

    std::memcpy(&parts.mass, parts.body + kBodyMass, sizeof(float));
    std::memcpy(&parts.inverseMass, parts.body + kBodyInverseMass, sizeof(float));

    parts.isBody = std::isfinite(parts.mass) && parts.mass > 1.0f && parts.mass < 1.0e7f &&
                   std::isfinite(parts.inverseMass) && parts.inverseMass >= 0.0f && parts.inverseMass <= 1.0f;

    return parts;
}

// Sets a vehicle's linear and angular velocity. The physics takes over from there (the vehicle falls, hits things
// and gets hit), so the velocity only holds until the next physics step. This also releases a vehicle frozen with
// FreezeVehicle. Returns false if the object is not a vehicle or its physics body does not look valid.
bool MoveVehicle(RED4ext::IScriptable* aVehicle, const RED4ext::Vector4& aLinear, const RED4ext::Vector4& aAngular)
{
    const VehicleParts parts = FindVehicleParts(aVehicle);

    if (!parts.physics || !parts.body)
    {
        return false;
    }

    uint8_t* const vehicle = reinterpret_cast<uint8_t*>(aVehicle);
    uint8_t* const physics = parts.physics;
    uint8_t* const body = parts.body;
    const uint32_t state = GetPhysicsState(vehicle);

    if (!g_isVehicleLogged.exchange(true) && g_sdk)
    {
        g_sdk->logger->DebugF(g_handle, "First vehicle: mass %.1f, inverse mass %g, physics state %u; it %s be moved.",
                              parts.mass, parts.inverseMass, state, parts.isBody ? "can" : "can't");
    }

    if (!parts.isBody)
    {
        return false;
    }

    if (state != 0)
    {
        g_enableVehiclePhysics(vehicle);
    }
    else
    {
        // A vehicle at rest is put to sleep after a while and no longer moves then, so its sleep timer is reset
        const float awake = 1.0f;

        std::memcpy(physics + kPhysicsSleepTimer, &awake, sizeof(float));
    }

    WriteLimited(body + kBodyVelocity, aLinear, kMaxVehicleSpeed);
    WriteLimited(body + kBodyAngularVelocity, aAngular, kMaxVehicleSpin);

    return true;
}

// MenuModSetVehicleVelocity(vehicle: IScriptable, linear: Vector4, angular: Vector4) -> Bool
//
// Sets a vehicle's linear velocity, in m/s, and its angular velocity around the world axes, in rad/s
// (see MoveVehicle). Call it every frame to carry a vehicle, or once to throw it.
//
// Returns false if vehicles cannot be moved (see MenuModCanMoveVehicles), the object is not a vehicle,
// or a value is not finite.
void SetVehicleVelocity(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                        const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::Handle<RED4ext::IScriptable> vehicle;
    RED4ext::Vector4 linear{};
    RED4ext::Vector4 angular{};

    RED4ext::GetParameter(aFrame, &vehicle);
    RED4ext::GetParameter(aFrame, &linear);
    RED4ext::GetParameter(aFrame, &angular);

    aFrame->code++; // skip ParamEnd

    const bool isDone = g_enableVehiclePhysics && vehicle && IsFinite(linear) && IsFinite(angular) &&
                        MoveVehicle(vehicle.GetPtr(), linear, angular);

    if (aOut)
    {
        *aOut = isDone;
    }
}

// Freezes a vehicle where it is, even in mid-air: its velocities are zeroed and the game is told to stop simulating
// it, the same way a quest does it. Other objects still collide with it. The freeze ends when the vehicle is given
// a velocity (see MoveVehicle) or when the game re-enables its physics itself, for example when somebody starts
// to drive it. Returns true on success.
bool FreezeVehicle(RED4ext::IScriptable* aVehicle)
{
    const VehicleParts parts = FindVehicleParts(aVehicle);
    uint8_t* const vehicle = reinterpret_cast<uint8_t*>(aVehicle);

    // The game function notifies other parts of the vehicle, which are only there while the vehicle is in the world
    if (!parts.isBody || !*reinterpret_cast<void**>(vehicle + kVehicleGame))
    {
        return false;
    }

    const uint32_t before = GetPhysicsState(vehicle);
    const float still[3] = {};

    std::memcpy(parts.body + kBodyVelocity, still, sizeof(still));
    std::memcpy(parts.body + kBodyAngularVelocity, still, sizeof(still));

    g_toggleVehiclePhysics(vehicle, kVehicleKeptByQuest, false);

    static int32_t lines = 10;

    if (g_sdk && lines > 0)
    {
        lines--;
        g_sdk->logger->DebugF(g_handle, "Vehicle frozen: mass %.1f, physics state %u -> %u.", parts.mass, before,
                              GetPhysicsState(vehicle));
    }

    return true;
}

// MenuModFreezeVehicle(vehicle: IScriptable) -> Bool
//
// Freezes a vehicle in place (see FreezeVehicle) until it is given a velocity with MenuModSetVehicleVelocity.
//
// Returns false if the game function it relies on was not found or the object is not a vehicle.
void FreezeVehicleNative(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                         const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::Handle<RED4ext::IScriptable> vehicle;

    RED4ext::GetParameter(aFrame, &vehicle);

    aFrame->code++; // skip ParamEnd

    const bool isDone = g_toggleVehiclePhysics && vehicle && FreezeVehicle(vehicle.GetPtr());

    if (aOut)
    {
        *aOut = isDone;
    }
}

// MenuModLeaveTraffic(vehicle: IScriptable) -> Bool
//
// Detaches a vehicle from traffic (see kLeaveTrafficHash), so that it follows the velocity it is given. Call it
// once for a traffic vehicle before setting its velocity, not every frame.
//
// Returns false if the game function it relies on was not found or the object is not a vehicle.
void LeaveTraffic(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                  const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::Handle<RED4ext::IScriptable> object;

    RED4ext::GetParameter(aFrame, &object);

    aFrame->code++; // skip ParamEnd

    bool isDone = false;

    if (g_leaveTraffic && object && IsVehicle(object.GetPtr()))
    {
        uint8_t* const vehicle = reinterpret_cast<uint8_t*>(object.GetPtr());

        // The game function reaches the game's systems through this pointer, which is set while the vehicle
        // is in the world
        if (*reinterpret_cast<void**>(vehicle + kVehicleGame))
        {
            isDone = g_leaveTraffic(vehicle);
        }
    }

    if (aOut)
    {
        *aOut = isDone;
    }
}

// MenuModCanMoveVehicles() -> Bool
//
// Returns true if vehicles can be moved, i.e. the game function it relies on was found.
void CanMoveVehicles(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                     const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    aFrame->code++; // skip ParamEnd

    if (aOut)
    {
        *aOut = g_enableVehiclePhysics != nullptr;
    }
}
} // namespace

VehicleAbilities FindVehicleFunctions(RED4ext::v1::PluginHandle aHandle, const RED4ext::v1::Sdk* aSdk)
{
    g_enableVehiclePhysics =
        reinterpret_cast<EnableVehiclePhysics_t>(Resolve(aHandle, aSdk, kEnableVehiclePhysicsHash));
    g_leaveTraffic = reinterpret_cast<LeaveTraffic_t>(Resolve(aHandle, aSdk, kLeaveTrafficHash));
    g_toggleVehiclePhysics =
        reinterpret_cast<ToggleVehiclePhysics_t>(Resolve(aHandle, aSdk, kToggleVehiclePhysicsHash));

    VehicleAbilities abilities{};

    abilities.canMove = g_enableVehiclePhysics != nullptr;
    abilities.canLeaveTraffic = g_leaveTraffic != nullptr;
    abilities.canFreeze = g_toggleVehiclePhysics != nullptr;

    return abilities;
}

void RegisterVehicleFunctions()
{
    auto rtti = RED4ext::CRTTISystem::Get();
    const RED4ext::CBaseFunction::Flags flags = {.isNative = true, .isStatic = true};

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModSetVehicleVelocity", "MenuModSetVehicleVelocity",
                                                     &SetVehicleVelocity);

        func->flags = flags;
        func->AddParam("handle:IScriptable", "vehicle");
        func->AddParam("Vector4", "linear");
        func->AddParam("Vector4", "angular");
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModCanMoveVehicles", "MenuModCanMoveVehicles",
                                                     &CanMoveVehicles);

        func->flags = flags;
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModLeaveTraffic", "MenuModLeaveTraffic", &LeaveTraffic);

        func->flags = flags;
        func->AddParam("handle:IScriptable", "vehicle");
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModFreezeVehicle", "MenuModFreezeVehicle",
                                                     &FreezeVehicleNative);

        func->flags = flags;
        func->AddParam("handle:IScriptable", "vehicle");
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }
}
} // namespace MenuMod
