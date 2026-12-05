---Creates a pair of functions: the first one adds stat modifiers to the player, the second one takes them back.
---The game does not keep such modifiers in the save, so they have to be added again every time a save is loaded.
---@param createModifiers fun(): table<number, gameStatModifierData_Deprecated> Called when modifiers are needed for the first time, because game types are not there yet when the mod is being loaded.
---@return fun() addModifiers
---@return fun() removeModifiers
function NewPlayerStatModifiers(createModifiers)
    ---@type table<number, gameStatModifierData_Deprecated>?
    local statModifiers = nil;

    local function RemoveModifiers()
        local player = Game.GetPlayer();

        if not player or statModifiers == nil then
            return;
        end

        local statsSystem = Game.GetStatsSystem();
        local entityId = player:GetEntityID();

        for _, modifier in ipairs(statModifiers) do
            statsSystem:RemoveModifier(entityId, modifier);
        end
    end

    local function AddModifiers()
        local player = Game.GetPlayer();

        if not player then
            return;
        end

        if statModifiers == nil then
            statModifiers = createModifiers();
        end

        -- The same modifier should never be there twice, or it would not be possible to take it back
        RemoveModifiers();

        local statsSystem = Game.GetStatsSystem();
        local entityId = player:GetEntityID();

        for _, modifier in ipairs(statModifiers) do
            statsSystem:AddModifier(entityId, modifier);
        end
    end

    return AddModifiers, RemoveModifiers;
end
