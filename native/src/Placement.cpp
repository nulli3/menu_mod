#include "Placement.hpp"

#include "Common.hpp"

#include <RED4ext/Scripting/Natives/Generated/Quaternion.hpp>
#include <RED4ext/Scripting/Natives/Generated/Vector4.hpp>
#include <RED4ext/Scripting/Natives/Generated/WorldTransform.hpp>
#include <RED4ext/Scripting/Natives/entEntity.hpp>

#include <cmath>
#include <cstdint>

namespace MenuMod
{
namespace
{
// void (ent::IPlacedComponent*, const WorldTransform&): sets the world transform of a placed component. Every
// entity has one such component that the rest of it is attached to (ent::Entity::transformComponent). Read from
// the disassembly of build 3.0.88.65183 (patch 2.51): the function compares the new transform with the one
// the component has, stores it and notifies whatever is attached to the component. The physics is not involved:
// a body it simulates carries on from wherever that body is, so this is only for entities the physics does not move.
constexpr uint32_t kSetPlacedTransformHash = 1828854026u;

// The game stores a world position as fixed-point numbers, 131072 units to a meter, which limits how far from
// the world origin a position can be. Positions further away than this, in meters, are rejected.
constexpr float kMaxWorldPlace = 16000.0f;

using SetPlacedTransform_t = void (*)(RED4ext::ent::IPlacedComponent* aComponent,
                                      const RED4ext::WorldTransform* aTransform);

// Null if RED4ext cannot resolve the function in this game build: entities cannot be placed then
SetPlacedTransform_t g_setPlacedTransform = nullptr;

bool IsEntity(RED4ext::IScriptable* aObject)
{
    static RED4ext::CClass* const entityClass = RED4ext::CRTTISystem::Get()->GetClass("entEntity");

    return entityClass && aObject->GetType()->IsA(entityClass);
}

// MenuModSetEntityTransform(entity: IScriptable, position: Vector4, orientation: Quaternion) -> Bool
//
// Moves an entity to the given world position and rotation (see kSetPlacedTransformHash). Call it every frame
// to carry an entity.
//
// Returns false if the game function it relies on was not found, the object is not an entity or has no transform
// component, or a value is not finite or out of range.
void SetEntityTransform(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                        const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::Handle<RED4ext::IScriptable> object;
    RED4ext::Vector4 position{};
    RED4ext::Quaternion orientation{};

    RED4ext::GetParameter(aFrame, &object);
    RED4ext::GetParameter(aFrame, &position);
    RED4ext::GetParameter(aFrame, &orientation);

    aFrame->code++; // skip ParamEnd

    bool isDone = false;

    if (g_setPlacedTransform && object && IsEntity(object.GetPtr()) && IsFinite(position) &&
        std::abs(position.X) < kMaxWorldPlace && std::abs(position.Y) < kMaxWorldPlace &&
        std::abs(position.Z) < kMaxWorldPlace)
    {
        auto* const entity = static_cast<RED4ext::ent::Entity*>(object.GetPtr());
        RED4ext::ent::IPlacedComponent* const component = entity->transformComponent;
        const float length = std::sqrt(orientation.i * orientation.i + orientation.j * orientation.j +
                                       orientation.k * orientation.k + orientation.r * orientation.r);
        const bool isTurn = std::isfinite(length) && length > 0.5f && length < 2.0f;

        static int32_t lines = 10;

        if (g_sdk && lines > 0)
        {
            lines--;
            g_sdk->logger->DebugF(g_handle, "Placing an entity: %s, %s, rotation is %s.",
                                  object->GetType()->GetName().ToString(),
                                  component ? "has a transform component" : "no transform component",
                                  isTurn ? "valid" : "not valid");
        }

        if (component && isTurn)
        {
            RED4ext::WorldTransform transform{};

            transform.Position = RED4ext::WorldPosition(position);
            transform.Orientation.i = orientation.i / length;
            transform.Orientation.j = orientation.j / length;
            transform.Orientation.k = orientation.k / length;
            transform.Orientation.r = orientation.r / length;

            g_setPlacedTransform(component, &transform);
            isDone = true;
        }
    }

    if (aOut)
    {
        *aOut = isDone;
    }
}

// MenuModCanPlaceEntities() -> Bool
//
// Returns true if entities can be placed, i.e. the game function it relies on was found.
void CanPlaceEntities(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                      const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    aFrame->code++; // skip ParamEnd

    if (aOut)
    {
        *aOut = g_setPlacedTransform != nullptr;
    }
}
} // namespace

bool FindPlacementFunctions(RED4ext::v1::PluginHandle aHandle, const RED4ext::v1::Sdk* aSdk)
{
    g_setPlacedTransform = reinterpret_cast<SetPlacedTransform_t>(Resolve(aHandle, aSdk, kSetPlacedTransformHash));

    return g_setPlacedTransform != nullptr;
}

void RegisterPlacementFunctions()
{
    auto rtti = RED4ext::CRTTISystem::Get();
    const RED4ext::CBaseFunction::Flags flags = {.isNative = true, .isStatic = true};

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModSetEntityTransform", "MenuModSetEntityTransform",
                                                     &SetEntityTransform);

        func->flags = flags;
        func->AddParam("handle:IScriptable", "entity");
        func->AddParam("Vector4", "position");
        func->AddParam("Quaternion", "orientation");
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModCanPlaceEntities", "MenuModCanPlaceEntities",
                                                     &CanPlaceEntities);

        func->flags = flags;
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }
}
} // namespace MenuMod
