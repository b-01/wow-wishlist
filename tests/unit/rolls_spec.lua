local game = require("tests.support.game")

local LINK = "|cnIQ3:|Hitem:7723::::::::42:1484::75:::::::|h[Mograine's Might]|h|r"
local NAME = "Mograine's Might"

-- Stands in for a value the game hides: using it raises an error.
-- Lua 5.1 has no way to make `if value then` or a comparison with a string or nil fail.
local function hiddenValue()
  local function used()
    error("used a hidden value")
  end
  local value = newproxy(true)
  local meta = getmetatable(value)
  meta.__index = used
  meta.__concat = used
  meta.__len = used
  meta.__tostring = used
  return value
end

describe("Rolls", function()
  local ns, finds

  before_each(function()
    finds = 0
    GetLootRollItemLink = function(_)
      return LINK
    end
    GetLootRollItemInfo = function(_)
      return 133052, NAME, 1, 3
    end
    issecretvalue = function(_)
      return false
    end

    ns = game.load({ "Rolls.lua" }, {
      AtlasLoot = {
        find = function(itemID)
          finds = finds + 1
          if itemID == 7723 then
            return { note = "main hand for healing" }
          end
        end,
      },
    })
  end)

  local function rollIDs()
    local ids = {}
    for i, row in ipairs(ns.Rolls.rows()) do
      ids[i] = row.rollID
    end
    return ids
  end

  it("adds a row for a wishlist item", function()
    assert.equal("added", ns.Rolls.start(11))
    assert.same({
      { rollID = 11, name = "Mograine's Might", icon = 133052, note = "main hand for healing" },
    }, ns.Rolls.rows())
  end)

  it("adds a row for an item that isn't from a roll", function()
    GetLootRollItemLink = function(_)
      error("there is no roll to ask about")
    end
    assert.equal("added", ns.Rolls.add(-1, LINK, NAME, 133052))
    assert.same({
      { rollID = -1, name = NAME, icon = 133052, note = "main hand for healing" },
    }, ns.Rolls.rows())
  end)

  it("ignores an item that isn't on the wishlist", function()
    GetLootRollItemLink = function(_)
      return "|cnIQ1:|Hitem:2589::::::::42:1484:::::::::|h[Linen Cloth]|h|r"
    end
    assert.equal("ignored", ns.Rolls.start(11))
    assert.same({}, ns.Rolls.rows())
  end)

  it("ignores a roll that is already gone", function()
    GetLootRollItemLink = function(_) end
    GetLootRollItemInfo = function(_) end
    assert.equal("ignored", ns.Rolls.start(11))
    assert.same({}, ns.Rolls.rows())
  end)

  it("ignores a roll it already shows", function()
    ns.Rolls.start(11)
    assert.equal("ignored", ns.Rolls.start(11))
    assert.same({ 11 }, rollIDs())
  end)

  it("keeps two copies of the same item apart", function()
    ns.Rolls.start(11)
    ns.Rolls.start(12)
    assert.same({ 11, 12 }, rollIDs())
    ns.Rolls.remove(11)
    assert.same({ 12 }, rollIDs())
  end)

  it("reports an item whose link the game hides", function()
    local hidden = hiddenValue()
    GetLootRollItemLink = function(_)
      return hidden
    end
    issecretvalue = function(value)
      return rawequal(value, hidden)
    end
    assert.equal("hidden", ns.Rolls.start(11))
    assert.same({}, ns.Rolls.rows())
    assert.equal(0, finds)
  end)

  it("reports an item whose name the game hides", function()
    local hidden = hiddenValue()
    GetLootRollItemInfo = function(_)
      return 133052, hidden, 1, 3
    end
    issecretvalue = function(value)
      return rawequal(value, hidden)
    end
    assert.equal("hidden", ns.Rolls.start(11))
    assert.same({}, ns.Rolls.rows())
    assert.equal(0, finds)
  end)

  it("ignores the end of a roll it doesn't show", function()
    ns.Rolls.start(11)
    ns.Rolls.remove(99)
    assert.same({ 11 }, rollIDs())
  end)

  it("keeps only the rows of the rolls it is given", function()
    ns.Rolls.start(11)
    ns.Rolls.start(12)
    ns.Rolls.start(14)
    ns.Rolls.keepOnly({ 14, 99 })
    assert.same({ 14 }, rollIDs())
  end)

  it("clears every row", function()
    ns.Rolls.start(11)
    ns.Rolls.start(12)
    ns.Rolls.clear()
    assert.same({}, ns.Rolls.rows())
  end)

  it("doesn't show a dismissed roll again while it's open", function()
    ns.Rolls.start(11)
    ns.Rolls.start(12)
    ns.Rolls.dismiss(11)
    assert.same({ 12 }, rollIDs())
    ns.Rolls.keepOnly({ 11, 12 })
    assert.equal("ignored", ns.Rolls.start(11))
    assert.same({ 12 }, rollIDs())
  end)

  local endings = {
    ["its end"] = function()
      ns.Rolls.remove(11)
    end,
    ["the end of all rolls"] = function()
      ns.Rolls.clear()
    end,
    ["it is no longer open"] = function()
      ns.Rolls.keepOnly({})
    end,
  }
  for name, endRoll in pairs(endings) do
    it("forgets a dismissed roll once it has ended: " .. name, function()
      ns.Rolls.start(11)
      ns.Rolls.dismiss(11)
      endRoll()
      assert.equal("added", ns.Rolls.start(11))
    end)
  end
end)
