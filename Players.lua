-- Players: a record of the players the character meets, kept under their GUID.
--
-- A player is met when they are in the character's group, targeted, or
-- exchange words with the character: Sightseer keeps when and where it saw
-- them the first and the last time, and what it learned about them. The
-- game's own lists add what they know: the recent allies of the social window
-- with their interactions (the game forgets old ones, Sightseer keeps them),
-- the friends list, and the Battle.net friends.

local _, ns = ...

local SETTLE_DELAY = 2   -- seconds to gather the bursts of list updates into one reading
local MAX_DEPTH = 8      -- nesting deeper than this is not data worth keeping

local Players = {}
ns.Players = Players

-- Copies what the game gives, leaving out what cannot be saved: secrets,
-- functions, and the protected Battle.net names, which only the game can read.
local function Copy(value, depth)
    value = ns.NotSecret(value)
    local kind = type(value)
    if kind == "string" then return not value:find("^|K") and value or nil end
    if kind == "number" or kind == "boolean" then return value end
    if kind ~= "table" or depth > MAX_DEPTH then return nil end
    local copy = {}
    for key, item in pairs(value) do
        key = ns.NotSecret(key)
        if type(key) == "string" or type(key) == "number" then
            copy[key] = Copy(item, depth + 1)
        end
    end
    return copy
end

-- A text that is the same for two equal tables, to recognize an entry already kept.
local function Fingerprint(value)
    if type(value) ~= "table" then return type(value) .. ":" .. tostring(value) end
    local keys = {}
    for key in pairs(value) do keys[#keys + 1] = key end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    local parts = {}
    for _, key in ipairs(keys) do parts[#parts + 1] = tostring(key) .. "=" .. Fingerprint(value[key]) end
    return "{" .. table.concat(parts, ",") .. "}"
end

local function IsPlayerGUID(value)
    return type(value) == "string" and value:match("^Player%-%d+%-%x+$") ~= nil
end

-- The GUID of the player an entry describes, wherever the game put it: in the
-- character's own part first, then anywhere else, the character's GUID aside.
local function Search(value, depth, own)
    if IsPlayerGUID(value) and value ~= own then return value end
    if type(value) ~= "table" or depth > MAX_DEPTH then return nil end
    for _, item in pairs(value) do
        local guid = Search(item, depth + 1, own)
        if guid then return guid end
    end
    return nil
end

local function FindGUID(data)
    if type(data) ~= "table" then return nil end
    local own = ns.NotSecret(UnitGUID("player"))
    return Search(data.characterData, 0, own) or Search(data, 0, own)
end

-- Sets the fields of `values` that are known, keeping the old ones otherwise.
local function Update(player, values)
    for key, value in pairs(values) do
        value = ns.NotSecret(value)
        if value ~= nil and value ~= "" then player[key] = value end
    end
end

-- The record of a player, created on first sight, completed with what the
-- game tells of anyone it has met from their GUID alone.
local function Get(guid)
    local db = ns.db
    local player = db.players[guid]
    if not player then
        player = { guid = guid }
        db.players[guid] = player
        ns.Debug("player %s recorded", guid)
    end
    if GetPlayerInfoByGUID then
        local class, classFile, race, raceFile, sex, name, realm, level = GetPlayerInfoByGUID(guid)
        Update(player, { name = name, realm = realm, class = class, classFile = classFile,
            race = race, raceFile = raceFile, sex = sex, level = level })
    end
    return player
end

-- The record of a player the game tells of, without meeting them: a player
-- on one of its lists. Nil for the character itself, or when nothing is kept.
local function Know(guid)
    local db = ns.db
    guid = ns.NotSecret(guid)
    if not db or not db.enabled or not db.allies or not IsPlayerGUID(guid) then return nil end
    if guid == ns.NotSecret(UnitGUID("player")) then return nil end
    return Get(guid)
end

-- Keeps `meeting` as the first or the last meeting with a player when it is
-- earlier or later than those known. Times read "YYYY-MM-DD HH:MM:SS", which
-- sort as text.
local function Consider(player, meeting)
    if not player.firstMet or meeting.time < player.firstMet.time then player.firstMet = meeting end
    if not player.lastMet or meeting.time >= player.lastMet.time then player.lastMet = meeting end
end

-- Notes a meeting with a player now. `how` says how they were met, and `here`
-- whether they stood near the character, whose place is then kept.
function Players.Meet(guid, how, here)
    local player = Know(guid)
    if not player then return nil end
    Consider(player, { time = ns.Now(), how = how, character = ns.Character(),
        place = here and ns.Place() or nil })
    return player
end

-- What a visible unit shows of a player: more than the GUID alone tells.
local function Look(unit, how)
    if not UnitIsPlayer(unit) or UnitIsUnit(unit, "player") then return end
    local player = Players.Meet(UnitGUID(unit), how, true)
    if not player then return end
    local _, _, raceID = UnitRace(unit)
    local faction, factionName = UnitFactionGroup(unit)
    local guild, guildRank = GetGuildInfo(unit)
    Update(player, { level = UnitLevel(unit), raceID = raceID, faction = faction, factionName = factionName,
        guild = guild, guildRank = guildRank })
end

-- Moves the interactions of a recent ally entry into the player's history, each once.
local function KeepInteractions(ally, data)
    local holder = type(data.interactionData) == "table" and data.interactionData or data
    local interactions = holder.interactions
    if type(interactions) ~= "table" then return end
    local known = {}
    for _, interaction in ipairs(ally.interactions) do known[Fingerprint(interaction)] = true end
    for _, interaction in ipairs(interactions) do
        local key = Fingerprint(interaction)
        if not known[key] then
            known[key] = true
            ally.interactions[#ally.interactions + 1] = interaction
        end
    end
    holder.interactions = nil
end

-- Each interaction the game listed with a recent ally tells when and where
-- the character was with them: a meeting.
local function MeetInInteractions(player)
    for _, interaction in ipairs(player.ally and player.ally.interactions or {}) do
        local timestamp = tonumber(interaction.timestamp)
        if timestamp then
            local context = type(interaction.contextData) == "table" and interaction.contextData or {}
            Consider(player, { time = date("%Y-%m-%d %H:%M:%S", timestamp),
                how = interaction.description or "recent allies",
                place = context.locationName and { zone = context.locationName } or nil })
        end
    end
end

-- Keeps an entry of one of the game's lists under `field` of the player's
-- record, with the last time it was seen there.
local function List(guid, field, data)
    local player = Know(guid)
    if not player then return nil end
    local listed = player[field] or {}
    player[field] = listed
    listed.lastListed = ns.Now()
    listed.data = data
    return listed
end

-- The game gives no date for a contact: a contact is dated only when the game
-- announces its addition while Sightseer runs. The announcements wait here
-- for the next reading of the lists to tell whose they are: Battle.net ones
-- by account ID, the friends list's by name.
local addedAccounts, addedNames = {}, {}

local function NameKey(name)
    return type(name) == "string" and name:match("^[^-]+"):lower() or nil
end

local function Announced()
    return { time = ns.Now(), character = ns.Character(), place = ns.Place() }
end

local function DateAddition(listed, accountID, name)
    local added = accountID and addedAccounts[accountID] or addedNames[NameKey(name) or ""]
    if added and not listed.addedAt then listed.addedAt = added end
end

local function ReadRecentAllies()
    local api = C_RecentAllies
    if not api or not api.GetRecentAllies then return end
    if api.IsSystemEnabled and not api.IsSystemEnabled() then return end
    if api.IsRecentAllyDataReady and not api.IsRecentAllyDataReady() then
        -- The game announces the list once it has it
        if api.TryRequestRecentAlliesData then api.TryRequestRecentAlliesData() end
        return
    end
    for _, entry in ipairs(api.GetRecentAllies() or {}) do
        local data = Copy(entry, 0)
        local guid = FindGUID(data)
        local ally = guid and List(guid, "ally", data)
        if ally then
            ally.interactions = ally.interactions or {}
            KeepInteractions(ally, data)
            MeetInInteractions(ns.db.players[guid])
        end
    end
end

local function ReadFriends()
    local api = C_FriendList
    if not api or not api.GetNumFriends or not api.GetFriendInfoByIndex then return end
    for index = 1, api.GetNumFriends() or 0 do
        local data = Copy(api.GetFriendInfoByIndex(index), 0)
        local guid = FindGUID(data)
        local contact = guid and List(guid, "contact", data)
        if contact then DateAddition(contact, nil, data.name) end
    end
end

-- Battle.net friends are accounts: kept under their BattleTag, and linked to
-- the characters they are seen playing. A friend without a BattleTag is a
-- contact made in the game, whose entry has nothing that stays the same from
-- one session to the next: it is kept on the records of its characters.
local function ReadBattleNetFriends()
    local api = C_BattleNet
    if not BNGetNumFriends or not api or not api.GetFriendAccountInfo then return end
    local accounts = ns.db.accounts
    for index = 1, BNGetNumFriends() or 0 do
        local data = Copy(api.GetFriendAccountInfo(index), 0)
        if type(data) == "table" then
            local accountID = data.bnetAccountID
            local tag = data.battleTag ~= "" and data.battleTag or nil
            local account
            if tag then
                account = accounts[tag] or { characters = {} }
                accounts[tag] = account
                account.lastListed = ns.Now()
                account.data = data
                DateAddition(account, accountID)
            end
            local count = api.GetFriendNumGameAccounts and api.GetFriendNumGameAccounts(index) or 0
            for game = 1, count do
                local guid = FindGUID(Copy(api.GetFriendGameAccountInfo(index, game), 0))
                if account then
                    local player = guid and Know(guid)
                    if player then
                        account.characters[guid] = player.name or true
                        player.battleTag = tag
                    end
                else
                    local contact = guid and List(guid, "contact", data)
                    if contact then DateAddition(contact, accountID) end
                end
            end
        end
    end
end

local function ReadLists()
    local db = ns.db
    if not db or not db.enabled or not db.allies then return end
    ns.Protect("recent allies", ReadRecentAllies)()
    ns.Protect("friends", ReadFriends)()
    ns.Protect("Battle.net friends", ReadBattleNetFriends)()
end

local pending = false
local function Schedule()
    if pending then return end
    pending = true
    C_Timer.After(SETTLE_DELAY, function()
        pending = false
        ReadLists()
    end)
end

local function MeetGroup()
    local count = GetNumGroupMembers and GetNumGroupMembers() or 0
    local prefix = IsInRaid() and "raid" or "party"
    for index = 1, count do
        local unit = prefix .. index
        if UnitExists(unit) then Look(unit, "group") end
    end
end

ns.On("PLAYER_TARGET_CHANGED", function() Look("target", "target") end)
ns.On("GROUP_ROSTER_UPDATE", function()
    MeetGroup()
    Schedule()
end)
ns.On("PLAYER_ENTERING_WORLD", function()
    MeetGroup()
    -- The friends list is only filled once the game is asked for it
    if C_FriendList and C_FriendList.ShowFriends then C_FriendList.ShowFriends() end
    Schedule()
end)
ns.On("RECENT_ALLIES_DATA_READY", Schedule)
ns.On("RECENT_ALLIES_CACHE_UPDATE", Schedule)
ns.On("RECENT_ALLY_DATA_UPDATED", Schedule)
ns.On("FRIENDLIST_UPDATE", Schedule)
ns.On("BN_FRIEND_INFO_CHANGED", Schedule)
ns.On("BN_FRIEND_LIST_SIZE_CHANGED", Schedule)

-- A new Battle.net friend, or a contact made in the game, is announced by an alert
local ADDED = { FRIEND_ADDED = true, BATTLETAG_FRIEND_ADDED = true, TITLE_FRIEND_ADDED = true }
ns.On("CHAT_MSG_BN_INLINE_TOAST_ALERT", function(process, _, _, _, _, _, _, _, _, _, _, _, accountID)
    accountID = ns.NotSecret(accountID)
    if ADDED[ns.NotSecret(process)] and accountID then
        addedAccounts[accountID] = Announced()
        Schedule()
    end
end)

-- A new friend of the friends list is announced by a system message
local addedPattern
ns.On("CHAT_MSG_SYSTEM", function(text)
    text = ns.NotSecret(text)
    if type(text) ~= "string" or type(ERR_FRIEND_ADDED_S) ~= "string" then return end
    if not addedPattern then
        local escaped = ERR_FRIEND_ADDED_S:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0")
        addedPattern = "^" .. escaped:gsub("%%s", "(.+)") .. "$"
    end
    local name = text:match(addedPattern)
    if name then
        addedNames[NameKey(name)] = Announced()
        Schedule()
    end
end)

-- Being on one of the game's lists was once taken for a meeting: such
-- meetings are forgotten, and the lists' interactions give the true ones.
local LISTS = { ["recent allies"] = true, ["friends list"] = true, ["Battle.net friends"] = true }
ns.On("ADDON_LOADED", function(name)
    if name ~= ns.ADDON_NAME or not ns.db then return end
    for _, player in pairs(ns.db.players) do
        if player.firstMet and LISTS[player.firstMet.how] and not player.firstMet.place then player.firstMet = nil end
        if player.lastMet and LISTS[player.lastMet.how] and not player.lastMet.place then player.lastMet = nil end
        MeetInInteractions(player)
    end
    -- The exchanges recorded tell when the character talked with a player
    local HERE = { say = true, yell = true, emote = true }
    for _, exchange in ipairs(ns.db.exchanges) do
        local player = exchange.guid and ns.db.players[exchange.guid]
        if player then
            Consider(player, { time = exchange.time, how = "chat", character = exchange.character,
                place = HERE[exchange.kind] and exchange.place or nil })
        end
    end
    -- An account without BattleTag was once kept under an empty one, then as
    -- "bnetAccount"; the friends list's entries as "friend". All are contacts.
    local untagged = ns.db.accounts[""]
    if untagged then
        for guid in pairs(untagged.characters or {}) do
            local player = ns.db.players[guid]
            if player then
                player.battleTag = nil
                player.contact = player.contact or { data = untagged.data }
            end
        end
        ns.db.accounts[""] = nil
    end
    for _, player in pairs(ns.db.players) do
        if player.bnetAccount then
            player.contact = player.contact or { data = player.bnetAccount }
            player.bnetAccount = nil
        end
        if player.friend then
            player.contact = player.contact or player.friend
            player.friend = nil
        end
        -- The first sight of an entry on a list was no date of the game's: forgotten
        if player.ally then player.ally.firstListed = nil end
        if player.contact then player.contact.firstListed = nil end
    end
    for _, account in pairs(ns.db.accounts) do account.firstListed = nil end
end)
