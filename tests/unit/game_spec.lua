local game = require("tests.support.game")

-- Runs game.load on a throwaway addon file with the given source.
local function loadSource(source, ns)
  local path = "WowWishlist/_game_spec.lua"
  local file = assert(io.open(path, "w"))
  file:write(source)
  file:close()
  local ok, result = pcall(function()
    local loaded = game.load({ "_game_spec.lua" }, ns)
    return loaded
  end)
  os.remove(path)
  assert(ok, result)
  return result
end

describe("game", function()
  before_each(function()
    game.reset()
  end)

  it("loads addon files with the addon name and ns", function()
    local ns = {}
    local result = loadSource("local name, ns = ... ns.name = name", ns)
    assert.are.equal(ns, result)
    assert.are.equal("WowWishlist", ns.name)
  end)

  it("makes ns when none is given", function()
    assert.are.equal("WowWishlist", loadSource("local name, ns = ... ns.name = name").name)
  end)

  it("lets addon files see what a test assigned", function()
    local seen
    print = function(text)
      seen = text
    end
    loadSource("print('hello')")
    assert.are.equal("hello", seen)
  end)

  it("names a missing file", function()
    assert.has_error(function()
      game.load({ "Missing.lua" })
    end, "cannot open WowWishlist/Missing.lua: No such file or directory")
  end)

  it("names a file with a syntax error", function()
    local ok, message = pcall(loadSource, "this is not lua")
    assert.is_false(ok)
    assert.matches("WowWishlist/_game_spec.lua:1:", message, 1, true)
  end)

  it("fires events only at frames registered for them", function()
    local heard = {}
    for _, event in ipairs({ "START_LOOT_ROLL", "CANCEL_LOOT_ROLL" }) do
      local frame = CreateFrame("Frame")
      frame:RegisterEvent(event)
      frame:SetScript("OnEvent", function(self, ...)
        table.insert(heard, { self == frame, ... })
      end)
    end

    game.fire("START_LOOT_ROLL", 7, 60000)

    assert.are.same({ { true, "START_LOOT_ROLL", 7, 60000 } }, heard)
  end)

  it("collects printed lines", function()
    print("one", 2)
    print("three")
    assert.are.same({ "one 2", "three" }, game.printed)
  end)

  it("forgets frames, lines and replaced stand-ins on reset", function()
    local calls = 0
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("START_LOOT_ROLL")
    frame:SetScript("OnEvent", function()
      calls = calls + 1
    end)
    print("old")
    local replaced = 0
    print = function(...)
      replaced = replaced + select("#", ...)
    end
    local standIn = CreateFrame
    CreateFrame = function(...)
      replaced = replaced + 1
      return standIn(...)
    end

    game.reset()
    game.fire("START_LOOT_ROLL", 1)
    print("fresh")

    assert.are.equal(0, calls)
    assert.are.same({ "fresh" }, game.printed)
    assert.is_table(CreateFrame("Frame"))
    assert.are.equal(0, replaced)
  end)

  -- Both tests are the same, so whichever runs second shows nothing is left over.
  for _, turn in ipairs({ "first", "second" }) do
    it("drops a test's stand-ins when the test ends, " .. turn, function()
      assert.is_nil(WowWishlistDB)
      WowWishlistDB = {}
    end)
  end
end)
