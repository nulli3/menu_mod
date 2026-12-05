require 'settings';
require 'ui/theme';
require 'ui/widgets';

---Kinds of people the features which show the people around can leave out: civilians, police and so on.
---Every feature has switches of its own, so the same kind can be left out of one of them and shown by another.

---@class NpcKind A kind of NPCs which can be left out
---@field id string The setting which tells if the kind is left out ends with it
---@field name string
---@field isOfKind fun(npc: NPCPuppet): boolean

---The game is asked the same things its own scripts ask (see ScriptedPuppet there), so somebody is of a kind
---when the game treats them as one of that kind.
---@type NpcKind[]
local kinds = {
    {
        id = "civilians",
        name = "Civilians",
        -- Pedestrians are the crowd. Police walks in the crowd as well, and those who sit in a bar or stand behind
        -- a counter are not in the crowd, so the game asks about its bystanders this way
        -- (NPCPuppet.OnDeviceLinkRequest, DamageSystem).
        isOfKind = function (npc)
            return (npc:IsCrowd() and not npc:IsCharacterPolice()) or npc:IsCharacterCivilian();
        end
    },
    {
        id = "police",
        name = "Police",
        -- MaxTac is police too while it is after the player
        isOfKind = function (npc)
            return npc:IsCharacterPolice();
        end
    },
    {
        id = "machines",
        name = "Machines",
        -- Drones, androids, mechs and whatever else the game counts as mechanical
        isOfKind = function (npc)
            return npc:IsMechanical();
        end
    }
};

---@class NpcFilterSwitch
---@field kind NpcKind
---@field key string Setting which tells if the kind is left out

---@class NpcFilters What a feature leaves out of the people around
---@field IsIgnored fun(npc: NPCPuppet): boolean Tells if the NPC is of a kind which is left out
---@field Draw fun(): boolean Draws the switches in the menu, tells if any of them was changed
---@field Describe fun(parts: string[]) Adds what is left out to the short text about the settings of the feature

---@param settingsPrefix string Identifier of the feature: its settings start with it
---@return NpcFilters
function NewNpcFilters(settingsPrefix)
    ---@type NpcFilterSwitch[]
    local switches = {};

    for index, kind in ipairs(kinds) do
        switches[index] = { kind = kind, key = settingsPrefix .. ".ignore." .. kind.id };
    end

    ---@param switch NpcFilterSwitch
    ---@return boolean
    local function IsOn(switch)
        return GetSettingBool(switch.key, false);
    end

    ---@type NpcFilters
    local filters = {};

    ---The game is asked only about the kinds which are left out: it is not asked anything while all of them are shown
    filters.IsIgnored = function (npc)
        for _, switch in ipairs(switches) do
            if IsOn(switch) and switch.kind.isOfKind(npc) then
                return true;
            end
        end

        return false;
    end

    filters.Draw = function ()
        local isAnyChanged = false;

        DrawColoredText(Theme.textDim, "Ignore, whatever their attitude is:");

        for index, switch in ipairs(switches) do
            local isIgnored, isChanged = DrawRowCheckbox(index == 1, switch.kind.name, IsOn(switch));

            if isChanged then
                SetSetting(switch.key, isIgnored);
                isAnyChanged = true;
            end
        end

        return isAnyChanged;
    end

    filters.Describe = function (parts)
        for _, switch in ipairs(switches) do
            if IsOn(switch) then
                table.insert(parts, "no " .. string.lower(switch.kind.name));
            end
        end
    end

    return filters;
end
