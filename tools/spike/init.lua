-- tries on a device what the plan isn't sure of (task 1). a probe runs from a computer, in the scene it's for:
--   node tools/mod.mjs eval 'phigrospp.emit("spike", "S4")'
-- and prints lines "SPIKE S4 ok|no|.. what it found". what a probe builds stays until "clear", another probe or a reload
local UE = CS.UnityEngine
local ui = phigrospp.ui
local SLOPE = CS.SettingItemsManager.InverseSlope

local probes = {}
local made, moved, watch = {}, {}, nil -- what's built, the game's own things moved and their places, what runs a frame

local function say(id, mark, text, ...)
  if mark == true then mark = "ok" elseif not mark then mark = "no" end
  print(("SPIKE %s %s %s"):format(id, mark, select("#", ...) > 0 and text:format(...) or text or ""))
end

local function all(class) return UE.Resources.FindObjectsOfTypeAll(il2cpp.typeof(class)) end

-- the path of a transform from its scene's root
local function path(t)
  local names = {}
  while t do
    table.insert(names, 1, t.name)
    t = t.parent
  end
  return table.concat(names, "/")
end

-- objects of the open scene by name, those that are off too
local function named(name)
  local out, list = {}, all(UE.Transform)
  for i = 0, #list - 1 do
    local t = list[i]
    if t.name == name and t.gameObject.scene.m_Handle ~= 0 then out[#out + 1] = t end
  end
  return out
end

local function selector() return UE.Object.FindObjectOfType(CS.SongSelector) end
local function chapters() return UE.Object.FindObjectOfType(CS.ChapterSelector) end

local function gameCanvas()
  local s = selector()
  if s then return s.startButton.transform:GetComponentInParent(il2cpp.typeof(UE.Canvas)).rootCanvas end
  return UE.GameObject.Find("Canvas/Settings"):GetComponentInParent(il2cpp.typeof(UE.Canvas)).rootCanvas
end

local function clear()
  watch = nil
  for _, m in ipairs(moved) do if il2cpp.alive(m.t) then m.t.position = m.at end end
  for _, go in ipairs(made) do if il2cpp.alive(go) then UE.Object.Destroy(go) end end
  made, moved = {}, {}
end
on("unload", clear)

-- a canvas set up like the game's, `above` it in order, 1080 high
local function over(name, above, taps)
  local from = gameCanvas()
  local go = UE.GameObject("spike-" .. name)
  made[#made + 1] = go
  local canvas = go:AddComponent(UE.Canvas)
  canvas.renderMode, canvas.worldCamera, canvas.planeDistance = from.renderMode, from.worldCamera, from.planeDistance
  canvas.sortingLayerID, canvas.sortingOrder = from.sortingLayerID, from.sortingOrder + above
  local scaler = go:AddComponent(UE.UI.CanvasScaler)
  scaler.uiScaleMode, scaler.referenceResolution, scaler.matchWidthOrHeight = 1, { 1920, 1080 }, 1
  if taps then go:AddComponent(UE.UI.GraphicRaycaster) end
  local t, like = go.transform, from.transform
  t.position, t.rotation, t.localScale, t.sizeDelta = like.position, like.rotation, like.localScale, like.sizeDelta
  return t, canvas
end

local function width() return 1080 * UE.Screen.width / UE.Screen.height end

-- a rect from the top left, as the mod has them
local function block(parent, x, y, w, h, colour)
  local image = ui.rect(parent, "spike-block", { x, 1080 - y }, { w, h }, colour, { 0, 1 })
  image.raycastTarget = true
  return image
end

-- where a point from the top left is on the device's screen, for `adb shell input tap`
local function pixel(x, y)
  local k = UE.Screen.height / 1080
  return math.floor(x * k), math.floor(y * k)
end

-- dark all over but a hole, with one of the game's buttons moved under it
local function hole(id, real, x, y, w, h)
  local canvas = over("cover", 3, true)
  local W, dark = width(), { 0.05, 0.06, 0.1, 0.8 }
  block(canvas, 0, 0, W, y, dark)
  block(canvas, 0, y + h, W, 1080 - y - h, dark)
  block(canvas, 0, y, x, h, dark)
  block(canvas, x + w, y, W - x - w, h, dark)
  moved[#moved + 1] = { t = real, at = real.position }
  after(0.1, function() -- a new canvas has its scale after a frame
    local r = real.rect
    local half = canvas.rect
    real.position = canvas:TransformPoint({ x + w / 2 - half.m_Width / 2, half.m_Height / 2 - y - h / 2, 0 })
    local c = real:TransformPoint({ r.m_XMin + r.m_Width / 2, r.m_YMin + r.m_Height / 2, 0 })
    local at = real.position
    real.position = { 2 * at.x - c.x, 2 * at.y - c.y, at.z }
    local px, py = pixel(x + w / 2, y + h / 2)
    local ox, oy = pixel(W * 0.3, 900)
    say(id, "..", "%s is under the hole. tap %d %d has to reach it, tap or swipe from %d %d nothing", path(real), px, py, ox, oy)
  end)
end

-- the frames' times over some seconds, once something else has settled
local function time(id, seconds, what, done)
  local sum, count, worst, start = 0, 0, 0, nil
  local before = watch
  watch = function()
    if before then before() end
    local dt = UE.Time.unscaledDeltaTime
    start = start or now()
    if now() - start < 0.5 then return end
    sum, count, worst = sum + dt, count + 1, math.max(worst, dt)
    if now() - start < seconds + 0.5 then return end
    watch = before
    say(id, worst < 0.0333, "%s: %.1f ms on average, %.1f at worst, %d frames", what, sum / count * 1000, worst * 1000, count)
    if done then done() end
  end
end

-- S1: the canvases there are and the screen ------------------------------------------------------------------------

function probes.S1()
  local list = all(UE.Canvas)
  for i = 0, #list - 1 do
    local c = list[i]
    if c.isRootCanvas and c.gameObject.activeInHierarchy then
      say("S1", "..", "canvas %s mode %s order %s layer %s camera %s", path(c.transform), c.renderMode, c.sortingOrder,
        c.sortingLayerID, c.worldCamera and c.worldCamera.name)
    end
  end
  local safe, dpi = UE.Screen.safeArea, UE.Screen.dpi
  say("S1", dpi >= 100 and dpi <= 800, "%s: %d x %d, dpi %s, safe area %s %s %s %s, slope %s, Phigros++ %s, game %s", scene(),
    UE.Screen.width, UE.Screen.height, dpi, safe.m_XMin, safe.m_YMin, safe.m_Width, safe.m_Height, SLOPE,
    phigrospp.version, phigrospp.game)
end

-- S2: the mods' tabs and their icons -------------------------------------------------------------------------------

function probes.S2()
  local settings = UE.GameObject.Find("Canvas/Settings").transform
  local names, count, known = { "users", "search", "pencil", "trophy" }, 0, 0
  for i = 0, settings.parent.childCount - 1 do
    local t = settings.parent:GetChild(i)
    local image = t:Find("Image")
    if t.name:find("Settings") and image then
      local sprite, name = image:GetComponent(UE.UI.Image).sprite, "?"
      for _, n in ipairs(names) do if ui.icon(n) == sprite then name = n end end
      if t ~= settings then
        count = count + 1
        if name ~= "?" then known = known + 1 end
      end
      say("S2", "..", "child %d %s at %s, %s, size %s x %s", i, t.name, t.anchoredPosition.x, name, t.rect.m_Width, t.rect.m_Height)
    end
  end
  say("S2", count > 0 and known > 0, "%d tabs beside Settings, %d known by their icon", count, known)
end

-- S3: a real button through a hole ---------------------------------------------------------------------------------

function probes.S3()
  local settings = UE.GameObject.Find("Canvas/Settings").transform
  local real
  for i = 0, settings.parent.childCount - 1 do
    local t = settings.parent:GetChild(i)
    if t.name:find("^phigrospp") and t:Find("Image") then real = t end
  end
  if not real then return say("S3", false, "no mod's tab to try with") end
  hole("S3", real, 900, 400, 160, 120)
end

function probes.S3state()
  local c = chapters()
  say("S3", "..", "chapter index %s, panel at %s", c._nowChapterIndex, c.chapterPanel.anchoredPosition.x)
end

-- S4: the chapters -------------------------------------------------------------------------------------------------

function probes.S4()
  local infos, GI = chapters()._chapterInfos, CS.GameInformation.main
  for i = 0, #infos - 1 do
    local code = infos[i].chapterCode
    local ok, size = pcall(function() return GI:GetChapterWithCode(code).songInfo.songs._size end)
    local texts, pictures = {}, {}
    local found = infos[i]:GetComponentsInChildren(il2cpp.typeof(UE.UI.Text), true)
    for j = 0, #found - 1 do if found[j].text ~= "" then texts[#texts + 1] = found[j].name .. "=" .. found[j].text:gsub("\n", "/") end end
    found = infos[i]:GetComponentsInChildren(il2cpp.typeof(UE.UI.Image), true)
    for j = 0, #found - 1 do
      local s = found[j].sprite
      if s and s.rect.m_Width > 200 then pictures[#pictures + 1] = ("%s=%s %.0fx%.0f"):format(found[j].name, s.name, s.rect.m_Width, s.rect.m_Height) end
    end
    say("S4", ok, "%d %s, %s songs, on %s | %s | %s", i, code, size, infos[i].gameObject.activeSelf, table.concat(texts, "; "),
      table.concat(pictures, "; "))
  end
end

function probes.S4about()
  for _, class in ipairs({ CS.ChapterInfo, CS.Chapter, CS.ChapterSongInfo, CS.ChapterSelector }) do print(il2cpp.describe(class)) end
end

-- S5: straight into a chapter --------------------------------------------------------------------------------------

function probes.S5(code)
  local ok, e = pcall(function() chapters():LoadSongSelector(code) end)
  after(3, function() say("S5", ok and scene() ~= "ChapterSelector", "%s: now in %s, chapter %s %s", code, scene(),
    CS.GameInformation.nowChapterCode, ok and "" or e) end)
end

-- S6: which chart is at a place, and picking one -------------------------------------------------------------------

local function scan(want, level)
  local s = selector()
  local song, lv, size = s.nowSong, s.nowLevel, s.SongItems._size
  local start, found, ids, differ = UE.Time.realtimeSinceStartup, nil, {}, 0
  for i = 0, size - 1 do
    s.nowSong, s.nowLevel = i, 0
    local id = phigrospp.selected()
    ids[i + 1] = id
    if i > 0 and id ~= ids[i] then differ = differ + 1 end
    if id == want then
      for l = 0, 3 do
        s.nowLevel = l
        local ok, _, name = pcall(phigrospp.selected)
        if ok and name == level then found = { i, l } end
      end
    end
  end
  s.nowSong, s.nowLevel = song, lv
  return found, size, (UE.Time.realtimeSinceStartup - start) * 1000, differ, ids
end

function probes.S6()
  local id, level = phigrospp.selected()
  local found, size, ms, differ, ids = scan(id, level)
  local again, name = phigrospp.selected()
  say("S6", found and again == id and name == level and differ > 0,
    "%d rows read in %.1f ms, %d change of song, selected %s %s found at %s %s, back to %s %s", size, ms, differ, id, level,
    found and found[1], found and found[2], again, name)
  print("SPIKE S6 .. first ids " .. table.concat(ids, " ", 1, math.min(8, #ids)))
end

function probes.S6pick(id, level)
  local s, found = selector(), scan(id, level)
  if not found then return say("S6", false, "no %s %s here", id, level) end
  local info = song(id)
  s.nowSong, s.nowLevel = found[1], found[2]
  s.songName.text, s.artist.text, s.illustratorText.text = info.name, info.composer, info.illustrator
  s:SetLevel(found[2])
  after(1, function()
    local now_, name = phigrospp.selected()
    say("S6", now_ == id and name == level, "asked for %s %s, selected %s %s, locked %s, title %s", id, level, now_, name,
      s.locked.activeSelf, s.songName.text)
  end)
end

on("song", function(chart) say("S6", "..", "playing %s %s", chart.id, chart.difficulty) end)

-- S7: the list asleep ----------------------------------------------------------------------------------------------

function probes.S7(awake)
  selector().enabled = awake == true
  say("S7", "..", "list %s, song %s, locked %s", awake and "awake" or "asleep", selector().nowSong, selector().locked.activeSelf)
end

-- S8: the song list's own Settings under a hole --------------------------------------------------------------------

function probes.S8() hole("S8", phigrospp.find(selector().topBar, "Setting"), 1100, 500, 160, 120) end
function probes.S8state() say("S8", "..", "in %s, chapter %s, selected %s", scene(), CS.GameInformation.nowChapterCode, phigrospp.selected()) end

-- S9: the favourites' star -----------------------------------------------------------------------------------------

function probes.S9()
  local stars = named("phigrospp-favourite-star")
  if not stars[1] then return say("S9", false, "no star") end
  local image = stars[1]:GetComponent(UE.UI.Image)
  local c = image.color
  say("S9", "..", "star %s %s %s %s, is the outline %s, on %s, %s", c.r, c.g, c.b, c.a, image.sprite == ui.icon("star"),
    image.gameObject.activeInHierarchy, path(stars[1].parent))
end

-- S10: a long list that only has the rows in sight -----------------------------------------------------------------

local ROWS, ROW = 1200, 136
local function list(covers)
  local canvas = over("list", 3, true)
  local font, ids, rows = ui.menuFont(), songs(), {}
  for i = 0, 9 do
    local bar = ui.bar(canvas, "spike-row", { 0, 0 }, { 900, 128 }, { 1, 1, 1, 0.08 })
    rows[i] = { t = bar.transform, text = ui.text(bar.transform, "spike-text", font, { 260, 64 }, { 0, 0 }, 36, 3) }
  end
  local y, seen = 0, {}
  return function()
    y = (y + 2400 * UE.Time.unscaledDeltaTime) % (ROWS * ROW - 1080)
    local first = y // ROW
    for i = first, first + 9 do
      local slot = math.tointeger(i % 10)
      local row, top = rows[slot], i * ROW - y
      row.t.anchoredPosition = { 700 - top * SLOPE, 1080 - top }
      if seen[slot] ~= i then
        seen[slot] = i
        local s = ids[math.tointeger(i % #ids) + 1]
        row.text.text = s.name
        if covers then
          if row.cover then UE.Object.Destroy(row.cover.gameObject) end
          row.cover = ui.cover(row.t, "spike-cover", { 0, 128 }, { 220, 128 }, s.id)
        end
      end
    end
  end
end

function probes.S10()
  watch = list(false)
  time("S10", 8, "words only", function()
    clear()
    watch = list(true)
    time("S10", 8, "with covers", clear)
  end)
end

-- S11: is a page of Phigros++ told ---------------------------------------------------------------------------------

function probes.S11() say("S11", "..", "paging %s, dialog %s", ui.paging(), il2cpp.alive(ui.dialog)) end

-- S12: the game's own popup under or over us -----------------------------------------------------------------------

function probes.S12()
  local canvas = over("under", 3, false)
  local shade = block(canvas, 0, 0, width() / 2, 1080, { 0.8, 0.1, 0.1, 0.6 })
  shade.raycastTarget = false
  say("S12", "..", "the left half is red. open the popup and see whether it's over the red")
end

-- S13: the moving backgrounds --------------------------------------------------------------------------------------

local function skies()
  local s = selector()
  local out = { Lights = named("Particle System")[1], Grid = named("TriGrid")[1] }
  if s then
    pcall(function() out["Special grid"] = s.specialTriGrid and s.specialTriGrid.transform end)
    pcall(function() out.Normal = s.normalTriGrid and s.normalTriGrid.transform end)
  end
  return out
end

function probes.S13()
  for _, name in ipairs({ "Lights", "Grid", "Special grid", "Normal" }) do
    local t = skies()[name]
    if not il2cpp.alive(t) then
      say("S13", false, "%s: none in %s", name, scene())
    else
      local canvas = t:GetComponentInParent(il2cpp.typeof(UE.Canvas))
      local graphic, renderer = t:GetComponent(UE.UI.Graphic), t:GetComponent(UE.Renderer)
      local material = graphic and graphic.material or renderer and renderer.sharedMaterial
      local extra = t:GetComponent(CS.ConditionalObject)
      say("S13", true, "%s: %s, on %s / %s, layer %s, alpha %s, canvas %s order %s, shader %s, order %s, size %s x %s, conditional %s",
        name, path(t), t.gameObject.activeSelf, t.gameObject.activeInHierarchy, t.gameObject.layer, graphic and graphic.color.a,
        canvas and canvas.name, canvas and canvas.sortingOrder, material and material.shader.name, renderer and renderer.sortingOrder,
        graphic and t.rect.m_Width, graphic and t.rect.m_Height, extra ~= nil)
    end
  end
end

-- S14 and S15: copies of them between two canvases of ours ---------------------------------------------------------

local kept -- the special grid's copy, which has to outlive its scene
local function sky(name)
  local original = skies()[name]
  if not il2cpp.alive(original) then return end
  local below, canvas = over("below", 1, false)
  block(below, 0, 0, width(), 1080, { 0.08, 0.12, 0.25, 1 }).raycastTarget = false
  local above = over("above", 3, true)
  block(above, 300, 300, 500, 300, { 0.6, 0.2, 0.2, 1 })
  local on_ = original.gameObject.activeSelf
  if on_ then original.gameObject:SetActive(false) end -- a copy of one that's on would run its scripts at once
  local copy = UE.Object.Instantiate(original.gameObject)
  if on_ then original.gameObject:SetActive(true) end
  made[#made + 1] = copy
  local conditional = copy:GetComponent(CS.ConditionalObject)
  if conditional then UE.Object.DestroyImmediate(conditional) end
  local renderer = copy:GetComponent(UE.ParticleSystemRenderer)
  if renderer then
    renderer.sortingLayerID, renderer.sortingOrder = canvas.sortingLayerID, canvas.sortingOrder + 1
    copy.transform.position, copy.transform.localScale = original.position, original.lossyScale
  else
    copy.transform:SetParent(below, false)
  end
  copy:SetActive(true)
  return copy
end

function probes.S14(name)
  local copy = sky(name or "Grid")
  say("S14", copy ~= nil, "%s: a copy over dark blue, under a red block. take a screenshot", name or "Grid")
  if copy then time("S16", 5, "with a copy of " .. (name or "Grid")) end
end

function probes.S15()
  local copy = sky("Special grid")
  if not copy then return say("S15", false, "no special grid in %s", scene()) end
  local graphic = copy:GetComponent(UE.UI.Graphic)
  if graphic then
    local c = graphic.color
    graphic.color = { c.r, c.g, c.b, 1 }
  end
  say("S15", true, "special grid's copy shows, take a screenshot. then S15keep, and S15kept in the chapters")
end

function probes.S15keep()
  local original = skies()["Special grid"]
  local copy = UE.Object.Instantiate(original.gameObject)
  copy:SetActive(false)
  UE.Object.DontDestroyOnLoad(copy)
  kept = copy
  say("S15", "..", "kept a copy")
end

function probes.S15kept()
  if not il2cpp.alive(kept) then return say("S15", false, "the copy died with its scene") end
  local below = over("below", 1, false)
  block(below, 0, 0, width(), 1080, { 0.08, 0.12, 0.25, 1 })
  kept.transform:SetParent(below, false)
  kept:SetActive(true)
  say("S15", true, "the copy lives in %s, take a screenshot", scene())
end

-- S16: what a background costs while the list scrolls --------------------------------------------------------------

function probes.S16(name)
  if name and not sky(name) then return say("S16", false, "no %s", name) end
  watch = list(true)
  time("S16", 8, "the list over " .. (name or "nothing"), clear)
end

probes.clear = clear

on("spike", function(id, ...)
  if not id:find("state$") and id ~= "S7" and id ~= "S11" and id ~= "S15keep" then clear() end
  local ok, e = xpcall(probes[id], debug.traceback, ...)
  if not ok then say(id, false, "%s", e) end
end)

on("update", function() if watch then watch() end end)

print("SPIKE ready in " .. tostring(scene()))
