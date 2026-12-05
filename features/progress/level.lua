require 'features';
require 'ui/value_editor';

local feature = NewFeature("level", "Level");

feature.description = {
    "Sets player level (1-60) and street cred (1-50).",
    "The fields show what you have now: change them, then press 'Apply'.",
    "A number can be typed in or changed with '-' and '+' buttons."
};

feature.needsEnabling = false;

---@param type gamedataProficiencyType
---@return integer level
local function GetLevel(type)
    local player = Game.GetPlayer();

    return PlayerDevelopmentSystem.GetInstance(player):GetDevelopmentData(player):GetProficiencyLevel(type);
end

local drawEditor = NewValueEditor(function ()
    return {
        {
            label = "Player level",
            min = 1,
            max = 60,
            read = function () return GetLevel(gamedataProficiencyType.Level) end,
            write = function (value) Game.SetLevel("Level", value, 1) end
        },
        {
            label = "Street cred",
            min = 1,
            max = 50,
            read = function () return GetLevel(gamedataProficiencyType.StreetCred) end,
            write = function (value) Game.SetLevel("StreetCred", value, 1) end
        }
    };
end, true);

feature.onDraw = function ()
    local applied = drawEditor();

    if #applied > 0 then
        ShowNotification(CreateNotification(feature.name, DescribeAppliedValues(applied)));
    end
end

RegisterFeature("Progress", feature);
