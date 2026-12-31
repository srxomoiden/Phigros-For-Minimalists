-- a screen of the mod over one of the game's: an overlay canvas 1080 high that takes every tap, but where it has a hole
-- with a real button of the game or of another mod under it. rects are the layouts': from the top left, x of the top side
local UE = CS.UnityEngine
local ui = phigrospp.ui
local layout = require("logic.song_layout")
local stage = {}

local ORDER = -10 -- under Phigros++'s toasts (0), pages of mods (32000) and dialogs
local OVER = 5000 -- of a real button under a hole, over anything else of its screen
local COVER = 2048 / 1080 -- the shape of the game's pictures

local Stage = {}
Stage.__index = Stage

local open -- the one there is
local gradient

-- white from clear in its top third to solid in its lowest
local function fade()
  gradient = gradient or phigrospp.sprite(32, function(_, y) return y / 21 end) -- what's drawn is 0.5 less this
  return gradient
end

-- app gives size() for the metrics and guard for what a tap runs. like is something of the game's screen under it
function stage.open(name, app, like)
  if open then open:close() end
  local under = like and like:GetComponentInParent(UE.Canvas, true).rootCanvas
  -- an overlay is over any canvas of a camera, but not over the overlays with a higher order
  local root, width = ui.screen("minimalists-" .. name, under and under.renderMode == 0 and under.sortingOrder + 1 or ORDER)
  local s = setmetatable({ root = root, W = width, m = app.size(), app = app, laid = {}, font = ui.menuFont(), name = name,
    on = true }, Stage)
  s.base = s:group("taps")
  open = s
  return s
end

function stage.current() return open end

-- where a real button is from its parent when it isn't laid
function stage.x(t)
  for _, l in ipairs(open and open.laid or {}) do if l.t == t then return l.was.at[1] end end
  return t.anchoredPosition.x
end

function Stage:alive() return open == self and il2cpp.alive(self.root) end

-- shapes ------------------------------------------------------------------------------------------------------------

-- holds others, at the same place as the screen
function Stage:group(name, parent)
  return ui.group(parent or self.root, "minimalists-" .. (name or "group"))
end

function Stage:clear(group)
  if il2cpp.alive(group) then
    group.gameObject:SetActive(false) -- it's only gone at the end of the frame
    UE.Object.Destroy(group.gameObject)
  end
end

-- whether what's in a group takes taps. a hole for a real button isn't one in what's under the shield
function Stage:mute(group, on)
  local g = group:GetComponent(UE.CanvasGroup) or group.gameObject:AddComponent(UE.CanvasGroup)
  g.blocksRaycasts = not on
end

-- a leaning shape
function Stage:bar(parent, r, colour)
  return ui.bar(parent, "minimalists-bar", { r.x, 1080 - r.y }, { r.w, r.h }, colour)
end

-- an upright one
function Stage:box(parent, r, colour)
  return ui.rect(parent, "minimalists-box", { r.x, 1080 - r.y }, { r.w, r.h }, colour, { 0, 1 })
end

-- a picture of the game cut to a leaning shape, by its key. dark is how much is taken from its light, foot from its
-- lower part. { shape =, art =, loader = }
function Stage:picture(parent, r, code, dark, foot)
  local shape = self:bar(parent, r, { 0.05, 0.06, 0.09, 1 })
  shape.gameObject:AddComponent(UE.UI.Mask)
  local p = { shape = shape }
  local function inside(name) return ui.rect(shape.transform, name, { 0, 0 }, { 1, 1 }, { 1, 1, 1, 1 }, { 0.5, 0.5 }) end
  p.art = inside("minimalists-art")
  p.art.color = { 1 - dark, 1 - dark, 1 - dark, 1 }
  p.loader = p.art.gameObject:AddComponent(CS.AddressableImageLoader)
  p.loader.disappearBeforeLoaded = true
  if foot then
    p.foot = inside("minimalists-foot")
    p.foot.sprite, p.foot.color = fade(), { 0, 0, 0, foot }
  end
  self:fit(p, r)
  if code then p.loader.Code = code end
  return p
end

-- moves a picture to another rect
function Stage:fit(p, r)
  local lean = r.h * self.m.slope
  local wide = math.max(r.w + lean, r.h * COVER)
  p.shape.transform.anchoredPosition, p.shape.transform.sizeDelta = { r.x, 1080 - r.y }, { r.w, r.h }
  p.art.transform.anchoredPosition, p.art.transform.sizeDelta = { (r.w - lean) / 2, r.h / 2 }, { wide, wide / COVER }
  if p.foot then
    p.foot.transform.anchoredPosition, p.foot.transform.sizeDelta = { (r.w - lean) / 2, r.h / 2 }, { r.w + lean, r.h }
  end
end

local ALIGN = { l = { 3, 0 }, c = { 4, 0.5 }, r = { 5, 1 } }

-- gives a Text its words: they get smaller to stay in room, down to 0.68 of size, then lose their end
local function say(t, text, size, room)
  t.fontSize, t.text = math.floor(size), text
  if not room or text == "" then return end
  local wide = t.preferredWidth
  if wide <= room then return end
  t.fontSize = math.floor(size * math.max(0.68, room / wide))
  while t.preferredWidth > room do
    local many = utf8.len(text)
    if not many or many < 2 then return end
    -- about what fits, at least one less
    many = math.max(1, math.min(many - 1, math.floor(many * room / t.preferredWidth)))
    text = text:sub(1, utf8.offset(text, many + 1) - 1):gsub("%s+$", "")
    t.text = text .. "…"
  end
end

-- a line of words from, around or up to x, its middle at y, in room if there's any
function Stage:words(parent, x, y, size, text, colour, align, room, bold)
  local a = ALIGN[align or "l"]
  local t = ui.text(parent, "minimalists-words", self.font, { x, 1080 - y }, { room or 10, size * 1.5 }, size, a[1], { a[2], 0.5 })
  t.supportRichText = false
  if bold then t.fontStyle = 1 end
  t.color = colour or { 1, 1, 1, 1 }
  say(t, text, size, room)
  return t
end

-- other words for one made by words()
function Stage:say(t, text, size) say(t, text, size, t.transform.sizeDelta.x) end

-- the middle of a leaning rect
function Stage:middle(r) return r.x + r.w / 2 - r.h * self.m.slope / 2, r.y + r.h / 2 end

-- an icon around a point: a name or an svg of ui.icon's, or a Sprite
function Stage:icon(parent, x, y, size, icon, colour)
  local image = ui.rect(parent, "minimalists-icon", { x, 1080 - y }, { size, size }, colour or { 1, 1, 1, 1 }, { 0.5, 0.5 })
  image.sprite = type(icon) == "string" and ui.icon(icon) or icon
  return image
end

-- a white line around a leaning rect
function Stage:outline(parent, r, thick)
  local g, t = self:group("outline", parent), self.m.slope
  self:bar(g, { x = r.x, y = r.y, w = r.w, h = thick }, { 1, 1, 1, 1 })
  self:bar(g, { x = r.x - (r.h - thick) * t, y = r.y + r.h - thick, w = r.w, h = thick }, { 1, 1, 1, 1 })
  self:bar(g, { x = r.x, y = r.y, w = thick, h = r.h }, { 1, 1, 1, 1 })
  self:bar(g, { x = r.x + r.w - thick, y = r.y, w = thick, h = r.h }, { 1, 1, 1, 1 })
  return g
end

-- makes a shape a button. an error in what it runs is the screen's
function Stage:tap(shape, fn, sound)
  ui.tappable(shape, function()
    self.touched = true
    if self:alive() then self.app.guard(self.name, fn) end
  end, sound)
  return shape
end

-- a clear button over a leaning rect, of upright slices that follow it: a tap on any of them is the button's
function Stage:zone(parent, r, fn, sound)
  local button = self:box(parent, { x = r.x, y = r.y, w = 1, h = 1 }, { 0, 0, 0, 0 })
  local lean = r.h * self.m.slope
  local n = math.max(1, math.ceil(lean / math.max(8, 8 * self.m.u)))
  local high = r.h / n
  for i = 0, n - 1 do
    ui.rect(button.transform, "minimalists-slice", { -lean * (i + 0.5) / n, 1 - i * high }, { r.w, high }, { 0, 0, 0, 0 }, { 0, 1 })
      .raycastTarget = true
  end
  return self:tap(button, fn, sound)
end

-- words in the middle of a leaning rect
function Stage:label(parent, r, size, text, colour, bold)
  local x, y = self:middle(r)
  return self:words(parent, x, y, size, text, colour, "c", math.max(10, r.w - r.h * self.m.slope * 0.5), bold)
end

-- a button of a panel, white while it's on
function Stage:key(parent, r, size, text, on, fn)
  self:bar(parent, r, on and { 1, 1, 1, 1 } or { 1, 1, 1, 0.14 })
  self:label(parent, r, size, text, on and { 0, 0, 0, 1 } or nil, on)
  self:zone(parent, r, fn)
end

-- how wide words are
function Stage:width(text, size, bold)
  local t = self.ruler
  if not t then
    t = self:words(self.root, 0, -400, 20, "")
    self.ruler = t
  end
  t.fontSize, t.fontStyle, t.text = math.floor(size), bold and 1 or 0, text
  return t.preferredWidth
end

-- what's under: the real buttons ------------------------------------------------------------------------------------

local function put(l)
  l.t.localScale = l.scale
  l.t.position = l.at
end

local function release(l)
  if not il2cpp.alive(l.t) then return end
  if il2cpp.alive(l.caster) then UE.Object.DestroyImmediate(l.caster) end
  if il2cpp.alive(l.canvas) then UE.Object.DestroyImmediate(l.canvas) end
  l.t.localScale, l.t.anchoredPosition = l.was.scale, l.was.at
end

-- puts a real button under a rect, as large as the hole a finger gets there. it's drawn under the screen, which draws
-- its own in its place
function Stage:lay(real, rect)
  local hole = layout.inner(self.m, rect)
  local l = { t = real, hole = hole }
  local at, scale = real.anchoredPosition, real.localScale
  l.was = { at = { at.x, at.y }, scale = { scale.x, scale.y, scale.z } }
  if not real.gameObject.activeInHierarchy then return end
  self.laid[#self.laid + 1] = l
  -- its place in its own canvas, which fills the screen like this one
  local root = real:GetComponentInParent(UE.Canvas, true).rootCanvas.transform
  local all, own, big, rootBig = root.rect, real.rect, real.lossyScale, root.lossyScale
  local k = all.m_Height / 1080
  local wide = math.max(1, own.m_Width * big.x / rootBig.x)
  local high = math.max(1, own.m_Height * big.y / rootBig.y)
  l.scale = { scale.x * hole.w * k / wide, scale.y * hole.h * k / high, scale.z }
  local middle = root:TransformPoint({ all.m_XMin + (hole.x + hole.w / 2) * all.m_Width / self.W,
    all.m_YMin + all.m_Height - (hole.y + hole.h / 2) * k, 0 })
  real.localScale, real.position = l.scale, middle
  -- its middle isn't always where its position is
  local c = real:TransformPoint({ own.m_XMin + own.m_Width / 2, own.m_YMin + own.m_Height / 2, 0 })
  l.at = { 2 * middle.x - c.x, 2 * middle.y - c.y, middle.z }
  put(l)
  l.canvas = real.gameObject:AddComponent(UE.Canvas)
  l.canvas.overrideSorting, l.canvas.sortingOrder = true, OVER
  l.caster = real.gameObject:AddComponent(UE.UI.GraphicRaycaster)
end

-- the real buttons back where they were, the last first as one can hang on another
function Stage:release()
  for i = #self.laid, 1, -1 do release(self.laid[i]) end
  self.laid = {}
end

local function cover(self, group, holes, fn)
  for _, r in ipairs(layout.blockers(self.W, 1080, holes)) do
    local shape = self:box(group, r, { 0, 0, 0, 0 })
    if fn then self:tap(shape, fn, "back") else shape.raycastTarget = true end
  end
end

-- what keeps the taps from the game's screen, but over the buttons laid
function Stage:block()
  self:clear(self.base)
  self.base = self:group("taps")
  self.base:SetAsFirstSibling()
  cover(self, self.base, self:holes())
end

function Stage:holes()
  local holes = {}
  for i, l in ipairs(self.laid) do holes[i] = l.hole end
  return holes
end

-- keeps them from this screen too, for what's in a group after it. fn runs when it's tapped
function Stage:shield(group, fn) cover(self, group, self:holes(), fn) end

-- whether a finger lifted in the hole of a button laid this frame, which then got its tap
function Stage:used(fingers)
  local k = self.W / UE.Screen.width
  for _, f in ipairs(fingers) do
    local x, y = f.x * k, 1080 - f.y * k
    for _, l in ipairs(self.laid) do
      local h = l.hole
      if f.phase == 3 and x >= h.x and x <= h.x + h.w and y >= h.y and y <= h.y + h.h then return true end
    end
  end
  return false
end

-- each frame: Phigros++ can place a button of its own again
function Stage:keep()
  if not self.on then return end
  for _, l in ipairs(self.laid) do
    if il2cpp.alive(l.t) then
      local at = l.t.position
      if math.abs(at.x - l.at[1]) + math.abs(at.y - l.at[2]) > 0.001 * math.max(1, math.abs(l.at[1])) then put(l) end
    end
  end
end

function Stage:show(on)
  if on == self.on then return end
  self.on = on
  self.root.gameObject:SetActive(on)
end

function Stage:close()
  if open == self then open = nil end
  self:release()
  if il2cpp.alive(self.root) then
    self.root.gameObject:SetActive(false)
    UE.Object.Destroy(self.root.gameObject)
  end
end

on("unload", function() if open then open:close() end end)

return stage
