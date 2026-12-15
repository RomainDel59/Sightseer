-- Interface strings, in English. English is the default language: any string
-- that a translation leaves out falls back to the text below.

local _, ns = ...

local L = {}
ns.L = L

-- Options panel
L.OPTIONS_SUBTITLE = "Keeps a travel record while you play: a screenshot of each new place and creature, and every word the characters you meet say to you."
L.ENABLE = "Enable Sightseer"
L.ENABLE_TIP = "Turn off to stop every automatic screenshot and record. What was kept so far is kept."

L.HEADING_SHOTS = "Screenshots"
L.PLACES = "New places"
L.PLACES_TIP = "A screenshot the first time you enter a zone, or one of the named areas within it."
L.FRIENDLY = "New characters"
L.FRIENDLY_TIP = "A screenshot the first time you target a friendly character, once for each of them."
L.HOSTILE = "New creatures"
L.HOSTILE_TIP = "A screenshot the first time you target a hostile creature, once for each kind."
L.HIDE_INTERFACE = "Hide the interface"
L.HIDE_INTERFACE_TIP = "The interface disappears for a fraction of a second during screenshots of places and creatures, which then show the world alone. The game does not allow it in combat, nor while a character is talking to you."
L.COMBAT_SHOTS = "Also in combat"
L.COMBAT_SHOTS_TIP = "Take screenshots in combat too. The interface stays visible on them."
L.INTERVAL = "At least"
L.INTERVAL_TIP = "Time between two automatic screenshots. A place or a creature met in between is kept for a later screenshot."
L.SECONDS = "%d s"

L.HEADING_WORDS = "Words"
L.WORDS = "Record what characters say"
L.WORDS_TIP = "Every conversation, quest text, book and letter, word for word, with the speaker, the place and the time. Each text is recorded once."
L.WORDS_SHOT = "Screenshot of new dialogues"
L.WORDS_SHOT_TIP = "A screenshot of the dialogue window, interface shown, the first time a text appears in it."
L.SPEECH = "Also what they say aloud"
L.SPEECH_TIP = "Also record what characters say, yell, whisper or do near you."

L.HEADING_PLAYERS = "Players"
L.ALLIES = "Record the players you meet"
L.ALLIES_TIP = "Each player in your group, targeted or talking with you: when and where you met them first and last, their class, race, level and guild. Also keeps the recent allies of the social window with their interactions, your friends and your Battle.net friends."
L.CHATS = "Record your exchanges with players"
L.CHATS_TIP = "What you and other players say nearby, in your group, raid or instance, and in private, word for word, with the place and the time. Public channels and the guild are left out."

L.OPTIONS_FOOTER = "Screenshots are saved by the game in its Screenshots folder. Sightseer's record, with the place and subject of each screenshot, every text, the players met and your exchanges with them, is in WTF/Account/<account>/SavedVariables/Sightseer.lua, written when you log out or type /reload. Type /sightseer help for the commands."

L.SUMMARY = "%d screenshots, %d texts, %d messages; %d places, %d creatures and %d players met."

-- Commands
L.HELP = "Commands: /sightseer (options), /sightseer shot (a screenshot without interface), /sightseer status, /sightseer on | off, /sightseer forget places | creatures | all (take them again), /sightseer debug."
L.STATUS_ON = "Sightseer is on."
L.STATUS_OFF = "Sightseer is off."
L.SHOT_BUSY = "A screenshot is already being taken."
L.FORGOTTEN = "Forgotten: they will be taken again on your next visit."
L.FORGET_USAGE = "Usage: /sightseer forget places | creatures | all"
L.DEBUG_ON = "Debug messages on."
L.DEBUG_OFF = "Debug messages off."
L.ERROR = "error in %s: %s"

-- Key bindings
L.BINDING_SHOT = "Screenshot without interface"
