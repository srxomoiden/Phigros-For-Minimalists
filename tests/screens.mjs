// draws the mod's own screens, as its code makes them in the fake game, in one page to look at: node tests/screens.mjs out.html
import fs from "node:fs";
import path from "node:path";
import { LuaFactory } from "wasmoon";

const root = path.join(import.meta.dirname, "..");
const factory = new LuaFactory();
for (const dir of ["minimalists", "tests"]) {
  for (const f of fs.readdirSync(path.join(root, dir), { recursive: true })) {
    const name = `${dir}/${f.replaceAll("\\", "/")}`;
    if (name.endsWith(".lua")) await factory.mountFile(name, fs.readFileSync(path.join(root, name), "utf8"));
  }
}
const lua = await factory.createEngine({ injectObjects: false });
await lua.doString(`package.path = "minimalists/?.lua;tests/?.lua"
  fake, app = require("fake"), require("init")
  function many()
    local titles = { "Chapter 4", "Chapter 5", "Chapter 6", "Chapter 7", "Chapter 8", "Legacy", "Side Story 1", "Side Story 2", "Side Story 3", "Rizline", "vivid/stasis", "Muse Dash", "KALPA", "Lanota", "Arcaea", "Orzmic", "HyuN", "WAVEAT", "Good World" }
    fake.songs, fake.records, fake.chapters = {}, {}, {}
    local ids = {}
    for i = 1, 60 do
      local id, charts = "S" .. i .. ".0", { EZ = { constant = 1 + i % 6 }, HD = { constant = 6 + i % 7 }, IN = { constant = 11 + i % 5 + i % 10 / 10 } }
      if i % 7 == 0 then charts.AT = { constant = 15 + i % 2 + 0.6 } end
      fake.songs[i], ids[i] = { id = id, name = ({ "Glaciaxion", "Eradication Catastrophe", "Distorted Fate", "Spasmodic", "Rrhar'il", "Credits", "Dlyrotz", "Engine x Start!! (melody mix)" })[i % 8 + 1], composer = "Composer " .. i, charts = charts }, id
      if i % 3 > 0 then fake.records[#fake.records + 1] = { id = id, difficulty = "IN", score = 900000 + i * 1600, accuracy = 95 + i % 5, fc = i % 4 == 0 } end
    end
    for i, t in ipairs(titles) do fake.chapters[i] = { code = t:gsub("%W", ""), title = t, songs = { ids[i], ids[i + 20], ids[i + 40] }, lock = i == 5 } end
    fake.chapters[#fake.chapters + 1] = { code = "Single", title = "Singles", songs = ids }
    fake.chapters[#fake.chapters + 1] = { code = "AllSong", title = "All songs", songs = ids }
  end
  many()
  function menu(...) app.mem.chapter = "Chapter5"; fake.menu(); fake.step(0.2); for _, w in ipairs({ ... }) do fake.tapText(w) end; fake.step(0.5); return fake.svg() end
  function list(...) app.session.view = nil; app.mem.difficulty = "IN"; fake.list({ code = "AllSong" }); fake.step(0.5); for _, w in ipairs({ ... }) do fake.tapText(w) end; fake.step(0.5); return fake.svg() end`);
let page = "<!doctype html><meta charset=utf-8><style>body{margin:0;background:#333;color:#fff;font:14px sans-serif}svg svg{overflow:visible}body>div>svg{display:block;width:1200px}</style>";
for (const [w, h, dpi] of [[2340, 1080, 476], [2732, 2048, 264]]) {
  await lua.doString(`fake.W, fake.H, fake.dpi = ${w}, ${h}, ${dpi}`);
  for (const shot of [`menu()`, `menu("Mods")`, `menu("Background")`, `list()`, `list("Filter")`]) {
    page += `<div id="s"><p>${w} ${shot}</p>${await lua.doString("return " + shot)}</div>`;
  }
}
fs.writeFileSync(process.argv[2], page);
