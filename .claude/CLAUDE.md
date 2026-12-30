# WoW Wishlist

A World of Warcraft: Forever addon that warns you when a loot roll starts for an item on your
AtlasLoot wishlist. It also adds items to that wishlist from a Wowhead link or an item ID.

## Layout

```
WowWishlist/
├── WowWishlist.toc    loads the files below in this order
├── ItemInput.lua      ns.ItemInput: finds the item ID in a typed ID or a Wowhead link
├── AtlasLoot.lua      ns.AtlasLoot: reads AtlasLoot's favourites and adds to them
├── Rolls.lua          ns.Rolls: the open alerts
├── AlertWindow.lua    ns.AlertWindow: draws them, remembers the position
├── AddWindow.lua      ns.AddWindow: the window for adding an item
└── Main.lua           events, sound, messages, /wishlist
tests/
├── support/game.lua   stand-ins for game functions, and loading addon files
├── unit/              our own code, with stand-ins for the game and AtlasLoot
├── integration/       our code against AtlasLoot's real favourites code
└── e2e/checklist.md   what to check in the game
tools/check.sh         every check in one command
```

`AtlasLoot.lua` is the only file that knows AtlasLoot.

## Constraints

- World of Warcraft: Forever only: `## Interface: 16001`.
- Works with AtlasLoot Classic Forever 1.8.5. Its folder is `AtlasLootClassic`, so the `.toc` has
  `## Dependencies: AtlasLootClassic`.
- AtlasLoot owns the list and the notes. This addon saves only the alert window's position.
- If AtlasLoot's list can't be read, say so in chat after login. Never stay silent.
- The only global names of our own are `WowWishlistDB`, `SLASH_WOWWISHLIST1` and the
  `SlashCmdList` entry.
- Every addon Lua file starts with `local _, ns = ...` and adds its module to `ns`.
- No mock mode in the addon, with one exception b01 asked for: `/wishlist test`. The item, its
  note and its icon are real, only the roll is pretend. Stand-ins for game functions exist only in
  `tests/`.
- Write comments and docs in plain language, describing the code as it is.
- Use conventional commits and never `--no-verify`. `tools/check.sh` passes before every commit.

## Commands

- `tools/check.sh` runs every check: formatting, lint, types and tests.
- `busted` runs the tests. They run on Lua 5.1, the game's version.
- `stylua WowWishlist tests` formats the code.

When the addon or a test starts using another game function, add its name to `.luarc.json` and
`.luacheckrc`. In `.luacheckrc`, names the addon uses go under `read_globals`, and names tests
stand in for go in its `tests` section.
