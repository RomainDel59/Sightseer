-- Words: a record of every text a character says to the player, word for word.
--
-- Dialogue windows (conversations, quests, books and letters being read) are
-- recorded when they open, with a screenshot of the window if the player
-- wants one; what characters say aloud nearby is recorded from the chat.
-- Each text is recorded once, the first time it is seen.

local _, ns = ...

local DRAW_DELAY = 0.2   -- seconds left to the game to draw the dialogue window

local function Clean(text)
    text = ns.NotSecret(text)
    if type(text) ~= "string" or text == "" then return nil end
    return text
end

-- Records `entry` if its text was never seen. Returns whether it was new.
local function Keep(entry)
    local db = ns.db
    if not db or not db.enabled or not db.words or not entry.text then return false end
    local key = table.concat({ entry.kind, entry.speaker or "", entry.title or "", entry.text }, "\31")
    if db.textKeys[key] then return false end
    db.textKeys[key] = true
    entry.time = ns.Now()
    entry.character = ns.Character()
    entry.place = ns.Place()
    db.texts[#db.texts + 1] = entry
    ns.Debug("recorded %s of %s", entry.kind, entry.speaker or "?")
    return true
end

-- The character the player is talking to.
local function Speaker(entry)
    entry.speaker = ns.NotSecret(UnitName("npc"))
    entry.id = ns.CreatureID("npc")
    return entry
end

-- Records a dialogue window and, when its text is new, takes a screenshot of it.
local function Dialogue(entry)
    if not Keep(entry) or not ns.db.wordsShot then return end
    C_Timer.After(DRAW_DELAY, ns.Protect("dialogue", function()
        ns.Camera.Take({ kind = "dialogue", subject = entry.speaker, title = entry.title }, false)
    end))
end

ns.On("GOSSIP_SHOW", function()
    local text = C_GossipInfo and C_GossipInfo.GetText and C_GossipInfo.GetText()
        or (GetGossipText and GetGossipText())
    local entry = Speaker({ kind = "gossip", text = Clean(text) })
    if C_GossipInfo and C_GossipInfo.GetOptions then
        local options = {}
        for _, option in ipairs(C_GossipInfo.GetOptions() or {}) do
            local name = Clean(option.name)
            if name then options[#options + 1] = name end
        end
        if #options > 0 then entry.options = options end
    end
    Dialogue(entry)
end)

ns.On("QUEST_GREETING", function()
    Dialogue(Speaker({ kind = "greeting", text = Clean(GetGreetingText()) }))
end)

ns.On("QUEST_DETAIL", function()
    Dialogue(Speaker({ kind = "quest", title = Clean(GetTitleText()), text = Clean(GetQuestText()),
        objectives = Clean(GetObjectiveText()), questID = GetQuestID and GetQuestID() or nil }))
end)

ns.On("QUEST_PROGRESS", function()
    Dialogue(Speaker({ kind = "progress", title = Clean(GetTitleText()), text = Clean(GetProgressText()),
        questID = GetQuestID and GetQuestID() or nil }))
end)

ns.On("QUEST_COMPLETE", function()
    Dialogue(Speaker({ kind = "completion", title = Clean(GetTitleText()), text = Clean(GetRewardText()),
        questID = GetQuestID and GetQuestID() or nil }))
end)

-- Books, letters, plaques: one entry per page
ns.On("ITEM_TEXT_READY", function()
    Dialogue({ kind = "reading", speaker = Clean(ItemTextGetItem()), text = Clean(ItemTextGetText()),
        page = ItemTextGetPage and ItemTextGetPage() or nil })
end)

-- What characters say aloud, yell, whisper or do nearby
local SPEECH = {
    CHAT_MSG_MONSTER_SAY = "say",
    CHAT_MSG_MONSTER_YELL = "yell",
    CHAT_MSG_MONSTER_WHISPER = "whisper",
    CHAT_MSG_MONSTER_EMOTE = "emote",
    CHAT_MSG_RAID_BOSS_EMOTE = "emote",
    CHAT_MSG_RAID_BOSS_WHISPER = "whisper",
}
for event, kind in pairs(SPEECH) do
    ns.On(event, function(text, speaker)
        if not ns.db or not ns.db.speech then return end
        local name = Clean(speaker)
        text = Clean(text)
        -- Emotes name their author with %s
        if text and name then text = text:gsub("%%s", name) end
        Keep({ kind = kind, speaker = name, text = text })
    end)
end
