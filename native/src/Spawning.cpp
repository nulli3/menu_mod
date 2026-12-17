#include "Spawning.hpp"

#include "Common.hpp"

#include <RED4ext/Scripting/Natives/Generated/Quaternion.hpp>
#include <RED4ext/Scripting/Natives/Generated/Vector4.hpp>

// The stub system header uses StaticArray without including it
#include <RED4ext/Containers/StaticArray.hpp>
#include <RED4ext/Scripting/Natives/gameIDynamicEntityIDSystem.hpp>
#include <RED4ext/Scripting/Natives/gameIEntityStubSystem.hpp>
#include <RED4ext/Scripting/Natives/gameIPopulationSystem.hpp>

#include <atomic>
#include <cmath>
#include <cstdint>
#include <mutex>
#include <unordered_map>
#include <utility>

namespace MenuMod
{
namespace
{
// For every entity the game spawns itself it keeps a stub: a short description of the entity that stays around
// while the entity itself is streamed in and out with the distance to the player. The mounting facility (the part
// of the game that seats somebody in a vehicle) asks gameIEntityStubSystem for the stubs of both the passenger and
// the vehicle before it does anything, and waits for as long as one is missing; this was read from the disassembly
// of build 3.0.88.46235. Cyber Engine Tweaks' exEntitySpawner creates an entity without a stub, which is why
// nobody can get into a vehicle spawned with it.
//
// Here an entity is spawned the way the game does it: an id is requested from the game, a stub is created from
// a TweakDB record, and the population system is told to stream the entity in when the player is near. None of it
// is written to a save. The systems are the ones declared in RED4ext.SDK, and are looked up by name. The virtual
// functions called here were checked against the systems' virtual tables in build 3.0.88.65183 (patch 2.51):
// CreateStub at 0x1B0, DeleteStub at 0x1C8 and FindStub at 0x1D0 of the stub system, RegisterEntity at 0x1F0 and
// RemoveEntity at 0x1F8 of the population system, GetNextTransientID at 0x1B0 of the id system.

// Returns a game system, or nullptr while there is no game instance
template<typename T>
T* GetGameSystem()
{
    const auto engine = RED4ext::CGameEngine::Get();

    if (!engine || !engine->framework || !engine->framework->gameInstance)
    {
        return nullptr;
    }

    const auto type = RED4ext::CRTTISystem::Get()->GetClass(T::NAME);

    return type ? static_cast<T*>(engine->framework->gameInstance->GetSystem(type)) : nullptr;
}

// An entity the library has spawned
struct Spawned
{
    // The token the game returned for the stub request; held until the stub arrives
    RED4ext::EntityStubTokenPtr token;

    // The stub is owned by whoever requested it, and is handed back to the game to remove the entity
    RED4ext::UniquePtr<RED4ext::EntityStub> stub;

    // Set if removal was requested before the stub arrived
    bool isRemoved = false;
};

// The game may deliver a stub on a different thread from the one that runs the Lua code
std::mutex g_spawnMutex;

// Everything the library has spawned, by entity id. Guarded by g_spawnMutex.
std::unordered_map<uint64_t, Spawned> g_spawned;

// How many more lines about spawning may be written to the log
std::atomic<int32_t> g_spawnLines{40};

bool TakeSpawnLine()
{
    return g_sdk && g_spawnLines.fetch_sub(1) > 0;
}

// Callback of a stub request: the game calls it once the stub has been created, or has failed to be. On success
// the entity itself is requested; the game streams it in when the player is close enough to see it.
void OnStubMade(uint64_t aId, RED4ext::game::IEntityStubSystem* aStubs, RED4ext::game::IPopulationSystem* aPopulation,
                RED4ext::EntityStubTokenPtr& aToken)
{
    const bool isMade = aToken.instance && aToken->status == RED4ext::EntityStubStatus::Created;
    RED4ext::UniquePtr<RED4ext::EntityStub> stub;
    bool isWanted = false;

    if (isMade)
    {
        // The stub is taken out of the token: one left there would be freed along with the token while the game
        // still refers to it
        stub = aToken->ExtractStub();
    }

    {
        std::lock_guard lock(g_spawnMutex);
        const auto spawned = g_spawned.find(aId);

        if (spawned != g_spawned.end())
        {
            if (isMade && !spawned->second.isRemoved)
            {
                spawned->second.stub = std::move(stub);
                spawned->second.token = {};
                isWanted = true;
            }
            else
            {
                g_spawned.erase(spawned);
            }
        }
    }

    if (!isMade)
    {
        if (TakeSpawnLine())
        {
            g_sdk->logger->DebugF(g_handle, "The stub of entity %llu was not created: status %d.", aId,
                                  aToken.instance ? static_cast<int32_t>(aToken->status) : -1);
        }

        return;
    }

    if (!isWanted)
    {
        // Nobody is waiting for it anymore, so it is handed back
        aStubs->DeleteStub(std::move(stub));

        return;
    }

    RED4ext::PopulationEntityRegisterRequest request{};

    request.entityID.hash = aId;
    request.spawnInView = true;

    const bool isRegistered = aPopulation->RegisterEntity(request);

    if (TakeSpawnLine())
    {
        g_sdk->logger->DebugF(g_handle, "The stub of entity %llu was created; the population system %s the entity.",
                              aId, isRegistered ? "accepted" : "rejected");
    }
}

// Spawns an entity (a vehicle or an NPC) from a TweakDB record, rotated by aYaw degrees around the vertical axis.
// Returns its id immediately: the entity itself appears a few frames later and can be found by that id then.
// Returns an empty id if there is no game session or the game does not hand out an id.
RED4ext::ent::EntityID SpawnFromRecord(RED4ext::TweakDBID aRecord, const RED4ext::Vector4& aPosition, float aYaw)
{
    const auto ids = GetGameSystem<RED4ext::game::IDynamicEntityIDSystem>();
    const auto stubs = GetGameSystem<RED4ext::game::IEntityStubSystem>();
    const auto population = GetGameSystem<RED4ext::game::IPopulationSystem>();

    if (!ids || !stubs || !population)
    {
        if (TakeSpawnLine())
        {
            g_sdk->logger->DebugF(g_handle, "Nothing was spawned: %s of the required game systems are available.",
                                  !ids && !stubs && !population ? "none" : "not all");
        }

        return {};
    }

    const RED4ext::ent::EntityID id = ids->GetNextTransientID();

    if (id.hash == 0)
    {
        if (TakeSpawnLine())
        {
            g_sdk->logger->DebugF(g_handle, "Nothing was spawned: the game did not issue an entity id.");
        }

        return {};
    }

    const float halfTurn = aYaw * 3.14159265f / 360.0f;
    RED4ext::Quaternion turn{};

    turn.i = 0.0f;
    turn.j = 0.0f;
    turn.k = std::sin(halfTurn);
    turn.r = std::cos(halfTurn);

    {
        std::lock_guard lock(g_spawnMutex);

        g_spawned.try_emplace(id.hash);
    }

    RED4ext::EntityStubCreateRequest request(id, aPosition, turn, aRecord);
    const uint64_t hash = id.hash;

    RED4ext::EntityStubTokenPtr token =
        stubs->CreateStub(request, [hash, stubs, population](RED4ext::EntityStubTokenPtr& aToken) {
            OnStubMade(hash, stubs, population, aToken);
        });

    {
        std::lock_guard lock(g_spawnMutex);
        const auto spawned = g_spawned.find(hash);

        // The stub may have arrived already, in which case the token is not needed
        if (spawned != g_spawned.end() && !spawned->second.stub)
        {
            spawned->second.token = token;
        }
    }

    if (TakeSpawnLine())
    {
        g_sdk->logger->DebugF(g_handle, "Stub requested: entity %llu, record %llu, at (%.1f, %.1f, %.1f).", hash,
                              static_cast<uint64_t>(aRecord.value), aPosition.X, aPosition.Y, aPosition.Z);
    }

    return id;
}

// MenuModSpawnRecord(record: TweakDBID, position: Vector4, yaw: Float) -> entEntityID
//
// Spawns a vehicle or an NPC from a TweakDB record at the given position, rotated by 'yaw' degrees around
// the vertical axis (see SpawnFromRecord). The game keeps a stub for it, so a vehicle spawned this way can be
// entered. The entity is not written to a save.
//
// Returns the id of the entity; the entity itself appears a few frames later. The id is empty if nothing was
// spawned.
void SpawnRecord(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, RED4ext::ent::EntityID* aOut,
                 const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::TweakDBID record{};
    RED4ext::Vector4 position{};
    float yaw = 0.0f;

    RED4ext::GetParameter(aFrame, &record);
    RED4ext::GetParameter(aFrame, &position);
    RED4ext::GetParameter(aFrame, &yaw);

    aFrame->code++; // skip ParamEnd

    RED4ext::ent::EntityID id{};

    if (IsFinite(position) && std::isfinite(yaw))
    {
        id = SpawnFromRecord(record, position, yaw);
    }

    if (aOut)
    {
        *aOut = id;
    }
}

// MenuModDespawn(id: entEntityID) -> Bool
//
// Removes an entity spawned with MenuModSpawnRecord: the entity is despawned and its stub is handed back to the game.
//
// Returns false if the id was not issued by the library or there is no game session.
void Despawn(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut, const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::ent::EntityID id{};

    RED4ext::GetParameter(aFrame, &id);

    aFrame->code++; // skip ParamEnd

    const auto stubs = GetGameSystem<RED4ext::game::IEntityStubSystem>();
    const auto population = GetGameSystem<RED4ext::game::IPopulationSystem>();
    RED4ext::UniquePtr<RED4ext::EntityStub> stub;
    bool isDone = false;

    if (stubs && population)
    {
        std::lock_guard lock(g_spawnMutex);
        const auto spawned = g_spawned.find(id.hash);

        if (spawned != g_spawned.end())
        {
            isDone = true;

            if (spawned->second.stub)
            {
                stub = std::move(spawned->second.stub);
                g_spawned.erase(spawned);
            }
            else
            {
                // The stub has not arrived yet: it is handed back when it does (see OnStubMade)
                spawned->second.isRemoved = true;
            }
        }
    }

    if (stub)
    {
        if (stubs->FindStub(id) == stub.GetPtr())
        {
            // An id issued by the game fits into the 32 bits the population system takes
            population->RemoveEntity(static_cast<uint32_t>(id.hash), 0);
            stubs->DeleteStub(std::move(stub));
        }
        else
        {
            // The population system removes an entity through its stub without checking that there is one.
            // The game no longer knows this stub: a save was loaded and the library was not told. The stub is
            // left alone, the same way MenuModForgetSpawned leaves it.
            static_cast<void>(stub.Release());
            isDone = false;
        }
    }

    if (aOut)
    {
        *aOut = isDone;
    }
}

// MenuModHasStub(id: entEntityID) -> Bool
//
// Returns true if the game keeps a stub for the entity. A vehicle can only be entered if it does.
void HasStub(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut, const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::ent::EntityID id{};

    RED4ext::GetParameter(aFrame, &id);

    aFrame->code++; // skip ParamEnd

    const auto stubs = GetGameSystem<RED4ext::game::IEntityStubSystem>();

    if (aOut)
    {
        *aOut = stubs && id.hash != 0 && stubs->FindStub(id) != nullptr;
    }
}

// MenuModForgetSpawned() -> Int32
//
// Drops the library's record of everything spawned with MenuModSpawnRecord and returns how many entities that was.
// Call it when a save is loaded: none of them exist in the loaded game, and the systems that created their stubs
// are gone, so the stubs cannot be handed back to anything and are deliberately not freed (a few hundred bytes
// each).
void ForgetSpawned(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, int32_t* aOut,
                   const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    aFrame->code++; // skip ParamEnd

    int32_t count = 0;

    {
        std::lock_guard lock(g_spawnMutex);

        count = static_cast<int32_t>(g_spawned.size());

        for (auto& entry : g_spawned)
        {
            static_cast<void>(entry.second.stub.Release());
        }

        g_spawned.clear();
    }

    if (aOut)
    {
        *aOut = count;
    }
}
} // namespace

void RegisterSpawnFunctions()
{
    auto rtti = RED4ext::CRTTISystem::Get();
    const RED4ext::CBaseFunction::Flags flags = {.isNative = true, .isStatic = true};

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModSpawnRecord", "MenuModSpawnRecord", &SpawnRecord);

        func->flags = flags;
        func->AddParam("TweakDBID", "record");
        func->AddParam("Vector4", "position");
        func->AddParam("Float", "yaw");
        func->SetReturnType("entEntityID");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModDespawn", "MenuModDespawn", &Despawn);

        func->flags = flags;
        func->AddParam("entEntityID", "id");
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModHasStub", "MenuModHasStub", &HasStub);

        func->flags = flags;
        func->AddParam("entEntityID", "id");
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModForgetSpawned", "MenuModForgetSpawned",
                                                     &ForgetSpawned);

        func->flags = flags;
        func->SetReturnType("Int32");
        rtti->RegisterFunction(func);
    }
}
} // namespace MenuMod
