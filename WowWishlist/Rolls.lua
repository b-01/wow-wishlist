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

local function indexOf(rollID)
  for i, row in ipairs(rows) do
    if row.rollID == rollID then
      return i
    end
  end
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
  -- Both are nil for a roll that is already gone. We can be told about the same roll twice.
  if not link or not name or indexOf(rollID) then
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
function Rolls.remove(rollID)
  local i = indexOf(rollID)
  if i then
    table.remove(rows, i)
  end
end

-- Drops the rows of all other rolls. We aren't always told that a roll ended.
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
end

function Rolls.clear()
  rows = {}
end

---@return Row[] rows in the order the rolls started
function Rolls.rows()
  return rows
end
