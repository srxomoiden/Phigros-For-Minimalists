// fifth round: the ruler and the filter panel in one. the panel says which charts are listed, the ruler orders them and
// goes to a level, a letter or a grade, and follows the list as it scrolls. runs after build.mjs and build3.mjs (it runs build4.mjs)
import fs from "node:fs"; import path from "node:path";
import { root, T, SK, UN, btn, PHONE, TABLET, ICON, svg, DATA, page, details, head, column, rows, graded } from "./build4.mjs";

const logic = (size, start, g) => `
state = { mode: 'Level', at: 15, key: '0IN', pref: 'IN', f: {}, dif: {}, lo: 0, hi: 6, open: false, sw: {}, stars: {}, q: '', typing: false, say: '', ...${start} };
${g.more ?? ""}kept = this.state.key;
componentDidMount() { this.want = this.top(this.state); this.place(); }
componentDidUpdate() { this.place(); }
componentWillUnmount() { clearTimeout(this.t); }
play = () => { this.setState({ playing: true }); clearTimeout(this.t); this.t = setTimeout(() => this.setState({ playing: false }), 900); };
stop(mode, c) { return mode === 'Level' ? c.n : mode === 'Name' ? c.s.first : !c.rec ? 'New' : grade(c.rec) === 'φ' ? 'φ' : c.rec.fc ? 'FC' : 'BCF'.includes(grade(c.rec)) ? 'A' : grade(c.rec); }
scale(mode) { return mode === 'Level' ? Array.from({ length: 16 }, (_, i) => 16 - i) : mode === 'Name' ? [...new Set(SONGS.map((s) => s.first))].sort() : GRADES; }
starred(st, s) { return st.stars[s.id] ?? s.star; }
// what the filters leave, whatever its level with every
left(st, every) {
  const some = Object.values(st.dif).some(Boolean), tests = Object.keys(TESTS).filter((k) => st.f[k]);
  return CHARTS.filter((c) => (!st.within || st.within.includes(c.s.id)) && tests.every((k) => k === 'star' ? this.starred(st, c.s) : TESTS[k][1](c)) && (!some || st.dif[c.d]) && (every || (c.n >= SPANS[st.lo][0] && c.n <= SPANS[st.hi][1])));
}
// a song once: at the difficulty last picked if it's among the charts, at its hardest there otherwise
once(st, charts) { const by = new Map(); charts.forEach((c) => { const had = by.get(c.s.id); if (!had || c.d === st.pref || (had.d !== st.pref && D.indexOf(c.d) > D.indexOf(had.d))) by.set(c.s.id, c); }); return [...by.values()]; }
list(st) {
  if (st.q) return this.once(st, CHARTS.filter((c) => (c.s.name + ' ' + c.s.by).toLowerCase().includes(st.q.toLowerCase()))).sort((a, b) => { const at = (c) => c.s.name.toLowerCase().startsWith(st.q.toLowerCase()) ? 0 : 1; return at(a) - at(b) || SORTS.Name(a, b); }); 
  const scale = this.scale(st.mode), at = (c) => scale.indexOf(this.stop(st.mode, c)), then = SORTS[st.mode === 'Grade' ? 'Score' : st.mode];
  return (st.mode === 'Level' ? this.left(st) : this.once(st, this.left(st))).sort((a, b) => at(a) - at(b) || then(a, b) || SORTS.Name(a, b));
}
// the row to scroll to: the first of the picked chart's stop, or close above the chart if it's further down
top(st) { const list = this.list(st), i = list.findIndex((c) => c.key === st.key); if (i < 0 || st.q) return 0; const first = list.findIndex((c) => this.stop(st.mode, c) === this.stop(st.mode, list[i])); return i - first < ${g.fit} ? first : i - 2; }
place() {
  if (this.want !== undefined && this.el) { this.el.scrollTop = this.want * ${g.row}; this.want = undefined; }
  const st = this.state; if (!this.bar) return; const k = this.stops(st).findIndex((x) => x.x === st.at); if (this.held !== st.mode + k) { this.held = st.mode + k; this.bar.scrollTop = k * ${g.other} + ${g.now / 2} - this.bar.clientHeight / 2; }
}
stops(st) { const list = this.list(st); return this.scale(st.mode).map((x) => ({ x, n: list.filter((c) => this.stop(st.mode, c) === x).length })).filter((x) => x.n); }
// changes what's listed or where: the picked chart stays if it's still there, the closest stop's first chart is picked otherwise (by name, the song at another difficulty)
go(x, why) {
  const n = { ...this.state, ...x }, list = this.list(n), at = (c) => this.stop(n.mode, c); let i = why ? -1 : list.findIndex((c) => c.key === this.kept); if (i < 0) i = list.findIndex((c) => c.key === n.key);
  if (why === 'stop' && (i < 0 || at(list[i]) !== n.at)) i = list.findIndex((c) => at(c) === n.at);
  if (i < 0 && why !== 'pick' && n.mode === 'Name') i = list.findIndex((c) => c.s.id === parseInt(n.key));
  if (i < 0 && why !== 'pick' && list.length) { const scale = this.scale(n.mode), from = Math.max(0, scale.indexOf(at(CHARTS.find((c) => c.key === this.kept)))); const near = [...new Set(list.map(at))].sort((a, b) => Math.abs(scale.indexOf(a) - from) - Math.abs(scale.indexOf(b) - from))[0]; i = n.q ? 0 : list.findIndex((c) => at(c) === near); }
  if (why) this.kept = i < 0 ? n.key : list[i].key;
  if (i < 0) return this.setState(x);
  const st = { ...n, key: list[i].key, at: at(list[i]) }; this.want = this.top(st); this.setState({ ...x, key: st.key, at: st.at });
}
renderVals() {
  const st = this.state, set = (x) => this.setState(x), sel = CHARTS.find((c) => c.key === st.key), s = sel.s, starred = this.starred(st, s), list = this.list(st), stops = this.stops(st);
  const rows = list.map((c) => { const on = c.key === st.key, g = grade(c.rec);
    return { name: c.s.name, art: c.s.art, sub: st.f.up && !st.q ? 'Needs ' + c.need.toFixed(2) + '%' + (c.rec ? ', now ' + c.rec.acc.toFixed(2) + '%' : '') : c.s.by, c: c.d + ' ' + (st.mode === 'Level' ? c.c.toFixed(1) : c.n), g: g || 'New', gsize: g ? '1em' : '0.72em',
      on: on ? 'true' : 'false', bg: on ? '#ffffff' : 'transparent', ink: on ? '#000000' : '#ffffff', gink: on ? '#000000' : ink(c.rec), go: () => { this.kept = c.key; set({ key: c.key }); } }; });
  const flag = (t, on, go) => ({ t, go, on: on ? 'true' : 'false', lit: !!on, line: on ? '#ffffff' : 'transparent', weight: on ? 600 : 400, bg: on ? '#ffffff' : 'rgba(255,255,255,0.14)', ink: on ? '#000000' : '#ffffff' });
  const v = { rows, art: s.art, name: s.name, nsize: s.name.length > 28 ? '0.68em' : s.name.length > 19 ? '0.84em' : '1em', by: s.by, back: () => set({ say: 'This goes back to the chapters.' }), title: 'All songs',
    starred, plain: !starred, star: () => set({ stars: { ...st.stars, [s.id]: !starred } }), starOn: starred ? 'true' : 'false',
    levels: s.lv.map((n, i) => { const on = D[i] === sel.d; return { d: D[i], n, on: on ? 'true' : 'false', bg: on ? TINT[D[i]] : 'rgba(255,255,255,0.14)', base: on ? '#ffffff' : 'transparent', go: () => this.go({ key: s.id + D[i], pref: D[i] }, 'pick') }; }),
    best: sel.rec ? String(sel.rec.score).padStart(7, '0') : 'Not played', acc: sel.rec ? sel.rec.acc.toFixed(2) + '%' : '', g: grade(sel.rec), gink: ink(sel.rec), rks: RKS.toFixed(3),
    switches: ['Mirror', 'Practice', 'Modifiers'].map((t) => flag(t, st.sw[t], () => set({ sw: { ...st.sw, [t]: !st.sw[t] } }))),
    auto: () => set({ say: 'Autoplay plays ' + s.name + '.' }), replays: () => set({ say: 'The replays of ' + s.name + ' open here.' }), play: this.play, playText: st.playing ? 'Loading' : 'Play',
    search: () => set({ typing: true, ${size.tablet ? "" : "open: false"} }), typing: st.typing, resting: !st.typing, hunting: !!st.q, free: !st.q, forget: () => this.go({ q: '' }, 'pick'),
    typed: (e) => { if (e && e.target) this.go({ typing: false, q: e.target.value.trim() }); }, field: (el) => { if (el && el.focus) el.focus(); }, entered: (e) => { if (e && e.key === 'Enter') e.target.blur(); },
    random: () => { if (list.length) this.go({ key: list[Math.floor(Math.random() * list.length)].key }, 'pick'); }, said: !!st.say, say: st.say, quiet: () => set({ say: '' }) };
  const kind = st.mode === 'Level' && !st.q ? ' chart' : ' song'; v.total = list.length + kind + (list.length === 1 ? '' : 's'); v.found = v.total + ' for “' + st.q + '”';
  v.empty = !list.length; v.none = st.q ? 'No song or artist has that in its name.' : 'Nothing matches these filters.'; v.show = 'Show ' + list.length;
  // the ruler: only the stops with something under them, a mark as long as there's much
  const k = stops.findIndex((x) => x.x === st.at), most = Math.max(1, ...stops.map((x) => x.n));
  ${g.tall ? `this.tall = Math.max(56, Math.min(${g.tall}, (${g.view} - ${g.now} - 20) / Math.max(1, stops.length - 1)));` : ""}
  v.ruler = stops.map((x, j) => { const a = Math.abs(j - k), now = j === k; return { x: String(x.x), label: x.x + ', ' + x.n + kind + (x.n === 1 ? '' : 's'), on: now ? 'true' : 'false', now, count: x.n + kind + (x.n === 1 ? '' : 's'), tick: Math.round(6 + 38 * x.n / most) + 'px', bar: now ? '#ffffff' : 'rgba(255,255,255,0.55)',
    h: (now ? ${g.now} : ${g.other}) + 'px', size: now ? (String(x.x).length > 2 ? '${size.tablet ? 50 : 40}px' : '${size.tablet ? 80 : 66}px') : ${size.tablet ? "'32px'" : "a === 1 ? '34px' : a === 2 ? '28px' : '24px'"}, weight: now ? 600 : 400, go: () => this.go({ at: x.x }, 'stop') }; });
  const after = MODES[(MODES.indexOf(st.mode) + 1) % 3]; v.mode = 'By ' + st.mode.toLowerCase(); v.modeLabel = 'Sorted by ' + st.mode.toLowerCase() + '. Sort by ' + after.toLowerCase(); v.turn = () => this.go({ mode: after, pref: st.key.slice(-2) });
  // the panel
  const all = this.left(st, true), many = SPANS.map(([a, b]) => all.filter((c) => c.n >= a && c.n <= b).length), top = Math.max(1, ...many), wide = st.lo === 0 && st.hi === 6;
  v.bars = SPANS.map(([a, b], i) => { const on = i >= st.lo && i <= st.hi, t = a === b ? String(a) : a + '-' + b; return { t, on: on ? 'true' : 'false', label: 'Level ' + t + ', ' + many[i] + (many[i] === 1 ? ' chart' : ' charts'), h: (many[i] ? Math.round(${g.bar} * (0.1 + 0.9 * Math.sqrt(many[i] / top))) : 3) + 'px', bg: on ? '#ffffff' : 'rgba(255,255,255,0.28)', weight: on ? 600 : 400,
    go: () => this.go(st.lo !== st.hi ? { lo: i, hi: i } : st.lo === i ? { lo: 0, hi: 6 } : { lo: Math.min(st.lo, i), hi: Math.max(st.hi, i) }) }; });
  v.difs = D.map((d) => flag(d, st.dif[d], () => this.go({ dif: { ...st.dif, [d]: !st.dif[d] } })));
  const test = (x) => flag(TESTS[x][0], st.f[x], () => this.go({ f: { ...st.f, [x]: !st.f[x] } })), by = Object.fromEntries(['new', 'fc', 'star', 'low', 'up'].map((x) => [x, test(x)]));
  v.tests1 = [by.new, by.fc, by.low]; v.tests2 = [by.star, by.up];
  v.panel = st.open; v.toggle = () => set({ open: !st.open }); v.clear = () => this.go({ lo: 0, hi: 6, dif: {}, f: {} });
  // beside its button: every filter on, a tap away from off, then the usual ones as far as there's room
  const a = SPANS[st.lo][0], b = SPANS[st.hi][1], chips = [...(wide ? [] : [flag('Level ' + (a === b ? a : a + ' to ' + b), true, () => this.go({ lo: 0, hi: 6 }))]), ...v.difs.filter((x) => x.lit), by.new, by.fc, by.star, ...[by.low, by.up].filter((x) => x.lit)];
  const wd = (x) => Math.max(48, x.t.length * 8.7 + (x.lit ? 24 : 0)) + 20, lit = chips.filter((x) => x.lit), sum = (l) => l.reduce((t, x) => t + wd(x), 0), shown = new Set(); let room = 366 - (sum(lit) > 366 ? 50 : 0);
  for (const l of [lit, chips.filter((x) => !x.lit)]) for (const x of l) { if (wd(x) > room) break; shown.add(x); room -= wd(x); }
  v.any = lit.length > 0; v.chips = chips.filter((x) => shown.has(x)); const more = lit.filter((x) => !shown.has(x)).length; v.over = more > 0; v.more = '+' + more;
  // the last stop can reach the top too
  v.pad = Math.max(0, ${g.view} - (st.q || !stops.length ? list.length : stops[stops.length - 1].n) * ${g.row}) + 'px'; if (st.q || !list.length) v.pad = '0px';
  v.scroller = (el) => { this.el = el; }; v.barrel = (el) => { this.bar = el; if (!el) this.held = undefined; };
  v.scrolled = (e) => { if (!e || !e.currentTarget || this.state.q) return; const l = this.list(this.state), c = l[Math.min(l.length - 1, Math.max(0, Math.round(e.currentTarget.scrollTop / ${g.row})))]; if (c) { const at = this.stop(this.state.mode, c); if (at !== this.state.at) set({ at }); } };
${g.vals ?? ""}  return v;
}`;

function both(size, start, shell) {
  const { W, H, s, tablet } = size, u = (n) => Math.round(n * s), foot = Math.round((H / 2) * T), x = foot + u(12), rw = u(tablet ? 150 : 128), lx = x + rw + u(12), ax = tablet ? Math.round(W * 0.5556) : 716, ly = u(136), view = H - ly, fit = tablet && shell?.fit?.(size, ax, u);
  const g = { row: u(64) + u(4), view, now: tablet ? 118 : 90, other: fit ? "(this.tall || 66)" : tablet ? 66 : 60, fit: Math.floor(view / (u(64) + u(4))) - 1, tall: fit ? u(76) : 0, bar: fit ? fit.bar : u(112), more: shell?.more, vals: shell?.vals };
  const at = (left, y) => Math.round(left + (H / 2 - y - u(30)) * T);
  const chip = (list, n, gap) => `<div style="display: grid; grid-template-columns: repeat(${n}, minmax(0, 1fr)); gap: ${u(6)}px; margin-top: ${u(gap)}px"><sc-for list="{{ ${list} }}" as="c" hint-placeholder-count="${n}">
<button aria-pressed="{{ c.on }}" onClick="{{ c.go }}" style="${btn} height: ${u(60)}px; background: {{ c.bg }}; color: {{ c.ink }}"><span style="${UN}; font-size: ${u(18)}px; font-weight: 500; white-space: nowrap">{{ c.t }}</span></button></sc-for></div>`;
  const tools = `<div style="display: flex; align-items: flex-end; height: ${u(146)}px; gap: ${u(4)}px"><sc-for list="{{ bars }}" as="b" hint-placeholder-count="7">
<button aria-label="{{ b.label }}" aria-pressed="{{ b.on }}" onClick="{{ b.go }}" style="${btn} flex: 1; height: 100%; background: transparent; display: flex; flex-direction: column; justify-content: flex-end"><span style="display: block; width: 100%; height: {{ b.h }}; background: {{ b.bg }}; transition: height 0.2s"></span><span style="${UN}; width: 100%; height: ${u(34)}px; line-height: ${u(34)}px; text-align: center; font-size: ${u(18)}px; font-weight: {{ b.weight }}">{{ b.t }}</span></button></sc-for></div>
${chip("difs", 4, 12)}${chip("tests1", 3, 18)}${chip("tests2", 2, 6)}`;
  const toolH = u(146 + 12 + 60 + 18 + 60 + 6 + 60), ty = u(tablet ? 84 : 32);
  const word = (go, text, more) => `<button onClick="{{ ${go} }}" style="${btn} position: absolute; height: ${u(60)}px; background: transparent; font-size: ${u(18)}px; font-weight: 600; white-space: nowrap; ${more}">${text}</button>`;
  // a tablet has the room for the panel over the picture, with the song and what starts it still in reach
  const slab = tablet ? `<sc-if value="{{ panel }}" hint-placeholder-val="{{ true }}">${column(size, ax, 0, W, ty + toolH + u(84), "", "background: rgba(9,11,17,0.94)")}</sc-if>` : "";
  const panel = tablet ? `<sc-if value="{{ panel }}" hint-placeholder-val="{{ true }}">${column(size, ax + u(26), ty, u(484), toolH, tools)}
<sc-if value="{{ any }}" hint-placeholder-val="{{ true }}">${word("clear", "Clear all", `left: ${at(ax + u(26), ty + toolH + u(12))}px; top: ${ty + toolH + u(12)}px`)}</sc-if>${word("toggle", "Close", `left: ${at(ax + u(26), ty + toolH + u(12)) + u(484 - 48)}px; top: ${ty + toolH + u(12)}px`)}</sc-if>`
    : `<sc-if value="{{ panel }}" hint-placeholder-val="{{ false }}">
<div style="position: absolute; left: ${ax}px; top: 0; width: ${W}px; height: ${H}px; ${SK}; background: #101318"></div>
${column(size, ax + u(26), ty, u(386), toolH, tools)}
<button onClick="{{ clear }}" style="${btn} position: absolute; left: ${ax - foot + u(56)}px; bottom: 0; width: ${u(110)}px; height: ${u(86)}px; background: transparent; font-size: ${u(18)}px; font-weight: 500">Clear all</button>
<button onClick="{{ toggle }}" style="${btn} position: absolute; right: 0; bottom: 0; width: ${u(300)}px; height: ${u(86)}px; background: #fff; color: #000; clip-path: polygon(${Math.round(u(86) * T)}px 0, 100% 0, 100% 100%, 0 100%); font-size: ${u(30)}px; font-weight: 600">{{ show }}</button></sc-if>`;
  const listed = rows(u, graded(u)), end = "</sc-for>", list = listed.slice(0, listed.lastIndexOf(end) + end.length) + `<div aria-hidden="true" style="height: {{ pad }}"></div>`;
  const scroller = (html, box, more) => box.replace(`; ${SK}; `, `; ${SK}; ${more} `).replace("<div ", `<div ${html} `);
  const body = `${fit ? fit.details(shell.corner(size, u)) : details(size, ax, slab, shell?.corner(size, u))}${head(u, `<sc-if value="{{ free }}" hint-placeholder-val="{{ true }}"><span style="font-size: ${u(18)}px; white-space: nowrap">{{ total }}</span></sc-if>`)}
<sc-if value="{{ free }}" hint-placeholder-val="{{ true }}">
<button aria-label="{{ modeLabel }}" onClick="{{ turn }}" style="${btn} position: absolute; left: ${at(x, u(76))}px; top: ${u(76)}px; height: ${u(60)}px; background: transparent; font-size: ${u(18)}px; font-weight: 600; white-space: nowrap; display: flex; align-items: center; gap: ${u(8)}px">${svg(u(20), ICON.turn)}{{ mode }}</button>
${scroller(`ref="{{ barrel }}"`, column(size, x, ly, rw, view, `<sc-for list="{{ ruler }}" as="r" hint-placeholder-count="6">
<button aria-label="{{ r.label }}" aria-pressed="{{ r.on }}" onClick="{{ r.go }}" style="${btn} display: flex; align-items: center; justify-content: space-between; width: 100%; height: {{ r.h }}; background: transparent; text-align: left">
<span style="${UN}; line-height: 1"><span style="display: block; font-size: {{ r.size }}; font-weight: {{ r.weight }}">{{ r.x }}</span><sc-if value="{{ r.now }}" hint-placeholder-val="{{ false }}"><span style="display: block; margin-top: ${u(2)}px; font-size: ${u(15)}px; white-space: nowrap">{{ r.count }}</span></sc-if></span>
<span aria-hidden="true" style="width: {{ r.tick }}; height: ${u(4)}px; flex: none; background: {{ r.bar }}; transition: width 0.2s"></span></button>
</sc-for>`), "overflow-x: hidden; overflow-y: auto;")}
<div style="position: absolute; left: ${at(lx, u(76))}px; top: ${u(76)}px; height: ${u(60)}px; display: flex; align-items: center"><button aria-expanded="{{ panel }}" onClick="{{ toggle }}" style="${btn} height: ${u(60)}px; margin-right: ${u(26)}px; background: transparent; display: flex; align-items: center; gap: ${u(8)}px; font-size: ${u(18)}px; font-weight: 600">${svg(u(22), ICON.filter)}Filter</button>
<sc-for list="{{ chips }}" as="c" hint-placeholder-count="3"><button aria-pressed="{{ c.on }}" onClick="{{ c.go }}" style="${btn} height: ${u(60)}px; min-width: ${u(48)}px; margin-right: ${u(20)}px; background: transparent; display: flex; align-items: center; gap: ${u(6)}px; font-size: ${u(18)}px; font-weight: {{ c.weight }}; white-space: nowrap">{{ c.t }}<sc-if value="{{ c.lit }}" hint-placeholder-val="{{ false }}">${svg(u(18), ICON.x)}</sc-if></button></sc-for>
<sc-if value="{{ over }}" hint-placeholder-val="{{ false }}"><button aria-label="More filters on" onClick="{{ toggle }}" style="${btn} height: ${u(60)}px; min-width: ${u(48)}px; background: transparent; font-size: ${u(18)}px; font-weight: 600">{{ more }}</button></sc-if></div>
</sc-if>
<sc-if value="{{ hunting }}" hint-placeholder-val="{{ false }}"><button aria-label="Clear the search" onClick="{{ forget }}" style="${btn} position: absolute; left: ${at(lx, u(76))}px; top: ${u(76)}px; height: ${u(60)}px; background: transparent; display: flex; align-items: center; gap: ${u(10)}px; font-size: ${u(18)}px; font-weight: 600; white-space: nowrap">{{ found }}${svg(u(18), ICON.x)}</button></sc-if>
${scroller(`ref="{{ scroller }}" onScroll="{{ scrolled }}"`, column(size, lx, ly, ax - lx - u(14), view, list), "overflow-x: hidden; overflow-y: auto;")}
<sc-if value="{{ empty }}" hint-placeholder-val="{{ false }}"><p style="position: absolute; margin: 0; left: ${at(lx, u(160))}px; top: ${u(176)}px; font-size: ${u(20)}px">{{ none }}</p><sc-if value="{{ free }}" hint-placeholder-val="{{ true }}">${word("clear", "Clear all", `left: ${at(lx, u(206))}px; top: ${u(206)}px`)}</sc-if></sc-if>
${fit ? fit.panel : panel}`;
  return page(shell?.title ?? "Song list: ruler and filters", shell?.board ? { ...size, H: shell.board } : size, shell ? shell.wrap(body, size, u) : body, logic(size, start, g)).replace("class Component", () => "const SPANS = [[1, 10], [11, 11], [12, 12], [13, 13], [14, 14], [15, 15], [16, 16]];\n" + (shell?.data ?? "") + "class Component");
}

const files = {
  "MixPhone.dc.html": [both, PHONE, "{}", 0, 0, "1. Vào danh sách: thước ở ngón cái trái"],
  "MixPhoneOpen.dc.html": [both, PHONE, "{ lo: 4, hi: 5, f: { fc: true }, open: true }", 0, 660, "2. Bấm Filter: chọn điều kiện"],
  "MixPhoneFiltered.dc.html": [both, PHONE, "{ lo: 4, hi: 5, f: { fc: true } }", 0, 1320, "3. Đang lọc: thước chỉ còn mức có bài"],
  "MixPhoneGrade.dc.html": [both, PHONE, "{ mode: 'Grade', at: 'S', key: '20IN', f: { up: true } }", 0, 1980, "4. Bài giúp tăng RKS, xếp theo hạng"],
  "MixTablet.dc.html": [both, TABLET, "{ lo: 4, hi: 5, f: { fc: true }, open: true }", 1280, 0, "Tablet: bảng lọc mở mà vẫn bấm Play được"],
  "MixTabletName.dc.html": [both, TABLET, "{ mode: 'Name', at: 'A' }", 1280, 1416, "Tablet: xếp theo tên"],
};
const index = JSON.parse(fs.readFileSync(path.join(root, "canvas.json"), "utf8")), boards = {};
for (const [name, [make, size, start, x, y, title]] of Object.entries(files)) { fs.writeFileSync(path.join(root, name), make(size, start)); boards[name] = { x, y, w: size.W, h: size.H, title, page: "r5", is_interactive: true }; }
index.pages = [{ id: "r5", name: "Vòng 5: Thước + Bảng lọc" }, ...index.pages.filter((p) => p.id !== "r5")];
index.launch = { view: "canvas", page: "r5" };
index.boards = { ...boards, ...index.boards }; index.order = [...Object.keys(files), ...index.order.filter((n) => !files[n])];
index.notes = { r5a: { x: 0, y: -260, text: "Thước + Bảng lọc", kind: "title1", maxW: 3000, page: "r5" },
  r5note: { x: 3088, y: 0, w: 420, page: "r5", text: "Bảng lọc quyết định bài nào có trong danh sách. Thước sắp xếp và nhảy tới một mức, một chữ cái hoặc một hạng.\n\nCuộn danh sách thì thước chạy theo. Bấm một mức trên thước thì danh sách nhảy tới đó.\n\nBấm nút ▷ trên khung để dùng thử. Cấp độ và thành tích là số minh họa." }, ...index.notes };
fs.writeFileSync(path.join(root, "canvas.json"), JSON.stringify(index, null, 1));
console.log(Object.keys(files).map((n) => n + " " + fs.statSync(path.join(root, n)).size).join("\n"));

export { both };
