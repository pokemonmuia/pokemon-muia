const $ = s => document.querySelector(s), T = 32, MARGIN = 9;
const mac = /Mac/.test(navigator.platform), CMD = mac ? '⌘' : 'Ctrl+';
const st = { map: null, layer: 0, tool: 'pencil', scale: 1, brush: { w: 1, h: 1, c: [0] }, palRect: [0, 0, 1, 1], dim: true, below: false, near: true, grid: false, pass: false, allSel: false, sel: null, hover: null, clip: null, stamp: false, evSel: null, world: false, tree: new Set() };
let P = null, IMG = new Map(), raf = 0;
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

// ================= immagini
async function image(path) {
  if (IMG.has(path)) return IMG.get(path);
  const pr = (async () => { try { const n = P.newFiles.get(path); return await createImageBitmap(n ? new Blob([n]) : await P.disk.file(path)); } catch { return null; } })();
  IMG.set(path, pr); return pr;
}
const TSC = new Map(); // tileset pronti da disegnare
async function tileset(id) {
  if (TSC.has(id)) return TSC.get(id);
  const t = P.tilesets[id]; if (!t) return null;
  const im = t.file ? await image(`Graphics/Tilesets/${t.file}.png`) : null, H = 2048, r = { t, slices: [], h: im ? im.height : 0, miss: !!t.file && !im };
  if (im) for (let y = 0; y < im.height; y += H) { const c = new OffscreenCanvas(256, Math.min(H, im.height - y)); c.getContext('2d').drawImage(im, 0, -y); r.slices.push(c); }
  r.auto = await Promise.all(t.autos.map(async n => {
    const a = n ? await image(`Graphics/Autotiles/${n}.png`) : null; if (!a) return null;
    const c = new OffscreenCanvas(256, 192), g = c.getContext('2d');
    for (let i = 0; i < 48; i++) { const X = i % 8 * T, Y = (i >> 3) * T;
      if (a.height < 128) g.drawImage(a, 0, 0, T, T, X, Y, T, T);
      else AT_PAT[i].forEach((p, q) => g.drawImage(a, (p - 1) % 6 * 16, Math.floor((p - 1) / 6) * 16, 16, 16, X + q % 2 * 16, Y + (q >> 1) * 16, 16, 16)); }
    return c;
  }));
  TSC.set(id, r); return r;
}
function tile(g, ts, v, x, y, w, h) {
  if (v < 48) return;
  if (v < 384) { const a = ts.auto[(v / 48 | 0) - 1]; if (a) g.drawImage(a, v % 8 * T, (v % 48 >> 3) * T, T, T, x, y, w, h); return; }
  const n = v - 384, sy = (n >> 3) * T, s = ts.slices[sy >> 11]; if (s) g.drawImage(s, (n & 7) * T, sy & 2047, T, T, x, y, w, h);
}
const evImg = e => { // disegno della prima pagina dell'evento
  const p = RM.get(e.node, '@pages').a[0]; if (!p) return null; const g = RM.get(p, '@graphic');
  return { n: RM.text(RM.get(g, '@character_name')), tile: RM.num(RM.get(g, '@tile_id')), d: RM.num(RM.get(g, '@direction')), p: RM.num(RM.get(g, '@pattern')) };
};
const CH = new Map();
function charImg(n) { if (!n) return null; if (CH.has(n)) return CH.get(n); CH.set(n, null); image(`Graphics/Characters/${n}.png`).then(i => { CH.set(n, i); draw(); }); return null; }

// ================= disegno della mappa
const cv = $('#cv'), scr = $('#scr'), G = cv.getContext('2d');
function draw() { if (!raf) raf = requestAnimationFrame(() => { raf = 0; st.world ? drawWorld() : render(); }); }
function fit() {
  const d = devicePixelRatio || 1; for (const c of [cv, $('#world')]) { const w = Math.round($('#stage').clientWidth * d), h = Math.round($('#stage').clientHeight * d); if (c.width !== w || c.height !== h) { c.width = w; c.height = h; } }
  if (st.map) { const m = st.map, k = T * st.scale; $('#spacer').style.cssText = `width:${(m.w + MARGIN * 2) * k}px;height:${(m.h + MARGIN * 2) * k}px`; } draw();
}
const origin = () => { const k = T * st.scale; return [MARGIN * k - scr.scrollLeft, MARGIN * k - scr.scrollTop]; };
function layers(g, m, ts, ox, oy, k, L, W, H) { // disegna i livelli L di una mappa
  const x0 = Math.max(0, Math.floor(-ox / k)), y0 = Math.max(0, Math.floor(-oy / k)), x1 = Math.min(m.w, Math.ceil((W - ox) / k)), y1 = Math.min(m.h, Math.ceil((H - oy) / k));
  for (const l of L) for (let y = y0; y < y1; y++) { const Y = Math.round(oy + y * k), h = Math.round(oy + (y + 1) * k) - Y; for (let x = x0; x < x1; x++) { const v = m.at(x, y, l); if (v >= 48) { const X = Math.round(ox + x * k); tile(g, ts, v, X, Y, Math.round(ox + (x + 1) * k) - X, h); } } }
}
function render() {
  const d = devicePixelRatio || 1, m = st.map, W = cv.width, H = cv.height, css = getComputedStyle(document.documentElement);
  G.setTransform(1, 0, 0, 1, 0, 0); G.globalAlpha = 1; G.fillStyle = css.getPropertyValue('--stage'); G.fillRect(0, 0, W, H); if (!m) return;
  const ts = TSC.get(m.ts); if (!ts) { tileset(m.ts).then(draw); return; }
  const k = T * st.scale * d, [a, b] = origin(), ox = Math.round(a * d), oy = Math.round(b * d); G.imageSmoothingEnabled = k < T;
  if (st.near && P.pos.has(m.id)) { const [px, py] = P.pos.get(m.id); for (const [id, [x, y]] of P.pos) { if (id === m.id) continue; const n = P.maps.get(id), X = ox + (x - px) * k, Y = oy + (y - py) * k;
    if (X > W || Y > H || X + n.w * k < 0 || Y + n.h * k < 0 || x - px > m.w + MARGIN || y - py > m.h + MARGIN || x + n.w < px - MARGIN || y + n.h < py - MARGIN) continue; const t = TSC.get(n.ts); if (!t) { tileset(n.ts).then(draw); continue; } layers(G, n, t, X, Y, k, [0, 1, 2], W, H); }
    G.globalAlpha = .5; G.fillStyle = css.getPropertyValue('--stage'); G.fillRect(0, 0, W, H); G.globalAlpha = 1; }
  const w = m.w * k, h = m.h * k; G.fillStyle = '#e4e4ea'; G.fillRect(ox, oy, w, h); G.fillStyle = '#d3d3dc'; for (let y = 0; y < m.h; y++) for (let x = y % 2; x < m.w; x += 2) G.fillRect(ox + x * k, oy + y * k, k, k);
  const L = st.layer, ev = L === 3;
  if (ev || !st.dim) layers(G, m, ts, ox, oy, k, [0, 1, 2].filter(l => ev || !st.below || l <= L), W, H);
  else { if (L) { layers(G, m, ts, ox, oy, k, [0, 1, 2].slice(0, L), W, H); G.fillStyle = '#0006'; G.fillRect(ox, oy, w, h); } layers(G, m, ts, ox, oy, k, [L], W, H); if (!st.below) { G.globalAlpha = .4; layers(G, m, ts, ox, oy, k, [1, 2].filter(l => l > L), W, H); G.globalAlpha = 1; } }
  if (st.pass) { G.fillStyle = '#e0202066'; for (let y = 0; y < m.h; y++) for (let x = 0; x < m.w; x++) if (blocked(m, ts.t, x, y)) G.fillRect(ox + x * k, oy + y * k, k, k); }
  if (st.grid || ev) { G.strokeStyle = '#0004'; G.lineWidth = 1; G.beginPath(); for (let x = 0; x <= m.w; x++) { const X = Math.round(ox + x * k) + .5; G.moveTo(X, oy); G.lineTo(X, oy + h); } for (let y = 0; y <= m.h; y++) { const Y = Math.round(oy + y * k) + .5; G.moveTo(ox, Y); G.lineTo(ox + w, Y); } G.stroke(); }
  for (const e of m.events) { const x = ox + e.x * k, y = oy + e.y * k, i = evImg(e); G.globalAlpha = ev ? 1 : .45;
    if (ev) { G.fillStyle = '#ffffff55'; G.fillRect(x + k * .1, y + k * .1, k * .8, k * .8); G.strokeStyle = '#fff'; G.lineWidth = Math.max(1, d * st.scale * 1.5); G.strokeRect(x + k * .1, y + k * .1, k * .8, k * .8); }
    if (i && i.tile >= 384) tile(G, ts, i.tile, x, y, k, k); else if (i && i.n) { const c = charImg(i.n); if (c) { const cw = c.width / 4, chh = c.height / 4, s = k / T; G.drawImage(c, i.p * cw, Math.max(0, i.d / 2 - 1) * chh, cw, chh, x + (k - cw * s) / 2, y + k - chh * s, cw * s, chh * s); } }
    G.globalAlpha = 1; }
  const box = (x, y, bw, bh, dash) => { G.setLineDash([]); G.lineWidth = 3 * d; G.strokeStyle = '#000'; G.strokeRect(ox + x * k, oy + y * k, bw * k, bh * k); G.lineWidth = 1.5 * d; G.strokeStyle = '#fff'; if (dash) G.setLineDash([6 * d, 4 * d]); G.strokeRect(ox + x * k, oy + y * k, bw * k, bh * k); G.setLineDash([]); };
  G.lineWidth = 2 * d; G.strokeStyle = css.getPropertyValue('--acc'); G.strokeRect(ox - d, oy - d, w + 2 * d, h + 2 * d);
  if (ev) { if (st.evSel) box(st.evSel[0], st.evSel[1], 1, 1); return; }
  if (st.sel && !st.stamp) box(...st.sel, true);
  const q = st.hover; if (!q || !m.inside(q[0], q[1])) return;
  if (st.stamp && st.clip) { G.globalAlpha = .75; const c = st.clip; for (const l of c.layers) for (let y = 0; y < c.h; y++) for (let x = 0; x < c.w; x++) tile(G, ts, l.a[x + y * c.w], ox + (q[0] + x) * k, oy + (q[1] + y) * k, k, k); G.globalAlpha = 1; box(q[0], q[1], c.w, c.h, true); }
  else if (st.tool === 'pencil') box(q[0], q[1], st.brush.w, st.brush.h); else if (!drag) box(q[0], q[1], 1, 1);
}
function blocked(m, t, x, y) { // come nel gioco: dal livello più alto al più basso
  for (let l = 2; l >= 0; l--) { const v = m.at(x, y, l); if (t.terr[v] === 13) continue; if ((t.pass[v] & 15) === 15) return true; if (t.prio[v] === 0) return false; } return false;
}

// ================= tavolozza dei tileset
const pal = $('#pal');
$('#tssel').onchange = e => { e.target.blur(); setMapTileset(+e.target.value); }; $('#tsprop').onclick = () => tilesetDialog(st.map && st.map.ts);
async function drawPalette() {
  const ts = await tileset(st.map.ts); if (!ts || ts.t.id !== st.map.ts) return;
  pal.width = 256; pal.height = Math.min(65000, T + ts.h); pal.style.height = pal.height + 'px'; const g = pal.getContext('2d');
  ts.auto.forEach((a, i) => a && g.drawImage(a, 0, a ? 0 : 0, T, T, (i + 1) * T, 0, T, T)); ts.slices.forEach((s, i) => g.drawImage(s, 0, T + i * 2048));
  if (ts.miss) toast(`Non trovo l'immagine del tileset "${ts.t.file}"`); palSel();
}
function palSel() { const [x, y, w, h] = st.palRect; $('#palsel').style.cssText = `left:${x * T}px;top:${y * T}px;width:${w * T}px;height:${h * T}px`; $('#palsel').hidden = w === 0; }
function pickPal(a, b) {
  const x = Math.min(a[0], b[0]), y = Math.min(a[1], b[1]), w = Math.abs(a[0] - b[0]) + 1, h = Math.abs(a[1] - b[1]) + 1, c = [];
  for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) c.push(y + j === 0 ? (x + i) * 48 : 384 + (y + j - 1) * 8 + x + i);
  st.palRect = [x, y, w, h]; st.brush = { w, h, c }; st.stamp = false; if (st.tool === 'select') setTool('pencil'); if (st.layer === 3) setLayer(0); palSel(); draw();
}
function showInPal(v) { const y = v < 384 ? 0 : (v - 384 >> 3) + 1, x = v < 384 ? v / 48 | 0 : v - 384 & 7; st.palRect = [x, y, 1, 1]; const b = $('#palbox'); if (y * T < b.scrollTop || (y + 1) * T > b.scrollTop + b.clientHeight) b.scrollTop = y * T - b.clientHeight / 2; }
{ let a = null; const at = e => { const r = pal.getBoundingClientRect(); return [Math.max(0, Math.min(7, Math.floor((e.clientX - r.left) / T))), Math.max(0, Math.min(pal.height / T - 1 | 0, Math.floor((e.clientY - r.top) / T)))]; };
  pal.onpointerdown = e => { if (!st.map) return; a = at(e); pal.setPointerCapture(e.pointerId); pickPal(a, a); }; pal.onpointermove = e => { if (a) pickPal(a, at(e)); }; pal.onpointerup = pal.onpointercancel = () => a = null; }
$('#split').onpointerdown = e => { const s = e.currentTarget; s.setPointerCapture(e.pointerId); s.onpointermove = v => { const r = $('#left').getBoundingClientRect(), t = $('#palbox').getBoundingClientRect().top; $('#left').style.setProperty('--split', Math.max(80, Math.min(r.bottom - t - 60, v.clientY - t)) + 'px'); }; s.onpointerup = () => s.onpointermove = null; };

// ================= modifiche e annulla
function commit(before) { const m = st.map; if (before.w === m.w && before.h === m.h && before.a.every((v, i) => v === m.a[i]) && JSON.stringify(before.ev.map(e => [e.id, e.x, e.y])) === JSON.stringify(m.events.map(e => [e.id, e.x, e.y])) && before.ts === m.ts) return; st.treeUndo = null; m.undo.push(before); if (m.undo.length > 200) m.undo.shift(); m.redo = []; touched(); }
function touched() { P.dirty.add('map:' + st.map.id); THUMB.delete(st.map.id); ui(); draw(); }
function undo(back) {
  if (back && typeof st.treeUndo === 'function') { const f = st.treeUndo; st.treeUndo = null; return f(); }
  if (back && st.treeUndo) { P.setTree(st.treeUndo); st.treeUndo = null; ui(); return toast('Elenco delle mappe rimesso com\'era'); }
  if (st.world) return worldUndo(back); const m = st.map; if (!m || drag) return; const a = back ? m.undo : m.redo, b = back ? m.redo : m.undo, s = a.pop(); if (!s) return;
  b.push(m.snap()); const ts = m.ts; m.restore(s); st.sel = null; touched(); if (ts !== m.ts) { st.palTs = m.ts; drawPalette(); } fit();
}
const mod = (a, n) => ((a % n) + n) % n;
function paint(cells, start, raw) { // riempie le caselle ripetendo il disegno scelto a partire da start
  const m = st.map, b = st.brush, l = st.layer, done = [];
  for (const [x, y] of cells) { if (!m.inside(x, y)) continue; const v = b.c[mod(x - start[0], b.w) + b.w * mod(y - start[1], b.h)]; m.put(x, y, l, raw ? v : autoBase(v)); done.push([x, y]); }
  if (!raw) m.fixAuto(done, l);
}
const line = (a, b) => { const r = [], n = Math.max(Math.abs(a[0] - b[0]), Math.abs(a[1] - b[1])); for (let i = 0; i <= n; i++) r.push([Math.round(a[0] + (b[0] - a[0]) * (n ? i / n : 0)), Math.round(a[1] + (b[1] - a[1]) * (n ? i / n : 0))]); return r; };
const rectOf = (a, b) => { const x = Math.min(a[0], b[0]), y = Math.min(a[1], b[1]); return [x, y, Math.abs(a[0] - b[0]) + 1, Math.abs(a[1] - b[1]) + 1]; };
const cellsOf = ([x, y, w, h], ell) => { const r = []; for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) { if (ell) { const u = (i + .5) / w * 2 - 1, v = (j + .5) / h * 2 - 1; if (u * u + v * v > 1) continue; } r.push([x + i, y + j]); } return r; };
function flood(s) { const m = st.map, l = st.layer, b = autoBase(m.at(...s, l)), seen = new Uint8Array(m.w * m.h), r = [], q = [s]; seen[s[0] + s[1] * m.w] = 1; while (q.length) { const c = q.pop(); r.push(c); for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const x = c[0] + dx, y = c[1] + dy; if (m.inside(x, y) && !seen[x + y * m.w] && autoBase(m.at(x, y, l)) === b) { seen[x + y * m.w] = 1; q.push([x, y]); } } } return r; }

let drag = null;
const cell = e => { const r = scr.getBoundingClientRect(), [ox, oy] = origin(), k = T * st.scale; return [Math.floor((e.clientX - r.left - ox) / k), Math.floor((e.clientY - r.top - oy) / k)]; };
const clampC = c => [Math.max(0, Math.min(st.map.w - 1, c[0])), Math.max(0, Math.min(st.map.h - 1, c[1]))];
let space = false;
scr.onpointerdown = e => {
  const m = st.map; if (!m || e.offsetX > scr.clientWidth + scr.scrollLeft && e.target === scr) return;
  const r = scr.getBoundingClientRect(); if (e.clientX - r.left > scr.clientWidth || e.clientY - r.top > scr.clientHeight) return; // barre di scorrimento
  scr.focus({ preventScroll: true }); const c = cell(e); closeMenu();
  if (e.button === 1 || space) { drag = { k: 'pan', x: e.clientX, y: e.clientY, l: scr.scrollLeft, t: scr.scrollTop }; scr.setPointerCapture(e.pointerId); e.preventDefault(); return; }
  const right = e.button === 2 || (mac && e.ctrlKey); if (e.button && !right) return;
  if (!m.inside(...c)) { if (st.near && !right) { const id = neighbourAt(c); if (id) openMap(id); } return; }
  scr.setPointerCapture(e.pointerId);
  if (st.layer === 3) { st.evSel = c; const ev = m.eventAt(...c); if (ev && !right) drag = { k: 'ev', ev, before: m.snap() }; ui(); draw(); return; }
  if (right) { if (st.stamp) { st.stamp = false; draw(); return; } drag = { k: 'pick', a: c }; pickMap(c, c); return; }
  if (st.stamp) { stampAt(c); return; }
  const before = m.snap(), t = st.tool;
  if (t === 'select') { drag = { k: 'sel', a: c }; st.sel = [...c, 1, 1]; ui(); draw(); return; }
  if (t === 'fill') { paint(flood(c), c, e.shiftKey); commit(before); return; }
  drag = { k: t, a: c, last: c, before }; stroke(c, e.shiftKey);
};
function stroke(c, raw) {
  const m = st.map, b = st.brush;
  if (drag.k === 'pencil') { for (const p of line(drag.last, c)) paint(cellsOf([...p, b.w, b.h]), b.w * b.h > 1 ? drag.a : p, raw); drag.last = c; }
  else { m.a = drag.before.a.slice(); paint(cellsOf(rectOf(drag.a, c), drag.k === 'ellipse'), drag.a, raw); drag.size = rectOf(drag.a, c); }
  draw();
}
scr.onpointermove = e => {
  if (!st.map) return; if (drag && drag.k === 'pan') { scr.scrollLeft = drag.l + drag.x - e.clientX; scr.scrollTop = drag.t + drag.y - e.clientY; return; }
  const c = cell(e); const same = st.hover && st.hover[0] === c[0] && st.hover[1] === c[1]; if (same) return; st.hover = c;
  if (drag) { const q = clampC(c); if (drag.k === 'ev') { if (!st.map.eventAt(...q)) { drag.ev.x = q[0]; drag.ev.y = q[1]; st.evSel = q; } } else if (drag.k === 'pick') pickMap(drag.a, q); else if (drag.k === 'sel') st.sel = rectOf(drag.a, q); else stroke(drag.k === 'pencil' ? c : q, e.shiftKey); }
  status(); draw();
};
scr.onpointerup = scr.onpointercancel = () => { const d = drag; drag = null; if (d && d.before) commit(d.before); ui(); draw(); };
scr.onpointerleave = () => { if (!drag) { st.hover = null; status(); draw(); } };
scr.oncontextmenu = e => e.preventDefault(); scr.onscroll = draw;
scr.ondblclick = e => { if (st.map && st.layer === 3) { const ev = st.map.eventAt(...cell(e)); if (ev) eventInfo(ev); } };
$('#stage').addEventListener('wheel', e => { if (st.world) return worldWheel(e); if (e.ctrlKey || e.metaKey) { e.preventDefault(); zoom(st.scale * Math.exp(-e.deltaY * .01), e); } }, { passive: false });
function neighbourAt([x, y]) { if (!P.pos.has(st.map.id)) return 0; const [px, py] = P.pos.get(st.map.id); for (const [id, [a, b]] of P.pos) { const m = P.maps.get(id); if (x + px >= a && y + py >= b && x + px < a + m.w && y + py < b + m.h) return id; } return 0; }
function pickMap(a, b) { // tasto destro: prende dalla mappa
  const [x, y, w, h] = rectOf(a, b), c = []; for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) c.push(st.map.at(x + i, y + j, st.layer));
  st.brush = { w, h, c }; if (c.length === 1) showInPal(c[0]); else st.palRect = [0, 0, 0, 0]; if (st.tool === 'select') setTool('pencil'); palSel(); st.hover = [x, y]; draw();
}
function zoom(s, e) {
  if (!st.map) return; s = Math.max(.125, Math.min(4, s)); const r = scr.getBoundingClientRect(), mx = e ? e.clientX - r.left : r.width / 2, my = e ? e.clientY - r.top : r.height / 2, q = s / st.scale, L = (scr.scrollLeft + mx) * q - mx, U = (scr.scrollTop + my) * q - my;
  st.scale = s; fit(); scr.scrollLeft = L; scr.scrollTop = U; ui();
}

// ================= copia e incolla
function copy(cut) {
  const m = st.map; if (!m || st.world) return;
  if (st.layer === 3) { const e = st.evSel && m.eventAt(...st.evSel); if (!e) return; st.evClip = RM.clone(e.node); if (cut) del(); ui(); return; }
  if (!st.sel) return toast('Prima seleziona una zona con lo strumento Selezione'); const [x, y, w, h] = st.sel, L = st.allSel ? [0, 1, 2] : [st.layer];
  st.clip = { w, h, all: st.allSel, layers: L.map(l => { const a = []; for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) a.push(m.at(x + i, y + j, l)); return { l, a }; }) }; if (cut) del(); ui();
}
function paste() {
  const m = st.map; if (!m || st.world) return;
  if (st.layer === 3) { if (!st.evClip || !st.evSel) return; if (m.eventAt(...st.evSel)) return toast('In questa casella c\'è già un evento'); const b = m.snap(), id = Math.max(0, ...m.events.map(e => e.id)) + 1; m.events.push({ id, node: RM.clone(st.evClip), x: st.evSel[0], y: st.evSel[1] }); commit(b); return; }
  if (st.clip) { st.stamp = true; draw(); toast('Clicca dove incollare. Esc per finire.'); }
}
function stampAt([X, Y]) { const m = st.map, b = m.snap(), c = st.clip; for (const { l, a } of c.layers) for (let y = 0; y < c.h; y++) for (let x = 0; x < c.w; x++) if (m.inside(X + x, Y + y)) m.put(X + x, Y + y, c.all ? l : st.layer, a[x + y * c.w]); commit(b); }
function del() {
  const m = st.map; if (!m || st.world) return; const b = m.snap();
  if (st.layer === 3) { if (st.evSel) m.events = m.events.filter(e => e.x !== st.evSel[0] || e.y !== st.evSel[1]); }
  else if (st.sel) for (const l of st.allSel ? [0, 1, 2] : [st.layer]) { const c = cellsOf(st.sel); c.forEach(p => m.put(...p, l, 0)); m.fixAuto(c, l); }
  commit(b);
}

// ================= barra, menu, elenco
const ic = { save: 'M5 4h11l3 3v13H5zM8 4v5h7V4M8 20v-6h8v6', cut: 'M8 8l11 9M8 16l11-9M6 9a2.500 2.500 0 1 0 0-5 2.500 2.500 0 0 0 0 5zM6 20a2.500 2.500 0 1 0 0-5 2.500 2.500 0 0 0 0 5z', copy: 'M9 9h10v11H9zM15 9V4H5v11h4', paste: 'M7 5H5v15h14V5h-2M8 3h8v4H8zM9 12h6M9 16h6', del: 'M5 7h14M9 7V4h6v3M7 7l1 13h8l1-13', undo: 'M9 5L4 10l5 5M4 10h10a5 5 0 0 1 0 10h-3', redo: 'M15 5l5 5-5 5M20 10H10a5 5 0 0 0 0 10h3', pencil: 'M4 20l1-5L16 4l4 4L9 19z', rect: 'M4 6h16v12H4z', ellipse: 'M12 6c5 0 8 2.700 8 6s-3 6-8 6-8-2.700-8-6 3-6 8-6z', fill: 'M11 3l8 8-8 8-8-8 8-8zM3 11h16M20 15c1 2 1.500 3 1.500 4a1.500 1.500 0 0 1-3 0c0-1 .5-2 1.500-4z', select: 'M4 4h3M10 4h4M17 4h3v3M20 10v4M20 17v3h-3M14 20h-4M7 20H4v-3M4 14v-4M4 7V4', l1: 'M12 13l9 4-9 4-9-4z|M12 8l9 4-9 4-9-4z M12 3l9 4-9 4-9-4z', world: 'M3 5l6-2 6 2 6-2v16l-6 2-6-2-6 2zM9 3v16M15 5v16' };
const svg = (p, x = '') => `<svg viewBox="0 0 24 24"><path d="${p}"/>${x}</svg>`;
const lay = n => svg([0, 1, 2].map(i => i === n ? '' : `M12 ${13 - i * 5}l9 4-9 4-9-4z`).join(''), `<path d="M12 ${13 - n * 5}l9 4-9 4-9-4z" fill="currentColor"/>`);
const TOOLS = [['pencil', 'Matita (Pencil)', 'B'], ['rect', 'Rettangolo (Rectangle)', 'R'], ['ellipse', 'Ellisse (Ellipse)', 'E'], ['fill', 'Riempimento (Flood Fill)', 'G'], ['select', 'Selezione (Select)', 'S']];
const BAR = [['save', svg(ic.save), `Salva (${CMD}S)`, save], 0, ['cut', svg(ic.cut), `Taglia (${CMD}X)`, () => copy(true)], ['copy', svg(ic.copy), `Copia (${CMD}C)`, () => copy()], ['paste', svg(ic.paste), `Incolla (${CMD}V)`, paste], ['del', svg(ic.del), 'Cancella (Canc)', del], 0, ['undo', svg(ic.undo), `Annulla (${CMD}Z)`, () => undo(true)], ['redo', svg(ic.redo), `Ripeti (${mac ? '⇧⌘' : 'Ctrl+Shift+'}Z)`, () => undo(false)], 0,
  ...[0, 1, 2].map(i => ['L' + i, lay(i), `Livello ${i + 1} (F${5 + i} o ${i + 1})`, () => setLayer(i)]), ['L3', svg('M4 4h16v16H4z M9 9h6v6H9z'), 'Eventi (F8 o 4)', () => setLayer(3)], 0, ...TOOLS.map(([t, n, k]) => [t, svg(ic[t]), `${n} (${k})`, () => setTool(t)]), 0,
  ['z1', '1/1', 'Grandezza 1/1', () => zoom(1)], ['z2', '1/2', 'Grandezza 1/2', () => zoom(.5)], ['z4', '1/4', 'Grandezza 1/4', () => zoom(.25)], 0, ['tset', svg('M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4zM13 13h7v7h-7z') + 'Tileset', 'Tileset: immagine, passaggi, priorità, terreni (F9)', () => tilesetDialog(st.map && st.map.ts)], ['world', svg(ic.world) + 'Piano di Muggia', 'Tutte le mappe collegate, insieme (F4)', () => setWorld(!st.world)]];
function buildBar() { $('#bar').innerHTML = BAR.map(b => b ? `<button data-k="${b[0]}" title="${b[2]}" aria-label="${b[2]}" class="${b[0] === 'world' || b[0] === 'tset' ? 'wide' : ''}">${b[1]}</button>` : '<i></i>').join(''); $('#bar').onclick = e => { const b = e.target.closest('button'); if (b) BAR.find(x => x && x[0] === b.dataset.k)[3](); }; }
const toggle = k => () => { st[k] = !st[k]; ui(); draw(); };
const MENUS = {
  File: () => [['Salva', save, CMD + 'S', !P.dirty.size], ['Ricarica tutto dal disco', reload], 0, ['Cambia cartella del gioco…', async () => { if (await sure()) { await idb('del'); location.reload(); } }]],
  Modifica: () => [['Annulla', () => undo(true), CMD + 'Z'], ['Ripeti', () => undo(false), '⇧' + CMD + 'Z'], 0, ['Taglia', () => copy(true), CMD + 'X'], ['Copia', () => copy(), CMD + 'C'], ['Incolla', paste, CMD + 'V'], ['Cancella', del, 'Canc'], ['Seleziona tutto', selAll, CMD + 'A'], 0, ['Selezione su tutti e 3 i livelli', toggle('allSel'), '', 0, st.allSel]],
  Vista: () => [['Livello attuale e sotto', () => { st.below = true; draw(); }, '', 0, st.below], ['Tutti i livelli', () => { st.below = false; draw(); }, '', 0, !st.below], 0, ['Oscura gli altri livelli', toggle('dim'), '', 0, st.dim], ['Griglia', toggle('grid'), 'H', 0, st.grid], ['Mappe vicine', toggle('near'), 'N', 0, st.near], ['Dove non si passa', toggle('pass'), 'P', 0, st.pass], 0, ['Piano di Muggia', () => setWorld(!st.world), 'F4', 0, st.world]],
  Livello: () => ['Livello 1', 'Livello 2', 'Livello 3', 'Eventi'].map((n, i) => [n, () => setLayer(i), 'F' + (5 + i), 0, st.layer === i]),
  Disegno: () => TOOLS.map(([t, n, k]) => [n, () => setTool(t), k, 0, st.tool === t]),
  Scala: () => [[1, '1/1'], [.5, '1/2'], [.25, '1/4'], [2, '2/1']].map(([s, n]) => [n, () => zoom(s), '', 0, st.scale === s]),
  Mappa: () => mapMenu(st.map && st.map.id),
  Strumenti: () => [['Tileset (Database)…', () => tilesetDialog(st.map && st.map.ts), 'F9']],
  Aiuto: () => [['Comandi rapidi', help]] };
const mapMenu = id => [['Proprietà mappa…', () => mapDialog(id), 'Spazio sull\'elenco', !id], ['Nuova mappa…', () => mapDialog(0, { parent: id || 0 })], ['Duplica mappa', () => duplicate(id), '', !id], ['Sposta il contenuto…', () => shiftDialog(id), '', !id], ['Elimina mappa…', () => deleteDialog(id), '', !id], 0, ['Trova sul piano di Muggia', () => { setWorld(true); worldFocus(id); }, '', !id || !P.pos.has(id)]];
function popup(items, x, y) {
  closeMenu(); const d = document.createElement('div'); d.className = 'menu'; d.innerHTML = items.map((i, n) => i ? `<button data-n="${n}" ${i[3] ? 'disabled' : ''}><span class="ck">${i[4] ? '✓' : ''}</span>${esc(i[0])}<kbd>${esc(i[2] || '')}</kbd></button>` : '<hr>').join('');
  document.body.append(d); d.style.left = Math.min(x, innerWidth - d.offsetWidth - 6) + 'px'; d.style.top = Math.min(y, innerHeight - d.offsetHeight - 6) + 'px'; d.onclick = e => { const b = e.target.closest('button'); if (b && !b.disabled) { closeMenu(); items[b.dataset.n][1](); } };
}
function closeMenu() { document.querySelectorAll('.menu').forEach(x => x.remove()); document.querySelectorAll('#menu .open').forEach(x => x.classList.remove('open')); }
function buildMenu() {
  for (const n of Object.keys(MENUS)) { const b = document.createElement('button'); b.textContent = n; const open = () => { const r = b.getBoundingClientRect(); popup(MENUS[n](), r.left, r.bottom + 2); b.classList.add('open'); };
    b.onpointerdown = e => { e.stopPropagation(); const was = b.classList.contains('open'); closeMenu(); if (!was && P) open(); }; b.onpointerenter = () => { if ($('#menu .open') && !b.classList.contains('open')) open(); }; b.onkeydown = e => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); if (P) { open(); $('.menu button').focus(); } } }; $('#menu').insertBefore(b, $('#title')); }
  addEventListener('pointerdown', e => { if (!e.target.closest('.menu')) closeMenu(); });
}
function tree() {
  const rows = [], walk = (id, d) => { const kids = P.children(id); if (id) rows.push(`<div class="node${st.map && st.map.id === id ? ' sel' : ''}" data-id="${id}" style="padding-left:${6 + d * 14}px" title="Mappa ${id}"><span class="tw">${kids.length ? (st.tree.has(id) ? '▶' : '▼') : ''}</span><svg viewBox="0 0 16 16"><path d="M2 4l4-1.500 4 1.500 4-1.500v10L10 14l-4-1.500L2 14z"/></svg>${esc(P.name(id))}${P.dirty.has('map:' + id) ? '<span class="d"></span>' : ''}</div>`); if (!st.tree.has(id)) kids.forEach(k => walk(k, id ? d + 1 : 0)); };
  walk(0, 0); $('#tree').innerHTML = rows.join('');
}
// trascinare le mappe nell'elenco: tra due mappe le riordina, sopra una mappa le raggruppa
let td = null, tdClick = 0;
const dropMark = () => { document.querySelectorAll('#tree .in,#tree .before,#tree .after').forEach(x => x.classList.remove('in', 'before', 'after')); };
$('#tree').onpointerdown = e => { const n = e.target.closest('.node'); if (!n || e.button || e.ctrlKey || e.target.closest('.tw')) return; td = { id: +n.dataset.id, x: e.clientX, y: e.clientY, pid: e.pointerId }; };
function dropAt(x, y) {
  const box = $('#tree'), r = box.getBoundingClientRect(); if (x < r.left || x > r.right || y < r.top || y > r.bottom) return null;
  const n = [...box.querySelectorAll('.node')].find(k => { const q = k.getBoundingClientRect(); return y >= q.top && y < q.bottom; }); if (!n) return { to: 0, where: 'after', n: null };
  const q = n.getBoundingClientRect(), f = (y - q.top) / q.height, to = +n.dataset.id; if (P.within(to, td.id)) return null;
  if (f < .28) return { to, where: 'before', n }; if (f <= .72) return { to, where: 'in', n };
  const k = P.children(to).filter(c => c !== td.id); return k.length && !st.tree.has(to) ? { to: k[0], where: 'before', n, mark: 'after' } : { to, where: 'after', n };
}
function treeDrag() {
  if (!td || !td.on) return; const box = $('#tree'), r = box.getBoundingClientRect(); if (td.my < r.top + 24) box.scrollTop -= 8; else if (td.my > r.bottom - 24) box.scrollTop += 8;
  const d = td.drop = dropAt(td.mx, td.my); dropMark(); if (d && d.n) d.n.classList.add(d.mark || d.where);
  if (d && d.where === 'in' && st.tree.has(d.to)) { if (td.over !== d.to) { td.over = d.to; td.t0 = performance.now(); } else if (performance.now() - td.t0 > 700) { st.tree.delete(d.to); tree(); } } else td.over = 0;
  td.g.textContent = P.name(td.id) + (d ? d.where === 'in' ? `  →  dentro a ${P.name(d.to)}` : '' : ''); td.g.style.left = td.mx + 14 + 'px'; td.g.style.top = td.my + 12 + 'px'; td.raf = requestAnimationFrame(treeDrag);
}
addEventListener('pointermove', e => { if (!td) return; td.mx = e.clientX; td.my = e.clientY; if (!td.on && Math.hypot(e.clientX - td.x, e.clientY - td.y) > 5) { td.on = true; td.g = document.createElement('div'); td.g.className = 'ghost'; document.body.append(td.g); $('#tree').setPointerCapture(td.pid); $('#tree').classList.add('drag'); treeDrag(); } });
function treeEnd(ok) {
  const d = td; td = null; if (!d || !d.on) return; cancelAnimationFrame(d.raf); d.g.remove(); dropMark(); $('#tree').classList.remove('drag'); tdClick = performance.now(); if (!ok || !d.drop) return;
  const was = P.treeState(); if (!P.moveInTree(d.id, d.drop.to, d.drop.where) || JSON.stringify(was) === JSON.stringify(P.treeState())) return; st.treeUndo = was; if (d.drop.where === 'in') st.tree.delete(d.drop.to); ui(); toast(d.drop.where === 'in' ? `${P.name(d.id)} adesso sta dentro a ${P.name(d.drop.to)}` : `${P.name(d.id)} spostata nell'elenco`);
}
addEventListener('pointerup', () => { if (td && td.on) td.drop = dropAt(td.mx, td.my); treeEnd(true); }); addEventListener('pointercancel', () => treeEnd(false));
$('#tree').onclick = e => { if (performance.now() - tdClick < 300) return; const n = e.target.closest('.node'); if (!n) return; const id = +n.dataset.id; if (e.target.closest('.tw') && P.children(id).length) { st.tree.has(id) ? st.tree.delete(id) : st.tree.add(id); tree(); } else if (st.world && P.pos.has(id)) worldFocus(id); else { setWorld(false); openMap(id); } };
$('#tree').ondblclick = e => { const n = e.target.closest('.node'); if (n) { setWorld(false); openMap(+n.dataset.id); } };
$('#tree').oncontextmenu = e => { e.preventDefault(); const n = e.target.closest('.node'); popup(n ? mapMenu(+n.dataset.id) : [['Nuova mappa…', () => mapDialog(0, {})]], e.clientX, e.clientY); };
function setLayer(l) { st.layer = l; st.stamp = false; if (st.world) setWorld(false); ui(); draw(); }
function setTool(t) { st.tool = t; st.stamp = false; if (st.world) setWorld(false); if (st.layer === 3) st.layer = 0; if (t !== 'select') st.sel = null; ui(); draw(); }
function selAll() { if (!st.map) return; setTool('select'); st.sel = [0, 0, st.map.w, st.map.h]; draw(); }
function ui() {
  if (!P) return; const on = { ['L' + st.layer]: !st.world, [st.layer === 3 ? '' : st.tool]: !st.world, z1: st.scale === 1, z2: st.scale === .5, z4: st.scale === .25, world: st.world };
  const m = st.map, U = st.world ? W : m; const off = { save: !P.dirty.size, undo: !st.treeUndo && (!U || !U.undo.length), redo: !U || !U.redo.length };
  document.querySelectorAll('#bar button').forEach(b => { b.classList.toggle('on', !!on[b.dataset.k]); b.disabled = !!off[b.dataset.k]; });
  $('#title').textContent = P.dirty.size ? 'Modifiche da salvare' : 'Tutto salvato'; tsHead(); document.title = (P.dirty.size ? '• ' : '') + (m ? P.name(m.id) + ' · ' : '') + 'Muia Editor'; tree(); status();
}
function status() {
  const m = st.map, q = st.hover; if (!m) return; const s = [`<b>${esc(P.name(m.id))}</b>`, `Mappa ${String(m.id).padStart(3, '0')}, ${m.w}×${m.h} caselle`, `Tileset: ${esc((P.tilesets[m.ts] || {}).name)}`, `${Math.round(st.scale * 100)}%`];
  if (st.sel || drag && drag.size) { const z = drag && drag.size || st.sel; s.push(`Zona ${z[2]}×${z[3]}`); } if (q && m.inside(...q)) { s.push(`${String(q[0]).padStart(3, '0')},${String(q[1]).padStart(3, '0')}`); const e = m.eventAt(...q); if (e) s.push(`Evento ${e.id}: ${esc(RM.text(RM.get(e.node, '@name')))}`); }
  else if (q && !m.inside(...q)) { const id = neighbourAt(q); if (id && st.near) s.push(`Clicca per aprire ${esc(P.name(id))}`); }
  $('#status').innerHTML = s.map(x => `<span>${x}</span>`).join('');
}
async function openMap(id) {
  const m = P.maps.get(id); if (!m) return; if (st.map) st.map.view = [scr.scrollLeft, scr.scrollTop];
  st.map = m; st.sel = st.evSel = st.hover = null; st.stamp = false; fit(); const k = T * st.scale; [scr.scrollLeft, scr.scrollTop] = m.view || [(MARGIN - 1) * k, (MARGIN - 1) * k]; ui(); const n = $('.node.sel'); if (n) n.scrollIntoView({ block: 'nearest' });
  try { localStorage.muiaMap = id; } catch {} const t = await tileset(m.ts); if (st.map !== m) return; if (st.palTs !== m.ts) { st.palTs = m.ts; st.palRect = [0, 0, 1, 1]; st.brush = { w: 1, h: 1, c: [0] }; $('#palbox').scrollTop = 0; await drawPalette(); } draw();
}

// ================= finestre
function dialog(html, onOk, o = {}) {
  return new Promise(res => { const d = $('#dlg'); document.body.append($('#toast')); d.className = o.cls || ''; d.innerHTML = `<form method="dialog">${html}</form>`; let ok = false, busy = false; const no = () => { if (!o.cancel || o.cancel()) d.close(); }; d.oncancel = e => { if (e.target !== d) return; e.preventDefault(); no(); }; const nb = d.querySelector('[value=no]'); if (nb) nb.onclick = no; d.onclose = () => { document.body.append($('#toast')); res(ok); };
    d.querySelector('form').onsubmit = async e => { e.preventDefault(); if (busy) return; busy = true; const v = e.submitter ? e.submitter.value : 'ok'; const r = onOk ? await onOk(Object.fromEntries(new FormData(e.target)), v) : v; busy = false; if (r === false) return; ok = v || true; d.close(); }; d.showModal(); });
}
const acts = (ok = 'OK', no = 'Annulla') => `<div class="acts">${no ? `<button type="button" class="btn" value="no">${no}</button>` : ''}<button class="btn pri" value="ok">${ok}</button></div>`;
async function sure() { return !P || !P.dirty.size || await dialog(`<h2>Ci sono modifiche non salvate</h2><p class="note">Se vai avanti si perdono.</p>${acts('Vai avanti senza salvare', 'Torna indietro')}`); }
const audio = (o, k) => { const a = RM.get(o.node, k); return { name: RM.text(RM.get(a, '@name')), vol: RM.num(RM.get(a, '@volume')), pitch: RM.num(RM.get(a, '@pitch')) }; };
async function mapDialog(id, def = {}) {
  const m = P.maps.get(id), src = m || P.maps.get(def.like) || (st.map && P.isOutdoor(st.map.id) ? st.map : P.maps.get([...P.pos.keys()][0])) || st.map; if (!src) return;
  const bgm = audio(src, '@bgm'), bgs = audio(src, '@bgs'), auto = k => RM.get(src.node, k).t === 'true', meta = P.metaInfo(src.id) || { name: '', outdoor: false, area: false, bike: false }, op = (l, s) => l.map(([v, t]) => `<option value="${esc(v)}" ${v === s ? 'selected' : ''}>${esc(t)}</option>`).join('');
  const files = async d => ['', ...new Set((await P.disk.list('Audio/' + d)).map(n => n.replace(/\.\w+$/, '')).sort((a, b) => a.localeCompare(b)))].map(n => [n, n || '(nessuno)']); const [fm, fs] = [await files('BGM'), await files('BGS')];
  for (const [f, a] of [[fm, bgm], [fs, bgs]]) if (!f.some(x => x[0] === a.name)) f.push([a.name, a.name]);
  const parents = [[0, '(nessuna)'], ...[...P.maps.keys()].filter(k => k !== id).map(k => [k, P.name(k)])];
  await dialog(`<h2>${m ? 'Proprietà mappa ' + id : 'Nuova mappa'}</h2><div class="f">
   <label>Nome<input name="name" required value="${esc(m ? P.name(id) : def.name || '')}" autofocus></label><label>Tileset<select name="ts">${op(P.tilesets.filter(Boolean).map(t => [t.id, `${String(t.id).padStart(3, '0')}: ${t.name}`]), src.ts)}</select></label>
   <label>Larghezza (caselle)<input type="number" name="w" min="20" max="500" required value="${m ? m.w : def.w || 40}"></label><label>Altezza (caselle)<input type="number" name="h" min="15" max="500" required value="${m ? m.h : def.h || 30}"></label>
   ${m ? `<label>Se cambia la larghezza, aggiungi o togli<select name="sx"><option value="0">a destra (come RPG Maker)</option><option value="1">a sinistra</option></select></label><label>Se cambia l'altezza, aggiungi o togli<select name="sy"><option value="0">in basso (come RPG Maker)</option><option value="1">in alto</option></select></label>` : `<label class="w">Dentro a (nell'elenco delle mappe)<select name="parent">${op(parents, def.parent ?? P.parent(src.id))}</select></label>`}</div>
   <h3>Musica</h3><div class="f"><label class="c w"><input type="checkbox" name="abgm" ${auto('@autoplay_bgm') ? 'checked' : ''}>Cambia musica da sola (Auto-Change BGM)</label><label class="w">BGM<select name="bgm">${op(fm, bgm.name)}</select></label><label>Volume<input type="number" name="vol" min="0" max="100" value="${bgm.vol}"></label><label>Tono<input type="number" name="pit" min="50" max="150" value="${bgm.pitch}"></label>
   <label class="c w"><input type="checkbox" name="abgs" ${auto('@autoplay_bgs') ? 'checked' : ''}>Cambia sottofondo da solo (Auto-Change BGS)</label><label class="w">BGS<select name="bgs">${op(fs, bgs.name)}</select></label></div>
   ${P.meta ? `<h3>Nel gioco</h3><div class="f"><label class="w">Nome che vede il giocatore<input name="gname" value="${esc(m ? meta.name : def.name || '')}" placeholder="uguale al nome della mappa"></label><label class="c"><input type="checkbox" name="out" ${meta.outdoor ? 'checked' : ''}>All'aperto (giorno e notte)</label><label class="c"><input type="checkbox" name="area" ${meta.area ? 'checked' : ''}>Mostra il nome entrando</label><label class="c"><input type="checkbox" name="bike" ${meta.bike ? 'checked' : ''}>Si può usare la bici</label></div>` : ''}${acts(m ? 'OK' : 'Crea mappa')}`, async v => {
    const w = +v.w, h = +v.h, name = v.name.trim(); if (!name) return false; let map = m; if (m) st.treeUndo = null;
    const mt = P.meta ? { name: v.gname.trim() || name, outdoor: !!v.out, area: !!v.area, bike: !!v.bike, pos: meta.pos || [0, 0, 0] } : null;
    if (!m) { st.treeUndo = null; const o = { name, w, h, ts: +v.ts, parent: +v.parent, like: src.id, meta: mt, pos: def.pos }; if (def.pos) worldMark(); const nid = P.newMap(o); map = P.maps.get(nid); if (!def.pos && mt && mt.outdoor) P.layoutNew(nid); if (def.pos) ui(); else st.world = false, showWorld(); await openMap(nid); if (def.pos) { W.sel = nid; draw(); } }
    else {
      if (name !== P.name(id)) { const i = P.info(id); RM.set(i, '@name', RM.str(name, RM.get(i, '@name'))); P.dirty.add('infos'); if (P.conns.some(c => c[0] === id || c[3] === id)) P.dirty.add('conns'); }
      const dx = +v.sx ? w - m.w : 0, dy = +v.sy ? h - m.h : 0, n = dx || dy ? P.transfersTo(id) : 0;
      if (w !== m.w || h !== m.h || +v.ts !== m.ts) {
        if (n && !confirmResize) { confirmResize = true; toast(`Attenzione: ${n} passaggi portano in questa mappa e non si spostano da soli. Premi di nuovo OK per continuare.`, 7000); return false; } confirmResize = false;
        const b = m.snap(); if (w !== m.w || h !== m.h) { m.resize(w, h, dx, dy); P.resized(id, dx, dy); m.undo = []; m.redo = []; } else m.undo.push(b);
        RM.set(m.node, '@tileset_id', RM.int(+v.ts)); P.dirty.add('map:' + id); THUMB.delete(id); st.sel = null;
        const o = P.touching(id).filter(t => t.overlap); if (o.length) toast(`Adesso si sovrappone a ${o.map(t => P.name(t.id)).join(', ')}. Sistemala dal Piano di Muggia.`, 7000);
      }
      if (mt && P.metaOf(id)) { const c = P.metaInfo(id); if (c.name !== mt.name || c.outdoor !== mt.outdoor || c.area !== mt.area || c.bike !== mt.bike) P.setMeta(id, { ...mt, pos: c.pos }); } else if (mt && (v.gname || v.out || v.area || v.bike)) P.setMeta(id, mt);
    }
    const nd = map.node, before = RM.dump(nd), au = (k, n, vo, pi) => { const a = RM.get(nd, k); if (RM.text(RM.get(a, '@name')) !== n) RM.set(a, '@name', RM.str(n, RM.get(a, '@name'))); if (vo !== undefined) { RM.set(a, '@volume', RM.int(vo)); RM.set(a, '@pitch', RM.int(pi)); } };
    au('@bgm', v.bgm, +v.vol, +v.pit); au('@bgs', v.bgs); RM.set(nd, '@autoplay_bgm', RM.bool(!!v.abgm)); RM.set(nd, '@autoplay_bgs', RM.bool(!!v.abgs)); if (!sameBytes(before, RM.dump(nd))) P.dirty.add('map:' + map.id);
    if (st.map === map) { st.palTs = map.ts; await tileset(map.ts); await drawPalette(); } fit(); ui();
  }); confirmResize = false;
}
let confirmResize = false;
Project.prototype.layoutNew = function (id) { let x = 0, y = 0; for (const k of this.pos.keys()) { const r = this.rect(k); x = Math.max(x, r.x + r.w); } this.pos.set(id, [x + 12, y]); }; // non ancora collegata: a destra di tutto
async function duplicate(id) {
  st.treeUndo = null;
  const m = P.maps.get(id), nid = P.newMap({ name: P.name(id) + ' (copia)', w: m.w, h: m.h, ts: m.ts, parent: P.parent(id), like: id, meta: P.metaInfo(id) }), n = P.maps.get(nid); n.a = m.a.slice(); n.events = m.events.map(e => ({ ...e, node: RM.clone(e.node) })); if (P.isOutdoor(nid)) P.layoutNew(nid); setWorld(false); openMap(nid);
}
async function deleteDialog(id) {
  if (P.maps.size < 2) return toast('È l\'unica mappa del gioco: non si può eliminare.'); const { stop, warn } = await P.usesOf(id), name = P.name(id), kids = P.children(id), disk = P.orig.has(mapFile(id));
  if (stop.length) return dialog(`<h2>${esc(name)} non si può eliminare</h2><p class="note">Serve al gioco: ${esc(stop.join(' e '))}.</p>${acts('Chiudi', '')}`);
  if (kids.length) warn.push(`Le mappe che ha dentro (${kids.map(k => P.name(k)).join(', ')}) restano e salgono di un livello.`);
  if (!await dialog(`<h2>Eliminare ${esc(name)}?</h2><p class="note">Mappa ${String(id).padStart(3, '0')}, ${P.maps.get(id).w}×${P.maps.get(id).h} caselle, ${P.maps.get(id).events.length} eventi.</p>${warn.length ? `<ul class="warn">${warn.map(w => `<li>${esc(w)}</li>`).join('')}</ul>` : ''}<p class="note">${disk ? `Il file si cancella quando salvi. Prima ne resta una copia in "Copie_Editor". Fino al salvataggio puoi tornare indietro con ${CMD}Z.` : `Non è mai stata salvata, quindi non ne resta una copia. Fino al prossimo salvataggio puoi tornare indietro con ${CMD}Z.`}</p>${acts('Elimina mappa')}`)) return;
  const L = [...document.querySelectorAll('#tree .node')].map(n => +n.dataset.id), i = L.indexOf(id), next = L[i + 1] || L[i - 1] || [...P.maps.keys()].find(k => k !== id), open = st.map && st.map.id === id, back = P.deleteMap(id);
  if (disk) { P.extraIds = [...(P.extraIds || []), id]; try { localStorage.muiaUsati = Math.max(id, +localStorage.muiaUsati || 0); } catch {} } // il numero non si riusa
  if (W.sel === id) W.sel = 0; W.hover = 0; THUMB.delete(id); if (open) await openMap(next); if (st.world) worldBar();
  st.treeUndo = () => { back(); if (st.world) worldBar(); if (open) openMap(id); ui(); draw(); toast(`${name} è tornata al suo posto`); }; ui(); draw(); toast(`${name} eliminata. ${CMD}Z per rimetterla.`, 6000);
}
async function shiftDialog(id) {
  await openMap(id); await dialog(`<h2>Sposta il contenuto della mappa</h2><div class="f"><label>Direzione<select name="d"><option value="0,1">Giù</option><option value="-1,0">Sinistra</option><option value="1,0">Destra</option><option value="0,-1">Su</option></select></label><label>Caselle<input name="n" type="number" min="1" max="500" value="1"></label></div><p class="note">Quello che esce da un lato rientra dall'altro, come in RPG Maker.</p>${acts()}`, v => { const [x, y] = v.d.split(',').map(Number), b = st.map.snap(); st.map.shift(x * v.n, y * v.n); commit(b); });
}
const CMDN = { 102: 'Scelte', 103: 'Chiede un numero', 106: 'Aspetta', 111: 'Se…', 112: 'Ripeti', 115: 'Ferma l\'evento', 116: 'Cancella l\'evento', 117: 'Evento comune', 121: 'Interruttori', 122: 'Variabili', 123: 'Interruttore locale', 202: 'Sposta un evento', 208: 'Trasparenza giocatore', 209: 'Percorso', 210: 'Aspetta il percorso', 221: 'Schermo', 223: 'Colore schermo', 224: 'Lampo', 241: 'Musica', 249: 'Jingle', 250: 'Suono', 314: 'Cura tutti', 411: 'Altrimenti' };
function eventInfo(ev) {
  const tr = ['Tasto azione', 'Tocco del giocatore', 'Tocco dell\'evento', 'Automatico', 'In parallelo'], out = RM.get(ev.node, '@pages').a.map((p, i) => { const L = [];
    for (const c of RM.get(p, '@list').a) { const k = RM.num(RM.get(c, '@code')), q = RM.get(c, '@parameters').a.map(RM.js), ind = '   '.repeat(RM.num(RM.get(c, '@indent')) + 1); if ([0, 404, 412, 413, 509].includes(k)) continue;
      if (k === 101 || k === 401) L.push(ind + '"' + q[0] + '"'); else if (k === 201) L.push(ind + (q[0] === 0 ? `Porta in: ${P.name(q[1])}, casella ${q[2]},${q[3]}` : 'Porta in un\'altra mappa (variabili)')); else if (k === 355 || k === 655) L.push(ind + 'Script: ' + q[0]); else if (k === 108 || k === 408) L.push(ind + '# ' + q[0]); else if (k === 402) L.push(ind + 'Se sceglie "' + q[1] + '"'); else if (k === 102) L.push(ind + 'Scelte: ' + (q[0] || []).join(' / ')); else if (k === 111 && q[0] === 12) L.push(ind + 'Se: ' + q[1]); else L.push(ind + (CMDN[k] || 'Comando ' + k)); }
    return `Pagina ${i + 1}, si attiva con: ${tr[RM.num(RM.get(p, '@trigger'))]}\n${L.join('\n') || '   (vuota)'}`; });
  dialog(`<h2>Evento ${String(ev.id).padStart(3, '0')}: ${esc(RM.text(RM.get(ev.node, '@name')))}</h2><div id="evt">${esc(out.join('\n\n'))}</div><p class="note">Qui gli eventi si leggono, spostano, copiano e cancellano. I comandi si modificano ancora da RPG Maker.</p>${acts('Chiudi', '')}`);
}
function help() { dialog(`<h2>Comandi rapidi</h2><div id="evt">F5 F6 F7 F8, oppure 1 2 3 4: livelli ed eventi
B matita, R rettangolo, E ellisse, G riempi, S selezione
Tasto destro sulla mappa: prende le caselle da copiare (trascina per prenderne più di una)
Maiusc mentre disegni: non adatta i bordi degli autotile
Prima casella della tavolozza: gomma
Barra spaziatrice premuta: trascini la vista
Due dita: scorri. Pizzico o ${CMD}rotella: zoom
H griglia, N mappe vicine, P dove non si passa
Nell'elenco, trascina una mappa: tra due mappe la sposta, sopra una mappa la mette dentro (raggruppa)
Tasto destro su una mappa dell'elenco: proprietà, duplica, elimina
F4 Piano di Muggia
F9 Tileset: immagine, passaggi, priorità, terreni

Prima di ogni salvataggio i file vecchi vengono copiati in "Copie_Editor", dentro la cartella del gioco. Git non li carica.</div>${acts('Chiudi', '')}`); }
let toT; function toast(s, ms = 3500) { const t = $('#toast'); t.textContent = s; t.hidden = false; clearTimeout(toT); toT = setTimeout(() => t.hidden = true, ms); if ($('#dlg').open) $('#dlg').append(t); else document.body.append(t); }

// ================= salva
let saving = false;
async function save() {
  if (!P || saving || drag) return; saving = true;
  try {
    const bad = [...P.dirty].includes('conns') ? overlaps() : []; if (bad.length && !await dialog(`<h2>Ci sono mappe una sopra l'altra</h2><p class="note">${esc(bad.map(([a, b]) => `${P.name(a)} e ${P.name(b)}`).join('; '))}. Nel gioco si vedrebbero male. Le trovi in rosso sul Piano di Muggia.</p>${acts('Salva lo stesso', 'Torna indietro')}`)) return;
    const r = await P.save(ch => dialog(`<h2>Questi file sono cambiati sul disco</h2><p class="note">${esc(ch.join(', '))}. Forse hai fatto un pull da GitHub mentre l'editor era aperto. Se continui, vince la versione che hai qui. Quella sul disco resta in "Copie_Editor".</p>${acts('Usa la mia versione', 'Non salvare')}`));
    if (r && typeof st.treeUndo === 'function') st.treeUndo = null;
    if (r) toast(r.length ? `Salvato: ${r.length} file. Adesso puoi fare commit e push da GitHub Desktop.` : 'Non c\'era niente di nuovo da salvare'); ui();
  } catch (e) { console.error(e); dialog(`<h2>Non sono riuscito a salvare</h2><p class="note">${esc(e.message)}. Le modifiche sono ancora qui: controlla che la cartella ci sia e che il browser abbia il permesso di scrivere, poi riprova.</p>${acts('Chiudi', '')}`); } finally { saving = false; }
}
async function reload() { if (await sure()) { P.dirty.clear(); start(P.disk.root); } }
addEventListener('beforeunload', e => { if (P && P.dirty.size) e.preventDefault(); });

// ================= tastiera
addEventListener('keydown', e => {
  if (!P || $('#dlg').open || /INPUT|SELECT/.test(e.target.tagName)) return; const c = e.metaKey || e.ctrlKey, k = e.key.toLowerCase(); let f;
  if (c) f = { s: save, z: () => undo(!e.shiftKey), y: () => undo(false), x: () => copy(true), c: () => copy(), v: paste, a: selAll, '0': () => zoom(1), '+': () => zoom(st.scale * 1.25), '=': () => zoom(st.scale * 1.25), '-': () => zoom(st.scale / 1.25) }[k];
  else f = { f5: () => setLayer(0), f6: () => setLayer(1), f7: () => setLayer(2), f8: () => setLayer(3), 1: () => setLayer(0), 2: () => setLayer(1), 3: () => setLayer(2), 4: () => setLayer(3), f4: () => setWorld(!st.world), f9: () => tilesetDialog(st.map && st.map.ts), b: () => setTool('pencil'), r: () => setTool('rect'), e: () => setTool('ellipse'), g: () => setTool('fill'), s: () => setTool('select'), h: toggle('grid'), n: toggle('near'), p: toggle('pass'), delete: del, backspace: del, escape: () => { treeEnd(false); closeMenu(); $('#toast').hidden = true; st.stamp = false; st.sel = null; if (st.world) { W.tool = 'move'; worldBar(); } draw(); } }[k];
  if (k === ' ' && !e.target.closest('button')) { space = true; scr.style.cursor = 'grab'; e.preventDefault(); return; } if (f) { e.preventDefault(); f(); }
});
addEventListener('keyup', e => { if (e.key === ' ') { space = false; scr.style.cursor = ''; } }); addEventListener('blur', () => { space = false; scr.style.cursor = ''; });
new ResizeObserver(fit).observe($('#stage'));
