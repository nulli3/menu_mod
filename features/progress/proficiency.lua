require 'features';
require 'ui/value_editor';

local feature = NewFeature("proficiencies", "Proficiencies");

feature.description = {
    "Sets the levels of your skills (1-60).",
    "The fields show what you have now: change them, then press 'Apply'.",
    "'Fill with maximum' puts 60 in every field."
};

feature.needsEnabling = false;

---@return PlayerDevelopmentData
local function GetDevelopmentData()
    local player = Game.GetPlayer();

    return PlayerDevelopmentSystem.GetInstance(player):GetDevelopmentData(player);
end

---@param label string
---@param type gamedataProficiencyType
---@return EditedValue
local function NewSkill(label, type)
    return {
        label = label,
        min = 1,
        max = 60,
        read = function () return GetDevelopmentData():GetProficiencyLevel(type) end,
        write = function (value) GetDevelopmentData():SetLevel(type, value, telemetryLevelGainReason.Ignore) end
    };
end

local drawEditor = NewValueEditor(function ()
    return {
        NewSkill("Headhunter", gamedataProficiencyType.CoolSkill),
        NewSkill("Netrunner", gamedataProficiencyType.IntelligenceSkill),
        NewSkill("Shinobi", gamedataProficiencyType.ReflexesSkill),
        NewSkill("Solo", gamedataProficiencyType.StrengthSkill),
        NewSkill("Engineer", gamedataProficiencyType.TechnicalAbilitySkill)
    };
end, true);

feature.onDraw = function ()
    local applied = drawEditor();

    if #applied > 0 then
        ShowNotification(CreateNotification(feature.name, DescribeAppliedValues(applied)));
    end
end

RegisterFeature("Progress", feature);
