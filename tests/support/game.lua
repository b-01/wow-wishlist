-- Stand-ins for the game's functions, and loading addon files the way the game does.
--
-- A test sets a stand-in by assigning a global, for example
--   GetLootRollItemLink = function(rollID) ... end
-- Addon files see it because game.load runs them with the same globals as the test.
-- busted throws away a test's globals when the test ends, so nothing carries over.
--
-- reset and load work on the globals of the function that calls them. So call them straight
-- from a function in the test file: not as `pcall(game.load, ...)` or `before_each(game.reset)`,
-- and not as `return game.load(...)`. Lua then can't tell that the test file is the caller.

local game = {}

local frames = {}

local function createFrame()
  local frame = { events = {}, scripts = {} }

  function frame:RegisterEvent(event)
    self.events[event] = true
  end

  function frame:SetScript(name, script)
    self.scripts[name] = script
  end

  table.insert(frames, frame)
  return frame
end

-- Forgets all frames and printed lines, and puts in a fresh print and CreateFrame.
function game.reset()
  local globals = getfenv(2)
  local printed = {}

  frames = {}
  game.printed = printed

  globals.CreateFrame = createFrame
  globals.print = function(...)
    local parts = {}
    for i = 1, select("#", ...) do
      parts[i] = tostring((select(i, ...)))
    end
    table.insert(printed, table.concat(parts, " "))
  end
end

-- Runs the named files from WowWishlist/ in order. Each gets the addon name and ns.
function game.load(files, ns)
  local globals = getfenv(2)
  ns = ns or {}

  for _, file in ipairs(files) do
    local chunk = assert(loadfile("WowWishlist/" .. file))
    setfenv(chunk, globals)
    chunk("WowWishlist", ns)
  end

  return ns
end

function game.fire(event, ...)
  for _, frame in ipairs(frames) do
    if frame.events[event] and frame.scripts.OnEvent then
      frame.scripts.OnEvent(frame, event, ...)
    end
  end
end

return game
