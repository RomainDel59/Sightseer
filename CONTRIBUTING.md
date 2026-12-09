# Contributing to Sightseer

## Deploying to the game

`deploy.sh` copies the addon into the game's `Interface/AddOns` folder. It needs a Bash shell (Git Bash on Windows).

1. Copy `.env.example` to `.env`.
2. Set `WOW_ADDONS_DIR` in `.env` to the `Interface/AddOns` folder of your game installation. `.env` is ignored by git, so your local path stays private.
3. Run `./deploy.sh`, then type `/reload` in the game.

The script replaces the `Sightseer` folder in `Interface/AddOns` with the addon files: `Sightseer.toc`, the Lua files, `Bindings.xml`, `Locales/` and `LICENSE`.

## Translating Sightseer

Sightseer speaks English by default and ships with French. To add a language, copy `Locales/frFR.lua`, change the locale code on its first line, translate the strings, and add the file to `Sightseer.toc` after the English one. A string left out falls back to English.

## Releases

Every pull request merged into `master` publishes a release on GitHub and on CurseForge; pushing directly to `master` publishes nothing. The CurseForge upload uses the `CF_API_TOKEN` secret of the repository and the project ID given by `X-Curse-Project-ID` in `Sightseer.toc`, to be added once the CurseForge project exists.

- **Version**: computed from the last tag. Label the pull request `major` or `minor` to choose the bump; without a label, it is a patch. The version in `Sightseer.toc` is filled in when packaging, so it is never edited by hand.
- **CurseForge description**: `CURSEFORGE.md`, updated in the same pull request as any change players would notice. Releases do not publish it: when a merged pull request changed it, the workflow leaves a reminder on the pull request to paste it in the project's *Description* tab.
- **Release notes**: the pull request description, published as is. Write it for players, describing what changes for them rather than how it was done; the pull request template gives the sections.
