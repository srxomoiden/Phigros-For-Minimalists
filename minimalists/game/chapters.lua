-- the game's chapter screen: its chapters, what opens one, and the buttons mods put beside Settings
local UE = CS.UnityEngine
local catalog = require("logic.catalog")
local words, known, names = require("data.words"), require("data.chapters"), require("data.mods")
local stage, report = require("game.stage"), require("game.report")
local chapters = {}

local LEVELS = { "EZ", "HD", "IN", "AT" }
local ART = "Assets/Tracks/#ChapterCover/%s%s.jpg"

local function selector() return UE.Object.FindObjectOfType(CS.ChapterSelector) end

local function plain(text) return (tostring(text or ""):gsub("<[^>]*>", ""):gsub("%s+", " "):match("^%s*(.-)%s*$")) end

-- the codes of a chapter's songs
function chapters.songs(chapter)
  local ids, items = {}, chapter.songInfo.songs
  for i = 0, items._size - 1 do ids[i + 1] = items._items[i].songsId end
  return ids
end

local function free(ids)
  for _, id in ipairs(ids) do
    for _, level in ipairs(LEVELS) do if phigrospp.unlocked(id, level) then return true end end
  end
  return #ids == 0
end

-- whether a card shows something named after a lock
local function barred(card)
  -- only an object takes a type here, a component doesn't
  local all = card.gameObject:GetComponentsInChildren(il2cpp.typeof(UE.Transform), true)
  for i = 0, #all - 1 do
    local name = all[i].name:lower()
    if name:find("lock") and not name:find("unlock") and all[i].gameObject.activeSelf then return true end
  end
  return false
end

-- { { code, title, count, locked, art, group } } in the game's order, with those that are on the game's screen
function chapters.read()
  local list, infos, locks = {}, selector()._chapterInfos, 0
  for i = 0, #infos - 1 do
    local info = infos[i]
    if il2cpp.alive(info) and info.gameObject.activeSelf then
      local code = info.chapterCode
      local c = { code = code, title = code, group = catalog.guess(words, code) }
      local ok, problem = pcall(function()
        local chapter = CS.GameInformation.main:GetChapterWithCode(code)
        if not chapter then return end
        local about, ids = chapter.songInfo, chapters.songs(chapter)
        local title, sub = plain(about.title), plain(about.subTitle)
        if title ~= "" then c.title = title end
        c.sub, c.count = sub, #ids
        c.group = catalog.guess(words, code, title, sub, plain(about.banner))
        c.locked = not free(ids)
      end)
      if not ok then c.problem = tostring(problem) end
      c.art = ART:format(code, "")
      c.barred = report.soft("locks of cards", function() return barred(info) end, false)
      if c.barred then locks = locks + 1 end
      list[#list + 1] = c
    end
  end
  -- a name every card has says nothing
  for _, c in ipairs(list) do c.locked = c.locked or c.barred and locks < #list end
  return list
end

function chapters.groups() return catalog.group(chapters.read(), known) end

-- the name of the group and the title a chapter has, for the song list
function chapters.about(code)
  local ok, chapter = pcall(function() return CS.GameInformation.main:GetChapterWithCode(code) end)
  local c = { code = code, title = code }
  if ok and chapter then
    local title, sub = plain(chapter.songInfo.title), plain(chapter.songInfo.subTitle)
    if title ~= "" then c.title = title end
    c.group = catalog.guess(words, code, title, sub, plain(chapter.songInfo.banner))
  end
  local group = catalog.group({ c }, known)[1]
  return group.name, group.chapters[1].title
end

-- blur is for a picture under others
function chapters.art(code, blur) return ART:format(code == "Starred" and "AllSong" or code, blur and "Blur" or "") end

-- goes on to the chapter's songs as the game does
function chapters.open(code) selector():LoadSongSelector(code) end

-- turns the game's own screen to a chapter, for the player to see what it asks for
function chapters.turn(code)
  local s = selector()
  for i = 0, #s._chapterInfos - 1 do
    if s._chapterInfos[i].chapterCode == code then return s:OpenChapter(i) end
  end
end

function chapters.settings() selector():Setting() end

function chapters.canvas()
  local settings = UE.GameObject.Find("Canvas/Settings")
  return settings and settings.transform
end

-- the icons Phigros++ gives by name -> its sprite, for the names there are
function chapters.icons(list)
  local icons = {}
  for name in pairs(list) do
    local ok, sprite = pcall(phigrospp.ui.icon, name)
    if ok then icons[name] = sprite end
  end
  return icons
end

local icons

-- the buttons mods put beside Settings, the closest first: { { real, sprite, name } }
function chapters.tabs()
  local settings = chapters.canvas()
  if not settings then return {} end
  icons = icons or chapters.icons(names.tabs)
  local tabs, row = {}, settings.parent
  for i = 0, row.childCount - 1 do
    local t = row:GetChild(i)
    if t.name == "phigrospp-Settings" and t.gameObject.activeInHierarchy then
      local image = t:Find("Image")
      local sprite = image and image:GetComponent(UE.UI.Image).sprite
      tabs[#tabs + 1] = { real = t, x = stage.x(t), sprite = sprite, name = catalog.name(names.tabs, icons, sprite) }
    end
  end
  table.sort(tabs, function(a, b) return a.x > b.x end)
  return tabs
end

-- a screen can do without the buttons of others: when they can't be read it has none, and the report tells
for name, none in pairs({ tabs = {} }) do
  local read = chapters[name]
  chapters[name] = function() return report.soft("the " .. name, read, none or nil) end
end

return chapters
