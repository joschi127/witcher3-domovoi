# Guidelines

For developers and AI coding agents. Agent entry files (`CLAUDE.md`, `AGENTS.md`) only point here.

- **Language:** code, comments, documentation, commit messages and in-game strings are English.
- **Scope:** Domovoi only does what the player could do by hand in the same situation. No changes
  to game rules, balance or economy.
- **Hooks:** only annotations (`@wrapMethod`, `@addMethod`, `@addField`). Do not override game script
  files; that would require Script Merger and break with game patches.
- **Toggles:** every feature has its own switch in the mod menu. Read settings at run time.
- **Safety first:** never destroy or sell quest items, relics, witcher gear or set pieces; never
  replace inserted runes; do nothing during combat, dialogues or cutscenes.
- **Sources:** the game's own scripts (`content/content0/scripts` of the installed game) are the
  reference. Other mods without a licence may be read for ideas, but their code is not copied.
- **Game data:** never commit game files, save games, settings files from `Documents\The Witcher 3`
  or logs.
- **Commits:** small and self-contained, authored by the repository owner, no AI attribution
  trailers.
- **Testing:** tests touch the game folder and the save games of a real playthrough. Back them up
  before, restore and verify afterwards; ask the maintainer before any change in the game folder.
- **Decisions:** architecture or scope decisions go into `docs/adr/`.
