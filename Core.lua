-- Core: saved settings, event dispatch, and the few helpers the other files
-- share (where the player stands, who a unit is, guarded handlers).

local addonName, ns = ...
local L = ns.L

ns.ADDON_NAME = addonName

local DEFAULTS = {
    enabled = true,
    places = true,            -- a screenshot on entering a place never seen before
    friendly = true,          -- a screenshot on first targeting a friendly character
    hostile = true,           -- a screenshot on first targeting a hostile creature
    words = true,             -- record what characters say to the player
    wordsShot = true,         -- a screenshot when a new text is shown in a dialogue window
    speech = true,            -- also record what characters say aloud nearby
    allies = true,            -- record the players met, and the game's lists of them
    chats = true,             -- record the exchanges with other players
    hideInterface = true,     -- hide the interface for screenshots of places and creatures
    combatShots = false,      -- take screenshots in combat, interface shown
    interval = 5,             -- seconds between two automatic screenshots
    debug = false,
    -- What has been seen already, shared by all characters of the account
    seen = { places = {}, creatures = {} },
    shots = {},               -- one entry per screenshot taken
    texts = {},               -- one entry per text recorded
    textKeys = {},            -- text fingerprint -> true, to record each text once
    players = {},             -- GUID -> what is known of a player met
    accounts = {},            -- BattleTag -> a Battle.net friend and their characters
    exchanges = {},           -- one entry per message exchanged with players
}

-- Fills in every missing key of `target` from `defaults`, recursively, without
-- touching the values the player already has.
local function ApplyDefaults(target, defaults)
    for key, value in pairs(defaults) do
        if type(value) == "table" then
            if type(target[key]) ~= "table" then target[key] = {} end
            ApplyDefaults(target[key], value)
        elseif target[key] == nil then
            target[key] = value
        end
    end
end

function ns.Print(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff7fc8e8Sightseer|r: " .. tostring(message))
end

function ns.Debug(message, ...)
    if ns.db and ns.db.debug then
        ns.Print("|cff888888" .. message:format(...) .. "|r")
    end
end

-- In combat or in instances, the game may hand addons a value as a secret:
-- reading, comparing or joining it raises an error. A secret reads as nil, so
-- that callers skip it as they skip a missing value.
function ns.NotSecret(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return value
end

-- Wraps a handler so that an error is reported once in the chat instead of
-- breaking the game's error frame at every event.
local reported = {}
function ns.Protect(where, handler)
    return function(...)
        local ok, err = pcall(handler, ...)
        if not ok and not reported[where] then
            reported[where] = true
            ns.Print(L.ERROR:format(where, tostring(err)))
        end
    end
end

-- Where the player stands, for the record of a screenshot or a text.
function ns.Place()
    local place = {
        zone = ns.NotSecret(GetRealZoneText()) or "",
        subzone = ns.NotSecret(GetSubZoneText()) or "",
    }
    local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    if mapID then
        place.map = mapID
        local position = C_Map.GetPlayerMapPosition(mapID, "player")
        if position then
            local x, y = position:GetXY()
            x, y = ns.NotSecret(x), ns.NotSecret(y)
            if x and y then
                place.x = math.floor(x * 1000 + 0.5) / 10
                place.y = math.floor(y * 1000 + 0.5) / 10
            end
        end
    end
    return place
end

-- The player's character, as "Name-Realm"; some servers give no realm name,
-- and the character is then named alone.
function ns.Character()
    local name = UnitName("player")
    local realm = GetRealmName()
    if realm and realm ~= "" then return ("%s-%s"):format(name, realm) end
    return name
end

-- The creature ID of a unit, from its GUID ("Creature-0-...-<id>-<spawn>").
function ns.CreatureID(unit)
    local guid = ns.NotSecret(UnitGUID(unit))
    if not guid then return nil end
    local kind, id = guid:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
    if kind == "Creature" or kind == "Vehicle" then return tonumber(id) end
    return nil
end

function ns.Now()
    return date("%Y-%m-%d %H:%M:%S")
end

-- Event dispatch: each file registers its handlers with ns.On.
local events = CreateFrame("Frame")
local handlers = {}

function ns.On(event, handler)
    if not handlers[event] then
        handlers[event] = {}
        -- An event the client does not know is skipped rather than raising an error
        if not pcall(events.RegisterEvent, events, event) then
            handlers[event] = nil
            return
        end
    end
    local list = handlers[event]
    list[#list + 1] = ns.Protect(event, handler)
end

events:SetScript("OnEvent", function(_, event, ...)
    local list = handlers[event]
    if not list then return end
    for _, handler in ipairs(list) do handler(...) end
end)

ns.On("ADDON_LOADED", function(name)
    if name ~= addonName then return end
    SightseerDB = SightseerDB or {}
    ApplyDefaults(SightseerDB, DEFAULTS)
    -- Records made on a server without realm name ended with a lone "-"
    for _, list in ipairs({ SightseerDB.shots, SightseerDB.texts }) do
        for _, entry in ipairs(list) do
            if type(entry.character) == "string" then entry.character = entry.character:gsub("%-$", "") end
        end
    end
    ns.db = SightseerDB
    if ns.BuildOptions then ns.BuildOptions() end
end)
