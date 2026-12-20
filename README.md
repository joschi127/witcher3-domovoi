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
| Alchemy | on | Brews healing potions first, then blade oils for common enemy types, at the best known level. |
| Oils | on | Mirrors the game's own option `AutoApplyBladeOils` (Accessibility); no separate state. |
| Weightless items | on | Mirrors the game's own option `WeightlessItems` (Accessibility): no carry weight limit. |
| No item durability | game value | Mirrors the game's own option `DisableDurabilityItem`. |
| Auto heal | off | Mirrors the game's own option `LowHPAutoHealOn` and its threshold. |
| Selling | on | At a merchant, one confirmation sells surplus items (junk, gear worse than the equipped). Value guard; quest items, relics and witcher sets are never sold. |
| Notifications | on | One summary message instead of many single messages. |

Trigger: meditation. The domovoi lives in the mod menu; there is no inventory item.

## Recommended companion

[Smart AutoLoot](https://www.nexusmods.com/witcher3/mods/13035) for looting. It is an optional
companion, not a dependency: Domovoi works without it and does not reference it in code. Suggested
setting: theft mode "Never Steal".

## Requirements

- The Witcher 3: Wild Hunt — Remastered, patch 5.01 or later (developed against 5.02).
- No script merging needed: all hooks use annotations (`@wrapMethod`, `@addMethod`, `@addField`).

## Documentation

- [docs/plan.md](docs/plan.md): scope, game script entry points, open questions.
- [docs/adr/](docs/adr/): architecture decision records.
- [docs/guidelines.md](docs/guidelines.md): rules for developers and AI agents.
