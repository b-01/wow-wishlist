local _, ns = ...

local Reader = {}
ns.AtlasLoot = Reader

-- AtlasLoot's favourites, or nil while we can't read them.
local favourites

---@return boolean connected
function Reader.connect()
  favourites = nil

  local addons = AtlasLoot and AtlasLoot.Addons
  local found = addons and addons.GetAddon and addons:GetAddon("Favourites")
  if
    found
    and found.activeList
    and found.subItems
    and found.db
    and found.db.lists
    and found.globalDb
    and found.globalDb.lists
    and found.IsFavouriteItemID
    and found.GetItemNote
  then
    favourites = found
  end

  return favourites ~= nil
end

-- A note stays behind for a while after its item is taken off a list, so only ask for the note
-- when the item is still on it.
local function noteOn(list, itemID)
  if list and list[itemID] then
    return favourites:GetItemNote(itemID, list)
  end
end

---@param itemID number
---@return { note: string? }? entry nil when the item isn't on the wishlist
function Reader.find(itemID)
  if not favourites or not favourites:IsFavouriteItemID(itemID) then
    return nil
  end

  local note = noteOn(favourites.activeList, itemID)
  for _, subList in ipairs(favourites.subItems[itemID] or {}) do
    if note then
      break
    end
    local listID, isGlobal = subList[1], subList[2]
    local lists = isGlobal and favourites.globalDb.lists or favourites.db.lists
    note = noteOn(lists[listID], itemID)
  end

  return { note = note }
end

-- Every item on the active list and the other switched-on lists, each once, in any order.
---@return number[]? itemIDs nil while we can't read AtlasLoot's favourites
function Reader.itemIDs()
  if not favourites then
    return nil
  end

  local found = {}
  for _, keys in ipairs({ favourites.activeList, favourites.subItems }) do
    for key in pairs(keys) do
      -- The lists also hold their name and notes, under keys that are text.
      if type(key) == "number" then
        found[key] = true
      end
    end
  end

  local itemIDs = {}
  for itemID in pairs(found) do
    table.insert(itemIDs, itemID)
  end
  return itemIDs
end
