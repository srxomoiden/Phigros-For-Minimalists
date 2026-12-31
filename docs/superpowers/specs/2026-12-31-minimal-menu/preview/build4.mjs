// fourth round: the song list for long collections, three ways to find a song, in the strip style picked for the menu.
// runs after build.mjs and build3.mjs and adds its page. phone and tablet at the same real scale (7.74 px to the mm)
import fs from "node:fs";
import path from "node:path";
const root = path.join(import.meta.dirname, "root", "project");
const T = 0.2568, SK = "transform: skewX(-14.4deg)", UN = "display: inline-block; transform: skewX(14.4deg)";
const btn = "font: inherit; color: inherit; border: 0; cursor: pointer; padding: 0; margin: 0;";
const cut = "white-space: nowrap; overflow: hidden; text-overflow: ellipsis";
const PHONE = { W: 1200, H: 540, s: 1, tablet: false }, TABLET = { W: 1728, H: 1296, s: 1.15, tablet: true };
const ICON = {
  back: "M15 5l-7 7 7 7", search: "M11 4a7 7 0 1 0 0 14a7 7 0 0 0 0-14 M20.5 20.5L16 16",
  random: "M3 7h3.5c5 0 6 10 11 10H21 M3 17h3.5c1.6 0 2.8-1 3.8-2.4 M13.4 9.4C14.4 8 15.6 7 17.5 7H21 M18 4l3 3-3 3 M18 14l3 3-3 3",
  bot: "M6 9h12a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2z M12 9V5H9 M2 14h2 M20 14h2 M9 13v2 M15 13v2",
  clock: "M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18 M12 7v5l3 2", filter: "M4 6h16 M7 12h10 M10 18h4", x: "M6 6l12 12 M18 6L6 18", turn: "M7 4v16 M3.500 16.500L7 20l3.500-3.500 M17 20V4 M13.500 7.500L17 4l3.500 3.500",
  star: "M12 3l2.750 5.700 6.250.850-4.550 4.350 1.120 6.200L12 17.100 6.430 20.100l1.120-6.200L3 9.550l6.250-.850z",
};
const svg = (size, d, fill = "none") => `<svg aria-hidden="true" width="${size}" height="${size}" viewBox="0 0 24 24" fill="${fill}" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" style="flex: none"><path d="${d}"></path></svg>`;

// 34 songs with the levels made up for the preview, and a player's records made with the game's own formulas
const DATA = `
const art = (a, b, c, k) => [
  'radial-gradient(circle at 70% 36%, ' + a + ' 0 11%, transparent 11.5%), linear-gradient(104deg, transparent 0 40%, ' + a + '44 40% 42%, transparent 42% 55%, ' + a + '2b 55% 61%, transparent 61%), linear-gradient(170deg, ' + b + ', ' + c + ' 82%)',
  'linear-gradient(0deg, ' + c + ' 0 24%, transparent 24.4%), radial-gradient(ellipse 46% 62% at 38% 76%, ' + a + ', transparent 72%), linear-gradient(' + c + ', ' + b + ')',
  'radial-gradient(circle at 30% 58%, transparent 0 17%, ' + a + ' 17.3% 18.6%, transparent 19% 31%, ' + a + '88 31.3% 32.2%, transparent 32.6%), radial-gradient(circle at 30% 58%, ' + b + ', ' + c + ' 78%)',
  'conic-gradient(from 205deg at 62% 40%, ' + c + ', ' + b + ' 42deg, ' + a + ' 55deg, ' + b + ' 68deg, ' + c + ' 150deg, ' + b + ' 236deg, ' + c + ')'][k % 4];
const rnd = (i) => { const x = Math.sin(i * 127.1 + 11.7) * 43758.5453; return x - Math.floor(x); };
const D = ['EZ', 'HD', 'IN', 'AT'], TINT = { EZ: '#0a7d1d', HD: '#0067a3', IN: '#c51414', AT: '#4a4a4a' };
const SONGS = [
 ['Alice in a xxxxxxxx','Nagiha',[5,9,15],'#bcd3ff','#6f8fd6','#1c2547',1], ['Glaciaxion','SunsetRay',[1,7,12],'#9fd8ff','#3a6fb0','#10243f',1],
 ['Eradication Catastrophe','NceS',[3,7,13],'#ff8a5c','#7a1f3a','#1d0d18',0], ['Credits','Frums',[5,8,14],'#e8e2d0','#6d6a7c','#1c1b24',0],
 ['Dlyrotz','Likey',[4,8,13],'#b8f0c0','#2f7f78','#0d2426',0], ['Engine x Start!!','CrossingSound',[3,7,13],'#ffd36b','#c2542e','#2a1210',0],
 ['Cipher','gmtn.',[4,8,13],'#9ff0d0','#23708a','#0a1f2b',0], ['HumaN','SOTUI',[3,7,13],'#ffc6a8','#a3484a','#270f16',1],
 ['Winter ↑cube↓','SIHanatsuka',[4,9,13],'#e4f3ff','#6b9ad6','#152641',0], ['Stasis','Maozon',[4,9,13],'#d3b6ff','#5b3fa8','#170f33',1],
 ['Leave All Behind','Aoi vs. siqlo',[4,9,13],'#8fe3e0','#28607f','#0c1f2c',0], ['Sultan Rage','MonstDeath',[5,10,14],'#ffb347','#8a2b1d','#220b0a',0],
 ['Class Memories','Antistar feat. Ctymax',[3,8,12],'#ffd9e6','#c4708f','#38192b',1], ['volcanic','DETRO',[5,10,14],'#ff6a3d','#5c1410','#190606',0],
 ['Nhelv','Silentroom',[6,11,14],'#c7d4e8','#46618f','#111a2c',1], ['Burn','NceS',[5,10,14],'#ffa07a','#a13226','#250c0c',0],
 ['Energy Synergy Matrix','Tanchiky',[5,10,14],'#8df0ff','#2a6dc9','#0b1b3d',0], ['Aleph-0','LeaF',[6,12,15],'#f2f2f2','#7b7f8d','#17181d',1],
 ['Chronostasis','黒皇帝',[6,11,15],'#c9a7ff','#4d2a8c','#130a28',0], ['PixelRebelz','Normal1zer',[6,11,15],'#7dffb2','#1f7a5c','#08231b',0],
 ['Spasmodic','姜米條',[7,12,15,16],'#ff5d73','#4b1636','#14060f',0], ['Igallta','Se-U-Ra',[7,12,15,16],'#ffe08a','#9c6a2c','#241708',1],
 ["Rrhar'il",'Team Grimoire',[7,12,15,16],'#a8b7c9','#3f4b63','#0f131c',0], ['DESTRUCTION 3,2,1','Normal1zer vs. Broken Nerdz',[7,12,15,16],'#ff4d4d','#2b2f7a','#0c0c22',0],
 ['Distorted Fate','Sakuzyo',[7,13,15,16],'#d9d9e8','#5a5f7f','#12131d',0], ['DESULTORY SIGNALS','technoplanet',[7,12,15,16],'#ff8f70','#3d2226','#0d0a0c',0],
 ['インフェルノシティ','',[6,11,15],'#ff9d5c','#6b1f2a','#18090c',0], ['After ZABANIYA (MUG Edit)','',[6,12,15],'#ffcf70','#74401d','#1c1008',0],
 ['G.V.N. (Glitter,Vomitus and Neon)','',[6,11,15],'#ff8ae0','#4a2a8f','#120a26',0], ['Kerberos','',[6,12,15],'#ff6b6b','#40202f','#11080c',0],
 ['SIGMA','',[6,12,15],'#9fc6ff','#28407a','#0a1124',0], ['BANGING STRIKE','',[6,12,15],'#ffe45c','#7f5a12','#1f1604',0],
 ['c.s.q.n.','',[6,12,15],'#a6ffe6','#1d6a6a','#071d1f',0], ['Poison AND÷OR Affection','',[6,12,15],'#e58bff','#5a1f6e','#17081d',0],
].map((s, id) => ({ id, name: s[0], by: s[1], lv: s[2], star: !!s[6], art: art(s[3], s[4], s[5], id), first: /[a-z]/i.test(s[0][0]) ? s[0][0].toUpperCase() : '#' }));
const CHARTS = SONGS.flatMap((s) => s.lv.map((n, j) => { const i = s.id * 5 + j, h = (k) => rnd(i + k * 1000), c = n + Math.floor(h(1) * 10) / 10;
  const played = h(2) < (n < 10 ? 0.2 : n < 13 ? 0.55 : n < 16 ? 0.84 : 0.55), fc = h(3) < (n < 13 ? 0.8 : n < 14 ? 0.6 : n < 15 ? 0.35 : n < 16 ? 0.08 : 0);
  let acc = n < 13 ? 99.4 + h(4) : n < 14 ? 98.9 + 1.2 * h(4) : n < 15 ? 98 + 1.9 * h(4) : n < 16 ? 96.6 + 2.9 * h(4) : 91 + 6 * h(4); acc = fc ? Math.min(100, Math.round(acc * 100) / 100) : Math.min(99.8, Math.round(acc * 100) / 100);
  const combo = fc ? 1 : 0.25 + 0.65 * h(5), score = Math.round(9000 * acc + 100000 * combo), worth = (a) => a < 70 ? 0 : c * (a - 55) ** 2 / 2025;
  return { s, d: D[j], n, c, key: s.id + D[j], rec: played ? { acc, fc, score, combo, rks: worth(acc) } : null }; }));
const PLAYED = CHARTS.filter((c) => c.rec).sort((a, b) => b.rec.rks - a.rec.rks), BEST = PLAYED.slice(0, 27), LAST = BEST[BEST.length - 1].rec.rks;
const RKS = (BEST.reduce((t, c) => t + c.rec.rks, 0) + PLAYED.filter((c) => c.rec.acc === 100).slice(0, 3).reduce((t, c) => t + c.rec.rks, 0)) / 30;
// the accuracy that would add 0.01 to the RKS
CHARTS.forEach((c) => { c.need = 55 + 45 * Math.sqrt(((BEST.includes(c) ? c.rec.rks : LAST) + 0.3) / c.c); });
const STEPS = [[1000000, 'φ'], [960000, 'V'], [920000, 'S'], [880000, 'A'], [820000, 'B'], [700000, 'C']];
const grade = (r) => !r ? '' : (STEPS.find(([n]) => r.score >= n) || [0, 'F'])[1];
const ink = (r) => grade(r) === 'φ' ? '#f5f25b' : r && r.fc ? '#8db8ff' : '#ffffff';
const next = (r) => [...STEPS].reverse().find(([n]) => n > r.score);
const cap = (n) => String(n).replace(/\\B(?=(\\d{3})+$)/g, ',');
const TESTS = { new: ['Not played', (c) => !c.rec], fc: ['No FC', (c) => !(c.rec && c.rec.fc)], star: ['Starred', (c) => c.s.star], low: ['Below V', (c) => !(c.rec && c.rec.score >= 960000)], up: ['Raises RKS', (c) => c.need <= 100 && !(c.rec && c.rec.acc >= c.need)] };
const SORTS = { Level: (a, b) => b.c - a.c, Name: (a, b) => a.s.name.localeCompare(b.s.name), Score: (a, b) => (b.rec ? b.rec.score : 0) - (a.rec ? a.rec.score : 0) };
const BARS = [[1, 9], [10, 10], [11, 11], [12, 12], [13, 13], [14, 14], [15, 15], [16, 16]];
const GRADES = ['φ', 'FC', 'V', 'S', 'A', 'New'], MODES = ['Level', 'Name', 'Grade'];
const GOALS = {
  'Raise RKS': [(c) => c.need <= 100 && c.rec && c.rec.acc < c.need, (a, b) => (a.need - a.rec.acc) - (b.need - b.rec.acc), (c) => [c.need.toFixed(2) + '%', 'now ' + c.rec.acc.toFixed(2) + '%']],
  'Next grade': [(c) => c.rec && c.rec.score < 960000, (a, b) => (next(a.rec)[0] - a.rec.score) - (next(b.rec)[0] - b.rec.score), (c) => ['+' + cap(next(c.rec)[0] - c.rec.score), grade(c.rec) + ' to ' + next(c.rec)[1]]],
  'Full combo': [(c) => c.rec && !c.rec.fc, (a, b) => b.rec.combo - a.rec.combo, (c) => [Math.floor(c.rec.combo * 100) + '%', 'longest combo']],
  'Not played': [(c) => !c.rec, (a, b) => b.c - a.c, (c) => [c.d + ' ' + c.n, 'not played']],
  'Starred': [(c) => c.s.star, (a, b) => b.c - a.c, (c) => [grade(c.rec) || 'New', c.d + ' ' + c.n]],
  'All songs': [() => true, (a, b) => b.c - a.c, (c) => [grade(c.rec) || 'New', c.d + ' ' + c.n]],
};
`;

const logic = (kind, start, size) => `
state = { mode: 'Level', at: 15, key: '0IN', f: {}, dif: {}, lo: 0, hi: 7, sort: 'Level', open: false, goal: 'Raise RKS', only: 0, sw: {}, stars: {}, q: '', typing: false, say: '', ...${start} };
play = () => { this.setState({ playing: true }); clearTimeout(this.t); this.t = setTimeout(() => this.setState({ playing: false }), 900); };
componentWillUnmount() { clearTimeout(this.t); }
pool(st) {
  const ok = (c) => Object.keys(TESTS).every((k) => !st.f[k] || TESTS[k][1](c)), d = st.key.slice(-2);
  ${kind === "ruler" ? `const same = (s) => s.lv.length > D.indexOf(d) ? d : 'IN', best = CHARTS.filter((c) => c.d === same(c.s));
  if (st.mode === 'Level') return CHARTS.filter(ok).map((c) => [c.n, c]);
  if (st.mode === 'Name') return best.filter(ok).map((c) => [c.s.first, c]);
  return best.filter(ok).map((c) => [!c.rec ? 'New' : c.rec.fc && grade(c.rec) !== 'φ' ? 'FC' : 'BCF'.includes(grade(c.rec)) ? 'A' : grade(c.rec), c]);`
  : kind === "filter" ? `const some = Object.values(st.dif).some(Boolean);
  return CHARTS.filter((c) => ok(c) && c.n >= BARS[st.lo][0] && c.n <= BARS[st.hi][1] && (!some || st.dif[c.d])).sort(SORTS[st.sort]);`
  : `const [test, sort] = GOALS[st.goal]; return CHARTS.filter((c) => test(c) && (!st.only || c.n === st.only)).sort(sort);`}
}
scale(st, pool) {
  return st.mode === 'Level' ? Array.from({ length: 16 }, (_, i) => 16 - i) : st.mode === 'Name' ? [...new Set(SONGS.map((s) => s.first))].sort() : GRADES;
}
under(st, pool) { return pool.filter(([v]) => v === st.at).map(([, c]) => c).sort(st.mode === 'Level' ? SORTS.Level : SORTS.Name); }
renderVals() {
  const st = this.state, set = (x) => this.setState(x), pool = this.pool(st), sel = CHARTS.find((c) => c.key === st.key), s = sel.s, starred = st.stars[s.id] ?? s.star;
  // changing what's listed picks its first song, unless the one picked is still there
  const to = (x) => { const n = { ...st, ...x }; ${kind === "ruler" ? "const all = this.pool(n); if (all.length && !x.at && !all.some(([v]) => v === n.at)) { const sc = this.scale(n, all), i = sc.indexOf(n.at); n.at = sc.filter((v) => all.some(([w]) => w === v)).sort((a, b) => Math.abs(sc.indexOf(a) - i) - Math.abs(sc.indexOf(b) - i))[0]; } const list = this.under(n, all);" : "const list = this.pool(n);"}
    set({ ...x, ${kind === "ruler" ? "at: n.at, " : ""}...(list.length && !list.some((c) => c.key === st.key) ? { key: list[0].key } : {}) }); };
  const now = st.key.slice(-2), hits = st.q && CHARTS.filter((c) => c.d === (c.s.lv.length > D.indexOf(now) ? now : 'IN') && (c.s.name + ' ' + c.s.by).toLowerCase().includes(st.q.toLowerCase())).sort(SORTS.Name);
  const list = hits || ${kind === "ruler" ? "this.under(st, pool)" : "pool"};
  const rows = list.map((c) => { const on = c.key === st.key, g = grade(c.rec), fig = ${kind === "goal" ? "(hits ? GOALS['All songs'] : GOALS[st.goal])[2](c)" : "['', '']"};
    return { name: c.s.name, by: c.s.by, art: c.s.art, tag: c.d + ' ' + c.n, sub: ${kind === "goal" ? "c.d + ' ' + c.n + (c.s.by ? '  ' + c.s.by : '')" : "c.s.by"}, c: ${kind === "ruler" ? "st.mode === 'Level' ? c.d + ' ' + c.c.toFixed(1) : c.d + ' ' + c.n" : "c.d + ' ' + c.n"}, g: g || 'New', gsize: g ? '1em' : '0.72em', big: fig[0], small: fig[1],
      on: on ? 'true' : 'false', bg: on ? '#ffffff' : 'transparent', ink: on ? '#000000' : '#ffffff', gink: on ? '#000000' : ink(c.rec), go: () => set({ key: c.key }) }; });
  const flag = (t, on, go) => ({ t, go, on: on ? 'true' : 'false', line: on ? '#ffffff' : 'transparent', weight: on ? 600 : 400, bg: on ? '#ffffff' : 'rgba(255,255,255,0.14)', ink: on ? '#000000' : '#ffffff' });
  const test = (k) => flag(TESTS[k][0], st.f[k], () => to({ f: { ...st.f, [k]: !st.f[k] } }));
  const v = { rows, art: s.art, name: s.name, nsize: s.name.length > 28 ? '0.68em' : s.name.length > 19 ? '0.84em' : '1em', by: s.by, sel, back: () => set({ say: 'This goes back to the chapters.' }), title: 'All songs',
    none: rows.length ? '' : hits ? 'No song or artist has that in its name.' : 'Nothing matches. Turn off a filter to see more.', starred, plain: !starred, star: () => set({ stars: { ...st.stars, [s.id]: !starred } }), starOn: starred ? 'true' : 'false',
    levels: s.lv.map((n, i) => { const on = D[i] === sel.d; return { d: D[i], n, on: on ? 'true' : 'false', bg: on ? TINT[D[i]] : 'rgba(255,255,255,0.14)', base: on ? '#ffffff' : 'transparent', go: () => set({ key: s.id + D[i]${kind === "ruler" ? ", ...(st.mode === 'Level' ? { at: n } : {})" : ""} }) }; }),
    best: sel.rec ? String(sel.rec.score).padStart(7, '0') : 'Not played', acc: sel.rec ? sel.rec.acc.toFixed(2) + '%' : '', g: grade(sel.rec), gink: ink(sel.rec), rks: RKS.toFixed(3),
    switches: ['Mirror', 'Practice', 'Modifiers'].map((t) => flag(t, st.sw[t], () => set({ sw: { ...st.sw, [t]: !st.sw[t] } }))),
    auto: () => set({ say: 'Autoplay plays ' + s.name + '.' }), replays: () => set({ say: 'The replays of ' + s.name + ' open here.' }), play: this.play, playText: st.playing ? 'Loading' : 'Play',
    search: () => set({ typing: true }), typing: st.typing, resting: !st.typing, hunting: !!st.q, free: !st.q, found: list.length + (list.length === 1 ? ' song' : ' songs') + ' for “' + st.q + '”', forget: () => set({ q: '' }),
    typed: (e) => { if (!e || !e.target) return; const q = e.target.value.trim(), first = CHARTS.find((c) => c.d === 'IN' && q && (c.s.name + ' ' + c.s.by).toLowerCase().includes(q.toLowerCase())); set({ typing: false, q, ...(first ? { key: first.key } : {}) }); }, field: (el) => { if (el && el.focus) el.focus(); }, entered: (e) => { if (e && e.key === 'Enter') e.target.blur(); }, random: () => { if (list.length) set({ key: list[Math.floor(Math.random() * list.length)].key }); },
    said: !!st.say, say: st.say, quiet: () => set({ say: '' }) };
  ${kind === "ruler" ? `const scale = this.scale(st, pool), i = scale.indexOf(st.at), many = scale.map((x) => pool.filter(([w]) => w === x).length), most = Math.max(1, ...many), room = ${size.tablet ? 16 : 7};
  const from = ${size.tablet ? "Math.max(0, Math.min(i - 8, scale.length - room))" : "i - 3"};
  v.ruler = Array.from({ length: ${size.tablet ? "Math.min(room, scale.length)" : "room"} }, (_, k) => { const j = from + k, x = scale[j], a = Math.abs(j - i), there = x !== undefined;
    return { x: there ? String(x) : '', label: there ? st.mode + ' ' + x + ', ' + many[j] : 'none', vis: there ? 'visible' : 'hidden', on: a ? 'false' : 'true', now: !a, tick: there ? Math.round(6 + 38 * many[j] / most) + 'px' : '0px', bar: a ? 'rgba(255,255,255,0.55)' : '#ffffff', count: there ? many[j] + (many[j] === 1 ? ' chart' : ' charts') : '',
      h: a ? '${size.tablet ? 64 : ""}' + (${size.tablet ? "''" : "[0, 64, 60, 59][a]"}) + 'px' : '${size.tablet ? 118 : 90}px', size: a ? ${size.tablet ? "'32px'" : "['', '36px', '28px', '23px'][a]"} : (String(x).length > 2 ? '${size.tablet ? 50 : 40}px' : '${size.tablet ? 80 : 66}px'), weight: a ? 400 : 600, go: () => { if (there) to({ at: x }); } }; });
  v.modes = MODES.map((m) => flag(m, st.mode === m, () => { const at = m === 'Level' ? sel.n : m === 'Name' ? s.first : !sel.rec ? 'New' : grade(sel.rec); to({ mode: m, at }); }));
  v.mode = 'By ' + st.mode.toLowerCase(); v.turn = v.modes[(MODES.indexOf(st.mode) + 1) % 3].go;
  v.chips = ['new', 'fc', 'star'].map(test);`
  : kind === "filter" ? `const many = BARS.map(([a, b]) => CHARTS.filter((c) => c.n >= a && c.n <= b).length), most = Math.max(...many);
  v.bars = BARS.map(([a, b], i) => { const on = i >= st.lo && i <= st.hi; return { t: a === b ? String(a) : a + '-' + b, on: on ? 'true' : 'false', h: Math.round(8 + 80 * Math.sqrt(many[i] / most)) + 'px', bg: on ? '#ffffff' : 'rgba(255,255,255,0.28)', weight: on ? 600 : 400,
    go: () => to(st.lo === st.hi && st.lo !== i ? { lo: Math.min(st.lo, i), hi: Math.max(st.hi, i) } : { lo: i, hi: i }) }; });
  v.difs = D.map((d) => flag(d, st.dif[d], () => to({ dif: { ...st.dif, [d]: !st.dif[d] } })));
  v.tests = ['new', 'fc', 'low', 'star', 'up'].map(test); v.tests1 = v.tests.slice(0, 3); v.tests2 = v.tests.slice(3);
  v.sorts = Object.keys(SORTS).map((k) => flag('By ' + k.toLowerCase(), st.sort === k, () => to({ sort: k })));
  const wide = st.lo === 0 && st.hi === 7, a = BARS[st.lo][0], b = BARS[st.hi][1];
  v.used = [...(wide ? [] : [{ t: 'Level ' + (a === b ? a : a + ' to ' + b), go: () => to({ lo: 0, hi: 7 }) }]), ...v.difs.filter((x) => x.on === 'true'), ...v.tests.filter((x) => x.on === 'true')];
  v.any = v.used.length > 0; v.total = list.length + (list.length === 1 ? ' chart' : ' charts'); v.show = 'Show ' + list.length; v.panel = st.open; v.toggle = () => set({ open: !st.open }); v.clear = () => to({ lo: 0, hi: 7, dif: {}, f: {} });`
  : `v.goals = Object.keys(GOALS).map((t) => ({ ...flag(t, st.goal === t, () => to({ goal: t })), tick: st.goal === t ? '30px' : '0px', count: String(CHARTS.filter((c) => GOALS[t][0](c) && (!st.only || c.n === st.only)).length) }));
  v.onlys = [0, 13, 14, 15, 16].map((n) => flag(n ? String(n) : 'Any level', st.only === n, () => to({ only: n })));`}
  return v;
}`;

const page = (title, { W, H }, body, code) => `<!doctype html>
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
<div aria-hidden="true" style="position: absolute; inset: -80px; background: {{ art }}; filter: blur(44px) brightness(0.26)"></div>
${body}
<sc-if value="{{ said }}" hint-placeholder-val="{{ false }}">
<button onClick="{{ quiet }}" style="${btn} position: absolute; inset: 0; width: 100%; background: rgba(0,0,0,0.92)"><span style="display: block; font-size: 28px; font-weight: 500">{{ say }}</span><span style="display: block; margin-top: 10px; font-size: 19px">Tap to go back</span></button>
</sc-if>
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{"$preview":{"width":${W},"height":${H}}}'>
${DATA}
class Component extends DCLogic {
${code}
}
</script>
</body>
</html>
`;

// the song picked: its picture behind the game's slant, what's known of it over the picture's foot, and what starts it
function details(size, ax, over = "", corner = "") {
  const { W, H, s, tablet } = size, u = (n) => Math.round(n * s), edge = (fromBottom) => Math.round(ax - (H / 2 - fromBottom) * T);
  const row = (bottom, h, html, more = "") => `<div style="position: absolute; left: ${edge(u(bottom + h / 2)) + u(34)}px; right: ${u(20)}px; bottom: ${u(bottom)}px; height: ${u(h)}px; display: flex; align-items: center; ${more}">${html}</div>`;
  const act = (icon, name, go) => `<button onClick="{{ ${go} }}" style="${btn} width: ${u(92)}px; height: ${u(86)}px; background: transparent; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: ${u(5)}px; font-size: ${u(15)}px">${svg(u(28), ICON[icon])}${name}</button>`;
  return `<div aria-hidden="true" style="position: absolute; left: ${ax}px; top: 0; width: ${W}px; height: ${H}px; ${SK}; overflow: hidden"><div style="position: absolute; top: 0; bottom: 0; left: -${Math.round(H / 2 * T)}px; width: ${W - ax + Math.round(H * T)}px; background: {{ art }}"></div>
<div style="position: absolute; left: 0; right: 0; top: 0; height: ${u(110)}px; background: linear-gradient(rgba(0,0,0,0.6), transparent)"></div>
<div style="position: absolute; left: 0; right: 0; bottom: 0; height: ${u(tablet ? 620 : 440)}px; background: linear-gradient(transparent, rgba(0,0,0,0.88) 48%, rgba(0,0,0,0.94))"></div></div>${over}
<sc-if value="{{ resting }}" hint-placeholder-val="{{ true }}"><div style="position: absolute; right: ${u(24)}px; top: ${u(12)}px; height: ${u(60)}px; display: flex; align-items: center; gap: ${u(corner && !tablet ? 20 : 24)}px; font-size: ${u(18)}px">
<button onClick="{{ search }}" style="${btn} height: ${u(60)}px; background: transparent; display: flex; align-items: center; gap: ${u(8)}px">${svg(u(22), ICON.search)}Search</button>
<button onClick="{{ random }}" style="${btn} height: ${u(60)}px; background: transparent; display: flex; align-items: center; gap: ${u(8)}px">${svg(u(22), ICON.random)}Random</button>
<span style="white-space: nowrap; font-variant-numeric: tabular-nums">RKS <span style="font-weight: 600">{{ rks }}</span></span>${corner}</div></sc-if>
<sc-if value="{{ typing }}" hint-placeholder-val="{{ false }}"><div style="position: absolute; right: ${u(24)}px; top: ${u(12)}px"><input aria-label="Search" placeholder="Song or artist" ref="{{ field }}" onBlur="{{ typed }}" onKeyDown="{{ entered }}" style="box-sizing: border-box; width: ${u(360)}px; height: ${u(60)}px; padding: 0 ${u(20)}px; border: 0; outline: 0; background: #fff; color: #000; font: inherit; font-size: ${u(20)}px"></div></sc-if>
${row(262, 78, `<div style="flex: 1; min-width: 0"><div style="font-size: ${u(tablet ? 46 : 34)}px; line-height: 1.2; font-weight: 500; ${cut}"><span style="font-size: {{ nsize }}">{{ name }}</span></div><div style="min-height: ${u(22)}px; font-size: ${u(17)}px; ${cut}">{{ by }}</div></div>
<button aria-label="Star" aria-pressed="{{ starOn }}" onClick="{{ star }}" style="${btn} width: ${u(60)}px; height: ${u(60)}px; background: transparent; display: flex; align-items: center; justify-content: center"><sc-if value="{{ starred }}" hint-placeholder-val="{{ true }}"><span style="color: #f5f25b; display: flex">${svg(u(28), ICON.star, "currentColor")}</span></sc-if><sc-if value="{{ plain }}" hint-placeholder-val="{{ false }}">${svg(u(28), ICON.star)}</sc-if></button>`)}
${row(220, 40, `<span style="font-size: ${u(30)}px; font-weight: 500; font-variant-numeric: tabular-nums">{{ best }}</span><span style="margin-left: ${u(14)}px; font-size: ${u(30)}px; font-weight: 600; color: {{ gink }}">{{ g }}</span><span style="margin-left: ${u(18)}px; font-size: ${u(18)}px; font-variant-numeric: tabular-nums">{{ acc }}</span>`)}
${row(152, 60, `<sc-for list="{{ levels }}" as="l" hint-placeholder-count="4">
<button aria-pressed="{{ l.on }}" onClick="{{ l.go }}" style="${btn} width: ${u(78)}px; height: ${u(60)}px; margin-right: ${u(6)}px; ${SK}; background: {{ l.bg }}; box-shadow: inset 0 -${u(4)}px 0 {{ l.base }}"><span style="${UN}; font-size: ${u(25)}px; font-weight: 600">{{ l.n }}</span><span style="${UN}; font-size: ${u(15)}px; margin-left: ${u(6)}px">{{ l.d }}</span></button>
</sc-for>`)}
${row(88, 60, `<sc-for list="{{ switches }}" as="c" hint-placeholder-count="3">
<button aria-pressed="{{ c.on }}" onClick="{{ c.go }}" style="${btn} height: ${u(60)}px; margin-right: ${u(28)}px; background: transparent; white-space: nowrap"><span style="display: inline-block; padding: ${u(6)}px 0; font-size: ${u(18)}px; font-weight: {{ c.weight }}; box-shadow: inset 0 -${u(3)}px 0 {{ c.line }}">{{ c.t }}</span></button>
</sc-for>`)}
<div style="position: absolute; right: 0; bottom: 0; height: ${u(86)}px; display: flex">${act("bot", "Autoplay", "auto")}${act("clock", "Replays", "replays")}
<button onClick="{{ play }}" style="${btn} width: ${u(214)}px; margin-left: ${u(4)}px; height: ${u(86)}px; background: #fff; color: #000; clip-path: polygon(${Math.round(u(86) * T)}px 0, 100% 0, 100% 100%, 0 100%); font-size: ${u(32)}px; font-weight: 600">{{ playText }}</button></div>`;
}
const head = (u, more = "") => `<div style="position: absolute; left: ${u(28)}px; top: ${u(12)}px; height: ${u(60)}px; display: flex; align-items: center; gap: ${u(20)}px">
<button aria-label="Back" onClick="{{ back }}" style="${btn} height: ${u(60)}px; background: transparent; display: flex; align-items: center; gap: ${u(8)}px; font-size: ${u(18)}px">${svg(u(22), ICON.back)}Library</button>
<h1 style="margin: 0; font-size: ${u(30)}px; font-weight: 500; white-space: nowrap">{{ title }}</h1>${more}</div>`;
const words = (u, list, gap = 24) => `<sc-for list="{{ ${list} }}" as="c" hint-placeholder-count="3">
<button aria-pressed="{{ c.on }}" onClick="{{ c.go }}" style="${btn} height: ${u(60)}px; min-width: ${u(48)}px; margin-right: ${u(gap)}px; background: transparent; white-space: nowrap"><span style="display: inline-block; padding: ${u(6)}px 0; font-size: ${u(18)}px; font-weight: {{ c.weight }}; box-shadow: inset 0 -${u(3)}px 0 {{ c.line }}">{{ c.t }}</span></button>
</sc-for>`;
// a column leaning with the game's slant: x is where its left side would be halfway down the screen
const column = (size, x, y, w, h, html, more = "") => `<div style="position: absolute; left: ${Math.round(x + (size.H / 2 - y - h / 2) * T)}px; top: ${Math.round(y)}px; width: ${Math.round(w)}px; height: ${Math.round(h)}px; ${SK}; ${more}">${html}</div>`;
const rows = (u, end, cover = 72) => `<sc-for list="{{ rows }}" as="s" hint-placeholder-count="7">
<button aria-pressed="{{ s.on }}" onClick="{{ s.go }}" style="${btn} display: flex; align-items: center; width: 100%; height: ${u(64)}px; margin-bottom: ${u(4)}px; background: {{ s.bg }}; color: {{ s.ink }}; text-align: left; transition: background 0.15s">
<span aria-hidden="true" style="width: ${u(cover)}px; height: 100%; flex: none; background: {{ s.art }}"></span>
<span style="${UN}; flex: 1; min-width: 0; padding-left: ${u(18)}px"><span style="display: block; font-size: ${u(20)}px; font-weight: 500; ${cut}">{{ s.name }}</span><span style="display: block; font-size: ${u(15)}px; ${cut}">{{ s.sub }}</span></span>
${end}</button>
</sc-for><p style="${UN}; margin: ${u(36)}px ${u(20)}px; font-size: ${u(20)}px">{{ none }}</p>`;
const graded = (u) => `<span style="${UN}; padding-left: ${u(10)}px; font-size: ${u(17)}px; white-space: nowrap; font-variant-numeric: tabular-nums">{{ s.c }}</span>
<span style="${UN}; width: ${u(60)}px; flex: none; font-size: ${u(23)}px; font-weight: 600; text-align: center; color: {{ s.gink }}"><span style="font-size: {{ s.gsize }}">{{ s.g }}</span></span>`;

// 1: a ruler under the left thumb. it measures what the list is sorted by, its marks as long as there are songs
function ruler(size, start) {
  const { W, H, s, tablet } = size, u = (n) => Math.round(n * s), top = u(tablet ? 150 : 84), foot = Math.round((H / 2) * T), x = foot + u(12), rw = u(tablet ? 150 : 128);
  const lx = x + rw + u(12), ax = tablet ? 960 : 716, ly = u(tablet ? 150 : 136);
  const body = `${details(size, ax)}${head(u)}
<sc-if value="{{ free }}" hint-placeholder-val="{{ true }}">${column(size, x, top, rw, H - top, `<sc-for list="{{ ruler }}" as="r" hint-placeholder-count="7">
<button aria-label="{{ r.label }}" aria-pressed="{{ r.on }}" onClick="{{ r.go }}" style="${btn} visibility: {{ r.vis }}; display: flex; align-items: center; justify-content: space-between; width: 100%; height: {{ r.h }}; background: transparent; text-align: left">
<span style="${UN}; line-height: 1"><span style="display: block; font-size: {{ r.size }}; font-weight: {{ r.weight }}">{{ r.x }}</span><sc-if value="{{ r.now }}" hint-placeholder-val="{{ false }}"><span style="display: block; margin-top: ${u(2)}px; font-size: ${u(15)}px; white-space: nowrap">{{ r.count }}</span></sc-if></span>
<span aria-hidden="true" style="width: {{ r.tick }}; height: ${u(4)}px; flex: none; background: {{ r.bar }}; transition: width 0.2s"></span></button>
</sc-for>`, "display: flex; flex-direction: column; justify-content: " + (tablet ? "flex-start" : "center"))}
<div style="position: absolute; left: ${Math.round(lx + (H / 2 - u(106)) * T)}px; top: ${u(76)}px; height: ${u(60)}px; display: flex; align-items: center"><button onClick="{{ turn }}" style="${btn} height: ${u(60)}px; margin-right: ${u(34)}px; background: transparent; font-size: ${u(18)}px; font-weight: 600; white-space: nowrap; display: flex; align-items: center; gap: ${u(8)}px">${svg(u(20), ICON.turn)}{{ mode }}</button>${words(u, "chips")}</div></sc-if><sc-if value="{{ hunting }}" hint-placeholder-val="{{ false }}"><div style="position: absolute; left: ${Math.round(lx + (H / 2 - u(106)) * T)}px; top: ${u(76)}px; height: ${u(60)}px"><button aria-label="Clear the search" onClick="{{ forget }}" style="${btn} height: ${u(60)}px; background: transparent; display: flex; align-items: center; gap: ${u(10)}px; font-size: ${u(18)}px; font-weight: 600; white-space: nowrap">{{ found }}${svg(u(18), ICON.x)}</button></div></sc-if>
${column(size, lx, ly, ax - lx - u(14), H - ly, rows(u, graded(u)), "overflow-y: auto")}`;
  return page("Song list: ruler", size, body, logic("ruler", start, size));
}

// 2: every filter in one panel, the list changing beside it. folded away on a phone, always there on a tablet
function filter(size, start) {
  const { W, H, s, tablet } = size, u = (n) => Math.round(n * s), foot = Math.round((H / 2) * T), x = foot + u(12), ax = tablet ? 960 : 716;
  const chip = (list, n, gap = 6) => `<div style="display: grid; grid-template-columns: repeat(${n}, minmax(0, 1fr)); gap: ${u(6)}px; margin-top: ${u(gap)}px"><sc-for list="{{ ${list} }}" as="c" hint-placeholder-count="${n}">
<button aria-pressed="{{ c.on }}" onClick="{{ c.go }}" style="${btn} height: ${u(60)}px; background: {{ c.bg }}; color: {{ c.ink }}"><span style="${UN}; font-size: ${u(18)}px; font-weight: 500; white-space: nowrap">{{ c.t }}</span></button></sc-for></div>`;
  const tools = `<div style="display: flex; align-items: flex-end; height: ${u(126)}px; gap: ${u(4)}px"><sc-for list="{{ bars }}" as="b" hint-placeholder-count="8">
<button aria-label="{{ b.t }}" aria-pressed="{{ b.on }}" onClick="{{ b.go }}" style="${btn} flex: 1; height: 100%; background: transparent; display: flex; flex-direction: column; justify-content: flex-end"><span style="display: block; width: 100%; height: {{ b.h }}; background: {{ b.bg }}; transition: height 0.2s"></span><span style="${UN}; width: 100%; height: ${u(30)}px; line-height: ${u(30)}px; text-align: center; font-size: ${u(18)}px; font-weight: {{ b.weight }}">{{ b.t }}</span></button></sc-for></div>
${chip("difs", 4)}${chip("tests1", 3)}${chip("tests2", 2)}${chip("sorts", 3, 22)}`;
  const used = `<sc-for list="{{ used }}" as="c" hint-placeholder-count="2"><button onClick="{{ c.go }}" style="${btn} height: ${u(60)}px; margin-right: ${u(20)}px; background: transparent; display: flex; align-items: center; gap: ${u(6)}px; font-size: ${u(18)}px; white-space: nowrap">{{ c.t }}${svg(u(18), ICON.x)}</button></sc-for>`;
  const toolH = u(126 + 4 * 66 + 16), ly = tablet ? u(84) + toolH + u(74) : u(136);
  const body = `${details(size, ax)}${head(u, `<span style="font-size: ${u(18)}px; white-space: nowrap">{{ total }}</span>`)}
<sc-if value="{{ free }}" hint-placeholder-val="{{ true }}">${tablet ? column(size, x, u(84), u(560), toolH, tools) + `<div style="position: absolute; left: ${Math.round(x + (H / 2 - u(84) - toolH - u(38)) * T)}px; top: ${u(84) + toolH + u(8)}px; height: ${u(60)}px; display: flex; align-items: center">${used}<sc-if value="{{ any }}" hint-placeholder-val="{{ true }}"><button onClick="{{ clear }}" style="${btn} height: ${u(60)}px; background: transparent; font-size: ${u(18)}px; font-weight: 600">Clear all</button></sc-if></div>`
    : `<div style="position: absolute; left: ${Math.round(x + (H / 2 - u(106)) * T)}px; top: ${u(76)}px; height: ${u(60)}px; display: flex; align-items: center"><button aria-expanded="{{ panel }}" onClick="{{ toggle }}" style="${btn} height: ${u(60)}px; margin-right: ${u(30)}px; background: transparent; display: flex; align-items: center; gap: ${u(8)}px; font-size: ${u(18)}px; font-weight: 600">${svg(u(22), ICON.filter)}Filter</button>${used}</div>`}</sc-if><sc-if value="{{ hunting }}" hint-placeholder-val="{{ false }}"><div style="position: absolute; left: ${Math.round(x + (H / 2 - u(106)) * T)}px; top: ${u(76)}px; height: ${u(60)}px"><button aria-label="Clear the search" onClick="{{ forget }}" style="${btn} height: ${u(60)}px; background: transparent; display: flex; align-items: center; gap: ${u(10)}px; font-size: ${u(18)}px; font-weight: 600; white-space: nowrap">{{ found }}${svg(u(18), ICON.x)}</button></div></sc-if>
${column(size, x, ly, ax - x - u(14), H - ly, rows(u, graded(u), 92), "overflow-y: auto")}
${tablet ? "" : `<sc-if value="{{ panel }}" hint-placeholder-val="{{ false }}">
<div style="position: absolute; left: ${ax}px; top: 0; width: ${W}px; height: ${H}px; ${SK}; background: #101318"></div>
${column(size, ax + u(26), u(18), u(384), toolH, tools)}
<button onClick="{{ clear }}" style="${btn} position: absolute; left: ${ax - foot + u(56)}px; bottom: 0; width: ${u(110)}px; height: ${u(86)}px; background: transparent; font-size: ${u(18)}px; font-weight: 500">Clear all</button>
<button onClick="{{ toggle }}" style="${btn} position: absolute; right: 0; bottom: 0; width: ${u(300)}px; height: ${u(86)}px; background: #fff; color: #000; clip-path: polygon(${Math.round(u(86) * T)}px 0, 100% 0, 100% 100%, 0 100%); font-size: ${u(30)}px; font-weight: 600">{{ show }}</button>
</sc-if>`}`;
  return page("Song list: filter", size, body, logic("filter", start, size));
}

// 3: what the player is after, on the left. the list then says how far each chart is from it
function goal(size, start) {
  const { W, H, s, tablet } = size, u = (n) => Math.round(n * s), foot = Math.round((H / 2) * T), x = foot + u(12), gw = u(tablet ? 190 : 168), lx = x + gw + u(14), ax = tablet ? 990 : 724, top = u(tablet ? 150 : 136);
  const body = `${details(size, ax)}${head(u)}
<sc-if value="{{ free }}" hint-placeholder-val="{{ true }}">${column(size, x, top, gw, H - top, `<sc-for list="{{ goals }}" as="c" hint-placeholder-count="6">
<button aria-pressed="{{ c.on }}" onClick="{{ c.go }}" style="${btn} display: flex; align-items: center; justify-content: space-between; width: 100%; height: ${u(64)}px; background: transparent; text-align: left"><span style="${UN}; white-space: nowrap; font-size: ${u(20)}px; font-weight: {{ c.weight }}">{{ c.t }}<span style="display: block; font-size: ${u(15)}px; font-weight: 400">{{ c.count }}</span></span><span aria-hidden="true" style="width: {{ c.tick }}; height: ${u(4)}px; flex: none; background: #fff; transition: width 0.2s"></span></button>
</sc-for>`)}
<div style="position: absolute; left: ${Math.round(lx + (H / 2 - u(106)) * T)}px; top: ${u(76)}px; height: ${u(60)}px; display: flex; align-items: center">${words(u, "onlys", 16)}</div></sc-if><sc-if value="{{ hunting }}" hint-placeholder-val="{{ false }}"><div style="position: absolute; left: ${Math.round(lx + (H / 2 - u(106)) * T)}px; top: ${u(76)}px; height: ${u(60)}px"><button aria-label="Clear the search" onClick="{{ forget }}" style="${btn} height: ${u(60)}px; background: transparent; display: flex; align-items: center; gap: ${u(10)}px; font-size: ${u(18)}px; font-weight: 600; white-space: nowrap">{{ found }}${svg(u(18), ICON.x)}</button></div></sc-if>
${column(size, lx, top, ax - lx - u(14), H - top, rows(u, `<span style="${UN}; padding: 0 ${u(16)}px 0 ${u(10)}px; flex: none; text-align: right; white-space: nowrap; font-variant-numeric: tabular-nums"><span style="display: block; font-size: ${u(21)}px; font-weight: 600">{{ s.big }}</span><span style="display: block; font-size: ${u(15)}px">{{ s.small }}</span></span>`, 60), "overflow-y: auto")}`;
  return page("Song list: goals", size, body, logic("goal", start, size));
}

const files = {
  "RulerPhone.dc.html": [ruler, PHONE, "{}", 0, 0, "Điện thoại: thước theo cấp độ"],
  "RulerPhoneName.dc.html": [ruler, PHONE, "{ mode: 'Grade', at: 'S', key: '0IN' }", 0, 660, "Điện thoại: thước theo hạng"],
  "RulerTablet.dc.html": [ruler, TABLET, "{}", 1280, 0, "Tablet: thấy trọn thước"],
  "FilterPhone.dc.html": [filter, PHONE, "{ lo: 5, hi: 6, f: { fc: true } }", 0, 1760, "Điện thoại: đang lọc"],
  "FilterPhoneOpen.dc.html": [filter, PHONE, "{ lo: 5, hi: 6, f: { fc: true }, open: true }", 0, 2420, "Điện thoại: mở bảng lọc"],
  "FilterTablet.dc.html": [filter, TABLET, "{ lo: 5, hi: 6, f: { fc: true } }", 1280, 1760, "Tablet: bảng lọc luôn hiện"],
  "GoalPhone.dc.html": [goal, PHONE, "{ key: '22AT' }", 0, 3520, "Điện thoại: bài giúp tăng RKS"],
  "GoalPhoneGrade.dc.html": [goal, PHONE, "{ goal: 'Next grade', only: 15, key: '23IN' }", 0, 4180, "Điện thoại: bài sắp lên hạng"],
  "GoalTablet.dc.html": [goal, TABLET, "{}", 1280, 3520, "Tablet: theo mục tiêu"],
};
files["SearchPhone.dc.html"] = [ruler, PHONE, "{ q: 'sta', key: '9IN' }", 3088, 0, "Chung cho cả ba: tìm theo tên hoặc nghệ sĩ"];
const index = JSON.parse(fs.readFileSync(path.join(root, "canvas.json"), "utf8")), boards = {};
for (const [name, [make, size, start, x, y, title]] of Object.entries(files)) { fs.writeFileSync(path.join(root, name), make(size, start)); boards[name] = { x, y, w: size.W, h: size.H, title, page: "r4", is_interactive: true }; }
index.pages = [{ id: "r4", name: "Vòng 4: danh sách bài" }, ...index.pages.filter((p) => p.id !== "r4")];
index.launch = { view: "canvas", page: "r4" };
index.boards = { ...boards, ...index.boards };
index.order = [...Object.keys(files), ...index.order.filter((n) => !files[n])];
const title = (text, y) => ({ x: 0, y: y - 260, text, kind: "title1", maxW: 3000, page: "r4" });
index.notes = { r4a: title("A: Thước", 0), r4b: title("B: Bảng lọc", 1760), r4c: title("C: Mục tiêu", 3520),
  r4note: { x: 3088, y: 660, w: 420, page: "r4", text: "Cả ba đều theo kiểu Lát và giữ đủ nút đang có: Mirror, Practice, Modifiers, Autoplay, Replays, đánh dấu sao, Random.\n\nBấm nút ▷ trên khung để dùng thử. Random chỉ chọn trong những bài đang hiện.\n\nCấp độ và thành tích là số minh họa. Điểm, hạng và RKS được tính theo công thức của game." }, ...index.notes };
fs.writeFileSync(path.join(root, "canvas.json"), JSON.stringify(index, null, 1));
console.log(Object.keys(files).map((n) => n + " " + fs.statSync(path.join(root, n)).size).join("\n"));

export { root, T, SK, UN, btn, cut, PHONE, TABLET, ICON, svg, DATA, page, details, head, column, rows, graded };
