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

Every module has its own switch in the in-game menu (Options → Mods → Domovoi).

| Module | Default | What it does |
|---|---|---|
| Equip | on | Equips the best wearable item per slot (swords, armour pieces, crossbow, bolts). Keeps an active witcher set bonus. |
| Runes and glyphs | on | Fills free sockets of gear that will stay for a while (equipped, close to Geralt's level, or witcher/relic gear). Never replaces runes already inserted. |
| Alchemy | on | Brews healing potions first, then blade oils for common enemy types, at the best known level. |
| Oils | on | Mirrors the game's own option `AutoApplyBladeOils` (Accessibility); no separate state. |
| Auto heal | off | Mirrors the game's own option `LowHPAutoHealOn` and its threshold. |
| Selling | on | Marks surplus items at the trigger; at a merchant, one confirmation sells them. Value guard for expensive items. Options: dismantle junk instead, sell read books, surplus bolts, no haggling, enough money for traders. |
| Meditation heals | on | Meditation restores health on every difficulty. |
| Notifications | on | One summary message instead of many single messages. |

Trigger: meditation. A bottled domovoi as an inventory item may follow later.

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
