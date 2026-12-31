// sixth round: what was picked, put together. the strips menu with settings and a menu of the mods' buttons, opening the
// ruler and filters song list, which has settings too
import fs from "node:fs"; import path from "node:path";
import { tile, modIcon, EASE, MENU } from "./build3.mjs"; import { both } from "./build5.mjs"; import { root, SK, UN, T, btn, cut, svg, ICON, PHONE, TABLET } from "./build4.mjs";
const GEAR = "M12.220 2h-.440a2 2 0 0 0-2 2v.180a2 2 0 0 1-1 1.730l-.430.250a2 2 0 0 1-2 0l-.150-.080a2 2 0 0 0-2.730.730l-.220.380a2 2 0 0 0 .730 2.730l.150.100a2 2 0 0 1 1 1.720v.510a2 2 0 0 1-1 1.740l-.150.090a2 2 0 0 0-.730 2.730l.220.380a2 2 0 0 0 2.730.730l.150-.080a2 2 0 0 1 2 0l.430.250a2 2 0 0 1 1 1.730V20a2 2 0 0 0 2 2h.440a2 2 0 0 0 2-2v-.180a2 2 0 0 1 1-1.730l.430-.250a2 2 0 0 1 2 0l.150.080a2 2 0 0 0 2.730-.730l.220-.390a2 2 0 0 0-.730-2.730l-.150-.080a2 2 0 0 1-1-1.740v-.500a2 2 0 0 1 1-1.740l.150-.090a2 2 0 0 0 .730-2.730l-.220-.380a2 2 0 0 0-2.730-.730l-.150.080a2 2 0 0 1-2 0l-.430-.250a2 2 0 0 1-1-1.730V4a2 2 0 0 0-2-2z M12 9a3 3 0 1 0 0 6a3 3 0 0 0 0-6";
const GRID = "M4 4h6v6H4z M14 4h6v6h-6z M4 14h6v6H4z M14 14h6v6h-6z";
const icon = (d, size) => modIcon(size).replace("{{ m.icon }}", d);

// the chapters keep the pictures they had in the menu that was picked
const ART = new Function(MENU + " return CATS.map((c) => c.list.map((x) => x.art));")();
const MORE = [
"M12 2L2 7l10 5 10-5z M2 17l10 5 10-5 M2 12l10 5 10-5",
"M9 18V5l12-2v13 M6 15a3 3 0 1 0 0 6a3 3 0 0 0 0-6 M18 13a3 3 0 1 0 0 6a3 3 0 0 0 0-6",
"M22 12h-4l-3 9L9 3l-3 9H2",
"M12 2a10 10 0 1 0 0 20a10 10 0 0 0 0-20 M12 6v6l4 2",
"M13 2L3 14h9l-1 8 10-12h-9z",
"M5 3h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2z M21 15l-5-5L5 21",
"M20.840 4.610a5.500 5.500 0 0 0-7.780 0L12 5.670l-1.060-1.060a5.500 5.500 0 0 0-7.780 7.780L12 21.230l8.840-8.840a5.500 5.500 0 0 0 0-7.780z",
"M4 15s1-1 4-1 5 2 8 2 4-1 4-1V3s-1 1-4 1-5-2-8-2-4 1-4 1z M4 22v-7",
"M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z",
"M21 12.790A9 9 0 1 1 11.210 3A7 7 0 0 0 21 12.790z",
"M18 8a6 6 0 0 0-12 0c0 7-3 9-3 9h18s-3-2-3-9 M13.730 21a2 2 0 0 1-3.460 0",
"M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z M9 22V12h6v10",
"M18 10h-1.260A8 8 0 1 0 9 20h9a5 5 0 0 0 0-10z",
"M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z M12 7a3 3 0 1 0 0 6a3 3 0 0 0 0-6",
"M22 2L11 13 M22 2l-7 20-4-9-9-4z",
"M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z M12 9a3 3 0 1 0 0 6a3 3 0 0 0 0-6",
"M20 12v10H4V12 M2 7h20v5H2z M12 22V7 M12 7H7.500a2.500 2.500 0 0 1 0-5C11 2 12 7 12 7z M12 7h4.500a2.500 2.500 0 0 0 0-5C13 2 12 7 12 7z",
"M12 7a5 5 0 1 0 0 10a5 5 0 0 0 0-10 M12 1v2 M12 21v2 M4.200 4.200l1.400 1.400 M18.400 18.400l1.400 1.400 M1 12h2 M21 12h2 M4.200 19.800l1.400-1.400 M18.400 5.600l1.400-1.400"];
const data = `const ART = ${JSON.stringify(ART)};
const AT = { 'Glaciaxion': 'Legacy', 'Eradication Catastrophe': 'Legacy', 'Credits': 'Legacy', 'Dlyrotz': 'Legacy', 'Engine x Start!!': 'Legacy', 'Cipher': 'Legacy', 'HumaN': 'Legacy', 'Winter ↑cube↓': 'Legacy', 'Stasis': 'Chapter 5', 'Leave All Behind': 'Chapter 5', 'Sultan Rage': 'Chapter 6', 'volcanic': 'Chapter 6', 'Energy Synergy Matrix': 'Chapter 7', 'PixelRebelz': 'Chapter 7', 'Spasmodic': 'Chapter 8', 'DESULTORY SIGNALS': 'Chapter 9', 'Nhelv': 'Side story 1', 'Igallta': 'Side story 1', "Rrhar'il": 'Side story 2', 'DESTRUCTION 3,2,1': 'Side story 3', 'Distorted Fate': 'Side story 4', 'Class Memories': 'Singles', 'Burn': 'Singles', 'Aleph-0': 'Singles', 'Chronostasis': 'Singles' };
const CATS = [
 ['Main story', ['Legacy', 'Chapter 4', 'Chapter 5', 'Chapter 6', 'Chapter 7', 'Chapter 8', 'Chapter 9']],
 ['Side story', ['Side story 1', 'Side story 2', 'Side story 3', 'Side story 4']],
 ['Collab', ['Rizline', 'vivid/stasis', 'Muse Dash', 'KALPA', 'Lanota', 'Arcaea', 'OverRapid']],
 ['Artist', ['HyuN', 'GOOD', '姜米條', 'WAVEAT', 'Rising Sun Traxx']],
 ['Library', ['All songs', 'Singles', 'Starred', 'Fan charts']],
].map(([name, list], n) => ({ name, n, list: list.map((c, i) => {
  const ids = c === 'All songs' ? null : c === 'Starred' ? SONGS.filter((s) => s.star).map((s) => s.id) : SONGS.filter((s) => AT[s.name] === c).map((s) => s.id), want = 6 + (n * 3 + i * 2) % 5;
  if (ids && c !== 'Legacy' && c !== 'Starred') for (let k = 0; ids.length < want; k++) { const id = (n * 7 + i * 3 + k * 5) % SONGS.length; if (!ids.includes(id)) ids.push(id); }
  return { name: c, ids, count: (ids ?? SONGS).length + ' songs', art: ART[n][i] }; }) }));
const MODS = [
 ['Rooms', 'M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2 M9 3a4 4 0 1 0 0 8a4 4 0 0 0 0-8 M22 21v-2a4 4 0 0 0-3-3.870 M16 3.130a4 4 0 0 1 0 7.750'],
 ['Fan charts', 'M11 4a7 7 0 1 0 0 14a7 7 0 0 0 0-14 M20.500 20.500L16 16'],
 ['Editor', 'M17 3a2.830 2.830 0 1 1 4 4L7.500 20.500 2 22l1.500-5.500Z M15 5l4 4'],
 ['', 'M14.500 17.500L3 6V3h3l11.500 11.500 M13 19l6-6 M16 16l4 4 M19 21l2-2 M14.500 6.500L18 3h3v3l-3.500 3.500 M5 14l4 4 M7 17l-3 3 M3 19l2 2'],
 ['Cinematics', 'M4 11h16v8a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1z M4 11L3.200 7.200L18.800 3.600L19.600 7.400L4 11 M8 6l3 3.400 M13 4.900l3 3.400'],
 ['Ranking', 'M8 21h8 M12 17v4 M7 4h10v5a5 5 0 0 1-10 0z M17 5h3v2a3 3 0 0 1-3 3 M7 5H4v2a3 3 0 0 0 3 3'],
];
// tabs of mods nobody named: the game only gives their pictures
const MORE = ${JSON.stringify(MORE)}.map((d) => ['', d]);
`;
const SKY = `
const LIGHTS = [[0.04, 0.3, 17, 0.42, 5], [0.44, 0.26, 7, 0.3, 9], [0.25, 0.88, 15, 0.5, 7], [0.045, 0.86, 13, 0.36, 6], [0.93, 0.32, 11, 0.4, 8], [0.52, 0.73, 8, 0.24, 10], [0.7, 0.93, 16, 0.3, 5], [0.34, 0.55, 10, 0.26, 7], [0.8, 0.08, 19, 0.22, 4], [0.61, 0.14, 9, 0.3, 8]];
function paint(el, kind, t, unit, bold) {
  const c = el.getContext('2d'), W = el.width, H = el.height; c.clearRect(0, 0, W, H);
  if (kind === 'lights') for (const [x, y, r, a, v] of LIGHTS) {
    const px = x * W + Math.sin(t * 0.3 + y * 9) * 10 * unit, py = H * 1.1 - ((1.1 - y) * H + t * v * unit) % (H * 1.2), R = r * unit * 1.7, g = c.createRadialGradient(px, py, 0, px, py, R), k = Math.min(0.8, a * (bold ? 1.7 : 1) * (0.8 + 0.2 * Math.sin(t * 0.7 + x * 20)));
    g.addColorStop(0, 'rgba(226,230,240,' + k + ')'); g.addColorStop(0.56, 'rgba(226,230,240,' + k + ')'); g.addColorStop(0.62, 'rgba(210,222,240,' + k * 0.45 + ')'); g.addColorStop(1, 'rgba(210,222,240,0)'); c.fillStyle = g; c.fillRect(px - R, py - R, 2 * R, 2 * R);
  }
  if (kind === 'grid' || kind === 'special') c.drawImage(net(W, H, kind, unit, bold ? 0.75 : 0.1, true), 0, 0);
}
// the net's brighter parts: two still pictures of light fallen on it, one fading into the other
function shine(el, kind, unit, turn) {
  const W = el.width, H = el.height, c = el.getContext('2d'); c.globalCompositeOperation = 'source-over'; c.clearRect(0, 0, W, H); if (kind !== 'grid' && kind !== 'special') return;
  for (let k = 0; k < 3; k++) { const x = W / 2 + Math.sin(turn * 1.9 + k * 2.1) * W * 0.48, y = H / 2 + Math.cos(turn * 2.3 + k * 1.7) * H * 0.42, R = 430 * unit, g = c.createRadialGradient(x, y, 0, x, y, R); for (let i = 0; i < 7; i++) g.addColorStop(i / 6, 'rgba(255,255,255,' + (Math.exp(-((i / 6 * 2.4) ** 2) / 2) - (i === 6 ? 0.056 : 0)) + ')'); c.fillStyle = g; c.fillRect(x - R, y - R, 2 * R, 2 * R); }
  c.globalCompositeOperation = 'source-in'; c.drawImage(net(W, H, kind, unit, 0.46, false), 0, 0);
}
function net(W, H, kind, unit, strength, shade) {
  const el = Object.assign(document.createElement('canvas'), { width: W, height: H }), c = el.getContext('2d'), b = 128 * unit, a = b * 0.866, far = Math.hypot(W, H) / 2, ink = kind === 'grid' ? '196,206,236' : '255,255,255', near = (p) => p[0] * p[0] + p[1] * p[1] < 1.9 * far * far;
  const at = (p) => { const q = 1.1 - 0.16 * (p[0] * p[0] + p[1] * p[1]) / (far * far); return [W / 2 + p[0] * q, H / 2 + p[1] * q]; };
  const I = Math.ceil(W / 2 / a) + 2, J = Math.ceil(H / 2 / b) + 2, pt = (i, j) => [i * a, (j + (i & 1 ? 0.5 : 0)) * b], lines = [], dots = [];
  for (let i = -I; i <= I; i++) for (let j = -J; j <= J; j++) { const p = pt(i, j), odd = i & 1 ? 1 : 0; if (near(p)) dots.push(at(p));
    for (const q of [pt(i, j + 1), pt(i + 1, j + odd), pt(i + 1, j + odd - 1)]) { const m = [(p[0] + q[0]) / 2, (p[1] + q[1]) / 2]; if (near(m)) lines.push([at(p), at(m), at(q)]); } }
  const draw = (d, w, colour) => { c.beginPath(); for (const [A, B, C] of lines) { c.moveTo(A[0] + d, A[1] + d); c.quadraticCurveTo(2 * B[0] - (A[0] + C[0]) / 2 + d, 2 * B[1] - (A[1] + C[1]) / 2 + d, C[0] + d, C[1] + d); } c.lineWidth = w; c.strokeStyle = colour; c.stroke(); };
  if (shade) draw(3.5 * unit, 2.5 * unit, 'rgba(0,0,0,0.16)');
  draw(0, 1.6 * unit, 'rgba(' + ink + ',' + strength + ')');
  if (kind === 'special') { c.fillStyle = 'rgba(255,255,255,' + Math.min(1, strength * 1.8) + ')'; for (const [x, y] of dots) { c.beginPath(); c.arc(x, y, 3.2 * unit, 0, 7); c.fill(); } }
  return el;
}
// the names a player picks from. the game itself shows the lights until Chapter 8 is finished, then the grid
const SKIES = [['auto', 'Same as game'], ['lights', 'Lights'], ['grid', 'Grid'], ['special', 'Special grid'], ['none', 'None']];
const kindOf = (x) => x === 'auto' ? 'lights' : x;
`;
const start = (x) => `{ scene: 'menu', cat: 0, chapter: 'Legacy', within: null, sheet: false, added: 6, sky: 'auto', skies: false, ...${x} }`;

// a tablet's right side: every row runs from the slanted edge to the same margin at the right of the screen, whatever its
// proportions, and what's left in height goes to the bars and the picture
const M = 24;
function fit(size, ax, u) {
  const { W, H } = size, edge = (y) => ax + (H / 2 - y) * T, lean = (h) => (h / 2) * T;
  const row = (top, h, html, more = "") => { const left = Math.round(edge(top + h / 2) + u(28)); return `<div style="position: absolute; left: ${left}px; top: ${top}px; width: ${Math.round(W - u(M) - left - (more.includes(SK) ? lean(h) : 0))}px; height: ${h}px; display: flex; align-items: center; ${more}">${html}</div>`; };
  const tiles = `gap: ${u(6)}px; align-items: stretch; ${SK}`, label = (n) => `${UN}; font-size: ${u(n)}px; white-space: nowrap`;
  const barH = u(88), barY = H - barH, swY = barY - u(14) - u(60), lvY = swY - u(8) - u(70), scY = lvY - u(12) - u(44), nmY = scY - u(82);
  const ty = u(84), gaps = [u(12), u(14), u(6), u(10)], fixed = 4 * u(60) + gaps.reduce((a, b) => a + b), hist = Math.min(u(190), nmY - u(18) - ty - fixed);
  const y1 = ty + hist + gaps[0], y2 = y1 + u(60) + gaps[1], y3 = y2 + u(60) + gaps[2], y4 = y3 + u(60) + gaps[3];
  const chips = (y, list, n) => row(y, u(60), `<sc-for list="{{ ${list} }}" as="c" hint-placeholder-count="${n}"><button aria-pressed="{{ c.on }}" onClick="{{ c.go }}" style="${btn} flex: 1 1 0; background: {{ c.bg }}; color: {{ c.ink }}"><span style="${label(19)}; font-weight: 500">{{ c.t }}</span></button></sc-for>`, tiles);
  const act = (icon, name, go) => `<button onClick="{{ ${go} }}" style="${btn} flex: 1 1 0; background: rgba(255,255,255,0.14)"><span style="${label(19)}; display: inline-flex; align-items: center; gap: ${u(10)}px">${svg(u(26), ICON[icon])}${name}</span></button>`;
  const top = (html) => `<div style="position: absolute; right: ${u(M)}px; top: ${u(12)}px; height: ${u(60)}px; display: flex; align-items: center; gap: ${u(24)}px; font-size: ${u(18)}px">${html}</div>`, word = (go, icon, text) => `<button onClick="{{ ${go} }}" style="${btn} height: ${u(60)}px; background: transparent; display: flex; align-items: center; gap: ${u(8)}px">${svg(u(22), ICON[icon])}${text}</button>`;
  const over = Math.round(edge(barY + barH / 2) + u(28));
  return {
    bar: hist - u(34),
    details: (corner) => `<div aria-hidden="true" style="position: absolute; left: ${ax}px; top: 0; width: ${W}px; height: ${H}px; ${SK}; overflow: hidden"><div style="position: absolute; top: 0; bottom: 0; left: -${Math.round(H / 2 * T)}px; width: ${W - ax + Math.round(H * T)}px; background: {{ art }}"></div>
<div style="position: absolute; left: 0; right: 0; top: 0; height: ${u(110)}px; background: linear-gradient(rgba(0,0,0,0.6), transparent)"></div>
<div style="position: absolute; left: 0; right: 0; bottom: 0; height: ${H - nmY + u(170)}px; background: linear-gradient(transparent, rgba(0,0,0,0.88) 48%, rgba(0,0,0,0.94))"></div></div>
<sc-if value="{{ panel }}" hint-placeholder-val="{{ true }}"><div aria-hidden="true" style="position: absolute; left: ${Math.round(edge((y4 + u(66)) / 2))}px; top: 0; width: ${W}px; height: ${y4 + u(66)}px; ${SK}; background: rgba(9,11,17,0.94)"></div></sc-if>
<sc-if value="{{ resting }}" hint-placeholder-val="{{ true }}">${top(`${word("search", "search", "Search")}${word("random", "random", "Random")}<span style="white-space: nowrap; font-variant-numeric: tabular-nums">RKS <span style="font-weight: 600">{{ rks }}</span></span>${corner}`)}</sc-if>
<sc-if value="{{ typing }}" hint-placeholder-val="{{ false }}">${top(`<input aria-label="Search" placeholder="Song or artist" ref="{{ field }}" onBlur="{{ typed }}" onKeyDown="{{ entered }}" style="box-sizing: border-box; width: ${Math.round(W - u(M) - edge(0) - u(28))}px; height: ${u(60)}px; padding: 0 ${u(20)}px; border: 0; outline: 0; background: #fff; color: #000; font: inherit; font-size: ${u(20)}px">`)}</sc-if>
${row(nmY, u(82), `<div style="flex: 1; min-width: 0"><div style="font-size: ${u(46)}px; line-height: 1.2; font-weight: 500; ${cut}"><span style="font-size: {{ nsize }}">{{ name }}</span></div><div style="min-height: ${u(22)}px; font-size: ${u(18)}px; ${cut}">{{ by }}</div></div>
<button aria-label="Star" aria-pressed="{{ starOn }}" onClick="{{ star }}" style="${btn} width: ${u(60)}px; height: ${u(60)}px; margin-right: -${u(14)}px; background: transparent; display: flex; align-items: center; justify-content: center"><sc-if value="{{ starred }}" hint-placeholder-val="{{ true }}"><span style="color: #f5f25b; display: flex">${svg(u(32), ICON.star, "currentColor")}</span></sc-if><sc-if value="{{ plain }}" hint-placeholder-val="{{ false }}">${svg(u(32), ICON.star)}</sc-if></button>`)}
${row(scY, u(44), `<span style="font-size: ${u(34)}px; font-weight: 500; font-variant-numeric: tabular-nums">{{ best }}</span><span style="margin-left: ${u(14)}px; font-size: ${u(34)}px; font-weight: 600; color: {{ gink }}">{{ g }}</span><span style="margin-left: auto; font-size: ${u(24)}px; font-variant-numeric: tabular-nums">{{ acc }}</span>`)}
${row(lvY, u(70), `<sc-for list="{{ levels }}" as="l" hint-placeholder-count="4"><button aria-pressed="{{ l.on }}" onClick="{{ l.go }}" style="${btn} flex: 1 1 0; background: {{ l.bg }}; box-shadow: inset 0 -${u(4)}px 0 {{ l.base }}"><span style="${UN}; font-size: ${u(30)}px; font-weight: 600">{{ l.n }}</span><span style="${UN}; font-size: ${u(17)}px; margin-left: ${u(7)}px">{{ l.d }}</span></button></sc-for>`, tiles)}
${row(swY, u(60), `<sc-for list="{{ switches }}" as="c" hint-placeholder-count="3"><button aria-pressed="{{ c.on }}" onClick="{{ c.go }}" style="${btn} flex: 1 1 0; background: rgba(255,255,255,0.07); box-shadow: inset 0 -${u(3)}px 0 {{ c.line }}"><span style="${label(19)}; font-weight: {{ c.weight }}">{{ c.t }}</span></button></sc-for>`, tiles)}
<div style="position: absolute; left: ${over}px; bottom: 0; width: ${Math.round(W - over + lean(barH))}px; height: ${barH}px; display: flex; ${tiles}">${act("bot", "Autoplay", "auto")}${act("clock", "Replays", "replays")}<button onClick="{{ play }}" style="${btn} flex: 1.7 1 0; background: #fff; color: #000"><span style="${UN}; padding-right: ${Math.round(lean(barH))}px; font-size: ${u(34)}px; font-weight: 600">{{ playText }}</span></button></div>`,
    panel: `<sc-if value="{{ panel }}" hint-placeholder-val="{{ true }}">
${row(ty, hist, `<sc-for list="{{ bars }}" as="b" hint-placeholder-count="7"><button aria-label="{{ b.label }}" aria-pressed="{{ b.on }}" onClick="{{ b.go }}" style="${btn} flex: 1 1 0; background: transparent; display: flex; flex-direction: column; justify-content: flex-end"><span style="display: block; width: 100%; height: {{ b.h }}; background: {{ b.bg }}; transition: height 0.2s"></span><span style="${UN}; width: 100%; height: ${u(34)}px; line-height: ${u(34)}px; text-align: center; font-size: ${u(19)}px; font-weight: {{ b.weight }}">{{ b.t }}</span></button></sc-for>`, tiles)}
${chips(y1, "difs", 4)}${chips(y2, "tests1", 3)}${chips(y3, "tests2", 2)}
${row(y4, u(60), `<sc-if value="{{ any }}" hint-placeholder-val="{{ true }}"><button onClick="{{ clear }}" style="${btn} height: ${u(60)}px; background: transparent; font-size: ${u(19)}px; font-weight: 600">Clear all</button></sc-if><button onClick="{{ toggle }}" style="${btn} height: ${u(60)}px; min-width: ${u(60)}px; margin-left: auto; background: transparent; font-size: ${u(19)}px; font-weight: 600; text-align: right">Close</button>`)}</sc-if>`,
  };
}

const shell = {
  fit,
  title: "Phigros minimal", data: data + SKY, more: "last = {};\n",
  vals: `  // the menu: a category opens into its chapters, a chapter into its songs without any filter, back on the song it was left on
  v.menu = st.scene === 'menu'; v.songs = !v.menu; v.title = st.chapter; v.home = CATS.find((c) => c.list.some((x) => x.name === st.chapter)).name;
  v.back = () => { this.last[st.chapter] = st.key; set({ scene: 'menu', q: '', open: false, typing: false }); };
  const grid = (n) => { if (!FILLW) return { cols: 3, h: LOW }; let best; for (let cols = 2; cols < 5; cols++) { const w = (FILLW - (cols - 1) * SEAM) / cols, down = Math.ceil(n / cols), h = Math.max(LOW, (FILLH - (down - 1) * SEAM) / down), used = Math.min(1, (down * h + (down - 1) * SEAM) / FILLH), bad = Math.abs(Math.log(w / h / 1.6)) + 2 * (1 - used); if (!best || bad < best.bad) best = { cols, h: Math.floor(h), bad }; } return best; };
  v.cats = CATS.map((c) => { const open = c.n === st.cat, first = !c.n, last = c.n === CATS.length - 1, box = grid(c.list.length); return { l: (first ? BLEED : 0) + 'px', r: (last ? BLEED : 0) + 'px', ml: (first ? -BLEED : 0) + 'px', mr: (last ? -BLEED : 0) + 'px', cols: 'repeat(' + box.cols + ', minmax(0, 1fr))', h: box.h + 'px', name: c.name, open, shut: !open, art: c.list[0].art, count: c.list.length, first: c.name.split(' ')[0], second: c.name.split(' ')[1] || '', flex: open ? '1 1 0px' : '0 0 ' + (SHUT + (first || last ? BLEED : 0)) + 'px', shade: open ? 'linear-gradient(rgba(0,0,0,DIM), rgba(0,0,0,0.84))' : 'linear-gradient(rgba(0,0,0,0.3), rgba(0,0,0,0.72) 78%)',
    go: () => set({ cat: c.n, sheet: false, skies: false }), list: c.list.map((x, i) => ({ span: 'span ' + (FILLW && i === c.list.length - 1 ? box.cols - i % box.cols : 1), name: x.name, art: x.art, count: x.count, edge: x.name === st.chapter ? '#ffffff' : 'transparent', last: x.name === st.chapter ? 'true' : 'false',
      go: () => { if (this.last[x.name]) this.kept = this.last[x.name]; this.go({ scene: 'songs', chapter: x.name, within: x.ids, sheet: false, q: '', f: {}, dif: {}, lo: 0, hi: 6 }); } })) }; });
  if (v.menu) v.art = CATS[st.cat].list[0].art;
  // the panel grows with the tabs there are, counted from Settings leftwards as the game puts them: up to three a row and
  // MAXROWS rows, then a column more at a time on the left, and once the screen is full it scrolls
  { const n = st.added, R = MAXROWS, block = 3 * R, down = Math.min(R, Math.ceil(n / 3)), across = n <= block ? Math.min(n, 3) : 3 + Math.ceil((n - block) / R);
  const inner = across * (TW + GAP) - GAP, slant = Math.round((down * TH + (down - 1) * GAP + PAD * 2) * ${T}), wide = Math.min(inner, WIDTH - EDGE - slant - 2 * PAD - ASIDE), ext = STRETCH ? slant + EDGE + PAD : 0, spare = (y) => x0(y) + 'px', x0 = (y) => ext ? Math.round((PAD + y * (TH + GAP) + TH / 2) * ${T}) : 0;
  v.mods = [...MORE.slice().reverse(), ...MODS].slice(-n || 99).reverse().map(([t, icon], i) => { const [x, y] = i < block ? [i % 3, Math.floor(i / 3)] : [3 + Math.floor((i - block) / R), (i - block) % R];
    return { t, icon, x, y, spare: x ? '0px' : spare(y), named: !!t, plain: !t, label: t || 'Mod', area: (down - y) + ' / ' + (x + 1), go: () => set({ say: (t || 'This mod') + ' opens here.', sheet: false }) }; }).sort((a, b) => b.y - a.y || b.x - a.x);
  v.panelLeft = WIDTH - EDGE - slant - 2 * PAD - wide + 'px'; v.panelWide = wide + ext + 'px'; v.rowsOf = 'repeat(' + down + ', TH' + 'px)'; v.colsOf = (TW + ext) + 'px' + (across > 1 ? ' repeat(' + (across - 1) + ', TW' + 'px)' : ''); v.some = n > 0;
  v.wheel = (el) => { if (el && !el.turned) { el.turned = true; el.addEventListener('wheel', (e) => { el.scrollLeft -= e.deltaY; }, { passive: true }); } };
  v.added = n; v.fewer = () => set({ added: Math.max(0, n - 1), sheet: n > 1, scene: 'menu' }); v.greater = () => set({ added: Math.min(24, n + 1), sheet: true, scene: 'menu' });
  v.counts = [2, 6, 12, 18, 24].map((c) => ({ c, on: c === n ? 'true' : 'false', bg: c === n ? '#ffffff' : 'rgba(255,255,255,0.14)', ink: c === n ? '#000000' : '#ffffff', go: () => set({ added: c, sheet: true, scene: 'menu' }) })); }
  // the lights are drawn 25 times a second; the net once, its light fading by itself. all of it stands still for who asked for less motion
  v.shineA = (el) => { if (el) this.a = el; }; v.shineB = (el) => { if (el) this.b = el; };
  v.sky = (el) => { if (!el) return; this.air = el; if (this.blowing) return; this.blowing = true; const still = matchMedia('(prefers-reduced-motion: reduce)').matches; let last = 0, was = '';
    const turn = (ms) => { if (!this.air.isConnected) { this.blowing = false; return; } const k = kindOf(this.state.sky), fresh = k !== was;
      if (fresh && this.a && this.b) { was = k; shine(this.a, k, UNIT, 0); shine(this.b, k, UNIT, 1); if (!this.fades) { const f = (x, from, to) => still ? x.style.opacity = from : x.animate([{ opacity: from }, { opacity: to }], { duration: 7000, direction: 'alternate', iterations: Infinity, easing: 'ease-in-out' }); f(this.a, 1, 0); f(this.b, 0, 1); this.fades = true; } }
      if (fresh || (!still && k === 'lights' && ms - last > 38)) { paint(this.air, k, still ? 0 : ms / 1000, UNIT); last = ms; } requestAnimationFrame(turn); }; requestAnimationFrame(turn); };
  v.skies = SKIES.map(([id, t]) => ({ t, on: id === st.sky ? 'true' : 'false', edge: id === st.sky ? '#ffffff' : 'transparent', see: (el) => { if (el && !el.done) { el.done = true; paint(el, kindOf(id), 4, (id === 'grid' || id === 'special' ? 0.42 : 0.55) * UNIT, true); } }, go: () => set({ sky: id }) }));
  v.airing = st.skies && !st.sheet; v.airLine = v.airing ? '#ffffff' : 'transparent'; v.air_ = () => set({ skies: !v.airing, sheet: false });
  v.sheet = st.sheet; v.sheetLine = st.sheet ? '#ffffff' : 'transparent'; v.more_ = () => set({ sheet: !st.sheet, skies: false });
  v.full = () => set({ say: "The game's own menu shows here.", sheet: false }); v.settings = () => set({ say: "The game's settings open here, with the mods' own tabs.", sheet: false });
`,
  // a phone's bar has the room for the icon alone
  corner: ({ tablet }, u) => tablet ? `<button onClick="{{ settings }}" style="${btn} height: ${u(60)}px; background: transparent; display: flex; align-items: center; gap: ${u(8)}px">${icon(GEAR, u(22))}Settings</button>`
    : `<button aria-label="Settings" onClick="{{ settings }}" style="${btn} width: ${u(50)}px; height: ${u(60)}px; margin: 0 -${u(12)}px 0 -${u(8)}px; background: transparent; display: flex; align-items: center; justify-content: center">${icon(GEAR, u(25))}</button>`,
  wrap: (songs, { W, H, tablet }, u) => {
    const top = tablet ? 0 : u(20), dock = u(80), AH = H - top - dock - u(8), sh = AH / 2 * T, left = Math.round(sh + u(8)), width = Math.round(W - 2 * sh - u(16)) , th = tablet ? u(132) : 99, tw = u(144), th2 = u(100);
    const act = (go, d, name, more = "") => `<button ${more} onClick="{{ ${go} }}" style="${btn} width: ${u(100)}px; height: ${u(68)}px; background: transparent; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: ${u(5)}px; font-size: ${u(15)}px; white-space: nowrap">${icon(d, u(27))}${name}</button>`;
    const strips = `<div style="position: absolute; left: ${left}px; top: ${top}px; width: ${width}px; height: ${AH}px; ${SK}; display: flex; gap: ${u(8)}px">
<sc-for list="{{ cats }}" as="c" hint-placeholder-count="5">
<section style="position: relative; flex: {{ c.flex }}; margin-left: {{ c.ml }}; margin-right: {{ c.mr }}; min-width: 0; overflow: hidden; transition: flex ${EASE}">`;
    const cw = u(144), ch = u(100), pw = 5 * cw + 4 * u(6), lean = Math.round((ch + u(28)) * T);
    return `<sc-if value="{{ menu }}" hint-placeholder-val="{{ true }}">
${strips.replace("<div style", '<div aria-hidden="true" style')}
<div style="position: absolute; inset: 0 -${Math.round(sh)}px; background: {{ c.art }}"></div>
<div style="position: absolute; inset: 0; background: {{ c.shade }}"></div>
</section>
</sc-for></div></sc-if>
${["sky", "shineA", "shineB"].map((x) => `<canvas aria-hidden="true" ref="{{ ${x} }}" width="${W}" height="${H}" style="position: absolute; left: 0; top: 0; width: ${W}px; height: ${H}px; pointer-events: none"></canvas>`).join("\n")}
<sc-if value="{{ menu }}" hint-placeholder-val="{{ true }}">
<div aria-hidden="true" style="position: absolute; left: 0; right: 0; bottom: 0; height: ${dock}px; background: rgba(6,8,13,0.5)"></div>
${strips}
<sc-if value="{{ c.shut }}" hint-placeholder-val="{{ false }}">
<button aria-expanded="false" onClick="{{ c.go }}" style="${btn} position: absolute; inset: 0; width: 100%; background: transparent; text-align: left">
<span style="position: absolute; left: ${u(14)}px; margin-left: {{ c.l }}; bottom: ${u(16)}px; transform: skewX(14.4deg); font-size: ${u(20)}px; font-weight: 500; line-height: 1.15"><span style="display: block">{{ c.first }}</span><span style="display: block">{{ c.second }}</span><span style="display: block; margin-top: ${u(4)}px; font-size: ${u(16)}px; font-weight: 400">{{ c.count }}</span></span></button>
</sc-if>
<sc-if value="{{ c.open }}" hint-placeholder-val="{{ true }}">
<div style="position: absolute; top: 0; bottom: 0; left: {{ c.l }}; right: {{ c.r }}; display: flex; flex-direction: column; justify-content: space-between; padding: ${u(12)}px ${u(14)}px ${u(14)}px; box-sizing: border-box; min-width: ${u(tablet ? 700 : 560)}px">
<h1 style="margin: 0 0 0 ${u(16)}px; height: ${u(66)}px; line-height: ${u(60)}px; font-size: ${u(tablet ? 52 : 38)}px; font-weight: 500; white-space: nowrap"><span style="${UN}">{{ c.name }}</span></h1>
<div style="max-height: ${AH - u(94)}px; overflow-y: auto; display: grid; grid-template-columns: {{ c.cols }}; gap: ${u(8)}px">
<sc-for list="{{ c.list }}" as="x" hint-placeholder-count="7">
${tile(u, th, tablet ? 26 : 21).replace(`height: ${th}px`, "grid-column: {{ x.span }}; height: {{ c.h }}")}
</sc-for></div></div>
</sc-if>
</section>
</sc-for></div>
<sc-if value="{{ sheet }}" hint-placeholder-val="{{ false }}">
<button aria-label="Close" onClick="{{ more_ }}" style="${btn} position: absolute; left: 0; top: 0; width: 100%; height: ${H - dock}px; background: rgba(0,0,0,0.62)"></button>
<div role="group" aria-label="Mods" style="position: absolute; left: {{ panelLeft }}; bottom: ${dock}px; width: ${W}px; box-sizing: border-box; padding: ${u(14)}px; background: #101318; transform-origin: 0 100%; ${SK}"><div ref="{{ wheel }}" style="direction: rtl; width: {{ panelWide }}; overflow-x: auto; overflow-y: hidden; overscroll-behavior: contain"><div style="display: grid; grid-template-columns: {{ colsOf }}; grid-template-rows: {{ rowsOf }}; gap: ${u(6)}px">
<sc-for list="{{ mods }}" as="m" hint-placeholder-count="6">
<button aria-label="{{ m.label }}" onClick="{{ m.go }}" style="${btn} direction: ltr; box-sizing: border-box; padding-right: {{ m.spare }}; grid-area: {{ m.area }}; height: ${th2}px; background: rgba(255,255,255,0.14)"><sc-if value="{{ m.named }}" hint-placeholder-val="{{ true }}"><span style="${UN}; font-size: ${u(17)}px; font-weight: 500; white-space: nowrap"><span style="display: block; height: ${u(30)}px; margin-bottom: ${u(8)}px">${modIcon(u(30))}</span>{{ m.t }}</span></sc-if><sc-if value="{{ m.plain }}" hint-placeholder-val="{{ false }}"><span style="${UN}; height: ${u(42)}px">${modIcon(u(42))}</span></sc-if></button>
</sc-for></div></div></div>
</sc-if>
<sc-if value="{{ airing }}" hint-placeholder-val="{{ false }}">
<button aria-label="Close" onClick="{{ air_ }}" style="${btn} position: absolute; left: 0; top: 0; width: 100%; height: ${H - dock}px; background: transparent"></button>
<div role="group" aria-label="Background" style="position: absolute; left: -${u(200)}px; bottom: ${dock}px; width: ${pw + u(200 + 28 + 14) + lean}px; box-sizing: border-box; padding: ${u(14)}px ${u(14)}px ${u(14)}px ${u(200 + 28)}px; background: #101318; transform-origin: 0 100%; ${SK}; display: flex; gap: ${u(6)}px">
<sc-for list="{{ skies }}" as="k" hint-placeholder-count="5">
<button aria-pressed="{{ k.on }}" onClick="{{ k.go }}" style="${btn} position: relative; flex: none; width: ${cw}px; height: ${ch}px; overflow: hidden; background: #262c3a"><canvas aria-hidden="true" ref="{{ k.see }}" width="${cw + Math.round(ch * T)}" height="${ch}" style="position: absolute; top: 0; left: -${Math.round(ch * T / 2)}px; ${UN.replace("display: inline-block", "display: block")}"></canvas>
<span aria-hidden="true" style="position: absolute; inset: 0; background: linear-gradient(transparent 40%, rgba(0,0,0,0.72) 78%); box-shadow: inset 0 0 0 ${u(3)}px {{ k.edge }}"></span>
<span style="position: absolute; left: 0; right: 0; bottom: ${u(10)}px; ${UN.replace("display: inline-block", "display: block")}; text-align: center; font-size: ${u(17)}px; font-weight: 500; white-space: nowrap">{{ k.t }}</span></button>
</sc-for></div>
</sc-if>
<div style="position: absolute; left: ${u(28)}px; right: ${u(16)}px; bottom: 0; height: ${dock}px; display: flex; align-items: center; justify-content: space-between">
<button onClick="{{ full }}" style="${btn} height: ${u(64)}px; background: transparent; font-size: ${u(18)}px">Full menu</button><button aria-expanded="{{ airing }}" onClick="{{ air_ }}" style="${btn} height: ${u(68)}px; margin: 0 auto 0 ${u(22)}px; padding: 0 ${u(10)}px; background: transparent; box-shadow: inset 0 -${u(3)}px 0 {{ airLine }}; font-size: ${u(18)}px">Background</button>
<div style="display: flex"><sc-if value="{{ some }}" hint-placeholder-val="{{ true }}"><div style="box-shadow: inset 0 -${u(3)}px 0 {{ sheetLine }}">${act("more_", GRID, "Mods", 'aria-expanded="{{ sheet }}"')}</div></sc-if>${act("settings", GEAR, "Settings")}</div></div>
</sc-if>
<sc-if value="{{ songs }}" hint-placeholder-val="{{ false }}">
<div aria-hidden="true" style="position: absolute; inset: 0; background: rgba(6,8,13,0.36)"></div>
${songs.replace("Library</button>", "{{ home }}</button>")}
</sc-if>`;
  },
};
// a strip under the screen, not part of it, to try more and fewer mods
const TRY = 96;
const strip = (html, { W, H }) => `<div style="position: absolute; left: 0; top: 0; width: ${W}px; height: ${H}px; overflow: hidden">${html}</div>
<div style="position: absolute; left: 0; top: ${H}px; width: ${W}px; height: ${TRY}px; box-sizing: border-box; padding: 0 28px; background: #000; border-top: 12px solid #2b2f38; display: flex; align-items: center; gap: 8px; font-size: 20px"><span lang="vi" style="margin-right: auto">Thử số nút mod (dải này không có trong game)</span>
<button aria-label="Bớt một mod" onClick="{{ fewer }}" style="${btn} width: 60px; height: 60px; background: rgba(255,255,255,0.14); font-size: 28px">−</button><span style="width: 56px; text-align: center; font-size: 28px; font-weight: 600">{{ added }}</span><button aria-label="Thêm một mod" onClick="{{ greater }}" style="${btn} width: 60px; height: 60px; margin-right: 24px; background: rgba(255,255,255,0.14); font-size: 28px">+</button>
<sc-for list="{{ counts }}" as="c" hint-placeholder-count="5"><button aria-pressed="{{ c.on }}" onClick="{{ c.go }}" style="${btn} width: 64px; height: 60px; background: {{ c.bg }}; color: {{ c.ink }}; font-size: 20px; font-weight: 500">{{ c.c }}</button></sc-for></div>`;
// how far the outer strips go on past a tablet's sides, and the room for chapters in the open one
const frame = ({ W, H, tablet }, u) => { if (!tablet) return { BLEED: 0, FILLW: 0, FILLH: 0 }; const AH = H - u(80) - u(8), sh = (AH / 2) * T; return { BLEED: Math.ceil(2 * sh + u(16)), FILLW: Math.round(W - 2 * sh - u(16) - 4 * (u(94) + u(8)) - 2 * u(14)), FILLH: AH - u(94) }; };
const whole = (size, x, tried) => { const u = (n) => Math.round(n * size.s), sizes = { SHUT: u(94), DIM: size.tablet ? 0.2 : 0.66, MAXROWS: size.tablet ? 4 : 3, TW: u(144), TH: u(100), GAP: u(6), PAD: u(14), EDGE: u(16), ASIDE: u(100), WIDTH: size.W, STRETCH: size.tablet, SEAM: u(8), LOW: size.tablet ? u(132) : 99, UNIT: size.s, ...frame(size, u) };
  return both(size, start(x), { ...shell, vals: shell.vals.replace(/\b(SHUT|MAXROWS|TW|TH|GAP|PAD|EDGE|ASIDE|WIDTH|STRETCH|SEAM|LOW|BLEED|FILLW|FILLH|UNIT)(?=px|\b)|\bDIM\b/g, (k) => sizes[k]), ...(tried && { board: size.H + TRY, wrap: (songs, s, v) => strip(shell.wrap(songs, s, v), s) }) }).replace("brightness(0.26)", "brightness(0.4)"); };

const WIDE = { W: 1728, H: 1080, s: 1.15, tablet: true }; // 16:10, TABLET is 4:3
const files = {
  "FinalPhone.dc.html": [PHONE, "{}", 0, 0, "1. Menu chính: Mods và Settings ở góc phải"],
  "FinalPhoneMods.dc.html": [PHONE, "{ sheet: true }", 0, 660, "2. Bấm Mods: bảng nở theo số nút mod", true],
  "FinalPhoneSongs.dc.html": [PHONE, "{ scene: 'songs', chapter: 'All songs', cat: 4 }", 0, 1416, "3. Danh sách bài: Settings ở góc trên phải"],
  "BackPhone.dc.html": [PHONE, "{ skies: true, sky: 'grid' }", 0, 2076, "4. Bấm Background: chọn nền, đổi ngay phía sau"],
  "BackPhoneSongs.dc.html": [PHONE, "{ scene: 'songs', chapter: 'All songs', cat: 4, sky: 'grid' }", 0, 2736, "5. Nền đã chọn có ở cả danh sách bài"],
  "BackTablet.dc.html": [TABLET, "{ skies: true, sky: 'grid' }", 1280, 2832, "Tablet 4:3: chọn nền"],
  "FinalTablet.dc.html": [TABLET, "{ sheet: true }", 1280, 0, "Tablet 4:3: menu chính, đang mở Mods"],
  "FinalTabletSongs.dc.html": [TABLET, "{ scene: 'songs', chapter: 'All songs', cat: 4 }", 1280, 1416, "Tablet 4:3: danh sách bài"],
  "FinalTabletWide.dc.html": [WIDE, "{}", 3088, 0, "Tablet 16:10: menu chính"],
  "FinalTabletWideSongs.dc.html": [WIDE, "{ scene: 'songs', chapter: 'All songs', cat: 4, open: true }", 3088, 1200, "Tablet 16:10: danh sách bài, đang mở Filter"],
};
const index = JSON.parse(fs.readFileSync(path.join(root, "canvas.json"), "utf8")), boards = {};
for (const [name, [size, x0, x, y, title, tried]] of Object.entries(files)) { fs.writeFileSync(path.join(root, name), whole(size, x0, tried)); boards[name] = { x, y, w: size.W, h: size.H + (tried ? TRY : 0), title, page: "r6", is_interactive: true }; }
index.pages = [{ id: "r6", name: "Bản chốt" }, ...index.pages.filter((p) => p.id !== "r6")];
index.launch = { view: "canvas", page: "r6" };
index.boards = { ...boards, ...Object.fromEntries(Object.entries(index.boards).filter(([n]) => !files[n])) }; index.order = [...Object.keys(files), ...index.order.filter((n) => !files[n])];
const { r6a, r6note, r6back, ...older } = index.notes;
index.notes = { r6a: { x: 0, y: -260, text: "Bản chốt", kind: "title1", maxW: 3000, page: "r6" },
  r6note: { x: 4896, y: 0, w: 420, page: "r6", text: "Khung nào cũng chạy liền mạch: chạm nhóm, chạm chapter, vào danh sách bài, bấm nút quay lại là về menu.\n\nBấm nút ▷ trên khung để dùng thử.\n\nCấp độ, thành tích và việc xếp bài vào chapter là số minh họa. Khung 2 có dải thử ở dưới để thêm hoặc bớt nút mod. Nút mod nào chưa biết tên thì chỉ hiện biểu tượng." },
  r6back: { x: 0, y: 3396, w: 1200, page: "r6", text: "Nền Lights và Grid vẽ lại theo hai ảnh chụp bạn gửi. Trong game, mod dùng chính nền của game chứ không dùng hình vẽ này.\n\nSpecial grid là hình tạm: mình chỉ biết game có loại nền thứ ba này, chưa thấy nó trông ra sao." }, ...older };
fs.writeFileSync(path.join(root, "canvas.json"), JSON.stringify(index, null, 1));
console.log(Object.keys(files).map((n) => n + " " + fs.statSync(path.join(root, n)).size).join("\n"), index.pages.map((p) => p.id).join());

fs.mkdirSync("still", { recursive: true });
for (const [name, size, n] of [["P2", PHONE, 2], ["P6", PHONE, 6], ["P9", PHONE, 9], ["P12", PHONE, 12], ["P24", PHONE, 24], ["T6", TABLET, 6], ["T14", TABLET, 14]]) fs.writeFileSync("still/" + name + ".dc.html", whole(size, "{ sheet: true, added: " + n + " }"));
// boards only for measuring: every tablet shape, each screen
for (const [n, H] of [["4x3", 1296], ["10x7", 1204], ["3x2", 1152], ["16x10", 1080], ["5x3", 1037]]) {
  const size = { W: 1728, H, s: 1.15, tablet: true };
  fs.writeFileSync(`still/Fit-${n}-songs.dc.html`, whole(size, "{ scene: 'songs', chapter: 'All songs', cat: 4, open: true, difs: ['IN'] }"));
  for (const c of [0, 1, 3]) fs.writeFileSync(`still/Fit-${n}-menu${c}.dc.html`, whole(size, `{ cat: ${c} }`));
  for (const m of [2, 6, 32, 40]) fs.writeFileSync(`still/Fit-${n}-mods${m}.dc.html`, whole(size, `{ sheet: true, added: ${m} }`).replace('...MORE.slice().reverse()', '...MORE, ...MORE, ...MORE'));
}
