-- what the mod found on this device, for its author to put right what couldn't be tried without one. nothing of the
-- player's is in it: no name, no scores
local UE = CS.UnityEngine
local report = {}

local FILE = phigrospp.root .. "/report.txt"
local faults = {}
local softs = {}
local described = {} -- the classes told, once as it takes long

function report.fault(where, problem)
  problem = tostring(problem)
  print(("minimalists: %s: %s"):format(where, problem))
  if #faults < 6 then faults[#faults + 1] = where .. ": " .. problem:sub(1, 500) end
end

local told = {}

-- for what a build of the game may not have and the screens can do without: fn's answer, or other when it fails. it's
-- in the report once
function report.soft(name, fn, other)
  local ok, got = pcall(fn)
  if ok then return got end
  if not told[name] then
    told[name] = tostring(got):match("^[^\n]*"):sub(1, 220)
    softs[#softs + 1] = ("without %s: %s"):format(name, told[name])
  end
  return other
end

local function try(lines, name, fn)
  local ok, got = pcall(fn)
  lines[#lines + 1] = name .. ": " .. (ok and tostring(got) or "failed, " .. tostring(got):sub(1, 200))
end

-- called on each screen as it opens: what's there adds to the file
function report.write(app)
  local lines = {}
  try(lines, "mod", function() return app.version .. " on " .. tostring(phigrospp.version) .. " " .. tostring(phigrospp.app) .. " " .. tostring(phigrospp.platform) end)
  try(lines, "screen", function() return ("%dx%d, %.0f dpi, %s"):format(UE.Screen.width, UE.Screen.height, UE.Screen.dpi, app.size().tablet and "tablet" or "phone") end)
  if app.session.chapters then
    for _, c in ipairs(app.session.chapters) do
      lines[#lines + 1] = ("chapter %s = %s | %s | %s | %s songs%s%s%s"):format(c.code, c.title, c.sub or "", c.group or "?",
        c.count or "?", c.locked and ", locked" or "", c.barred and ", barred" or "", c.problem and " " .. c.problem:sub(1, 120) or "")
    end
  end
  for _, name in ipairs({ "SongSelectorItem", "ChapterInfo", "AddressableAudioSource" }) do
    if app.session.songs and not described[name] then
      described[name] = "?"
      try({}, name, function() described[name] = (il2cpp.describe(CS[name]):gsub("  [^\n]*%->[^\n]*\n?", ""):gsub("%s+", " "):sub(1, 900)) end)
    end
    if described[name] then lines[#lines + 1] = name .. ": " .. described[name] end
  end
  for _, f in ipairs(softs) do lines[#lines + 1] = f end
  for _, f in ipairs(faults) do lines[#lines + 1] = "FAULT " .. f end
  local text = table.concat(lines, "\n")
  pcall(phigrospp.write, FILE, text)
end

function report.last()
  local ok, text = pcall(function() return phigrospp.exists(FILE) and phigrospp.read(FILE) end)
  return ok and text or "Open the main menu and a song list first, then share again."
end

return report
