-- a list that scrolls up and down while its rows follow the game's slant. it only has a clipped view and how far it's
-- scrolled: what's in it is placed by whoever made it, with at()
local UE = CS.UnityEngine
local ui = phigrospp.ui
local report = require("game.report")
local scroll = {}

local Scroll = {}
Scroll.__index = Scroll

-- r is the leaning rect of what shows
function scroll.open(s, parent, r)
  local lean = r.h * s.m.slope
  local view = s:box(parent, { x = r.x - lean, y = r.y, w = r.w + lean, h = r.h }, { 0, 0, 0, 0 })
  view.raycastTarget = true
  view.gameObject:AddComponent(UE.UI.RectMask2D)
  local content = UE.GameObject("minimalists-content"):AddComponent(UE.RectTransform)
  content:SetParent(view.transform, false)
  content.anchorMin, content.anchorMax, content.pivot, content.sizeDelta = { 0, 1 }, { 1, 1 }, { 0, 1 }, { 0, 0 }
  content.anchoredPosition = { 0, 0 }
  local l = setmetatable({ view = view.transform, content = content, r = r, lean = lean, slope = s.m.slope, height = 0 }, Scroll)
  l.rows = ui.group(view.transform, "minimalists-rows")
  l.bar = view.gameObject:AddComponent(UE.UI.ScrollRect)
  l.bar.viewport, l.bar.content, l.bar.horizontal = l.view, content, false
  return l
end

-- how high what's in it is
function Scroll:tall(height)
  self.height = height
  self.content.sizeDelta = { 0, math.max(height, self.r.h) }
end

function Scroll:most() return math.max(0, self.height - self.r.h) end

function Scroll:y() return self.content.anchoredPosition.y end

function Scroll:to(y)
  report.soft("stopping a scroll", function() self.bar.velocity = { 0, 0 } end)
  self.content.anchoredPosition = { 0, math.max(0, math.min(self:most(), y)) }
end

-- the place in rows of what's at x, top along the slant
function Scroll:at(x, top)
  local y = top - self:y()
  return { x + self.lean - y * self.slope, self.r.h - y }
end

return scroll
