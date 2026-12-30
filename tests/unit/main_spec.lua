local game = require("tests.support.game")

local WISHLIST_LINK = "|cnIQ3:|Hitem:7723::::::::42:1484::75:::::::|h[Mograine's Might]|h|r"
local OTHER_LINK = "|cnIQ1:|Hitem:2589::::::::42:1484:::::::::|h[Linen Cloth]|h|r"

local CANT_READ = "WoW Wishlist: can't read AtlasLoot's favourites, so there will be no roll alerts. "
  .. "AtlasLoot may have changed in an update."

describe("Main", function()
  local connected, dbAtRestore, moving, shown, soundsPlayed, window
  -- wishlist holds the item IDs on the lists. The test calls what's in loads when the items' data
  -- arrives, and what's in timers when their time is up.
  local wishlist, unknownItems, createdItems, loads, timers

  before_each(function()
    game.reset()
    connected, dbAtRestore, moving, shown, soundsPlayed = true, nil, false, {}, 0
    wishlist, unknownItems, createdItems, loads, timers = { 7723 }, {}, {}, {}, {}

    SlashCmdList = {}
    SOUNDKIT = { ALARM_CLOCK_WARNING_3 = 12889 }
    PlaySound = function(sound, channel)
      assert.equal(12889, sound)
      assert.equal("Master", channel)
      soundsPlayed = soundsPlayed + 1
    end
    -- Rolls 11 and 12 are for a wishlist item, 13 is for something else.
    GetLootRollItemLink = function(rollID)
      return rollID == 13 and OTHER_LINK or WISHLIST_LINK
    end
    GetLootRollItemInfo = function(rollID)
      return 133052, rollID == 13 and "Linen Cloth" or "Mograine's Might", 1, 3
    end
    GetActiveLootRollIDs = function()
      return {}
    end
    issecretvalue = function(_)
      return false
    end
    C_Item = {
      DoesItemExistByID = function(itemID)
        return not unknownItems[itemID]
      end,
      GetItemInfo = function(itemID)
        assert.equal(7723, itemID)
        return "Mograine's Might", WISHLIST_LINK, 3, 42, 37, "Armor", "Plate", 1, "", 133052
      end,
    }
    Item = {
      CreateFromItemID = function(_, itemID)
        table.insert(createdItems, itemID)
        return {
          ContinueOnItemLoad = function(_, callback)
            table.insert(loads, callback)
          end,
        }
      end,
    }
    C_Timer = {
      After = function(seconds, callback)
        table.insert(timers, { seconds = seconds, callback = callback })
      end,
    }

    window = {
      -- Copies the rows, so a test only sees changes that Main.lua asked the window to show.
      refresh = function(rows)
        shown = { unpack(rows) }
      end,
      toggleMoving = function()
        moving = not moving
        return moving
      end,
      restorePosition = function()
        dbAtRestore = WowWishlistDB
      end,
    }

    game.load({ "Rolls.lua", "Main.lua" }, {
      AtlasLoot = {
        connect = function()
          return connected
        end,
        itemIDs = function()
          if connected then
            return wishlist
          end
        end,
        find = function(itemID)
          if connected and itemID == 7723 then
            return { note = "main hand for healing" }
          end
        end,
      },
      AlertWindow = window,
    })
  end)

  it("creates the saved data before the window reads its position", function()
    game.fire("PLAYER_LOGIN")
    assert.same({}, dbAtRestore)
    assert.same({}, game.printed)
  end)

  it("keeps the saved position", function()
    local saved = { position = { point = "TOP", relativePoint = "TOP", x = 0, y = -50 } }
    WowWishlistDB = saved
    game.fire("PLAYER_LOGIN")
    assert.equal(saved, WowWishlistDB)
    assert.equal(saved, dbAtRestore)
  end)

  it("shows the alert and plays one sound when a wishlist item is rolled", function()
    game.fire("PLAYER_LOGIN")
    game.fire("START_LOOT_ROLL", 11, 60000)
    assert.equal(1, #shown)
    assert.equal(11, shown[1].rollID)
    assert.equal(1, soundsPlayed)
  end)

  it("stays quiet for other items", function()
    game.fire("PLAYER_LOGIN")
    game.fire("START_LOOT_ROLL", 13, 60000)
    assert.same({}, shown)
    assert.equal(0, soundsPlayed)
    assert.same({}, game.printed)
  end)

  it("removes the alert when the roll ends", function()
    game.fire("PLAYER_LOGIN")
    game.fire("START_LOOT_ROLL", 11, 60000)
    game.fire("START_LOOT_ROLL", 12, 60000)
    game.fire("CANCEL_LOOT_ROLL", 11)
    assert.equal(1, #shown)
    assert.equal(12, shown[1].rollID)
  end)

  it("removes the alert after a Need roll", function()
    game.fire("PLAYER_LOGIN")
    game.fire("START_LOOT_ROLL", 11, 60000)
    game.fire("START_LOOT_ROLL", 12, 60000)
    game.fire("MAIN_SPEC_NEED_ROLL", 11, 87, true)
    assert.equal(1, #shown)
    assert.equal(12, shown[1].rollID)
  end)

  it("removes every alert when all rolls end", function()
    game.fire("PLAYER_LOGIN")
    game.fire("START_LOOT_ROLL", 11, 60000)
    game.fire("START_LOOT_ROLL", 12, 60000)
    assert.equal(2, #shown)
    game.fire("CANCEL_ALL_LOOT_ROLLS")
    assert.same({}, shown)
  end)

  it("shows open rolls again after a reload", function()
    GetActiveLootRollIDs = function()
      return { 11, 12 }
    end
    game.fire("PLAYER_LOGIN")
    game.fire("PLAYER_ENTERING_WORLD", false, true)
    assert.equal(2, #shown)
    assert.equal(1, soundsPlayed)
  end)

  it("doesn't repeat the sound when changing zones", function()
    GetActiveLootRollIDs = function()
      return { 11, 12 }
    end
    game.fire("PLAYER_LOGIN")
    game.fire("PLAYER_ENTERING_WORLD", true, false)
    game.fire("PLAYER_ENTERING_WORLD", false, false)
    assert.equal(2, #shown)
    assert.equal(1, soundsPlayed)
  end)

  it("drops the rolls that ended without us hearing of it", function()
    game.fire("PLAYER_LOGIN")
    game.fire("START_LOOT_ROLL", 11, 60000)
    game.fire("START_LOOT_ROLL", 12, 60000)
    local soundsBefore = soundsPlayed
    GetActiveLootRollIDs = function()
      return { 12 }
    end
    game.fire("PLAYER_ENTERING_WORLD", false, false)
    assert.equal(1, #shown)
    assert.equal(12, shown[1].rollID)
    assert.equal(soundsBefore, soundsPlayed)
  end)

  it("empties the window when no roll is open any more", function()
    game.fire("PLAYER_LOGIN")
    game.fire("START_LOOT_ROLL", 11, 60000)
    game.fire("PLAYER_ENTERING_WORLD", false, false)
    assert.same({}, shown)
  end)

  it("keeps a dismissed alert away when changing zones", function()
    GetActiveLootRollIDs = function()
      return { 11, 12 }
    end
    game.fire("PLAYER_LOGIN")
    game.fire("PLAYER_ENTERING_WORLD", true, false)
    window.onDismiss(11)
    assert.equal(1, #shown)
    assert.equal(12, shown[1].rollID)
    game.fire("PLAYER_ENTERING_WORLD", false, false)
    assert.equal(1, #shown)
    assert.equal(1, soundsPlayed)
  end)

  it("copes with the end of a dismissed roll", function()
    game.fire("PLAYER_LOGIN")
    game.fire("START_LOOT_ROLL", 11, 60000)
    game.fire("START_LOOT_ROLL", 12, 60000)
    window.onDismiss(11)
    game.fire("CANCEL_LOOT_ROLL", 11)
    assert.equal(1, #shown)
    assert.equal(12, shown[1].rollID)
  end)

  it("says once that the game hides the item", function()
    issecretvalue = function(_)
      return true
    end
    game.fire("PLAYER_LOGIN")
    game.fire("START_LOOT_ROLL", 11, 60000)
    game.fire("START_LOOT_ROLL", 12, 60000)
    assert.same({
      "WoW Wishlist: the game hides which item is being rolled on, so I can't check it.",
    }, game.printed)
    assert.equal(0, soundsPlayed)
  end)

  it("says so when AtlasLoot can't be read", function()
    connected = false
    game.fire("PLAYER_LOGIN")
    assert.same({ CANT_READ }, game.printed)

    game.fire("START_LOOT_ROLL", 11, 60000)
    assert.same({}, shown)
    assert.equal(0, soundsPlayed)
  end)

  it("/wishlist move toggles and explains", function()
    assert.equal("/wishlist", SLASH_WOWWISHLIST1)
    SlashCmdList.WOWWISHLIST("move")
    assert.is_true(moving)
    SlashCmdList.WOWWISHLIST(" Move ")
    assert.is_false(moving)
    assert.same({
      "WoW Wishlist: drag the window, then type /wishlist move again.",
      "WoW Wishlist: position saved.",
    }, game.printed)
  end)

  local function arrive()
    for _, callback in ipairs(loads) do
      callback()
    end
    loads = {}
  end

  local function testAlert(text)
    SlashCmdList.WOWWISHLIST(text or "test")
    arrive()
  end

  local function shownRollIDs()
    local ids = {}
    for i, row in ipairs(shown) do
      ids[i] = row.rollID
    end
    return ids
  end

  for _, text in ipairs({ "test", " Test " }) do
    it("/wishlist " .. text .. " shows one of the wishlist items", function()
      game.fire("PLAYER_LOGIN")
      testAlert(text)
      assert.same({
        { rollID = -1, name = "Mograine's Might", icon = 133052, note = "main hand for healing" },
      }, shown)
      assert.equal(1, soundsPlayed)
      assert.same({}, game.printed)
    end)
  end

  it("waits for the item's data", function()
    game.fire("PLAYER_LOGIN")
    SlashCmdList.WOWWISHLIST("test")
    assert.same({}, shown)
    assert.equal(0, soundsPlayed)
    assert.same({}, timers)
    arrive()
    assert.equal(1, #shown)
    assert.equal(1, soundsPlayed)
  end)

  it("adds a row each time", function()
    game.fire("PLAYER_LOGIN")
    testAlert()
    testAlert()
    assert.same({ -1, -2 }, shownRollIDs())
  end)

  it("ends a test alert after 60 seconds", function()
    game.fire("PLAYER_LOGIN")
    testAlert()
    game.fire("START_LOOT_ROLL", 11, 60000)
    assert.equal(1, #timers)
    assert.equal(60, timers[1].seconds)
    timers[1].callback()
    assert.same({ 11 }, shownRollIDs())
  end)

  it("copes with a test alert that was dismissed", function()
    game.fire("PLAYER_LOGIN")
    testAlert()
    game.fire("START_LOOT_ROLL", 11, 60000)
    window.onDismiss(-1)
    timers[1].callback()
    assert.same({ 11 }, shownRollIDs())
  end)

  -- From here to the end of the test, math.random answers 2. Returns the numbers it was asked for.
  local function pickSecond()
    local random = math.random
    finally(function()
      math.random = random
    end)

    local asked = {}
    ---@diagnostic disable-next-line: duplicate-set-field
    math.random = function(upTo)
      table.insert(asked, upTo)
      return 2
    end
    return asked
  end

  it("picks one of the items at random", function()
    wishlist = { 2589, 7723 }
    local asked = pickSecond()
    game.fire("PLAYER_LOGIN")
    testAlert()
    assert.same({ 2 }, asked)
    assert.same({ 7723 }, createdItems)
  end)

  it("only picks items the game knows", function()
    wishlist, unknownItems = { 6948, 2589, 7723 }, { [6948] = true }
    local asked = pickSecond()
    game.fire("PLAYER_LOGIN")
    testAlert()
    assert.same({ 2 }, asked)
    assert.same({ 7723 }, createdItems)
  end)

  it("says so when there's no item to test with", function()
    wishlist, unknownItems = { 6948 }, { [6948] = true }
    game.fire("PLAYER_LOGIN")
    testAlert()
    wishlist = {}
    testAlert()
    local text = "WoW Wishlist: there's no item on your switched-on AtlasLoot lists to test with."
    assert.same({ text, text }, game.printed)
    assert.same({}, createdItems)
    assert.same({}, shown)
  end)

  it("says so when the game can't load the item", function()
    -- The game calls back after a failed load too, and then has nothing to tell about the item.
    C_Item.GetItemInfo = function() end
    game.fire("PLAYER_LOGIN")
    testAlert()
    assert.same(
      { "WoW Wishlist: the game couldn't load that item's data. Type /wishlist test to try again." },
      game.printed
    )
    assert.same({}, shown)
    assert.equal(0, soundsPlayed)
    assert.same({}, timers)
  end)

  it("/wishlist test says so when AtlasLoot can't be read", function()
    connected = false
    testAlert()
    assert.same({ CANT_READ }, game.printed)
    assert.same({}, shown)
  end)

  it("/wishlist explains itself", function()
    SlashCmdList.WOWWISHLIST("")
    SlashCmdList.WOWWISHLIST("remove")
    assert.is_false(moving)
    local move = "WoW Wishlist: /wishlist move lets you drag the alert window."
    local test = "WoW Wishlist: /wishlist test shows the alert for one of your wishlist items, "
      .. "as if it had dropped."
    assert.same({ move, test, move, test }, game.printed)
  end)
end)
