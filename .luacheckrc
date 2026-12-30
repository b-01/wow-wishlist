std = "lua51"

-- The only global names the addon itself may set.
globals = { "WowWishlistDB", "SLASH_WOWWISHLIST1", "SlashCmdList" }

-- Other addons' and the game's names that the addon only reads.
read_globals = {
  "AtlasLoot",
  "BACKDROP_TOAST_12_12",
  "C_Item",
  "C_Timer",
  "CreateFrame",
  "GetActiveLootRollIDs",
  "GetLootRollItemInfo",
  "GetLootRollItemLink",
  "Item",
  "PlaySound",
  "SOUNDKIT",
  "UIParent",
  "issecretvalue",
}

-- Tests may also replace game functions with stand-ins.
files["tests"] = {
  std = "+busted",
  globals = {
    "AtlasLoot",
    "C_AddOns",
    "C_EquipmentSet",
    "C_Item",
    "C_Timer",
    "CreateFrame",
    "GetActiveLootRollIDs",
    "GetInventoryItemID",
    "GetLootRollItemInfo",
    "GetLootRollItemLink",
    "Item",
    "LibStub",
    "PlaySound",
    "SOUNDKIT",
    "UIParent",
    "format",
    "getfenv",
    "issecretvalue",
    "math.random",
    "print",
  },
}
