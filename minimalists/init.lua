-- Phigros for Minimalists: a quieter main menu and a song list that finds songs. it draws its own screens over the
-- game's and leaves those as they are, so that anything going wrong ends with the game's own screen
local metrics = require("logic.metrics")
local memory = require("logic.memory")
local report = require("game.report")
local backdrop = require("game.backdrop")
local stage = require("game.stage")
local songs = require("game.songs")
local Menu, Songs = require("ui.menu"), require("ui.songs")

local UE = CS.UnityEngine
local TAB = { tab = "Minimal menu" }
local FILE = phigrospp.root .. "/memory.txt"

local newMenu = setting("New menu", true, TAB)
local newSongs = setting("New song list", true, TAB)
local size = setting("Size", "Auto", { "Auto", "S", "M", "L", tab = "Minimal menu" })
local sky = setting("Background", "Same as game", {
  "Same as game", "Lights", "Grid", "Special grid", "None", tab = "Minimal menu" })
button("Share a report", function() phigrospp.share(report.last()) end, TAB)

local app = { version = "0.1.0-alpha.1", session = { broken = {} }, fault = report.fault }
do
  local ok, text = pcall(function() return phigrospp.exists(FILE) and phigrospp.read(FILE) or "" end)
  app.mem = memory.read(ok and text or "")
end

function app.save() pcall(phigrospp.write, FILE, memory.write(app.mem)) end

function app.size()
  local area = UE.Screen.safeArea
  local W, H = UE.Screen.width, UE.Screen.height
  return metrics.of({ width = W, height = H, dpi = UE.Screen.dpi, left = area.m_XMin, right = W - area.m_XMin - area.m_Width },
    size(), CS.SettingItemsManager.InverseSlope)
end

function app.sky(kind) return sky(kind) end

local current, wants, shown, since -- the screen there is, the one to open, what on("songs") told, and when it was asked
local link -- the button back to the new menu

local function shut()
  local s = current
  current = nil
  if s then pcall(s.close, s) end
  local left = stage.current()
  if left then pcall(left.close, left) end
end

-- runs what's a screen's. when it fails, that screen is the game's own again until the mod is loaded anew
function app.guard(where, fn, ...)
  local ok, problem = xpcall(fn, debug.traceback, ...)
  if ok then return true end
  report.fault(where, problem)
  link = nil
  shut()
  if not app.session.broken[where] then
    app.session.broken[where] = true
    toast("Minimal menu hit a problem, showing the original screen")
  end
  pcall(report.write, app)
  return false
end

local function back()
  app.session.classic, link = false, nil
  shut()
  wants, since = "menu", now()
end

-- leaves the chapter screen to the game, with a button to come back
function app.classic(why)
  app.session.classic = true
  shut()
  if why then toast(why) end
  local s = stage.open("link", app)
  local m = s.m
  local px = metrics.px
  local r = { x = m.left + px(m, 18), y = 1080 - px(m, 74), w = px(m, 118), h = px(m, 60) }
  s:box(s.root, r, { 0.024, 0.031, 0.051, 0.8 })
  s:words(s.root, r.x + r.w / 2, r.y + r.h / 2, px(m, 18), "New menu", nil, "c", r.w - px(m, 8), true)
  s:tap(s:box(s.root, r, { 0, 0, 0, 0 }), back)
  link = s
end

on("scene", function(name)
  current, wants, shown, link, app.started = nil, nil, nil, nil, nil
  backdrop.now = nil
  if name == "ChapterSelector" and newMenu() and not app.session.broken.menu then
    if app.session.classic then app.guard("link", app.classic) else wants, since = "menu", now() end
  end
end)

on("songs", function(screen)
  if scene() ~= "SongSelector" then return end -- chapter 8 has its own
  shown = screen
  if newSongs() and not app.session.classic and not app.session.broken.songs
    and CS.GameInformation.nowChapterCode ~= "FanCharts" then
    wants, since = "songs", now()
  end
end)

local function open()
  if wants == "menu" then
    if now() - since < 0.05 then return end -- the buttons of mods are made as the scene opens
    wants = nil
    app.guard("menu", function()
      backdrop.look()
      current = Menu.open(app)
    end)
  elseif wants == "songs" then
    if not songs.alive() then songs.open(shown) end
    if not songs.ready() then
      if now() - since > 20 then wants = nil end -- an empty list
      return
    end
    wants = nil
    app.guard("songs", function()
      backdrop.look()
      current = Songs.open(app)
    end)
  end
  if not wants then pcall(report.write, app) end
end

-- whether something of the game's or of Phigros++ is over the screen, that an overlay would hide
local asked, popup = 0, false
local function hidden()
  if now() - asked > 0.3 then
    asked = now()
    popup = UE.Object.FindObjectOfType(CS.ConfirmationPopup) ~= nil
  end
  return popup or phigrospp.ui.paging()
end

on("update", function()
  if wants then return open() end
  if app.started and now() - app.started > 5 and scene() == "SongSelector" then -- the chart didn't start
    app.started = nil
    wants, since = "songs", now()
    return
  end
  local s = current
  if not s then return end
  app.guard(s.s.name, function()
    if not s:alive() then
      current = nil
      return
    end
    local over = hidden()
    if over == s.s.on then s:cover(over) end
    if over then return end
    s:update()
    if current == s and UE.Input.GetKeyDown(27) and not il2cpp.alive(phigrospp.ui.dialog) then s:leave() end
  end)
end)

on("unload", shut)

on("setting", function(label)
  -- the settings are a scene of their own, the screens are made anew after it
  if label == "New menu" or label == "New song list" then app.session.broken, app.session.classic = {}, false end
end)

return app
