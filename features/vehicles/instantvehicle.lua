require 'features';

local feature = NewFeature("instantvehicle", "Instant vehicle summon");

feature.group = "Driving";

feature.description = {
    "Switches the way the vehicle you call arrives: it shows up next to you instead of driving up.",
    "This is a switch of the game itself: press the button again to get the usual way back."
};

feature.needsEnabling = false;

feature.onDraw = function()
    if ImGui.Button("Toggle summoning mode") then
        Game.GetVehicleSystem():ToggleSummonMode();

        ShowNotification(CreateNotification(feature.name, "Summoning mode was switched."));
    end
end

RegisterFeature("Vehicles", feature);
