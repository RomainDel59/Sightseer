-- Camera: takes the screenshots and keeps a record of each one.
--
-- A clean screenshot hides the whole interface for a fraction of a second, the
-- time the game needs to capture the screen, then shows it again. The game
-- forbids addons to hide the interface in combat, and hiding it while a
-- character is talking to the player would close the dialogue window: such
-- screenshots keep the interface.
--
-- The game does not tell addons the name of the file it writes. It names it
-- after the moment of the capture (WoWScrnShot_MMDDYY_HHMMSS), so the record
-- gives the name expected from that moment; it may differ by a second.

local _, ns = ...

local Camera = {}
ns.Camera = Camera

local SAFETY_DELAY = 3     -- seconds after which the interface is shown again whatever happens
local HIDE_DELAY = 0.1     -- seconds left to the game to redraw the screen without the interface

local current              -- the screenshot being taken, if any
local hidden = false       -- whether Sightseer hid the interface
local lastAuto = 0         -- GetTime() of the last automatic screenshot

local function ShowInterface()
    if not hidden then return end
    if InCombatLockdown() then
        -- Shown again as soon as the fight ends
        return
    end
    hidden = false
    if not UIParent:IsShown() then UIParent:Show() end
end

local function ExpectedFile()
    local format = (GetCVar and GetCVar("screenshotFormat")) or "jpg"
    if format == "jpeg" then format = "jpg" end
    return ("WoWScrnShot_%s.%s"):format(date("%m%d%y_%H%M%S"), format)
end

local function Record(shot)
    local list = ns.db.shots
    list[#list + 1] = shot
end

-- Whether the interface may be hidden right now.
local function CanHideInterface()
    return ns.db.hideInterface and not InCombatLockdown() and not UnitExists("npc")
        and UIParent:IsShown()
end

-- Takes a screenshot. `shot` describes it (kind, subject...) and is completed
-- with the place, the time and the file name. `clean` asks for the interface
-- to be hidden; `manual` bypasses the interval between automatic screenshots.
-- Returns whether the screenshot was taken.
function Camera.Take(shot, clean, manual)
    local db = ns.db
    if not db or current then return false end
    if not manual then
        if not db.enabled then return false end
        if GetTime() - lastAuto < db.interval then
            ns.Debug("skipped %s: too soon after the last screenshot", shot.kind)
            return false
        end
        if InCombatLockdown() and not db.combatShots then
            ns.Debug("skipped %s: in combat", shot.kind)
            return false
        end
        lastAuto = GetTime()
    end

    shot.time = ns.Now()
    shot.character = ns.Character()
    shot.place = ns.Place()
    shot.clean = clean and CanHideInterface() or false
    current = shot

    if shot.clean then
        hidden = true
        UIParent:Hide()
    end
    C_Timer.After(shot.clean and HIDE_DELAY or 0, function()
        if current ~= shot then return end
        shot.file = ExpectedFile()
        Screenshot()
    end)
    C_Timer.After(SAFETY_DELAY, function()
        if current == shot then current = nil end
        ShowInterface()
    end)
    return true
end

ns.On("SCREENSHOT_SUCCEEDED", function()
    if current then
        Record(current)
        ns.Debug("screenshot %s (%s)", current.file or "?", current.kind)
        current = nil
    elseif ns.db then
        -- A screenshot the player took: recorded too, to know where it was taken
        Record({ kind = "player", time = ns.Now(), character = ns.Character(), place = ns.Place(),
            file = ExpectedFile() })
    end
    ShowInterface()
end)

ns.On("SCREENSHOT_FAILED", function()
    if current then ns.Debug("screenshot failed (%s)", current.kind) end
    current = nil
    ShowInterface()
end)

ns.On("PLAYER_REGEN_ENABLED", ShowInterface)
