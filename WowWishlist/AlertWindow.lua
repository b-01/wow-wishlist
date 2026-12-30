local _, ns = ...

local AlertWindow = {}
ns.AlertWindow = AlertWindow

local WIDTH = 300
local PADDING = 12
local GAP = 8
local ICON_SIZE = 32
local ROW_WIDTH = WIDTH - 2 * PADDING
local TEXT_WIDTH = ROW_WIDTH - ICON_SIZE - GAP

local FIRST_POSITION = { point = "CENTER", relativePoint = "CENTER", x = 0, y = 200 }

local moving = false

-- Height of all rows, each with the gap above it. 0 when there are no rows.
local rowsHeight = 0

local window = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
window:Hide()
window:SetWidth(WIDTH)
window:SetBackdrop(BACKDROP_TOAST_12_12)
window:SetClampedToScreen(true)
window:SetMovable(true)
window:RegisterForDrag("LeftButton")
window:SetScript("OnDragStart", function()
  window:StartMoving()
end)
window:SetScript("OnDragStop", function()
  window:StopMovingOrSizing()
  local point, _, relativePoint, x, y = window:GetPoint(1)
  WowWishlistDB.position = { point = point, relativePoint = relativePoint, x = x, y = y }
end)
-- The window may lie over the roll buttons, so clicks have to go through it.
window:EnableMouse(false)

local heading = window:CreateFontString(nil, "ARTWORK", "GameFontNormalLeft")
heading:SetPoint("TOPLEFT", window, "TOPLEFT", PADDING, -PADDING)
heading:SetText("On your wishlist")

-- The game can't delete frames, so rows are kept and filled again.
local rowFrames = {}

local function createRowFrame(above)
  local frame = CreateFrame("Frame", nil, window)
  frame:SetWidth(ROW_WIDTH)
  frame:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -GAP)

  frame.icon = frame:CreateTexture(nil, "ARTWORK")
  frame.icon:SetSize(ICON_SIZE, ICON_SIZE)
  frame.icon:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)

  -- With a fixed width and no height, a text wraps and is as high as its lines need.
  frame.name = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightLeft")
  frame.name:SetWidth(TEXT_WIDTH)
  frame.name:SetPoint("TOPLEFT", frame.icon, "TOPRIGHT", GAP, 0)

  frame.note = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmallLeft")
  frame.note:SetWidth(TEXT_WIDTH)
  frame.note:SetPoint("TOPLEFT", frame.name, "BOTTOMLEFT", 0, 0)
  -- Also breaks a word that is longer than the line, such as a link.
  frame.note:SetNonSpaceWrap(true)

  return frame
end

---@param frame table
---@param row Row
---@return number height
local function fillRowFrame(frame, row)
  frame.icon:SetTexture(row.icon)
  frame.name:SetText(row.name)
  frame.note:SetText(row.note or "")

  local textHeight = frame.name:GetStringHeight()
  if row.note then
    textHeight = textHeight + frame.note:GetStringHeight()
  end
  local height = math.max(ICON_SIZE, textHeight)
  frame:SetHeight(height)
  frame:Show()
  return height
end

local function updateWindow()
  window:SetHeight(PADDING + heading:GetStringHeight() + rowsHeight + PADDING)
  window:SetShown(moving or rowsHeight > 0)
end

---@param rows Row[]
function AlertWindow.refresh(rows)
  rowsHeight = 0
  for i, row in ipairs(rows) do
    rowFrames[i] = rowFrames[i] or createRowFrame(rowFrames[i - 1] or heading)
    rowsHeight = rowsHeight + GAP + fillRowFrame(rowFrames[i], row)
  end
  for i = #rows + 1, #rowFrames do
    rowFrames[i]:Hide()
  end
  updateWindow()
end

-- In moving mode the window can be dragged, and it shows even without rows.
---@return boolean moving
function AlertWindow.toggleMoving()
  moving = not moving
  window:EnableMouse(moving)
  updateWindow()
  return moving
end

-- Puts the window where it was dragged to, or in its first position. The game has to have loaded
-- WowWishlistDB before this is called.
function AlertWindow.restorePosition()
  local position = WowWishlistDB.position or FIRST_POSITION
  window:ClearAllPoints()
  window:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)
end
