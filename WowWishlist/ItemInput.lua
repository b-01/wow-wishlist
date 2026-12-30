local _, ns = ...

local ItemInput = {}
ns.ItemInput = ItemInput

-- The biggest 32-bit number. The game's item IDs are no bigger than that.
local HIGHEST_ID = 2147483647

-- Reads what b01 typed or pasted: an item ID, or a Wowhead link to an item.
---@param text string
---@return number? itemID
---@return ("otherVersion"|"notAnItem")? problem only when there's no itemID
function ItemInput.read(text)
  local digits = text:match("^%s*(%d+)%s*$") or text:match("/forever/.*item=(%d+)")
  -- An ID can mean another item in another version of the game, so only links for Forever count.
  if not digits and text:match("item=%d") then
    return nil, "otherVersion"
  end

  local itemID = tonumber(digits)
  if not itemID or itemID > HIGHEST_ID then
    return nil, "notAnItem"
  end
  return itemID
end
