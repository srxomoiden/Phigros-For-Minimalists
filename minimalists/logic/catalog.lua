-- which group each chapter is in, and what the buttons other mods add are called
local catalog = {}

local ORDER = { "Main story", "Side story", "Collab", "Artist", "Library", "Other" }

-- the group a chapter's code or titles tell, by data/words.lua
function catalog.guess(words, ...)
  local texts = {}
  for i = 1, select("#", ...) do texts[#texts + 1] = (select(i, ...) or ""):lower() end
  for _, group in ipairs(words) do
    for _, pattern in ipairs(group[2]) do
      for _, text in ipairs(texts) do if text:find(pattern) then return group[1] end end
    end
  end
end

-- list = { { code, title, count, locked, art, group = the one guessed } } in the game's order, known = data/chapters.lua.
-- the groups that have a chapter, in ORDER
function catalog.group(list, known)
  local by = {}
  for at, c in ipairs(list) do
    local k = known[c.code] or {}
    local name = k.group or c.group or "Other"
    by[name] = by[name] or {}
    table.insert(by[name], {
      code = c.code, title = k.title or c.title, count = c.count, locked = c.locked, art = c.art,
      order = k.order or math.huge, at = at,
    })
  end
  local groups = {}
  for _, name in ipairs(ORDER) do
    local chapters = by[name]
    if chapters then
      table.sort(chapters, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        return a.at < b.at
      end)
      local after, all
      for i, c in ipairs(chapters) do
        if c.code == "AllSong" then after, all = after or i, c elseif c.code == "Single" then after = i end
      end
      -- All songs with the stars' filter on, a chapter for the player though not for the game
      if all then
        table.insert(chapters, after + 1, { code = "Starred", title = "Starred", locked = all.locked, art = all.art })
      end
      groups[#groups + 1] = { name = name, chapters = chapters }
    end
  end
  return groups
end

function catalog.where(groups, code)
  for g, group in ipairs(groups) do
    for i, c in ipairs(group.chapters) do if c.code == code then return g, i end end
  end
end

-- whether a chapter keeps the game's own song list: records() has nothing on fan charts, they'd all look never played
function catalog.classic(code) return code == "FanCharts" end

-- names = { icon's name = label }, icons = { icon's name = sprite }
function catalog.name(names, icons, sprite)
  for icon, name in pairs(names) do if icons[icon] == sprite then return name end end
end

return catalog
