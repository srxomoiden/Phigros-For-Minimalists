// builds the preview artboards: shared sample data and helpers, one self-contained .dc.html each
import fs from "node:fs";
import path from "node:path";
const root = path.join(import.meta.dirname, "root", "project");
fs.mkdirSync(root, { recursive: true });

const DATA = `
const SONGS = [
 ['Glaciaxion','SunsetRay','Legacy',[1,7,12],{IN:996210},'#9fd8ff','#3a6fb0','#10243f',1],
 ['Eradication Catastrophe','NceS','Legacy',[3,7,13],{IN:981400},'#ff8a5c','#7a1f3a','#1d0d18',0],
 ['Credits','Frums','Legacy',[5,8,14],{IN:942100},'#e8e2d0','#6d6a7c','#1c1b24',0],
 ['Dlyrotz','Likey','Legacy',[4,8,13],{HD:1000000},'#b8f0c0','#2f7f78','#0d2426',0],
 ['Engine x Start!!','CrossingSound','Legacy',[3,7,13],{},'#ffd36b','#c2542e','#2a1210',0],
 ['Stasis','Maozon','Chapter 5',[4,9,13],{IN:989900},'#d3b6ff','#5b3fa8','#170f33',1],
 ['Leave All Behind','Aoi vs. siqlo','Chapter 5',[4,9,13],{},'#8fe3e0','#28607f','#0c1f2c',0],
 ['Sultan Rage','MonstDeath','Chapter 6',[5,10,14],{IN:957300},'#ffb347','#8a2b1d','#220b0a',0],
 ['Class Memories','Antistar feat. Ctymax','Single',[3,8,12],{IN:1000000},'#ffd9e6','#c4708f','#38192b',1],
 ['volcanic','DETRO','Chapter 6',[5,10,14],{IN:968800},'#ff6a3d','#5c1410','#190606',0],
 ['Nhelv','Silentroom','Side story 1',[6,11,14],{IN:991050},'#c7d4e8','#46618f','#111a2c',1],
 ['Burn','NceS','Single',[5,10,14],{},'#ffa07a','#a13226','#250c0c',0],
 ['Energy Synergy Matrix','Tanchiky','Chapter 7',[5,10,14],{HD:978000},'#8df0ff','#2a6dc9','#0b1b3d',0],
 ['Aleph-0','LeaF','Single',[6,12,15],{IN:934600},'#f2f2f2','#7b7f8d','#17181d',1],
 ['Chronostasis','黒皇帝','Single',[6,11,15],{IN:925700},'#c9a7ff','#4d2a8c','#130a28',0],
 ['PixelRebelz','Normal1zer','Chapter 7',[6,11,15],{},'#7dffb2','#1f7a5c','#08231b',0],
 ['Spasmodic','姜米條','Chapter 8',[7,12,15,16],{IN:958900,AT:901200},'#ff5d73','#4b1636','#14060f',0],
 ['Igallta','Se-U-Ra','Side story 1',[7,12,15,16],{IN:971300},'#ffe08a','#9c6a2c','#241708',1],
 ["Rrhar'il",'Team Grimoire','Side story 2',[7,12,15,16],{IN:948800},'#a8b7c9','#3f4b63','#0f131c',0],
 ['DESTRUCTION 3,2,1','Normal1zer vs. Broken Nerdz','Side story 3',[7,12,15,16],{},'#ff4d4d','#2b2f7a','#0c0c22',0],
 ['Distorted Fate','Sakuzyo','Side story 4',[7,13,15,16],{IN:939000},'#d9d9e8','#5a5f7f','#12131d',0],
 ['DESULTORY SIGNALS','technoplanet','Chapter 9',[7,12,15,16],{},'#ff8f70','#3d2226','#0d0a0c',0]
].map((s, id) => ({ id, name: s[0], by: s[1], at: s[2], lv: s[3], rec: s[4], star: !!s[8],
  art: 'radial-gradient(55% 75% at 28% 22%, ' + s[5] + ', transparent 72%), radial-gradient(75% 85% at 78% 62%, ' + s[6] + ', transparent 75%), ' + s[7] }));
const SETS = ['Legacy', 'Chapter 4', 'Chapter 5', 'Chapter 6', 'Chapter 7', 'Chapter 8', 'Chapter 9', 'Side story 1', 'Side story 2', 'Side story 3', 'Side story 4', 'Single', 'Rizline', 'vivid/stasis', 'Muse Dash', 'KALPA', 'Lanota', 'Arcaea', 'HyuN', 'WAVEAT'];
const D = ['EZ', 'HD', 'IN', 'AT'];
const TINT = { EZ: '#0a7d1d', HD: '#0067a3', IN: '#c51414', AT: '#4a4a4a' };
const grade = (r) => r == null ? '' : r >= 1000000 ? 'φ' : r >= 990000 ? 'V' : r >= 920000 ? 'S' : r >= 880000 ? 'A' : 'B';
const ink = (g) => g === 'φ' ? '#f5f25b' : g === 'V' ? '#8db8ff' : '#ffffff';
const score = (r) => r == null ? 'Not played' : String(r).padStart(7, '0');
const levels = (s, d, pick) => s.lv.map((n, i) => ({ d: D[i], n, on: D[i] === d ? 'true' : 'false',
  bg: D[i] === d ? TINT[D[i]] : 'rgba(0,0,0,0.62)', edge: D[i] === d ? '#ffffff' : 'rgba(255,255,255,0.28)', go: () => pick(D[i]) }));
`;

const SK = "transform: skewX(-14.4deg)", UN = "display: inline-block; transform: skewX(14.4deg)";
const icon = (d, s = 24) => `<svg aria-hidden="true" width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">${d}</svg>`;
const I = {
  search: '<circle cx="11" cy="11" r="7"></circle><path d="m20 20-4-4"></path>',
  grid: '<path d="M7 4h4L9 20H5zM15 4h4l-2 16h-4z"></path>',
  more: '<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"></path>',
  settings: '<path d="M4 7h9M17 7h3M4 12h3M11 12h9M4 17h9M17 17h3"></path><circle cx="15" cy="7" r="2"></circle><circle cx="9" cy="12" r="2"></circle><circle cx="15" cy="17" r="2"></circle>',
  star: '<path d="m12 4 2.4 5 5.6.8-4 3.9.9 5.5L12 16.6l-4.9 2.6.9-5.5-4-3.9 5.6-.8z"></path>',
  back: '<path d="M20 6H9L4 12l5 6h11zM12 10l4 4M16 10l-4 4"></path>',
};
const btn = "font: inherit; color: inherit; border: 0; cursor: pointer; padding: 0; margin: 0;";

const page = (title, body, logic, extra = "") => `<!doctype html>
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
a{color:#fff}a:hover{color:#ccc}
button:focus-visible{outline:3px solid #f5f25b;outline-offset:-3px}
*{scrollbar-width:none}
</style>
</helmet>
<div style="position: relative; width: 1200px; height: 540px; overflow: hidden; background: #000; color: #fff; font-family: Saira, sans-serif; font-size: 20px; line-height: 1.2; user-select: none">
<div aria-hidden="true" style="position: absolute; inset: -60px; background: {{ sel.art }}; filter: blur(36px) brightness(0.34)"></div>
${body}
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{"$preview":{"width":1200,"height":540}}'>
${DATA}${extra}
class Component extends DCLogic {
${logic}
}
</script>
</body>
</html>
`;

// the corner Play every direction shares: under the right thumb, the game's stripe on its left
const play = `<button aria-label="Play" onClick="{{ play }}" style="${btn} position: absolute; right: -40px; bottom: 0; width: 250px; height: 98px; ${SK}; background: #fff; color: #000; border-left: 6px solid #000; box-shadow: -6px 0 0 #fff">
<span style="${UN}; font-size: 34px; font-weight: 600; margin-right: 34px">{{ playText }}</span></button>`;
const tab = (t, go) => `<button onClick="{{ ${go} }}" style="${btn} height: 100%; padding: 0 22px; background: transparent; display: flex; align-items: center"><span style="${UN}; font-size: 18px; font-weight: 500; white-space: nowrap">${t}</span></button>`;
const searchTab = `<a href="Search.dc.html" style="height: 100%; padding: 0 22px; display: flex; align-items: center; text-decoration: none; color: #fff"><span style="${UN}; font-size: 18px; font-weight: 500">Search</span></a>`;
const corner = (...tabs) => `<div style="position: absolute; right: -30px; top: 0; height: 66px; ${SK}; background: #000; border-left: 6px solid #fff; display: flex; padding-right: 30px">${tabs.join("\n")}</div>`;
const full = `<sc-if value="{{ full }}" hint-placeholder-val="{{ false }}">
<div style="position: absolute; inset: 0; background: #000; display: flex; align-items: center; justify-content: center"><p style="margin: 0; font-size: 26px; text-align: center; line-height: 1.4">The game's own menu shows here,<br>with every chapter, tab and event.</p>
<div style="position: absolute; left: -30px; top: 0; height: 66px; ${SK}; background: #fff; color: #000; padding-left: 30px">${tab("Quick menu", "shut")}</div></div></sc-if>`;
const setGrid = `<div style="position: absolute; left: 34px; top: 24px; width: 676px; display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 10px">
<sc-for list="{{ sets }}" as="c" hint-placeholder-count="20">
<button onClick="{{ c.go }}" style="${btn} position: relative; height: 90px; overflow: hidden; background: {{ c.art }}; text-align: left">
<span aria-hidden="true" style="position: absolute; inset: 0; background: rgba(0,0,0,0.58)"></span>
<span style="position: absolute; left: 22px; bottom: 12px; transform: skewX(14.4deg); font-size: 19px; font-weight: 500; white-space: nowrap">{{ c.name }}</span></button>
</sc-for></div>`;
const levelRow = (left, top, w = 78, h = 62) => `<div style="position: absolute; left: ${left}px; top: ${top}px; display: flex; gap: 8px">
<sc-for list="{{ levels }}" as="l" hint-placeholder-count="4">
<button aria-pressed="{{ l.on }}" onClick="{{ l.go }}" style="${btn} width: ${w}px; height: ${h}px; ${SK}; background: {{ l.bg }}; box-shadow: inset 0 0 0 1.5px {{ l.edge }}">
<span style="${UN}; font-size: 26px; font-weight: 600">{{ l.n }}</span><span style="${UN}; font-size: 15px; margin-left: 6px">{{ l.d }}</span></button>
</sc-for></div>`;
const playLogic = `play = () => { this.setState({ playing: true }); clearTimeout(this.t); this.t = setTimeout(() => this.setState({ playing: false }), 900); };
componentWillUnmount() { clearTimeout(this.t); }
open = () => this.setState({ full: true });
shut = () => this.setState({ full: false });`;

// A: a ruler of levels under the left thumb ----------------------------------------------------------------------
const A = page("A: Level ruler", `
<div style="position: absolute; left: -70px; top: 0; width: 240px; height: 540px; ${SK}; background: #000; border-right: 6px solid #fff; padding-top: 25px; box-sizing: border-box">
<sc-for list="{{ ruler }}" as="r" hint-placeholder-count="7">
<button aria-label="{{ r.label }}" aria-pressed="{{ r.on }}" onClick="{{ r.go }}" style="${btn} display: flex; align-items: center; justify-content: flex-end; width: 100%; height: 70px; padding-right: 30px; background: transparent; visibility: {{ r.vis }}">
<span style="${UN}; font-size: {{ r.size }}; font-weight: {{ r.weight }}; color: {{ r.ink }}; font-variant-numeric: tabular-nums">{{ r.n }}</span></button>
</sc-for></div>
<div style="position: absolute; left: 262px; top: 16px; display: flex; align-items: center; gap: 10px">
<h1 style="margin: 0 14px 0 0; font-size: 30px; font-weight: 500; white-space: nowrap">{{ count }}</h1>
<sc-for list="{{ chips }}" as="c" hint-placeholder-count="3">
<button aria-pressed="{{ c.on }}" onClick="{{ c.go }}" style="${btn} height: 58px; padding: 0 20px; ${SK}; background: {{ c.bg }}; color: {{ c.ink }}">
<span style="${UN}; font-size: 18px; font-weight: 500; white-space: nowrap">{{ c.t }}</span></button>
</sc-for></div>
<div style="position: absolute; left: 196px; top: 92px; width: 446px; height: 448px; ${SK}; overflow-y: auto">
<sc-for list="{{ rows }}" as="s" hint-placeholder-count="6">
<button aria-pressed="{{ s.on }}" onClick="{{ s.go }}" style="${btn} display: flex; align-items: center; width: 100%; height: 66px; margin-bottom: 8px; background: {{ s.bg }}; color: {{ s.ink }}; text-align: left">
<span aria-hidden="true" style="width: 78px; height: 66px; flex: none; background: {{ s.art }}"></span>
<span style="${UN}; flex: 1; min-width: 0; padding-left: 16px; font-size: 20px; font-weight: 500; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{{ s.name }}</span>
<span style="${UN}; font-size: 17px; text-align: right; white-space: nowrap">{{ s.tag }}</span>
<span style="${UN}; width: 50px; font-size: 26px; font-weight: 600; text-align: center; color: {{ s.gink }}">{{ s.g }}</span></button>
</sc-for>
<sc-if value="{{ none }}" hint-placeholder-val="{{ false }}"><p style="margin: 60px 0 0; text-align: center; ${UN}; width: 100%; font-size: 20px">{{ none }}</p></sc-if>
</div>
<div aria-hidden="true" style="position: absolute; left: 726px; top: 0; width: 560px; height: 280px; ${SK}; overflow: hidden"><div style="position: absolute; inset: 0 -90px; background: {{ sel.art }}"></div></div>
${corner(searchTab, tab("{{ pickText }}", "pick"), tab("Full menu", "open"))}
<div style="position: absolute; left: 692px; top: 292px; width: 490px">
<div style="font-size: 36px; font-weight: 500; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{{ sel.name }}</div>
<div style="font-size: 18px; margin-top: 2px; color: #d6d6d6">{{ sel.by }}</div></div>
${levelRow(675, 374, 74, 60)}
<div style="position: absolute; left: 640px; top: 466px; font-variant-numeric: tabular-nums"><div style="font-size: 32px; font-weight: 500">{{ best }}</div><div style="font-size: 17px; color: #d6d6d6">{{ bestText }}</div></div>
${play}
<sc-if value="{{ picking }}" hint-placeholder-val="{{ false }}"><div style="position: absolute; left: 172px; top: 0; width: 1200px; height: 540px; ${SK}; overflow: hidden; background: #000">
<div style="position: absolute; left: 78px; top: 0; width: 840px">${setGrid}</div></div>
${corner(tab("Back", "pick"))}</sc-if>
${full}`, `
state = { level: 14, set: '', picking: false, id: 10, d: 'IN', f: {} };
${playLogic}
charts(level) { const out = []; SONGS.forEach((s) => s.lv.forEach((n, i) => { if (n === level) out.push({ s, d: D[i] }); })); return out; }
renderVals() {
  const { level, set, picking, id, d, f } = this.state, sel = SONGS[id];
  const toLevel = (n) => { const first = this.charts(n)[0]; this.setState(first ? { set: '', picking: false, level: n, id: first.s.id, d: first.d } : { set: '', picking: false, level: n }); };
  const ruler = [-3, -2, -1, 0, 1, 2, 3].map((k) => { const n = level + k, a = Math.abs(k); return { n, label: 'Level ' + n, on: k || set ? 'false' : 'true',
    vis: n >= 1 && n <= 16 ? 'visible' : 'hidden', size: ['78px', '42px', '30px', '24px'][a], weight: k || set ? 300 : 600, ink: k || set ? '#c4c4c4' : '#ffffff', go: () => toLevel(n) }; });
  const pool = set ? SONGS.filter((s) => s.at === set).map((s) => ({ s, d: 'IN' })) : this.charts(level);
  const list = pool.filter(({ s, d }) => (!f.new || s.rec[d] == null) && (!f.fc || !(s.rec[d] >= 990000)) && (!f.star || s.star));
  const rows = list.map(({ s, d: dd }) => { const on = s.id === id && (set || dd === d), g = grade(s.rec[dd]); return { name: s.name, art: s.art, tag: set ? dd + ' ' + s.lv[D.indexOf(dd)] : dd, g, on: on ? 'true' : 'false',
    bg: on ? '#ffffff' : 'rgba(0,0,0,0.55)', ink: on ? '#000000' : '#ffffff', gink: on ? '#000000' : ink(g), go: () => this.setState({ id: s.id, d: dd }) }; });
  const chips = [['new', 'Unplayed'], ['fc', 'No FC'], ['star', 'Starred']].map(([k, t]) => ({ t, on: f[k] ? 'true' : 'false', bg: f[k] ? '#ffffff' : 'rgba(0,0,0,0.62)', ink: f[k] ? '#000000' : '#ffffff',
    go: () => this.setState({ f: { ...f, [k]: !f[k] } }) }));
  return { sel, ruler, rows, chips, picking, pick: () => this.setState({ picking: !picking }), pickText: 'Collections',
    sets: SETS.map((name, i) => ({ name, art: SONGS[(i * 5 + 3) % SONGS.length].art, go: () => { const first = SONGS.find((s) => s.at === name); this.setState({ set: name, picking: false, ...(first ? { id: first.id, d: 'IN' } : {}) }); } })),
    none: rows.length ? '' : pool.length ? 'Nothing left. Turn off a filter to see more.' : set ? 'The preview has no songs from ' + set + '.' : 'No charts at level ' + level + '.',
    count: set || list.length + (list.length === 1 ? ' chart' : ' charts'), bestText: sel.rec[d] == null ? '' : 'Best score', best: score(sel.rec[d]),
    levels: levels(sel, d, (x) => this.setState(set ? { d: x } : { d: x, level: sel.lv[D.indexOf(x)] })), full: !!this.state.full, open: this.open, shut: this.shut, play: this.play, playText: this.state.playing ? 'Loading' : 'Play' };
}`);

// B: one song and four words ---------------------------------------------------------------------------------------
const B = page("B: Quiet home", `
<div style="position: absolute; left: 470px; top: 0; width: 860px; height: 540px; ${SK}; overflow: hidden; border-left: 6px solid #fff; background: #000">
<sc-if value="{{ hero }}" hint-placeholder-val="{{ true }}">
<div aria-hidden="true" style="position: absolute; inset: 0 -90px; background: {{ sel.art }}"></div>
<div aria-hidden="true" style="position: absolute; left: 0; right: 0; bottom: 0; height: 330px; background: linear-gradient(transparent, rgba(0,0,0,0.86) 62%)"></div>
</sc-if>
<sc-if value="{{ listing }}" hint-placeholder-val="{{ false }}">
<div style="position: absolute; left: 34px; top: 20px; width: 620px; height: 520px; overflow-y: auto">
<sc-for list="{{ rows }}" as="s" hint-placeholder-count="7">
<button onClick="{{ s.go }}" style="${btn} display: flex; align-items: center; width: 100%; height: 66px; margin-bottom: 8px; background: #1d1d1d; text-align: left">
<span aria-hidden="true" style="width: 110px; height: 66px; flex: none; background: {{ s.art }}"></span>
<span style="${UN}; flex: 1; min-width: 0; padding-left: 20px; font-size: 22px; font-weight: 500; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{{ s.name }}</span>
<span style="${UN}; width: 80px; font-size: 18px; text-align: right">{{ s.lv }}</span>
<span style="${UN}; width: 60px; font-size: 26px; font-weight: 600; text-align: center; color: {{ s.gink }}">{{ s.g }}</span></button>
</sc-for>
<p style="margin: 40px 0 0 60px; ${UN}; font-size: 20px">{{ none }}</p></div></sc-if>
<sc-if value="{{ picking }}" hint-placeholder-val="{{ false }}">
${setGrid}</sc-if>
</div>
<nav style="position: absolute; left: -80px; top: 52px; width: 480px; ${SK}">
<sc-for list="{{ nav }}" as="n" hint-placeholder-count="4">
<button aria-pressed="{{ n.on }}" onClick="{{ n.go }}" style="${btn} display: block; width: 100%; height: 82px; background: {{ n.bg }}; color: {{ n.ink }}; text-align: right; padding-right: 40px">
<span style="${UN}; font-size: 40px; font-weight: {{ n.weight }}; white-space: nowrap">{{ n.t }}</span></button>
</sc-for></nav>
<div style="position: absolute; left: -40px; bottom: 0; height: 74px; ${SK}; background: #000; border-right: 6px solid #fff; display: flex; padding-left: 50px">
<sc-if value="{{ away }}" hint-placeholder-val="{{ false }}">${tab("Back", "back")}</sc-if>
${searchTab}
${tab("Full menu", "open")}</div>
<sc-if value="{{ hero }}" hint-placeholder-val="{{ true }}">
<div style="position: absolute; left: 500px; top: 268px; width: 660px">
<div style="font-size: 19px">{{ why }}</div>
<h1 style="margin: 0; font-size: 56px; font-weight: 500; line-height: 1.1; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{{ sel.name }}</h1>
<div style="font-size: 20px">{{ sel.by }}</div></div>
${levelRow(476, 384, 84, 62)}
<div style="position: absolute; left: 446px; top: 468px; font-variant-numeric: tabular-nums; display: flex; align-items: baseline; gap: 16px"><span style="font-size: 34px; font-weight: 500">{{ best }}</span><span style="font-size: 30px; font-weight: 600; color: {{ gink }}">{{ g }}</span></div>
${play}
</sc-if>
${full}`, `
state = { view: 'home', id: 17, d: 'IN', why: 'Last played' };
${playLogic}
renderVals() {
  const { view, id, d } = this.state, sel = SONGS[id];
  const open = (s, why) => this.setState({ view: 'home', id: s.id, d: D[Math.min(2, s.lv.length - 1)], why });
  const lists = { recent: [17, 5, 9, 0, 13, 7, 18, 10], starred: SONGS.filter((s) => s.star).map((s) => s.id), all: SONGS.map((s) => s.id).sort((a, b) => SONGS[a].name.localeCompare(SONGS[b].name)) };
  const ids = view.startsWith('set:') ? SONGS.filter((s) => s.at === view.slice(4)).map((s) => s.id) : lists[view] || [];
  const NAV = [['recent', 'Recent'], ['starred', 'Starred'], ['sets', 'Collections'], ['all', 'All songs']];
  const at = view.startsWith('set:') ? 'sets' : view;
  const nav = NAV.map(([k, t]) => ({ t, on: k === at ? 'true' : 'false', bg: k === at ? '#ffffff' : 'transparent', ink: k === at ? '#000000' : '#ffffff', weight: k === at ? 600 : 300,
    go: () => this.setState({ view: k === view ? 'home' : k }) }));
  const sets = SETS.map((name, i) => ({ name, art: SONGS[(i * 5 + 3) % SONGS.length].art, go: () => this.setState({ view: 'set:' + name }) }));
  const g = grade(sel.rec[d]);
  return { sel, nav, sets, away: view !== 'home', back: () => this.setState({ view: view.startsWith('set:') ? 'sets' : 'home' }), none: ids.length || view === 'sets' ? '' : 'The preview has no songs from ' + view.slice(4) + '.', hero: view === 'home', picking: view === 'sets', listing: view !== 'home' && view !== 'sets', why: this.state.why, best: score(sel.rec[d]), g, gink: ink(g),
    rows: ids.map((i) => { const s = SONGS[i], r = grade(s.rec.IN); return { name: s.name, art: s.art, lv: 'IN ' + s.lv[2], g: r, gink: ink(r), go: () => open(s, 'Selected') }; }),
    levels: levels(sel, d, (x) => this.setState({ d: x })), full: !!this.state.full, open: this.open, shut: this.shut, play: this.play, playText: this.state.playing ? 'Loading' : 'Play' };
}`);

// C: collections, songs and every level at once ---------------------------------------------------------------------
const C = page("C: One-screen browser", `
<div style="position: absolute; left: -70px; top: 0; width: 330px; height: 540px; ${SK}; background: #000; border-right: 6px solid #fff; overflow-y: auto; box-sizing: border-box">
<sc-for list="{{ sets }}" as="c" hint-placeholder-count="9">
<button aria-pressed="{{ c.on }}" onClick="{{ c.go }}" style="${btn} display: flex; align-items: center; justify-content: flex-end; gap: 16px; width: 100%; height: 60px; padding-right: 26px; background: {{ c.bg }}; color: {{ c.ink }}">
<span style="${UN}; font-size: 22px; font-weight: {{ c.weight }}; white-space: nowrap">{{ c.name }}</span></button>
</sc-for></div>
<div style="position: absolute; left: 356px; top: 16px; display: flex; align-items: center; gap: 22px">
<h1 style="margin: 0; font-size: 30px; font-weight: 500; white-space: nowrap">{{ set }}</h1>
<button onClick="{{ sort }}" style="${btn} height: 58px; padding: 0 22px; ${SK}; background: rgba(0,0,0,0.62)"><span style="${UN}; font-size: 18px; font-weight: 500; white-space: nowrap">{{ sortText }}</span></button></div>
<div style="position: absolute; left: 284px; top: 88px; width: 560px; height: 452px; ${SK}; overflow-y: auto">
<sc-for list="{{ rows }}" as="s" hint-placeholder-count="6">
<div style="display: flex; align-items: center; height: 68px; margin-bottom: 8px; background: {{ s.bg }}">
<button onClick="{{ s.go }}" style="${btn} flex: 1; min-width: 0; height: 68px; background: transparent; text-align: left; overflow: hidden">
<span style="${UN}; padding-left: 22px; font-size: 21px; font-weight: 500; white-space: nowrap">{{ s.name }}</span></button>
<sc-for list="{{ s.cells }}" as="l" hint-placeholder-count="4">
<button aria-label="{{ l.label }}" onClick="{{ l.go }}" style="${btn} width: 64px; height: 68px; flex: none; background: {{ l.bg }}; box-shadow: inset 1.5px 0 0 rgba(255,255,255,0.16); visibility: {{ l.vis }}">
<span style="${UN}; font-size: 24px; font-weight: 600; font-variant-numeric: tabular-nums">{{ l.n }}</span><br><span style="${UN}; font-size: 17px; font-weight: 600; color: {{ l.gink }}">{{ l.g }}</span></button>
</sc-for></div>
</sc-for></div>
<div style="position: absolute; left: 890px; top: 0; width: 420px; height: 236px; ${SK}; overflow: hidden"><div aria-hidden="true" style="position: absolute; inset: 0 -70px; background: {{ sel.art }}"></div></div>
${corner(searchTab, tab("Full menu", "open"))}
<div style="position: absolute; left: 900px; top: 250px; width: 284px">
<div style="font-size: 28px; font-weight: 500; line-height: 1.15">{{ sel.name }}</div>
<div style="font-size: 17px; margin-top: 4px; color: #d6d6d6">{{ sel.by }}</div></div>
<div style="position: absolute; left: 872px; top: 362px; font-variant-numeric: tabular-nums"><div style="font-size: 34px; font-weight: 500">{{ best }}</div><div style="font-size: 18px">{{ picked }}</div></div>
${play}
${full}`, `
state = { set: 'Legacy', id: 0, d: 'IN', by: 0 };
${playLogic}
renderVals() {
  const { set, id, d, by } = this.state, sel = SONGS[id];
  const names = ['All songs', 'Starred', 'Legacy', 'Chapter 5', 'Chapter 6', 'Chapter 7', 'Chapter 8', 'Chapter 9', 'Side story 1', 'Side story 2', 'Side story 3', 'Side story 4', 'Single'];
  const of = (n) => SONGS.filter((s) => n === 'All songs' || n === 'Starred' && s.star || s.at === n);
  const sets = names.map((name) => ({ name, on: name === set ? 'true' : 'false', bg: name === set ? '#ffffff' : 'transparent', ink: name === set ? '#000000' : '#ffffff', weight: name === set ? 600 : 400,
    go: () => this.setState({ set: name, id: of(name)[0].id }) }));
  const order = [() => 0, (a, b) => b.lv[2] - a.lv[2], (a, b) => a.name.localeCompare(b.name)][by];
  const rows = of(set).sort(order).map((s) => ({ name: s.name, bg: s.id === id ? 'rgba(255,255,255,0.2)' : 'rgba(0,0,0,0.55)', go: () => this.setState({ id: s.id, d: s.lv[D.indexOf(d)] ? d : 'IN' }),
    cells: D.map((x, i) => { const g = grade(s.rec[x]) || '\\u00a0', on = s.id === id && x === d; return { n: s.lv[i] || 0, g, gink: on ? '#ffffff' : ink(g), label: s.name + ' ' + x + ' ' + (s.lv[i] || ''), vis: s.lv[i] ? 'visible' : 'hidden', bg: on ? TINT[x] : 'transparent', go: () => { if (s.lv[i]) this.setState({ id: s.id, d: x }); } }; }) }));
  return { sel, sets, rows, set, best: score(sel.rec[d]), picked: d + ' ' + sel.lv[D.indexOf(d)], sort: () => this.setState({ by: (by + 1) % 3 }), sortText: ['In game order', 'Hardest first', 'By name'][by],
    full: !!this.state.full, open: this.open, shut: this.shut, play: this.play, playText: this.state.playing ? 'Loading' : 'Play' };
}`);

// search: the mod's own keys, as it can't read the system keyboard while the player types --------------------------------
const S = page("Search, for any direction", `
<div style="position: absolute; left: 200px; top: 14px; height: 66px; display: flex; align-items: center; gap: 16px">
<span aria-hidden="true">${icon(I.search, 32)}</span>
<h1 style="margin: 0; font-size: 44px; font-weight: 500; min-width: 20px; white-space: nowrap">{{ q }}</h1>
<sc-if value="{{ empty }}" hint-placeholder-val="{{ false }}"><span style="font-size: 20px">Tap the first letters of a song or artist</span></sc-if></div>
<div style="position: absolute; left: -30px; top: 0; height: 66px; ${SK}; background: #000; border-right: 6px solid #fff; padding-left: 40px"><a href="ChapterGrid.dc.html" style="height: 100%; padding: 0 24px; display: flex; align-items: center; text-decoration: none; color: #fff"><span style="${UN}; font-size: 18px; font-weight: 500">Back</span></a></div>
<div style="position: absolute; left: 58px; bottom: 18px; width: 470px; ${SK}; display: grid; grid-template-columns: repeat(6, minmax(0, 1fr)); gap: 7px">
<sc-for list="{{ keys }}" as="k" hint-placeholder-count="27">
<button aria-label="{{ k.label }}" onClick="{{ k.go }}" style="${btn} height: 74px; background: {{ k.bg }}; color: {{ k.ink }}; box-shadow: inset 0 0 0 1.5px {{ k.edge }}">
<span style="${UN}; font-size: 28px; font-weight: 500">{{ k.t }}</span></button>
</sc-for>
<button aria-label="Delete a letter" onClick="{{ del }}" style="${btn} height: 74px; background: #000; grid-column: span 2"><span style="${UN}">${icon(I.back, 30)}</span></button>
<button onClick="{{ clear }}" style="${btn} height: 74px; background: #000"><span style="${UN}; font-size: 19px; font-weight: 500">Clear</span></button></div>
<div style="position: absolute; left: 610px; top: 0; width: 700px; height: 540px; ${SK}; border-left: 6px solid #fff; background: rgba(0,0,0,0.72); box-sizing: border-box; padding-top: 20px">
<div style="height: 408px; overflow-y: auto">
<sc-for list="{{ rows }}" as="s" hint-placeholder-count="6">
<button aria-pressed="{{ s.on }}" onClick="{{ s.go }}" style="${btn} display: flex; align-items: center; width: 472px; height: 72px; margin: 0 0 8px 26px; background: {{ s.bg }}; color: {{ s.ink }}; text-align: left">
<span aria-hidden="true" style="width: 100px; height: 72px; flex: none; background: {{ s.art }}"></span>
<span style="${UN}; flex: 1; min-width: 0; padding-left: 20px"><span style="display: block; font-size: 22px; font-weight: 500; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{{ s.name }}</span><span style="display: block; font-size: 16px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{{ s.by }}</span></span>
<span style="${UN}; width: 80px; font-size: 18px; text-align: center">{{ s.lv }}</span></button>
</sc-for></div></div>
${levelRow(592, 456, 76, 66)}
${play}
${full}`, `
state = { q: 'D', id: 20, d: 'IN' };
${playLogic}
match(q) { const words = (t) => t.toUpperCase().split(/[^A-Z0-9]+/).filter(Boolean); return SONGS.filter((s) => !q || [...words(s.name), ...words(s.by)].some((w) => w.startsWith(q))); }
renderVals() {
  const { q } = this.state, found = this.match(q).sort((a, b) => a.name.localeCompare(b.name));
  const sel = found.find((s) => s.id === this.state.id) || found[0] || SONGS[0];
  const keys = [...'ABCDEFGHIJKLMNOPQRSTUVWXYZ', '0'].map((t) => { const live = this.match(q + t).length > 0; return { t, label: 'Letter ' + t, bg: live ? 'rgba(0,0,0,0.7)' : 'rgba(0,0,0,0.25)', ink: live ? '#ffffff' : '#8d8d8d', edge: live ? 'rgba(255,255,255,0.4)' : 'transparent',
    go: () => { if (live) this.setState({ q: q + t }); } }; });
  const d = sel.lv[D.indexOf(this.state.d)] ? this.state.d : 'IN';
  return { sel, q, keys, levels: levels(sel, d, (x) => this.setState({ d: x })), empty: !q, del: () => this.setState({ q: q.slice(0, -1) }), clear: () => this.setState({ q: '' }),
    rows: found.map((s) => { const on = s.id === sel.id; return { name: s.name, by: s.by, art: s.art, lv: 'IN ' + s.lv[2], on: on ? 'true' : 'false', bg: on ? '#ffffff' : '#1d1d1d', ink: on ? '#000000' : '#ffffff', go: () => this.setState({ id: s.id }) }; }),
    full: !!this.state.full, open: this.open, shut: this.shut, play: this.play, playText: this.state.playing ? 'Loading' : 'Play' };
}`);

// second round: chapters on a screen of their own, then the songs of the one tapped ------------------------------------
const FLOW = `
[['Cipher','gmtn.','Legacy',[4,8,13],{IN:972300},'#9ff0d0','#23708a','#0a1f2b',0],
 ['HumaN','SOTUI','Legacy',[3,7,13],{IN:993800},'#ffc6a8','#a3484a','#270f16',1],
 ['Winter ↑cube↓','SIHanatsuka','Legacy',[4,9,13],{},'#e4f3ff','#6b9ad6','#152641',0]].forEach((s) => SONGS.push({ id: SONGS.length, name: s[0], by: s[1], at: s[2], lv: s[3], rec: s[4], star: !!s[8],
  art: 'radial-gradient(55% 75% at 28% 22%, ' + s[5] + ', transparent 72%), radial-gradient(75% 85% at 78% 62%, ' + s[6] + ', transparent 75%), ' + s[7] }));
const CHAPTERS = ['All songs', 'Single', ...SETS.filter((n) => n !== 'Single'), 'GOOD', 'OverRapid', 'Rising Sun Traxx'].map((name, i) => {
  if (name === 'All songs') return { name, songs: SONGS, art: SONGS[19].art };
  const songs = SONGS.filter((s) => s.at === name), want = 7 + i % 4;
  if (name !== 'Legacy') for (let k = 0; songs.length < want; k++) { const s = SONGS[(i * 5 + k * 3) % SONGS.length]; if (!songs.includes(s)) songs.push(s); }
  return { name, songs, art: songs[0].art };
});
`;
const songScreen = `<sc-if value="{{ listing }}" hint-placeholder-val="{{ true }}">
<div style="position: absolute; left: -30px; top: 0; height: 66px; ${SK}; background: #000; border-right: 6px solid #fff; padding-left: 34px">${tab("Chapters", "back")}</div>
<h1 style="position: absolute; left: 172px; top: 16px; margin: 0; width: 222px; font-size: 28px; font-weight: 500; line-height: 58px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{{ set }}</h1>
<div style="position: absolute; left: 414px; top: 16px; display: flex; gap: 10px">
<sc-for list="{{ chips }}" as="c" hint-placeholder-count="3">
<button aria-pressed="{{ c.on }}" onClick="{{ c.go }}" style="${btn} height: 58px; padding: 0 18px; ${SK}; background: {{ c.bg }}; color: {{ c.ink }}">
<span style="${UN}; font-size: 18px; font-weight: 500; white-space: nowrap">{{ c.t }}</span></button>
</sc-for></div>
<div style="position: absolute; left: 86px; top: 92px; width: 556px; height: 448px; ${SK}; overflow-y: auto">
<sc-for list="{{ rows }}" as="s" hint-placeholder-count="6">
<button aria-pressed="{{ s.on }}" onClick="{{ s.go }}" style="${btn} display: flex; align-items: center; width: 100%; height: 68px; margin-bottom: 8px; background: {{ s.bg }}; color: {{ s.ink }}; text-align: left">
<span aria-hidden="true" style="width: 104px; height: 68px; flex: none; background: {{ s.art }}"></span>
<span style="${UN}; flex: 1; min-width: 0; padding-left: 20px"><span style="display: block; font-size: 22px; font-weight: 500; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{{ s.name }}</span><span style="display: block; font-size: 16px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{{ s.by }}</span></span>
<span style="${UN}; font-size: 18px; text-align: right; white-space: nowrap">{{ s.tag }}</span>
<span style="${UN}; width: 58px; font-size: 28px; font-weight: 600; text-align: center; color: {{ s.gink }}">{{ s.g }}</span></button>
</sc-for>
<p style="margin: 60px 0 0; text-align: center; ${UN}; width: 100%; font-size: 20px">{{ none }}</p>
</div>
<div aria-hidden="true" style="position: absolute; left: 740px; top: 0; width: 560px; height: 280px; ${SK}; overflow: hidden"><div style="position: absolute; inset: 0 -90px; background: {{ sel.art }}"></div></div>
${corner(searchTab, tab("Full menu", "open"))}
<div style="position: absolute; left: 706px; top: 292px; width: 476px">
<div style="font-size: 36px; font-weight: 500; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{{ sel.name }}</div>
<div style="font-size: 18px; margin-top: 2px; color: #d6d6d6">{{ sel.by }}</div></div>
${levelRow(689, 374, 74, 60)}
<div style="position: absolute; left: 654px; top: 466px; font-variant-numeric: tabular-nums"><div style="font-size: 32px; font-weight: 500">{{ best }}</div><div style="font-size: 17px; color: #d6d6d6">{{ bestText }}</div></div>
${play}
</sc-if>`;
const flowLogic = (start) => `
state = { listing: false, set: 'Legacy', id: 0, d: 'IN', by: 0, f: {}, ...${start} };
${playLogic}
back = () => this.setState({ listing: false });
enter = (name) => { const c = CHAPTERS.find((x) => x.name === name); this.setState((s) => ({ listing: true, set: name, f: {}, id: s.set === name ? s.id : c.songs[0].id })); };
renderVals() {
  const { listing, set, id, by, f } = this.state, sel = SONGS[id], chapter = CHAPTERS.find((c) => c.name === set);
  const has = (s) => s.lv[D.indexOf(this.state.d)] ? this.state.d : 'IN', d = has(sel);
  const order = [() => 0, (a, b) => b.lv[D.indexOf(has(b))] - a.lv[D.indexOf(has(a))], (a, b) => a.name.localeCompare(b.name)][by];
  const list = chapter.songs.filter((s) => (!f.fc || !(s.rec[has(s)] >= 990000)) && (!f.star || s.star)).sort(order);
  const rows = list.map((s) => { const on = s.id === id, x = has(s), g = grade(s.rec[x]); return { name: s.name, by: s.by, art: s.art, tag: x + ' ' + s.lv[D.indexOf(x)], g, on: on ? 'true' : 'false',
    bg: on ? '#ffffff' : 'rgba(0,0,0,0.55)', ink: on ? '#000000' : '#ffffff', gink: on ? '#000000' : ink(g), go: () => this.setState({ id: s.id }) }; });
  const chips = [{ t: ['Game order', 'By level', 'By name'][by], on: 'false', go: () => this.setState({ by: (by + 1) % 3 }) },
    ...[['fc', 'No FC'], ['star', 'Starred']].map(([k, t]) => ({ t, on: f[k] ? 'true' : 'false', go: () => this.setState({ f: { ...f, [k]: !f[k] } }) }))]
    .map((c) => ({ ...c, bg: c.on === 'true' ? '#ffffff' : 'rgba(0,0,0,0.62)', ink: c.on === 'true' ? '#000000' : '#ffffff' }));
  const chapters = CHAPTERS.map((c) => { const on = c.name === set; return { name: c.name, art: c.art, count: c.songs.length + ' songs', on: on ? 'true' : 'false', edge: on ? '#ffffff' : 'transparent',
    bg: on ? '#ffffff' : 'transparent', ink: on ? '#000000' : '#ffffff', weight: on ? 600 : 300, go: () => this.enter(c.name),
    pick: () => on ? this.enter(c.name) : this.setState({ set: c.name, id: c.songs[0].id, f: {} }) }; });
  const names = chapter.songs.slice(0, 3).map((s) => s.name).join(', ');
  return { sel, set, rows, chips, chapters, listing, choosing: !listing, cover: chapter.art, inside: names + (chapter.songs.length > 3 ? ' and ' + (chapter.songs.length - 3) + ' more' : ''),
    none: rows.length ? '' : 'Nothing left. Turn off a filter to see more.', back: this.back, enter: () => this.enter(set), best: score(sel.rec[d]), bestText: sel.rec[d] == null ? '' : 'Best score',
    levels: levels(sel, d, (x) => this.setState({ d: x })), full: !!this.state.full, open: this.open, shut: this.shut, play: this.play, playText: this.state.playing ? 'Loading' : 'Play' };
}`;
const grid = `<sc-if value="{{ choosing }}" hint-placeholder-val="{{ true }}">
<h1 style="position: absolute; left: 44px; top: 12px; margin: 0; font-size: 34px; font-weight: 500; line-height: 58px">Chapters</h1>
${corner(searchTab, tab("Full menu", "open"))}
<div style="position: absolute; left: 82px; top: 88px; width: 1036px; height: 452px; ${SK}; overflow-y: auto">
<div style="display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); gap: 10px">
<sc-for list="{{ chapters }}" as="c" hint-placeholder-count="24">
<button aria-current="{{ c.on }}" onClick="{{ c.go }}" style="${btn} position: relative; height: 100px; overflow: hidden; background: {{ c.art }}; text-align: left">
<span aria-hidden="true" style="position: absolute; inset: 0; background: linear-gradient(rgba(0,0,0,0.12), rgba(0,0,0,0.78) 78%); box-shadow: inset 0 0 0 4px {{ c.edge }}"></span>
<span style="position: absolute; left: 24px; bottom: 12px; transform: skewX(14.4deg); white-space: nowrap"><span style="display: block; font-size: 23px; font-weight: 500">{{ c.name }}</span><span style="display: block; font-size: 16px">{{ c.count }}</span></span></button>
</sc-for></div></div>
</sc-if>`;
const strip = `<sc-if value="{{ choosing }}" hint-placeholder-val="{{ true }}">
<div aria-hidden="true" style="position: absolute; left: 390px; top: 0; width: 940px; height: 540px; ${SK}; overflow: hidden"><div style="position: absolute; inset: 0 -90px; background: {{ cover }}"></div>
<div style="position: absolute; left: 0; right: 0; bottom: 0; height: 360px; background: linear-gradient(transparent, rgba(0,0,0,0.88) 58%)"></div></div>
<div style="position: absolute; left: -80px; top: 0; width: 476px; height: 540px; ${SK}; background: #000; border-right: 6px solid #fff; box-sizing: border-box; overflow-y: auto">
<sc-for list="{{ chapters }}" as="c" hint-placeholder-count="24">
<button aria-current="{{ c.on }}" onClick="{{ c.pick }}" style="${btn} display: block; width: 100%; height: 72px; background: {{ c.bg }}; color: {{ c.ink }}; text-align: right; padding-right: 34px">
<span style="${UN}; font-size: 30px; font-weight: {{ c.weight }}; white-space: nowrap">{{ c.name }}</span></button>
</sc-for></div>
${corner(searchTab, tab("Full menu", "open"))}
<h1 style="position: absolute; left: 424px; top: 296px; margin: 0; font-size: 60px; font-weight: 500; line-height: 1.1; white-space: nowrap">{{ set }}</h1>
<p style="position: absolute; left: 406px; top: 376px; margin: 0; width: 560px; font-size: 20px; line-height: 1.4">{{ inside }}</p>
${play.replace('aria-label="Play" onClick="{{ play }}"', 'onClick="{{ enter }}"').replace("{{ playText }}", "Open")}
</sc-if>`;
const G = page("Chapters as a grid, then songs", `${grid}\n${songScreen}\n${full}`, flowLogic("{}"), FLOW);
const L = page("Chapters as a list, then songs", `${strip}\n${songScreen}\n${full}`, flowLogic("{}"), FLOW);
const T = page("Song list of one chapter", `${grid}\n${songScreen}\n${full}`, flowLogic("{ listing: true, id: 5 }").replace("id: 5", "id: 0"), FLOW);

const files = { "ChapterGrid.dc.html": G, "ChapterList.dc.html": L, "SongList.dc.html": T, "Search.dc.html": S, "Main.dc.html": A, "QuietHome.dc.html": B, "OneScreen.dc.html": C };
for (const [name, text] of Object.entries(files)) fs.writeFileSync(path.join(root, name), text);
const at = (x, y, title, page) => ({ x, y, w: 1200, h: 540, title, page, is_interactive: true });
const TITLE = "Phigros minimal menu";
fs.writeFileSync(path.join(root, "canvas.json"), JSON.stringify({
  v: 3, createdOnFiles: { v: 1, at: "2026-12-31T10:30:00Z" }, title: TITLE, launch: { view: "canvas", page: "flow" },
  pages: [{ id: "flow", name: "Chapter rồi chọn bài" }, { id: "round1", name: "Vòng 1: một màn" }],
  boards: { "ChapterGrid.dc.html": at(0, 0, "1: Chapter dạng lưới", "flow"), "ChapterList.dc.html": at(1280, 0, "2: Chapter dạng danh sách", "flow"),
    "SongList.dc.html": at(0, 660, "Danh sách bài, dùng chung cho cả 2 kiểu", "flow"), "Search.dc.html": at(1280, 660, "Tìm bài, lối tắt không bắt buộc", "flow"),
    "Main.dc.html": at(0, 0, "A: Thước độ khó", "round1"), "QuietHome.dc.html": at(1280, 0, "B: Màn chính yên tĩnh", "round1"), "OneScreen.dc.html": at(0, 660, "C: Duyệt trong một màn", "round1") },
  order: Object.keys(files),
  notes: {
    flowhead: { x: 0, y: -260, text: "Chọn chapter trước, rồi mới chọn bài", kind: "title1", maxW: 2480, page: "flow" },
    flownote: { x: 2560, y: 0, w: 360, page: "flow", text: "Bấm nút ▷ trên khung 1 hoặc 2, chạm một chapter để vào danh sách bài, bấm Chapters ở góc trái trên để quay lại.\n\nFull menu là lối về menu gốc của game.\n\nCấp độ, điểm, hạng và việc xếp bài vào chapter chỉ là số liệu minh họa. Ảnh bìa là hình vẽ thay thế." },
    head: { x: 0, y: -260, text: "Vòng 1: chapter và bài chung một màn", kind: "title1", maxW: 2480, page: "round1" },
    sample: { x: 2560, y: 0, w: 360, page: "round1", text: "Ba hướng của vòng 1, giữ lại để so sánh.\n\nCấp độ, điểm, hạng và việc xếp bài vào chapter chỉ là số liệu minh họa." },
  }, designSystems: [],
}, null, 1));
console.log(Object.entries(files).map(([n, t]) => `${n} ${t.length}`).join("\n"));
