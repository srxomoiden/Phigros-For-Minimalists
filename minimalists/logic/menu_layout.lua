-- where the menu's parts go. a rect { x, y, w, h } is in canvas points from the screen's top left, and leans with the
-- game's slant: x is its top side's, its bottom side is h * slope further left
local px = require("logic.metrics").px
local menu = {}

local TOP, DOCK, SEAM = 20, 80, 8 -- a tablet has no gap at the top
local SHUT, HEADER, PAD = 94, 66, 14
local TILE = { phone = 99, tablet = 132 } -- the lowest a chapter is
local CELL_W, CELL_H, GAP, EDGE = 144, 100, 6, 16 -- the panels' buttons
local ASIDE = 100 -- what the mods' panel leaves on its left

-- open is the strip that's open. while another opens, from is the one that was and t how far along it is, 0 to 1.
-- l and r are how much of the outer strips is off a tablet's screen
function menu.strips(m, count, open, from, t)
  local top, seam = m.tablet and 0 or px(m, TOP), px(m, SEAM)
  local h = m.H - top - px(m, DOCK) - seam
  local lean = h * m.slope
  local x, right = m.left + seam + lean, m.W - m.right - seam
  local shut = px(m, SHUT)
  local wide = right - x - (count - 1) * (shut + seam)
  local bleed = m.tablet and math.ceil(lean + 2 * seam) or 0
  local strips = {}
  for i = 1, count do
    local w = i == open and wide or shut
    if from and from ~= open then
      if i == open then w = shut + (wide - shut) * t elseif i == from then w = wide + (shut - wide) * t end
    end
    local l, r = i == 1 and bleed or 0, i == count and bleed or 0
    strips[i] = { x = x - l, y = top, w = w + l + r, h = h, open = i == open, l = l, r = r }
    x = x + w + seam
  end
  return strips
end

-- the chapters of an open strip. view is what shows of them, at the strip's foot. a tile's x is from view's slanted left
-- side whatever its y, for them to scroll along the slant
function menu.grid(m, strip, n)
  local seam, pad = px(m, SEAM), px(m, PAD)
  local w, room = strip.w - strip.l - strip.r - 2 * pad, strip.h - px(m, HEADER) - 2 * pad
  local cols, h
  if m.tablet then
    -- the columns that fill the strip with tiles closest to a cover's shape
    local low, best = px(m, TILE.tablet), math.huge
    for c = 2, 4 do
      local wide, down = (w - (c - 1) * seam) / c, math.ceil(n / c)
      local high = math.max(low, (room - (down - 1) * seam) / down)
      local used = math.min(1, (down * high + (down - 1) * seam) / room)
      local bad = math.abs(math.log(wide / high / 1.6)) + 2 * (1 - used)
      if bad < best then cols, h, best = c, math.floor(high), bad end
    end
  else
    cols, h = 3, px(m, TILE.phone)
    if (w - 2 * seam) / 3 < px(m, 150) then cols = 2 end
  end
  local wide, tiles = (w - (cols - 1) * seam) / cols, {}
  for i = 0, n - 1 do
    local col = i % cols
    local x = col * (wide + seam)
    -- the last one goes on to the end of its row where the strip is meant to be full
    tiles[i + 1] = { x = x, y = i // cols * (h + seam), w = m.tablet and i == n - 1 and w - x or wide, h = h }
  end
  local height = math.ceil(n / cols) * (h + seam) - seam
  local high = math.min(height, room)
  local y = strip.y + strip.h - pad - high
  return {
    cols = cols, tiles = tiles, height = height,
    view = { x = strip.x + strip.l + pad - (y - strip.y) * m.slope, y = y, w = w, h = high },
  }
end

-- the bar at the foot. its buttons are upright. mods is whether there's any
function menu.dock(m, mods)
  local h, w = px(m, 68), px(m, 100)
  local y, right = m.H - px(m, DOCK) + px(m, 6), m.W - m.right - px(m, EDGE)
  local x = m.left + px(m, 18)
  return {
    full = { x = x, y = y, w = px(m, 102), h = h },
    background = { x = x + px(m, 114), y = y, w = px(m, 119), h = h },
    mods = mods and { x = right - 2 * w, y = y, w = w, h = h } or nil,
    settings = { x = right - w, y = y, w = w, h = h },
  }
end

-- the mods' panel, with a cell for each of n buttons, the first closest to Settings: up to three a row and as many rows
-- as there's room for, then a column more at a time on the left. a button added at the end moves none of the others.
-- a cell's x and y are from the panel's corner, its middle what shows of it
function menu.panel(m, n)
  local w, h, gap, pad = px(m, CELL_W), px(m, CELL_H), px(m, GAP), px(m, PAD)
  local rows = m.tablet and 4 or 3
  local block = 3 * rows
  local down = math.min(rows, math.ceil(n / 3))
  local across = n <= block and math.min(n, 3) or 3 + math.ceil((n - block) / rows)
  local high = down * (h + gap) - gap + 2 * pad
  local foot = m.H - px(m, DOCK)
  -- the first column's right side where the panel ends, the same however many rows there are
  local right = m.W - m.right - px(m, EDGE) - pad - (2 * h + gap + 2 * pad) * m.slope
  local inner = across * (w + gap) - gap
  local wide = math.min(inner, right - pad - px(m, ASIDE) - m.left)
  local p = { x = right - wide - pad + high * m.slope, y = foot - high, h = high, across = across, scroll = inner > wide }
  p.w = m.W + high * m.slope - p.x
  p.view = { x = pad - pad * m.slope, y = pad, w = p.w - pad, h = high - 2 * pad }
  p.cells = {}
  for i = 0, n - 1 do
    local col, row = i % 3, i // 3
    if i >= block then col, row = 3 + (i - block) // rows, (i - block) % rows end
    local y = high - pad - row * (h + gap) - h
    local x = right - col * (w + gap) - w + (high - y) * m.slope - p.x
    local all = w
    if m.tablet and col == 0 then all = p.w - x end -- on to the side of the screen
    local shown = math.min(p.x + x - h * m.slope / 2 + all, m.W) - (p.x + x - h * m.slope / 2)
    p.cells[i + 1] = { x = x, y = y, w = all, h = h, middle = x - h * m.slope / 2 + shown / 2 }
  end
  return p
end

-- the Background panel, a row of n from the left side of the screen
function menu.skies(m, n)
  local w, h, gap, pad = px(m, CELL_W), px(m, CELL_H), px(m, GAP), px(m, PAD)
  local high = h + 2 * pad
  local left = m.left + px(m, 28)
  local p = { x = 0, y = m.H - px(m, DOCK) - high, h = high, cells = {} }
  p.w = left + n * (w + gap) - gap + pad + 2 * high * m.slope
  for i = 0, n - 1 do
    p.cells[i + 1] = { x = left + i * (w + gap) + (h + pad) * m.slope, y = pad, w = w, h = h }
  end
  return p
end

return menu
