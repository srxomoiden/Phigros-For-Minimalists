-- the Background panel: a picture of each background, the one chosen has a line around it
local menu_layout = require("logic.menu_layout")
local backdrop = require("game.backdrop")
local px = require("logic.metrics").px
local ui = phigrospp.ui
local background = {}

-- draws it in a group. picked(kind) runs when one is tapped
function background.draw(s, group, choice, picked)
  local m = s.m
  local p = menu_layout.skies(m, #backdrop.KINDS)
  s:bar(group, p, { 0.063, 0.075, 0.094, 0.98 })
  for i, kind in ipairs(backdrop.KINDS) do
    local c = p.cells[i]
    local r = { x = p.x + c.x, y = p.y + c.y, w = c.w, h = c.h }
    local cell = s:bar(group, r, { 0.15, 0.17, 0.22, 1 })
    cell.gameObject:AddComponent(CS.UnityEngine.UI.Mask)
    local function dot(x, y, size)
      ui.rect(cell.transform, "minimalists-dot", { r.w * x, r.h * y }, { px(m, size), px(m, size) }, { 1, 1, 1, 0.4 }, { 0.5, 0.5 })
        .sprite = backdrop.disc()
    end
    local function line(x, turn, light)
      ui.rect(cell.transform, "minimalists-line", { r.w * x, r.h * 0.6 }, { px(m, 200), px(m, 1.5) }, { 1, 1, 1, light }, { 0.5, 0.5 })
        .transform.localEulerAngles = { 0, 0, turn }
    end
    if i <= 2 then
      dot(0.25, 0.6, 9); dot(0.45, 0.85, 7); dot(0.6, 0.55, 10); dot(0.8, 0.8, 18)
    elseif i <= 4 then
      for _, x in ipairs({ 0.1, 0.45, 0.8 }) do for _, turn in ipairs({ 0, 60, -60 }) do line(x, turn, i == 4 and 0.6 or 0.25) end end
    end
    local x = r.x + r.w / 2 - (r.h - px(m, 18)) * m.slope
    s:words(group, x, r.y + r.h - px(m, 18), px(m, 15), kind, nil, "c", r.w - px(m, 12), true)
    if kind == choice then s:outline(group, r, math.max(3, px(m, 2.5))) end
    s:zone(group, r, function() picked(kind) end)
  end
end

return background
