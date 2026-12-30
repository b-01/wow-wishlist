std = "lua51"

-- The only global names the addon itself may set.
globals = { "WowWishlistDB", "SLASH_WOWWISHLIST1", "SlashCmdList" }

-- Other addons' and the game's names that the addon only reads.
read_globals = { "AtlasLoot", "GetLootRollItemInfo", "GetLootRollItemLink", "issecretvalue" }

-- Tests may also replace game functions with stand-ins.
files["tests"] = {
  std = "+busted",
  globals = {
    "AtlasLoot",
    "C_AddOns",
    "C_EquipmentSet",
    "C_Item",
    "CreateFrame",
    "GetInventoryItemID",
    "GetLootRollItemInfo",
    "GetLootRollItemLink",
    "LibStub",
    "format",
    "getfenv",
    "issecretvalue",
    "print",
  },
}
