describe("WowWishlist.toc", function()
  it("declares Forever, AtlasLoot and the saved position", function()
    local toc = assert(io.open("WowWishlist/WowWishlist.toc")):read("*a")
    assert.matches("## Interface: 16001\n", toc, 1, true)
    assert.matches("## Dependencies: AtlasLootClassic\n", toc, 1, true)
    assert.matches("## SavedVariables: WowWishlistDB\n", toc, 1, true)
  end)

  -- The game only loads the files listed here, and Main.lua uses what the others set up.
  it("lists every Lua file once, Main.lua last", function()
    local listed = {}
    for line in io.lines("WowWishlist/WowWishlist.toc") do
      if line ~= "" and not line:match("^#") then
        table.insert(listed, line)
      end
    end
    assert.equal("Main.lua", listed[#listed])

    local files = {}
    for path in io.popen("ls WowWishlist/*.lua"):lines() do
      table.insert(files, (path:gsub("^WowWishlist/", "")))
    end
    table.sort(files)
    table.sort(listed)
    assert.same(files, listed)
  end)
end)
