// Vehicles: setting a vehicle's velocity, detaching it from traffic and freezing it in place.
// Script functions: MenuModSetVehicleVelocity, MenuModCanMoveVehicles, MenuModLeaveTraffic, MenuModFreezeVehicle.
// See Vehicles.cpp for how it works.

#pragma once

#include <RED4ext/RED4ext.hpp>

namespace MenuMod
{
// Which vehicle features are available in the running game build
struct VehicleAbilities
{
    // A vehicle's velocity can be set (MenuModSetVehicleVelocity)
    bool canMove = false;

    // A vehicle can be detached from traffic (MenuModLeaveTraffic)
    bool canLeaveTraffic = false;

    // A vehicle can be frozen in place (MenuModFreezeVehicle)
    bool canFreeze = false;
};

// Resolves the game functions used for vehicles and returns which features are available as a result
VehicleAbilities FindVehicleFunctions(RED4ext::v1::PluginHandle aHandle, const RED4ext::v1::Sdk* aSdk);

// Registers this part's script functions with the game
void RegisterVehicleFunctions();
} // namespace MenuMod
