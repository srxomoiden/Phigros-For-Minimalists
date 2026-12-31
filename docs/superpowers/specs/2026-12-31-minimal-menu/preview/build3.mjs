// third round: categories that open into their chapters, in three styles, each on a phone and a tablet drawn at the same
// real scale (7.74 px to the mm), so a control is as big on one as on the other. runs after build.mjs and adds its page
import fs from "node:fs";
import path from "node:path";
const root = path.join(import.meta.dirname, "root", "project");
const T = 0.2568; // the game's slant, sideways per unit of height
const SK = "transform: skewX(-14.4deg)", UN = "display: inline-block; transform: skewX(14.4deg)";
const btn = "font: inherit; color: inherit; border: 0; cursor: pointer; padding: 0; margin: 0;";
const cut = "white-space: nowrap; overflow: hidden; text-overflow: ellipsis";
const EASE = "0.3s cubic-bezier(0.2, 0.8, 0.2, 1)";
const PHONE = { W: 1200, H: 540, s: 1, tablet: false }, TABLET = { W: 1728, H: 1296, s: 1.15, tablet: true };

const DATA = `
const art = (a, b, c, k) => [
  'radial-gradient(circle at 70% 36%, ' + a + ' 0 11%, transparent 11.5%), linear-gradient(104deg, transparent 0 40%, ' + a + '44 40% 42%, transparent 42% 55%, ' + a + '2b 55% 61%, transparent 61%), linear-gradient(170deg, ' + b + ', ' + c + ' 82%)',
  'linear-gradient(0deg, ' + c + ' 0 24%, transparent 24.4%), radial-gradient(ellipse 46% 62% at 38% 76%, ' + a + ', transparent 72%), linear-gradient(' + c + ', ' + b + ')',
  'radial-gradient(circle at 30% 58%, transparent 0 17%, ' + a + ' 17.3% 18.6%, transparent 19% 31%, ' + a + '88 31.3% 32.2%, transparent 32.6%), radial-gradient(circle at 30% 58%, ' + b + ', ' + c + ' 78%)',
  'conic-gradient(from 205deg at 62% 40%, ' + c + ', ' + b + ' 42deg, ' + a + ' 55deg, ' + b + ' 68deg, ' + c + ' 150deg, ' + b + ' 236deg, ' + c + ')'][k % 4];
const SONGS = [
 ['Glaciaxion','SunsetRay','Legacy',[1,7,12],{IN:996210},'#9fd8ff','#3a6fb0','#10243f',1],
 ['Eradication Catastrophe','NceS','Legacy',[3,7,13],{IN:981400},'#ff8a5c','#7a1f3a','#1d0d18',0],
 ['Credits','Frums','Legacy',[5,8,14],{IN:942100},'#e8e2d0','#6d6a7c','#1c1b24',0],
 ['Dlyrotz','Likey','Legacy',[4,8,13],{HD:1000000},'#b8f0c0','#2f7f78','#0d2426',0],
 ['Engine x Start!!','CrossingSound','Legacy',[3,7,13],{},'#ffd36b','#c2542e','#2a1210',0],
 ['Cipher','gmtn.','Legacy',[4,8,13],{IN:972300},'#9ff0d0','#23708a','#0a1f2b',0],
 ['HumaN','SOTUI','Legacy',[3,7,13],{IN:993800},'#ffc6a8','#a3484a','#270f16',1],
 ['Winter ↑cube↓','SIHanatsuka','Legacy',[4,9,13],{},'#e4f3ff','#6b9ad6','#152641',0],
 ['Stasis','Maozon','Chapter 5',[4,9,13],{IN:989900},'#d3b6ff','#5b3fa8','#170f33',1],
 ['Leave All Behind','Aoi vs. siqlo','Chapter 5',[4,9,13],{},'#8fe3e0','#28607f','#0c1f2c',0],
 ['Sultan Rage','MonstDeath','Chapter 6',[5,10,14],{IN:957300},'#ffb347','#8a2b1d','#220b0a',0],
 ['Class Memories','Antistar feat. Ctymax','Singles',[3,8,12],{IN:1000000},'#ffd9e6','#c4708f','#38192b',1],
 ['volcanic','DETRO','Chapter 6',[5,10,14],{IN:968800},'#ff6a3d','#5c1410','#190606',0],
 ['Nhelv','Silentroom','Side story 1',[6,11,14],{IN:991050},'#c7d4e8','#46618f','#111a2c',1],
 ['Burn','NceS','Singles',[5,10,14],{},'#ffa07a','#a13226','#250c0c',0],
 ['Energy Synergy Matrix','Tanchiky','Chapter 7',[5,10,14],{HD:978000},'#8df0ff','#2a6dc9','#0b1b3d',0],
 ['Aleph-0','LeaF','Singles',[6,12,15],{IN:934600},'#f2f2f2','#7b7f8d','#17181d',1],
 ['Chronostasis','黒皇帝','Singles',[6,11,15],{IN:925700},'#c9a7ff','#4d2a8c','#130a28',0],
 ['PixelRebelz','Normal1zer','Chapter 7',[6,11,15],{},'#7dffb2','#1f7a5c','#08231b',0],
 ['Spasmodic','姜米條','Chapter 8',[7,12,15,16],{IN:958900,AT:901200},'#ff5d73','#4b1636','#14060f',0],
 ['Igallta','Se-U-Ra','Side story 1',[7,12,15,16],{IN:971300},'#ffe08a','#9c6a2c','#241708',1],
 ["Rrhar'il",'Team Grimoire','Side story 2',[7,12,15,16],{IN:948800},'#a8b7c9','#3f4b63','#0f131c',0],
 ['DESTRUCTION 3,2,1','Normal1zer vs. Broken Nerdz','Side story 3',[7,12,15,16],{},'#ff4d4d','#2b2f7a','#0c0c22',0],
 ['Distorted Fate','Sakuzyo','Side story 4',[7,13,15,16],{IN:939000},'#d9d9e8','#5a5f7f','#12131d',0],
 ['DESULTORY SIGNALS','technoplanet','Chapter 9',[7,12,15,16],{},'#ff8f70','#3d2226','#0d0a0c',0]
].map((s, id) => ({ id, name: s[0], by: s[1], at: s[2], lv: s[3], rec: s[4], star: !!s[8], art: art(s[5], s[6], s[7], id) }));
const CATS = [
 ['Main story', '#234e70', ['Legacy', 'Chapter 4', 'Chapter 5', 'Chapter 6', 'Chapter 7', 'Chapter 8', 'Chapter 9']],
 ['Side story', '#4d3f78', ['Side story 1', 'Side story 2', 'Side story 3', 'Side story 4']],
 ['Collab', '#73334a', ['Rizline', 'vivid/stasis', 'Muse Dash', 'KALPA', 'Lanota', 'Arcaea', 'OverRapid']],
 ['Artist', '#6f4a1f', ['HyuN', 'GOOD', '姜米條', 'WAVEAT', 'Rising Sun Traxx']],
 ['Library', '#1f5a4c', ['All songs', 'Singles', 'Starred', 'Fan charts']],
].map(([name, tone, list], n) => ({ name, tone, n, list: list.map((c, i) => {
  if (c === 'All songs') return { name: c, songs: SONGS };
  if (c === 'Starred') return { name: c, songs: SONGS.filter((s) => s.star) };
  const songs = SONGS.filter((s) => s.at === c), want = 6 + (n * 3 + i * 2) % 5;
  if (c !== 'Legacy') for (let k = 0; songs.length < want; k++) { const s = SONGS[(n * 7 + i * 3 + k * 4 + (k > 5 ? 1 : 0)) % SONGS.length]; if (!songs.includes(s)) songs.push(s); }
  return { name: c, songs }; }).map((c, i) => ({ ...c, art: SONGS.find((s) => s.at === c.name)?.art ?? SONGS[(n * 6 + i * 7 + 4) % SONGS.length].art })) }));
const MODS = [
 ['Rooms', 'M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2 M9 3a4 4 0 1 0 0 8a4 4 0 0 0 0-8 M22 21v-2a4 4 0 0 0-3-3.87 M16 3.13a4 4 0 0 1 0 7.75'],
 ['Fan charts', 'M11 4a7 7 0 1 0 0 14a7 7 0 0 0 0-14 M20.5 20.5L16 16'],
 ['Editor', 'M17 3a2.83 2.83 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5Z M15 5l4 4'],
 ['Other mod', 'M14.5 17.5L3 6V3h3l11.5 11.5 M13 19l6-6 M16 16l4 4 M19 21l2-2 M14.5 6.5L18 3h3v3l-3.5 3.5 M5 14l4 4 M7 17l-3 3 M3 19l2 2'],
 ['Cinematics', 'M4 11h16v8a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1z M4 11L3.2 7.2L18.8 3.6L19.6 7.4L4 11 M8 6l3 3.4 M13 4.9l3 3.4'],
 ['Ranking', 'M8 21h8 M12 17v4 M7 4h10v5a5 5 0 0 1-10 0z M17 5h3v2a3 3 0 0 1-3 3 M7 5H4v2a3 3 0 0 0 3 3'],
 ['Settings', 'M4 7h9 M17 7h3 M15 5a2 2 0 1 0 0 4a2 2 0 0 0 0-4 M4 12h3 M11 12h9 M9 10a2 2 0 1 0 0 4a2 2 0 0 0 0-4 M4 17h9 M17 17h3 M15 15a2 2 0 1 0 0 4a2 2 0 0 0 0-4'],
];
const D = ['EZ', 'HD', 'IN', 'AT'], TINT = { EZ: '#0a7d1d', HD: '#0067a3', IN: '#c51414', AT: '#4a4a4a' };
const grade = (r) => r == null ? '' : r >= 1000000 ? 'φ' : r >= 990000 ? 'V' : r >= 920000 ? 'S' : r >= 880000 ? 'A' : 'B';
const ink = (g) => g === 'φ' ? '#f5f25b' : g === 'V' ? '#8db8ff' : '#ffffff';
`;

const core = (start, open, layout) => `
state = { cat: ${open}, songs: false, ch: 'Legacy', id: 0, d: 'IN', by: 0, f: {}, mods: false, say: '', ...${start} };
play = () => { this.setState({ playing: true }); clearTimeout(this.t); this.t = setTimeout(() => this.setState({ playing: false }), 900); };
componentWillUnmount() { clearTimeout(this.t); }
renderVals() {
  const st = this.state, { cat, id, by, f } = st, sel = SONGS[id], set = (x) => this.setState(x);
  const home = CATS.find((c) => c.list.some((x) => x.name === st.ch)), chapter = home.list.find((x) => x.name === st.ch);
  const cats = CATS.map((c) => { const on = c.n === cat; return { name: c.name, tone: c.tone, n: c.n, on: on ? 'true' : 'false', open: on, shut: !on, art: c.list[0].art, count: c.list.length, peek: c.list.map((x) => x.name.replace(/ /g, '\\u00a0')).join(', '),
    go: () => set({ cat: on ? ${open === "null" ? "null" : "cat"} : c.n }), first: c.name.split(' ')[0], second: c.name.split(' ')[1] || '',
    list: c.list.map((x) => { const last = x.name === st.ch, done = x.songs.filter((s) => Object.keys(s.rec).length).length; return { name: x.name, art: x.art, count: x.songs.length + ' songs', done: done + ' of ' + x.songs.length + ' played', edge: last ? '#ffffff' : 'transparent', last: last ? 'true' : 'false', line: last ? '#ffffff' : 'transparent',
      go: () => set({ songs: true, ch: x.name, id: x.songs.includes(sel) ? id : (x.songs[0] || sel).id, f: {} }) }; }) }; });
  const has = (s) => s.lv[D.indexOf(st.d)] ? st.d : 'IN', d = has(sel), best = sel.rec[d];
  const order = [() => 0, (a, b) => b.lv[D.indexOf(has(b))] - a.lv[D.indexOf(has(a))], (a, b) => a.name.localeCompare(b.name)][by];
  const rows = chapter.songs.filter((s) => (!f.fc || !(s.rec[has(s)] >= 990000)) && (!f.star || s.star)).sort(order).map((s) => { const on = s.id === id, x = has(s), g = grade(s.rec[x]);
    return { name: s.name, by: s.by, art: s.art, d: x, n: s.lv[D.indexOf(x)], g, open: on, shut: !on, on: on ? 'true' : 'false', best: s.rec[x] == null ? '' : String(s.rec[x]).padStart(7, '0'),
      bg: on ? '#ffffff' : 'transparent', ink: on ? '#000000' : '#ffffff', gink: on ? '#000000' : ink(g), edge: on ? '#ffffff' : 'transparent', go: () => set({ id: s.id }) }; });
  const chips = [{ t: ['Game order', 'By level', 'By name'][by], on: 'false', go: () => set({ by: (by + 1) % 3 }) }, ...[['fc', 'No FC'], ['star', 'Starred']].map(([k, t]) => ({ t, on: f[k] ? 'true' : 'false', go: () => set({ f: { ...f, [k]: !f[k] } }) }))]
    .map((c) => ({ ...c, line: c.on === 'true' ? '#ffffff' : 'transparent', weight: c.on === 'true' ? 600 : 400, bg: c.on === 'true' ? '#ffffff' : 'rgba(255,255,255,0.12)', ink: c.on === 'true' ? '#000000' : '#ffffff' }));
  const v = { cats, rows, chips, sel, menu: !st.songs, songs: st.songs, ch: st.ch, home: home.name, tone: (st.songs ? home : CATS[cat ?? home.n]).tone, cover: st.songs ? sel.art : CATS[cat ?? home.n].list[0].art,
    back: () => set({ songs: false, cat: home.n }), none: rows.length ? '' : 'Nothing left. Turn off a filter to see more.', best: best == null ? 'Not played' : String(best).padStart(7, '0'), g: grade(best), gink: ink(grade(best)),
    levels: sel.lv.map((n, i) => ({ d: D[i], n, on: D[i] === d ? 'true' : 'false', bg: D[i] === d ? TINT[D[i]] : 'rgba(255,255,255,0.12)', base: D[i] === d ? '#ffffff' : 'transparent', go: () => set({ d: D[i] }) })),
    mods: MODS.map(([t, icon]) => ({ t, icon, go: () => set({ say: t + ' opens here.', mods: false }) })), sheet: st.mods, more: () => set({ mods: !st.mods }), full: () => set({ say: "The game's own menu shows here.", mods: false }),
    said: !!st.say, say: st.say, quiet: () => set({ say: '' }), play: this.play, playText: st.playing ? 'Loading' : 'Play' };
  ${layout}
  return v;
}`;

const page = (title, { W, H }, body, logic) => `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>${title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Saira:wght@300;400;500;600&display=swap">
<style>
body{margin:0;background:#000}
button:focus-visible{outline:3px solid #f5f25b;outline-offset:-3px}
*{scrollbar-width:none}
@media (prefers-reduced-motion: reduce){*{transition:none !important}}
</style>
</helmet>
<div style="position: relative; width: ${W}px; height: ${H}px; overflow: hidden; background: #000; color: #fff; font-family: Saira, sans-serif; font-size: 20px; line-height: 1.2; user-select: none">
${body}
<sc-if value="{{ said }}" hint-placeholder-val="{{ false }}">
<button onClick="{{ quiet }}" style="${btn} position: absolute; inset: 0; width: 100%; background: rgba(0,0,0,0.92)"><span style="display: block; font-size: 28px; font-weight: 500">{{ say }}</span><span style="display: block; margin-top: 10px; font-size: 19px">Tap to go back</span></button>
</sc-if>
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{"$preview":{"width":${W},"height":${H}}}'>
${DATA}
class Component extends DCLogic {
${logic}
}
</script>
</body>
</html>
`;
const svg = (size) => `<svg aria-hidden="true" width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="{{ m.icon }}"></path></svg>`;
const blur = (dim) => `<div aria-hidden="true" style="position: absolute; inset: -80px; background: {{ cover }}; filter: blur(44px) brightness(${dim})"></div>`;

// what a slanted row of levels looks like in every style: only the chosen one has a colour
const levels = (u, w = 78) => `<div style="display: flex; gap: ${u(6)}px">
<sc-for list="{{ levels }}" as="l" hint-placeholder-count="4">
<button aria-pressed="{{ l.on }}" onClick="{{ l.go }}" style="${btn} width: ${u(w)}px; height: ${u(60)}px; ${SK}; background: {{ l.bg }}; box-shadow: inset 0 -${u(4)}px 0 {{ l.base }}"><span style="${UN}; font-size: ${u(25)}px; font-weight: 600">{{ l.n }}</span><span style="${UN}; font-size: ${u(15)}px; margin-left: ${u(6)}px">{{ l.d }}</span></button>
</sc-for></div>`;
const tile = (u, h, name = 21) => `<button aria-current="{{ x.last }}" onClick="{{ x.go }}" style="${btn} position: relative; height: ${h}px; overflow: hidden; background: {{ x.art }}; text-align: left">
<span aria-hidden="true" style="position: absolute; inset: 0; background: linear-gradient(rgba(0,0,0,0.05) 20%, rgba(0,0,0,0.82) 86%); box-shadow: inset 0 0 0 ${u(3)}px {{ x.edge }}"></span>
<span style="position: absolute; left: ${u(18)}px; bottom: ${u(10)}px; transform: skewX(14.4deg); white-space: nowrap"><span style="display: block; font-size: ${u(name)}px; font-weight: 500">{{ x.name }}</span><span style="display: block; font-size: ${u(15)}px">{{ x.count }}</span></span></button>`;
const chipsRow = (u) => `<sc-for list="{{ chips }}" as="c" hint-placeholder-count="3">
<button aria-pressed="{{ c.on }}" onClick="{{ c.go }}" style="${btn} height: ${u(60)}px; background: transparent; white-space: nowrap"><span style="display: inline-block; padding: ${u(6)}px 0; font-size: ${u(18)}px; font-weight: {{ c.weight }}; box-shadow: inset 0 -${u(3)}px 0 {{ c.line }}">{{ c.t }}</span></button>
</sc-for>`;
const backLink = (u) => `<button onClick="{{ back }}" style="${btn} height: ${u(60)}px; background: transparent; display: flex; align-items: center; gap: ${u(8)}px; font-size: ${u(18)}px; white-space: nowrap"><svg aria-hidden="true" width="${u(22)}" height="${u(22)}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"></path></svg>{{ home }}</button>`;

// 1: strips. the game's own strips, the open one as wide as it needs ---------------------------------------------------
function strips(size, start) {
  const { W, H, s, tablet } = size, u = (n) => Math.round(n * s);
  const top = u(20), dock = u(80), AH = H - top - dock - u(8), sh = AH / 2 * T, left = Math.round(sh + u(8)), width = Math.round(W - 2 * sh - u(16));
  const cols = tablet ? 4 : 3, th = tablet ? u(132) : 99;
  const LW = u(tablet ? 640 : 600), LT = u(84), LH = H - LT, ls = LH / 2 * T, ax = Math.round(LW + u(56) - (H / 2 - LT - LH / 2) * T);
  const body = `${blur(0.3)}
<sc-if value="{{ menu }}" hint-placeholder-val="{{ true }}">
<div style="position: absolute; left: ${left}px; top: ${top}px; width: ${width}px; height: ${AH}px; ${SK}; display: flex; gap: ${u(8)}px">
<sc-for list="{{ cats }}" as="c" hint-placeholder-count="5">
<section style="position: relative; flex: {{ c.flex }}; min-width: 0; overflow: hidden; transition: flex ${EASE}">
<div aria-hidden="true" style="position: absolute; inset: 0 -${Math.round(sh)}px; background: {{ c.art }}"></div>
<div aria-hidden="true" style="position: absolute; inset: 0; background: {{ c.shade }}"></div>
<sc-if value="{{ c.shut }}" hint-placeholder-val="{{ false }}">
<button aria-expanded="false" onClick="{{ c.go }}" style="${btn} position: absolute; inset: 0; width: 100%; background: transparent; text-align: left">
<span style="position: absolute; left: ${u(14)}px; bottom: ${u(16)}px; transform: skewX(14.4deg); font-size: ${u(20)}px; font-weight: 500; line-height: 1.15"><span style="display: block">{{ c.first }}</span><span style="display: block">{{ c.second }}</span><span style="display: block; margin-top: ${u(4)}px; font-size: ${u(16)}px; font-weight: 400">{{ c.count }}</span></span></button>
</sc-if>
<sc-if value="{{ c.open }}" hint-placeholder-val="{{ true }}">
<div style="position: absolute; inset: 0; display: flex; flex-direction: column; justify-content: space-between; padding: ${u(12)}px ${u(14)}px ${u(14)}px; box-sizing: border-box; min-width: ${u(tablet ? 700 : 560)}px">
<h1 style="margin: 0 0 0 ${u(16)}px; height: ${u(66)}px; line-height: ${u(60)}px; font-size: ${u(tablet ? 52 : 38)}px; font-weight: 500; white-space: nowrap"><span style="${UN}">{{ c.name }}</span></h1>
<div style="max-height: ${AH - u(94)}px; overflow-y: auto; display: grid; grid-template-columns: repeat(${cols}, minmax(0, 1fr)); gap: ${u(8)}px">
<sc-for list="{{ c.list }}" as="x" hint-placeholder-count="7">
${tile(u, th)}
</sc-for></div></div>
</sc-if>
</section>
</sc-for></div>
<div style="position: absolute; left: ${u(28)}px; right: ${u(16)}px; bottom: 0; height: ${dock}px; display: flex; align-items: center; justify-content: space-between">
<button onClick="{{ full }}" style="${btn} height: ${u(64)}px; background: transparent; font-size: ${u(18)}px">Full menu</button>
<div style="display: flex">
<sc-for list="{{ mods }}" as="m" hint-placeholder-count="7">
<button onClick="{{ m.go }}" style="${btn} width: ${u(100)}px; height: ${u(68)}px; background: transparent; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: ${u(5)}px; font-size: ${u(15)}px; white-space: nowrap">${svg(u(27))}{{ m.t }}</button>
</sc-for></div></div>
</sc-if>
<sc-if value="{{ songs }}" hint-placeholder-val="{{ false }}">
<div aria-hidden="true" style="position: absolute; left: ${ax}px; top: 0; width: ${W}px; height: ${H}px; ${SK}; overflow: hidden"><div style="position: absolute; top: 0; bottom: 0; left: -${Math.round(H / 2 * T)}px; width: ${W - ax + Math.round(H * T)}px; background: {{ sel.art }}"></div>
<div style="position: absolute; left: 0; right: 0; bottom: 0; height: ${u(tablet ? 560 : 420)}px; background: linear-gradient(transparent, rgba(0,0,0,0.9) 62%)"></div></div>
<div style="position: absolute; left: ${u(28)}px; top: ${u(12)}px; width: ${LW + u(20)}px; display: flex; align-items: center; gap: ${u(22)}px">${backLink(u)}
<h1 style="margin: 0; flex: 1; min-width: 0; font-size: ${u(30)}px; font-weight: 500; ${cut}">{{ ch }}</h1>
${chipsRow(u)}</div>
<div style="position: absolute; left: ${Math.round(ls + u(6))}px; top: ${LT}px; width: ${Math.round(LW - ls + u(30) - (tablet ? ls - u(150) : 0) * 0)}px; height: ${LH}px; ${SK}; overflow-y: auto">
<sc-for list="{{ rows }}" as="s" hint-placeholder-count="6">
<button aria-pressed="{{ s.on }}" onClick="{{ s.go }}" style="${btn} display: flex; align-items: center; width: 100%; height: ${u(70)}px; margin-bottom: ${u(4)}px; background: {{ s.bg }}; color: {{ s.ink }}; text-align: left; transition: background 0.15s">
<span aria-hidden="true" style="width: ${u(92)}px; height: 100%; flex: none; background: {{ s.art }}"></span>
<span style="${UN}; flex: 1; min-width: 0; padding-left: ${u(20)}px"><span style="display: block; font-size: ${u(22)}px; font-weight: 500; ${cut}">{{ s.name }}</span><span style="display: block; font-size: ${u(16)}px; ${cut}">{{ s.by }}</span></span>
<span style="${UN}; font-size: ${u(24)}px; font-weight: 500">{{ s.n }}</span>
<span style="${UN}; width: ${u(60)}px; font-size: ${u(24)}px; font-weight: 600; text-align: center; color: {{ s.gink }}">{{ s.g }}</span></button>
</sc-for><p style="${UN}; margin: ${u(40)}px ${u(20)}px; font-size: ${u(20)}px">{{ none }}</p></div>
<div style="position: absolute; left: ${Math.round(ax - (H / 2 - u(150)) * T + u(34))}px; right: ${u(20)}px; bottom: ${u(112)}px">
<div style="font-size: ${u(tablet ? 50 : 38)}px; font-weight: 500; ${cut}">{{ sel.name }}</div><div style="font-size: ${u(18)}px; margin: ${u(2)}px 0 ${u(16)}px">{{ sel.by }}</div>${levels(u)}</div>
<div style="position: absolute; left: ${Math.round(ax - H / 2 * T + u(40))}px; bottom: ${u(30)}px; font-size: ${u(32)}px; font-weight: 500; font-variant-numeric: tabular-nums">{{ best }}<span style="margin-left: ${u(14)}px; font-weight: 600; color: {{ gink }}">{{ g }}</span></div>
<button onClick="{{ play }}" style="${btn} position: absolute; right: -${u(40)}px; bottom: 0; width: ${u(250)}px; height: ${u(92)}px; ${SK}; background: #fff; color: #000"><span style="${UN}; font-size: ${u(32)}px; font-weight: 600; margin-right: ${u(36)}px">{{ playText }}</span></button>
</sc-if>`;
  return page("Strips", size, body, core(start, "0", `v.cats.forEach((c) => { c.flex = c.open ? '1 1 0px' : '0 0 ${u(94)}px'; c.shade = c.open ? 'linear-gradient(rgba(0,0,0,${tablet ? 0.2 : 0.66}), rgba(0,0,0,0.84))' : 'linear-gradient(rgba(0,0,0,0.3), rgba(0,0,0,0.72) 78%)'; });`));
}

// 2: blocks. flat colour, one block zooms to nearly the whole screen, the others wait beside it --------------------------
function blocks(size, start) {
  const { W, H, s, tablet } = size, u = (n) => Math.round(n * s);
  const top = u(20), bar = u(76), AH = H - top - bar, sh = AH / 2 * T, left = Math.round(sh + u(10)), CW = Math.round(W - 2 * sh - u(20)), g = u(8), rail = u(tablet ? 210 : 176);
  const cols = tablet ? 4 : 4, th = u(tablet ? 140 : 146);
  const DW = u(tablet ? 440 : 392), gh = H - u(84), gs = gh / 2 * T, gridW = Math.round(W - DW - 2 * gs * 0 - u(70) - gs * 2 * (tablet ? 0.62 : 0.5)), gcols = tablet ? 4 : 3;
  const dl = W - DW, corner = Math.round(H / 2 * T);
  const body = `<sc-if value="{{ menu }}" hint-placeholder-val="{{ true }}">
<div style="position: absolute; left: ${left}px; top: ${top}px; width: ${CW}px; height: ${AH}px; ${SK}">
<sc-for list="{{ cats }}" as="c" hint-placeholder-count="5">
<section style="position: absolute; left: {{ c.x }}; top: {{ c.y }}; width: {{ c.w }}; height: {{ c.h }}; overflow: hidden; background: {{ c.tone }}; transition: left ${EASE}, top ${EASE}, width ${EASE}, height ${EASE}">
<sc-if value="{{ c.shut }}" hint-placeholder-val="{{ true }}">
<button aria-expanded="false" onClick="{{ c.go }}" style="${btn} position: absolute; inset: 0; width: 100%; background: transparent; text-align: left">
<span style="position: absolute; left: ${u(20)}px; right: ${u(20)}px; bottom: ${u(14)}px; transform: skewX(14.4deg)"><span style="display: block; font-size: {{ c.size }}; font-weight: 500; white-space: nowrap">{{ c.name }}</span><span style="display: block; font-size: ${u(17)}px; line-height: 1.35; text-wrap: balance; word-break: keep-all">{{ c.note }}</span></span></button>
</sc-if>
<sc-if value="{{ c.open }}" hint-placeholder-val="{{ true }}">
${tablet ? `<div aria-hidden="true" style="position: absolute; left: -${Math.round(sh)}px; right: -${Math.round(sh)}px; top: 0; height: ${AH - th * 2 - u(170)}px; background: {{ c.art }}"></div>` : ""}
<div style="position: absolute; right: 0; bottom: 0; width: ${CW - rail - g}px; padding: 0 ${u(14)}px ${u(14)}px; box-sizing: border-box">
<button aria-expanded="true" onClick="{{ c.go }}" style="${btn} display: block; width: 100%; height: ${u(tablet ? 96 : 68)}px; padding-left: ${u(18)}px; background: transparent; text-align: left"><h1 style="margin: 0; font-size: ${u(tablet ? 60 : 40)}px; font-weight: 500; white-space: nowrap; ${UN}">{{ c.name }}</h1></button>
<div style="max-height: ${AH - u(tablet ? 120 : 84)}px; overflow-y: auto; display: grid; grid-template-columns: repeat(${cols}, minmax(0, 1fr)); gap: ${g}px">
<sc-for list="{{ c.list }}" as="x" hint-placeholder-count="7">
${tile(u, th)}
</sc-for></div></div>
</sc-if>
</section>
</sc-for></div>
<div style="position: absolute; left: ${u(28)}px; right: ${u(28)}px; bottom: 0; height: ${bar}px; display: flex; align-items: center; justify-content: space-between; font-size: ${u(19)}px">
<button onClick="{{ full }}" style="${btn} height: ${u(64)}px; background: transparent">Full menu</button>
<button aria-expanded="{{ sheet }}" onClick="{{ more }}" style="${btn} height: ${u(64)}px; padding: 0 ${u(10)}px; background: transparent; font-weight: 500">Mods and settings</button></div>
</sc-if>
<sc-if value="{{ songs }}" hint-placeholder-val="{{ false }}">
<div aria-hidden="true" style="position: absolute; left: ${dl - u(6)}px; top: 0; width: ${DW + corner * 2}px; height: ${H}px; ${SK}; background: {{ tone }}; overflow: hidden"><div style="position: absolute; left: -${corner}px; right: 0; top: 0; height: ${u(tablet ? 640 : 196)}px; background: {{ sel.art }}"></div></div>
<div style="position: absolute; left: ${u(28)}px; top: ${u(12)}px; width: ${dl + corner - u(70)}px; display: flex; align-items: center; gap: ${u(22)}px">${backLink(u)}
<h1 style="margin: 0; flex: 1; min-width: 0; font-size: ${u(30)}px; font-weight: 500; ${cut}">{{ ch }}</h1>
${chipsRow(u)}</div>
<div style="position: absolute; left: ${Math.round(gs + u(8))}px; top: ${u(84)}px; width: ${Math.round(dl - gs - u(8) - u(16) + (tablet ? 0 : -u(4)) - (H / 2 - u(84) - gh / 2) * 0)}px; height: ${gh}px; ${SK}; overflow-y: auto">
<div style="display: grid; grid-template-columns: repeat(${gcols}, minmax(0, 1fr)); gap: ${g}px">
<sc-for list="{{ rows }}" as="s" hint-placeholder-count="8">
<button aria-pressed="{{ s.on }}" onClick="{{ s.go }}" style="${btn} position: relative; height: ${u(tablet ? 176 : 136)}px; overflow: hidden; background: {{ s.art }}; text-align: left">
<span aria-hidden="true" style="position: absolute; inset: 0; background: linear-gradient(rgba(0,0,0,0.05) 25%, rgba(0,0,0,0.82) 84%); box-shadow: inset 0 0 0 ${u(4)}px {{ s.edge }}"></span>
<span style="position: absolute; left: ${u(20)}px; right: ${u(14)}px; bottom: ${u(10)}px; transform: skewX(14.4deg)"><span style="display: block; font-size: ${u(19)}px; font-weight: 500; ${cut}">{{ s.name }}</span><span style="display: block; font-size: ${u(17)}px">{{ s.d }} {{ s.n }}<span style="margin-left: ${u(10)}px; font-weight: 600; color: {{ s.g2 }}">{{ s.g }}</span></span></span></button>
</sc-for></div><p style="${UN}; margin: ${u(40)}px ${u(20)}px; font-size: ${u(20)}px">{{ none }}</p></div>
<div style="position: absolute; right: ${u(20)}px; width: ${DW - u(tablet ? 10 : 34)}px; bottom: ${u(104)}px">
<div style="font-size: ${u(tablet ? 40 : 30)}px; font-weight: 500; ${cut}">{{ sel.name }}</div><div style="font-size: ${u(17)}px; margin: 0 0 ${u(12)}px; ${cut}">{{ sel.by }}</div>${levels(u, 74)}
<div style="margin-top: ${u(12)}px; font-size: ${u(28)}px; font-weight: 500; font-variant-numeric: tabular-nums">{{ best }}<span style="margin-left: ${u(12)}px; font-weight: 600; color: {{ gink }}">{{ g }}</span></div></div>
<button onClick="{{ play }}" style="${btn} position: absolute; left: ${dl - Math.round(H / 2 * T) + u(20)}px; right: 0; bottom: 0; height: ${u(88)}px; background: #fff; color: #000; clip-path: polygon(${Math.round(u(88) * T)}px 0, 100% 0, 100% 100%, 0 100%); font-size: ${u(32)}px; font-weight: 600">{{ playText }}</button>
</sc-if>
<sc-if value="{{ sheet }}" hint-placeholder-val="{{ false }}">
<button aria-label="Close" onClick="{{ more }}" style="${btn} position: absolute; inset: 0; width: 100%; background: rgba(0,0,0,0.6)"></button>
<div style="position: absolute; right: ${u(80)}px; bottom: ${bar}px; width: ${u(560)}px; ${SK}; display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: ${g}px">
<sc-for list="{{ mods }}" as="m" hint-placeholder-count="7">
<button onClick="{{ m.go }}" style="${btn} height: ${u(112)}px; background: #fff; color: #000"><span style="${UN}; font-size: ${u(17)}px; font-weight: 500; white-space: nowrap"><span style="display: block; margin-bottom: ${u(6)}px">${svg(u(30))}</span>{{ m.t }}</span></button>
</sc-for></div>
</sc-if>`;
  const layout = `const CW = ${CW}, AH = ${AH}, g = ${g}, R = ${rail}, open = st.cat != null, box = [[0, 0, 0.6, 0.5], [0.6, 0, 0.4, 0.5], [0, 0.5, 0.38, 0.5], [0.38, 0.5, 0.28, 0.5], [0.66, 0.5, 0.34, 0.5]]; let k = 0;
  v.cats.forEach((c) => { let r; if (c.open) r = [R + g, 0, CW - R - g, AH]; else if (open) { const h = (AH - 3 * g) / 4; r = [0, k++ * (h + g), R, h]; }
    else { const b = box[c.n]; r = [b[0] * CW + (b[0] ? g / 2 : 0), b[1] * AH + (b[1] ? g / 2 : 0), b[2] * CW - (b[0] && b[0] + b[2] < 0.99 ? g : g / 2), b[3] * AH - g / 2]; }
    [c.x, c.y, c.w, c.h] = r.map((n) => Math.round(n) + 'px'); c.size = open ? '${u(22)}px' : '${u(tablet ? 46 : 36)}px'; c.note = ${tablet ? "c.peek" : "open ? c.count + ' chapters' : c.peek"}; });
  v.rows.forEach((s) => { s.g2 = s.g === 'φ' ? '#f5f25b' : s.g === 'V' ? '#8db8ff' : '#ffffff'; });`;
  return page("Blocks", size, body, core(start, "null", layout));
}

// 3: lines. words only: the line tapped grows, its chapters or its levels unfold under it --------------------------------
function lines(size, start) {
  const { W, H, s, tablet } = size, u = (n) => Math.round(n * s), pad = u(44), ax = Math.round(W * (tablet ? 0.5 : 0.56));
  const chapters = tablet
    ? `<div style="display: grid; grid-template-columns: repeat(5, ${u(196)}px); gap: ${u(8)}px; padding: ${u(6)}px 0 ${u(14)}px ${u(20)}px">
<sc-for list="{{ c.list }}" as="x" hint-placeholder-count="7">
${tile(u, u(120)).replace("position: relative; height", `${SK}; position: relative; height`)}
</sc-for></div>`
    : `<div style="display: grid; grid-template-columns: repeat(3, ${u(214)}px)">
<sc-for list="{{ c.list }}" as="x" hint-placeholder-count="7">
<button aria-current="{{ x.last }}" onClick="{{ x.go }}" style="${btn} height: ${u(60)}px; background: transparent; white-space: nowrap; text-align: left"><span style="display: inline-block; padding: ${u(5)}px 0; font-size: ${u(25)}px; font-weight: 500; box-shadow: inset 0 -${u(3)}px 0 {{ x.line }}">{{ x.name }}</span></button>
</sc-for></div>`;
  const body = `<div aria-hidden="true" style="position: absolute; left: ${ax}px; top: 0; width: ${W}px; height: ${H}px; ${SK}; overflow: hidden"><div style="position: absolute; top: 0; bottom: 0; left: -${Math.round(H / 2 * T)}px; width: ${W - ax + Math.round(H * T)}px; background: {{ cover }}"></div><div style="position: absolute; inset: 0; background: {{ veil }}"></div></div>
<sc-if value="{{ menu }}" hint-placeholder-val="{{ true }}">
<div style="position: absolute; left: ${pad}px; ${tablet ? `bottom: ${u(40)}px` : "top: 0; height: 100%; justify-content: center"}; display: flex; flex-direction: column">
<sc-for list="{{ cats }}" as="c" hint-placeholder-count="5">
<section>
<button aria-expanded="{{ c.open }}" onClick="{{ c.go }}" style="${btn} display: flex; align-items: center; height: {{ c.h }}; background: transparent; text-align: left; white-space: nowrap; transition: height ${EASE}"><span style="font-size: {{ c.size }}; font-weight: {{ c.weight }}; transition: font-size ${EASE}">{{ c.name }}</span></button>
<sc-if value="{{ c.open }}" hint-placeholder-val="{{ true }}">${chapters}</sc-if>
</section>
</sc-for></div>
<div style="position: absolute; right: ${u(36)}px; bottom: ${tablet ? u(40) : 0}px; ${tablet ? "" : "height: 100%; justify-content: center;"} display: flex; flex-direction: column; align-items: flex-end">
<sc-for list="{{ mods }}" as="m" hint-placeholder-count="7">
<button onClick="{{ m.go }}" style="${btn} height: ${u(60)}px; padding-left: ${u(30)}px; background: transparent; font-size: ${u(20)}px; font-weight: 500; white-space: nowrap">{{ m.t }}</button>
</sc-for>
<button onClick="{{ full }}" style="${btn} height: ${u(60)}px; padding-left: ${u(30)}px; background: transparent; font-size: ${u(20)}px; font-weight: 500; white-space: nowrap">Full menu</button></div>
</sc-if>
<sc-if value="{{ songs }}" hint-placeholder-val="{{ false }}">
<div style="position: absolute; left: ${u(36)}px; right: ${pad}px; top: ${u(12)}px; display: flex; align-items: center; gap: ${u(26)}px">${backLink(u)}
<h1 style="margin: 0; flex: 1; min-width: 0; font-size: ${u(34)}px; font-weight: 600; ${cut}">{{ ch }}</h1>
${chipsRow(u)}</div>
<div style="position: absolute; left: ${pad}px; right: ${pad}px; top: ${u(84)}px; bottom: 0; overflow-y: auto">
<sc-for list="{{ rows }}" as="s" hint-placeholder-count="7">
<sc-if value="{{ s.shut }}" hint-placeholder-val="{{ true }}">
<button onClick="{{ s.go }}" style="${btn} display: flex; align-items: center; width: 100%; height: ${u(60)}px; background: transparent; text-align: left; font-size: ${u(23)}px">
<span style="width: ${u(tablet ? 520 : 440)}px; font-weight: 500; ${cut}">{{ s.name }}</span><span style="flex: 1; min-width: 0; font-size: ${u(18)}px; ${cut}">{{ s.by }}</span>
${tablet ? `<span style="width: ${u(150)}px; font-size: ${u(20)}px; font-variant-numeric: tabular-nums">{{ s.best }}</span>` : ""}<span style="width: ${u(80)}px; text-align: right; font-weight: 500">{{ s.n }}</span><span style="width: ${u(70)}px; text-align: right; font-weight: 600; color: {{ s.gink }}">{{ s.g }}</span></button>
</sc-if>
<sc-if value="{{ s.open }}" hint-placeholder-val="{{ false }}">
<div style="display: flex; align-items: center; justify-content: space-between; height: ${u(172)}px">
<div style="min-width: 0"><div style="font-size: ${u(44)}px; font-weight: 600; ${cut}">{{ s.name }}</div><div style="font-size: ${u(18)}px; margin: 0 0 ${u(12)}px">{{ s.by }}<span style="margin-left: ${u(22)}px; font-variant-numeric: tabular-nums">{{ best }}</span><span style="margin-left: ${u(10)}px; font-weight: 600">{{ g }}</span></div><div style="padding-left: ${u(8)}px">${levels(u)}</div></div>
<button onClick="{{ play }}" style="${btn} flex: none; width: ${u(220)}px; height: ${u(96)}px; margin-right: ${u(16)}px; ${SK}; background: #fff; color: #000"><span style="${UN}; font-size: ${u(32)}px; font-weight: 600">{{ playText }}</span></button></div>
</sc-if>
</sc-for><p style="margin: ${u(40)}px 0; font-size: ${u(20)}px">{{ none }}</p></div>
</sc-if>`;
  return page("Lines", size, body, core(start, "0", `v.cats.forEach((c) => { c.h = c.open ? '${u(tablet ? 96 : 76)}px' : '${u(tablet ? 64 : 60)}px'; c.size = c.open ? '${u(tablet ? 68 : 54)}px' : '${u(30)}px'; c.weight = c.open ? 600 : 300; });
  v.veil = v.songs ? 'rgba(0,0,0,0.72)' : 'linear-gradient(90deg, rgba(0,0,0,0.5), rgba(0,0,0,0.3) ${Math.round((W - ax) * 0.35)}px, rgba(0,0,0,0.82) ${Math.round((W - ax) * 0.74)}px)';`));
}

const STYLES = [["Strips", strips, "Kiểu 1: Lát", "{}"], ["Blocks", blocks, "Kiểu 2: Khối", "{}"], ["Lines", lines, "Kiểu 3: Dòng", "{}"]];
const boards = {}, notes = {}, files = {};
STYLES.forEach(([key, make, title], i) => {
  const y = i * 1760, songs = "{ songs: true }";
  const add = (name, size, start, x, dy, label) => { files[name] = make(size, start); boards[name] = { x, y: y + dy, w: size.W, h: size.H, title: label, page: "r3", is_interactive: true }; };
  add(key + "Phone.dc.html", PHONE, key === "Blocks" ? "{ cat: 0 }" : "{}", 0, 0, "Điện thoại: menu");
  add(key + "PhoneSongs.dc.html", PHONE, songs, 0, 660, "Điện thoại: danh sách bài");
  add(key + "Tablet.dc.html", TABLET, key === "Blocks" ? "{ cat: 0 }" : "{}", 1280, 0, "Tablet 11 inch: menu, cùng tỉ lệ thật với điện thoại");
  add(key + "TabletSongs.dc.html", TABLET, songs, 3088, 0, "Tablet 11 inch: danh sách bài");
  notes["r3" + key] = { x: key === "Blocks" ? -1280 : 0, y: y - 260, text: title, kind: "title1", maxW: 4800, page: "r3" };
});
files["BlocksPhoneShut.dc.html"] = blocks(PHONE, "{}");
boards["BlocksPhoneShut.dc.html"] = { x: -1280, y: 1760, w: 1200, h: 540, title: "Điện thoại: chưa mở nhóm nào", page: "r3", is_interactive: true };
files["BlocksPhoneMods.dc.html"] = blocks(PHONE, "{ cat: 2, mods: true }");
boards["BlocksPhoneMods.dc.html"] = { x: -1280, y: 2420, w: 1200, h: 540, title: "Điện thoại: mở nút mod", page: "r3", is_interactive: true };
notes.r3note = { x: 4896, y: 0, w: 420, page: "r3", text: "Điện thoại 6,7 inch và tablet 11 inch được vẽ cùng tỉ lệ thật, nên nhìn là so được cỡ nút.\n\nBấm nút ▷ trên khung để dùng thử: chạm nhóm để mở, chạm chapter để vào danh sách bài.\n\nCấp độ, điểm và việc xếp bài vào chapter chỉ là minh họa. Ảnh là hình vẽ thay thế. Icon hai thanh kiếm tạm ghi Other mod." };

for (const [name, text] of Object.entries(files)) fs.writeFileSync(path.join(root, name), text);
const index = JSON.parse(fs.readFileSync(path.join(root, "canvas.json"), "utf8"));
index.pages = [{ id: "r3", name: "Vòng 3: nhóm mở rộng" }, { id: "flow", name: "Vòng 2: chapter rồi chọn bài" }, { id: "round1", name: "Vòng 1: một màn" }];
index.launch = { view: "canvas", page: "r3" };
index.boards = { ...boards, ...index.boards };
index.order = [...Object.keys(files), ...index.order.filter((n) => !files[n])];
index.notes = { ...notes, ...index.notes };
fs.writeFileSync(path.join(root, "canvas.json"), JSON.stringify(index, null, 1));
export { tile, svg as modIcon, EASE, DATA as MENU };
console.log(Object.entries(files).map(([n, t]) => `${n} ${t.length}`).join("\n"));
