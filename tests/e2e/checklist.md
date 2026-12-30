# What to check in the game

Go through this from top to bottom. Tick a box when you see what it says after **Expected**.

**Stop if the alert can't work at all.** Only the game can show whether addons can see which item
is being rolled on. That's why it's the first thing to check. Stop there if one of these happens:

- The chat says `WoW Wishlist: the game hides which item is being rolled on, so I can't check it.`
- A roll starts for an item on your wishlist and nothing happens at all. First make sure that
  AtlasLoot's own tooltip for the item shows it as a favourite. It doesn't for an item that is only
  on a list that isn't switched on, and then it's right that nothing happens.

Then the alert can't work the way it's built, and the other checks don't matter.

## Get ready

1. Copy `WowWishlist/` to `_forever_/Interface/AddOns/`.
2. Log in and type `/console scriptErrors 1`, so the game shows Lua errors. Then type `/reload`.
3. Put items on your AtlasLoot wishlist: open AtlasLoot with `/al` and click an item with Alt and
   the left mouse button. If you add everything a boss can drop, every kill gives you something
   to check.
4. Write notes for some of them, and leave others without one: open the wishlist with `/al fav`
   and click an item with Alt and the right mouse button. Make one note as long as AtlasLoot
   allows, which is 100 characters.

- [ ] Look at the screen and the chat after the `/reload`.
      **Expected:** no error window, and no chat message from WoW Wishlist.

## First: does the alert work?

You need a group in which the game lets people roll for loot.

- [ ] A roll starts for a wishlist item with a note.
      **Expected:** a window with the heading "On your wishlist" shows the item's icon, name and
      note, and you hear one short sound. If nothing happens, stop here as it says at the top.

## The window

You don't need a group for this.

- [ ] Type `/wishlist move`.
      **Expected:** the window shows its heading, and the chat tells you to drag it.
- [ ] Drag the window somewhere else, type `/wishlist move` again, then `/reload`. Type
      `/wishlist move` once more to see the window.
      **Expected:** it's where you left it. Type `/wishlist move` again to hide it.

## Rolls

- [ ] A roll starts for a wishlist item with the 100-character note.
      **Expected:** you can read the whole note, and it stays inside the window.
- [ ] A roll starts for a wishlist item without a note.
      **Expected:** icon and name, and no empty line below the name.
- [ ] A roll starts for an item that isn't on your wishlist.
      **Expected:** no window and no sound.
- [ ] Roll Need on a wishlist item.
      **Expected:** its alert goes away right after your click, without waiting for the others to
      roll.
- [ ] Roll Greed on a wishlist item.
      **Expected:** its alert goes away right after your click, without waiting for the others to
      roll.
- [ ] Pass on a wishlist item.
      **Expected:** its alert goes away right after your click, without waiting for the others to
      roll.
- [ ] Don't click anything and let the time for a wishlist item run out.
      **Expected:** its alert goes away when the roll ends.
- [ ] Type `/reload` while a roll for a wishlist item is open.
      **Expected:** the alert comes back, with one sound.
- [ ] Two wishlist items are rolled at the same time.
      **Expected:** both are in the window, one below the other, and nothing overlaps. When one
      roll ends, only that item goes away.
- [ ] While a roll for a wishlist item is open, type `/wishlist move`, drag the window so that it
      partly covers the game's roll window, and type `/wishlist move` again. Click a character or
      creature in the game world through a part of the alert that doesn't cover the roll window.
      Then click a roll button where the two overlap.
      **Expected:** the character or creature is targeted, the roll window is drawn over the alert,
      and the button works.

## Without AtlasLoot

- [ ] In the addon list, switch off AtlasLoot and log in again.
      **Expected:** WoW Wishlist isn't loaded, so the game doesn't know `/wishlist`. The addon
      list shows that an addon it needs is missing or switched off.

Switch AtlasLoot on again when you're done. `/console scriptErrors 0` hides Lua errors again.
