-- the filter panel over the right side of the song list: a bar for each level, the difficulties and the conditions
local browse = require("logic.browse")
local px = require("logic.metrics").px
local filter = {}

local ORDER = { { "unplayed", "nofc", "belowV" }, { "starred", "raises" } }

-- draws it in a group. r is the song list's layout, o = { all, filter, top, stars, count, change(filter), close() }
function filter.draw(s, group, r, o)
  local m, f = s.m, o.filter
  s:bar(group, r.sheet, { 0.063, 0.075, 0.094, m.tablet and 0.97 or 1 })
  s:zone(group, r.sheet, function() end, false) -- what's under it isn't to be tapped

  -- a part of a rect, i of n beside each other
  local function part(rect, i, n, gap)
    local w = (rect.w - (n - 1) * gap) / n
    return { x = rect.x + (i - 1) * (w + gap), y = rect.y, w = w, h = rect.h }
  end

  local bars = browse.bars(o.all, f, o.top, o.stars)
  local most, foot = 1, px(m, 30)
  for _, b in ipairs(bars) do most = math.max(most, b.count) end
  for i, b in ipairs(bars) do
    local all = part(r.bars, i, #bars, px(m, 4))
    local high = math.max(px(m, 4), (r.bars.h - foot - px(m, 8)) * math.sqrt(b.count / most))
    local y = r.bars.h - foot - high
    s:bar(group, { x = all.x - y * m.slope, y = all.y + y, w = all.w, h = high }, { 1, 1, 1, b.on and 1 or 0.28 })
    local low = r.bars.h - foot
    s:label(group, { x = all.x - low * m.slope, y = all.y + low, w = all.w, h = foot }, px(m, 17), b.label, nil, b.on)
    s:zone(group, all, function() o.change(browse.press(f, b)) end)
  end

  local function flip(change)
    local new = browse.without(f, "")
    change(new)
    o.change(new)
  end
  for i, d in ipairs({ "EZ", "HD", "IN", "AT" }) do
    s:key(group, part(r.picks[1], i, 4, px(m, 6)), px(m, 18), d, f.difficulties[d], function()
      flip(function(new) new.difficulties[d] = not f.difficulties[d] or nil end)
    end)
  end
  local labels = {}
  for _, c in ipairs(browse.CONDITIONS) do labels[c[1]] = c[2] end
  for row, keys in ipairs(ORDER) do
    for i, k in ipairs(keys) do
      s:key(group, part(r.picks[row + 1], i, #keys, px(m, 6)), px(m, 18), labels[k], f[k], function()
        flip(function(new) new[k] = not f[k] or nil end)
      end)
    end
  end

  if #browse.chips(f) > 0 then
    s:label(group, r.clear, px(m, 18), "Clear all")
    s:zone(group, r.clear, function() o.change(browse.empty()) end)
  end
  if m.tablet then
    s:label(group, r.close, px(m, 18), "Close", nil, true)
  else
    s:bar(group, r.close, { 1, 1, 1, 1 })
    s:label(group, r.close, px(m, 30), "Show " .. o.count, { 0, 0, 0, 1 }, true)
  end
  s:zone(group, r.close, o.close)
end

return filter
