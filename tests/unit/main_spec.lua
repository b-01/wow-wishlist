local game = require("tests.support.game")

local WISHLIST_LINK = "|cnIQ3:|Hitem:7723::::::::42:1484::75:::::::|h[Mograine's Might]|h|r"
local OTHER_LINK = "|cnIQ1:|Hitem:2589::::::::42:1484:::::::::|h[Linen Cloth]|h|r"

describe("Main", function()
  local connected, dbAtRestore, moving, shown, soundsPlayed, window

  before_each(function()
    game.reset()
    connected, dbAtRestore, moving, shown, soundsPlayed = true, nil, false, {}, 0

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
    assert.same({
      "WoW Wishlist: can't read AtlasLoot's favourites, so there will be no roll alerts. "
        .. "AtlasLoot may have changed in an update.",
    }, game.printed)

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

  it("/wishlist explains itself", function()
    SlashCmdList.WOWWISHLIST("")
    SlashCmdList.WOWWISHLIST("remove")
    assert.is_false(moving)
    assert.same({
      "WoW Wishlist: /wishlist move lets you drag the alert window.",
      "WoW Wishlist: /wishlist move lets you drag the alert window.",
    }, game.printed)
  end)
end)
