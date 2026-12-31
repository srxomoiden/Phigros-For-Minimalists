local browse = require("logic.browse")
local charts = require("logic.charts")
local fixtures = require("fixtures")

local all = charts.build(fixtures.songs, fixtures.records)
local function keys(rows) local t = {} for i, c in ipairs(rows) do t[i] = c.key end return table.concat(t, " ") end
local function with(t) local f = browse.empty() for k, v in pairs(t) do f[k] = v end return f end

T.test("By level: khó nhất ở trên, mỗi chart một dòng", function()
  T.eq(keys(browse.list(all, browse.empty(), "level", "IN", {})),
    "B.0/AT B.0/IN D.0/IN C.0/IN A.0/IN E.0/IN B.0/HD A.0/HD B.0/EZ A.0/EZ")
end)
T.test("By name: mỗi bài một dòng, không có độ khó đang chọn thì lấy khó nhất", function()
  T.eq(keys(browse.list(all, browse.empty(), "name", "AT", {})), "E.0/IN A.0/IN B.0/AT C.0/IN D.0/IN")
  T.eq(keys(browse.list(all, with({ lo = 16, hi = 16 }), "name", "IN", {})), "B.0/AT")
end)
T.test("từng điều kiện", function()
  local function l(f) return keys(browse.list(all, with(f), "level", "IN", { ["B.0"] = true })) end
  T.eq(l({ lo = 15, hi = 16 }), "B.0/AT B.0/IN D.0/IN")
  T.eq(l({ difficulties = { AT = true, EZ = true } }), "B.0/AT B.0/EZ A.0/EZ")
  T.eq(l({ unplayed = true, difficulties = { IN = true } }), "D.0/IN E.0/IN")
  T.eq(l({ nofc = true, difficulties = { IN = true } }), "B.0/IN D.0/IN C.0/IN E.0/IN")
  T.eq(l({ belowV = true, difficulties = { HD = true } }), "A.0/HD")
  T.eq(l({ starred = true, nofc = true }), "B.0/AT B.0/IN B.0/EZ")
  T.eq(l({ raises = true, difficulties = { IN = true } }), "B.0/IN D.0/IN C.0/IN E.0/IN")
end)
T.test("thước chỉ có mức có bài", function()
  local rows = browse.list(all, with({ difficulties = { IN = true } }), "level", "IN", {})
  T.eq(browse.stops(rows, "level"), { { label = "15", first = 1, count = 2 }, { label = "14", first = 3, count = 1 },
    { label = "13", first = 4, count = 1 }, { label = "12", first = 5, count = 1 } })
  T.eq(browse.at(browse.stops(rows, "level"), 4), 3)
  local function labels(sort) local t = {} for i, s in ipairs(browse.stops(browse.list(all, browse.empty(), sort, "IN", {}), sort)) do t[i] = s.label end return table.concat(t, " ") end
  T.eq({ labels("name"), labels("grade") }, { "# A B S", "φ S A New" })   -- B, C, F gộp vào A
end)
T.test("biểu đồ đếm theo các điều kiện khác, cột cao nhất theo máy", function()
  local n = {} for i, b in ipairs(browse.bars(all, with({ lo = 15, hi = 15 }), 16, {})) do n[i] = b.label .. ":" .. b.count .. (b.on and "*" or "") end
  T.eq(table.concat(n, " "), "1-10:3 11:1 12:1 13:1 14:1 15:2* 16:1")
end)
T.test("chạm cột: lấy mức đó, nới khoảng, về một mức, bỏ", function()
  local f = browse.press(browse.empty(), { lo = 14, hi = 14 }); T.eq({ f.lo, f.hi }, { 14, 14 })
  f = browse.press(f, { lo = 16, hi = 16 }); T.eq({ f.lo, f.hi }, { 14, 16 })
  f = browse.press(f, { lo = 15, hi = 15 }); T.eq({ f.lo, f.hi }, { 15, 15 })
  f = browse.press(f, { lo = 15, hi = 15 }); T.eq({ f.lo, f.hi }, { nil, nil })
end)
T.test("tìm: đầu tên trước, cả nhạc sĩ, bỏ qua hoa thường", function()
  T.eq(keys(browse.search(all, " alp ", "IN")), "A.0/IN B.0/IN")
  T.eq(keys(browse.search(all, "黒", "IN")), "E.0/IN")
  T.eq(#browse.search(all, "%", "IN"), 0)
end)
T.test("giữ bài đang chọn khi lọc, và trở lại khi bỏ lọc", function()
  local function find(k) for _, c in ipairs(all) do if c.key == k then return c end end end
  local some = browse.list(all, with({ lo = 13, hi = 14 }), "level", "IN", {})     -- C.0/IN A.0/IN
  T.eq(browse.choose(some, "level", find("B.0/AT"), find("B.0/AT")), 1)             -- mức gần nhất
  local every = browse.list(all, browse.empty(), "level", "IN", {})
  T.eq(browse.choose(every, "level", find("B.0/AT"), find("C.0/IN")), 1)            -- lại đúng bài cũ
  T.eq(browse.choose({}, "level", find("B.0/AT"), find("B.0/AT")), nil)
end)
T.test("nhãn đang lọc và chỗ cho nó", function()
  local f = with({ lo = 14, hi = 16, difficulties = { IN = true }, nofc = true })
  local t = {} for i, c in ipairs(browse.chips(f)) do t[i] = c.label end
  T.eq(t, { "Level 14 to 16", "IN", "No FC" })
  T.eq(browse.without(f, "level").lo, nil)
  T.eq({ browse.fit({ 60, 70, 80 }, 210, 50), browse.fit({ 60, 70, 80 }, 150, 50), browse.fit({}, 150, 50) }, { 3, 1, 0 })
end)

T.test("kéo từ cột đầu sang cột kế rồi bấm lại thì về một mức", function()
  local low, next = { lo = 1, hi = 10 }, { lo = 11, hi = 11 }
  local f = browse.press(browse.press(browse.empty(), low), next); T.eq({ f.lo, f.hi }, { 1, 11 })
  f = browse.press(f, low); T.eq({ f.lo, f.hi }, { 1, 10 })
  f = browse.press(f, low); T.eq({ f.lo, f.hi }, { nil, nil })
end)
T.test("không sửa bộ lọc được đưa vào", function()
  local f = with({ lo = 14, hi = 14, difficulties = { IN = true } })
  browse.press(f, { lo = 16, hi = 16 }); browse.without(f, "IN"); browse.without(f, "level")
  T.eq(f, { lo = 14, hi = 14, difficulties = { IN = true } })
end)
