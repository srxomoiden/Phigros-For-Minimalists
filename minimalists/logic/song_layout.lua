-- where the song list's parts go. rects are as in menu_layout.lua: they lean, x is their top side's
local px = require("logic.metrics").px
local songs = {}

local ROW, SEAM = 64, 4 -- a song's row and the gap under it
local TAP = 60

-- extra = { switches = { width of each one's words }, sides = how many buttons beside Play, levels = how many
-- difficulties (4), home = the width of the words on the back button }
function songs.of(m, extra)
  local W, H, t, tablet = m.W, m.H, m.slope, m.tablet
  local function u(n) return px(m, n) end
  local count, sides, home = #extra.switches, extra.sides, extra.home or u(90)
  local levels = extra.levels or 4
  local ax = W * (tablet and 0.5556 or 716 / 1200) -- where the picture starts, halfway down the screen
  local tap, end_ = u(TAP), W - m.right

  -- a part whose left side is at x halfway down its own height, and one in a column at x halfway down the screen
  local function slab(x, y, w, h) return { x = x + h * t / 2, y = y, w = w, h = h } end
  local function lean(x, y, w, h) return { x = x + (H / 2 - y) * t, y = y, w = w, h = h } end
  local function edge(y) return ax + (H / 2 - y) * t end

  local r = { ax = ax, row = u(ROW) + u(SEAM), switches = {}, sides = {}, levels = {} }

  -- the left side: the ruler, then the list
  local foot = m.left + H / 2 * t + u(12)
  local rulerW, top = u(tablet and 150 or 128), u(136)
  local lx = foot + rulerW + u(12)
  r.ruler = lean(foot, top, rulerW, H - top)
  r.list = lean(lx, top, ax - lx - u(14), H - top)
  local bar = u(76)
  local function at(x) return x + (H / 2 - bar - tap / 2) * t end
  r.mode = slab(at(foot), bar, rulerW, tap)
  r.filter = slab(at(lx), bar, u(90), tap)
  local from = at(lx) + u(98)
  r.chips = slab(from, bar, edge(bar + tap / 2) - u(14) - from, tap)
  r.back = slab(m.left + u(28), u(12), math.max(tap, u(30) + home + u(10)), tap)

  -- the top right corner, from the settings leftwards
  local gap, x = u(tablet and 24 or 20), end_ - u(tablet and 24 or 12)
  local function word(w)
    local rect = slab(x - w, u(12), w, tap)
    x = x - w
    return rect
  end
  r.settings = word(u(tablet and 102 or 50))
  if not tablet then x = x - u(10) end
  r.rks = word(u(100) + gap)
  -- a narrow phone keeps their icons
  r.short = x - u(225) < edge(u(42))
  r.random = word(r.short and u(52) or u(100) + gap)
  r.search = word(r.short and u(52) or u(85) + gap)
  local title = m.left + u(28) + u(30) + home + u(20)
  r.title = slab(title, u(12), r.search.x - tap * t / 2 - u(20) - title, tap)
  local fieldX = tablet and edge(0) + u(28) or math.max(end_ - u(24 + 360), edge(u(42)) + u(20))
  r.field = slab(fieldX, u(12), end_ - u(24) - fieldX, tap)

  if tablet then
    -- every row goes from the slanted side to the same margin
    local M, G = u(24), u(6)
    local function row(y, h) local left = edge(y + h / 2) + u(28); return left, end_ - M - left - h * t / 2 end
    local function split(y, h, n)
      local left, w = row(y, h)
      local out, one = {}, (w - (n - 1) * G) / n
      for i = 0, n - 1 do out[i + 1] = slab(left + i * (one + G), y, one, h) end
      return out
    end
    local barH = u(88)
    local barY = H - barH
    local y = barY - u(14)
    if count > 0 then
      local _, w = row(y - tap, tap)
      -- narrower than this, they go on two rows
      local rows = (w - (count - 1) * G) / count < u(110) and 2 or 1
      local first = math.ceil(count / rows)
      if rows == 2 then
        y = y - tap
        for i, one in ipairs(split(y, tap, count - first)) do r.switches[first + i] = one end
        y = y - G
      end
      y = y - tap
      for i, one in ipairs(split(y, tap, first)) do r.switches[i] = one end
      y = y - u(8)
    end
    y = y - u(70)
    r.levels = split(y, u(70), levels)
    y = y - u(12) - u(44)
    local left, w = row(y, u(44))
    r.score = slab(left, y, w, u(44))
    y = y - u(82)
    left = row(y, u(82))
    r.star = slab(end_ - M + u(14) - tap, y + u(11), tap, tap)
    r.name = slab(left, y, end_ - M - u(50) - left, u(82))

    local start = edge(barY + barH / 2) + u(28)
    local one = (W + barH * t / 2 - start - sides * G) / (sides + 1.7)
    for i = 1, sides do r.sides[i] = slab(start + (sides - i) * (one + G), barY, one, barH) end
    r.play = slab(start + sides * (one + G), barY, 0, barH)

    local gaps, up = { u(12), u(14), G, u(10) }, u(84)
    local fixed = 4 * tap + gaps[1] + gaps[2] + gaps[3] + gaps[4]
    local high = math.max(u(100), math.min(u(190), y - u(18) - up - fixed))
    local function wide(at_, h) local l, w_ = row(at_, h); return slab(l, at_, w_, h) end
    r.bars, r.picks = wide(up, high), {}
    up = up + high
    for i = 1, 3 do
      up = up + gaps[i]
      r.picks[i] = wide(up, tap)
      up = up + tap
    end
    up = up + gaps[4]
    left = row(up, tap)
    r.clear = slab(left - u(10), up, u(110), tap)
    r.close = slab(end_ - M + u(10) - u(80), up, u(80), tap)
    r.sheet = { x = edge(0), y = 0, w = W + H * t - edge(0), h = up + tap + u(6) }
  else
    local function left(bottom, h) return edge(H - u(bottom + h / 2)) + u(34) end
    -- the switches, each as wide as its words, on two rows when one is too short, narrower when two are
    local function place(rows, scale)
      local half = tap * t / 2
      local function start(row) return left(88 + (rows - row) * TAP, TAP) - u(14) end
      local row, x_ = 1, start(1)
      for i, w in ipairs(extra.switches) do
        w = (w + u(28)) * scale
        if x_ + w + half > end_ and row < rows then row, x_ = row + 1, start(row + 1) end
        if x_ + w + half > end_ then return false end
        r.switches[i] = slab(x_, H - u(88) - tap * (rows - row + 1), w, tap)
        x_ = x_ + w
      end
      return true
    end
    local rows, scale = 1, 1
    while not place(rows, scale) do
      if rows == 1 then rows = 2 else scale = scale * 0.92 end
    end
    local up = rows == 2 and TAP or 0
    for i = 1, 4 do r.levels[i] = i <= levels and slab(left(152 + up, 60) + (i - 1) * u(84), H - u(212 + up), u(78), tap) or nil end
    r.score = slab(left(220 + up, 40), H - u(260 + up), end_ - u(20) - left(220 + up, 40), u(40))
    local name = left(262 + up, 78)
    r.star = slab(end_ - u(20) - tap, H - u(331 + up), tap, tap)
    r.name = slab(name, H - u(340 + up), end_ - u(20) - tap - name, u(78))

    -- beside Play: when there are too many, they get narrower, then Play does
    local h = u(86)
    local low, room = edge(H - h / 2) + u(6), nil
    local playW, one = u(214), u(92)
    room = end_ - playW - u(4) - low
    if sides > 0 then
      one = math.min(one, room / sides)
      if one < tap then
        playW = math.max(u(150), playW - (tap * sides - room))
        one = math.min(tap, (end_ - playW - u(4) - low) / sides)
      end
    end
    r.play = slab(end_ - playW + h * t / 2, H - h, 0, h)
    for i = 1, sides do r.sides[i] = slab(end_ - playW - u(4) - i * one, H - h, one, h) end

    local up_, x_ = u(32), ax + u(26)
    local w = math.min(u(386), end_ - u(11) - lean(x_, up_, 0, 0).x)
    r.bars, r.picks = lean(x_, up_, w, u(146)), {}
    up_ = up_ + u(146)
    for i, g in ipairs({ 12, 18, 6 }) do
      up_ = up_ + u(g)
      r.picks[i] = lean(x_, up_, w, tap)
      up_ = up_ + tap
    end
    local closeW = math.min(u(300), end_ - (edge(H - h / 2) + u(130)))
    r.clear = slab(edge(H - h / 2) + u(16), H - h, u(110), h)
    r.close = slab(end_ - closeW + h * t / 2, H - h, 0, h)
    r.close.w = W - r.close.x
    r.sheet = { x = edge(0), y = 0, w = W + H * t - edge(0), h = H }
  end
  r.play.w = W - r.play.x
  return r
end

-- the largest upright rect in a leaning one, what a finger can go through to a button under it
function songs.inner(m, rect)
  return { x = rect.x, y = rect.y, w = math.max(1, rect.w - rect.h * m.slope), h = rect.h }
end

-- rects that cover a screen but for its holes, which are upright
function songs.blockers(W, H, holes)
  local cuts = { 0, H }
  for _, h in ipairs(holes) do
    for _, y in ipairs({ h.y, h.y + h.h }) do if y > 0 and y < H then cuts[#cuts + 1] = y end end
  end
  table.sort(cuts)
  local out = {}
  for i = 1, #cuts - 1 do
    local y, low = cuts[i], cuts[i + 1]
    if low > y then
      local across = {}
      for _, h in ipairs(holes) do if h.y < low and h.y + h.h > y then across[#across + 1] = h end end
      table.sort(across, function(a, b) return a.x < b.x end)
      local x = 0
      for _, h in ipairs(across) do
        if h.x > x then out[#out + 1] = { x = x, y = y, w = h.x - x, h = low - y } end
        x = math.max(x, h.x + h.w)
      end
      if x < W then out[#out + 1] = { x = x, y = y, w = W - x, h = low - y } end
    end
  end
  return out
end

return songs
