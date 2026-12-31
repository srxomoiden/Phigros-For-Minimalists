-- every chart the lists can show, with the player's best on it, its grade, and what it would take to raise their RKS
local charts = {}

local SHOWN = { "EZ", "HD", "IN", "AT" } -- the game's own list has no Legacy either
local GRADES = { { 960000, "V" }, { 920000, "S" }, { 880000, "A" }, { 820000, "B" }, { 700000, "C" } }
local BEST = 27 -- how many charts the RKS counts
local STEP = 0.3 -- what a chart has to gain for the RKS, an average of 30, to go up by 0.01

function charts.worth(constant, accuracy)
  if accuracy < 70 then return 0 end
  return constant * ((accuracy - 55) / 45) ^ 2
end

local function grade(record)
  if not record then return end
  if record.score >= 1000000 then return "φ" end
  if record.fc then return "V" end
  for _, g in ipairs(GRADES) do if record.score >= g[1] then return g[2] end end
  return "F"
end

-- songs and records are songs() and records(), ids the songs to list (every one if nil), other(id) gives a song that
-- isn't in songs, one of a mod. also returns the ids that are nowhere
function charts.build(songs, records, ids, other)
  local best = {}
  for _, r in ipairs(records) do best[r.id .. "/" .. r.difficulty] = r end

  -- the RKS is of the whole game, whatever is listed
  local byId, worths = {}, {}
  for _, s in ipairs(songs) do
    byId[s.id] = s
    for _, d in ipairs(SHOWN) do
      local chart, record = s.charts[d], best[s.id .. "/" .. d]
      local worth = chart and record and charts.worth(chart.constant, record.accuracy) or 0
      if worth > 0 then worths[#worths + 1] = worth end
    end
  end
  table.sort(worths, function(a, b) return a > b end)
  local last = worths[BEST] or 0

  local list, missing = {}, {}
  local function add(s)
    for _, d in ipairs(SHOWN) do
      local chart = s.charts[d]
      if chart then
        local key = s.id .. "/" .. d
        local record = best[key]
        local worth = record and charts.worth(chart.constant, record.accuracy) or 0
        local need = math.max(70, 55 + 45 * math.sqrt((math.max(worth, last) + STEP) / chart.constant))
        list[#list + 1] = {
          key = key, id = s.id, name = s.name, composer = s.composer, difficulty = d,
          constant = chart.constant, level = math.floor(chart.constant),
          record = record and { score = record.score, accuracy = record.accuracy, fc = record.fc } or nil,
          grade = grade(record), need = need,
          raises = need <= 100 and (not record or record.accuracy < need),
        }
      end
    end
  end
  if ids then
    for _, id in ipairs(ids) do
      local s = byId[id] or other and other(id)
      if s then add(s) else missing[#missing + 1] = id end
    end
  else
    for _, s in ipairs(songs) do add(s) end
  end
  return list, missing
end

return charts
