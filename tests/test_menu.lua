local fake = require("fake")
local app = require("init")
local function open(o) fake.menu(o); fake.step(0.2) end
local function clean() T.eq(fake.faults, {}); T.eq(fake.toasts, {}) end
local function press(...) for _, t in ipairs({ ... }) do fake.tapText(t) end end

T.test("the menu opens with its groups, the chapters of the first one and no fault", function()
  open(); clean()
  T.ok(fake.covered())
  for _, w in ipairs({ "Main story", "Side story", "Collab", "Artist", "Library", "Chapter 4", "2 songs", "Full menu", "Background", "Mods", "Settings" }) do T.ok(fake.has(w), w) end
end)
T.test("another strip opens, then a chapter: the game loads it once however often it's tapped", function()
  open(); press("Collab"); fake.step(0.4); T.ok(fake.has("Rizline")); T.ok(not fake.has("Chapter 4"))
  local x, y = fake.middle(fake.find("Rizline"))
  fake.tap(x, y); fake.tap(x, y)
  T.eq(fake.loaded, { "Rizline" }); T.eq(app.mem.chapter, "Rizline"); T.ok(fake.files["data/memory.txt"]:find("chapter Rizline"))
  clean()
end)
T.test("it opens again on the group of the last chapter", function() open(); T.ok(fake.has("Rizline")); T.ok(not fake.has("Chapter 4")) end)
T.test("a strip tapped while another opens wins", function()
  open(); press("Artist"); press("Main story"); fake.step(0.4); T.ok(fake.has("Chapter 4")); clean()
end)
T.test("a tap never reaches the game's cards, anywhere on the screen", function()
  open()
  for x = 5, 2335, 90 do for y = 5, 1075, 70 do
    local b = fake.under(x, y)
    if b then
      local t = b.transform
      while t.parent do t = t.parent end
      T.ok(t.name == "minimalists-menu", ("%d %d goes to %s"):format(x, y, b.transform.name))
    end
  end end
end)
T.test("Mods: a cell runs the real button and the panel closes, the buttons are back in place", function()
  open()
  local before = {}
  for i, t in ipairs(fake.tabs) do before[i] = fake.box(t) end
  press("Mods"); T.ok(fake.has("Rooms") and fake.has("Fan charts") and fake.has("Editor") and fake.has("Ranking"))
  for _, name in ipairs({ "Rooms", "Fan charts", "Editor", "Ranking" }) do
    if not fake.has(name) then press("Mods") end
    press(name)
    T.ok(not fake.has(name), name .. " still there")
  end
  T.eq(fake.taps, { users = 1, search = 1, pencil = 1, trophy = 1 })
  for i, t in ipairs(fake.tabs) do for k = 1, 4 do T.near(fake.box(t)[k], before[i][k], 0.01) end end
  clean()
end)
T.test("Mods closes on a tap beside it, on the button again and on Back", function()
  open()
  press("Mods"); fake.tap(40, 40); T.ok(not fake.has("Rooms"))
  press("Mods"); press("Mods"); T.ok(not fake.has("Rooms"))
  press("Mods"); fake.key(27); T.ok(not fake.has("Rooms")); T.ok(fake.covered())
end)
T.test("every button of 1, 6, 10 and 30 mods can be reached", function()
  for _, n in ipairs({ 1, 6, 10, 30 }) do
    local names = {}
    for i = 1, n do names[i] = "mod" .. i end
    open({ tabs = names }); press("Mods")
    for i, t in ipairs(fake.tabs) do
      local found
      for _ = 1, 12 do
        for x = 40, 2320, 20 do for y = 300, 910, 40 do
          local b = not found and fake.under(x, y)
          if b and b.transform == t then found = { x, y } end
        end end
        local more = nil
        for _, w in ipairs(fake.texts()) do if w:find("^More") then more = w end end
        if found or not more then break end
        press(more)
      end
      T.ok(found, ("button %d of %d"):format(i, n))
    end
  end
  clean()
end)
T.test("no mod, no Mods button; mods that load again are drawn again", function()
  open({ tabs = {} }); T.ok(not fake.has("Mods"))
  open(); press("Mods"); fake.setTabs({ "users" }); fake.step(1); T.ok(fake.has("Rooms") and not fake.has("Editor"))
  fake.setTabs({}); fake.step(1); T.ok(not fake.has("Rooms") and not fake.has("Mods")); clean()
end)
T.test("Full menu gives the game's screen back, New menu returns", function()
  open(); press("Full menu"); T.ok(fake.has("New menu")); T.ok(not fake.has("Full menu"))
  T.eq(fake.under(1000, 500), nil) -- nothing of the mod in the way
  fake.tap(100, 480); T.eq(fake.log[#fake.log], "card Legacy")
  T.ok(app.session.classic)
  open(); T.ok(fake.has("New menu")); press("New menu"); fake.step(0.2); T.ok(fake.covered() and not app.session.classic); clean()
end)
T.test("Settings is the game's", function() open(); press("Settings"); T.eq(fake.log[#fake.log], "settings") end)
T.test("Background changes it at once, stays open, and the setting follows", function()
  open(); press("Background"); T.ok(fake.has("Special grid") and fake.has("None"))
  press("None"); T.eq(fake.settings.Background, "None"); T.ok(fake.has("Special grid"))
  press("Grid"); T.eq(app.sky(), "Grid"); fake.step(0.5)
  press("Mods"); T.ok(not fake.has("Special grid") and fake.has("Rooms"))
  press("Background"); fake.key(27); T.ok(not fake.has("Special grid")); app.sky("Same as game"); fake.step(0.1); clean()
end)
T.test("Starred opens All songs with the filter on", function()
  open(); press("Library"); fake.step(0.4); press("Starred")
  T.eq(fake.loaded[#fake.loaded], "AllSong"); T.ok(app.session.preset.filter.starred); T.eq(app.mem.chapter, "Starred")
end)
T.test("a locked chapter isn't opened: the game's screen shows it", function()
  fake.reset(); fake.locks["D.0"] = true
  app.mem.chapter = "Legacy"; open(); press("Collab"); fake.step(0.4)
  local n = #fake.loaded
  press("Rizline"); T.eq(#fake.loaded, n); T.eq(fake.turned, 3); T.ok(fake.has("New menu")); T.eq(#fake.toasts, 1)
  fake.toasts, fake.locks, app.session.classic = {}, {}, false
end)
T.test("a card with a lock on it is locked, unless every card has one", function()
  fake.reset(); fake.chapters[4].lock = true
  open(); T.ok(app.session.chapters[4].locked and not app.session.chapters[1].locked)
  for _, c in ipairs(fake.chapters) do c.lock = true end
  open(); T.ok(not app.session.chapters[4].locked)
  fake.reset()
end)
T.test("a chapter the game doesn't go to ends with its own menu", function()
  open(); press("Main story"); fake.step(0.4); press("Legacy"); fake.step(7)
  T.ok(fake.has("New menu")); T.eq(#fake.toasts, 1); fake.toasts, app.session.classic = {}, false
end)
T.test("a chapter that fails to open ends with the game's menu too", function()
  fake.refuse = true; open(); press("Legacy"); fake.refuse = nil
  T.ok(fake.has("New menu")); T.eq(#fake.toasts, 1); fake.toasts, fake.faults, app.session.classic = {}, {}, false
end)
T.test("a chapter that can't be read is still listed, one the game hides isn't", function()
  fake.reset(); fake.chapters[1].broken = true; fake.chapters[5].hidden = true
  app.mem.chapter = "Chapter4"
  open(); T.ok(fake.has("Legacy")); T.ok(not fake.has("Artist")); clean(); fake.reset()
end)
T.test("tablets, narrow phones and phones with a notch open it without a fault", function()
  for _, d in ipairs({ { 2732, 2048, 264 }, { 2000, 1200, 224 }, { 1920, 1080, 401 }, { 2520, 1080, 400, 120 }, { 1280, 720, 0 } }) do
    fake.W, fake.H, fake.dpi, fake.notch = d[1], d[2], d[3], d[4] or 0
    app.mem.chapter = "Legacy"
    open(); T.ok(fake.covered()); press("Library"); fake.step(0.4); T.ok(fake.has("Starred"))
    press("Mods"); press("Rooms"); T.eq(fake.taps.users, 1); press("Background"); press("Lights"); fake.step(0.2)
  end
  fake.W, fake.H, fake.dpi, fake.notch = 2340, 1080, 476, 0; app.sky("Same as game"); clean()
end)
T.test("a dialog of the game hides it, then it's back", function()
  open(); local go = CS.UnityEngine.GameObject("ConfirmationPopup(Clone)"); fake.step(0.5)
  T.eq(fake.screens(), 0); fake.kill(go); fake.step(0.5); T.ok(fake.covered()); clean()
end)
T.test("a failure leaves the game's screen as it was, told once", function()
  open(); press("Mods")
  local tab, before = fake.tabs[1], nil
  press("Mods"); before = fake.box(tab); press("Mods")
  app.guard("menu", function() error("x") end); fake.step(0.1)
  T.eq(fake.screens(), 0); T.eq(#fake.toasts, 1); T.near(fake.box(tab)[1], before[1], 0.01)
  open(); T.eq(fake.screens(), 0); T.eq(#fake.toasts, 1)
  app.session.broken, fake.toasts, fake.faults = {}, {}, {}
end)
T.test("unloading the mod puts the real buttons back", function()
  open(); local before = fake.box(fake.tabs[1]); press("Mods"); fake.emit("unload"); fake.step(0.1)
  T.eq(fake.screens(), 0); T.near(fake.box(fake.tabs[1])[1], before[1], 0.01)
end)
T.test("the report tells the chapters and nothing of the player", function()
  open(); fake.settings["Share a report"](); T.ok(fake.shared:find("chapter Rizline = Rizline")); T.ok(not fake.shared:find("13.54"))
end)
T.test("a chapter without songs shows its own page: the menu waits under it and isn't given up", function()
  fake.reset(); fake.chapters[4].songs = {}; app.mem.chapter = "Rizline"; open(); press("Rizline"); fake.step(8)
  T.ok(fake.covered()); clean(); press("Mods"); T.ok(fake.has("Rooms")); fake.reset()
end)
T.test("a chapter that is only slow keeps the new screens", function()
  app.mem.chapter = "Legacy"; open(); press("Legacy"); fake.step(9); T.ok(fake.has("New menu")); fake.toasts = {}
  fake.list({ code = "Legacy" }); fake.step(0.5); T.ok(fake.has("Filter")); T.ok(not app.session.classic); clean()
end)
T.test("a game function that's missing leaves its screen to the game, not the mod broken", function()
  open(); fake.missing = true; press("Settings"); fake.missing = nil
  T.eq(app.session.broken, {}); T.ok(fake.has("New menu")); fake.toasts, fake.faults, app.session.classic = {}, {}, false
end)
