// draws the layouts' rects over the approved pictures: node tests/draw.mjs <folder for the svgs>
import fs from "node:fs";
import path from "node:path";
import { LuaFactory } from "wasmoon";

const root = path.join(import.meta.dirname, "..");
const pictures = path.join(root, "docs/superpowers/specs/2026-12-31-minimal-menu");
const factory = new LuaFactory();
for (const f of ["metrics", "menu_layout", "song_layout"]) {
  await factory.mountFile(`minimalists/logic/${f}.lua`, fs.readFileSync(path.join(root, `minimalists/logic/${f}.lua`), "utf8"));
}
const lua = await factory.createEngine();
await lua.doString(`package.path = "minimalists/?.lua"
local metrics, menu, songs = require("logic.metrics"), require("logic.menu_layout"), require("logic.song_layout")
local lines
local function put(name, r, x, y)
  lines[#lines + 1] = ("%s %.2f %.2f %.2f %.2f"):format(name, r.x + (x or 0), r.y + (y or 0), r.w, r.h)
end
local function size(w, h, dpi) return metrics.of({ width = w, height = h, dpi = dpi, left = 0, right = 0 }, "Auto", 0.2568) end
function drawn(what, w, h, dpi)
  lines = {}
  local m = size(w, h, dpi)
  if what == "songs" then
    local function px(n) return metrics.px(m, n) end
    local r = songs.of(m, { switches = { px(47), px(45), px(83) }, sides = 2, home = px(tonumber(m.tablet and 60 or 60)) })
    for k, v in pairs(r) do
      if type(v) == "table" then
        if v.x then put(k, v) else for i, one in ipairs(v) do put(k .. i, one) end end
      end
    end
  else
    local strips = menu.strips(m, 5, 1)
    for i, s in ipairs(strips) do put("strip" .. i, s) end
    local g = menu.grid(m, strips[1], 7)
    for i, t in ipairs(g.tiles) do put("tile" .. i, t, g.view.x - t.y * m.slope, g.view.y) end
    for k, v in pairs(menu.dock(m, true)) do put("dock_" .. k, v) end
    if what == "mods" then
      local p = menu.panel(m, 6)
      put("panel", p)
      for i, c in ipairs(p.cells) do put("mod" .. i, c, p.x, p.y) end
    elseif what == "skies" then
      local p = menu.skies(m, 5)
      put("panel", p)
      for i, c in ipairs(p.cells) do put("sky" .. i, c, p.x, p.y) end
    end
  end
  return table.concat(lines, string.char(10))
end`);

const drawn = lua.global.get("drawn");
const SLOPE = 0.2568, PHONE = [1200, 540, 203.2], TABLET = [1728, 1296, 25.4 * 1.15 / 0.15];
const out = process.argv[2];
for (const [picture, what, size] of [
  ["menu", "menu", PHONE], ["menu-mods", "mods", PHONE], ["songs", "songs", PHONE], ["background", "skies", PHONE],
  ["tablet-menu-mods", "mods", TABLET], ["tablet-songs", "songs", TABLET], ["tablet-background", "skies", TABLET],
]) {
  const [w, h] = size, s = h / 1080;
  const upright = /^(dock_|clear|close)/;
  const shapes = drawn(what, ...size).split("\n").map((line) => {
    const [name, ...n] = line.split(" "), [x, y, wide, high] = n.map((v) => v * s);
    const lean = upright.test(name) ? 0 : high * SLOPE;
    return `<path d="M${x} ${y}h${wide}l${-lean} ${high}h${-wide}z"/><text x="${x + 4}" y="${y + 12}">${name}</text>`;
  });
  const data = fs.readFileSync(path.join(pictures, picture + ".png")).toString("base64");
  fs.writeFileSync(path.join(out, picture + ".svg"), `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${w} ${h}" width="${w}" height="${h}"><image href="data:image/png;base64,${data}" width="${w}" height="${h}"/><g fill="none" stroke="#0f0" stroke-width="1.5">${shapes.join("")}</g><style>text{fill:#0f0;stroke:none;font:11px sans-serif}</style></svg>`);
}
