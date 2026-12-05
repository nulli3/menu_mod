---Creates an update hook which keeps player's stat pools full.
---Pools are looked at on every frame, but they are touched only when something was spent.
---A pool the game spends itself for a while (this is how it counts the time something has left) can be left alone
---until that is over: 'isInUse' tells when. It is asked only about a pool which is not full.
---@param statPoolNames string[] Names of gamedataStatPoolType values. Those are names because game types are not there yet when the mod is being loaded.
---@param isInUse (fun(player: PlayerPuppet, statPoolName: string): boolean)?
---@return fun()
function NewStatPoolRefill(statPoolNames, isInUse)
    ---@type gamedataStatPoolType[]?
    local statPools = nil;

    return function()
        local player = Game.GetPlayer();

        if not player then
            return;
        end

        if statPools == nil then
            statPools = {};

            for _, statPoolName in ipairs(statPoolNames) do
                table.insert(statPools, gamedataStatPoolType[statPoolName]);
            end
        end

        local entityId = player:GetEntityID();
        local statPoolsSystem = Game.GetStatPoolsSystem();

        for index, statPool in ipairs(statPools) do
            -- Value is asked in percents here
            if statPoolsSystem:GetStatPoolValue(entityId, statPool, true) < 100
                and not (isInUse and isInUse(player, statPoolNames[index])) then
                statPoolsSystem:RequestSettingStatPoolMaxValue(entityId, statPool, player);
            end
        end
    end
end
