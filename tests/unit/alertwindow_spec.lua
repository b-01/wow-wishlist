local game = require("tests.support.game")

local MIGHT = { rollID = 11, name = "Mograine's Might", icon = 133052, note = "for healing" }
local CLOTH = { rollID = 12, name = "Linen Cloth", icon = 132889 }

-- Methods that do nothing here, because what they change can only be checked in the game.
local CHECKED_IN_GAME = {
  "SetBackdrop",
  "SetClampedToScreen",
  "SetHeight",
  "SetNonSpaceWrap",
  "SetSize",
  "SetTexture",
  "SetWidth",
}

describe("AlertWindow", function()
  local ns, window, frames, droppedAt

  local function createRegion()
    ---@type table<string, any>
    local region = { points = {} }
    for _, name in ipairs(CHECKED_IN_GAME) do
      region[name] = function() end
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

    function line.GetStringHeight()
      return 12
    end

    return line
  end

  -- A frame that remembers what these tests look at.
  local function createFrame()
    local frame = createRegion()
    frame.shown = true
    frame.lines = {}
    frame.scripts = {}

    frame.CreateTexture = createRegion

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

  local function framesTakingMouse()
    local found = {}
    for _, frame in ipairs(frames) do
      if frame.takesMouse then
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

  it("takes mouse clicks only in moving mode", function()
    ns.AlertWindow.refresh({ MIGHT, CLOTH })
    -- Not nil: the window has to switch the mouse off itself and not rely on the game.
    assert.is_false(window.takesMouse)
    assert.same({}, framesTakingMouse())
    ns.AlertWindow.toggleMoving()
    assert.same({ window }, framesTakingMouse())
    ns.AlertWindow.toggleMoving()
    assert.same({}, framesTakingMouse())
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
