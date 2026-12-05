---What the spawn menu (features/sandbox/spawnmenu.lua) has made and has not taken away, the last one at the end.
---The spawn menu keeps the list; the gravity gun reads it, to move the things the physics of the game does not.

---@class SpawnedThing
---@field entry SpawnEntry
---@field kind SpawnKind
---@field id EntityID What the game has given for it
---@field askedAt number When it was asked for, on the clock of the spawn menu
---@field foundAt number? When the game has first had the entity
---@field x number? Where a prop was when it was woken up
---@field y number?
---@field z number?
---@field wakeAt number? When a prop is woken up once more, if it has not moved by then
---@field unmountAskedAt number? When the player was asked to be unmounted from a vehicle which is to be despawned
---@field playerLeftAt number? When the player was first seen out of that vehicle

---@type SpawnedThing[]
SpawnedThings = {};

---Empties the list. The table stays the same one: the others keep it.
function ForgetSpawnedThings()
    for index = #SpawnedThings, 1, -1 do
        SpawnedThings[index] = nil;
    end
end
