# Plan

## Order of work

1. Mod skeleton: folder layout, mod menu XML, settings access, notifications, meditation trigger.
2. Alchemy (healing potions, then oils) and the oil/auto-heal option mirrors.
3. Equip.
4. Runes and glyphs.
5. Selling, kept simple (see below).

Principles:
- Domovoi only does what the player could do by hand in the same situation: equip, insert runes,
  brew, sell at a merchant. It does not change game rules or economy (no extra merchant money, no
  free dismantling, no healing that the difficulty does not give).
- Simple and good. Small, annotated hooks; no file overrides; no persistent state in the save
  unless there is no other way.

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
- The game already has "sell all junk": `CR4InventoryMenu.OnSellAllJunk` sells every item of
  category `junk` that `CanDrop` allows and the merchant prices above 0, limited by the merchant's
  money. This is the model for Domovoi's selling.

## Selling: simple version

- No marking in advance and no saved state. When the shop opens, Domovoi computes the surplus list
  live, shows one confirmation popup ("Sell 14 items for 830 crowns?") and sells like
  `OnSellAllJunk` does (price above 0, merchant money, most valuable first).
- Surplus: junk; common and master crafted weapons and armour (quality 1 and 2) worse than the
  equipped ones. Never: magic, relic or witcher items (quality 3 and above, `GetItemQuality`),
  quest or `NoDrop` items, equipped items, set pieces, Gwent cards, items above the value guard,
  junk a recipe needs (Bear pelt).
- Optional later: read books, surplus bolts. Not planned (they change the game rules): merchant
  money top-up, free dismantling of junk.

## Findings from other mods (read for ideas, nothing copied)

| Mod | How it works | Takeaway |
|---|---|---|
| Sell Guard | `@replaceMethod(CR4InventoryMenu) SellItem`; popup class extending `ConfirmationPopupData`, opened with `RequestSubMenu('PopupMenu', popup)`; protects relics (quality 4), witcher set items, price ≥ 200 | The popup pattern is what the confirmation needs. Prefer `@wrapMethod` over replacing. |
| Auto Dismantle Junk | `@wrapMethod(CInventoryComponent) OnItemAdded`; same filter as `OnSellAllJunk`; keeps Bear pelt; option defaults "unset = on" written in `CR4IngameMenu.OnConfigUI` | Clean example of annotations and option defaults. |
| More Money For Traders | Overrides the whole `inventoryMenu.ws` to add one line: `SetMoney(5000)` when a shop opens | Whole-file override for one line: avoid. Not planned: changes the economy. |
| Clear Sold Junk (8133) | Patch 4.03 file overrides of four game scripts; tags sold items `JustSold` (`AddItemTag`) and calls `ClearSoldItems()` when the shop opens | Outdated overrides would undo 5.x fixes. Shows that item tags can be added at run time. Buy back stays possible without it. |
| Improved Merchants | Precompiled; options: clear low-quality gear from merchant stock, funds increase over days, sell bolts; needs Sharedutils | Merchant stock clean-up is optional; not needed for selling. |
| Sell Unwanted Bolts | Precompiled; removes the no-sale tags from bolts; waits until no cutscene, dialogue, fade or loading screen | Do inventory changes only in gameplay. |
| Auto Remove Read Books | Precompiled; long exception list: contracts, notices, unique books, recipes and schematics, Gwent almanac, necromancy trophy | Reading books is risky to automate; off at first. |

5.x mods may ship as `precompiled.rsblob` with an `info.json` (`gameVersion` 29) instead of loose
scripts. Domovoi ships loose `.ws` files, like the witcher3-vr scripts; to be checked whether 5.02
flags loose script mods as outdated.

## Game script entry points (5.02)

| Area | Script | Entry points |
|---|---|---|
| Meditation trigger | `game/player/states/meditation/meditation.ws` | `state Meditation in W3PlayerWitcher` |
| Equip | `game/player/playerWitcher.ws`, `game/components/inventoryComponent.ws` | `EquipItem`, `GetItemEquippedOnSlot`, `GetItemPrimaryStat`, `GetItemLevel`, set bonus helpers |
| Roach | `game/vehicles/horse/horseManager.ws` | `GetWitcherPlayer().GetHorseManager()`: `GetItemInSlot`, `GetHorseSlotForItem`, `EquipItem`; slots `EES_HorseSaddle`, `EES_HorseBag`, `EES_HorseBlinders`, `EES_HorseTrophy` |
| Runes and glyphs | `game/components/inventoryComponent.ws` | `GetItemEnhancementSlotsCount`, `GetItemEnhancementCount`, `EnhanceItemScript` |
| Alchemy | `game/gameplay/alchemy/alchemyManager.ws` | `W3AlchemyManager`: recipes, `CanCookRecipe`, `CookItem` |
| Oils | `game/player/r4Player.ws` | `SetAutoApplyOils`; option `Accessibility/AutoApplyBladeOils` (stored under `[Gameplay]`) |
| Weightless items, durability | `game/components/inventoryComponent.ws`, `game/player/playerWitcher.ws`, `game/gui/main_menu/ingameMenu.ws` | options `Accessibility/WeightlessItems`, `Accessibility/DisableDurabilityItem` (new in 5.0, not in 4.04) |
| Auto heal | `game/gameplay/effects/effects/auto/vitalityRegen.ws` | options `Accessibility/LowHPAutoHealOn`, `LowHPAutoHealThreshold` |
| Selling | `game/gui/menus/inventoryMenu.ws` | `SellItem` (shop mode), merchant `GetMoney` / `AddMoney` |
| Books, junk | `game/components/inventoryComponent.ws`, `game/player/playerWitcher.ws` | `IsBookRead`, dismantling |

## Ideas taken from other mods (ideas only, no code)

From the "Basic QOL (Remastered)" collection: Sell Guard, Sell Unwanted Bolts, Auto-Remove Read
Books (sell instead of delete), Automatic Witcher Provisions (keep alcohol for refills; to be
checked), Craft Ready Notification and Merge Crown Loot Popups (summary notification).

Dropped because they change game rules: Auto Dismantle Junk (free dismantling anywhere), More Money
For Traders, Meditation Heal On All Difficulties.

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

## Game options Domovoi mirrors

All game-side comfort switches in one menu: `AutoApplyBladeOils`, `WeightlessItems`,
`DisableDurabilityItem`, `LowHPAutoHealOn` (+ threshold). Domovoi reads and writes the game's own
values; it keeps no copy. The game's own `AutoLoot` option (5.0, corpses only, on interaction) is
not mirrored: Smart AutoLoot replaces it.

## Smart AutoLoot settings

Switch "Apply recommended Smart AutoLoot settings" (default on). Smart AutoLoot reads its options
live from the game's option store (group `AutoLoot`), so Domovoi only sets values there, no code
reference. Only when Smart AutoLoot is installed (`AutoLoot/AutoLootEnabled` exists). Checked on
loading a save and when the options menu closes; only differing values are written.

| Option | Value | Why |
|---|---|---|
| `AutoLootEnabled` | true | |
| `TheftMode` | 1 (Never Steal) | no theft, no guards |
| `LootQuest` | false | quest items stay in the loot window |
| `DisableInCombat` | true | no looting during fights |
| `AutoLootRadius` | 5.0 | the default 12 m picked up too much in play (user, 2026-12-20) |
| `CustomRadiiEnabled` | false | per-category radii would override the 5 m |

HUD feed style (`HudStyle`, default 4 = right centre) and feed categories stay the player's
choice; to be decided after the first VR test.

## Decisions (2026-12-20)

- Trigger: a "Tidy up now" button in the mod menu (`BUTTON` option, handled in
  `CR4IngameMenu.OnButtonClicked`; runs when the menu closes), plus automatic tidying on meditation
  (switch, default on). Selling always happens at a merchant.
- Alchemy: every known recipe once at the best level; healing potions first, then blade oils, then
  other potions, then bombs. No decoctions (they use mutagens), no dyes, no substances.
- Runes and glyphs: balanced (swords: damage and stamina; armour: protection and healing).
- Value guard: 500 crowns by default, can be set to 200.
- Menu labels use `nonLocalizedName`; the group title needs an `en.w3strings`, written by a small
  Python encoder in `tools/`.

## Character development (user, 2026-12-20, implemented in 708879d)

Spend free skill points and fill skill slots automatically, following one of about three selectable
builds. Only what the player could do in the character menu: `CanLearnSkill`, `AddSkill` (spends the
points), `EquipSkill` into free slots; never in combat. 5.x reworked the skill tree (skills are
flagged `isReworked` / `isUnchangedLegacy` from game data, not scripts), so the build lists must come
from a runtime dump of the 5.x skills (name, path, sub-path, cost, max level, flags), not from 4.04
knowledge. Besides regular skills there are mutations (Blood and Wine: researched with skill points
and mutagens, one equipped) and skill mutagens in the mutagen slots; whether Domovoi touches those
is open.

Decisions (user, 2026-12-20): the "special" skills are the new witcher schools (general tree); default
build sword and signs with the Griffin school; prefer armour of the school's weight (each worn piece of
that weight scales the school bonus: Cat light, Bear heavy, Wolf/Griffin/Manticore/Viper medium);
include mutations, since Blood and Wine and Hearts of Stone are always part of 5.x. Skills only work in
an unlocked slot (16 slots, unlocked by level). The skill list of 5.02 was read from a test run
(`DomovoiTestTidy` also dumps the tree into hidden options `DomovoiDump0..15`).
