-- the moving backgrounds: the game's lights drawn again, and its two grids shown with their own picture. none of the
-- game's own is touched
local UE = CS.UnityEngine
local ui = phigrospp.ui
local report = require("game.report")
local backdrop = {}

backdrop.KINDS = { "Same as game", "Lights", "Grid", "Special grid", "None" }

local DOTS = 22
local held = {} -- Grid and Special grid = an object no scene takes away, which keeps the picture loaded
local dot

local function disc()
  dot = dot or phigrospp.sprite(64, function(x, y) return math.sqrt(x * x + y * y) - 30 end)
  return dot
end

backdrop.disc = disc

-- the moving part of the game's grid is in its material
local function dress(image, from)
  report.soft("material of the grid", function() image.material = from.material end)
  report.soft("kind of the grid", function() image.type = from.type end)
end

local function keep(kind, image)
  if held[kind] and il2cpp.alive(held[kind]) or not (image and il2cpp.alive(image)) then return end
  local go = UE.GameObject("minimalists-" .. kind)
  go:SetActive(false)
  local copy = go:AddComponent(UE.UI.Image)
  copy.sprite, copy.color = image.sprite, image.color
  dress(copy, image)
  UE.Object.DontDestroyOnLoad(go)
  held[kind] = copy
end

local function shown(image)
  return image ~= nil and il2cpp.alive(image) and image.enabled and image.gameObject.activeInHierarchy and image.color.a > 0.02
end

-- looks at what the scene has, and which one the game shows there
function backdrop.look()
  local now = "Lights"
  report.soft("backgrounds of the game", function()
    local list = UE.Object.FindObjectOfType(CS.SongSelector)
    if list then
      local grid = report.soft("grid of the list", function() return list.normalTriGrid end)
      local special = report.soft("special grid of the list", function() return list.specialTriGrid end)
      keep("Grid", grid)
      keep("Special grid", special)
      now = shown(special) and "Special grid" or shown(grid) and "Grid" or now
    else
      local grid = UE.GameObject.Find("TriGrid")
      local image = grid and grid:GetComponent(UE.UI.Image)
      keep("Grid", image)
      if shown(image) then now = "Grid" end
    end
  end)
  backdrop.now = now
  return now
end

-- the net of the Grid when the game's isn't at hand: lines in three directions
local function net(s, group)
  local step, length = 190, s.W + 1080
  for _, turn in ipairs({ 0, 60, -60 }) do
    local many = math.ceil(length / step / 2)
    for i = -many, many do
      local a = math.rad(turn + 90)
      local line = ui.rect(group, "minimalists-line", { s.W / 2 + math.cos(a) * i * step, 540 + math.sin(a) * i * step },
        { length * 1.3, 2 }, { 1, 1, 1, 0.16 }, { 0.5, 0.5 })
      line.transform.localEulerAngles = { 0, 0, turn }
    end
  end
end

local function lights(s, group)
  local dots = {}
  for i = 1, DOTS do
    local size = 24 + 70 * math.random() ^ 2
    local image = ui.rect(group, "minimalists-light", { 0, 0 }, { size, size }, { 1, 1, 1, 0 }, { 0.5, 0.5 })
    image.sprite = disc()
    dots[i] = { t = image.transform, image = image, x = math.random() * s.W, speed = 14 + 26 * math.random(),
      from = math.random() * 1200, light = 0.08 + 0.16 * math.random(), sway = math.random() * 6 }
  end
  return dots
end

-- draws a background in a group: { kind = the one drawn, update() }
function backdrop.show(s, group, choice)
  local kind = choice == "Same as game" and (backdrop.now or backdrop.look()) or choice
  if kind == "Special grid" and not (held[kind] and il2cpp.alive(held[kind])) then kind = "Grid" end
  local b = { kind = kind, update = function() end }
  if kind == "Lights" then
    local dots = lights(s, group)
    function b.update()
      local t = now()
      for _, d in ipairs(dots) do
        local y = (d.from + t * d.speed) % 1200 - 60
        d.t.anchoredPosition = { d.x + 26 * math.sin(t * 0.3 + d.sway), y }
        d.image.color = { 1, 1, 1, d.light * math.min(1, (y + 60) / 240, (1140 - y) / 240) }
      end
    end
    b.update()
  elseif kind == "Grid" or kind == "Special grid" then
    local from = held[kind]
    if from and il2cpp.alive(from) and from.sprite then
      local size = report.soft("size of the grid", function() return from.sprite.rect end, { m_Width = 1920, m_Height = 1080 })
      local scale = math.max(s.W / size.m_Width, 1080 / size.m_Height)
      local image = ui.rect(group, "minimalists-grid", { s.W / 2, 540 }, { size.m_Width * scale, size.m_Height * scale },
        { 1, 1, 1, 1 }, { 0.5, 0.5 })
      image.sprite = from.sprite
      dress(image, from)
      local c = from.color
      image.color = { c.r, c.g, c.b, 1 }
    else
      net(s, group)
    end
  end
  return b
end

return backdrop
