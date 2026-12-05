---Native library of the mod: native\ of the repository, which is built to menu_mod.dll and goes to
---'red4ext\plugins\menu_mod' folder of the game. It does what neither Lua nor the scripts of the game can do:
---it turns the view of the player and keeps it still, sets the speed and the turn of a vehicle, takes one from
---the traffic, tells where a loose thing of the world is and sets its speed and turn, and keeps either where it is.
---It makes a vehicle or somebody the way the game makes its own, so the player can get into the vehicle, and puts
---a thing the physics does not move where it is told to be.
---The library is a plugin of RED4ext, which loads it when the game starts, and only when RED4ext is installed,
---so the features which need it have to ask if it is there.

---Version of the library the Lua code is written for: MenuModNativeVersion of the library has to tell this much or more
local neededVersion = 19;

---What the game has said. The library can't appear or go away while the game runs, so it is asked once.
---@type integer|false|nil Nothing while the game was not asked, false when it has no library of the mod
local installedVersion = nil;

---@return integer|false version
local function GetInstalledVersion()
    if installedVersion == nil then
        -- Cyber Engine Tweaks raises an error for a function the game does not have
        local isFound, version = pcall(function ()
            return Game.MenuModNativeVersion();
        end);

        installedVersion = isFound and type(version) == "number" and version or false;

        spdlog.info(string.format("[MenuMod] native library of the mod: %s.",
                                  installedVersion and ("version " .. installedVersion) or "not found"));
    end

    return installedVersion;
end

---@return boolean isReady Tells if the game has the native library of the mod, and it is not older than the mod needs
local function IsReady()
    local version = GetInstalledVersion();

    return version ~= false and version >= neededVersion;
end

---What the library has said about turning the view. It finds the functions of the game it does it through
---when it is loaded, so it is asked once.
---@type boolean?
local isViewTurnable = nil;

---@return boolean isTurnable Tells if the view of the player can be turned (TurnGameView): the game has the library,
---it is not older than the mod needs, and it has found the functions of the game the view is turned through
function IsGameViewTurnable()
    if isViewTurnable == nil then
        isViewTurnable = IsReady() and Game.MenuModCanTurnView() == true;
    end

    return isViewTurnable;
end

---What the library has said about moving vehicles: it is asked once as well
---@type boolean?
local isVehicleMovable = nil;

---@return boolean isMovable Tells if the speed of a vehicle can be set (SetVehicleVelocity): the game has the library,
---it is not older than the mod needs, and it has found the function of the game it needs for that
function IsVehicleMovable()
    if isVehicleMovable == nil then
        isVehicleMovable = IsReady() and Game.MenuModCanMoveVehicles() == true;
    end

    return isVehicleMovable;
end

---What the library has said about moving loose things: it is asked once as well
---@type boolean?
local isBodyMovable = nil;

---@return boolean isMovable Tells if the speed of a loose thing can be set (SetBodyVelocity): the game has
---the library, it is not older than the mod needs, and it has found the functions of the game it needs for that
function IsBodyMovable()
    if isBodyMovable == nil then
        isBodyMovable = IsReady() and Game.MenuModCanMoveBodies() == true;
    end

    return isBodyMovable;
end

---@param what string? What the library does for the feature which asks: "what turns the view" when nothing is given
---@return string text What has to be done to have the library do it, for the menu
function GetModNativeAdvice(what)
    if not GetInstalledVersion() then
        return "The game does not have the native library of the mod: install RED4ext, put menu_mod.dll of the mod "
            .. "into 'red4ext\\plugins\\menu_mod' folder of the game and restart the game.";
    end

    if not IsReady() then
        return "The native library of the mod is older than the rest of it: put menu_mod.dll of the mod into "
            .. "'red4ext\\plugins\\menu_mod' folder of the game and restart the game.";
    end

    return string.format("The native library of the mod has not found %s in this version of the game: "
        .. "it has to be built for it.", what or "what turns the view");
end

---Turns the view of the player by so many degrees: the turn is added to what the game takes for the turn
---of the player on the next frame, so the game does with it all it does with a turn of the mouse. The view turns
---by exactly as much as it is asked for, and shows it on the next frame. A turn which was asked for and not given
---to the game yet is replaced. Should be called only when the view can be turned (IsGameViewTurnable).
---@param camera FPPCameraComponent The first person camera of the player
---@param yaw number Degrees to the left
---@param pitch number Degrees up
---@return boolean isTaken
function TurnGameView(camera, yaw, pitch)
    return Game.MenuModTurnView(camera, yaw, pitch) == true;
end

---Keeps the view of the player still, or lets it go. While it is kept, what the player turns the view by (the mouse
---or a stick) does not reach the game: each call tells what has come since the one before. It has to be called
---on every frame while the view is to stay still: the library lets the view go by itself a moment after the last
---call. Should be called only when the view can be turned (IsGameViewTurnable).
---@param camera FPPCameraComponent The first person camera of the player
---@param isHeld boolean False lets the view go
---@return number yaw What the player has tried to turn the view by, in degrees to the left
---@return number pitch Degrees up
function HoldGameView(camera, isHeld)
    local taken = Game.MenuModHoldView(camera, isHeld);

    if not taken then
        return 0, 0;
    end

    return taken.x, taken.y;
end

---Gives a vehicle the speed and the turn: with no turn given it stops turning. The physics of the game moves
---the vehicle on from there: it falls and hits what is in the way, so the speed is what it has until the next step
---of the physics. The vehicle is woken up when it was parked or asleep, and let go when it was frozen (FreezeVehicle).
---One of the traffic has to be taken from it first (TakeVehicleFromTraffic). Should be called only when vehicles
---can be moved (IsVehicleMovable).
---@param vehicle VehicleObject
---@param x number Meters per second
---@param y number
---@param z number
---@param spinX number? Radians per second around each axis of the world
---@param spinY number?
---@param spinZ number?
---@return boolean isDone False when the library does not take the object for a vehicle
function SetVehicleVelocity(vehicle, x, y, z, spinX, spinY, spinZ)
    return Game.MenuModSetVehicleVelocity(vehicle, Vector4.new(x, y, z, 0),
                                          Vector4.new(spinX or 0, spinY or 0, spinZ or 0, 0)) == true;
end

---Keeps a vehicle where it is, in the air as well: the physics of the game does not move it anymore, the way it is
---with a vehicle a quest keeps, and what runs into it is still stopped by it. It is let go when it is given a speed
---(SetVehicleVelocity), and when the game lets it go itself (somebody starts to drive it, for one). Should be called
---only when vehicles can be moved (IsVehicleMovable).
---@param vehicle VehicleObject
---@return boolean isDone False when the library has not found what does it in this version of the game,
---and when it does not take the object for a vehicle
function FreezeVehicle(vehicle)
    return Game.MenuModFreezeVehicle(vehicle) == true;
end

---Takes a vehicle from the traffic of the game. The game drives a vehicle of the traffic along its lane, and such
---a one does not go where the speed it is given takes it. It is done once for a vehicle, before its speed is set.
---Should be called only when vehicles can be moved (IsVehicleMovable).
---@param vehicle VehicleObject
---@return boolean isDone False when the library has not found what does it in this version of the game,
---and when it does not take the object for a vehicle
function TakeVehicleFromTraffic(vehicle)
    return Game.MenuModLeaveTraffic(vehicle) == true;
end

---A loose thing of the world (a box, a barrel, a bin) is no object for the scripts of the game: it is known by what
---a ray has hit (SpatialQueriesSystem.SyncRaycastByCollisionGroup gives a TraceResult), and the library finds
---the thing of the physics by that. Tells where such a thing is now and what it weighs. Should be called only when
---loose things can be moved (IsBodyMovable).
---@param trace TraceResult What a ray has hit
---@return number? x Where the thing is: nothing when it can't be carried (something the physics does not move
---on its own, a thing which is gone, a person)
---@return number? y
---@return number? z
---@return number? mass Kilograms
function GetBodyPlace(trace)
    local place = Game.MenuModGetBodyPlace(trace);

    if not place or place.w <= 0 then
        return nil, nil, nil, nil;
    end

    return place.x, place.y, place.z, place.w;
end

---Tells how a loose thing is turned now (see utils/quaternion.lua). Should be called only when loose things can
---be moved (IsBodyMovable).
---@param trace TraceResult What a ray has hit
---@return number? x Nothing when it can't be carried (GetBodyPlace), and when the game does not tell
---@return number? y
---@return number? z
---@return number? w
function GetBodyTurn(trace)
    local turn = Game.MenuModGetBodyTurn(trace);

    if not turn or (turn.i == 0 and turn.j == 0 and turn.k == 0 and turn.r == 0) then
        return nil, nil, nil, nil;
    end

    return turn.i, turn.j, turn.k, turn.r;
end

---Tells the box a loose thing is in now: the box goes along the axes of the world, whatever way the thing is turned.
---Should be called only when loose things can be moved (IsBodyMovable).
---@param trace TraceResult What a ray has hit
---@return number? minX The least corner: nothing when the thing can't be carried (GetBodyPlace), and when the game
---does not tell
---@return number? minY
---@return number? minZ
---@return number? maxX The greatest corner
---@return number? maxY
---@return number? maxZ
function GetBodyBox(trace)
    local box = Game.MenuModGetBodyBox(trace);
    local min, max = box and box.Min, box and box.Max;

    if not min or not max or min.w <= 0 then
        return nil, nil, nil, nil, nil, nil;
    end

    return min.x, min.y, min.z, max.x, max.y, max.z;
end

---Keeps a loose thing where it is, in the air as well: the physics of the game does not move it anymore, and what
---runs into it is still stopped by it. It is let go when it is given a speed (SetBodyVelocity). The game makes such
---a thing anew when the player comes back from far away, and it is loose again then. Should be called only when
---loose things can be moved (IsBodyMovable).
---@param trace TraceResult What a ray has hit
---@return boolean isDone False when it can't be carried (GetBodyPlace)
function FreezeBody(trace)
    return Game.MenuModFreezeBody(trace) == true;
end

---Gives a loose thing the speed and, when it is given, the turn: with no turn given it keeps turning the way it did.
---The physics of the game moves it on from there: it falls and hits what is in the way, so the speed is what it has
---until the next step of the physics. A thing which was frozen (FreezeBody) is let go by that. Should be called only
---when loose things can be moved (IsBodyMovable).
---@param trace TraceResult What a ray has hit
---@param x number Meters per second
---@param y number
---@param z number
---@param spinX number? Radians per second around each axis of the world
---@param spinY number?
---@param spinZ number?
---@return boolean isTaken False when it can't be carried (GetBodyPlace)
function SetBodyVelocity(trace, x, y, z, spinX, spinY, spinZ)
    return Game.MenuModSetBodyVelocity(trace, Vector4.new(x, y, z, 0),
                                       Vector4.new(spinX or 0, spinY or 0, spinZ or 0, 0), spinX ~= nil) == true;
end

---What the library has said about putting things in place: it is asked once as well
---@type boolean?
local isEntityPlaceable = nil;

---@return boolean isPlaceable Tells if a thing can be put where it is told to be (SetEntityTransform): the game has
---the library, it is not older than the mod needs, and it has found the function of the game it needs for that
function IsEntityPlaceable()
    if isEntityPlaceable == nil then
        isEntityPlaceable = IsReady() and Game.MenuModCanPlaceEntities() == true;
    end

    return isEntityPlaceable;
end

---Puts a thing of the world where it is told to be, turned the way it is told (see utils/quaternion.lua). It is for
---what the physics of the game does not move: the physics is not asked, and a thing it moves on its own goes on
---from where its body is. The scripts of the game have this only for what is an object for them
---(TeleportationFacility), this one takes any entity. Should be called only when things can be put in place
---(IsEntityPlaceable).
---@param entity Entity
---@param x number Where it is put
---@param y number
---@param z number
---@param turnX number How it is turned
---@param turnY number
---@param turnZ number
---@param turnW number
---@return boolean isDone False when the library does not take the object for an entity which can be put
function SetEntityTransform(entity, x, y, z, turnX, turnY, turnZ, turnW)
    return Game.MenuModSetEntityTransform(entity, Vector4.new(x, y, z, 1),
                                          Quaternion.new(turnX, turnY, turnZ, turnW)) == true;
end

---@return boolean isSpawnable Tells if the library makes things (SpawnEntity): the game has the library, and it is
---not older than the mod needs
function IsEntitySpawnable()
    return IsReady();
end

---Makes a vehicle or somebody from a record of TweakDB, the way the game makes its own: the game keeps a stub for it
---(what it knows about an entity which may not be there now), and it seats the player only into a vehicle which has
---one. exEntitySpawner of Cyber Engine Tweaks makes a vehicle with no stub, and nobody gets into that one.
---The entity comes a few frames later, and goes and comes back with the distance to the player. It is not written
---to a save. Should be called only when the library makes things (IsEntitySpawnable).
---@param record string Record of TweakDB: "Vehicle.v_sport2_quadra_type66"
---@param x number Where it is made
---@param y number
---@param z number
---@param yaw number Degrees it is turned by around the vertical
---@return EntityID? id What the entity is found by (Game.FindEntityByID): nothing when the game has not taken it
function SpawnEntity(record, x, y, z, yaw)
    local id = Game.MenuModSpawnRecord(TweakDBID.new(record), Vector4.new(x, y, z, 1), yaw);

    if not id or tonumber(id.hash) == 0 then
        return nil;
    end

    return id;
end

---Takes away what SpawnEntity has made, whether the entity is there now or not. Should be called only when
---the library makes things (IsEntitySpawnable).
---@param id EntityID What SpawnEntity has given
---@return boolean isDone False for a thing the library does not keep: one it has not made, and one it has forgotten
function DespawnEntity(id)
    return Game.MenuModDespawn(id) == true;
end

---@param id EntityID
---@return boolean hasStub Tells if the game keeps a stub for the entity. Should be called only when the library
---makes things (IsEntitySpawnable).
function HasEntityStub(id)
    return Game.MenuModHasStub(id) == true;
end

---Has the library forget what SpawnEntity has made: they can't be taken away with DespawnEntity anymore. It is
---called when a save is loaded, where the game has none of them: the library should not give anything back
---to a game which is gone. Should be called only when the library makes things (IsEntitySpawnable).
---@return integer count How many things the library has kept
function ForgetSpawnedEntities()
    return Game.MenuModForgetSpawned() or 0;
end

---@return boolean isSelectable True if the game has the library and it is recent enough to select a debug view
---(SetDebugView, GetDebugView)
function IsDebugViewSelectable()
    return IsReady();
end

---Selects one of the engine's debug views for the game world. The mode stays until another one is selected;
---the engine drops it when the world is loaded again. Call only when IsDebugViewSelectable.
---@param mode string Name of an EEnvManagerModifier option: "EMM_WireframeSolid"; "EMM_None" is the normal picture
---@return integer? number The mode's number as the engine keeps it; nil if the library could not write it (no save
---is loaded, or the library does not know this game build)
function SetDebugView(mode)
    local number = Game.MenuModSetDebugView(mode);

    if type(number) ~= "number" or number < 0 then
        return nil;
    end

    return number;
end

---Call only when IsDebugViewSelectable.
---@return integer? number The number of the debug view selected now (0 is the normal picture); nil if the library
---could not read it
function GetDebugView()
    local number = Game.MenuModGetDebugView();

    if type(number) ~= "number" or number < 0 then
        return nil;
    end

    return number;
end

---What the library reported about the weather and the clock. It resolves the game's functions when it is loaded,
---so each of these is asked once.
---@type boolean?
local isWeatherSettable = nil;

---@type boolean?
local isWeatherFreezable = nil;

---@type boolean?
local isClockFreezable = nil;

---@return boolean isSettable True if the weather states can be listed and set (GetWeatherStates, GetWeather,
---SetWeather)
function IsWeatherSettable()
    if isWeatherSettable == nil then
        isWeatherSettable = IsReady() and Game.MenuModCanSetWeather() == true;
    end

    return isWeatherSettable;
end

---@return boolean isFreezable True if the weather cycle can be frozen (SetWeatherFrozen)
function IsWeatherFreezable()
    if isWeatherFreezable == nil then
        isWeatherFreezable = IsReady() and Game.MenuModCanFreezeWeather() == true;
    end

    return isWeatherFreezable;
end

---@return boolean isFreezable True if the game clock can be frozen (SetClockFrozen)
function IsClockFreezable()
    if isClockFreezable == nil then
        isClockFreezable = IsReady() and Game.MenuModCanFreezeClock() == true;
    end

    return isClockFreezable;
end

---@class WeatherState
---@field index integer The state's number in the engine's list, from 0. GetWeather returns it.
---@field name CName The game's own name object: its text is in 'value' ("24h_weather_rain"). Pass it to SetWeather
---as it is.

---Lists the weather states of the loaded world. Call only when IsWeatherSettable.
---@return WeatherState[] states Empty if the library could not read them (no save is loaded)
function GetWeatherStates()
    local states = {};
    local count = Game.MenuModGetWeatherCount();

    if type(count) ~= "number" then
        return states;
    end

    for index = 0, count - 1 do
        local name = Game.MenuModGetWeatherName(index);

        -- None is returned for a state the engine cannot find by name
        if name and (name.hash_lo ~= 0 or name.hash_hi ~= 0) then
            states[#states + 1] = { index = index, name = name };
        end
    end

    return states;
end

---Call only when IsWeatherSettable.
---@return integer? index The number of the weather state shown now (the one a transition is going to, if one is
---in progress); nil if the library could not read it
function GetWeather()
    local index = Game.MenuModGetWeather();

    if type(index) ~= "number" or index < 0 then
        return nil;
    end

    return index;
end

---Starts a transition to a weather state, the way a quest does it. The weather cycle goes on from the new state
---unless it is frozen (SetWeatherFrozen). Call only when IsWeatherSettable.
---@param name CName The name of a state from GetWeatherStates
---@param blendTime number Length of the transition in seconds; 0 changes the weather at once
---@return integer? index The state's number; nil if the engine did not start the transition
function SetWeather(name, blendTime)
    local index = Game.MenuModSetWeather(name, blendTime);

    if type(index) ~= "number" or index < 0 then
        return nil;
    end

    return index;
end

---Stops or resumes the weather cycle. While it is stopped the weather stays as it is, and a weather set with
---SetWeather stays until another one is set. The library keeps the setting until the game is closed and nothing
---of it is stored in a save, so release it when it is not needed anymore. Call only when IsWeatherFreezable.
---@param isFrozen boolean
---@return boolean isFrozen True if the cycle is stopped now
function SetWeatherFrozen(isFrozen)
    return Game.MenuModSetWeatherFrozen(isFrozen) == true;
end

---Stops or resumes the game clock (the time of day). The game itself keeps running, and the time can still be set.
---The library keeps the setting until the game is closed and nothing of it is stored in a save, so release it
---when it is not needed anymore. Call only when IsClockFreezable.
---@param isFrozen boolean
---@return boolean isFrozen True if the clock is stopped now
function SetClockFrozen(isFrozen)
    return Game.MenuModSetClockFrozen(isFrozen) == 1;
end

---What the library reported about the environment overrides: asked once as well
---@type boolean?
local isEnvironmentOverridable = nil;

---@return boolean isOverridable True if the wind, the fog and the colour grading can be overridden (SetWindOverride,
---SetFogOverride, SetColorOverride)
function IsEnvironmentOverridable()
    if isEnvironmentOverridable == nil then
        isEnvironmentOverridable = IsReady() and Game.MenuModCanOverrideEnvironment() == true;
    end

    return isEnvironmentOverridable;
end

---Overrides the wind of the weather, or stops overriding it. The library keeps the setting until the game is closed
---and nothing of it is stored in a save, so release it when it is not needed anymore. Call only when
---IsEnvironmentOverridable.
---@param isOn boolean
---@param strength number The game's own weather has 0 to 0.6
---@param direction number Degrees clockwise from north (the world's +Y axis)
---@return boolean isOn True if the wind is overridden now
function SetWindOverride(isOn, strength, direction)
    return Game.MenuModSetWind(isOn, strength, direction) == 1;
end

---Overrides the fog of the weather, or stops overriding it. The library keeps the setting until the game is closed
---and nothing of it is stored in a save, so release it when it is not needed anymore. Call only when
---IsEnvironmentOverridable.
---@param isOn boolean
---@param density number What the fog density is multiplied by
---@param color number[]? Red, green and blue, 0 to 1, which replace the fog colour; nil keeps the weather's colour
---@param distances number[]? The range, the near distance and the far distance of the distant fog (90, 150 and 2200
---to 20000 in the game's own weather); nil keeps the weather's values
---@return boolean isOn True if the fog is overridden now
function SetFogOverride(isOn, density, color, distances)
    local red, green, blue = 1, 1, 1;
    local range, nearDistance, farDistance = -1, -1, -1;

    if color then
        red, green, blue = color[1], color[2], color[3];
    end

    if distances then
        range, nearDistance, farDistance = distances[1], distances[2], distances[3];
    end

    return Game.MenuModSetFog(isOn, density, color ~= nil, red, green, blue, range, nearDistance, farDistance) == 1;
end

---Overrides the colour grading of the picture, or stops overriding it. Each value is what the game's own value is
---multiplied by, so 1 changes nothing. The library keeps the setting until the game is closed and nothing of it is
---stored in a save, so release it when it is not needed anymore. Call only when IsEnvironmentOverridable.
---@param isOn boolean
---@param saturation number
---@param contrast number
---@param brightness number
---@return boolean isOn True if the colour grading is overridden now
function SetColorOverride(isOn, saturation, contrast, brightness)
    return Game.MenuModSetColorGrading(isOn, saturation, contrast, brightness) == 1;
end

---Call only when IsEnvironmentOverridable.
---@return integer count How many times the library has applied an environment override since the game started: it
---grows on every frame while one is on
function GetEnvironmentPatchCount()
    local count = Game.MenuModGetEnvironmentPatchCount();

    return type(count) == "number" and count or 0;
end
