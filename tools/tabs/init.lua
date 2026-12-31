-- buttons as other mods add them, for checks: as many tabs as picked in Settings, two switches and two side buttons.
-- each prints its name when it's tapped
local ui = phigrospp.ui
local ICONS = { "users", "search", "pencil", "trophy", "arrow-left", "badge-check", "check", "cloud", "copy", "crown",
  "download", "eye", "globe", "layers", "lock", "menu", "play", "scissors", "star", "clock" }
-- lucide's bot
local BOT = [[<svg><path d="M12 8V4H8"/><rect width="16" height="12" x="4" y="8" rx="2"/><path d="M2 14h2"/>
<path d="M20 14h2"/><path d="M15 13v2"/><path d="M9 13v2"/></svg>]]

local count = setting("Test tabs", 6, { 0, 20, tab = "Test buttons" })
local practice = false

local function tapped(name) return function() print("TAPPED " .. name) end end

local function tabs()
  if scene() ~= "ChapterSelector" then return end
  for i = 1, count() do ui.shortcut(ICONS[i], tapped("tab " .. i)) end
end

on("scene", tabs)
on("songs", function(screen)
  ui.switch("Practice", function() return practice end, function()
    practice = not practice
    print("TAPPED switch " .. tostring(practice))
  end)
  ui.sideButton(screen.play, 2, ui.icon(BOT), tapped("side 2"))
  ui.sideButton(screen.play, 3, ui.icon("crown"), tapped("side 3"))
end)
