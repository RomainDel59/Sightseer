-- Chats: a record of the exchanges between the character and other players,
-- word for word: what is said nearby, in the group, the raid or the instance,
-- and in private. Public channels, the guild and its officers are left out.
--
-- Each message is kept with its channel, who said it, to whom when it is a
-- whisper, the place and the time. The other players met this way go to the
-- record of players.

local _, ns = ...

-- The channels recorded, by event; `here` marks those heard where the character stands
local CHANNELS = {
    CHAT_MSG_SAY = { kind = "say", here = true },
    CHAT_MSG_YELL = { kind = "yell", here = true },
    CHAT_MSG_EMOTE = { kind = "emote", here = true },
    CHAT_MSG_TEXT_EMOTE = { kind = "emote", here = true },
    CHAT_MSG_PARTY = { kind = "party" },
    CHAT_MSG_PARTY_LEADER = { kind = "party", leader = true },
    CHAT_MSG_RAID = { kind = "raid" },
    CHAT_MSG_RAID_LEADER = { kind = "raid", leader = true },
    CHAT_MSG_RAID_WARNING = { kind = "raid warning", leader = true },
    CHAT_MSG_INSTANCE_CHAT = { kind = "instance" },
    CHAT_MSG_INSTANCE_CHAT_LEADER = { kind = "instance", leader = true },
    CHAT_MSG_WHISPER = { kind = "whisper" },
    CHAT_MSG_WHISPER_INFORM = { kind = "whisper", sent = true },
    CHAT_MSG_BN_WHISPER = { kind = "Battle.net whisper", bnet = true },
    CHAT_MSG_BN_WHISPER_INFORM = { kind = "Battle.net whisper", bnet = true, sent = true },
}

local function Clean(value)
    value = ns.NotSecret(value)
    if type(value) ~= "string" or value == "" then return nil end
    return value
end

-- The BattleTag of a Battle.net friend: their name is protected, their tag is not.
local function BattleTag(accountID)
    accountID = ns.NotSecret(accountID)
    local api = C_BattleNet
    if not accountID or not api or not api.GetAccountInfoByID then return nil end
    local info = api.GetAccountInfoByID(accountID)
    return info and Clean(info.battleTag)
end

for event, channel in pairs(CHANNELS) do
    ns.On(event, function(text, name, language, _, _, _, _, _, _, _, _, guid, accountID)
        local db = ns.db
        if not db or not db.enabled or not db.chats then return end
        text = Clean(text)
        if not text then return end
        local other = channel.bnet and BattleTag(accountID) or Clean(name)
        local me = ns.Character()
        local entry = {
            kind = channel.kind,
            leader = channel.leader,
            text = text,
            language = Clean(language),
            time = ns.Now(),
            character = me,
            place = ns.Place(),
        }
        if channel.sent then
            entry.from, entry.to = me, other
        else
            entry.from = other
            if channel.kind == "whisper" or channel.bnet then entry.to = me end
        end
        guid = ns.NotSecret(guid)
        if guid and guid ~= ns.NotSecret(UnitGUID("player")) then
            entry.guid = guid
            ns.Players.Meet(guid, "chat", channel.here)
        end
        db.exchanges[#db.exchanges + 1] = entry
        ns.Debug("recorded %s of %s", channel.kind, entry.from or "?")
    end)
end
