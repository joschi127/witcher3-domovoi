# ADR 0001: Separate, script-only mod with switchable modules

**Status:** Accepted (2026-12-20)

## Context

The maintainer wants to play The Witcher 3 Remastered without managing the inventory by hand.
Existing mods cover only parts of this (auto-loot, single selling tweaks), several are outdated for
5.x, and installing many small mods makes updates and conflicts hard to follow. The maintainer
prefers three to five installed mods with clear priorities.

## Decision

- One own mod, Domovoi, in its own repository, independent of the witcher3-vr mod.
- Script-only (WitcherScript plus a mod menu XML); no native code, no game file overrides. All
  hooks use annotations, so Script Merger is not needed.
- Every feature is a module with its own switch; defaults are on except auto heal.
- Looting is left to Smart AutoLoot as an optional companion: it already handles theft protection
  and quest containers, which would be costly to rebuild. Domovoi does not depend on it in code.
- Ideas from other mods may be rebuilt; their code is not copied unless the licence allows it.

## Consequences

- One mod to install and update, plus at most one or two companions.
- Game patches can break annotated hooks when a wrapped method changes; the 5.x script changelog is
  the place to check after each patch.
- Features that need new assets (a bottled domovoi item, UI changes in the inventory) cost more and
  come later, if at all.
