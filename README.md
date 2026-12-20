# Domovoi

A script-only mod for The Witcher 3: Wild Hunt — Remastered (5.x) that takes care of inventory chores.
In Slavic folklore the domovoi is the house spirit that quietly keeps things in order; this one travels
with Geralt and tidies up whenever he meditates.

**Status:** planning. No release yet.

## Goal

Play without managing the inventory by hand. The results do not have to be perfect, only sensible:
the best gear is worn, sockets of long-lived gear are filled, potions and oils are brewed, and
whatever is not needed is set aside for sale.

## Modules

Domovoi only does what the player could do by hand: it does not change game rules or the economy.

Every module has its own switch in the in-game menu (Options → Mods → Domovoi).

| Module | Default | What it does |
|---|---|---|
| Equip | on | Equips the best wearable item per slot (swords, armour pieces, crossbow, bolts). Keeps an active witcher set bonus. Roach too: saddle, saddlebags, blinders; a trophy only into an empty slot. |
| Runes and glyphs | on | Fills free sockets of gear that will stay for a while (equipped, close to Geralt's level, or witcher/relic gear). Never replaces runes already inserted. |
| Character | on | Spends free skill points along the chosen build (default: sword and signs, Griffin school; also sword/Wolf, signs/Griffin, alchemy/Manticore), reaching wanted skills through their grid neighbours, and puts the build's skills into the unlocked slots. With it on, Equip prefers medium armour, which all four schools reward. |
| Mutations | on | Blood and Wine (always included in 5.x): once the game enables mutations, researches one of the build's colour with greater mutagens (skill points only after the build is complete) and equips it. |
| Alchemy | on | Brews healing potions first, then blade oils for common enemy types, at the best known level. |
| Oils | on | Mirrors the game's own option `AutoApplyBladeOils` (Accessibility); no separate state. |
| Weightless items | on | Mirrors the game's own option `WeightlessItems` (Accessibility): no carry weight limit. |
| No item durability | game value | Mirrors the game's own option `DisableDurabilityItem`. |
| Auto heal | off | Mirrors the game's own option `LowHPAutoHealOn` and its threshold. |
| Selling | on | At a merchant, one confirmation sells surplus items (junk, gear worse than the equipped). Value guard; quest items, relics and witcher sets are never sold. |
| Autosave | on | Requests an autosave when Geralt gets up from meditation; the game's own autosave rules apply. |
| Notifications | on | What Domovoi did, one line per action, in the game's HUD message area (movable in VR with the HUD editor), not in the bottom-left notification popup. |

Trigger: meditation. The domovoi lives in the mod menu; there is no inventory item.

## Recommended companion

[Smart AutoLoot](https://www.nexusmods.com/witcher3/mods/13035) for looting. It is an optional
companion, not a dependency: Domovoi works without it and does not reference it in code. With the
switch "Apply recommended Smart AutoLoot settings" (on by default), Domovoi keeps some of its
settings at safe values when it is installed: looting on, theft mode "Never Steal", quest items
left for the loot window, no looting during combat, and a looting radius of 5 m (the default 12 m
picks up too much).

## Requirements

- The Witcher 3: Wild Hunt — Remastered, patch 5.01 or later (developed against 5.02).
- No script merging needed: all hooks use annotations (`@wrapMethod`, `@addMethod`, `@addField`).

## Installation

Copy into the game folder (no script merging):

- `mods/modDomovoi/` to `<game>/mods/modDomovoi/`
- `bin/config/r4game/user_config_matrix/pc/modDomovoi.xml` to the same path in `<game>`

The options are under Options → Mods → Domovoi. Uninstalling removes nothing from saves: Domovoi
stores no data of its own there, only its options in the game's settings file.

## Testing

Hidden switches in the `[Domovoi]` section of `dx12user.settings`:

- `DomovoiLoaded=true` is written on the first load: the scripts compiled and ran.
- `DomovoiTestTidy=true` makes Domovoi tidy up once after a load and write what it did (and the
  runes and glyphs Geralt carries) to `DomovoiTestResult`.
- `DomovoiDiagnostics=true` logs every rune and glyph with its attributes.

`strings/en.csv` is the source of `mods/modDomovoi/content/en.w3strings`:
`python -I tools/w3strings.py encode strings/en.csv mods/modDomovoi/content/en.w3strings`.

## Documentation

- [docs/plan.md](docs/plan.md): scope, game script entry points, open questions.
- [docs/adr/](docs/adr/): architecture decision records.
- [docs/guidelines.md](docs/guidelines.md): rules for developers and AI agents.

## License

MIT, see [LICENSE](LICENSE). Third-party notices: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
