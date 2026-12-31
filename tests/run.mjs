// runs tests/test_*.lua (or those whose name has the first argument in it) with the mod's own files, no game needed
import fs from "node:fs";
import path from "node:path";
import { LuaFactory } from "wasmoon";

const root = path.join(import.meta.dirname, "..");
const files = ["minimalists", "tests", "tools"].flatMap((dir) =>
  fs.readdirSync(path.join(root, dir), { recursive: true })
    .map((f) => dir + "/" + f.replaceAll("\\", "/"))
    .filter((f) => f.endsWith(".lua") && !/node_modules|platform-tools/.test(f)));
const wanted = files.filter((f) => /^tests\/test_\w+\.lua$/.test(f) && path.basename(f).includes(process.argv[2] ?? ""));
if (!wanted.length) {
  console.error("no test has that name");
  process.exit(1);
}

// each file of tests gets a Lua of its own
async function fresh() {
  const factory = new LuaFactory();
  for (const f of files) await factory.mountFile(f, fs.readFileSync(path.join(root, f), "utf8"));
  const lua = await factory.createEngine({ injectObjects: false });
  await lua.doString(`package.path = "minimalists/?.lua;tests/?.lua"`);
  return lua;
}

const syntax = await fresh();
let failed = 0;
for (const f of files) {
  const problem = await syntax.doString(`local _, e = loadfile(${JSON.stringify(f)}); return e or ""`);
  if (problem) failed += 1, console.log(problem);
}
if (failed) process.exit(1);

for (const f of wanted) {
  const lua = await fresh();
  const [passed, problems] = JSON.parse(await lua.doString(`return require("kit").run(${JSON.stringify(f)})`));
  for (const p of problems) console.log(p);
  console.log(`${path.basename(f, ".lua")}: ${passed} passed${problems.length ? `, ${problems.length} failed` : ""}`);
  failed += problems.length;
}
process.exit(failed ? 1 : 0);
