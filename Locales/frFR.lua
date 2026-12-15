-- Interface strings, in French.

if GetLocale() ~= "frFR" then return end

local _, ns = ...
local L = ns.L

-- Options panel
L.OPTIONS_SUBTITLE = "Tient un carnet de voyage pendant que vous jouez : une capture de chaque lieu et de chaque créature découverts, et chaque parole que vous adressent les personnages rencontrés."
L.ENABLE = "Activer Sightseer"
L.ENABLE_TIP = "Désactivez pour arrêter toutes les captures et tous les relevés automatiques. Ce qui a été gardé jusqu'ici est conservé."

L.HEADING_SHOTS = "Captures"
L.PLACES = "Nouveaux lieux"
L.PLACES_TIP = "Une capture la première fois que vous entrez dans une zone, ou dans l'un des lieux nommés qu'elle contient."
L.FRIENDLY = "Nouveaux personnages"
L.FRIENDLY_TIP = "Une capture la première fois que vous ciblez un personnage amical, une fois pour chacun."
L.HOSTILE = "Nouvelles créatures"
L.HOSTILE_TIP = "Une capture la première fois que vous ciblez une créature hostile, une fois par espèce."
L.HIDE_INTERFACE = "Masquer l'interface"
L.HIDE_INTERFACE_TIP = "L'interface disparaît une fraction de seconde pendant les captures de lieux et de créatures, qui ne montrent alors que le monde. Le jeu ne le permet pas en combat, ni quand un personnage vous parle."
L.COMBAT_SHOTS = "Aussi en combat"
L.COMBAT_SHOTS_TIP = "Prendre aussi des captures en combat. L'interface y reste visible."
L.INTERVAL = "Au moins"
L.INTERVAL_TIP = "Temps entre deux captures automatiques. Un lieu ou une créature rencontrés entre-temps sont gardés pour une capture ultérieure."
L.SECONDS = "%d s"

L.HEADING_WORDS = "Paroles"
L.WORDS = "Recopier ce que disent les personnages"
L.WORDS_TIP = "Chaque conversation, texte de quête, livre et lettre, mot pour mot, avec celui qui parle, le lieu et l'heure. Chaque texte n'est recopié qu'une fois."
L.WORDS_SHOT = "Capturer les nouveaux dialogues"
L.WORDS_SHOT_TIP = "Une capture de la fenêtre de dialogue, interface visible, la première fois qu'un texte y apparaît."
L.SPEECH = "Aussi ce qu'ils disent à voix haute"
L.SPEECH_TIP = "Recopier aussi ce que les personnages disent, crient, chuchotent ou font près de vous."

L.HEADING_PLAYERS = "Joueurs"
L.ALLIES = "Garder trace des joueurs rencontrés"
L.ALLIES_TIP = "Chaque joueur de votre groupe, ciblé ou qui vous parle : quand et où vous l'avez rencontré la première et la dernière fois, sa classe, sa race, son niveau et sa guilde. Garde aussi les alliés récents du menu social avec leurs interactions, vos amis et vos amis Battle.net."
L.CHATS = "Recopier vos échanges avec les joueurs"
L.CHATS_TIP = "Ce que vous et les autres joueurs dites à proximité, en groupe, en raid ou en instance, et en privé, mot pour mot, avec le lieu et l'heure. Les canaux publics et la guilde sont laissés de côté."

L.OPTIONS_FOOTER = "Les captures sont enregistrées par le jeu dans son dossier Screenshots. Le relevé de Sightseer, avec le lieu et le sujet de chaque capture, chaque texte, les joueurs rencontrés et vos échanges avec eux, est dans WTF/Account/<compte>/SavedVariables/Sightseer.lua, écrit quand vous vous déconnectez ou tapez /reload. Tapez /sightseer help pour les commandes."

L.SUMMARY = "%d captures, %d textes, %d messages ; %d lieux, %d créatures et %d joueurs rencontrés."

-- Commands
L.HELP = "Commandes : /sightseer (options), /sightseer shot (une capture sans interface), /sightseer status, /sightseer on | off, /sightseer forget places | creatures | all (les reprendre), /sightseer debug."
L.STATUS_ON = "Sightseer est activé."
L.STATUS_OFF = "Sightseer est désactivé."
L.SHOT_BUSY = "Une capture est déjà en cours."
L.FORGOTTEN = "Oublié : ils seront repris à votre prochain passage."
L.FORGET_USAGE = "Usage : /sightseer forget places | creatures | all"
L.DEBUG_ON = "Messages de débogage activés."
L.DEBUG_OFF = "Messages de débogage désactivés."
L.ERROR = "erreur dans %s : %s"

-- Key bindings
L.BINDING_SHOT = "Capture sans interface"
