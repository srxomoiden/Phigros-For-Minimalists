local metrics = require("logic.metrics")
local menu = require("logic.menu_layout")
local song_layout = require("logic.song_layout")
local px = metrics.px

local PHONES = { { 2340, 1080, 476 }, { 1920, 1080, 401 }, { 2400, 1080, 400 }, { 2520, 1080, 400 }, { 2400, 1080, 400, 120 } }
local TABLETS = { { 2732, 2048, 264 }, { 2360, 1640, 264 }, { 2266, 1488, 326 }, { 2560, 1600, 276 }, { 2000, 1200, 224 } }

local function size(w, h, dpi, notch)
  return metrics.of({ width = w, height = h, dpi = dpi, left = notch or 0, right = notch or 0 }, "Auto", 0.2568)
end
local function over(list, fn)
  for _, s in ipairs(list) do
    local ok, e = xpcall(fn, debug.traceback, size(table.unpack(s)))
    if not ok then error(table.concat(s, "x") .. ": " .. e, 0) end
  end
end
local function each(fn) return function() over(PHONES, fn); over(TABLETS, fn) end end
local function tablets(fn) return function() over(TABLETS, fn) end end

-- a rect's x is its top side's: along the slant, x + y * slope stays the same
local function overlap(m, a, b)
  local x, z = a.x + a.y * m.slope, b.x + b.y * m.slope
  return a.y < b.y + b.h - 1 and b.y < a.y + a.h - 1 and x < z + b.w - 1 and z < x + a.w - 1
end
local function words(m, n) local t = {} for i = 1, n do t[i] = px(m, 80) end return t end
local function pick(r, ...)
  local t = {}
  for _, k in ipairs({ ... }) do
    if r[k].x then t[#t + 1] = r[k] else for _, one in ipairs(r[k]) do t[#t + 1] = one end end
  end
  return t
end
local function count(rects, x, y)
  local n = 0
  for _, r in ipairs(rects) do if x > r.x and x < r.x + r.w and y > r.y and y < r.y + r.h then n = n + 1 end end
  return n
end
local function gridOf(w, h, dpi) local m = size(w, h, dpi); return menu.grid(m, menu.strips(m, 5, 1)[1], 7) end

T.test("menu: lát và ô nằm trong khung, đủ to", each(function(m)
  for _, count in ipairs({ 5, 6 }) do for open = 1, count do   -- 6 khi có nhóm Other
    local strips = menu.strips(m, count, open)
    for i, s in ipairs(strips) do
      T.ok(i == open or s.w >= px(m, 94))
      T.ok(i == 1 or s.x >= strips[i - 1].x + strips[i - 1].w)
    end
    for _, n in ipairs({ 1, 4, 7, 12, 30 }) do
      local g = menu.grid(m, strips[open], n)
      T.eq(#g.tiles, n)
      for _, t in ipairs(g.tiles) do T.ok(t.w >= px(m, 140) and t.h >= px(m, 60) and t.x + t.w <= g.view.w + 1) end
    end
  end end
end))
T.test("menu tablet: lưới lấp kín lát, ô cuối kéo kín hàng", tablets(function(m)
  local g = menu.grid(m, menu.strips(m, 5, 1)[1], 7)
  local last = g.tiles[7]
  T.near(last.x + last.w, g.view.w, 2)
  T.near(last.y + last.h, g.view.h, 4)
end))
T.test("lưới điện thoại: 3 cột, máy 16:9 thì 2", function()
  T.eq({ gridOf(2400, 1080, 400).cols, gridOf(1920, 1080, 401).cols }, { 3, 2 })
end)
T.test("bảng Mods nở lên, rồi sang trái, rồi cuộn", function()
  local phone, tablet = size(2400, 1080, 400), size(2732, 2048, 264)
  local function shape(m, n) local p = menu.panel(m, n) return { p.across, #p.cells, p.scroll } end
  T.eq({ shape(phone, 2), shape(phone, 9), shape(phone, 10), shape(phone, 40) }, { { 2, 2, false }, { 3, 9, false }, { 4, 10, false }, { 14, 40, true } })
  T.eq({ shape(tablet, 12), shape(tablet, 13) }, { { 3, 12, false }, { 4, 13, false } })
  for n = 2, 40 do -- thêm một nút thì nút cũ đứng yên so với góc dưới phải
    local a, b = menu.panel(phone, n - 1), menu.panel(phone, n)
    T.eq(a.cells[1].w, b.cells[1].w)
    if not b.scroll then T.near(a.x + a.cells[n - 1].x, b.x + b.cells[n - 1].x, 1) end
  end
end)
T.test("bảng Background: một hàng, nằm gọn trên thanh dưới", each(function(m)
  for n = 2, 5 do
    local p, dock = menu.skies(m, n), menu.dock(m, true)
    T.eq(#p.cells, n)
    T.near(p.y + p.h, m.H - px(m, 80), 1)
    T.ok(p.x + p.cells[1].x >= m.left and p.x + p.cells[n].x + p.cells[n].w <= m.W - m.right)
    T.ok(not overlap(m, dock.full, dock.background) and not overlap(m, dock.background, dock.mods))
  end
end))
T.test("màn chọn bài: không đè nhau, không tràn, tránh tai thỏ", each(function(m)
  for _, extra in ipairs({ { switches = words(m, 1), sides = 0 }, { switches = words(m, 3), sides = 2 }, { switches = words(m, 6), sides = 4 } }) do
    local r = song_layout.of(m, extra)
    local taps = pick(r, "back", "mode", "filter", "star", "levels", "switches", "sides", "play", "search", "random", "settings")
    for i, a in ipairs(taps) do
      T.ok(a.h >= px(m, 60) - 1)
      T.ok(a.x - a.h * m.slope >= m.left - 1 and a.x + a.w <= m.W - (a == r.play and 0 or m.right) + 1 and a.y >= 0 and a.y + a.h <= m.H + 1)
      T.ok(not overlap(m, a, r.list))
      for j = i + 1, #taps do T.ok(not overlap(m, a, taps[j])) end
    end
    T.ok(r.list.w >= px(m, 320))
  end
end))
T.test("bảng lọc tablet không đè tên bài, điện thoại nằm gọn", each(function(m)
  local r = song_layout.of(m, { switches = words(m, 3), sides = 2 })
  T.ok(r.clear.y + r.clear.h <= (m.tablet and r.name.y or m.H) + 1)
  T.ok(r.bars.h >= px(m, 100))
end))
T.test("tấm chắn phủ hết trừ lỗ", each(function(m)
  local holes = { { x = 100, y = 900, w = 200, h = 100 }, { x = 400, y = 900, w = 90, h = 60 }, { x = m.W - 300, y = 700, w = 300, h = 380 } }
  local walls = song_layout.blockers(m.W, m.H, holes)
  for x = 5, m.W - 5, 20 do for y = 5, m.H - 5, 20 do
    T.eq(count(walls, x, y) > 0, count(holes, x, y) == 0)
  end end
end))

T.test("lát đang chuyển thì vẫn kín khung, đầu và cuối khớp hai trạng thái", each(function(m)
  local from, to = menu.strips(m, 5, 2), menu.strips(m, 5, 4)
  T.eq(menu.strips(m, 5, 4, 2, 0)[2].w, from[2].w); T.eq(menu.strips(m, 5, 4, 2, 1)[4].w, to[4].w)
  local half = menu.strips(m, 5, 4, 2, 0.5)
  T.near(half[5].x + half[5].w, to[5].x + to[5].w, 1)
end))
T.test("nhiều nút mod hơn hai hàng thì co lại, không tràn", each(function(m)
  for _, n in ipairs({ 9, 14 }) do
    local r = song_layout.of(m, { switches = words(m, n), sides = 6 })
    T.eq({ #r.switches, #r.sides }, { n, 6 })
    for _, a in ipairs(pick(r, "switches", "sides", "play")) do
      T.ok(a.x + a.w <= m.W + 1 and not overlap(m, a, r.list))
      T.ok(not overlap(m, a, r.star))
    end
  end
end))
T.test("Search và Random có chữ khi đủ chỗ, như hình đã duyệt; hẹp quá thì chỉ còn biểu tượng", function()
  local extra = { switches = {}, sides = 2 }
  T.eq(song_layout.of(size(1200, 540, 203.2), extra).short, false)
  T.eq(song_layout.of(size(1920, 1080, 401), extra).short, true)
end)
