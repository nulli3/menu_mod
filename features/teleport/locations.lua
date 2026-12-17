require 'features';
require 'settings';
require 'ui/theme';
require 'ui/widgets';
require 'utils/teleport';

local feature = NewFeature("teleportlocations", "Locations");

feature.description = {
    "Places to go to: click one of the list.",
    "The first one is a street of City Center: the way out of a room which has no door.",
    "",
    "'Save' adds the place you stand at to the list, under the name you type in (the coordinates when there",
    "is none). The cross in front of a place of your own removes it.",
    "",
    "The interesting locations are from the wiki of Cyber Engine Tweaks (wiki.redmodding.org).",
    "",
    "Suggested by asad_55119_72800, code snippet by TheAssMonke on Discord"
};

feature.needsEnabling = false;

---@class TeleportLocation
---@field name string
---@field x number
---@field y number
---@field z number
---@field yaw number? Which way the player faces there: the places of the player's own have it

---Always the first one of the list: a way out of the rooms below
---@type TeleportLocation
local cityCenter = { name = "City Center", x = -1360.774902, y = -109.713730, z = 30.181549 };

---"Teleportation Locations" of the Cyber Engine Tweaks wiki:
---https://wiki.redmodding.org/cyber-engine-tweaks/teleportation-locations
---@type TeleportLocation[]
local wikiLocations = {
    { name = "Akulov penthouse", x = -1218.135986, y = 1409.635010, z = 113.524445 },
    { name = "Peralezes Apt", x = -75.815399, y = -113.607819, z = 111.161728 },
    { name = "Gutierrez Apt", x = 20.760391, y = 5.750076, z = 138.900955 },
    { name = "Time Machine Guitar room", x = -1843.676392, y = -575.336243, z = 7.754036 },
    { name = "Denny's Estate Inside", x = 486.977325, y = 1291.791016, z = 234.458664 },
    { name = "Hanako Estate bedroom", x = 290.197662, y = 1022.468079, z = 229.920425 },
    { name = "Voodoo Boys Subway", x = -1662.758545, y = -1867.002563, z = 54.982040 },
    { name = "Slayton Apt", x = -1450.692139, y = -1038.510742, z = 77.555298 },
    { name = "NCPD Conference room", x = -1761.547729, y = -1010.821655, z = 94.300003 },
    { name = "JigJig St. hotel room", x = -664.977112, y = 847.753113, z = 28.499626 },
    { name = "Dark Matter hotel room", x = -372.268982, y = 271.240143, z = 215.515579 },
    { name = "Megatower H8 penthouse", x = -701.484680, y = 849.270264, z = 322.252228 },
    { name = "Mr. Hands (Heavy Hearts)", x = -1577.5237, y = -2336.9883, z = 57.89293 },
    { name = "Outside the city (Nomad starting)", x = -3235.881592, y = -6146.751465, z = 96.834175 },
    { name = "V's Mansion", x = -1341.383545, y = 1242.970337, z = 111.100006 },
    { name = "Grand Imperial Plaza Mall", x = -2278.209473, y = -1992.328613, z = 20.570023 },
    { name = "Unfinished Casino", x = 934.451233, y = 1458.630981, z = 242.120010 },
    { name = "VB Data Fortress", x = -1661.448242, y = -1869.755859, z = 54.992889 },
    { name = "River BD School", x = -6491.909180, y = -3167.271240, z = 57.558006 },
    { name = "Monorail Tunnel", x = -1663.618774, y = -1867.443726, z = 54.990150 },
    { name = "Konpeki Tower", x = -2229.413818, y = 1769.449707, z = 21.000000 },
    { name = "Konpeki Tower Penthouse", x = -2220.772705, y = 1765.388916, z = 308.000000 },
    { name = "Konpeki Tower - V Suite", x = -2202.186035, y = 1783.184204, z = 163.000000 },
    { name = "Clouds", x = -625.404236, y = 794.564392, z = 132.252228 },
    { name = "Embers", x = -1795.816162, y = -526.988647, z = 74.241196 },
    { name = "Atlantis", x = -753.868530, y = 1107.427612, z = 61.000000 },
    { name = "Badlands Tunnel", x = -1255.622437, y = 126.991272, z = -43.753677 },
    { name = "Badlands Tunnel Entrance", x = 185.345749, y = 2365.449707, z = 67.081177 },
    { name = "Petrochem Off-limits area", x = -118.046112, y = -486.535583, z = 7.296860 },
    { name = "Arasaka Tower Abandoned area", x = -1475.830200, y = 161.548401, z = 208.637604 },
    { name = "Arasaka Tower Jungle", x = -1449.256470, y = 118.300171, z = 321.639038 },
    { name = "Arasaka Tower Upper Atrium", x = -1390.497559, y = 162.406921, z = 388.347961 },
    { name = "Arasaka Tower CEO level", x = -1437.788208, y = 157.247620, z = 565.346008 },
    { name = "Arasaka Tower CEO office", x = -1447.286621, y = 73.579651, z = 568.946045 },
    { name = "Arasaka Tower Unlisted levels", x = -1428.207520, y = 95.437912, z = 543.348022 },
    { name = "Arasaka Tower Unlisted temple", x = -1383.655518, y = 118.832474, z = 542.696289 },
    { name = "Arasaka Tower Counter-intel", x = -1442.981689, y = 139.817459, z = 141.996506 },
    { name = "Arasaka Tower Underground", x = -1376.191528, y = 143.706009, z = -26.648010 },
    { name = "Arasaka Tower Boring Machine", x = -1447.010010, y = 40.182648, z = -36.814171 },
    { name = "Arasaka Mikoshi Mainframe", x = -1448.108398, y = 149.156219, z = -27.652016 },
    { name = "Arasaka Orbital Station", x = 4743.650879, y = -1091.755127, z = 1310.439575 },
    { name = "Johnny interrogation room", x = -1389.446533, y = 141.266556, z = -139.361572 }
};

local savedKey = "teleportlocations.saved";
local maxNameLength = 48;

---Name of the place which is about to be saved, as it is typed in
local typedName = "";

---The places of the player's own, read out of the settings: the settings file can be changed by hand,
---so only what is a place is taken
---@type TeleportLocation[]?
local savedLocations = nil;

---@return TeleportLocation[]
local function GetSavedLocations()
    if savedLocations then
        return savedLocations;
    end

    savedLocations = {};

    for _, entry in ipairs(GetSettingTable(savedKey, {})) do
        if type(entry) == "table" and type(entry.name) == "string" and type(entry.x) == "number"
            and type(entry.y) == "number" and type(entry.z) == "number" then
            table.insert(savedLocations, { name = entry.name, x = entry.x, y = entry.y, z = entry.z,
                                           yaw = type(entry.yaw) == "number" and entry.yaw or nil });
        end
    end

    return savedLocations;
end

---@param locations TeleportLocation[]
local function StoreSavedLocations(locations)
    savedLocations = locations;

    -- A table of its own for the settings: they notice a change by the table being another one
    local stored = {};

    for _, location in ipairs(locations) do
        table.insert(stored, { name = location.name, x = location.x, y = location.y, z = location.z,
                               yaw = location.yaw });
    end

    SetSetting(savedKey, stored);
end

local function SaveCurrentPlace()
    local x, y, z, yaw = GetPlayerPlace();

    if not x then
        return;
    end

    local name = string.gsub(typedName, "^%s*(.-)%s*$", "%1");

    if name == "" then
        name = string.format("%.0f, %.0f, %.0f", x, y, z);
    end

    local locations = {};

    for _, location in ipairs(GetSavedLocations()) do
        table.insert(locations, location);
    end

    table.insert(locations, { name = name, x = x, y = y, z = z, yaw = yaw });
    StoreSavedLocations(locations);

    typedName = "";
    ShowNotification(CreateNotification(feature.name, string.format("'%s' was saved.", name)));
end

---@param removedIndex integer
local function RemoveSavedLocation(removedIndex)
    local locations = {};
    local removedName = nil;

    for index, location in ipairs(GetSavedLocations()) do
        if index == removedIndex then
            removedName = location.name;
        else
            table.insert(locations, location);
        end
    end

    StoreSavedLocations(locations);

    if removedName then
        ShowNotification(CreateNotification(feature.name, string.format("'%s' was removed.", removedName)));
    end
end

---@param location TeleportLocation
local function TeleportTo(location)
    RequestTeleport(feature.name, function ()
        return { name = location.name, x = location.x, y = location.y, z = location.z, yaw = location.yaw };
    end);
end

---@param location TeleportLocation
---@param id string
local function DrawLocation(location, id)
    if ImGui.Selectable(location.name .. "##" .. id, false) then
        TeleportTo(location);
    end
end

local function DrawList()
    local removedIndex = nil;

    DrawLocation(cityCenter, "center");

    local saved = GetSavedLocations();

    if #saved > 0 then
        DrawColoredText(Theme.textDim, "YOUR PLACES");

        for index, location in ipairs(saved) do
            if ImGui.SmallButton("x##remove" .. index) then
                removedIndex = index;
            end

            ImGui.SameLine();
            DrawLocation(location, "saved" .. index);
        end
    end

    DrawColoredText(Theme.textDim, "INTERESTING LOCATIONS");

    for index, location in ipairs(wikiLocations) do
        DrawLocation(location, "wiki" .. index);
    end

    -- The list is not changed while it is being drawn
    if removedIndex then
        RemoveSavedLocation(removedIndex);
    end
end

feature.onDraw = function ()
    local width = math.max(ImGui.GetContentRegionAvail() - Theme.padding, 1);

    if ImGui.BeginChild("teleport_locations", width, ThemeSize(16), true) then
        DrawList();
    end

    ImGui.EndChild();

    local name, isChanged = ImGui.InputTextWithHint("##name", "Name", typedName, maxNameLength);

    if isChanged then
        typedName = name;
    end

    ImGui.SameLine();

    if ImGui.Button("Save this place") then
        SaveCurrentPlace();
    end
end

RegisterFeature("Teleport", feature);
