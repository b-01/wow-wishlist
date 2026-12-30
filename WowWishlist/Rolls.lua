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

function Rolls.clear()
  rows = {}
end

---@return Row[] rows in the order the rolls started
function Rolls.rows()
  return rows
end
