require 'features';

local feature = NewFeature("johnyui", "Johnny UI");

feature.group = "Interface";

feature.description = {
    "Makes the interface look the way it does while you play as Johnny.",
    "It goes back to normal when the feature is turned off."
};

feature.needsEnabling = true;

feature.onInit = function()
    -- The game switches UI theme by itself when V and Johnny swap places. Not letting it to, while the feature is enabled.
    Override('PlayerSystem', 'OnLocalPlayerPossesionChanged',
    ---@param this PlayerSystem
    ---@param playerPossesion gamedataPlayerPossesion
    function (this, playerPossesion, wrappedMethod)
        if feature.enabled then
            return true;
        end

        return wrappedMethod(playerPossesion);
    end);
end

feature.onEnable = function()
    local ui = Game.GetUISystem();
    ui:SetGlobalThemeOverride("Possessed");
end

feature.onDisable = function ()
    local ui = Game.GetUISystem();
    ui:ClearGlobalThemeOverride();
end

RegisterFeature("Visuals", feature);
