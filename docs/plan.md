# Plan

## Order of work

1. Mod skeleton: folder layout, mod menu XML, settings access, notifications, meditation trigger.
2. Alchemy (healing potions, then oils) and the oil/auto-heal option mirrors.
3. Equip.
4. Runes and glyphs.
5. Selling (marking, merchant confirmation, value guard, trader money, books, bolts, junk).
6. Later: bottled domovoi as an inventory item.

## Game script entry points (5.02)

| Area | Script | Entry points |
|---|---|---|
| Meditation trigger | `game/player/states/meditation/meditation.ws` | `state Meditation in W3PlayerWitcher` |
| Equip | `game/player/playerWitcher.ws`, `game/components/inventoryComponent.ws` | `EquipItem`, `GetItemEquippedOnSlot`, `GetItemPrimaryStat`, `GetItemLevel`, set bonus helpers |
| Runes and glyphs | `game/components/inventoryComponent.ws` | `GetItemEnhancementSlotsCount`, `GetItemEnhancementCount`, `EnhanceItemScript` |
| Alchemy | `game/gameplay/alchemy/alchemyManager.ws` | `W3AlchemyManager`: recipes, `CanCookRecipe`, `CookItem` |
| Oils | `game/player/r4Player.ws` | `SetAutoApplyOils`; option `Accessibility/AutoApplyBladeOils` (stored under `[Gameplay]`) |
| Auto heal | `game/gameplay/effects/effects/auto/vitalityRegen.ws` | options `Accessibility/LowHPAutoHealOn`, `LowHPAutoHealThreshold` |
| Selling | `game/gui/menus/inventoryMenu.ws` | `SellItem` (shop mode), merchant `GetMoney` / `AddMoney` |
| Books, junk | `game/components/inventoryComponent.ws`, `game/player/playerWitcher.ws` | `IsBookRead`, dismantling |

## Ideas taken from other mods (ideas only, no code)

From the "Basic QOL (Remastered)" collection: Auto Dismantle Junk, Sell Guard, Sell Unwanted Bolts,
No More Haggling, More Money For Traders, Auto-Remove Read Books (sell instead of delete), Automatic
Witcher Provisions (keep alcohol for refills; to be checked), Auto Apply Oils – Fix (to be checked:
is the bug still present in 5.02?), Meditation Heal On All Difficulties, Craft Ready Notification and
Merge Crown Loot Popups (summary notification).

## Reading material

- [Aelto/tw3-commented-scripts](https://github.com/Aelto/tw3-commented-scripts): commented game scripts.
- [ElementaryLewis/The-Witcher-3-Remastered-Changelog](https://github.com/ElementaryLewis/The-Witcher-3-Remastered-Changelog):
  script changes between 5.x patches.
- [TriangleAuthority](https://github.com/TriangleAuthority) mods: examples of meditation hooks.

None of these has a licence: read only.

## Open questions

- Does setting `AutoApplyBladeOils` from a mod switch the accessibility preset to "Custom"?
- How to show the merchant confirmation inside the shop menu.
- Rules for "best" gear when stats are close (primary stat, level, set bonus).
- Licence of this repository.
