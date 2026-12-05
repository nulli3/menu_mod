---@return ItemID?
local function GetActiveWeaponItemId()
    local player = Game.GetPlayer();
    if not player then return end;
    local weapon = player:GetActiveWeapon();
    if not weapon then return end;

    return weapon:GetItemID();
end

---Makes the feature keep stat modifiers on the weapon player holds.
---Modifiers are added when weapon is equipped or the feature gets enabled,
---and removed when weapon is unequipped or the feature gets disabled.
---@param feature Feature
---@param createModifiers fun(): table<number, gameStatModifierData_Deprecated> Called on init, because game types are not there yet when the mod is being loaded.
---@param createOutdatedModifiers (fun(): table<number, gameStatModifierData_Deprecated>)? For a feature whose modifiers depend on its settings: makes every modifier the feature could have put on a weapon with other settings. Called on init as well.
---@return fun() recreateModifiers Should be called when the settings the modifiers are made of were changed: the weapon player holds gets the new ones
function UseWeaponStatModifiers(feature, createModifiers, createOutdatedModifiers)
    ---@type table<number, gameStatModifierData_Deprecated>
    local statModifiers;

    ---@type table<number, gameStatModifierData_Deprecated>
    local outdatedModifiers = {};

    ---@param item ItemID?
    ---@param enabled boolean
    local function ApplyModifiers(item, enabled)
        if not item or statModifiers == nil then return end;

        local gss = Game.GetStatsSystem();
        local wItemData = Game.GetTransactionSystem():GetItemData(Game.GetPlayer(), item);

        if wItemData == nil then
            return
        end

        -- Only adding modifiers when it is requested AND feature is enabled
        -- We're removing them in any other case
        enabled = enabled and feature.enabled;

        local wStatsObjId = wItemData:GetStatsObjectID();

        -- A weapon keeps its modifiers when the mod is reloaded, and they may come back with a save as well,
        -- so the weapon may have what the feature gave it before. That is taken away first: otherwise the same
        -- modifier would be there twice, which matters when a stat is multiplied by something other than zero.
        -- The game finds the modifier to take away by what it does, not by the object, so it can be found again.
        for _, modifier in ipairs(outdatedModifiers) do
            gss:RemoveModifier(wStatsObjId, modifier);
        end

        for _, modifier in ipairs(statModifiers) do
            gss:RemoveModifier(wStatsObjId, modifier);

            if enabled then
                gss:AddModifier(wStatsObjId, modifier);
            end
        end
    end

    feature.onInit = function ()
        statModifiers = createModifiers();

        if createOutdatedModifiers then
            outdatedModifiers = createOutdatedModifiers();
        end

        Observe("PlayerPuppet", "OnItemEquipped",
            ---@param itemId ItemID
            function(_, _, itemId)
                ApplyModifiers(itemId, true);
            end);

        Observe("PlayerPuppet", "OnItemUnequipped",
            ---@param itemId ItemID
            function(_, _, itemId)
                ApplyModifiers(itemId, false);
            end);
    end

    feature.onEnable = function ()
        ApplyModifiers(GetActiveWeaponItemId(), true);
    end

    feature.onDisable = function ()
        ApplyModifiers(GetActiveWeaponItemId(), false);
    end

    return function ()
        -- Nothing was made yet: the modifiers will be made on init, with the settings which are there by then
        if statModifiers == nil then return end;

        local item = GetActiveWeaponItemId();

        ApplyModifiers(item, false);
        statModifiers = createModifiers();
        ApplyModifiers(item, true);
    end
end
