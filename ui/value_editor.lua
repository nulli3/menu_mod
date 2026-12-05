require 'ui/widgets';

---@class EditedValue A number the game keeps, which can be changed from the menu
---@field label string
---@field min integer
---@field max integer
---@field read fun(): integer Reads the number from the game
---@field write fun(value: integer, current: integer) Changes the number in the game. It gets what the game has now as well.
---@field value integer? What is in the field

---Creates an editor of numbers the game keeps, like levels or points: a field per number and 'Apply' button under them.
---The fields show what the game has when the editor comes to the screen. Nothing is changed until 'Apply' is pressed,
---and it changes only the numbers which differ from what the game has.
---@param createValues fun(): EditedValue[] Called on the first draw, because game types are not there yet when the mod is being loaded
---@param hasMaximumButton boolean? Is there a button which fills every field with the biggest number it takes?
---@return fun(): EditedValue[] drawEditor Draws the editor and returns the values which were changed in the game on this frame
function NewValueEditor(createValues, hasMaximumButton)
    ---@type EditedValue[]?
    local values = nil;
    local hasAppeared = NewAppearanceCheck();

    return function ()
        values = values or createValues();

        local isSyncNeeded = hasAppeared();
        local hasChanges = false;

        for _, entry in ipairs(values) do
            local current = entry.read();
            local label = entry.label;

            if isSyncNeeded or entry.value == nil then
                entry.value = math.max(entry.min, math.min(entry.max, current));
            end

            if entry.value ~= current then
                label = string.format("%s (now %i)", entry.label, current);
                hasChanges = true;
            end

            -- What goes after ### tells the field apart from the others: it stays the same while the text in front of it changes
            entry.value = DrawNumberInput(label .. "###" .. entry.label, entry.value, entry.min, entry.max);
        end

        -- The button is there only while there is something to apply.
        -- Nothing of the game is called until it is drawn: a call which fails would leave the button half drawn.
        ImGui.BeginDisabled(not hasChanges);
        local isApplyPressed = ImGui.Button("Apply");
        ImGui.EndDisabled();

        if hasMaximumButton then
            ImGui.SameLine();

            if ImGui.Button("Fill with maximum") then
                for _, entry in ipairs(values) do
                    entry.value = entry.max;
                end
            end
        end

        ---@type EditedValue[]
        local applied = {};

        if isApplyPressed then
            for _, entry in ipairs(values) do
                local current = entry.read();

                if entry.value ~= current then
                    entry.write(entry.value, current);
                    table.insert(applied, entry);
                end
            end
        end

        return applied;
    end
end

---Tells what the editor has changed, for a notification: "Player level: 40, Street cred: 50"
---@param applied EditedValue[]
---@return string
function DescribeAppliedValues(applied)
    local parts = {};

    for _, entry in ipairs(applied) do
        table.insert(parts, string.format("%s: %i", entry.label, entry.value));
    end

    return table.concat(parts, ", ");
end
