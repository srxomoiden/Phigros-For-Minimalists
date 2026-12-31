-- a small Unity, game and Phigros++ to run the mod's screens in: objects with places, canvases that take taps, a chapter
-- screen and a song list. a member that isn't here errors, so that a slip in a name shows
local fake = { changes = 0, toasts = {}, faults = {}, emitted = {}, files = {}, W = 2340, H = 1080, dpi = 476, notch = 0 }
local fixtures = require("fixtures")

-- members nothing shows a device has: a build of the game only keeps what it uses. fake.stripped takes them away
fake.doubtful = { resizeTextForBestFit = true, resizeTextMinSize = true, resizeTextMaxSize = true, velocity = true,
  safeArea = true, material = true, type = true, normalTriGrid = true, specialTriGrid = true, startAnimation = true }

-- objects -----------------------------------------------------------------------------------------------------------

local clock, frame, handlers, clicks, roots, dying = 0, 0, {}, {}, {}, {}
local MEMBERS = {}

local function vec(v)
  if type(v) ~= "table" then return v end
  return { x = v.x or v[1] or 0, y = v.y or v[2] or 0, z = v.z or v[3] or 0 }
end
local function colour(v) return { r = v.r or v[1], g = v.g or v[2], b = v.b or v[3], a = v.a or v[4] or 1 } end
local CONVERT = { anchoredPosition = vec, sizeDelta = vec, localScale = vec, anchorMin = vec, anchorMax = vec, pivot = vec,
  localEulerAngles = vec, color = colour, velocity = vec }

local class = { __metatable = false }
class.__index = function(c, k)
  local nested = rawget(c, "nested")
  if nested and nested[k] then return nested[k] end
  local v = MEMBERS[c.name] and MEMBERS[c.name][k]
  if type(v) == "function" then return v end
  error("no static " .. rawget(c, "name") .. "." .. tostring(k), 2)
end
class.__call = function(c, ...) return fake.make(c, ...) end
local function newClass(name, parent, members, get, set)
  local c = setmetatable({ name = name, parent = parent, get = get or {}, set = set or {} }, class)
  MEMBERS[name] = members or {}
  return c
end

local function lookup(c, field, k)
  while c do
    local t = field == "members" and MEMBERS[rawget(c, "name")] or rawget(c, field)
    if t[k] ~= nil then return t[k] end
    c = rawget(c, "parent")
  end
end
local function isa(c, want)
  while c do if c == want then return true end; c = rawget(c, "parent") end
  return false
end

local state = setmetatable({}, { __mode = "k" })
local object = {}
object.__index = function(o, k)
  local s = state[o]
  if fake.stripped and fake.doubtful[k] then error(s.class.name .. " has no member " .. k, 2) end
  if s.dead then error(("%s of a dead %s"):format(tostring(k), s.class.name), 2) end
  local get = lookup(s.class, "get", k)
  if get then return get(o, s) end
  if s.values[k] ~= nil then return s.values[k] end
  local v = lookup(s.class, "members", k)
  if v == nil then error(("%s has no %s"):format(s.class.name, tostring(k)), 2) end
  if v == fake.NIL then return nil end
  return v
end
object.__newindex = function(o, k, v)
  local s = state[o]
  if fake.stripped and fake.doubtful[k] then error(s.class.name .. " has no writable member " .. k, 2) end
  if s.dead then error(("%s of a dead %s"):format(tostring(k), s.class.name), 2) end
  local set = lookup(s.class, "set", k)
  if set then return set(o, v, s) end
  if lookup(s.class, "members", k) == nil then error(("%s has no %s to write"):format(s.class.name, tostring(k)), 2) end
  s.values[k] = CONVERT[k] and CONVERT[k](v) or v
  fake.changes = fake.changes + 1
end
fake.NIL = {}
local NIL = fake.NIL

function fake.new(c, values)
  local o = {}
  state[o] = { class = c, values = values or {} }
  return setmetatable(o, object)
end
function fake.state(o) return state[o] end

local function array(list) -- a c# array
  local a = {}
  for i, v in ipairs(list) do a[i - 1] = v end
  return setmetatable(a, { __len = function() return #list end })
end
local function list(items) return { _size = #items, _items = array(items) } end

-- unity --------------------------------------------------------------------------------------------------------------

local C = {}
local geometry

local function trans(o) return state[o].go and state[state[o].go].transform or o end
local function alive(o) return o ~= nil and state[o] ~= nil and not state[o].dead end

C.Object = newClass("Object", nil, { name = "" })
C.Component = newClass("Component", C.Object, {}, {
  gameObject = function(_, s) return s.go end, transform = function(_, s) return state[s.go].transform end,
  name = function(_, s) return state[s.go].values.name end,
}, { name = function(_, v, s) state[s.go].values.name = v end })
C.Behaviour = newClass("Behaviour", C.Component, { enabled = true })

local function kids(t) return state[t].children end
local function active(go)
  if not state[go].active then return false end
  local up = state[state[go].transform].up
  return not up or active(state[up].go)
end

local function component(go, want, deep, inactive, out)
  out = out or {}
  if not deep or inactive or state[go].active then
    for _, c in ipairs(state[go].components) do if not state[c].dead and isa(state[c].class, want) then out[#out + 1] = c end end
    if deep then for _, k in ipairs(kids(state[go].transform)) do component(state[k].go, want, true, inactive, out) end end
  end
  return out
end

local function goOf(o) return state[o].class == C.GameObject and o or state[o].go end
MEMBERS.Component.GetComponent = function(o, c) return component(goOf(o), c)[1] end
MEMBERS.Component.GetComponentInParent = function(o, c, inactive)
  assert(inactive ~= nil, "GetComponentInParent: no overload takes (table)") -- the form Phigros++ itself uses
  local t = trans(o)
  while t do
    local found = component(state[t].go, c)[1]
    if found then return found end
    t = state[t].up
  end
end
-- a device: components only have the generic one, objects take a type
MEMBERS.Component.GetComponentsInChildren = function() error("GetComponentsInChildren: no overload takes (userdata, boolean)", 2) end
local function inChildren(o, c, inactive) return array(component(goOf(o), c, true, inactive)) end

local function attach(t, up, at)
  fake.changes = fake.changes + 1
  local old = state[t].up
  local from = old and kids(old) or roots
  for i, k in ipairs(from) do if k == t then table.remove(from, i) end end
  state[t].up = up
  local to = up and kids(up) or roots
  table.insert(to, at or #to + 1, t)
end

C.Transform = newClass("Transform", C.Component, { localScale = { x = 1, y = 1, z = 1 }, localEulerAngles = { x = 0, y = 0, z = 0 } }, {
  parent = function(_, s) return s.up end, childCount = function(_, s) return #s.children end,
  position = function(o) local g = geometry(o); return { x = g.x, y = g.y, z = 0 } end,
  lossyScale = function(o) local g = geometry(o); return { x = g.sx, y = g.sy, z = 1 } end,
}, {
  position = function(o, v)
    v = vec(v)
    local g, up = geometry(o), geometry(state[o].up)
    local at = o.anchoredPosition
    o.anchoredPosition = { at.x + (v.x - g.x) / up.sx, at.y + (v.y - g.y) / up.sy }
  end,
})
local T_ = MEMBERS.Transform
function T_.SetParent(o, up) attach(o, up) end
function T_.GetChild(o, i) return kids(o)[i + 1] or error("no child " .. i) end
function T_.GetSiblingIndex(o)
  for i, k in ipairs(state[o].up and kids(state[o].up) or roots) do if k == o then return i - 1 end end
end
function T_.SetSiblingIndex(o, i) attach(o, state[o].up, math.min(i + 1, #kids(state[o].up))) end
function T_.SetAsFirstSibling(o) attach(o, state[o].up, 1) end
function T_.SetAsLastSibling(o) attach(o, state[o].up) end
function T_.Find(o, path)
  for name in path:gmatch("[^/]+") do
    local next_
    for _, k in ipairs(kids(o)) do if state[state[k].go].values.name == name then next_ = k; break end end
    if not next_ then return nil end
    o = next_
  end
  return o
end
function T_.TransformPoint(o, p)
  p = vec(p)
  local g = geometry(o)
  return { x = g.x + p.x * g.sx, y = g.y + p.y * g.sy, z = 0 }
end

C.RectTransform = newClass("RectTransform", C.Transform, { anchoredPosition = vec({ 0, 0 }), sizeDelta = vec({ 100, 100 }),
  anchorMin = vec({ 0.5, 0.5 }), anchorMax = vec({ 0.5, 0.5 }), pivot = vec({ 0.5, 0.5 }) }, {
  rect = function(o) local g = geometry(o); return { m_XMin = -g.px * g.w, m_YMin = -g.py * g.h, m_Width = g.w, m_Height = g.h } end,
})

-- where a transform's pivot is on the screen, in pixels from its bottom left, how large it's drawn and its own size
function geometry(t)
  local s = state[t]
  if not s.up then
    local k = fake.H / 1080
    return { x = fake.W / 2, y = fake.H / 2, sx = k, sy = k, w = fake.W / k, h = 1080, px = 0.5, py = 0.5 }
  end
  local up, a, b, p, at, size, scale = geometry(s.up), t.anchorMin, t.anchorMax, t.pivot, t.anchoredPosition, t.sizeDelta, t.localScale
  local w, h = (b.x - a.x) * up.w + size.x, (b.y - a.y) * up.h + size.y
  local x = (a.x + (b.x - a.x) * p.x - up.px) * up.w + at.x
  local y = (a.y + (b.y - a.y) * p.y - up.py) * up.h + at.y
  return { x = up.x + x * up.sx, y = up.y + y * up.sy, sx = up.sx * scale.x, sy = up.sy * scale.y, w = w, h = h, px = p.x, py = p.y }
end
-- { left, bottom, right, top } in pixels
function fake.box(t)
  local g = geometry(t)
  local l, b = g.x - g.px * g.w * g.sx, g.y - g.py * g.h * g.sy
  return { l, b, l + g.w * g.sx, b + g.h * g.sy }
end

C.GameObject = newClass("GameObject", C.Object, {}, {
  transform = function(_, s) return s.transform end, activeSelf = function(_, s) return s.active end,
  activeInHierarchy = function(o) return active(o) end, gameObject = function(o) return o end,
})
MEMBERS.GameObject.GetComponent = MEMBERS.Component.GetComponent
MEMBERS.GameObject.GetComponentsInChildren = inChildren
MEMBERS.GameObject.SetActive = function(o, on) state[o].active, fake.changes = on, fake.changes + 1 end
MEMBERS.GameObject.Find = function(path)
  local first, rest = path:match("^([^/]+)/?(.*)$")
  local function search(t)
    if not state[state[t].go].active then return end
    if state[state[t].go].values.name == first then return rest == "" and t or T_.Find(t, rest) end
    for _, k in ipairs(kids(t)) do local f = search(k); if f then return f end end
  end
  for _, r in ipairs(roots) do local f = search(r); if f then return state[f].go end end
end
local RECT = {}
MEMBERS.GameObject.AddComponent = function(o, c)
  local s = state[o]
  if c == C.RectTransform or RECT[c] or isa(c, C.Graphic) then
    if state[s.transform].class == C.Transform then state[s.transform].class = C.RectTransform end
    if c == C.RectTransform then return s.transform end
  end
  if isa(c, C.Graphic) and #component(o, C.Graphic) > 0 then error("an object has one graphic") end
  local new = fake.new(c)
  state[new].go = o
  s.components[#s.components + 1] = new
  fake.changes = fake.changes + 1
  return new
end

local function kill(o)
  fake.changes = fake.changes + 1
  local s = state[o]
  if s.dead then return end
  if s.class == C.GameObject then
    for _, k in ipairs({ table.unpack(kids(s.transform)) }) do kill(state[k].go) end
    attach(s.transform, nil)
    for i, r in ipairs(roots) do if r == s.transform then table.remove(roots, i) end end
    for _, c in ipairs(s.components) do state[c].dead = true end
    state[s.transform].dead = true
  elseif s.go then
    local all = state[s.go].components
    for i, c in ipairs(all) do if c == o then table.remove(all, i) end end
  end
  s.dead = true
end
fake.kill = kill
local function everything(want)
  local out = {}
  for _, r in ipairs({ table.unpack(roots) }) do component(state[r].go, want, true, false, out) end
  return out
end
MEMBERS.Object.Destroy = function(o) dying[#dying + 1] = o end
MEMBERS.Object.DestroyImmediate = kill
MEMBERS.Object.DontDestroyOnLoad = function(o) state[o].kept = true end
MEMBERS.Object.FindObjectOfType = function(c) return everything(c)[1] end

C.Canvas = newClass("Canvas", C.Behaviour, { renderMode = 0, sortingOrder = 0, overrideSorting = false },
  { rootCanvas = function(o)
    local t, found = trans(o), nil
    while t do found = component(state[t].go, C.Canvas)[1] or found; t = state[t].up end
    return found
  end })
C.Graphic = newClass("Graphic", C.Behaviour, { color = colour({ 1, 1, 1, 1 }), raycastTarget = true, material = NIL },
  { rectTransform = function(o) return trans(o) end })
C.Image = newClass("Image", C.Graphic, { sprite = NIL, type = 0 })
C.Text = newClass("Text", C.Graphic, { text = "", font = NIL, fontSize = 14, fontStyle = 0, alignment = 0, supportRichText = true,
  horizontalOverflow = 0, verticalOverflow = 0, resizeTextForBestFit = false, resizeTextMinSize = 10, resizeTextMaxSize = 40 },
  { preferredWidth = function(o)
    local n = 0
    for _, c in utf8.codes(o.text) do n = n + (c > 0x2e00 and 1 or 0.52) end
    return n * o.fontSize
  end })
C.LeanPolygon = newClass("LeanPolygon", C.Graphic)
C.Button = newClass("Button", C.Behaviour, { interactable = true })
C.Mask = newClass("Mask", C.Behaviour)
C.RectMask2D = newClass("RectMask2D", C.Behaviour)
C.ScrollRect = newClass("ScrollRect", C.Behaviour, { viewport = NIL, content = NIL, horizontal = true, velocity = vec({ 0, 0 }) })
C.CanvasGroup = newClass("CanvasGroup", C.Behaviour, { alpha = 1, blocksRaycasts = true })
C.GraphicRaycaster = newClass("GraphicRaycaster", C.Behaviour)
C.AddressableImageLoader = newClass("AddressableImageLoader", C.Behaviour, { Code = NIL, disappearBeforeLoaded = false })
RECT[C.Canvas], RECT[C.Button], RECT[C.ScrollRect] = true, true, true

function fake.make(c, name)
  if c ~= C.GameObject then error("the tests make no " .. rawget(c, "name")) end
  local go, t = fake.new(c, { name = name or "New" }), fake.new(C.Transform)
  local s = state[go]
  s.transform, s.components, s.active = t, { t }, true
  state[t].go, state[t].children = go, {}
  roots[#roots + 1] = t
  return go
end

-- the game -----------------------------------------------------------------------------------------------------------

C.ChapterSelector = newClass("ChapterSelector", C.Behaviour, { _chapterInfos = NIL })
C.ChapterInfo = newClass("ChapterInfo", C.Behaviour, { chapterCode = "" })
C.SongSelector = newClass("SongSelector", C.Behaviour, { nowSong = 0, nowLevel = 0, songName = NIL, artist = NIL,
  illustratorText = NIL, topBar = NIL, SongItems = NIL, locked = NIL, normalTriGrid = NIL, specialTriGrid = NIL, startButton = NIL, onStart = false, startAnimation = NIL })

fake.loaded, fake.log = {}, {}
MEMBERS.ChapterSelector.LoadSongSelector = function(_, code)
  if fake.refuse then error("refused") end
  fake.loaded[#fake.loaded + 1] = code
end
fake.empty = {} -- the chapters that show something of their own instead of an empty list
MEMBERS.ChapterSelector.OpenChapter = function(_, i) fake.turned = i end
MEMBERS.ChapterSelector.Setting = function() if fake.missing then error("no Setting") end fake.log[#fake.log + 1] = "settings" end
MEMBERS.SongSelector.Setting = MEMBERS.ChapterSelector.Setting
MEMBERS.SongSelector.Back = function() fake.log[#fake.log + 1] = "back" end
MEMBERS.SongSelector.NormalStart = function(o)
  if not o.enabled then error("the list is asleep") end
  fake.log[#fake.log + 1] = "start " .. fake.really()
  if not fake.declined then o.onStart = true; if not fake.stripped then o.startAnimation:SetActive(true) end end
end
local levels = { "EZ", "HD", "IN", "AT" }
MEMBERS.SongSelector.SetLevel = function(o, l)
  if fake.resort then
    local items, was = {}, o.SongItems._items[o.nowSong]
    for i = 0, o.SongItems._size - 1 do items[i + 1] = o.SongItems._items[i] end
    local function hard(it) local c = it.charts[levels[l + 1]]; return c and c.constant or 0 end
    table.sort(items, function(a, b) if hard(a) ~= hard(b) then return hard(a) > hard(b) end return a.id < b.id end)
    o.SongItems = list(items)
    if not fake.drift then for i, it in ipairs(items) do if it == was then o.nowSong = i - 1 end end end
  end
  o.nowLevel = l
end

local information = { RankingScore = 13.54 }
function information.GetChapterWithCode(_, code)
  for _, c in ipairs(fake.chapters) do
    if c.code == code then
      if c.broken then error("broken chapter") end
      local ids = {}
      for i, id in ipairs(c.songs) do ids[i] = { songsId = id } end
      return { songInfo = { title = c.title or "", subTitle = c.sub or "", banner = "", songs = list(ids) } }
    end
  end
end
fake.information = { main = information, nowChapterCode = "AllSong", nextScene = "" }

local UE = {
  Object = C.Object, GameObject = C.GameObject, Transform = C.Transform, RectTransform = C.RectTransform, Canvas = C.Canvas, CanvasGroup = C.CanvasGroup,
  Screen = setmetatable({}, { __index = function(_, k)
    if fake.stripped and fake.doubtful[k] then error("Screen has no member " .. k, 2) end
    if k == "width" then return fake.W elseif k == "height" then return fake.H elseif k == "dpi" then return fake.dpi
    elseif k == "safeArea" then return { m_XMin = fake.notch, m_YMin = 0, m_Width = fake.W - 2 * fake.notch, m_Height = fake.H } end
    error("no Screen." .. k)
  end }),
  Input = { GetKeyDown = function(k) return fake.keys == k end },
  UI = { Image = C.Image, Text = C.Text, Button = C.Button, Mask = C.Mask, RectMask2D = C.RectMask2D, ScrollRect = C.ScrollRect,
    GraphicRaycaster = C.GraphicRaycaster },
  SceneManagement = { SceneManager = { LoadScene = function(name) fake.log[#fake.log + 1] = "load " .. name end } },
}
rawset(_G, "CS", setmetatable({
  UnityEngine = setmetatable(UE, { __index = function(_, k) error("no UnityEngine." .. k, 2) end }),
  SettingItemsManager = { InverseSlope = 0.2568 }, Lean = { Gui = { LeanPolygon = C.LeanPolygon } },
  AddressableImageLoader = C.AddressableImageLoader, ChapterSelector = C.ChapterSelector, ChapterInfo = C.ChapterInfo,
  SongSelector = C.SongSelector, GameInformation = fake.information,
  SongSelectorItem = {}, AddressableAudioSource = {},
  IdBuilder = { BuildLowResImageId = function(id, l) return "low " .. id .. l end, BuildBlurImageId = function(id, l) return "blur " .. id .. l end,
    BuildCoverImageId = function(id, l) return "cover " .. id .. l end },
}, { __index = function(_, k) error("no CS." .. k, 2) end }))
rawset(_G, "il2cpp", { alive = alive, typeof = function(c) return c end, describe = function() return "X\n  int a @0x10\n  b() -> void" end })

-- Phigros++ ----------------------------------------------------------------------------------------------------------

rawset(_G, "on", function(event, fn) handlers[event] = handlers[event] or {}; table.insert(handlers[event], fn); return fn end)
local function emit(event, ...) for _, fn in ipairs(handlers[event] or {}) do fn(...) end end
fake.emit = emit
rawset(_G, "now", function() return clock end)
rawset(_G, "toast", function(m) fake.toasts[#fake.toasts + 1] = m end)
rawset(_G, "print", function(m) fake.faults[#fake.faults + 1] = m end)
rawset(_G, "scene", function() return fake.at end)
rawset(_G, "rks", function() return 13.54 end)
rawset(_G, "touches", function() return fake.fingers or {} end)
rawset(_G, "songs", function() return fake.songs end)
fake.custom = {} -- songs that mods add: song() has them, songs() hasn't
rawset(_G, "song", function(id) if fake.custom[id] then return fake.custom[id] end for _, s in ipairs(fake.songs) do if s.id == id then return s end end end)
rawset(_G, "records", function() fake.asked_records = (fake.asked_records or 0) + 1; return fake.records end)
fake.settings = {}
rawset(_G, "setting", function(label, default, o)
  assert(o.tab == "Minimal menu", "a setting without its tab")
  fake.settings[label] = default
  return function(v) if v ~= nil then fake.settings[label] = v end return fake.settings[label] end
end)
rawset(_G, "button", function(label, fn) fake.settings[label] = fn end)

local ui = {}
local function place(parent, name, kind, pos, size, pivot)
  assert(parent, "no parent for " .. name)
  for _, v in ipairs({ pos[1], pos[2], size[1], size[2] }) do assert(v == v and math.abs(v) < 1e6, name .. " is nowhere") end
  local c = C.GameObject(name):AddComponent(kind)
  local t = c.transform
  t:SetParent(parent, false)
  t.anchorMin, t.anchorMax, t.pivot = { 0, 0 }, { 0, 0 }, pivot or { 0, 0.5 }
  t.anchoredPosition, t.sizeDelta = pos, size
  c.raycastTarget = false
  return c
end
function ui.screen(name, order)
  local go = C.GameObject(name)
  local c = go:AddComponent(C.Canvas)
  c.renderMode, c.sortingOrder = 0, order
  go:AddComponent(C.GraphicRaycaster)
  return go.transform, 1080 * fake.W / fake.H
end
function ui.group(parent, name)
  local t = C.GameObject(name):AddComponent(C.RectTransform)
  t:SetParent(parent, false)
  t.anchorMin, t.anchorMax, t.sizeDelta = { 0, 0 }, { 0, 0 }, { 0, 0 }
  return t
end
function ui.rect(parent, name, pos, size, tint, pivot) local i = place(parent, name, C.Image, pos, size, pivot); i.color = tint; return i end
function ui.bar(parent, name, pos, size, tint) local b = place(parent, name, C.LeanPolygon, pos, size, { 0, 1 }); b.color = tint; return b end
function ui.text(parent, name, font, pos, size, fontSize, alignment, pivot)
  assert(font, "no font")
  local t = place(parent, name, C.Text, pos, size, pivot)
  t.font, t.fontSize, t.alignment, t.horizontalOverflow, t.verticalOverflow = font, math.floor(fontSize), alignment, 1, 1
  return t
end
function ui.tappable(shape, fn, sound)
  shape.raycastTarget = true
  clicks[shape.gameObject:AddComponent(C.Button)] = fn
  assert(sound == nil or sound == "back" or sound == "tap" or sound == "tick" or sound == false, "no such sound")
end
local sprites = {}
function ui.icon(name)
  if not name:find("^<path") and not (" chevron-left chevron-right search x lock star users pencil trophy clock eye "):find(" " .. name .. " ", 1, true) then error("no icon " .. name) end
  sprites[name] = sprites[name] or { rect = { m_Width = 96, m_Height = 96 }, icon = name }
  return sprites[name]
end
function ui.menuFont() return "font" end
function ui.slide(start, seconds) local f = math.min(1, (clock - start) / seconds); return f * f * (3 - 2 * f) end
function ui.paging() return fake.paging or false end
function ui.ask(_, value) fake.asked = value; return fake.typed end
function ui.colour(hex)
  local c = { 0, 0, 0, 1 }
  for i = 2, #hex, 2 do c[i // 2] = tonumber(hex:sub(i, i + 1), 16) / 255 end
  return c
end
setmetatable(ui, { __index = function(_, k) if k == "dialog" then return fake.dialog end error("no ui." .. k, 2) end })

local pp = { ui = ui, root = "data", version = "1.14.0", app = "1.14.0", platform = "android" }
rawset(_G, "phigrospp", setmetatable(pp, { __index = function(_, k) error("no phigrospp." .. k, 2) end }))
function pp.sprite(n, shape) shape(0, 0); return { rect = { m_Width = n, m_Height = n } } end
function pp.exists(path) return fake.files[path] ~= nil end
function pp.read(path) return fake.files[path] end
function pp.write(path, text) assert(path:find("^data/")); fake.files[path] = text end
function pp.share(text) fake.shared = text end
function pp.unlocked(id, d)
  local s = song(id)
  return s ~= nil and s.charts[d] ~= nil and not (fake.locks[id] or fake.locks[id .. "/" .. d])
end
-- what it said last is what it says for the same place, as the real one does
-- the items are looked up once a frame, as pages.lua does
local lastSong, lastLevel, lastId, lastName, seen, seenAt
local function item(sel) return sel.SongItems._size > sel.nowSong and sel.SongItems._items[sel.nowSong] end
function pp.selected()
  local sel = everything(C.SongSelector)[1]
  if seenAt ~= frame or fake.fresh then seenAt, lastSong, seen = frame, nil, sel and sel.SongItems end
  if not sel or seen._size == 0 or fake.filling then return end
  if sel.nowSong ~= lastSong or sel.nowLevel ~= lastLevel then
    local it = seen._items[sel.nowSong]
    local id, name = it.id, it.levels[sel.nowLevel + 1]
    if not name then error("index out of range") end
    lastSong, lastLevel, lastId, lastName, fake.fresh = sel.nowSong, sel.nowLevel, id, name, nil
  end
  return lastId, lastName
end
function fake.really() local sel = fake.selector; local it = item(sel); return it.id .. "/" .. it.levels[sel.nowLevel + 1] end

-- the scenes -----------------------------------------------------------------------------------------------------------

local function child(parent, name, x, y, w, h, kind)
  local c = C.GameObject(name):AddComponent(kind or C.Image)
  local t = c.transform
  t:SetParent(parent)
  t.anchorMin, t.anchorMax = { 0, 0 }, { 0, 0 }
  t.anchoredPosition, t.sizeDelta = { x, y }, { w, h }
  return c
end
fake.child = child
local function real(shape, fn)
  local b = shape.gameObject:AddComponent(C.Button)
  clicks[b] = fn
  return b
end
local function canvas(name, order)
  local go = C.GameObject(name)
  local c = go:AddComponent(C.Canvas)
  c.renderMode, c.sortingOrder = 1, order or 0
  go:AddComponent(C.GraphicRaycaster)
  return go.transform
end

local strip
local function clear()
  strip, fake.stripped = fake.stripped, nil -- the scene itself is made with them
  for _, r in ipairs({ table.unpack(roots) }) do if not state[state[r].go].kept then kill(state[r].go) end end
  dying, fake.selector, fake.fingers, fake.paging, fake.dialog = {}, nil, nil, nil, nil
end

-- buttons beside Settings, by the names of their icons
function fake.setTabs(names)
  local row = fake.settingsTab.transform.parent
  for i = row.childCount - 1, 0, -1 do
    local t = row:GetChild(i)
    if t.name == "phigrospp-Settings" then kill(t.gameObject) end
  end
  fake.taps, fake.tabs = {}, {}
  for i, name in ipairs(names) do
    local tab = child(row, "phigrospp-Settings", fake.W - 60 - 130 * i, 50, 130, 100)
    child(tab.transform, "Image", 65, 50, 44, 44).sprite = pcall(ui.icon, name) and ui.icon(name) or { rect = { m_Width = 9, m_Height = 9 } }
    real(tab, function() fake.taps[name] = (fake.taps[name] or 0) + 1 end)
    fake.tabs[i] = tab.transform
  end
end

function fake.menu(o)
  o = o or {}
  clear()
  fake.at = "ChapterSelector"
  local root = canvas("Canvas")
  fake.settingsTab = child(root, "Settings", fake.W - 60, 50, 130, 100)
  local selector = C.GameObject("Selector"):AddComponent(C.ChapterSelector)
  local infos = {}
  for i, c in ipairs(fake.chapters) do
    local card = child(root, c.code, 100 * i, 600, 90, 600)
    infos[i] = card.gameObject:AddComponent(C.ChapterInfo)
    infos[i].chapterCode = c.code
    if c.lock then child(card.transform, "LockIcon", 0, 0, 10, 10) end
    if c.hidden then card.gameObject:SetActive(false) end
    real(card, function() fake.log[#fake.log + 1] = "card " .. c.code end)
  end
  selector._chapterInfos = array(infos)
  if o.grid then child(root, "TriGrid", 0, 0, 10, 10).sprite = { rect = { m_Width = 1000, m_Height = 500 } } end
  fake.setTabs(o.tabs or { "users", "search", "pencil", "trophy" })
  fake.stripped = strip
  emit("scene", "ChapterSelector")
end

function fake.addSwitch(name)
  local last = fake.lastSwitch
  local t = child(last, "phigrospp-switch", 200, 20, 100, 40, C.Text).transform
  local back = child(t, "Button", 50, 20, 140, 50, C.LeanPolygon)
  back.color = { 0, 0, 0, 0.5 }
  child(t, "Text", 50, 20, 100, 40, C.Text).text = name
  real(back, function()
    fake.taps[name] = (fake.taps[name] or 0) + 1
    back.color = back.color.r > 0.5 and { 0, 0, 0, 0.5 } or { 1, 1, 1, 0.75 }
  end)
  fake.lastSwitch = t
end

-- the song list of a chapter: ids are its songs
function fake.list(o)
  o = o or {}
  clear()
  fake.at, fake.information.nowChapterCode = "SongSelector", o.code or fake.information.nowChapterCode
  local ids = o.songs
  for _, c in ipairs(fake.chapters) do if c.code == fake.information.nowChapterCode and not ids then ids = c.songs end end
  fake.taps, fake.fresh, lastSong, fake.sideButtons = {}, true, nil, {}
  local root, buttons = canvas("Content"), canvas("Buttons", 5)
  local sel = C.GameObject("SongSelector"):AddComponent(C.SongSelector)
  fake.selector = sel
  local items = {}
  for i, id in ipairs(ids) do
    local s = song(id)
    local names = {}
    for _, l in ipairs(levels) do if s.charts[l] or l ~= "AT" then names[#names + 1] = l end end
    items[i] = { id = id, levels = names, charts = s.charts, songInfo = setmetatable({ songsName = s.name, composer = s.composer, illustrator = "I" },
      { __index = function(_, k) error("a mod doesn't read songInfo." .. k) end }) }
  end
  sel.SongItems = list(items)
  sel.songName, sel.artist, sel.illustratorText = child(root, "a", 0, 0, 1, 1, C.Text), child(root, "b", 0, 0, 1, 1, C.Text), child(root, "c", 0, 0, 1, 1, C.Text)
  sel.topBar = child(root, "TopBar", 1000, 1040, 2000, 80).transform
  local cover = child(root, "StartInfos", 1500, 600, 800, 500).transform
  local corner = child(cover, "phigrospp-favourite", 700, 450, 10, 10).transform
  local chip = child(corner, "phigrospp-favourite-chip", 0, 0, 112, 72, C.LeanPolygon)
  fake.star = child(chip.transform, "phigrospp-favourite-star", 56, 36, 48, 48)
  fake.star.sprite = ui.icon("star")
  real(chip, function()
    local id = pp.selected()
    fake.stars[id] = not fake.stars[id] or nil
  end)
  if o.noFavourites then kill(state[corner].go) end
  sel.startAnimation = C.GameObject("StartAnimation")
  sel.startAnimation:SetActive(false)
  sel.locked = C.GameObject("Locked")
  sel.locked:SetActive(false)
  sel.normalTriGrid, sel.specialTriGrid = child(root, "TriGrid", 0, 0, 10, 10), child(root, "TriGrid2", 0, 0, 10, 10)
  sel.normalTriGrid.sprite, sel.specialTriGrid.sprite = { rect = { m_Width = 1000, m_Height = 500 }, is = "grid" }, { rect = { m_Width = 1000, m_Height = 500 }, is = "special" }
  sel.normalTriGrid.gameObject:SetActive(o.sky == "Grid")
  sel.specialTriGrid.gameObject:SetActive(o.sky == "Special grid")
  local play = child(buttons, "Play", fake.W - 100, 60, 200, 120, C.LeanPolygon)
  sel.startButton = real(play, function() fake.log[#fake.log + 1] = "real play" end)
  for i, side in ipairs({ { "clock", "Replays" }, { "eye", "Autoplay" }, { "own", "Own" } }) do
    local s = child(buttons, "phigrospp-Play", fake.W - 100 - 212 * i, 60, 200, 120, C.LeanPolygon)
    child(s.transform, "phigrospp-icon", 100, 60, 84, 84).sprite = pcall(ui.icon, side[1]) and ui.icon(side[1]) or { rect = { m_Width = 9, m_Height = 9 } }
    fake.sideButtons[i] = s.transform
    real(s, function() fake.taps[side[2]] = (fake.taps[side[2]] or 0) + 1 end)
  end
  local mirror = child(root, "Mirror", 1300, 200, 100, 40, C.Text).transform
  local back = child(mirror, "Button", 50, 20, 140, 50, C.LeanPolygon)
  back.color = { 0, 0, 0, 0.5 }
  child(mirror, "Text", 50, 20, 100, 40, C.Text).text = "Mirror"
  real(back, function() fake.taps.Mirror = (fake.taps.Mirror or 0) + 1 end)
  fake.lastSwitch = mirror
  fake.addSwitch("Practice")
  fake.addSwitch("Modifiers")
  fake.stripped = strip
  emit("scene", "SongSelector")
  emit("songs", { play = sel.startButton, mirror = mirror, locked = function() return sel.locked.activeSelf end })
end

function fake.leave(name) clear(); fake.stripped = strip; fake.at = name; emit("scene", name) end

-- time and fingers -------------------------------------------------------------------------------------------------------

function fake.step(seconds)
  local left = seconds or 0.02
  while left > 0 do
    clock, frame, left = clock + 0.02, frame + 1, left - 0.02
    if alive(fake.star) then
      local id = pp.selected()
      fake.star.sprite = fake.stars[id] and sprites.filled or ui.icon("star")
    end
    if fake.keys == 27 and fake.dialog then kill(fake.dialog); fake.dialog = nil end
    emit("update")
    for _, o in ipairs(dying) do kill(o) end
    dying = {}
    fake.keys = nil
  end
end
sprites.filled = { rect = { m_Width = 96, m_Height = 96 } }

-- everything that takes taps, the one on top last
local known, knownAt
local function targets()
  if knownAt == fake.changes then return known end
  local out = {}
  local function walk(t, order, clip)
    local go = state[t].go
    if not state[go].active then return end
    local c = component(go, C.Canvas)[1]
    if c and state[t].up == nil then
      -- a camera's canvases are under every overlay
      order = { c.renderMode == 0 and 1 or 0, c.sortingOrder }
    elseif c and c.overrideSorting then
      if #component(go, C.GraphicRaycaster) > 0 then order = { order[1], c.sortingOrder } else order = nil end
    end
    if #component(go, C.RectMask2D) > 0 then clip = { fake.box(t), clip } end
    local g = component(go, C.Graphic)[1]
    local held = component(go, C.CanvasGroup)[1]
    if held and not held.blocksRaycasts then return end
    if g and order and g.enabled and g.raycastTarget then out[#out + 1] = { t = t, box = fake.box(t), a = order[1], b = order[2], n = #out, clip = clip } end
    for _, k in ipairs(kids(t)) do walk(k, order, clip) end
  end
  for _, r in ipairs(roots) do walk(r, { 0, 0 }) end
  table.sort(out, function(p, q) if p.a ~= q.a then return p.a < q.a end if p.b ~= q.b then return p.b < q.b end return p.n < q.n end)
  known, knownAt = out, fake.changes
  return out
end
local function within(b, x, y) return x >= b[1] and x <= b[3] and y >= b[2] and y <= b[4] end

-- what a tap would press at a point in canvas units from the top left: a Button, or nil
function fake.under(x, y)
  local k = fake.H / 1080
  x, y = x * k, fake.H - y * k
  local all = targets()
  for i = #all, 1, -1 do
    local seen, clip = within(all[i].box, x, y), all[i].clip
    while clip do seen, clip = seen and within(clip[1], x, y), clip[2] end
    if seen then
      local t = all[i].t
      while t do
        local b = component(state[t].go, C.Button)[1]
        if b then return b end
        t = state[t].up
      end
      return nil
    end
  end
end

function fake.tap(x, y)
  local k = fake.H / 1080
  local f = { id = 1, x = x * k, y = fake.H - y * k, phase = 0 }
  fake.fingers = { f }
  fake.step()
  f.phase = 3
  local b = fake.under(x, y)
  if b and clicks[b] then
    local co = coroutine.create(clicks[b])
    local ok, e = coroutine.resume(co)
    if not ok then error("a tap failed: " .. tostring(e)) end
  end
  fake.step()
  fake.fingers = nil
  fake.step(0.1)
  return b ~= nil
end
function fake.key(k) fake.keys = k; fake.step() end

-- the words that show on the mod's screen, as { text = its Text }
local function shownTexts()
  local out = {}
  for _, t in ipairs(everything(C.Text)) do
    local top = t.transform
    while state[top].up do top = state[top].up end
    if top.name:find("^minimalists") and t.enabled and t.text ~= "" then out[#out + 1] = t end
  end
  return out
end
function fake.find(text)
  for _, t in ipairs(shownTexts()) do if t.text == text then return t end end
end
function fake.has(text) return fake.find(text) ~= nil end
function fake.texts() local o = {}; for i, t in ipairs(shownTexts()) do o[i] = t.text end return o end
-- the middle of a Text's words, from the top left in canvas units
function fake.middle(t)
  local g, k = geometry(t.transform), fake.H / 1080
  local wide = math.min(t.preferredWidth, g.w > 12 and g.w or 1e9)
  local x = g.x / k + (0.5 - g.px) * wide
  return x, 1080 - (g.y / k + (0.5 - g.py) * g.h)
end
-- last is for the one drawn over the others of the same words
function fake.tapText(text, last)
  local t = fake.find(text)
  if last then for _, w in ipairs(shownTexts()) do if w.text == text then t = w end end end
  t = t or error("no words " .. text .. " in: " .. table.concat(fake.texts(), " | "), 2)
  fake.tap(fake.middle(t))
end

-- an icon of the mod's screen, by what ui.icon was given
function fake.tapIcon(icon)
  for _, i in ipairs(everything(C.Image)) do
    local ok, s = pcall(function() return i.sprite.icon end)
    if ok and s == icon and i.name == "minimalists-icon" then
      local b, k = fake.box(i.transform), fake.H / 1080
      return fake.tap((b[1] + b[3]) / 2 / k, 1080 - (b[2] + b[4]) / 2 / k)
    end
  end
  error("no icon " .. icon, 2)
end

function fake.everything(kind) return everything(C[kind]) end
function fake.screens()
  local n = 0
  for _, r in ipairs(roots) do if state[r].class ~= C.Transform and r.name:find("^minimalists") and state[state[r].go].active and #component(state[r].go, C.Canvas) > 0 then n = n + 1 end end
  return n
end
-- whether the mod's screen covers the game's
function fake.covered() local b = fake.under(5, 500); return fake.screens() > 0 and fake.has("New menu") == false and (b == nil or clicks[b] ~= nil) and fake.shown() end
function fake.shown() return fake.find("Full menu") ~= nil or fake.find("Filter") ~= nil or fake.find("Play") ~= nil end

function fake.reset()
  fake.songs, fake.records, fake.locks, fake.stars = fixtures.songs, fixtures.records, {}, {}
  fake.chapters = {
    { code = "Legacy", title = "Legacy", songs = { "A.0" } }, { code = "Chapter4", title = "Chapter 4", songs = { "B.0", "C.0" } },
    { code = "SideStory1", title = "Side Story 1", songs = { "C.0" } }, { code = "Rizline", title = "Rizline", songs = { "D.0" } },
    { code = "HyuN", title = "HyuN", songs = { "E.0" } }, { code = "Single", title = "Single", songs = { "E.0" } },
    { code = "AllSong", title = "All songs of the game", songs = { "A.0", "B.0", "C.0", "D.0", "E.0" } },
  }
end
fake.reset()

-- the mod's screen as an svg, to look at
function fake.svg()
  local out, clips, k = {}, fake.clips or 0, fake.H / 1080
  local function hex(c) return ("rgb(%d,%d,%d)"):format(c.r * 255 // 1, c.g * 255 // 1, c.b * 255 // 1) end
  local function poly(t, lean)
    local b = fake.box(t)
    local x0, y0, x1, y1 = b[1] / k, 1080 - b[4] / k, b[3] / k, 1080 - b[2] / k
    local l = lean and (y1 - y0) * 0.2568 or 0
    return ("M%.1f %.1fL%.1f %.1fL%.1f %.1fL%.1f %.1fZ"):format(x0, y0, x1, y0, x1 - l, y1, x0 - l, y1), x0, y0, x1 - x0, y1 - y0
  end
  local function walk(t)
    local go = state[t].go
    if not state[go].active then return end
    local g, clip = component(go, C.Graphic)[1], #component(go, C.Mask) > 0 or #component(go, C.RectMask2D) > 0
    if g and g.enabled and g.color.a > 0 then
      local d, x, y, w, h = poly(t, state[g].class == C.LeanPolygon)
      if state[g].class == C.Text then
        if g.text ~= "" then
          local mx, my = fake.middle(g)
          local anchor = ({ [3] = "start", [4] = "middle", [5] = "end" })[g.alignment]
          local at = g.alignment == 3 and x or g.alignment == 5 and x + w or x + w / 2
          out[#out + 1] = ('<text x="%.1f" y="%.1f" font-size="%d" font-weight="%d" text-anchor="%s" dominant-baseline="central" fill="%s" fill-opacity="%.2f">%s</text>')
            :format(at, my, g.resizeTextForBestFit and math.max(g.resizeTextMinSize, g.fontSize * math.min(1, w / g.preferredWidth)) // 1 or g.fontSize, g.fontStyle == 1 and 700 or 400, anchor, hex(g.color), g.color.a, (g.text:gsub("[<&]", " ")))
        end
      elseif state[g].class == C.Image and g.sprite and g.sprite.icon then
        local i = g.sprite.icon
        out[#out + 1] = ('<svg x="%.1f" y="%.1f" width="%.1f" height="%.1f" viewBox="0 0 24 24" fill="none" stroke-width="2" stroke="%s">%s</svg>')
          :format(x, y, w, h, hex(g.color), i:find("^<") and i or '<circle cx="12" cy="12" r="8"/><title>' .. i .. "</title>")
      else
        local loader, tint = component(go, C.AddressableImageLoader)[1], hex(g.color)
        if loader and type(loader.Code) == "string" then
          local n = 7
          for c in loader.Code:gmatch(".") do n = (n * 31 + c:byte()) % 360 end
          tint = ("hsl(%d,45%%,%d%%)"):format(n, 60 * g.color.r // 1)
        end
        local dot = t.name:find("dot$") or t.name:find("light$")
        local turn = t.localEulerAngles.z
        out[#out + 1] = dot and ('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" fill-opacity="%.2f"/>'):format(x + w / 2, y + h / 2, w / 2, tint, g.color.a)
          or ('<path d="%s" fill="%s" fill-opacity="%.2f" transform="rotate(%.1f %.1f %.1f)"/>'):format(d, tint, t.name:find("foot$") and g.color.a * 0.4 or g.color.a, -turn, x + w / 2, y + h / 2)
      end
    end
    if clip then
      clips = clips + 1
      fake.clips = clips
      out[#out + 1] = ('<clipPath id="c%d"><path d="%s"/></clipPath><g clip-path="url(#c%d)">'):format(clips, poly(t, g ~= nil), clips)
    end
    for _, c in ipairs(kids(t)) do walk(c) end
    if clip then out[#out + 1] = "</g>" end
  end
  for _, r in ipairs(roots) do if r.name:find("^minimalists%-") and #component(state[r].go, C.Canvas) > 0 then walk(r) end end
  return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %.0f 1080" font-family="Saira, Segoe UI, sans-serif">%s</svg>'):format(1080 * fake.W / fake.H, table.concat(out, "\n"))
end

return fake
