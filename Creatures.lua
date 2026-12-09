-- Creatures: a clean screenshot the first time the player targets a character
-- or a creature, friendly or hostile, each kind of creature once.
--
-- A creature counts as seen once its screenshot is taken: one targeted in
-- combat, when screenshots are not taken in combat, is kept for the next time.

local _, ns = ...

local AIM_DELAY = 0.3   -- seconds left to the camera to turn toward the target

local function Describe(unit, id)
    return {
        kind = "creature",
        subject = ns.NotSecret(UnitName(unit)),
        id = id,
        level = ns.NotSecret(UnitLevel(unit)),
        classification = ns.NotSecret(UnitClassification(unit)),
        type = ns.NotSecret(UnitCreatureType(unit)),
        hostile = UnitCanAttack("player", unit) and true or false,
    }
end

local function Check()
    local db = ns.db
    if not db or not db.enabled then return end
    if not UnitExists("target") or UnitIsPlayer("target") or UnitPlayerControlled("target") then return end
    local id = ns.CreatureID("target")
    if not id or db.seen.creatures[id] then return end
    local hostile = UnitCanAttack("player", "target")
    if hostile and not db.hostile then return end
    if not hostile and not db.friendly then return end

    C_Timer.After(AIM_DELAY, ns.Protect("creatures", function()
        if ns.CreatureID("target") ~= id or db.seen.creatures[id] then return end
        local shot = Describe("target", id)
        if ns.Camera.Take(shot, true) then
            db.seen.creatures[id] = shot.subject or true
        end
    end))
end

ns.On("PLAYER_TARGET_CHANGED", Check)
