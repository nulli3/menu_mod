require 'features';
require 'ui/value_editor';

local feature = NewFeature("developmentpoints", "Development points");

feature.description = {
    "Sets how many unspent attribute, perk and Relic points you have.",
    "The fields show what you have now: change them, then press 'Apply'.",
    "Points you have spent already stay where they are."
};

feature.needsEnabling = false;

---@return PlayerDevelopmentData
local function GetDevelopmentData()
    local player = Game.GetPlayer();

    return PlayerDevelopmentSystem.GetInstance(player):GetDevelopmentData(player);
end

---@param label string
---@param type gamedataDevelopmentPointType
---@return EditedValue
local function NewPoints(label, type)
    return {
        label = label,
        min = 0,
        max = 999,
        read = function () return GetDevelopmentData():GetDevPoints(type) end,
        -- Points are added or taken away, the game has no good way to set them:
        -- the one it has forgets the points which were spent
        write = function (value, current) GetDevelopmentData():AddDevelopmentPoints(value - current, type) end
    };
end

local drawEditor = NewValueEditor(function ()
    return {
        NewPoints("Attribute points", gamedataDevelopmentPointType.Attribute),
        NewPoints("Perk points", gamedataDevelopmentPointType.Primary),
        NewPoints("Relic points", gamedataDevelopmentPointType.Espionage)
    };
end);

feature.onDraw = function ()
    local applied = drawEditor();

    if #applied > 0 then
        ShowNotification(CreateNotification(feature.name, DescribeAppliedValues(applied)));
    end
end

RegisterFeature("Progress", feature);
