local _, ns = ...

---@class AddWindow
---@field onAdd fun(text: string, note: string) Set by Main.lua. Called with what's in the fields.
local AddWindow = {}
ns.AddWindow = AddWindow

local WIDTH = 300
local PADDING = 12
local GAP = 8
local CLOSE_SIZE = 20
local FIELD_HEIGHT = 20
local BUTTON_WIDTH = 80
local BUTTON_HEIGHT = 22
local CONTENT_WIDTH = WIDTH - 2 * PADDING
-- The border of a field sticks out this far to the left of the field.
local FIELD_BORDER = 5
-- As many as AtlasLoot takes when a note is typed there.
local NOTE_LETTERS = 100

local window = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
window:Hide()
window:SetWidth(WIDTH)
-- Held at its top edge, so the fields stay in place when a message makes the window higher.
window:SetPoint("TOP", UIParent, "CENTER", 0, 80)
window:SetFrameStrata("DIALOG")
window:SetBackdrop(BACKDROP_TOAST_12_12)
window:EnableMouse(true)

local function close()
  window:Hide()
end

local closeButton = CreateFrame("Button", nil, window, "UIPanelCloseButtonNoScripts")
closeButton:SetSize(CLOSE_SIZE, CLOSE_SIZE)
closeButton:SetPoint("TOPRIGHT", window, "TOPRIGHT", -GAP, -GAP)
-- The template puts it far above everything else, so it would show through a window that covers
-- this one, and take clicks there.
closeButton:SetFrameLevel(window:GetFrameLevel() + 1)
closeButton:SetScript("OnClick", close)

local heading = window:CreateFontString(nil, "ARTWORK", "GameFontNormalLeft")
heading:SetPoint("TOPLEFT", window, "TOPLEFT", PADDING, -PADDING)
heading:SetText("Add to your wishlist")

local function createLabel(text)
  local label = window:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmallLeft")
  label:SetText(text)
  return label
end

local function createField(label)
  local field = CreateFrame("EditBox", nil, window, "InputBoxTemplate")
  field:SetSize(CONTENT_WIDTH - FIELD_BORDER, FIELD_HEIGHT)
  field:SetPoint("TOPLEFT", label, "BOTTOMLEFT", FIELD_BORDER, 0)
  field:SetAutoFocus(false)
  field:SetScript("OnEscapePressed", close)
  return field
end

local itemLabel = createLabel("Wowhead link or item ID")
itemLabel:SetPoint("TOPLEFT", heading, "BOTTOMLEFT", 0, -GAP)
local itemField = createField(itemLabel)

local noteLabel = createLabel("Note")
noteLabel:SetPoint("TOPLEFT", itemField, "BOTTOMLEFT", -FIELD_BORDER, -GAP)
local noteField = createField(noteLabel)
noteField:SetMaxLetters(NOTE_LETTERS)

-- The template's Tab key goes to these. With Shift it goes to the previous one.
itemField.nextEditBox, itemField.previousEditBox = noteField, noteField
noteField.nextEditBox, noteField.previousEditBox = itemField, itemField

local addButton = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
addButton:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
addButton:SetPoint("TOPLEFT", noteField, "BOTTOMLEFT", -FIELD_BORDER, -GAP)
addButton:SetText("Add")

local function add()
  AddWindow.onAdd(itemField:GetText(), noteField:GetText())
end
addButton:SetScript("OnClick", add)
itemField:SetScript("OnEnterPressed", add)
noteField:SetScript("OnEnterPressed", add)

-- With a fixed width and no height, a text wraps and is as high as its lines need.
local message = createLabel("")
message:SetWidth(CONTENT_WIDTH)
message:SetPoint("TOPLEFT", addButton, "BOTTOMLEFT", 0, -GAP)

-- Replaces the message below the button. An empty one takes no space.
---@param text string
function AddWindow.showMessage(text)
  message:SetText(text)

  local height = PADDING + heading:GetStringHeight()
  for _, label in ipairs({ itemLabel, noteLabel }) do
    height = height + GAP + label:GetStringHeight() + FIELD_HEIGHT
  end
  height = height + GAP + BUTTON_HEIGHT
  if text ~= "" then
    height = height + GAP + message:GetStringHeight()
  end
  window:SetHeight(height + PADDING)
end

-- Empties the fields for the next item.
function AddWindow.clear()
  itemField:SetText("")
  noteField:SetText("")
  itemField:SetFocus()
end

-- Starts empty, unless the window is already open.
function AddWindow.open()
  if window:IsShown() then
    itemField:SetFocus()
    return
  end
  -- The game only puts the cursor in a field that shows.
  window:Show()
  AddWindow.clear()
  AddWindow.showMessage("")
end
