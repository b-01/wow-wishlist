local _, ns = ...

local function say(text)
  print("WoW Wishlist: " .. text)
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
    ns.AlertWindow.refresh(ns.Rolls.rows())
    PlaySound(SOUNDKIT.ALARM_CLOCK_WARNING_3, "Master")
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
    say(
      "can't read AtlasLoot's favourites, so there will be no roll alerts. "
        .. "AtlasLoot may have changed in an update."
    )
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

SLASH_WOWWISHLIST1 = "/wishlist"
SlashCmdList.WOWWISHLIST = function(text)
  if text:lower():match("^%s*move%s*$") then
    if ns.AlertWindow.toggleMoving() then
      say("drag the window, then type /wishlist move again.")
    else
      say("position saved.")
    end
  else
    say("/wishlist move lets you drag the alert window.")
  end
end
