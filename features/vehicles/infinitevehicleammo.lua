require 'features';
require 'utils/vehicle';

local feature = NewFeature("infinitevehicleammo", "Infinite vehicle ammo");

feature.group = "Driving";

feature.description = {
    "Guns mounted on the vehicle you are in never run dry, so they do not stop to reload.",
    "It is about the guns only: rockets have a switch of their own."
};

feature.needsEnabling = true;

-- A vehicle keeps an ammo counter of its own for each mounted gun, apart from the magazine of the gun's weapon
-- object. A shot takes one round from both, the HUD shows the vehicle's counter (UI_ActiveVehicleData.
-- MountedPowerWeaponAmmo), and the vehicle starts its 5 s reload when that counter is at zero. Nothing done to the
-- weapon object alone reaches the counter: with NumShotsToFire at zero, and with the magazine refilled by StartReload
-- followed by StopReload, the guns still stopped after 50 rounds.
--
-- The vehicle's weapon update completes a reload when the weapon object is flagged as reloading and the vehicle's
-- reload timer is not running: it calls StopReload on the weapon and sets its counter to the weapon's
-- MagazineCapacity. The timer only runs during a reload the vehicle has started itself. So StartReload alone, called
-- on the weapon object, makes the vehicle complete a reload on its next update, which fills the counter and the
-- magazine. This was read in the game's native code (the armed car's per-weapon update and the functions it calls
-- for a reload) and then seen working in the game.

-- A gun is refilled when its magazine is at this share of the capacity or below
local refillLevel = 0.5;

-- Seconds after which a refill is asked for again, when the gun went on firing and the magazine was not filled
local refillRetryTime = 0.5;

---A vehicle weapon which was seen already
---@class VehicleWeapon
---@field isGun boolean False for the missile launcher, which is left alone
---@field askedAt number? When a refill was asked for and not seen in the magazine yet, on the feature's clock
---@field askedCount number? What the magazine had then

---By the hash of the weapon's entity ID
---@type table<string, VehicleWeapon>
local weapons = {};

---Seconds the feature has been updated for
local clock = 0;

---Has the vehicle refill a gun whose magazine is low
---@param weapon WeaponObject
---@param known VehicleWeapon
local function KeepFilled(weapon, known)
    local count = WeaponObject.GetMagazineAmmoCount(weapon);

    if known.askedAt then
        if count > known.askedCount then
            known.askedAt, known.askedCount = nil, nil;
        elseif count == known.askedCount or clock - known.askedAt < refillRetryTime then
            -- The vehicle has not updated the gun yet: the game may be paused
            return;
        end
    end

    if count > WeaponObject.GetMagazineCapacity(weapon) * refillLevel then
        return;
    end

    -- No StopReload here: the vehicle has to find the weapon reloading to refill its own counter
    weapon:StartReload();
    known.askedAt, known.askedCount = clock, count;
end

local function ForgetWeapons()
    weapons = {};
end

feature.onUpdate = function (_, deltaTime)
    clock = clock + deltaTime;

    local vehicle = GetPlayerVehicle();

    if not vehicle then
        return;
    end

    -- Only the selected weapons are active, and only while they are drawn: the guns or the missile launcher
    for _, weapon in ipairs(vehicle:GetActiveWeapons()) do
        local key = tostring(weapon:GetEntityID().hash);
        local known = weapons[key];

        if not known then
            local weaponType = WeaponObject.GetWeaponType(weapon:GetItemID()).value;

            known = { isGun = weaponType ~= "Wea_VehicleMissileLauncher" };
            weapons[key] = known;
        end

        if known.isGun then
            KeepFilled(weapon, known);
        end
    end
end

-- Nothing is left on the guns: a reload which was started is completed by the vehicle
feature.onDisable = ForgetWeapons;

-- The weapons of the previous session are gone with it
feature.onSessionStart = ForgetWeapons;

RegisterFeature("Vehicles", feature);
