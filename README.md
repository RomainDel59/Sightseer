<p align="center"><img src="media/logo-400.png" alt="Sightseer logo" width="200"></p>

# Sightseer

*Keep the road, not just the loot.*

Sightseer is a World of Warcraft addon that keeps a travel record while you play, so that you never have to stop and think about it: a screenshot of every new place and creature you meet, and every word the characters you meet say to you. It is made for players who write about their adventures, draw them, or simply want to remember them.

Sightseer is made for **World of Warcraft: Forever** (interface 1.60.1).

## What it does

### Screenshots

| When | What | Interface |
|---|---|---|
| You enter a zone, or a named area within it, for the first time | the place | hidden |
| You target a friendly character for the first time | the character | hidden |
| You target a hostile creature for the first time, once for each kind | the creature | hidden |
| A dialogue window shows a text for the first time | the dialogue | shown |
| You press the key bound to *Screenshot without interface*, or type `/sightseer shot` | whatever you look at | hidden |

To take a screenshot without the interface, Sightseer hides it for a fraction of a second, the time the game needs to capture the screen. The game does not allow addons to hide it in combat, nor while a character is talking to you: those screenshots keep the interface. By default, Sightseer takes no screenshot in combat, and keeps the place or creature for a later one.

A place or a creature counts as seen once its screenshot is taken, for all the characters of your account. A minimum interval between two automatic screenshots (5 seconds by default) keeps your Screenshots folder from filling up.

### Words

Sightseer copies, word for word, every text a character says to you:

- conversations, with the choices they offer;
- quest texts: when a quest is offered, while it is in progress, and when it is completed;
- books, letters and plaques, page by page;
- optionally, what characters say, yell, whisper or do near you.

Each text is recorded once, with the speaker, the place, the time and the character who heard it.

### The record

Screenshots are saved by the game in its `Screenshots` folder, as usual. Sightseer's record is in `WTF/Account/<account>/SavedVariables/Sightseer.lua`, written when you log out or type `/reload`:

- `shots`: for each screenshot, its expected file name, what it shows (place, creature with its ID, level and classification, dialogue), where it was taken (zone, area, map coordinates) and when; screenshots you take yourself are recorded too, with their place;
- `texts`: every text, with its kind, speaker, title, place and time.

The game does not tell addons the name of the file it writes; it names it after the moment of the capture, so the expected name may differ from the actual one by a second.

## Commands

| Command | Effect |
|---|---|
| `/sightseer` or `/seer` | opens the options |
| `/sightseer shot` | a screenshot without interface |
| `/sightseer status` | what has been kept so far |
| `/sightseer on`, `/sightseer off` | turns Sightseer on or off |
| `/sightseer forget places` \| `creatures` \| `all` | forgets what was seen, to take it again |
| `/sightseer debug` | explains in the chat why a screenshot was or was not taken |

## Languages

Sightseer speaks English and French. See [CONTRIBUTING.md](CONTRIBUTING.md) to add a language.

## License

GPL-3.0-or-later, see [LICENSE](LICENSE).
