-- which charts a song list shows and in what order, the ruler's stops, the filter panel's bars, and the search
local browse = {}

local HARDER = { EZ = 1, HD = 2, IN = 3, AT = 4 }
local DIFFICULTIES = { "EZ", "HD", "IN", "AT" }
local GRADES = { "φ", "FC", "V", "S", "A", "New" } -- By grade's stops, A holding B, C and F as well
local BARS = 7

-- what a chart needs for each condition, in the order their labels are shown
local CONDITIONS = {
  { "unplayed", "Not played", function(c) return not c.record end },
  { "nofc", "No FC", function(c) return not (c.record and c.record.fc) end },
  { "starred", "Starred", function(c, stars) return stars[c.id] end },
  { "belowV", "Below V", function(c) return c.grade ~= "φ" and c.grade ~= "V" end },
  { "raises", "Raises RKS", function(c) return c.raises end },
}
browse.CONDITIONS = CONDITIONS

-- a filter lets everything through: lo and hi are levels, difficulties a set, the rest the conditions above. wide is
-- set when lo to hi is more than one bar of the panel
function browse.empty() return { difficulties = {} } end

local function copy(filter)
  local f = {}
  for k, v in pairs(filter) do f[k] = v end
  f.difficulties = {}
  for d, on in pairs(filter.difficulties) do f.difficulties[d] = on end
  return f
end

local function passes(c, f, stars, anyLevel)
  if not anyLevel and f.lo and (c.level < f.lo or c.level > f.hi) then return false end
  if next(f.difficulties) and not f.difficulties[c.difficulty] then return false end
  for _, k in ipairs(CONDITIONS) do if f[k[1]] and not k[3](c, stars) then return false end end
  return true
end

local function stop(c, sort)
  if sort == "level" then return tostring(c.level) end
  if sort == "name" then return c.name:match("^%a") and c.name:sub(1, 1):upper() or "#" end
  if not c.record then return "New" end
  if c.grade == "φ" then return "φ" end
  if c.record.fc then return "FC" end
  return (c.grade == "V" or c.grade == "S") and c.grade or "A"
end

-- where a chart's stop is on the whole scale, smaller being higher in the list
local function place(c, sort)
  if sort == "level" then return -c.level end
  local label = stop(c, sort)
  if sort == "name" then return label == "#" and 0 or label:byte() - 64 end
  for i, g in ipairs(GRADES) do if g == label then return i end end
end

local function byName(a, b)
  local x, y = a.name:lower(), b.name:lower()
  if x ~= y then return x < y end
  return a.key < b.key
end

-- a song once, at the difficulty asked if it's among the charts, else at its hardest there
local function once(list, difficulty)
  local by, order = {}, {}
  for _, c in ipairs(list) do
    local had = by[c.id]
    if not had then order[#order + 1] = c.id end
    if not had or c.difficulty == difficulty
      or had.difficulty ~= difficulty and HARDER[c.difficulty] > HARDER[had.difficulty] then
      by[c.id] = c
    end
  end
  local out = {}
  for i, id in ipairs(order) do out[i] = by[id] end
  return out
end

-- sort is "level" (each chart), "name" or "grade" (each song once)
function browse.list(list, filter, sort, difficulty, stars)
  local rows = {}
  for _, c in ipairs(list) do if passes(c, filter, stars) then rows[#rows + 1] = c end end
  if sort ~= "level" then rows = once(rows, difficulty) end
  table.sort(rows, function(a, b)
    local x, y = place(a, sort), place(b, sort)
    if x ~= y then return x < y end
    if sort == "level" and a.constant ~= b.constant then return a.constant > b.constant end
    if sort == "grade" and a.record and a.record.score ~= b.record.score then return a.record.score > b.record.score end
    return byName(a, b)
  end)
  return rows
end

-- the songs with the text in their name or composer, those whose name starts with it first
function browse.search(list, text, difficulty)
  text = text:match("^%s*(.-)%s*$"):lower()
  local found = {}
  for _, c in ipairs(list) do
    if c.name:lower():find(text, 1, true) or c.composer:lower():find(text, 1, true) then found[#found + 1] = c end
  end
  found = once(found, difficulty)
  local function starts(c) return c.name:lower():sub(1, #text) == text end
  table.sort(found, function(a, b)
    if starts(a) ~= starts(b) then return starts(a) end
    return byName(a, b)
  end)
  return found
end

-- the ruler: only the stops with rows, where each starts and how many it has
function browse.stops(rows, sort)
  local stops = {}
  for i, c in ipairs(rows) do
    local label, last = stop(c, sort), stops[#stops]
    if last and last.label == label then
      last.count = last.count + 1
    else
      stops[#stops + 1] = { label = label, first = i, count = 1 }
    end
  end
  return stops
end

-- the stop the row at index is in
function browse.at(stops, index)
  for i = #stops, 1, -1 do if index >= stops[i].first then return i end end
end

-- the panel's bars, one a level but the first for all the lower ones. top is the highest level there is. a bar counts
-- the charts the other conditions leave
function browse.bars(all, filter, top, stars)
  local bars, low = {}, math.max(1, top - BARS + 1)
  for i = 1, BARS do
    local lo, hi = i == 1 and 1 or low + i - 1, low + i - 1
    bars[i] = {
      label = lo == hi and tostring(lo) or lo .. "-" .. hi, lo = lo, hi = hi, count = 0,
      on = not filter.lo or lo >= filter.lo and hi <= filter.hi,
    }
  end
  for _, c in ipairs(all) do
    if passes(c, filter, stars, true) then
      for _, b in ipairs(bars) do if c.level >= b.lo and c.level <= b.hi then b.count = b.count + 1 end end
    end
  end
  return bars
end

-- a tap on a bar: that level alone, another one stretches the range to it, one more starts again from it, and the only
-- one again lets every level through
function browse.press(filter, bar)
  local f = copy(filter)
  if not f.lo or f.wide then
    f.lo, f.hi, f.wide = bar.lo, bar.hi, nil
  elseif f.lo == bar.lo and f.hi == bar.hi then
    f.lo, f.hi = nil, nil
  else
    f.lo, f.hi, f.wide = math.min(f.lo, bar.lo), math.max(f.hi, bar.hi), true
  end
  return f
end

-- the row to have picked once the list changed: kept (what the player picked last), current (what's picked now), the
-- same song at another difficulty where songs are listed once, or the first of the stop closest to kept's
function browse.choose(rows, sort, kept, current)
  if #rows == 0 then return end
  local function find(test) for i, c in ipairs(rows) do if test(c) then return i end end end
  for _, want in ipairs({ kept or false, current or false }) do
    local i = want and find(function(c) return c.key == want.key end)
    if i then return i end
  end
  local want = kept or current
  if not want then return 1 end
  local i = sort ~= "level" and find(function(c) return c.id == want.id end)
  if i then return i end
  local from, near, far = place(want, sort), 1, math.huge
  for at, c in ipairs(rows) do
    local d = math.abs(place(c, sort) - from)
    if d < far then near, far = at, d end
  end
  return near
end

-- a label for each filter that's on
function browse.chips(filter)
  local chips = {}
  if filter.lo then
    local label = "Level " .. filter.lo .. (filter.hi ~= filter.lo and " to " .. filter.hi or "")
    chips[1] = { id = "level", label = label }
  end
  for _, d in ipairs(DIFFICULTIES) do
    if filter.difficulties[d] then chips[#chips + 1] = { id = d, label = d } end
  end
  for _, k in ipairs(CONDITIONS) do
    if filter[k[1]] then chips[#chips + 1] = { id = k[1], label = k[2] } end
  end
  return chips
end

function browse.without(filter, id)
  local f = copy(filter)
  if id == "level" then f.lo, f.hi, f.wide = nil, nil, nil
  elseif HARDER[id] then f.difficulties[id] = nil
  else f[id] = nil end
  return f
end

-- how many labels fit in room, when some don't a label "+N" as wide as more has to fit as well
function browse.fit(widths, room, more)
  local total = 0
  for _, w in ipairs(widths) do total = total + w end
  if total <= room then return #widths end
  local used = more
  for i, w in ipairs(widths) do
    used = used + w
    if used > room then return i - 1 end
  end
  return #widths
end

return browse
