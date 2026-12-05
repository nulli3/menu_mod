require 'features';
require 'ui/theme';
require 'ui/widgets';

local amount = 10000;

---The amounts which are put into the field with a single press
local presets = { 1000, 10000, 100000, 1000000 };

---The biggest amount which can be added or removed at once
local maxAmount = 100000000;

---Money is an item, and the number of items is kept in 32 bits. Balance is not taken any closer to their limit than this.
local maxBalance = 2000000000;

local feature = NewFeature("money", "Money");

feature.description = {
    "Adds or removes eurodollars.",
    "Type the amount in (or press one of the buttons with a number), then press 'Add' or 'Remove'.",
    "'Remove all' takes away all the money you have."
};

feature.needsEnabling = false;

---@return ItemID
local function GetMoneyItemId()
    return ItemID.FromTDBID(TDBID.Create("Items.money"));
end

---Sends EquipmentUIBBRequest event
---@param player PlayerPuppet
local function SendUIEvent(player)
    local request = EquipmentUIBBRequest.new();
    request.owner = player;
    Game.GetScriptableSystemsContainer():Get("EquipmentSystem"):QueueRequest(request);
end

---@return integer balance
local function GetBalance()
    return Game.GetTransactionSystem():GetItemQuantity(Game.GetPlayer(), GetMoneyItemId());
end

---@param value number
local function GiveMoney(value)
    local player = Game.GetPlayer();

    Game.GetTransactionSystem():GiveItem(player, GetMoneyItemId(), value);
    SendUIEvent(player);
end

---@param value number
local function RemoveMoney(value)
    local player = Game.GetPlayer();

    Game.GetTransactionSystem():RemoveItem(player, GetMoneyItemId(), value);
    SendUIEvent(player);
end

---Puts spaces between the thousands: 1234567 becomes "1 234 567"
---@param value integer
---@return string
local function FormatAmount(value)
    local text = string.format("%i", value);
    local replaced = 1;

    while replaced > 0 do
        text, replaced = string.gsub(text, "^(%d+)(%d%d%d)", "%1 %2");
    end

    return text;
end

---@param text string
local function Notify(text)
    ShowNotification(CreateNotification(feature.name, text));
end

feature.onDraw = function()
    local balance = GetBalance();

    ImGui.Text("You have");
    ImGui.SameLine();
    DrawColoredText(Theme.accent, FormatAmount(balance));
    ImGui.SameLine();
    ImGui.Text("eurodollars");

    amount = DrawNumberInput("Amount", amount, 1, maxAmount, 1000);

    for index, preset in ipairs(presets) do
        if index > 1 then
            ImGui.SameLine();
        end

        if ImGui.Button(FormatAmount(preset)) then
            amount = preset;
        end
    end

    if ImGui.Button("Add") then
        local added = math.min(amount, maxBalance - balance);

        if added > 0 then
            GiveMoney(added);
            Notify(string.format("Added %s eurodollars.", FormatAmount(added)));
        else
            Notify("You have as much money as the game can keep.");
        end
    end

    ImGui.SameLine();

    if ImGui.Button("Remove") then
        local removed = math.min(amount, balance);

        if removed > 0 then
            RemoveMoney(removed);
            Notify(string.format("Removed %s eurodollars.", FormatAmount(removed)));
        else
            Notify("There is no money to remove.");
        end
    end

    ImGui.SameLine();

    if ImGui.Button("Remove all") then
        if balance > 0 then
            RemoveMoney(balance);
            Notify(string.format("Removed all %s eurodollars.", FormatAmount(balance)));
        else
            Notify("There is no money to remove.");
        end
    end
end

RegisterFeature("Economy", feature);
