std = "lua51"

-- The only global names the addon itself may set.
globals = { "WowWishlistDB", "SLASH_WOWWISHLIST1", "SlashCmdList" }

-- Tests may also replace game functions with stand-ins.
files["tests"] = {
  std = "+busted",
  globals = { "CreateFrame", "print" },
}
