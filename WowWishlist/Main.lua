local _, ns = ...

local function say(text)
  print("WoW Wishlist: " .. text)
end

local function sayCantReadFavourites()
  say(
    "can't read AtlasLoot's favourites, so there will be no roll alerts. "
      .. "AtlasLoot may have changed in an update."
  )
end

local function showAlerts()
  ns.AlertWindow.refresh(ns.Rolls.rows())
  PlaySound(SOUNDKIT.ALARM_CLOCK_WARNING_3, "Master")
end

-- Once the game hides one item it probably hides the next one too. Saying it once is enough.
local saidHidden = false

local function startRolls(rollIDs)
  local added = false
  for _, rollID in ipairs(rollIDs) do
    local result = ns.Rolls.start(rollID)
    if result == "added" then
      added = true
    elseif result == "hidden" and not saidHidden then
      saidHidden = true
      say("the game hides which item is being rolled on, so I can't check it.")
    end
  end

  if added then
    showAlerts()
  end
end

---@param rollID number
function ns.AlertWindow.onDismiss(rollID)
  ns.Rolls.dismiss(rollID)
  ns.AlertWindow.refresh(ns.Rolls.rows())
end

local onEvent = {}

function onEvent.PLAYER_LOGIN()
  WowWishlistDB = WowWishlistDB or {}
  ns.AlertWindow.restorePosition()
  -- AtlasLoot has set up its favourites by now.
  if not ns.AtlasLoot.connect() then
    sayCantReadFavourites()
  end
end

-- After /reload the game doesn't announce rolls that are still open, so ask for them. A row whose
-- roll isn't among them is over, even if we never heard it end.
function onEvent.PLAYER_ENTERING_WORLD()
  local rollIDs = GetActiveLootRollIDs()
  ns.Rolls.keepOnly(rollIDs)
  ns.AlertWindow.refresh(ns.Rolls.rows())
  startRolls(rollIDs)
end

function onEvent.START_LOOT_ROLL(rollID)
  startRolls({ rollID })
end

function onEvent.CANCEL_LOOT_ROLL(rollID)
  ns.Rolls.remove(rollID)
  ns.AlertWindow.refresh(ns.Rolls.rows())
end

-- After a Need roll the game can send this and no CANCEL_LOOT_ROLL.
onEvent.MAIN_SPEC_NEED_ROLL = onEvent.CANCEL_LOOT_ROLL

function onEvent.CANCEL_ALL_LOOT_ROLLS()
  ns.Rolls.clear()
  ns.AlertWindow.refresh(ns.Rolls.rows())
end

local frame = CreateFrame("Frame")
for event in pairs(onEvent) do
  frame:RegisterEvent(event)
end
frame:SetScript("OnEvent", function(_, event, ...)
  onEvent[event](...)
end)

local TEST_SECONDS = 60

-- Counts down from -1, so a test roll never has the ID of a real one.
local lastTestRollID = 0

-- Called once the game is done loading the item's data, which it also is when loading failed.
local function startTestRoll(itemID)
  lastTestRollID = lastTestRollID - 1
  local rollID = lastTestRollID
  local name, link, _, _, _, _, _, _, _, icon = C_Item.GetItemInfo(itemID)
  if not name then
    say("the game couldn't load item " .. itemID .. ". Type /wishlist test to try again.")
    return
  end
  if ns.Rolls.add(rollID, link, name, icon) == "added" then
    showAlerts()
    C_Timer.After(TEST_SECONDS, function()
      onEvent.CANCEL_LOOT_ROLL(rollID)
    end)
  end
end

local function test()
  local itemIDs = ns.AtlasLoot.itemIDs()
  if not itemIDs then
    sayCantReadFavourites()
    return
  end

  -- Asking for the data of an item the game doesn't know raises an error.
  local known = {}
  for _, itemID in ipairs(itemIDs) do
    if C_Item.DoesItemExistByID(itemID) then
      table.insert(known, itemID)
    end
  end
  if #known == 0 then
    say("there's no item on your switched-on AtlasLoot lists to test with.")
    return
  end

  local itemID = known[math.random(#known)]
  Item:CreateFromItemID(itemID):ContinueOnItemLoad(function()
    startTestRoll(itemID)
  end)
end

local function trim(text)
  return text:match("^%s*(.-)%s*$")
end

local INPUT_PROBLEMS = {
  notAnItem = "Enter a Wowhead link to an item, or an item ID.",
  otherVersion = "That link is for another version of the game, where item IDs can be different. "
    .. "Use a link with /forever/ in it.",
}

-- What the add window says for each answer of ns.AtlasLoot.add. %s is the item.
local SAVED = {
  added = "Added %s.",
  noteChanged = "Changed the note for %s.",
  alreadyThere = "%s is already on your list.",
}

-- Counts the clicks on Add, so a name that arrives late doesn't replace a newer message.
local addCount = 0

---@param text string
---@param note string
function ns.AddWindow.onAdd(text, note)
  addCount = addCount + 1
  local thisAdd = addCount

  local itemID, problem = ns.ItemInput.read(text)
  if not itemID then
    ns.AddWindow.showMessage(INPUT_PROBLEMS[problem])
    return
  end
  if not C_Item.DoesItemExistByID(itemID) then
    ns.AddWindow.showMessage("The game doesn't know item " .. itemID .. ", so nothing was saved.")
    return
  end

  local result = ns.AtlasLoot.add(itemID, trim(note))
  if result == "failed" then
    ns.AddWindow.showMessage(
      "Can't put items on AtlasLoot's list. AtlasLoot may have changed in an update."
    )
    return
  end

  if result ~= "alreadyThere" then
    ns.AddWindow.clear()
  end
  -- The item's name may have to be loaded first. Until then the old message would be wrong.
  ns.AddWindow.showMessage("")
  Item:CreateFromItemID(itemID):ContinueOnItemLoad(function()
    if thisAdd == addCount then
      local _, link = C_Item.GetItemInfo(itemID)
      ns.AddWindow.showMessage(SAVED[result]:format(link or ("item " .. itemID)))
    end
  end)
end

SLASH_WOWWISHLIST1 = "/wishlist"
SlashCmdList.WOWWISHLIST = function(text)
  local command = trim(text:lower())
  if command == "" then
    ns.AddWindow.open()
  elseif command == "move" then
    if ns.AlertWindow.toggleMoving() then
      say("drag the window, then type /wishlist move again.")
    else
      say("position saved.")
    end
  elseif command == "test" then
    test()
  else
    say("/wishlist opens a window to add an item to your wishlist.")
    say("/wishlist move lets you drag the alert window.")
    say("/wishlist test shows the alert for one of your wishlist items, as if it had dropped.")
  end
end
