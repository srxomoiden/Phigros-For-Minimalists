-- the song list: a ruler on the left, the charts beside it, the one picked on the right with what plays it
local metrics = require("logic.metrics")
local charts = require("logic.charts")
local browse = require("logic.browse")
local memory = require("logic.memory")
local layout = require("logic.song_layout")
local stage = require("game.stage")
local songs = require("game.songs")
local chapters = require("game.chapters")
local backdrop = require("game.backdrop")
local filter = require("ui.filter")
local scroll = require("ui.scroll")
local icons = require("ui.icons")
local ui, px = phigrospp.ui, metrics.px

local Songs = {}
Songs.__index = Songs

local LEVELS = { "EZ", "HD", "IN", "AT" }
local TINT = { EZ = "#0a7d1d", HD = "#0067a3", IN = "#c51414", AT = "#4a4a4a" }
local PHI, FULL = "#f5f25b", "#8db8ff"
local SORTS = { "level", "name", "grade" }
local BLACK, DIM = { 0, 0, 0, 1 }, { 1, 1, 1, 0.75 }
local LOOK = 0.4 -- between two looks at the real buttons
local PATIENCE = 5 -- seconds the game has to start a chart
local GLIDE = 0.2

local function song(id, blur) -- the key of a song's picture
  local s = _G.song(id)
  local cover = s and s.cover or ""
  if blur == "small" then return CS.IdBuilder.BuildLowResImageId(id, cover) end
  if blur then return CS.IdBuilder.BuildBlurImageId(id, cover) end
  return CS.IdBuilder.BuildCoverImageId(id, cover)
end

local function ink(c) -- the colour of a grade
  if c.grade == "φ" then return ui.colour(PHI) end
  return c.record and c.record.fc and ui.colour(FULL) or { 1, 1, 1, 1 }
end

function Songs.open(app)
  local s = stage.open("songs", app, songs.canvas())
  local code = songs.code()
  local self = setmetatable({ s = s, m = s.m, app = app, code = code, mem = app.mem }, Songs)
  app.session.songs = true
  local view = memory.enter(app.session, code)
  local preset = app.session.preset
  app.session.preset = nil
  if preset then
    view = { code = code, filter = preset.filter or browse.empty(), query = preset.query, key = preset.key, starred = preset.starred }
    app.session.view = view
  end
  self.view = view
  self.home, self.title = chapters.about(code)
  if view.starred then self.title = "Starred" end
  self.here = songs.ids()
  self.all = charts.build(_G.songs(), app.records(), self.here, _G.song)
  assert(#self.all > 0, "the list has no chart")
  self.top, self.by = 1, {}
  for _, c in ipairs(self.all) do
    self.top = math.max(self.top, c.level)
    self.by[c.key] = c
  end
  self.switches, self.sides = songs.switches(), songs.sides()

  s:box(s.root, { x = 0, y = 0, w = s.W, h = 1080 }, { 0.02, 0.03, 0.05, 1 })
  local lean = 1080 * s.m.slope
  self.back = s:picture(s.root, { x = 0, y = 0, w = s.W + lean, h = 1080 }, nil, 0.68)
  self.sky = s:group("sky")
  self:arrange()
  self.art = s:picture(s.root, { x = self.r.sheet.x, y = 0, w = self.r.sheet.w, h = 1080 }, nil, 0.2, 0.95)
  for _, name in ipairs({ "left", "about", "buttons", "head", "over" }) do self[name] = s:group(name) end
  self:drawSky()
  self:drawList()
  self:apply({}, true)
  return self
end

function Songs:alive() return self.s:alive() end

function Songs:close()
  songs.sleep(false)
  self.s:close()
end

-- draws a group anew
function Songs:fresh(name)
  local at = self[name]:GetSiblingIndex()
  self.s:clear(self[name])
  self[name] = self.s:group(name)
  self[name]:SetSiblingIndex(at)
  return self[name]
end

function Songs:arrange()
  local s, m = self.s, self.m
  local wide = {}
  for i, one in ipairs(self.switches) do wide[i] = s:width(one.label, px(m, 18), true) end
  self.wide, self.homeWide = wide, s:width(self.home, px(m, 18))
  self.many = {}
  self.r = self:rects(4)
end

-- the layout for a song with so many difficulties
function Songs:rects(levels)
  local r = self.many[levels]
  if not r then
    r = layout.of(self.m, { switches = self.wide, sides = #self.sides, levels = levels, home = self.homeWide })
    self.many[levels] = r
  end
  return r
end

function Songs:drawSky()
  local g = self:fresh("sky")
  local ok, got = pcall(backdrop.show, self.s, g, self.app.sky())
  if not ok then
    self.app.fault("background", got)
    self:fresh("sky")
  end
  self.shown, self.scene = self.app.sky(), ok and got or { update = function() end }
end

-- what's listed ----------------------------------------------------------------------------------------------------

-- every chart of the game, for the search
function Songs:every()
  self.whole = self.whole or charts.build(_G.songs(), self.app.records())
  return self.whole
end

-- the only way what's shown changes: change has the new sort, filter or query (false for none)
function Songs:apply(change, first)
  local view, mem, was = self.view, self.mem, not first and self.list:y()
  if change.filter then view.filter = change.filter end
  if change.query ~= nil then view.query = change.query or nil end
  if change.sort then mem.sort = change.sort end
  if view.query then
    self.rows = browse.search(self:every(), view.query, mem.difficulty)
    self.stops = {}
  else
    self.rows = browse.list(self.all, view.filter, mem.sort, mem.difficulty, mem.stars)
    self.stops = browse.stops(self.rows, mem.sort)
  end
  local last = self.stops[#self.stops]
  local row, high = self.r.row, self.r.list.h
  -- the last stop can come to the top too
  self.list:tall(#self.rows * row + (last and math.max(0, high - last.count * row) or px(self.m, 20)))
  self.kept = self.by[view.key]
  local current = self.by[songs.current()]
  local i = browse.choose(self.rows, mem.sort, self.kept, current)
  local c = i and self.rows[i]
  if c and self.by[c.key] then self:pick(c, false) else self.chart = current or self.chart or self.all[1] end
  if first and view.y then
    self.list:to(view.y)
  elseif change.stay then
    self.list:to(was)
  elseif i then
    self.list:to((i - 1 - (self.m.tablet and 5 or 2)) * row)
  end
  self.filled = nil
  self:drawLeft()
  self:drawHead()
  self:drawAbout()
  self:drawOver()
  self:slide()
end

-- has the game pick a chart. byHand is whether the player did, who then finds it again whatever is filtered
function Songs:pick(c, byHand)
  if not songs.pick(c.key) then error("the game's list hasn't got " .. c.key) end
  self.chart = self.by[c.key]
  if byHand then
    self.view.key, self.kept = c.key, self.chart
    if self.mem.difficulty ~= c.difficulty then
      self.mem.difficulty = c.difficulty
      self.app.save()
    end
  end
  self.picked, self.unsure = now(), 3
end

-- phigrospp.selected() knows the list of the frame it's first asked in, and picking may sort it: a pick is only sure
-- on a later frame, and done again until then
function Songs:sure()
  if songs.current() == self.chart.key then
    self.unsure = nil
    return true
  end
  self.unsure = self.unsure - 1
  if self.unsure > 0 then songs.pick(self.chart.key) else self.unsure = nil end
  return false
end

function Songs:tapped(c)
  if self.leaving or self.playing then return end
  if not self.by[c.key] then -- a song of another chapter: all of them have it
    self.app.session.preset = { key = c.key, query = self.view.query, filter = browse.empty() }
    self.leaving = now()
    return songs.all()
  end
  local other = self.chart.difficulty ~= c.difficulty
  self:pick(c, true)
  -- where each song is listed once, it is at the difficulty picked
  if other and (self.view.query or self.mem.sort ~= "level") then return self:apply({ stay = true }) end
  self.filled = nil
  self:drawAbout()
  self:slide()
end

-- scrolls to a chart if it's listed
function Songs:show(c)
  for i, row in ipairs(self.rows) do
    if row.key == c.key then self.list:to((i - 1 - (self.m.tablet and 5 or 2)) * self.r.row) end
  end
  self:slide()
end

-- the list ---------------------------------------------------------------------------------------------------------

local function down(x, y, w, h) return { x = x, y = 1080 + y, w = w, h = h } end

function Songs:drawList()
  local s, m, r = self.s, self.m, self.r
  self.list = scroll.open(s, self.left, r.list)
  self.slots = {}
  local w, h, cover = r.list.w, r.row - px(m, 4), px(m, 72)
  local function x(at, y) return at - y * m.slope end
  for i = 1, math.ceil(r.list.h / r.row) + 1 do
    local g = s:group("row", self.list.rows)
    local slot = { group = g }
    slot.lit = s:bar(g, down(0, 0, w, h), { 1, 1, 1, 1 })
    slot.cover = s:picture(g, down(0, 0, cover, h), nil, 0)
    local right = w - px(m, 136)
    local room = right - cover - px(m, 28)
    slot.name = s:words(g, x(cover + px(m, 20), h * 0.37), 1080 + h * 0.37, px(m, 20), "", nil, "l", room, true)
    slot.sub = s:words(g, x(cover + px(m, 20), h * 0.75), 1080 + h * 0.75, px(m, 15), "", nil, "l", room)
    slot.level = s:words(g, x(w - px(m, 62), h / 2), 1080 + h / 2, px(m, 17), "", nil, "r", px(m, 74))
    slot.grade = s:words(g, x(w - px(m, 32), h / 2), 1080 + h / 2, px(m, 22), "", nil, "c", px(m, 54), true)
    s:zone(g, down(0, 0, w, h), function()
      local c = self.rows[slot.index]
      if c then self:tapped(c) end
    end)
    self.slots[i] = slot
  end
end

function Songs:fill(slot, i)
  local c = self.rows[i]
  slot.index = i
  slot.group.gameObject:SetActive(c ~= nil)
  if not c then return end
  local on = self.chart and c.key == self.chart.key
  local colour = on and BLACK or { 1, 1, 1, 1 }
  slot.lit.enabled = on
  local art = song(c.id, "small")
  if slot.code ~= art then
    slot.code = art
    slot.cover.loader.Code = art
  end
  local below = c.composer
  if self.view.filter.raises and not self.view.query then
    below = ("Needs %.2f%%"):format(math.ceil(c.need * 100 - 1e-6) / 100) .. (c.record and (", now %.2f%%"):format(c.record.accuracy) or "")
  elseif not self.by[c.key] then
    below = below .. (below ~= "" and "  " or "") .. "In All songs"
  end
  local s, m = self.s, self.m
  if slot.key ~= c.key .. below then -- measuring takes a while
    slot.key = c.key .. below
    s:say(slot.name, c.name, px(m, 20))
    s:say(slot.sub, below, px(m, 15))
    s:say(slot.level, ("%s %.1f"):format(c.difficulty, c.constant), px(m, 17))
    s:say(slot.grade, c.grade or "New", px(m, c.grade and 22 or 16))
  end
  slot.name.color, slot.sub.color = colour, on and BLACK or DIM
  slot.level.color, slot.grade.color = colour, on and BLACK or ink(c)
end

-- the rows that show are moved and filled as the list scrolls
function Songs:slide()
  local y, row = self.list:y(), self.r.row
  if self.filled and y == self.scrolled then return end
  local first = math.max(0, math.floor(y / row))
  for k = 0, #self.slots - 1 do
    -- a row keeps its slot while it shows
    local i = first + (k - first) % #self.slots + 1
    local slot = self.slots[k + 1]
    if not self.filled or slot.index ~= i then self:fill(slot, i) end
    slot.group.anchoredPosition = self.list:at(0, (i - 1) * row)
  end
  self.scrolled, self.filled, self.view.y = y, true, y
  local stop = browse.at(self.stops, math.floor(y / row + 0.5) + 1)
  if stop ~= self.stop then
    self.stop = stop
    self:drawRuler()
  end
end

-- the ruler, and what's over the list ------------------------------------------------------------------------------

function Songs:drawLeft()
  local s, m, r = self.s, self.m, self.r
  s:clear(self.bar)
  self.bar = s:group("bar", self.left)
  self.stop = browse.at(self.stops, math.floor(self.list:y() / self.r.row + 0.5) + 1)
  self:drawRuler()
  local g, f = self.bar, self.view.filter
  if self.view.query then
    local text = ("%d %s for “%s”"):format(#self.rows, #self.rows == 1 and "song" or "songs", self.view.query)
    local wide = s:width(text, px(m, 18), true)
    local all = { x = r.mode.x, y = r.mode.y, w = math.min(wide + px(m, 50), r.chips.x + r.chips.w - r.mode.x), h = r.mode.h }
    local x, y = all.x - all.h / 2 * m.slope, all.y + all.h / 2
    s:words(g, x, y, px(m, 18), text, nil, "l", all.w - px(m, 40), true)
    s:icon(g, x + math.min(wide, all.w - px(m, 40)) + px(m, 20), y, px(m, 18), icons.x)
    s:zone(g, all, function() self:apply({ query = false }) end)
  else
    local x, y = r.mode.x - r.mode.h / 2 * m.slope, r.mode.y + r.mode.h / 2
    s:icon(g, x + px(m, 11), y, px(m, 20), icons.sort)
    s:words(g, x + px(m, 28), y, px(m, 18), "By " .. self.mem.sort, nil, "l", r.mode.w - px(m, 28), true)
    s:zone(g, r.mode, function()
      local at = 1
      for i, k in ipairs(SORTS) do if k == self.mem.sort then at = i end end
      self:apply({ sort = SORTS[at % #SORTS + 1] })
      self.app.save()
    end)
    x = r.filter.x - r.filter.h / 2 * m.slope
    s:icon(g, x + px(m, 11), y, px(m, 20), icons.filter)
    s:words(g, x + px(m, 28), y, px(m, 18), "Filter", nil, "l", px(m, 64), true)
    if self.panel then s:box(g, { x = x, y = y + px(m, 15), w = px(m, 80), h = px(m, 3) }, { 1, 1, 1, 1 }) end
    s:zone(g, r.filter, function() self:toggle() end)
    self:drawChips(g, f)
  end
  if #self.rows == 0 then
    local at = r.list.x - px(m, 90) * m.slope + px(m, 20)
    local text = self.view.query and "No song or artist has that in its name." or "Nothing matches these filters."
    s:words(g, at, r.list.y + px(m, 90), px(m, 20), text, nil, "l", r.list.w - px(m, 40))
    if not self.view.query then
      local clear = { x = at + px(m, 30) * m.slope, y = r.list.y + px(m, 120), w = px(m, 130), h = px(m, 60) }
      s:key(g, clear, px(m, 18), "Clear all", false, function() self:apply({ filter = browse.empty() }) end)
    end
  end
end

-- the filters that are on, each taken off by a tap, or three to put on when there's none
function Songs:drawChips(g, f)
  local s, m, r = self.s, self.m, self.r
  local list, wide = {}, {}
  local on = browse.chips(f)
  if #on > 0 then
    for i, c in ipairs(on) do
      list[i] = { label = c.label, on = true, tap = function() self:apply({ filter = browse.without(f, c.id) }) end }
    end
  else
    for i = 1, 3 do
      local k = browse.CONDITIONS[i]
      list[i] = { label = k[2], tap = function()
        local new = browse.without(f, "")
        new[k[1]] = true
        self:apply({ filter = new })
      end }
    end
  end
  for i, c in ipairs(list) do wide[i] = s:width(c.label, px(m, 18)) + px(m, c.on and 44 or 24) end
  local many = browse.fit(wide, r.chips.w - r.chips.h * m.slope / 2, px(m, 48))
  local x, y = r.chips.x, r.chips.y + r.chips.h / 2
  local shift = r.chips.h / 2 * m.slope
  for i = 1, many do
    local c = list[i]
    s:words(g, x - shift, y, px(m, 18), c.label, not c.on and DIM or nil, "l", wide[i])
    if c.on then s:icon(g, x - shift + wide[i] - px(m, 30), y, px(m, 17), icons.x) end
    s:zone(g, { x = x, y = r.chips.y, w = wide[i], h = r.chips.h }, c.tap)
    x = x + wide[i]
  end
  if many < #list and #on > 0 then
    s:words(g, x - shift, y, px(m, 18), "+" .. #list - many, nil, "l", px(m, 44), true)
    s:zone(g, { x = x, y = r.chips.y, w = px(m, 48), h = r.chips.h }, function() self:toggle() end)
  end
end

function Songs:drawRuler()
  local s, m, r = self.s, self.m, self.r
  s:clear(self.ruler)
  self.ruler = s:group("ruler", self.left)
  local stops, at = self.stops, self.stop
  if #stops == 0 or not at then return end
  local small, big = px(m, 60), px(m, m.tablet and 112 or 96)
  local room = 1 + math.max(1, math.floor((r.ruler.h - big) / small))
  local from = math.max(1, math.min(at - (m.tablet and 8 or 1), #stops - room + 1))
  local most = 1
  for _, stop in ipairs(stops) do most = math.max(most, stop.count) end
  local y = 0
  for i = from, math.min(#stops, from + room - 1) do
    local stop, now_ = stops[i], i == at
    local h = now_ and big or small
    local rect = { x = r.ruler.x - y * m.slope, y = r.ruler.y + y, w = r.ruler.w, h = h }
    local far = math.abs(i - at)
    local size = now_ and (#stop.label > 2 and 42 or 64) or m.tablet and 32 or far == 1 and 34 or far == 2 and 28 or 24
    local middle = h / 2 - (now_ and px(m, 10) or 0)
    local x = rect.x - middle * m.slope
    s:words(self.ruler, x, rect.y + middle, px(m, size), stop.label, not now_ and DIM or nil, "l", px(m, 84), now_)
    if now_ then
      local low = h - px(m, 13)
      s:words(self.ruler, rect.x - low * m.slope, rect.y + low, px(m, 15), stop.count .. (stop.count == 1 and " chart" or " charts"), nil, "l", px(m, 90))
    end
    local tick = px(m, 6 + 38 * stop.count / most)
    s:bar(self.ruler, { x = x + r.ruler.w - tick, y = rect.y + middle - px(m, 2), w = tick, h = px(m, 4) }, { 1, 1, 1, now_ and 1 or 0.55 })
    s:zone(self.ruler, rect, function()
      self.glide = { from = self.list:y(), to = (stop.first - 1) * r.row, start = now() }
    end)
    y = y + h
  end
end

-- the top ----------------------------------------------------------------------------------------------------------

function Songs:drawHead()
  local s, m, r = self.s, self.m, self.r
  local g = self:fresh("head")
  local function side(rect) return rect.x - rect.h / 2 * m.slope, rect.y + rect.h / 2 end
  local x, y = side(r.back)
  s:icon(g, x + px(m, 11), y, px(m, 22), icons.back)
  s:words(g, x + px(m, 28), y, px(m, 18), self.home, nil, "l", r.back.w)
  s:zone(g, r.back, function() self:back_() end, "back")
  x, y = side(r.title)
  local many = self.view.query and "" or ("%d %s"):format(#self.rows, self.mem.sort == "level" and "charts" or "songs")
  local manyWide = s:width(many, px(m, 18)) + px(m, 20)
  local wide = math.max(px(m, 60), math.min(s:width(self.title, px(m, 30), true), r.title.w - manyWide))
  s:words(g, x, y, px(m, 30), self.title, nil, "l", wide + px(m, 4), true)
  if wide + manyWide <= r.title.w then s:words(g, x + wide + px(m, 20), y, px(m, 18), many, nil, "l", manyWide) end
  if self.panel and not m.tablet then return end -- the panel is there
  local function word(rect, icon, text, fn)
    x, y = side(rect)
    s:icon(g, x + px(m, 22), y, px(m, 22), icon)
    if text then s:words(g, x + px(m, 40), y, px(m, 18), text, nil, "l", rect.w - px(m, 34)) end
    s:zone(g, rect, fn)
  end
  word(r.search, icons.search, not r.short and "Search" or nil, function() self:search() end)
  word(r.random, icons.random, not r.short and "Random" or nil, function() self:random() end)
  x, y = side(r.rks)
  s:words(g, x + r.rks.w, y, px(m, 18), ("RKS %.3f"):format(rks()), nil, "r", r.rks.w)
  word(r.settings, icons.gear, m.tablet and "Settings" or nil, function()
    if self.leaving then return end
    self.leaving = now()
    songs.sleep(false)
    self.app.try("settings", songs.settings)
  end)
end

function Songs:back_()
  if self.leaving then return end
  self.leaving = now()
  songs.sleep(false)
  self.app.try("back", songs.back)
end

function Songs:search()
  if self.leaving then return end
  local text = ui.ask("Song or artist", self.view.query or "")
  if not text or not self:alive() then return end
  text = text:match("^%s*(.-)%s*$")
  self:apply({ query = text ~= "" and text or false })
end

function Songs:random()
  local own = {}
  for _, c in ipairs(self.rows) do if self.by[c.key] and (#self.rows == 1 or c.key ~= self.chart.key) then own[#own + 1] = c end end
  if #own == 0 then return end
  local c = own[math.random(#own)]
  self:tapped(c)
  self:show(c)
end

-- the chart picked -------------------------------------------------------------------------------------------------

function Songs:drawAbout()
  local s, m, c = self.s, self.m, self.chart
  local full, blurred = song(c.id), song(c.id, true)
  if self.art.code ~= full then
    self.art.code, self.art.loader.Code, self.back.loader.Code = full, full, blurred
  end
  local own = {}
  for _, d in ipairs(LEVELS) do own[#own + 1] = self.by[c.id .. "/" .. d] end
  local r = self:rects(#own)
  local g = self:fresh("about")
  self.none = #self.rows == 0
  self.lock = songs.locked(c.key)
  local function side(rect) return rect.x - rect.h / 2 * m.slope, rect.y + rect.h / 2 end

  s:words(g, r.name.x - r.name.h * 0.32 * m.slope, r.name.y + r.name.h * 0.32, px(m, m.tablet and 46 or 34), c.name, nil, "l", r.name.w - px(m, 16))
  s:words(g, r.name.x - r.name.h * 0.8 * m.slope, r.name.y + r.name.h * 0.8, px(m, 17), c.composer, nil, "l", r.name.w - px(m, 16))
  local x, y = side(r.score)
  if c.record then
    local score = ("%07d"):format(c.record.score)
    local wide = s:width(score, px(m, 30))
    s:words(g, x, y, px(m, 30), score, nil, "l", wide + px(m, 4))
    s:words(g, x + wide + px(m, 14), y, px(m, 30), c.grade, ink(c), "l", px(m, 50), true)
    s:words(g, x + wide + px(m, 68), y, px(m, 18), ("%.2f%%"):format(c.record.accuracy), nil, "l", px(m, 90))
  else
    s:words(g, x, y, px(m, 24), "Not played", nil, "l", px(m, 200))
  end
  for i, one in ipairs(own) do
    local rect, on = r.levels[i], one.key == c.key
    s:bar(g, rect, on and ui.colour(TINT[one.difficulty]) or { 1, 1, 1, 0.14 })
    if on then
      local thick = px(m, 4)
      s:bar(g, { x = rect.x - (rect.h - thick) * m.slope, y = rect.y + rect.h - thick, w = rect.w, h = thick }, { 1, 1, 1, 1 })
    end
    local mx, my = s:middle(rect)
    s:words(g, mx + px(m, 2), my, px(m, 25), tostring(one.level), nil, "r", px(m, 36), true)
    s:words(g, mx + px(m, 8), my, px(m, 15), one.difficulty, nil, "l", px(m, 30))
    s:zone(g, rect, function()
      self:tapped(one)
      if not self.view.query and self.mem.sort == "level" then self:show(one) end
    end)
  end

  local dim = self.none or self.lock
  s:bar(g, r.play, dim and { 0.45, 0.45, 0.47, 1 } or { 1, 1, 1, 1 })
  local px_, py = r.play.x + (s.W - r.play.x) / 2 - r.play.h * m.slope / 4, r.play.y + r.play.h / 2
  if self.lock then s:icon(g, px_, py, px(m, 36), icons.lock, BLACK)
  else s:words(g, px_, py, px(m, 32), "Play", BLACK, "c", px(m, 130), true) end
  s:zone(g, r.play, function() self:play() end)
  self:drawButtons()
end

function Songs:play()
  if self.leaving or self.none then return end
  if self.lock then return toast("This chart is locked, the game's own list shows how to open it") end
  self.view.key, self.playing, self.unsure = self.chart.key, true, 3
end

-- starts the chart once it's sure to be the one shown
function Songs:start()
  if self:sure() then
    self.app.start()
  elseif not self.unsure then
    self.playing = nil
    toast("The game's list has another chart picked, pick this one again")
  end
end

-- the real buttons: ours are drawn where they are, and a tap goes through to them
function Songs:drawButtons()
  local s, m, r = self.s, self.m, self:rects(4)
  local g = self:fresh("buttons")
  s:release()
  self.star = songs.star()
  local covered = self.panel and not m.tablet
  for i, one in ipairs(self.switches) do
    local x, y = s:middle(r.switches[i])
    local wide = self.wide[i]
    if m.tablet then
      s:bar(g, r.switches[i], one.on and { 1, 1, 1, 1 } or { 1, 1, 1, 0.1 })
      s:label(g, r.switches[i], px(m, 18), one.label, one.on and BLACK or nil, one.on)
    else
      s:words(g, x, y, px(m, 18), one.label, nil, "c", math.max(px(m, 20), r.switches[i].w - px(m, 6)), one.on)
      if one.on then s:box(g, { x = x - wide / 2, y = y + px(m, 15), w = wide, h = px(m, 3) }, { 1, 1, 1, 1 }) end
    end
    if not covered then s:lay(one.real, r.switches[i]) end
  end
  for i, one in ipairs(self.sides) do
    local x, y = s:middle(r.sides[i])
    if m.tablet then s:bar(g, r.sides[i], { 1, 1, 1, 0.14 }) end
    s:icon(g, x, one.name and y - px(m, 11) or y, px(m, 28), one.sprite)
    if one.name then s:words(g, x, y + px(m, 18), px(m, 15), one.name, nil, "c", math.max(px(m, 40), r.sides[i].w - px(m, 4))) end
    if not covered then s:lay(one.real, r.sides[i]) end
  end
  if self.star then
    local x, y = s:middle(r.star)
    self.starred = s:icon(g, x, y, px(m, 30), icons.star, self.star.on and ui.colour(PHI) or { 1, 1, 1, 0.8 })
    if self.star.on then s:icon(g, x, y, px(m, 16), icons.star, ui.colour(PHI)) end
    if not covered then s:lay(self.star.real, r.star) end
  end
  s:block()
end

-- the filter panel -------------------------------------------------------------------------------------------------

function Songs:toggle()
  self.panel = not self.panel or nil
  self:drawLeft()
  self:slide()
  self:drawHead()
  self:drawOver()
  self:drawButtons()
end

function Songs:drawOver()
  local g = self:fresh("over")
  if not self.panel then return end
  filter.draw(self.s, g, self.r, {
    all = self.all, filter = self.view.filter, top = self.top, stars = self.mem.stars, count = #self.rows,
    change = function(f) self:apply({ filter = f, query = false }) end, close = function() self:toggle() end,
  })
  if self.m.tablet then self.head:SetAsLastSibling() end
end

-- each frame -------------------------------------------------------------------------------------------------------

local function same(a, b, all)
  if #a ~= #b then return false end
  for i, one in ipairs(a) do
    if one.real ~= b[i].real or one.label ~= b[i].label or one.sprite ~= b[i].sprite or all and one.on ~= b[i].on then return false end
  end
  return true
end

function Songs:look()
  local switches, sides, star = songs.switches(), songs.sides(), songs.star()
  local id = self.chart.id
  -- the real star follows the song a moment after it's picked
  if star and now() - (self.picked or 0) > 0.2 and (self.mem.stars[id] or false) ~= star.on then
    self.mem.stars[id] = star.on or nil
    self.app.save()
  end
  local moved = not same(switches, self.switches) or not same(sides, self.sides)
  local changed = moved or not same(switches, self.switches, true) or (star and star.on) ~= (self.star and self.star.on)
    or (star == nil) ~= (self.star == nil)
  self.switches, self.sides = switches, sides
  local picked = self.by[songs.current()]
  if picked and picked ~= self.chart and not self.unsure then -- something else than this screen picked it
    self.chart, self.filled = picked, nil
    self:drawAbout()
    self:slide()
  end
  if moved then
    self:arrange()
    self:drawAbout()
  elseif changed then
    self:drawButtons()
  end
end

function Songs:update()
  local t = now()
  if self.leaving then
    if t - self.leaving > PATIENCE then self.leaving = nil end -- the game stayed
    return
  end
  if self.playing then return self:start() end
  -- the game's loading screen waits for the list to run: it does until a touch gets to this screen, then it would
  -- scroll with it
  local dragged = self.sat and self.sat ~= self.list:y() and #touches() > 0
  if not self.asleep and (self.s.touched or dragged) then
    self.asleep, self.unsure = true, self.unsure or 3
  end
  if self.asleep then songs.sleep(true) end
  if self.unsure then self:sure() end
  self.scene.update()
  if self.shown ~= self.app.sky() then self:drawSky() end
  if self.glide then
    local f = ui.slide(self.glide.start, GLIDE)
    if #touches() > 0 and f > 0.5 then f = 1 end
    self.list:to(self.glide.from + (self.glide.to - self.glide.from) * f)
    if f >= 1 then self.glide = nil end
  end
  self:slide()
  self.sat = self.list:y()
  self.s:keep()
  if not self.looked or t - self.looked > LOOK or self.s:used(touches()) then
    self.looked = t
    self:look()
  end
end

-- a page or a dialog of the game's is over the screen, or has gone
function Songs:cover(over)
  self.s:release()
  self.s:show(not over)
  if over then return end
  self:look()
  self:drawButtons()
end

function Songs:leave()
  if self.panel then
    self:toggle()
  elseif self.view.query then
    self:apply({ query = false })
  else
    self:back_()
  end
  return true
end

return Songs
