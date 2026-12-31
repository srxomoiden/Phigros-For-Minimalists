local catalog = require("logic.catalog")
local fixtures = require("fixtures")

local KNOWN = { c4 = { group = "Main story", order = 2 }, legacy = { group = "Main story", order = 1 },
  riz = { group = "Collab", order = 1 }, AllSong = { group = "Library", order = 1, title = "All songs" } }
local LIST = { { code = "c4", title = "Chapter 4", count = 8 }, { code = "AllSong", title = "ALL", count = 300 },
  { code = "new9", title = "Mới", count = 5 }, { code = "legacy", title = "Legacy", count = 8 } }

T.test("chia nhóm, bỏ nhóm trống, chapter lạ vào Other", function()
  local g = catalog.group(LIST, KNOWN)
  T.eq({ g[1].name, g[2].name, g[3].name, #g }, { "Main story", "Library", "Other", 3 })
  T.eq({ g[1].chapters[1].code, g[1].chapters[2].code }, { "legacy", "c4" })
end)
T.test("Library có Starred ngay sau Singles, hoặc sau All songs khi không có Singles", function()
  local library = catalog.group(LIST, KNOWN)[2].chapters
  T.eq({ library[1].title, library[2].code, library[2].title }, { "All songs", "Starred", "Starred" })
end)
T.test("tìm lại chapter đã nhớ, không còn thì nil", function()
  local g = catalog.group(LIST, KNOWN)
  T.eq({ catalog.where(g, "c4") }, { 1, 2 })
  T.eq(catalog.where(g, "gone"), nil)
end)
T.test("fan chart dùng danh sách gốc", function()
  T.eq({ catalog.classic("FanCharts"), catalog.classic("c4") }, { true, false })
end)
T.test("mọi chapter đọc được trên máy đều có nhóm", function()
  for _, c in ipairs(fixtures.chapters) do T.ok(require("data.chapters")[c.code], c.code) end
end)

T.test("tên nút mod theo biểu tượng của nó, không nhận ra thì nil", function()
  local icons = { users = {}, search = {} }
  local names = require("data.mods").tabs
  T.eq({ catalog.name(names, icons, icons.users), catalog.name(names, icons, {}) }, { "Rooms", nil })
end)
