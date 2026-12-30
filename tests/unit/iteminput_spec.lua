local game = require("tests.support.game")

describe("ItemInput", function()
  local ns

  before_each(function()
    game.reset()
    ns = game.load({ "ItemInput.lua" })
  end)

  for _, text in ipairs({
    "7723",
    " 7723 ",
    "https://www.wowhead.com/forever/item=7723",
    "https://www.wowhead.com/forever/item=7723/mograines-might",
    "https://www.wowhead.com/forever/de/item=7723/mograines-macht",
    "https://de.wowhead.com/forever/item=7723",
    "www.wowhead.com/forever/item=7723?xml#comments",
  }) do
    it("reads the item ID from '" .. text .. "'", function()
      local itemID, problem = ns.ItemInput.read(text)
      assert.equal(7723, itemID)
      assert.is_nil(problem)
    end)
  end

  for _, text in ipairs({
    "https://www.wowhead.com/item=7723/mograines-might",
    "https://www.wowhead.com/classic/item=7723/mograines-might",
    "https://www.wowhead.com/classic/item=7723/forever-young",
  }) do
    it("refuses a link for another version: " .. text, function()
      local itemID, problem = ns.ItemInput.read(text)
      assert.is_nil(itemID)
      assert.equal("otherVersion", problem)
    end)
  end

  for _, text in ipairs({
    "",
    "   ",
    "Mograine's Might",
    "-7723",
    "77.23",
    "https://www.wowhead.com/forever/npc=3976/scarlet-commander-mograine",
    "https://www.wowhead.com/forever/itemset=163",
    -- One more than the biggest number the game's functions take.
    "2147483648",
    "https://www.wowhead.com/forever/item=99999999999999999999",
  }) do
    it("finds no item in '" .. text .. "'", function()
      local itemID, problem = ns.ItemInput.read(text)
      assert.is_nil(itemID)
      assert.equal("notAnItem", problem)
    end)
  end
end)
