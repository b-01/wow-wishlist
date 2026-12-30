local game = require("tests.support.game")

local MIGHT = { rollID = 11, name = "Mograine's Might", icon = 133052, note = "for healing" }
local CLOTH = { rollID = 12, name = "Linen Cloth", icon = 132889 }

-- The stand-in for a text wraps after this many characters and is this high per line.
local CHARACTERS_PER_LINE = 40
local LINE_HEIGHT = 12

-- Methods that do nothing here, because these tests don't look at what they change.
local IGNORED = {
  "SetBackdrop",
  "SetClampedToScreen",
  "SetNonSpaceWrap",
  "SetTexture",
}

describe("AlertWindow", function()
  local ns, window, frames, droppedAt

  local function createRegion()
    ---@type table<string, any>
    local region = { points = {} }
    for _, name in ipairs(IGNORED) do
      region[name] = function() end
    end

    function region:SetSize(width, height)
      self.width, self.height = width, height
    end

    function region:SetWidth(width)
      self.width = width
    end

    function region:SetHeight(height)
      self.height = height
    end

    function region:SetPoint(...)
      table.insert(self.points, { ... })
    end

    return region
  end

  local function createText()
    local line = createRegion()

    function line:SetText(text)
      self.text = text
    end

    function line:GetStringHeight()
      return LINE_HEIGHT * math.max(1, math.ceil(#self.text / CHARACTERS_PER_LINE))
    end

    return line
  end

  -- A frame that remembers what these tests look at.
  local function createFrame(kind, _, parent, template)
    local frame = createRegion()
    frame.kind = kind
    frame.parent = parent
    frame.template = template
    -- In the game a button takes the mouse without being told to.
    frame.takesMouse = kind == "Button" or nil
    frame.shown = true
    frame.lines = {}
    frame.scripts = {}
    -- The game puts a frame right above its parent, but the X's template asks for level 510.
    frame.level = kind == "Button" and 510 or (parent and parent.level or 0) + 1

    frame.CreateTexture = createRegion

    function frame:GetFrameLevel()
      return self.level
    end

    function frame:SetFrameLevel(level)
      self.level = level
    end

    function frame:CreateFontString()
      local line = createText()
      table.insert(self.lines, line)
      return line
    end

    function frame:Show()
      self.shown = true
    end

    function frame:Hide()
      self.shown = false
    end

    function frame:SetShown(shown)
      self.shown = shown
    end

    function frame:ClearAllPoints()
      self.points = {}
    end

    function frame:GetPoint(i)
      return unpack(self.points[i])
    end

    function frame:EnableMouse(enabled)
      self.takesMouse = enabled
    end

    function frame:SetMovable(movable)
      self.movable = movable
    end

    function frame:RegisterForDrag(button)
      self.dragButton = button
    end

    function frame:SetScript(name, script)
      self.scripts[name] = script
    end

    function frame:StartMoving()
      assert(self.movable, "the game only moves frames that are movable")
    end

    function frame:StopMovingOrSizing()
      self.points = { droppedAt }
    end

    table.insert(frames, frame)
    return frame
  end

  before_each(function()
    frames = {}
    UIParent = {}
    CreateFrame = createFrame
    WowWishlistDB = {}
    ns = game.load({ "AlertWindow.lua" })
    window = frames[1]
  end)

  -- Every text that can be seen, from top to bottom.
  local function visibleTexts()
    local texts = {}
    for _, frame in ipairs(frames) do
      for _, line in ipairs(frame.lines) do
        if window.shown and frame.shown and line.text ~= "" then
          table.insert(texts, line.text)
        end
      end
    end
    return texts
  end

  -- A frame can only be seen if the frames it is in are shown too.
  local function isVisible(frame)
    while frame and frame ~= UIParent do
      if not frame.shown then
        return false
      end
      frame = frame.parent
    end
    return true
  end

  local function framesTakingMouse()
    local found = {}
    for _, frame in ipairs(frames) do
      if frame.takesMouse and isVisible(frame) then
        table.insert(found, frame)
      end
    end
    return found
  end

  local function dragTo(...)
    assert.equal("LeftButton", window.dragButton)
    droppedAt = { ... }
    window.scripts.OnDragStart(window, "LeftButton")
    window.scripts.OnDragStop(window)
  end

  it("is hidden without rows", function()
    assert.is_false(window.shown)
    ns.AlertWindow.refresh({})
    assert.is_false(window.shown)
  end)

  it("shows the name and note of every row", function()
    ns.AlertWindow.refresh({ MIGHT, CLOTH })
    assert.same(
      { "On your wishlist", "Mograine's Might", "for healing", "Linen Cloth" },
      visibleTexts()
    )
  end)

  it("stops showing a roll that ended", function()
    ns.AlertWindow.refresh({ MIGHT, CLOTH })
    ns.AlertWindow.refresh({ MIGHT })
    assert.same({ "On your wishlist", "Mograine's Might", "for healing" }, visibleTexts())
  end)

  it("shows a roll in a row that was hidden before", function()
    ns.AlertWindow.refresh({ MIGHT })
    ns.AlertWindow.refresh({})
    ns.AlertWindow.refresh({ CLOTH })
    assert.same({ "On your wishlist", "Linen Cloth" }, visibleTexts())
  end)

  it("hides again when the last row goes", function()
    ns.AlertWindow.refresh({ MIGHT })
    assert.is_true(window.shown)
    ns.AlertWindow.refresh({})
    assert.is_false(window.shown)
  end)

  it("doesn't show the note of an earlier roll in the same place", function()
    ns.AlertWindow.refresh({ MIGHT })
    local framesBefore = #frames
    ns.AlertWindow.refresh({ CLOTH })
    assert.equal(framesBefore, #frames)
    assert.same({ "On your wishlist", "Linen Cloth" }, visibleTexts())
  end)

  -- The frames made after the window are the rows, from top to bottom, and their X buttons.
  local function rowHeights()
    local heights = {}
    for i = 2, #frames do
      if frames[i].kind == "Frame" then
        table.insert(heights, frames[i].height)
      end
    end
    return heights
  end

  -- The X of every row, from top to bottom.
  local function closeButtons()
    local buttons = {}
    for _, frame in ipairs(frames) do
      if frame.kind == "Button" then
        table.insert(buttons, frame)
      end
    end
    return buttons
  end

  local function click(button)
    button.scripts.OnClick(button, "LeftButton")
  end

  -- A note of 100 characters, so three lines.
  local LONG = { rollID = 13, name = "Linen Cloth", icon = 132889, note = string.rep("a", 100) }

  it("makes a short row as high as the icon", function()
    ns.AlertWindow.refresh({ MIGHT })
    assert.same({ 32 }, rowHeights())
    -- Padding, heading, gap, row, padding.
    assert.equal(12 + 12 + 8 + 32 + 12, window.height)
  end)

  it("makes a row with a long note as high as its texts", function()
    ns.AlertWindow.refresh({ LONG })
    -- One line of name and three of note.
    assert.same({ 48 }, rowHeights())
    assert.equal(12 + 12 + 8 + 48 + 12, window.height)
  end)

  it("makes the window high enough for two rows and the gaps", function()
    ns.AlertWindow.refresh({ MIGHT, LONG })
    assert.same({ 32, 48 }, rowHeights())
    assert.equal(12 + 12 + 8 + 32 + 8 + 48 + 12, window.height)
  end)

  it("shows its heading in moving mode without rows", function()
    assert.is_true(ns.AlertWindow.toggleMoving())
    assert.same({ "On your wishlist" }, visibleTexts())
    assert.is_false(ns.AlertWindow.toggleMoving())
    assert.is_false(window.shown)
  end)

  it("stays in moving mode when the last row goes", function()
    ns.AlertWindow.refresh({ MIGHT })
    ns.AlertWindow.toggleMoving()
    ns.AlertWindow.refresh({})
    assert.is_true(window.shown)
  end)

  it("keeps showing the rows after moving mode", function()
    ns.AlertWindow.refresh({ MIGHT })
    ns.AlertWindow.toggleMoving()
    ns.AlertWindow.toggleMoving()
    assert.is_true(window.shown)
  end)

  it("lets only the X take the mouse", function()
    ns.AlertWindow.refresh({ MIGHT, CLOTH })
    local first, second = unpack(closeButtons())
    assert.equal("UIPanelCloseButtonNoScripts", first.template)
    -- Not nil: the window has to switch the mouse off itself and not rely on the game.
    assert.is_false(window.takesMouse)
    assert.same({ first, second }, framesTakingMouse())
    ns.AlertWindow.toggleMoving()
    assert.same({ window, first, second }, framesTakingMouse())
    ns.AlertWindow.toggleMoving()
    ns.AlertWindow.refresh({ CLOTH })
    assert.same({ first }, framesTakingMouse())
  end)

  -- Higher up, the X would show through a window that covers the alert, and take its clicks.
  it("keeps the X right above its row", function()
    ns.AlertWindow.refresh({ MIGHT, CLOTH })
    for _, button in ipairs(closeButtons()) do
      assert.equal(button.parent:GetFrameLevel() + 1, button:GetFrameLevel())
    end
  end)

  it("puts a small X in the top right corner of its row", function()
    ns.AlertWindow.refresh({ MIGHT, CLOTH })
    for _, button in ipairs(closeButtons()) do
      assert.same({ { "TOPRIGHT", button.parent, "TOPRIGHT", 0, 0 } }, button.points)
      assert.equal(20, button.width)
      assert.equal(20, button.height)
    end
  end)

  it("keeps the texts clear of the X", function()
    ns.AlertWindow.refresh({ MIGHT })
    local button = closeButtons()[1]
    local row = button.parent
    assert.equal(276, row.width)
    -- The texts start 8 right of the icon, and need 8 between them and the X.
    assert.same({ { "TOPLEFT", row.icon, "TOPRIGHT", 8, 0 } }, row.name.points)
    assert.same({ { "TOPLEFT", row.name, "BOTTOMLEFT", 0, 0 } }, row.note.points)
    for _, text in ipairs({ row.name, row.note }) do
      assert.is_true(row.icon.width + 8 + text.width + 8 + button.width <= row.width)
    end
  end)

  it("tells which roll was dismissed", function()
    local dismissed = {}
    ns.AlertWindow.onDismiss = function(rollID)
      table.insert(dismissed, rollID)
    end
    ns.AlertWindow.refresh({ MIGHT, CLOTH })
    click(closeButtons()[2])
    assert.same({ 12 }, dismissed)
  end)

  it("dismisses the roll that a row shows now", function()
    local dismissed = {}
    ns.AlertWindow.onDismiss = function(rollID)
      table.insert(dismissed, rollID)
    end
    ns.AlertWindow.refresh({ MIGHT, CLOTH })
    ns.AlertWindow.refresh({ CLOTH })
    click(closeButtons()[1])
    assert.same({ 12 }, dismissed)
  end)

  it("saves the position after dragging", function()
    ns.AlertWindow.toggleMoving()
    dragTo("TOPLEFT", UIParent, "BOTTOMLEFT", 40, 500)
    assert.same(
      { position = { point = "TOPLEFT", relativePoint = "BOTTOMLEFT", x = 40, y = 500 } },
      WowWishlistDB
    )
  end)

  it("starts above the middle of the screen", function()
    ns.AlertWindow.restorePosition()
    assert.same({ { "CENTER", UIParent, "CENTER", 0, 200 } }, window.points)
  end)

  it("goes back to the saved position", function()
    ns.AlertWindow.toggleMoving()
    dragTo("TOPLEFT", UIParent, "BOTTOMLEFT", 40, 500)
    WowWishlistDB.position = { point = "TOP", relativePoint = "BOTTOM", x = 7, y = 300 }
    ns.AlertWindow.restorePosition()
    -- Only this one point: with two the game would stretch the window between them.
    assert.same({ { "TOP", UIParent, "BOTTOM", 7, 300 } }, window.points)
  end)
end)
