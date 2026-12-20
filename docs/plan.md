# Plan

## Order of work

1. Mod skeleton: folder layout, mod menu XML, settings access, notifications, meditation trigger.
2. Alchemy (healing potions, then oils) and the oil/auto-heal option mirrors.
3. Equip.
4. Runes and glyphs.
5. Selling (marking, merchant confirmation, value guard, trader money, books, bolts, junk).

The domovoi lives in the mod menu and the meditation trigger; an inventory item is not planned
(the maintainer does not mind either way, and an item needs new assets).

## Selling: what the game does (5.02)

- `CR4InventoryMenu.SellItem` (`game/gui/menus/inventoryMenu.ws`) hands the item to
  `W3GuiShopInventoryComponent.ReceiveItem` (`game/gui/_old/components/guiShopInventoryComponent.ws`).
- Whether a merchant buys an item at all is decided natively by the price:
  `GetInventoryItemPriceModified(item, true)` below 0 means "not for sale" to this merchant
  (for example an herbalist and a sword). The price can be asked per item before selling, so a
  total can be shown in a confirmation.
- The merchant's money is limited (`GetMoney`, `RemoveMoney`) unless `ShopHasInfiniteFunds()`.
- Sell prices depend on the regional reputation (`game/gameplay/reputation/reputation.ws`,
  multipliers 0.3 to 1.3).
- `CanDrop`: items tagged `NoDrop` or `Quest` cannot be dropped; a tutorial locks one Thunderbolt.
- Sold items go into the merchant's inventory (buy back is possible). Mods such as Improved
  Merchants delete sold junk because merchant inventories grow; to be checked whether that matters
  for load times or save size on 5.x.
- Haggling in 5.x scripts exists only in dialogues (contract rewards), not in shops: "No More
  Haggling" belongs to contracts, not to selling.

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
More Money For Traders, Auto-Remove Read Books (sell instead of delete), Automatic
Witcher Provisions (keep alcohol for refills; to be checked), Meditation Heal On All Difficulties,
Craft Ready Notification and Merge Crown Loot Popups (summary notification).

Not needed: Auto Apply Oils – Fix. Its author marks it outdated; CDPR fixed the option in 5.01.

## Automatic oils in 5.02

- Applied on a state change (`GoToStateIfNew`), when an oil runs out (`oil.ws`), when mounting
  (`horseRiding.ws`) and on a hit (`damageManagerProcessor.ws`), there only if the weapon has no
  active oil for the victim's monster category.
- `MonsterCategoryToOilNames` (`game/types.ws`) lists oils best level first; the first one in the
  inventory is used. No bestiary check in the scripts.
- So the game handles applying; Domovoi only has to keep oils in stock (alchemy module).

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
