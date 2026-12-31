// each file of tests runs on a thread of its own, at most half the processors at once. runs tests/test_*.lua (or those whose name has the first argument in it) with the mod's own files, no game needed
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { Worker, isMainThread, parentPort, workerData } from "node:worker_threads";
import { LuaFactory } from "wasmoon";

const root = path.join(import.meta.dirname, "..");
const files = ["minimalists", "tests", "tools"].flatMap((dir) =>
  fs.readdirSync(path.join(root, dir), { recursive: true })
    .map((f) => dir + "/" + f.replaceAll("\\", "/"))
    .filter((f) => f.endsWith(".lua") && !/node_modules|platform-tools/.test(f)));

// each file of tests gets a Lua of its own
async function fresh() {
  const factory = new LuaFactory();
  for (const f of files) await factory.mountFile(f, fs.readFileSync(path.join(root, f), "utf8"));
  const lua = await factory.createEngine({ injectObjects: false });
  await lua.doString(`package.path = "minimalists/?.lua;tests/?.lua"`);
  return lua;
}

async function check() {
  const syntax = await fresh();
  const problems = [];
  for (const f of files) {
    const problem = await syntax.doString(`local _, e = loadfile(${JSON.stringify(f)}); return e or ""`);
    if (problem) problems.push(problem);
  }
  return problems;
}

async function all() {
  const wanted = files.filter((f) => /^tests\/test_\w+\.lua$/.test(f) && path.basename(f).includes(process.argv[2] ?? ""));
  if (!wanted.length) {
    console.error("no test has that name");
    process.exit(1);
  }
  const wrong = await check();
  if (wrong.length) {
    console.log(wrong.join("\n"));
    process.exit(1);
  }
  let failed = 0;
  const left = [...wanted];
  const run = (f) => new Promise((done) => {
    const start = Date.now();
    const w = new Worker(new URL(import.meta.url), { workerData: f });
    const say = ([passed, problems]) => {
      for (const p of problems) console.log(p);
      console.log(`${path.basename(f, ".lua")}: ${passed} passed${problems.length ? `, ${problems.length} failed` : ""} (${((Date.now() - start) / 1000).toFixed(1)} s)`);
      failed += problems.length;
      w.terminate();
      done();
    };
    w.once("message", say);
    w.once("error", (e) => say([0, [`${f}: ${e}`]]));
  });
  const lanes = Math.max(1, Math.min(wanted.length, Math.floor(os.availableParallelism() / 2)));
  await Promise.all(Array.from({ length: lanes }, async () => { while (left.length) await run(left.shift()); }));
  process.exit(failed ? 1 : 0);
}

if (isMainThread) await all();
else {
  const lua = await fresh();
  parentPort.postMessage(JSON.parse(await lua.doString(`return require("kit").run(${JSON.stringify(workerData)})`)));
}
