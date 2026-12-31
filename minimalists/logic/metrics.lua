-- how big a design unit is on this screen, so that a button is as big for the finger on a phone as on a tablet. the
-- canvas is 1080 high on every screen, its points are what the game's own layouts use
local metrics = {}

local function clamp(n, lo, hi) return math.max(lo, math.min(hi, n)) end

-- screen = { width, height, dpi, left, right } in pixels, left and right what a notch takes. choice is "Auto", or "S",
-- "M", "L" for a device whose dpi is wrong
function metrics.of(screen, choice, slope)
  local mm = screen.dpi > 0 and 25.4 * screen.height / screen.dpi or 0
  local tablet, high
  if choice == "Auto" and screen.dpi >= 100 and screen.dpi <= 800 and mm >= 50 and mm <= 260 then
    tablet = mm >= 100
    high = tablet and clamp(mm / 0.15, 900, 1300) or clamp(mm / 0.125, 490, 620)
  else
    tablet = screen.width / screen.height < 1.7
    high = (tablet and 1050 or 540) * (choice == "S" and 1.1 or choice == "L" and 1 / 1.1 or 1)
  end
  local point = 1080 / screen.height
  return {
    W = screen.width * point, H = 1080, u = 1080 / high, tablet = tablet, slope = slope,
    left = screen.left * point, right = screen.right * point,
  }
end

function metrics.px(m, n) return math.floor(n * m.u + 0.5) end

return metrics
