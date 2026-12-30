local _, ns = ...

local Rolls = {}
ns.Rolls = Rolls

---@class Row
---@field rollID number
---@field name string
---@field icon number
---@field note string?

-- The open alerts, oldest first.
---@type Row[]
local rows = {}

-- Open rolls whose alert b01 hid. The game keeps naming them as open, so without this they would
-- come back after a loading screen.
---@type table<number, true>
local dismissed = {}

local function indexOf(rollID)
  for i, row in ipairs(rows) do
    if row.rollID == rollID then
      return i
    end
  end
end

-- Adds a row if the item is on the wishlist.
---@param rollID number
---@param link string?
---@param name string?
---@param icon number
---@return "added"|"ignored"
function Rolls.add(rollID, link, name, icon)
  -- Both are nil for a roll that is already gone. We can be told about the same roll twice.
  if not link or not name or indexOf(rollID) or dismissed[rollID] then
    return "ignored"
  end

  -- AtlasLoot's lists are keyed by number, and match gives a string.
  local entry = ns.AtlasLoot.find(tonumber(link:match("|Hitem:(%d+)")))
  if not entry then
    return "ignored"
  end

  table.insert(rows, { rollID = rollID, name = name, icon = icon, note = entry.note })
  return "added"
end

---@param rollID number
---@return "added"|"ignored"|"hidden"
function Rolls.start(rollID)
  local link = GetLootRollItemLink(rollID)
  local icon, name = GetLootRollItemInfo(rollID)
  -- Touching a hidden value raises an error, so this has to come before any other use.
  if issecretvalue(link) or issecretvalue(name) then
    return "hidden"
  end
  return Rolls.add(rollID, link, name, icon)
end

local function removeRow(rollID)
  local i = indexOf(rollID)
  if i then
    table.remove(rows, i)
  end
end

-- The roll has ended.
---@param rollID number
function Rolls.remove(rollID)
  removeRow(rollID)
  dismissed[rollID] = nil
end

-- Hides the alert of a roll that is still open.
---@param rollID number
function Rolls.dismiss(rollID)
  removeRow(rollID)
  dismissed[rollID] = true
end

-- Drops the rows of all other rolls and forgets that they were dismissed. We aren't always told
-- that a roll ended.
---@param rollIDs number[]
function Rolls.keepOnly(rollIDs)
  local open = {}
  for _, rollID in ipairs(rollIDs) do
    open[rollID] = true
  end
  -- From the end, so removing a row doesn't move the ones still to be looked at.
  for i = #rows, 1, -1 do
    if not open[rows[i].rollID] then
      table.remove(rows, i)
    end
  end
  for rollID in pairs(dismissed) do
    if not open[rollID] then
      dismissed[rollID] = nil
    end
  end
end

function Rolls.clear()
  rows = {}
  dismissed = {}
end

---@return Row[] rows in the order the rolls started
function Rolls.rows()
  return rows
end
