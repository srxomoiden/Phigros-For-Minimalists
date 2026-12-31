-- the game's song list: which charts are in it, picking one, starting it, and the buttons on it
local UE = CS.UnityEngine
local catalog = require("logic.catalog")
local chapters = require("game.chapters")
local names = require("data.mods")
local stage, report = require("game.stage"), require("game.report")
local songs = {}

local LEVELS = { "EZ", "HD", "IN", "AT" }

local selector, screen, places

-- shown = what on("songs") tells
function songs.open(shown)
  selector, screen, places = UE.Object.FindObjectOfType(CS.SongSelector), shown, nil
end

function songs.alive() return selector ~= nil and il2cpp.alive(selector) end

-- the list fills in after its scene starts
function songs.ready() return songs.alive() and phigrospp.selected() ~= nil end

-- whether a chart is starting: the list stays on screen for some seconds of animation until the song loads
function songs.starting()
  if not songs.alive() then return false end
  local animation = report.soft("start animation", function() return selector.startAnimation end)
  return selector.onStart or animation ~= nil and il2cpp.alive(animation) and animation.activeSelf
end

function songs.canvas() return selector.topBar end

function songs.code() return CS.GameInformation.nowChapterCode end

function songs.current()
  local id, difficulty = phigrospp.selected()
  return id and id .. "/" .. difficulty or nil
end

-- the same, asked anew: phigrospp.selected() answers for the place it was last asked about, which the game may have
-- given to another song when it sorted its list
local function afresh()
  local song = selector.nowSong
  selector.nowSong = song == 0 and 1 or 0
  pcall(phigrospp.selected)
  selector.nowSong = song
  local ok, id, difficulty = pcall(phigrospp.selected)
  return ok and id and id .. "/" .. difficulty or nil
end

-- where each song is in the game's list, asked by going through it as its items don't tell
local function map()
  local song, level = selector.nowSong, selector.nowLevel
  local at, ids = {}, {}
  selector.nowLevel = 0
  for i = 0, selector.SongItems._size - 1 do
    selector.nowSong = i
    local ok, id = pcall(phigrospp.selected)
    if ok and id and not at[id] then at[id], ids[#ids + 1] = i, id end
  end
  selector.nowSong, selector.nowLevel = song, level
  places = at
  return ids
end

-- the ids of the songs in the list
function songs.ids() return map() end

-- whether the list has a song of the game: those a mod adds have no records here, a list of them alone stays the game's
function songs.known()
  local own = {}
  for _, s in ipairs(_G.songs()) do own[s.id] = true end
  for _, id in ipairs(map()) do if own[id] then return true end end
  return false
end

local function level(i, id, difficulty)
  selector.nowSong = i
  for l = 0, #LEVELS - 1 do
    selector.nowLevel = l
    local ok, got, name = pcall(phigrospp.selected)
    if ok and got == id and name == difficulty then return l end
  end
end

-- makes the game's list have a chart picked, whether it could. what was picked stays when it couldn't
function songs.pick(key)
  if songs.current() == key then return true end
  local id, difficulty = key:match("^(.*)/(%u+)$")
  local was, wasLevel = selector.nowSong, selector.nowLevel
  local i = places and places[id]
  local l = i and level(i, id, difficulty)
  if not l then -- the game sorted its list again
    map()
    i = places[id]
    l = i and level(i, id, difficulty)
  end
  if not l then
    selector.nowSong, selector.nowLevel = was, wasLevel
    return false
  end
  local info = selector.SongItems._items[i].songInfo
  -- the screen a song starts with shows the list's texts
  selector.songName.text, selector.artist.text = info.songsName, info.composer
  selector.illustratorText.text = info.illustrator
  selector:SetLevel(l) -- may sort the list again, nowSong follows the song
  if afresh() ~= key then
    map()
    i = places[id]
    if not (i and level(i, id, difficulty)) then
      selector.nowSong, selector.nowLevel = was, wasLevel
      return false
    end
  end
  -- the buttons beside Play show and hide with it
  local locked = songs.locked(key)
  if selector.locked.activeSelf ~= locked then selector.locked:SetActive(locked) end
  return true
end

function songs.locked(key)
  local id, difficulty = key:match("^(.*)/(%u+)$")
  return not phigrospp.unlocked(id, difficulty)
end

-- while it's covered the game's list doesn't read touches. Phigros++ turns it on again after a page
function songs.sleep(on)
  if songs.alive() and selector.enabled == on then selector.enabled = not on end
end

-- what the game's Play does, for the chart that's picked
function songs.start()
  selector.enabled = true
  selector:NormalStart()
end

function songs.back() selector:Back() end

function songs.settings() selector:Setting() end

-- opens the list of every song from this one
function songs.all()
  CS.GameInformation.nowChapterCode, CS.GameInformation.nextScene = "AllSong", "SongSelector"
  UE.SceneManagement.SceneManager.LoadScene("SongSelector")
end

local outline

-- the star over the cover: { real, on }, nil without Phigros++'s Favourites
function songs.star()
  local chip = selector.topBar.parent:Find("StartInfos/phigrospp-favourite/phigrospp-favourite-chip")
  local star = chip and chip:Find("phigrospp-favourite-star")
  if not star or not chip.gameObject.activeInHierarchy then return end
  outline = outline or phigrospp.ui.icon("star")
  return { real = chip, on = star:GetComponent(UE.UI.Image).sprite ~= outline }
end

-- the switches: the game's Mirror, then those of mods, each hanging on the one before. { { real, label, on } }
function songs.switches()
  local list, t = {}, screen.mirror
  while t do
    local back, text, after = t:Find("Button"), t:Find("Text"), nil
    if back and text then
      list[#list + 1] = { real = back, label = text:GetComponent(UE.UI.Text).text,
        on = back:GetComponent(CS.Lean.Gui.LeanPolygon).color.r > 0.5 }
    end
    for i = 0, t.childCount - 1 do
      local child = t:GetChild(i)
      if not after and child:Find("Button") then after = child end
    end
    t = after
  end
  return list
end

local icons

-- the buttons beside Play, the closest first: { { real, sprite, name } }
function songs.sides()
  icons = icons or chapters.icons(names.sides)
  local play, list = screen.play.transform, {}
  local row = play.parent
  for i = 0, row.childCount - 1 do
    local t = row:GetChild(i)
    local icon = t.name == "phigrospp-" .. play.name and t.gameObject.activeSelf and t:Find("phigrospp-icon")
    if icon then
      local sprite = icon:GetComponent(UE.UI.Image).sprite
      list[#list + 1] = { real = t, x = stage.x(t), sprite = sprite, name = catalog.name(names.sides, icons, sprite) }
    end
  end
  table.sort(list, function(a, b) return a.x > b.x end)
  return list
end

-- a screen can do without the buttons of others: when they can't be read it has none, and the report tells
for name, none in pairs({ switches = {}, sides = {}, star = false }) do
  local read = songs[name]
  songs[name] = function() return report.soft("the " .. name, read, none or nil) end
end

return songs
