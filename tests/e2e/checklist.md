# What to check in the game

Go through this from top to bottom. Tick a box when you see what it says after **Expected**.

**Stop if a real drop doesn't work.** `/wishlist test` shows what the alert looks like, but only a
real drop can show whether addons can see which item is being rolled on. That's why it's the first
check that needs a group. Stop there if one of these happens:

- The chat says `WoW Wishlist: the game hides which item is being rolled on, so I can't check it.`
- A roll starts for an item on your wishlist and nothing happens at all. First make sure that
  AtlasLoot's own tooltip for the item shows it as a favourite. It doesn't for an item that is only
  on a list that isn't switched on, and then it's right that nothing happens.

Then the alert can't work the way it's built, and the other checks with a group don't matter.

## Get ready

1. Copy `WowWishlist/` to `_forever_/Interface/AddOns/`.
2. Log in and type `/console scriptErrors 1`, so the game shows Lua errors. Then type `/reload`.
3. Open your wishlist with `/al fav` and click **Settings**. Write down what **Active list** shows
   and whether **Global lists** is ticked.
4. Make an extra list for the checks without a group, so that you know what `/wishlist test` picks
   from: untick **Global lists**, click **Add new list** and confirm. **Active list** now shows
   `List`, and the wishlist window has no items. If it still has some, the list wasn't made. Don't
   type a name then, because that would rename your own list, and click **Add new list** again.
   Once the window is empty, type `Checks` into **Name** and press Enter.
5. Switch your other lists off. A list is switched on while **Always active for profile** is ticked,
   or, for a global list, **Always active for all Profiles**. Choose each of your other lists in
   **Active list** and untick what is ticked. Then tick **Global lists** and do the same for each
   list there. Write down what you unticked. Until you tick it again, you get no alerts for those
   lists, so do "Back to your own lists" below even if you stop early.
6. Untick **Global lists** and choose `Checks` in **Active list** again.
7. Put one item on the list: open AtlasLoot with `/al` and click an item with Alt and the left mouse
   button.
8. Give the item a short note: open the wishlist with `/al fav` and click the item with Alt and the
   right mouse button.

- [ ] Look at the screen and the chat after the `/reload`.
      **Expected:** no error window, and no chat message from WoW Wishlist.

## Without a group

`/wishlist test` shows the alert for one of the items on your lists, picked at random, for 60
seconds. Each time you type it, it adds a row. If the alert is gone before you've had a good look,
type it again.

- [ ] Type `/wishlist test`.
      **Expected:** a window with the heading "On your wishlist" shows the item's icon, name and
      note, with an X on the right. Name and note stay clear of the X. You hear one short sound, and
      there's no chat message.
- [ ] Click the X.
      **Expected:** the alert goes away.
- [ ] Make the item's note as long as AtlasLoot allows, which is 100 characters. Type
      `/wishlist test`.
      **Expected:** you can read the whole note. It stays inside the window and clear of the X.
- [ ] Click the X if the alert still shows. Delete the whole note and save, then type
      `/wishlist test`.
      **Expected:** icon and name, and no empty line below the name.
- [ ] Click the X if an alert still shows. Give the item a note again, put a second item on your
      wishlist, and type `/wishlist test` twice.
      **Expected:** the rows are one below the other, and nothing overlaps.
- [ ] Click the X on the top row.
      **Expected:** only that row goes, and the rows below it move up.
- [ ] Wait until you see no alert, then type `/wishlist test` and leave it alone.
      **Expected:** the alert goes away by itself after 60 seconds.
- [ ] Type `/wishlist move`.
      **Expected:** the window shows its heading, and the chat tells you to drag it.
- [ ] Drag the window somewhere else, type `/wishlist move` again, then `/reload`. Type
      `/wishlist test`.
      **Expected:** the alert shows where you left the window.
- [ ] Type `/wishlist move`, drag the window to where the character window opens, and type
      `/wishlist move` again. Type `/wishlist test` and open the character window. Then do the same
      with a bag.
      **Expected:** the character window and the bag cover the alert, and the X is hidden too.
      Then close the bag and the character window, type `/wishlist move`, drag the window back to a
      free spot, and type `/wishlist move` again.
- [ ] Type `/wishlist test`. Click a character or creature in the game world through the alert,
      right beside the X.
      **Expected:** the character or creature is targeted, and the alert stays.

## Add items

Items go on the active list, which is still `Checks`. Paste with Ctrl+V.

- [ ] Type `/wishlist`.
      **Expected:** a window with the heading "Add to your wishlist" opens, and there's no chat
      message. The cursor is in the first field, and the two fields, the button and the X don't
      overlap.
- [ ] Find an item on Wowhead's WoW: Forever pages that isn't on the list yet. Copy the link from
      your browser's address bar and paste it into the first field. Press Tab, type a note, and
      click **Add**.
      **Expected:** the window says "Added" and the name of the right item. Both fields are empty,
      and the cursor is in the first one again.
- [ ] Open `/al fav`, look at the `Checks` list, and click the item with Alt and the right mouse
      button.
      **Expected:** the item is on the list, and AtlasLoot shows your note.
- [ ] Type the ID of the same item, which is the number after `item=` in the link, and a different
      note. Press Enter.
      **Expected:** the window says that it changed the note for the item. AtlasLoot shows the new
      note.
- [ ] Type the same ID, leave the note empty, and press Enter.
      **Expected:** the window says that the item is already on your list. AtlasLoot still shows the
      note.
- [ ] Paste a link to the same item for another version, such as one with `/classic/` in it, and
      press Enter.
      **Expected:** the window says that the link is for another version of the game. You can read
      the whole message, and it stays inside the window.
- [ ] Type `99999999` into the first field and press Enter.
      **Expected:** the window says that the game doesn't know the item. It isn't on the list.
- [ ] Hold a key down in the note field.
      **Expected:** the field stops taking letters after 100.
- [ ] Press Escape while the cursor is in a field. Type `/wishlist` again and click the X.
      **Expected:** the window closes both times. When you open it again, it's empty.

## Back to your own lists

Do this even if you don't go on to the checks with a group.

1. Open `/al fav` and click **Settings**. Choose `Checks` in **Active list** and untick **Always
   active for profile**, so that its items don't set off alerts. The list can stay for next time.
2. Tick again what you unticked. Choose each of those lists in **Active list**, with **Global
   lists** ticked for the global ones.
3. Set **Global lists** and **Active list** back to what you wrote down at the start.

## With a group: does the alert work?

You need a group in which the game lets people roll for loot. Put more items on your wishlist
first, and give some of them notes. If you add everything a boss can drop, every kill gives you
something to check.

- [ ] A roll starts for a wishlist item with a note.
      **Expected:** the window shows the item's icon, name and note, and you hear one short sound.
      If nothing happens, stop here as it says at the top.

## With a group: real rolls

After you click Need or Greed, the game may ask you to confirm. The alert goes away after that.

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
- [ ] A roll starts for an item that isn't on your wishlist.
      **Expected:** no window and no sound.
- [ ] While a roll for a wishlist item is open, type `/wishlist move`, drag the window so that it
      partly covers the game's roll window, and type `/wishlist move` again. Then click a roll
      button where the two overlap.
      **Expected:** the roll window is drawn over the alert, and the button works.
- [ ] While a roll for a wishlist item is open, click the X on its alert.
      **Expected:** the alert goes away. The game's roll window stays open and you can still use it.
- [ ] Click the X on the alert of an open roll, then go through a loading screen before the roll
      ends, for example by walking out of the dungeon. Don't use `/reload` for this.
      **Expected:** the alert stays away.

## Without AtlasLoot

- [ ] In the addon list, switch off AtlasLoot and log in again.
      **Expected:** WoW Wishlist isn't loaded, so the game doesn't know `/wishlist`. The addon
      list shows that an addon it needs is missing or switched off.

Switch AtlasLoot on again when you're done. `/console scriptErrors 0` hides Lua errors again.
