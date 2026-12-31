-- what the mod remembers: over restarts in a file of its own, a line "name value" each, and while the game runs what
-- each song list was left on
local browse = require("logic.browse")
local memory = {}

local SORTS = { level = true, name = true, grade = true }
local DIFFICULTIES = { EZ = true, HD = true, IN = true, AT = true }

-- { chapter = the last one opened, sort, difficulty = the last one picked, stars = { song's id = true } }. a line it
-- doesn't know, or with a value there isn't, is left out
function memory.read(text)
  local mem = { sort = "level", stars = {}, difficulty = "IN" }
  for name, value in text:gmatch("(%l+) ([^\r\n]+)") do
    if name == "chapter" then mem.chapter = value
    elseif name == "sort" and SORTS[value] then mem.sort = value
    elseif name == "difficulty" and DIFFICULTIES[value] then mem.difficulty = value
    elseif name == "star" then mem.stars[value] = true end
  end
  return mem
end

function memory.write(mem)
  local lines = { "sort " .. mem.sort, "difficulty " .. mem.difficulty }
  if mem.chapter then lines[#lines + 1] = "chapter " .. mem.chapter end
  local stars = {}
  for id, on in pairs(mem.stars) do if on then stars[#stars + 1] = "star " .. id end end
  table.sort(stars)
  table.move(stars, 1, #stars, #lines + 1, lines)
  return table.concat(lines, "\n") .. "\n"
end

-- the song list of a chapter opens: back from a song to the same one, its filters, place and song are still there
function memory.enter(session, code)
  if not session.view or session.view.code ~= code then session.view = { code = code, filter = browse.empty() } end
  return session.view
end

return memory
