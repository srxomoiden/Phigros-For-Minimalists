local metrics = require("logic.metrics")
local SLOPE = 0.2568
local function of(w, h, dpi, choice)
  return metrics.of({ width = w, height = h, dpi = dpi, left = 0, right = 0 }, choice or "Auto", SLOPE)
end
local function tap(m, h, dpi) return 60 * m.u / 1080 * h / dpi * 25.4 end -- mm của một nút cao 60 đơn vị

T.test("nút đủ to trên điện thoại", function()
  for _, s in ipairs({ { 2340, 1080, 476 }, { 1334, 750, 326 }, { 2400, 1080, 400 }, { 1920, 1080, 401 } }) do
    local m = of(table.unpack(s))
    T.eq(m.tablet, false)
    T.ok(tap(m, s[2], s[3]) >= 7)
  end
end)
T.test("nút không bé trên tablet", function()
  for _, s in ipairs({ { 2360, 1640, 264 }, { 2732, 2048, 264 }, { 2000, 1200, 224 } }) do
    local m = of(table.unpack(s))
    T.eq(m.tablet, true)
    T.ok(tap(m, s[2], s[3]) >= 8.9)
  end
  T.ok(tap(of(1280, 800, 189), 800, 189) >= 7) -- 8 inch
end)
T.test("dpi vô lý thì đoán theo tỉ lệ màn hình", function()
  for _, dpi in ipairs({ 0, 40, 3000 }) do
    T.near(of(2400, 1080, dpi).u, 2.0, 1e-9)              -- điện thoại: cao 540 đơn vị
    T.near(of(2048, 1536, dpi).u, 1080 / 1050, 1e-9)      -- tablet: cao 1050 đơn vị
  end
end)
T.test("S, M, L bỏ qua dpi", function()
  T.near(of(2400, 1080, 400, "M").u, 2.0, 1e-9)
  T.near(of(2400, 1080, 400, "L").u, 2.2, 1e-9)
  T.near(of(2400, 1080, 400, "S").u, 2.0 / 1.1, 1e-9)
end)
T.test("bề rộng và tai thỏ đổi ra điểm canvas", function()
  local m = metrics.of({ width = 2400, height = 1080, dpi = 400, left = 100, right = 0 }, "Auto", SLOPE)
  T.eq({ m.W, m.H, m.left, m.right }, { 2400, 1080, 100, 0 })
end)
