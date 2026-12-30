# WoW Wishlist

An addon for World of Warcraft: Forever. When a loot roll starts for an item on your AtlasLoot
wishlist, a small window shows the item's icon, name and note, and a short sound plays. Type
`/wishlist move` to drag the window somewhere else, and type it again when you're done.

## What you need

AtlasLoot Classic Forever by sliccer. It keeps your
wishlist and your notes. WoW Wishlist is built for version 1.8.5.

## Install

Copy the `WowWishlist/` folder to `_forever_/Interface/AddOns/` in your World of Warcraft folder.

## Working on it

You need Lua 5.1, busted, luacheck, stylua and lua-language-server. `tools/check.sh` runs every
check. The integration tests also need the AtlasLoot Classic Forever zip in `atlas/`. What only
shows in the game itself is in `tests/e2e/checklist.md`.
