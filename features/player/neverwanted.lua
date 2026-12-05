require 'features';

local feature = NewFeature("neverwanted", "Never wanted");

feature.group = "Police";

feature.description = {
    "Police does not react to your crimes and you get no wanted stars.",
    "If you are wanted when it gets turned on, the chase is called off."
};

feature.needsEnabling = true;

feature.onInit = function()
    -- Police does not react to what player does
    Override("PreventionSystem", "CanPreventionReactToInput",
    ---@param this PreventionSystem
    function(this, wrappedMethod)
        if not feature.enabled then
            return wrappedMethod();
        end;

        return false;
    end);

    -- Every crime ends up here to get one more star, including the ones which do not ask the function above
    Override("PreventionSystem", "HeatPipeline",
    ---@param this PreventionSystem
    ---@param heatChangeReason string
    function(this, heatChangeReason, wrappedMethod)
        if not feature.enabled then
            wrappedMethod(heatChangeReason);
        end;
    end);
end

feature.onEnable = function()
    local ps = Game.GetScriptableSystemsContainer():Get("PreventionSystem");

    if not ps or ps:GetHeatStageAsInt() == 0 then
        return;
    end

    -- This is how the game itself calls the chase off: police goes away, timers are stopped, stars are gone
    ps:execInstructionSafe("MenuMod");
end

RegisterFeature("Player", feature);
