local game = require("tests.support.game")

-- The stand-in for a text wraps after this many characters and is this high per line.
local CHARACTERS_PER_LINE = 40
local LINE_HEIGHT = 12

-- Methods that do nothing here, because these tests don't look at what they change.
local IGNORED = {
  "SetBackdrop",
  "SetFrameLevel",
  "SetFrameStrata",
  "SetPoint",
  "SetSize",
  "SetWidth",
}

describe("AddWindow", function()
  local ns, window, itemField, noteField, addButton, closeButton
  -- cursorIn is the field with the cursor, texts are the lines the window shows.
  local cursorIn, texts, added

  local function createRegion()
    ---@type table<string, any>
    local region = { text = "" }
    for _, name in ipairs(IGNORED) do
      region[name] = function() end
    end

    function region:SetText(text)
      self.text = text
    end

    return region
  end

  local function createText()
    local line = createRegion()

    function line:GetStringHeight()
      return LINE_HEIGHT * math.max(1, math.ceil(#self.text / CHARACTERS_PER_LINE))
    end

    table.insert(texts, line)
    return line
  end

  -- A frame that remembers what these tests look at.
  local function createFrame(kind, name, parent, template)
    assert(name == nil, "a frame's name would be a global name")
    local frame = createRegion()
    frame.kind = kind
    frame.template = template
    frame.shown = true
    frame.scripts = {}
    frame.CreateFontString = createText

    frame.GetFrameLevel = function()
      return 1
    end

    function frame:SetHeight(height)
      self.height = height
    end

    function frame:Show()
      self.shown = true
    end

    function frame:Hide()
      self.shown = false
    end

    function frame:IsShown()
      return self.shown
    end

    function frame:EnableMouse(enabled)
      self.takesMouse = enabled
    end

    function frame:SetScript(script, callback)
      self.scripts[script] = callback
    end

    if kind == "EditBox" then
      -- In the game a field takes the cursor by itself unless it's told not to.
      frame.autoFocus = true

      function frame:SetAutoFocus(autoFocus)
        self.autoFocus = autoFocus
      end

      function frame:SetMaxLetters(letters)
        self.maxLetters = letters
      end

      function frame:GetText()
        return self.text
      end

      function frame:SetFocus()
        assert(parent.shown, "the game only puts the cursor in a field that shows")
        cursorIn = self
      end

      table.insert(texts, frame)
    end

    if not window then
      window = frame
    elseif kind == "EditBox" then
      if itemField then
        noteField = frame
      else
        itemField = frame
      end
    elseif template == "UIPanelCloseButtonNoScripts" then
      closeButton = frame
    else
      addButton = frame
    end
    return frame
  end

  before_each(function()
    game.reset()
    window, itemField, noteField, addButton, closeButton = nil, nil, nil, nil, nil
    cursorIn, texts, added = nil, {}, {}
    UIParent = {}
    CreateFrame = createFrame
    ns = game.load({ "AddWindow.lua" })
    ns.AddWindow.onAdd = function(...)
      table.insert(added, { ... })
    end
  end)

  local function fill(itemText, noteText)
    itemField:SetText(itemText)
    noteField:SetText(noteText)
  end

  local function shows(text)
    for _, line in ipairs(texts) do
      if line.text == text then
        return true
      end
    end
    return false
  end

  it("is hidden until it's opened", function()
    assert.is_false(window.shown)
    ns.AddWindow.open()
    assert.is_true(window.shown)
  end)

  it("says what it's for and names its fields", function()
    assert.is_true(shows("Add to your wishlist"))
    assert.is_true(shows("Wowhead link or item ID"))
    assert.is_true(shows("Note"))
    assert.equal("Add", addButton.text)
  end)

  it("opens empty with the cursor in the first field", function()
    ns.AddWindow.open()
    assert.equal("", itemField.text)
    assert.equal("", noteField.text)
    assert.equal(itemField, cursorIn)
    assert.is_false(itemField.autoFocus)
    assert.is_false(noteField.autoFocus)
  end)

  it("keeps what was typed when /wishlist is typed again", function()
    ns.AddWindow.open()
    fill("7723", "main hand")
    ns.AddWindow.open()
    assert.equal("7723", itemField.text)
    assert.equal("main hand", noteField.text)
  end)

  it("starts empty after it was closed", function()
    ns.AddWindow.open()
    fill("7723", "main hand")
    ns.AddWindow.showMessage("Added.")
    closeButton.scripts.OnClick(closeButton)
    ns.AddWindow.open()
    assert.equal("", itemField.text)
    assert.equal("", noteField.text)
    assert.is_false(shows("Added."))
  end)

  for what, act in pairs({
    ["a click on Add"] = function()
      addButton.scripts.OnClick(addButton)
    end,
    ["Enter in the first field"] = function()
      itemField.scripts.OnEnterPressed(itemField)
    end,
    ["Enter in the second field"] = function()
      noteField.scripts.OnEnterPressed(noteField)
    end,
  }) do
    it("reports both fields after " .. what, function()
      ns.AddWindow.open()
      fill("7723", "main hand")
      act()
      assert.same({ { "7723", "main hand" } }, added)
      assert.is_true(window.shown)
    end)
  end

  for what, act in pairs({
    ["a click on the X"] = function()
      closeButton.scripts.OnClick(closeButton)
    end,
    ["Escape in the first field"] = function()
      itemField.scripts.OnEscapePressed(itemField)
    end,
    ["Escape in the second field"] = function()
      noteField.scripts.OnEscapePressed(noteField)
    end,
  }) do
    it("closes after " .. what, function()
      ns.AddWindow.open()
      act()
      assert.is_false(window.shown)
      assert.same({}, added)
    end)
  end

  -- The template's Tab key goes to the fields named here.
  it("goes from field to field with Tab", function()
    assert.equal("InputBoxTemplate", itemField.template)
    assert.equal("InputBoxTemplate", noteField.template)
    assert.equal(noteField, itemField.nextEditBox)
    assert.equal(noteField, itemField.previousEditBox)
    assert.equal(itemField, noteField.nextEditBox)
    assert.equal(itemField, noteField.previousEditBox)
  end)

  it("takes as many letters for a note as AtlasLoot", function()
    assert.equal(100, noteField.maxLetters)
    assert.is_nil(itemField.maxLetters)
  end)

  it("grows with its message", function()
    ns.AddWindow.open()
    local empty = window.height
    ns.AddWindow.showMessage(("x"):rep(CHARACTERS_PER_LINE))
    local oneLine = window.height
    ns.AddWindow.showMessage(("x"):rep(3 * CHARACTERS_PER_LINE))
    assert.equal(oneLine + 2 * LINE_HEIGHT, window.height)
    assert.is_true(oneLine >= empty + LINE_HEIGHT)
    ns.AddWindow.showMessage("")
    assert.equal(empty, window.height)
  end)

  it("empties the fields for the next item", function()
    ns.AddWindow.open()
    fill("7723", "main hand")
    noteField:SetFocus()
    ns.AddWindow.showMessage("Added.")
    ns.AddWindow.clear()
    assert.equal("", itemField.text)
    assert.equal("", noteField.text)
    assert.equal(itemField, cursorIn)
    assert.is_true(shows("Added."))
  end)

  it("keeps clicks from going through", function()
    assert.is_true(window.takesMouse)
  end)
end)
