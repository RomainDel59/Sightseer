-- Slash commands: /sightseer, or /seer

local _, ns = ...
local L = ns.L

local function Count(map)
    local n = 0
    for _ in pairs(map) do n = n + 1 end
    return n
end

-- What Sightseer has kept so far, in one line.
function ns.Summary()
    local db = ns.db
    return L.SUMMARY:format(#db.shots, #db.texts, #db.exchanges, Count(db.seen.places), Count(db.seen.creatures),
        Count(db.players))
end

-- A clean screenshot on demand, outside the automatic ones.
function ns.TakeShot()
    if not ns.db then return end
    if not ns.Camera.Take({ kind = "manual" }, true, true) then ns.Print(L.SHOT_BUSY) end
end

local function Forget(what)
    local db = ns.db
    if what == "places" or what == "all" then db.seen.places = {} end
    if what == "creatures" or what == "all" then db.seen.creatures = {} end
    if what == "places" or what == "creatures" or what == "all" then
        ns.Print(L.FORGOTTEN)
    else
        ns.Print(L.FORGET_USAGE)
    end
end

SLASH_SIGHTSEER1 = "/sightseer"
SLASH_SIGHTSEER2 = "/seer"
SlashCmdList.SIGHTSEER = ns.Protect("command", function(input)
    if not ns.db then return end
    local command, rest = (input or ""):match("^%s*(%S*)%s*(.-)%s*$")
    command = command:lower()
    if command == "" or command == "options" then
        ns.OpenOptions()
    elseif command == "shot" then
        ns.TakeShot()
    elseif command == "status" then
        ns.Print((ns.db.enabled and L.STATUS_ON or L.STATUS_OFF) .. " " .. ns.Summary())
    elseif command == "on" or command == "off" then
        ns.db.enabled = command == "on"
        ns.Print(ns.db.enabled and L.STATUS_ON or L.STATUS_OFF)
    elseif command == "forget" then
        Forget(rest:lower())
    elseif command == "debug" then
        ns.db.debug = not ns.db.debug
        ns.Print(ns.db.debug and L.DEBUG_ON or L.DEBUG_OFF)
    else
        ns.Print(L.HELP)
    end
end)
