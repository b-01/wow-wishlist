std = "lua51"

-- The only global names the addon itself may set.
globals = { "WowWishlistDB", "SLASH_WOWWISHLIST1", "SlashCmdList" }

-- Other addons' and the game's names that the addon only reads.
read_globals = {
  "AtlasLoot",
  "BACKDROP_TOAST_12_12",
  "CreateFrame",
  "GetActiveLootRollIDs",
  "GetLootRollItemInfo",
  "GetLootRollItemLink",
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
    "CreateFrame",
    "GetActiveLootRollIDs",
    "GetInventoryItemID",
    "GetLootRollItemInfo",
    "GetLootRollItemLink",
    "LibStub",
    "PlaySound",
    "SOUNDKIT",
    "UIParent",
    "format",
    "getfenv",
    "issecretvalue",
    "print",
  },
}
