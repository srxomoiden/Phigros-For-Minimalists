-- the main menu: a strip for each group of chapters, the open one showing them, and at the foot the game's own menu,
-- the backgrounds, the buttons of mods and the settings
local layout = require("logic.menu_layout")
local catalog = require("logic.catalog")
local px = require("logic.metrics").px
local stage, report = require("game.stage"), require("game.report")
local chapters = require("game.chapters")
local backdrop = require("game.backdrop")
local background = require("ui.background")
local scroll = require("ui.scroll")
local icons = require("ui.icons")
local ui = phigrospp.ui

local Menu = {}
Menu.__index = Menu

local OPENING = 0.25 -- seconds a strip takes to open
local PATIENCE = 6 -- seconds the game has to leave for a chapter
local LOOK = 0.5 -- between two looks at the buttons of mods
local DIM = { 1, 1, 1, 0.8 }

function Menu.open(app)
  local list = chapters.read()
  app.session.chapters = list
  local groups = catalog.group(list, require("data.chapters"))
  assert(#groups > 0, "the game has no chapters")
  local s = stage.open("menu", app, chapters.canvas())
  local self = setmetatable({ s = s, m = s.m, app = app, groups = groups, tabs = chapters.tabs() }, Menu)
  self.at = catalog.where(groups, app.mem.chapter) or 1
  s:box(s.root, { x = 0, y = 0, w = s.W, h = 1080 }, { 0.02, 0.03, 0.05, 1 })
  local lean = 1080 * s.m.slope
  self.back = s:picture(s.root, { x = 0, y = 0, w = s.W + lean, h = 1080 }, self:art(self.at, true), 0.72)
  self.strips = s:group("strips")
  self.sky = s:group("sky")
  self.front = s:group("front")
  self.over = s:group("over")
  self.dock = s:group("dock")
  self:drawStrips()
  self:drawSky()
  self:drawDock()
  s:block()
  return self
end

function Menu:alive() return self.s:alive() end

function Menu:close() self.s:close() end

function Menu:art(g, blur)
  local list = self.groups[g].chapters
  local pick = list[1]
  for _, c in ipairs(list) do if c.code == self.app.mem.chapter then pick = c end end
  return chapters.art(pick.code, blur)
end

-- strips -----------------------------------------------------------------------------------------------------------

function Menu:drawStrips()
  local s, m = self.s, self.m
  self.parts = {}
  for i, r in ipairs(layout.strips(m, #self.groups, self.at)) do
    local part = { picture = s:picture(self.strips, r, self:art(i), i == self.at and 0.62 or 0.35, 0.8) }
    part.labels = s:group("labels", self.front)
    part.name = s:words(part.labels, 0, 0, px(m, 19), self.groups[i].name, nil, "l", px(m, 82), true)
    part.count = s:words(part.labels, 0, 0, px(m, 16), tostring(#self.groups[i].chapters), DIM, "l", px(m, 60))
    self.parts[i] = part
  end
  self:place()
  self:settle()
end

-- puts the strips where they are, t of the way to the one opening
function Menu:place(from, t)
  local s, m = self.s, self.m
  for i, r in ipairs(layout.strips(m, #self.groups, self.at, from, t)) do
    local part = self.parts[i]
    s:fit(part.picture, r)
    local y = r.y + r.h - px(m, 50)
    local x = r.x + r.l + px(m, 9) - (y - r.y) * m.slope
    part.labels.gameObject:SetActive(i ~= self.at)
    part.name.transform.anchoredPosition = { x, 1080 - y }
    part.name.transform.sizeDelta = { px(m, 82), px(m, 28) }
    part.count.transform.anchoredPosition = { x - px(m, 22) * m.slope, 1080 - y - px(m, 22) }
    part.r = r
  end
end

-- what's there once a strip is open: its chapters, and the others to tap
function Menu:settle()
  local s, m = self.s, self.m
  s:clear(self.inside)
  self.inside = s:group("open", self.front)
  self.opening = nil
  for i, part in ipairs(self.parts) do
    local dark = i == self.at and 0.62 or 0.35
    part.picture.art.color = { 1 - dark, 1 - dark, 1 - dark, 1 }
    if i ~= self.at then s:zone(self.inside, part.r, function() self:turn(i) end) end
  end
  local r, group = self.parts[self.at].r, self.groups[self.at]
  local y = r.y + px(m, 42)
  s:words(self.inside, r.x + r.l + px(m, 30) - (y - r.y) * m.slope, y, px(m, 34), group.name, nil, "l", px(m, 420))
  local grid = layout.grid(m, r, #group.chapters)
  self.grid = scroll.open(s, self.inside, grid.view)
  self.grid:tall(grid.height)
  self.tiles = {}
  for i, c in ipairs(group.chapters) do self.tiles[i] = self:tile(c, grid.tiles[i]) end
  self.scrolled = nil
  self:slide()
end

-- the parts of what's in a scroller are placed from its own corner
local function down(x, y, w, h) return { x = x, y = 1080 + y, w = w, h = h } end

function Menu:tile(c, t)
  local s, m = self.s, self.m
  local g = s:group("tile", self.grid.rows)
  local last = c.code == self.app.mem.chapter
  s:picture(g, down(0, 0, t.w, t.h), chapters.art(c.code), c.locked and 0.7 or 0.15, 0.85)
  local function at(y) return px(m, 14) - y * m.slope end
  local y = t.h - px(m, 38)
  s:words(g, at(y), 1080 + y, px(m, 19), c.title, c.locked and DIM or nil, "l", t.w - px(m, 26), true)
  local many = c.count
  if c.code == "Starred" then
    many = 0
    for _ in pairs(self.app.mem.stars) do many = many + 1 end
  end
  local low = t.h - px(m, 16)
  if many then s:words(g, at(low), 1080 + low, px(m, 15), many .. (many == 1 and " song" or " songs"), DIM, "l", t.w - px(m, 26)) end
  if c.locked then s:icon(g, t.w - px(m, 24), 1080 + px(m, 20), px(m, 22), icons.lock) end
  if last then s:outline(g, down(0, 0, t.w, t.h), math.max(3, px(m, 2.5))) end
  s:zone(g, down(0, 0, t.w, t.h), function() self:enter(c) end)
  return { group = g, t = t }
end

function Menu:slide()
  local y = self.grid:y()
  if y == self.scrolled then return end
  self.scrolled = y
  for _, tile in ipairs(self.tiles) do
    tile.group.anchoredPosition = self.grid:at(tile.t.x, tile.t.y)
  end
end

function Menu:turn(i)
  if self.leaving or i == self.at then return end
  self.s:clear(self.inside)
  self.inside, self.grid = nil, nil
  self.opening = { from = self.at, start = now() }
  self.at = i
  self.back.loader.Code = self:art(i, true)
  self:place(self.opening.from, 0)
  -- the others can be tapped while it opens
  self.inside = self.s:group("open", self.front)
  for j, r in ipairs(layout.strips(self.m, #self.groups, i)) do
    if j ~= i then self.s:zone(self.inside, r, function() self:turn(j) end) end
  end
end

function Menu:enter(c)
  if self.leaving then return end
  local app = self.app
  local code = c.code == "Starred" and "AllSong" or c.code
  if c.locked then
    app.classic("This chapter is locked, the game's menu shows how to open it")
    pcall(chapters.turn, code)
    return
  end
  local session = app.session
  session.preset = nil
  if c.code == "Starred" then
    session.preset = { filter = { difficulties = {}, starred = true }, starred = true }
  elseif session.view and session.view.starred then
    session.view = nil
  end
  app.mem.chapter = c.code
  app.save()
  self:shut()
  if c.count ~= 0 then self.leaving = now() end -- an empty one shows a page over this screen instead
  self.going = code
  local ok, problem = pcall(chapters.open, code)
  if not ok then
    app.fault("opening " .. code, problem)
    self:stay()
  end
end

-- the game didn't go to the chapter: its own menu may
function Menu:stay()
  local code = self.going
  self.app.classic("This chapter opens from the game's own menu")
  self.app.session.slow = true -- unless it comes after all
  pcall(chapters.turn, code)
end

-- the foot ---------------------------------------------------------------------------------------------------------

function Menu:drawSky()
  self.s:clear(self.sky)
  self.sky = self.s:group("sky")
  self.sky:SetSiblingIndex(self.strips:GetSiblingIndex() + 1)
  local ok, got = pcall(backdrop.show, self.s, self.sky, self.app.sky())
  if not ok then
    self.app.fault("background", got)
    self.s:clear(self.sky)
  end
  self.shown, self.scene = self.app.sky(), ok and got or { update = function() end }
end

function Menu:drawDock()
  local s, m = self.s, self.m
  s:clear(self.dock)
  self.dock = s:group("dock")
  s:box(self.dock, { x = 0, y = 1080 - px(m, 80), w = s.W, h = px(m, 80) }, { 0.024, 0.031, 0.051, 0.5 })
  local d = layout.dock(m, #self.tabs > 0)
  local function button(r, text, icon, open, fn)
    local x, y = r.x + r.w / 2, r.y + r.h / 2
    if icon then
      s:icon(self.dock, x, y - px(m, 11), px(m, 25), icon)
      s:words(self.dock, x, y + px(m, 17), px(m, 15), text, nil, "c", r.w)
    else
      s:words(self.dock, x, y, px(m, 18), text, nil, "c", r.w)
    end
    if open then s:box(self.dock, { x = r.x, y = r.y + r.h - px(m, 3), w = r.w, h = px(m, 3) }, { 1, 1, 1, 1 }) end
    s:tap(s:box(self.dock, r, { 0, 0, 0, 0 }), fn)
  end
  button(d.full, "Full menu", nil, false, function() self.app.classic() end)
  button(d.background, "Background", nil, self.panel == "sky", function() self:toggle("sky") end)
  if d.mods then button(d.mods, "Mods", icons.grid, self.panel == "mods", function() self:toggle("mods") end) end
  button(d.settings, "Settings", icons.gear, false, function()
    if self.leaving then return end
    self:shut()
    self.app.try("settings", chapters.settings)
  end)
end

function Menu:shut()
  if not self.panel then return end
  self.panel, self.closing = nil, nil
  self.s:release()
  self.s:clear(self.over)
  self.over = self.s:group("over")
  self.s:mute(self.front, false)
  self:drawDock()
  self.s:block()
end

function Menu:toggle(what)
  if self.leaving then return end
  local open = self.panel ~= what
  self:shut()
  if not open then return end
  self.panel, self.page = what, 1
  self:drawPanel()
  self:drawDock()
end

function Menu:drawPanel()
  local s, m = self.s, self.m
  s:release()
  s:clear(self.over)
  self.over = s:group("over")
  local shade = s:group("shade", self.over)
  s:box(shade, { x = 0, y = 0, w = s.W, h = 1080 - px(m, 80) }, { 0, 0, 0, self.panel == "mods" and 0.55 or 0 })
  local holder = s:group("holder", self.over)
  if self.panel == "mods" then self:drawMods(holder) end
  -- the buttons laid are holes in both what's under and the shade
  s:shield(shade, function() self:shut() end)
  s:mute(self.front, true)
  s:block()
  if self.panel == "sky" then
    background.draw(s, holder, self.app.sky(), function(kind)
      self.app.sky(kind)
      self:drawSky()
      self:drawPanel()
      self:drawDock()
    end)
  end
end

-- as many cells as the panel has room for, the last one turning to the others when there are more
function Menu:drawMods(group)
  local s, m, tabs = self.s, self.m, self.tabs
  local most = #tabs
  while most > 1 and layout.panel(m, most).scroll do most = most - 1 end
  local cells = {}
  if #tabs <= most then
    for i, t in ipairs(tabs) do cells[i] = t end
  else
    local each = most - 1
    local pages = math.ceil(#tabs / each)
    self.page = (self.page - 1) % pages + 1
    for i = (self.page - 1) * each + 1, math.min(#tabs, self.page * each) do cells[#cells + 1] = tabs[i] end
    cells[#cells + 1] = { more = true, name = ("More %d/%d"):format(self.page, pages), sprite = "chevron-right" }
  end
  local p = layout.panel(m, #cells)
  s:bar(group, p, { 0.063, 0.075, 0.094, 0.98 })
  for i, t in ipairs(cells) do
    local c = p.cells[i]
    -- a cell's x is its top side's, from the panel's corner
    local r = { x = p.x + c.x, y = p.y + c.y, w = c.w, h = c.h }
    s:bar(group, r, { 1, 1, 1, 0.14 })
    local x, y = p.x + c.middle, r.y + r.h / 2
    if t.sprite then s:icon(group, x, t.name and y - px(m, 14) or y, px(m, t.name and 28 or 38), t.sprite) end
    if t.name then s:words(group, x, y + px(m, 20), px(m, 17), t.name, nil, "c", px(m, 110), true) end
    if t.more then
      s:zone(group, r, function()
        self.page = self.page + 1
        self:drawPanel()
        self:drawDock()
      end)
    else
      if not report.soft("a button of a mod", function() s:lay(t.real, r); return true end) then
        s:zone(group, r, function() self.app.classic("This button only works in the game's own menu") end)
      end
    end
  end
end

-- each frame -------------------------------------------------------------------------------------------------------

local function same(a, b)
  if #a ~= #b then return false end
  for i, t in ipairs(a) do if t.real ~= b[i].real or t.sprite ~= b[i].sprite then return false end end
  return true
end

function Menu:update()
  local s, t = self.s, now()
  self.scene.update()
  if self.shown ~= self.app.sky() then
    self:drawSky()
    if self.panel == "sky" then self:drawPanel(); self:drawDock() end
  end
  if self.opening then
    local f = ui.slide(self.opening.start, OPENING)
    self:place(self.opening.from, f)
    if f >= 1 then self:settle() end
  elseif self.grid then
    self:slide()
  end
  if self.leaving then
    if t - self.leaving > PATIENCE then self:stay() end
    return
  end
  if not self.looked or t - self.looked > LOOK then
    self.looked = t
    local tabs = chapters.tabs()
    if not same(tabs, self.tabs) then
      self.tabs = tabs
      if self.panel == "mods" then
        if #tabs == 0 then self:shut() else self:drawPanel() end
      end
      self:drawDock()
    end
  end
  if self.panel then
    s:keep()
    if self.panel == "mods" and not self.closing and s:used(touches()) then self.closing = t end
    -- the tap is the real button's first
    if self.closing and t - self.closing > 0.05 then self:shut() end
  end
end

-- a dialog of the game's is over the screen, or has gone
function Menu:cover(over)
  self:shut()
  self.s:show(not over)
end

-- Android's back: whether there was something to close
function Menu:leave()
  if not self.panel then return false end
  self:shut()
  return true
end

return Menu
