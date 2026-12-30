# WoW Wishlist

An addon for World of Warcraft: Forever. When a loot roll starts for an item on your AtlasLoot
wishlist, a small window shows the item's icon, name and note, and a short sound plays. The alert
goes away when the roll ends, and the X next to it hides it sooner.

- `/wishlist move` lets you drag the window somewhere else. Type it again when you're done.
- `/wishlist test` shows the alert for one of your wishlist items, as if it had dropped, so you
  can see it without waiting for a drop. It goes away after 60 seconds.

## What you need

AtlasLoot Classic Forever by sliccer. It keeps your
wishlist and your notes. WoW Wishlist is built for version 1.8.5.

## Install

Copy the `WowWishlist/` folder to `_forever_/Interface/AddOns/` in your World of Warcraft folder.

## Working on it

You need Lua 5.1, busted, luacheck, stylua and lua-language-server. `tools/check.sh` runs every
check. The integration tests also need the AtlasLoot Classic Forever zip in `atlas/`. What only
shows in the game itself is in `tests/e2e/checklist.md`.
