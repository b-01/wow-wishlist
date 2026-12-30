local game = require("tests.support.game")

-- The game knows every item but this one.
local unknownItemID

local function sourceFromZip(path)
  local source = assert(io.popen("unzip -p atlas/*.zip " .. path .. " 2>/dev/null")):read("*a")
  assert(source ~= "", "Put the AtlasLoot Classic Forever zip in atlas/")
  return source
end

-- Runs AtlasLoot's real favourites code, with stand-ins for what it calls outside those two files.
-- Gives back the favourites with AtlasLoot's own empty lists.
local function loadFavourites()
  local globals = getfenv(1)
  -- AtlasLoot's files ask for getfenv(0), which would be busted's globals and not the test's.
  getfenv = function()
    return globals
  end

  format = string.format
  GetInventoryItemID = function() end
  LibStub = {
    GetLibrary = function()
      return {}
    end,
  }
  C_Item = {
    GetItemInfo = function() end,
    DoesItemExistByID = function(itemID)
      return itemID ~= unknownItemID
    end,
  }
  C_EquipmentSet = {
    GetEquipmentSetIDs = function()
      return {}
    end,
  }
  C_AddOns = { GetAddOnInfo = function() end }
  AtlasLoot = {
    Locales = setmetatable({}, {
      __index = function(_, key)
        return key
      end,
    }),
    AtlasLootDBDefaults = { profile = { Addons = {} }, global = { Addons = {} } },
    db = { Addons = {} },
    dbGlobal = { Addons = {} },
    AddInitFunc = function() end,
    SlashCommands = { Add = function() end },
    Tooltip = { AddHookFunction = function() end },
  }

  for _, path in ipairs({
    "AtlasLootClassic/Addons/Addons.lua",
    "AtlasLootClassic/Addons/Favourites.lua",
  }) do
    local chunk = assert(loadstring(sourceFromZip(path), "@" .. path))
    setfenv(chunk, globals)
    chunk("AtlasLootClassic", { ICONS_PATH = "icons/" })
  end

  local favourites = AtlasLoot.Addons:GetAddon("Favourites")
  favourites.GUI = { ItemListUpdate = function() end, OnStatusChanged = function() end }
  -- The files were just run, so these tables are fresh for every test.
  AtlasLoot.db.Addons.Favourites = favourites.DbDefaults
  AtlasLoot.dbGlobal.Addons.Favourites = favourites.GlobalDbDefaults
  return favourites
end

local function put(list, itemID, note)
  list[itemID] = true
  if note then
    list.notes = list.notes or {}
    list.notes[itemID] = note
  end
end

describe("AtlasLoot", function()
  local ns, favourites, activeList

  -- Adds a list to the profile or global database and switches it on.
  local function switchedOnList(listID, isGlobal)
    local db = isGlobal and favourites.globalDb or favourites.db
    db.lists[listID] = {}
    db.activeSubLists[listID] = isGlobal
    return db.lists[listID]
  end

  before_each(function()
    game.reset()
    unknownItemID = nil
    favourites = loadFavourites()
    favourites:UpdateDb()
    activeList = favourites.activeList
    put(activeList, 7723, "main hand for healing")
    put(activeList, 6948)
    favourites:UpdateDb()

    ns = game.load({ "AtlasLoot.lua" })
    assert.is_true(ns.AtlasLoot.connect())
  end)

  it("finds an item on the active list with its note", function()
    assert.same({ note = "main hand for healing" }, ns.AtlasLoot.find(7723))
  end)

  it("finds an item without a note", function()
    assert.same({}, ns.AtlasLoot.find(6948))
  end)

  it("returns nil for an item on no list", function()
    assert.is_nil(ns.AtlasLoot.find(2589))
  end)

  it("finds an item on a switched-on profile list", function()
    put(switchedOnList("P2", false), 2589, "offhand")
    favourites:UpdateDb()
    assert.same({ note = "offhand" }, ns.AtlasLoot.find(2589))
  end)

  it("finds an item on a switched-on global list", function()
    put(switchedOnList("G2", true), 2589, "offhand")
    favourites:UpdateDb()
    assert.same({ note = "offhand" }, ns.AtlasLoot.find(2589))
  end)

  it("prefers the active list's note", function()
    put(activeList, 2589, "first")
    put(switchedOnList("P2", false), 2589, "second")
    favourites:UpdateDb()
    assert.same({ note = "first" }, ns.AtlasLoot.find(2589))
  end)

  it("uses another list's note when the active one has none", function()
    put(activeList, 2589)
    put(switchedOnList("P2", false), 2589, "second")
    favourites:UpdateDb()
    assert.same({ note = "second" }, ns.AtlasLoot.find(2589))
  end)

  it("ignores the note left behind by an item removed from the active list", function()
    put(activeList, 2589, "removed")
    put(switchedOnList("P2", false), 2589, "offhand")
    favourites:UpdateDb()
    assert.is_true(favourites:RemoveItemID(2589))
    assert.same({ note = "offhand" }, ns.AtlasLoot.find(2589))
  end)

  it("sees an item added after connecting", function()
    assert.is_true(favourites:AddItemID(2589))
    assert.same({}, ns.AtlasLoot.find(2589))
  end)

  local function sortedItemIDs()
    local ids = ns.AtlasLoot.itemIDs()
    table.sort(ids)
    return ids
  end

  it("lists the items of the active and the switched-on lists", function()
    local profile = switchedOnList("P2", false)
    profile.__name = "Offhand"
    put(profile, 2589, "offhand")
    put(profile, 7723)
    put(switchedOnList("G2", true), 2592)
    favourites:UpdateDb()
    assert.same({ 2589, 2592, 6948, 7723 }, sortedItemIDs())
  end)

  it("leaves out lists that aren't switched on", function()
    favourites.db.lists.P2 = {}
    favourites.globalDb.lists.G2 = {}
    put(favourites.db.lists.P2, 2589)
    put(favourites.globalDb.lists.G2, 2592)
    favourites:UpdateDb()
    assert.same({ 6948, 7723 }, sortedItemIDs())
  end)

  it("gives an empty list for an empty wishlist", function()
    assert.is_true(favourites:RemoveItemID(7723))
    assert.is_true(favourites:RemoveItemID(6948))
    assert.same({}, ns.AtlasLoot.itemIDs())
  end)

  it("adds an item with its note to the active list", function()
    assert.equal("added", ns.AtlasLoot.add(2589, "offhand"))
    assert.is_true(activeList[2589])
    assert.same({ note = "offhand" }, ns.AtlasLoot.find(2589))
  end)

  it("adds an item without a note", function()
    assert.equal("added", ns.AtlasLoot.add(2589, ""))
    assert.same({}, ns.AtlasLoot.find(2589))
  end)

  it("changes only the note of an item that's already there", function()
    assert.equal("noteChanged", ns.AtlasLoot.add(7723, "for tanking"))
    assert.same({ note = "for tanking" }, ns.AtlasLoot.find(7723))
    assert.equal(2, favourites:GetNumItemsInList())
  end)

  it("leaves the note alone when no new one is given", function()
    assert.equal("alreadyThere", ns.AtlasLoot.add(7723, ""))
    assert.same({ note = "main hand for healing" }, ns.AtlasLoot.find(7723))
  end)

  it("adds an item that is only on another list to the active one", function()
    local other = switchedOnList("P2", false)
    put(other, 2589, "second")
    favourites:UpdateDb()
    assert.equal("added", ns.AtlasLoot.add(2589, "first"))
    assert.same({ note = "first" }, ns.AtlasLoot.find(2589))
    assert.equal("second", favourites:GetItemNote(2589, other))
  end)

  it("adds to the list that is active now", function()
    favourites.db.lists.P2 = {}
    favourites.db.activeList = { "P2", false }
    favourites:UpdateDb()
    assert.equal("added", ns.AtlasLoot.add(2589, "offhand"))
    assert.is_true(favourites.db.lists.P2[2589])
    assert.equal("offhand", favourites:GetItemNote(2589, favourites.db.lists.P2))
    assert.is_nil(activeList[2589])
  end)

  it("says when AtlasLoot refuses the item", function()
    unknownItemID = 2589
    assert.equal("failed", ns.AtlasLoot.add(2589, "offhand"))
    assert.is_nil(activeList[2589])
    assert.is_nil(favourites:GetItemNote(2589))
  end)

  for _, name in ipairs({ "AddItemID", "SetItemNote" }) do
    it("can't add when " .. name .. " is gone, but still finds items", function()
      favourites[name] = nil
      assert.is_true(ns.AtlasLoot.connect())
      assert.equal("failed", ns.AtlasLoot.add(2589, "offhand"))
      assert.is_nil(activeList[2589])
      assert.same({ note = "main hand for healing" }, ns.AtlasLoot.find(7723))
    end)
  end

  -- Everything of AtlasLoot's that we need, each with a way to take it away.
  for what, takeAway in pairs({
    ["AtlasLoot.Addons is gone"] = function()
      AtlasLoot.Addons = nil
    end,
    ["GetAddon is gone"] = function()
      AtlasLoot.Addons.GetAddon = nil
    end,
    ["activeList is gone"] = function()
      favourites.activeList = nil
    end,
    ["the other lists can't be read"] = function()
      favourites.subItems = nil
    end,
    ["db is gone"] = function()
      favourites.db = nil
    end,
    ["db.lists is gone"] = function()
      favourites.db.lists = nil
    end,
    ["globalDb is gone"] = function()
      favourites.globalDb = nil
    end,
    ["globalDb.lists is gone"] = function()
      favourites.globalDb.lists = nil
    end,
    ["IsFavouriteItemID is gone"] = function()
      favourites.IsFavouriteItemID = nil
    end,
    ["GetItemNote is gone"] = function()
      favourites.GetItemNote = nil
    end,
  }) do
    it("doesn't connect when " .. what, function()
      takeAway()
      assert.is_false(ns.AtlasLoot.connect())
      assert.is_nil(ns.AtlasLoot.find(7723))
      assert.is_nil(ns.AtlasLoot.itemIDs())
      assert.equal("failed", ns.AtlasLoot.add(2589, ""))
    end)
  end
end)

-- A block of its own, because busted can't take away a global that a before_each has set.
describe("AtlasLoot when it isn't there", function()
  it("doesn't connect without AtlasLoot", function()
    game.reset()
    local ns = game.load({ "AtlasLoot.lua" })
    assert.is_false(ns.AtlasLoot.connect())
    assert.is_nil(ns.AtlasLoot.find(7723))
  end)
end)
