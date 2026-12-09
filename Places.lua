-- Places: a clean screenshot the first time the player enters a place, that is
-- a zone, or one of the named areas within it.
--
-- A place counts as seen once its screenshot is taken: a place crossed in
-- combat, in flight or as a ghost is kept for a later visit.

local _, ns = ...

local SETTLE_DELAY = 1.5   -- seconds left to the camera and the loading screen to settle

local function Key(place)
    if place.subzone ~= "" and place.subzone ~= place.zone then
        return place.zone .. " / " .. place.subzone
    end
    return place.zone
end

local function Check()
    local db = ns.db
    if not db or not db.enabled or not db.places then return end
    local place = ns.Place()
    if place.zone == "" then return end
    local key = Key(place)
    if db.seen.places[key] then return end
    if UnitOnTaxi("player") or UnitIsDeadOrGhost("player") then
        ns.Debug("place %s kept for later", key)
        return
    end
    if ns.Camera.Take({ kind = "place", subject = key }, true) then
        db.seen.places[key] = ns.Now()
    end
end

local pending = false
local function Schedule()
    if pending then return end
    pending = true
    C_Timer.After(SETTLE_DELAY, function()
        pending = false
        ns.Protect("places", Check)()
    end)
end

ns.On("ZONE_CHANGED", Schedule)
ns.On("ZONE_CHANGED_INDOORS", Schedule)
ns.On("ZONE_CHANGED_NEW_AREA", Schedule)
ns.On("PLAYER_ENTERING_WORLD", Schedule)
-- A place crossed in combat is taken once the fight ends, if the player is still there
ns.On("PLAYER_REGEN_ENABLED", Schedule)
