require 'features';

local requestedWantedLevel = 1;
local feature = NewFeature("wanted", "Wanted level");

feature.group = "Police";

feature.description = {
    "Sets your police wanted level: pick 1 to 5 stars and press 'Set'.",
    "'Clear' takes the stars away. It has a hotkey as well (see 'Bindings' in CET)."
};

---@param level number
local function ChangeHeatStage(level)
    local ps = Game.GetScriptableSystemsContainer():Get("PreventionSystem");
    ps:ChangeHeatStage(level, "");
    if level == 0 then
        ShowNotification(CreateNotification(feature.name, "Wanted level was cleared."));
    else
        ShowNotification(CreateNotification(feature.name, string.format("Wanted level was set to %i.", level)));
    end
end

feature.setupHotkeys = function ()
    registerInput("clear_wanted_level", "Clear wanted level", function (pressed)
        if not pressed then return end;
        ChangeHeatStage(0);
    end)
end

feature.onDraw = function()
    local r, changed = ImGui.SliderInt("Stars", requestedWantedLevel, 1, 5);

    if changed then
        requestedWantedLevel = r;
    end

    if ImGui.Button("Set") then
        ChangeHeatStage(requestedWantedLevel);
    end

    ImGui.SameLine();

    if ImGui.Button("Clear") then
        ChangeHeatStage(0);
    end
end

RegisterFeature("Player", feature);
