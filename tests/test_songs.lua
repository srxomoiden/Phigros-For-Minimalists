local fake = require("fake")
local app = require("init")
local icons = require("ui.icons")
local function open(o) app.session.view, app.session.preset = nil, nil; fake.list(o or { code = "AllSong" }); fake.step(0.5) end
local function clean() T.eq(fake.faults, {}); T.eq(fake.toasts, {}) end
local function press(...) for _, t in ipairs({ ... }) do fake.tapText(t) end end
local function forget() app.mem.sort, app.mem.difficulty, app.mem.stars, fake.stars = "level", "IN", {}, {} end
local function reach(t) -- whether a finger gets to a real button
  for x = 20, 2320, 20 do for y = 10, 1070, 20 do local b = fake.under(x, y); if b and b.transform == t then return x, y end end end
end
local function real(name)
  if name == "star" then return fake.star.transform.parent end
  local t = CS.UnityEngine.GameObject.Find("Mirror").transform
  while t do
    if t:Find("Text"):GetComponent(CS.UnityEngine.UI.Text).text == name then return t:Find("Button") end
    t = t:Find("phigrospp-switch")
  end
end

T.test("the list opens on the chart the game had, over the whole of the game's screen", function()
  forget(); open(); clean()
  for _, w in ipairs({ "Filter", "By level", "Play", "Mirror", "Practice", "Modifiers", "RKS 13.540" }) do T.ok(fake.has(w), w) end
  T.ok(app.session.songs)
end)
T.test("a row tapped is the chart the game has", function()
  forget(); open(); press("beta"); T.ok(fake.really():find("^B.0/")); T.ok(fake.has("beta")); clean()
end)
T.test("Play starts that chart, once, with the game's list awake and the mod's screen gone", function()
  forget(); open(); press("beta"); fake.log = {}; local chart = fake.really()
  press("Play"); T.eq(fake.log, { "start " .. chart }); T.eq(fake.screens(), 0); T.ok(fake.selector.enabled); clean()
end)
T.test("while it starts nothing comes over it, however long that takes", function()
  fake.step(9); T.eq(fake.screens(), 0); T.ok(fake.selector.enabled)
end)
T.test("a chart that doesn't start brings the list back", function()
  forget(); open(); fake.declined = true; press("Play"); fake.declined = nil; T.eq(fake.screens(), 0); fake.step(2.5); T.ok(fake.has("Filter")); clean()
end)
T.test("one that Phigros++ starts itself isn't covered, before the list opened or after", function()
  forget(); app.session.view = nil; fake.list({ code = "AllSong" }); fake.selector.startAnimation:SetActive(true); fake.step(3); T.eq(fake.screens(), 0)
  open(); fake.selector.onStart = true; fake.step(0.1); T.eq(fake.screens(), 0); T.ok(fake.selector.enabled); clean()
end)
T.test("the game's list is awake until the player touches the new one, as the loading screen waits for it", function()
  forget(); open(); fake.step(3); T.ok(fake.selector.enabled); press("beta"); T.eq(fake.selector.enabled, false); T.ok(fake.really():find("^B.0/")); clean()
end)
T.test("a dialog's Back closes the dialog alone", function()
  forget(); open(); fake.dialog = CS.UnityEngine.GameObject("d"); fake.step(0.1); fake.log = {}
  fake.key(27); T.eq(fake.log, {}); fake.step(0.5); fake.key(27); T.eq(fake.log, { "back" })
end)
T.test("a chapter of songs from a mod keeps the game's list, quietly; a mixed one lists them", function()
  fake.custom["Z.0"] = { id = "Z.0", name = "Mine", composer = "Me", illustrator = "I", charts = { IN = { constant = 12 } } }
  forget(); open({ code = "Editor", songs = { "Z.0" } }); T.eq(fake.screens(), 0); T.eq(app.session.broken, {}); clean()
  open({ code = "AllSong", songs = { "A.0", "Z.0" } }); T.ok(fake.has("Mine")); press("Mine"); T.eq(fake.really(), "Z.0/IN"); fake.custom = {}; clean()
end)
T.test("Play starts the chart shown although the game sorted its list again", function()
  for _, drift in ipairs({ false, true }) do
    fake.resort, fake.drift = true, drift
    for _, name in ipairs({ "beta", "Alpha", "黒い" }) do
      forget(); open(); press("By level"); press(name); fake.log = {}
      local id = ({ beta = "B.0", Alpha = "A.0", ["黒い"] = "E.0" })[name]
      press("Play"); T.eq(#fake.log, 1); T.ok(fake.log[1]:find("start " .. id, 1, true), fake.log[1])
    end
  end
  fake.resort, fake.drift = nil, nil; clean()
end)
T.test("records are asked again only after a song", function()
  forget(); fake.leave("Level"); open(); local n = fake.asked_records
  fake.menu(); fake.step(0.2); open(); T.eq(fake.asked_records, n); fake.leave("Level"); open(); T.eq(fake.asked_records, n + 1)
end)
T.test("every row and difficulty picks its own chart, also when the game sorts its list again", function()
  for _, resort in ipairs({ false, true }) do for _, drift in ipairs({ false, true }) do
    fake.resort, fake.drift = resort, drift
    forget(); open()
    local screen = require("ui.songs")
    for _, s in ipairs(fake.songs) do for _, d in ipairs({ "EZ", "HD", "IN", "AT" }) do if s.charts[d] then
      local ok = require("game.songs").pick(s.id .. "/" .. d)
      fake.step(); if fake.really() ~= s.id .. "/" .. d then require("game.songs").pick(s.id .. "/" .. d); fake.step() end
      T.ok(ok, s.id .. d); T.eq(fake.really(), s.id .. "/" .. d) end
    end end
  end end
  fake.resort, fake.drift = nil, nil; clean()
end)
T.test("a chart the list hasn't got isn't picked and nothing moves", function()
  forget(); open({ code = "Legacy" }); local was = fake.really()
  T.eq(require("game.songs").pick("B.0/IN"), false); T.eq(fake.really(), was)
end)
T.test("the switches, the buttons beside Play and the star are the real ones", function()
  forget(); open()
  for _, name in ipairs({ "Mirror", "Practice", "Modifiers" }) do
    local x, y = reach(real(name)); T.ok(x, name); fake.tap(x, y); T.eq(fake.taps[name], 1)
  end
  press("Autoplay"); T.eq(fake.taps.Autoplay, 1); press("Replays"); T.eq(fake.taps.Replays, 1)
  for _, t in ipairs(fake.sideButtons) do T.ok(reach(t)) end -- the one of a mod nobody knows too
  local id = fake.really():match("^[^/]+")
  local x, y = reach(real("star")); T.ok(x, "star"); fake.tap(x, y); fake.step(1)
  T.ok(fake.stars[id]); T.ok(app.mem.stars[id]); T.ok(fake.files["data/memory.txt"]:find(id, 1, true)); clean()
end)
T.test("no tap gets to anything else of the game's", function()
  forget(); open()
  local fine = { ["minimalists-songs"] = true }
  for x = 5, 2335, 45 do for y = 5, 1075, 35 do
    local b = fake.under(x, y)
    if b then
      local top = b.transform
      while top.parent do top = top.parent end
      local n = b.transform.name
      T.ok(fine[top.name] or n == "Button" or n == "phigrospp-Play" or n == "phigrospp-favourite-chip", ("%d %d: %s"):format(x, y, n))
    end
  end end
end)
T.test("sorting goes level, name, grade", function()
  forget(); open(); press("By level"); T.ok(fake.has("By name")); press("By name"); T.ok(fake.has("By grade")); press("By grade"); T.ok(fake.has("By level")); clean()
end)
T.test("filter: a difficulty, a condition, chips, clear all, close", function()
  forget(); open(); press("Filter"); T.ok(fake.has("Not played")); press("AT")
  local n = 0
  for _, t in ipairs(fake.texts()) do if t:find("^Show ") then n = t end end
  T.eq(n, "Show 1"); press("Show 1"); T.ok(not fake.has("Show 1")); T.ok(fake.has("beta")); T.ok(not fake.has("Alpha"))
  press("AT"); T.ok(fake.has("Alpha"))
  press("Filter", "No FC", "Not played", "Clear all"); fake.key(27); T.ok(fake.has("Filter") and not fake.has("Close")); clean()
end)
T.test("a filter nothing matches says so, Play does nothing, Clear all brings them back", function()
  forget(); open({ code = "Legacy" }); press("Starred"); T.ok(fake.has("Nothing matches these filters.")); fake.log = {}
  press("Play"); T.eq(fake.log, {}); press("Clear all"); T.ok(fake.has("Alpha")); clean()
end)
T.test("search finds, says when it doesn't, and goes away", function()
  forget(); open(); fake.typed = "beta"; fake.tapIcon(icons.search); T.ok(fake.has("beta")); T.ok(not fake.has("Alpha"))
  fake.typed = "zzzz"; fake.tapIcon(icons.search); T.eq(fake.asked, "beta"); T.ok(fake.has("No song or artist has that in its name."))
  fake.key(27); T.ok(fake.has("Alpha")); fake.typed = nil; fake.tapIcon(icons.search); T.ok(fake.has("Alpha")); clean()
end)
T.test("a song of another chapter opens All songs on it", function()
  forget(); open({ code = "Legacy" }); fake.typed = "beta"; fake.tapIcon(icons.search); fake.log = {}; press("beta")
  T.eq(fake.log, { "load SongSelector" }); T.eq(fake.information.nowChapterCode, "AllSong")
  fake.list({}); fake.step(0.5); T.ok(fake.really():find("^B.0/")); clean()
end)
T.test("Random picks another chart of the list", function()
  forget(); open(); local was = fake.really(); fake.tapIcon(icons.random); T.ok(fake.really() ~= was); clean()
end)
T.test("a locked chart isn't started", function()
  forget(); fake.locks["B.0"] = true; open(); press("beta"); T.ok(not fake.has("Play")); T.ok(fake.selector.locked.activeSelf)
  fake.log = {}; for x = 1700, 2300, 60 do fake.tap(x, 1000) end
  T.eq(fake.log, {}); T.ok(#fake.toasts > 0); fake.locks, fake.toasts = {}, {}
end)
T.test("Back and Settings are the game's; Back closes the filter first", function()
  forget(); open(); press("Filter"); fake.log = {}; fake.key(27); T.eq(fake.log, {}); fake.key(27); T.eq(fake.log, { "back" })
  open(); fake.log = {}; local gear = CS.UnityEngine; press("Library"); T.eq(fake.log, { "back" })
end)
T.test("the place in the list is kept through a chart", function()
  forget(); open(); press("Alpha"); local was = fake.really(); fake.list({ code = "AllSong" }); fake.step(0.5); T.eq(fake.really(), was); clean()
end)
T.test("without Favourites there's no star, a new switch is drawn, a dialog hides it", function()
  forget(); open({ code = "AllSong", noFavourites = true }); fake.addSwitch("Extra"); fake.step(1); T.ok(fake.has("Extra")); T.ok(reach(real("Extra")))
  local at = fake.box(real("Extra")); fake.paging = true; fake.step(0.5); T.eq(fake.screens(), 0); fake.paging = nil; fake.step(0.5); T.ok(fake.has("Filter")); clean()
end)
T.test("Starred, fan charts and the old menu", function()
  forget(); app.mem.stars["A.0"] = true; app.session.preset = { filter = { difficulties = {}, starred = true }, starred = true }
  app.session.view = nil; fake.list({ code = "AllSong" }); fake.step(0.5); T.ok(fake.has("Starred")); T.ok(fake.has("Alpha")); T.ok(not fake.has("beta"))
  open({ code = "FanCharts", songs = { "A.0" } }); T.eq(fake.screens(), 0)
  app.session.classic = true; open(); T.eq(fake.screens(), 0); app.session.classic = false; clean()
end)
T.test("each background shows on it, the game's own ones by its picture", function()
  for _, k in ipairs({ "Lights", "Grid", "Special grid", "None", "Same as game" }) do app.sky(k); open({ code = "AllSong", sky = "Special grid" }); fake.step(0.1) end
  T.eq(require("game.backdrop").now, "Special grid"); clean()
end)
T.test("tablets and other phones: a chart is picked, filtered and started", function()
  for _, d in ipairs({ { 2732, 2048, 264 }, { 2000, 1200, 224 }, { 1920, 1080, 401 }, { 2520, 1080, 400, 120 }, { 1280, 720, 0 } }) do
    fake.W, fake.H, fake.dpi, fake.notch = d[1], d[2], d[3], d[4] or 0
    forget(); open(); T.ok(fake.has("Filter"), table.concat(d, " ")); press("beta"); press("Filter"); fake.tapText("AT", true)
    if fake.has("Close") then
      local x = reach(real("Mirror")); T.ok(x, "Mirror under the panel")
      press("Close")
    else press("Show 1") end
    T.eq(fake.really(), "B.0/AT"); fake.log = {}; press("Play"); T.eq(fake.log, { "start B.0/AT" })
  end
  fake.W, fake.H, fake.dpi, fake.notch = 2340, 1080, 476, 0; clean()
end)
T.test("a failure gives the game's list back, awake, with its buttons in place", function()
  forget(); open(); app.guard("songs", function() error("x") end); T.eq(fake.screens(), 0); T.ok(fake.selector.enabled); T.eq(#fake.toasts, 1)
  local b = fake.box(real("Mirror")); T.near(b[3] - b[1], 140, 0.01)
  app.session.broken, fake.toasts, fake.faults = {}, {}, {}
end)
T.test("a long list scrolls, the ruler goes to a level", function()
  local many, ids = {}, {}
  for i = 1, 300 do
    local id = "S" .. i .. ".0"
    many[i], ids[i] = { id = id, name = "Song " .. i, composer = "C", illustrator = "I", charts = { EZ = { level = 1, constant = 1 }, HD = { level = 7, constant = 7 }, IN = { level = 1 + i % 16, constant = 1 + i % 16 + 0.5 } } }, id
  end
  fake.songs = many; forget(); open({ code = "AllSong", songs = ids }); clean()
  local content = fake.everything("ScrollRect")[1].content
  content.anchoredPosition = { content.anchoredPosition.x, 9000 }; fake.step(0.1)
  T.ok(not fake.has("16")) ; clean()
  fake.reset()
end)
T.test("the ruler stays while the filter is open", function()
  app.session.broken, fake.faults = {}, {}
  forget(); open(); local n = 0
  local function ruler() n = 0; for _, t in ipairs(fake.texts()) do if t:find("^%d+ charts?$") then n = n + 1 end end return n end
  local was = ruler(); press("Filter"); T.eq(ruler(), was); press("Filter"); T.eq(ruler(), was); T.eq(was, 2)
end)
T.test("the cover goes from the top to the foot of the right side, on tablets too", function()
  for _, d in ipairs({ { 2340, 1080, 476 }, { 2732, 2048, 264 } }) do
    fake.W, fake.H, fake.dpi = d[1], d[2], d[3]; open()
    local tall
    for _, l in ipairs(fake.everything("AddressableImageLoader")) do
      if tostring(l.Code):find("^cover") then local b = fake.box(l.transform.parent); tall = b[4] - b[2] end
    end
    T.near(tall, d[2], 0.5)
  end
  fake.W, fake.H, fake.dpi = 2340, 1080, 476
end)
T.test("Back with a room or the friends open is theirs", function()
  app.session.broken, fake.faults = {}, {}
  forget(); open(); local view = fake.child(CS.UnityEngine.GameObject("phigrospp-room").transform, "phigrospp-room", 0, 0, 10, 10); fake.log = {}
  fake.key(27); T.eq(fake.log, {}); fake.kill(view.gameObject); fake.key(27); T.eq(fake.log, { "back" })
end)
T.test("both screens work on a game without the members nothing shows it has", function()
  app.session.broken, fake.faults, fake.toasts = {}, {}, {}
  fake.reset(); fake.menu(); forget(); fake.list({ code = "AllSong", sky = "Grid" }); fake.stripped = true
  app.sky("Grid"); app.mem.chapter = "Legacy"; fake.menu({ grid = true }); fake.step(0.5); T.ok(fake.has("Full menu")); press("Mods", "Rooms"); T.eq(fake.taps.users, 1)
  open(); T.ok(fake.has("Filter")); press("beta"); T.ok(fake.really():find("^B.0/")); fake.tap(300, 700); fake.log = {}; press("Play")
  T.eq(#fake.log, 1); T.eq(fake.toasts, {}); T.eq(app.session.broken, {})
  fake.stripped = nil; app.sky("Same as game"); fake.faults = {}
end)
T.test("words too long for their room get smaller, then are cut, and never leave it", function()
  local s = { W = 2340 }
  fake.songs = { { id = "L.0", name = ("Long name "):rep(12), composer = "C", illustrator = "I", charts = { IN = { constant = 12 } } } }
  forget(); open({ code = "AllSong", songs = { "L.0" } }); local n = 0
  for _, t in ipairs(fake.everything("Text")) do
    if t.name == "minimalists-words" and t.text:find("^Long") then n = n + 1; T.ok(t.preferredWidth <= t.transform.sizeDelta.x + 1, t.text); T.ok(t.text:find("…$")) end
  end
  T.ok(n >= 2); fake.reset()
end)
T.test("the real 1356x610 screen", function()
  fake.W, fake.H, fake.dpi = 1356, 610, 480; forget(); open(); T.ok(fake.has("Filter")); press("beta"); fake.log = {}; press("Play"); T.eq(#fake.log, 1)
  fake.menu(); fake.step(0.3); press("Mods", "Editor"); T.eq(fake.taps.pencil, 1); fake.W, fake.H, fake.dpi = 2340, 1080, 476; clean()
end)
T.test("buttons that can't be read leave the screens without them, not closed", function()
  app.session.broken, fake.faults, fake.toasts = {}, {}, {}
  local g = require("game.songs"); forget()
  fake.list({ code = "AllSong" }); fake.kill(CS.UnityEngine.GameObject.Find("Mirror")); fake.step(0.5)
  T.ok(fake.has("Filter")); T.ok(not fake.has("Mirror")); T.eq(g.switches(), {}); fake.settings["Share a report"](); clean()
  T.ok(fake.shared:find("without the switches"))
end)
