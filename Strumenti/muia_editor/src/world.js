// ================= Piano di Muggia: tutte le mappe collegate, da spostare e creare
const W = { x: 0, y: 0, s: 0, sel: 0, tool: 'move', undo: [], redo: [], d: null, hover: 0 }, wc = $('#world'), WG = wc.getContext('2d'), THUMB = new Map();
function thumb(id) { // miniatura a 8 px per casella
  if (THUMB.has(id)) return THUMB.get(id); const m = P.maps.get(id), ts = TSC.get(m.ts); if (!ts) { tileset(m.ts).then(draw); return null; }
  const c = new OffscreenCanvas(m.w * 8, m.h * 8), g = c.getContext('2d'); g.imageSmoothingQuality = 'medium'; g.fillStyle = '#dcdce4'; g.fillRect(0, 0, c.width, c.height); layers(g, m, ts, 0, 0, 8, [0, 1, 2], c.width, c.height); THUMB.set(id, c); return c;
}
function overlaps() { const r = []; for (const id of P.pos.keys()) for (const t of P.touching(id)) if (t.overlap && id < t.id) r.push([id, t.id]); return r; }
const worldState = () => ({ pos: new Map([...P.pos].map(([k, v]) => [k, v.slice()])), conns: P.conns.map(c => c.slice()) });
function worldMark() { st.treeUndo = null; W.undo.push(worldState()); W.redo = []; }
function worldUndo(back) { const a = back ? W.undo : W.redo, b = back ? W.redo : W.undo, s = a.pop(); if (!s) return; st.treeUndo = null; for (const k of [...s.pos.keys()]) if (!P.maps.has(k)) s.pos.delete(k); s.conns = s.conns.filter(c => P.maps.has(c[0]) && P.maps.has(c[3])); b.push(worldState()); for (const [k, v] of P.pos) if (!s.pos.has(k)) s.pos.set(k, v); P.pos = s.pos; P.conns = s.conns; P.dirty.add('conns'); ui(); draw(); }
function showWorld() { wc.hidden = $('#worldbar').hidden = !st.world; scr.hidden = cv.hidden = st.world; }
function setWorld(on) { if (!P || st.world === on) return; st.world = on; showWorld(); if (on) { fit(); if (!W.s) worldAll(); worldBar(); } ui(); draw(); }
function worldAll() { let a = 1e9, b = 1e9, c = -1e9, d = -1e9; for (const id of P.pos.keys()) { const r = P.rect(id); a = Math.min(a, r.x); b = Math.min(b, r.y); c = Math.max(c, r.x + r.w); d = Math.max(d, r.y + r.h); } if (c < a) { W.s = 4; return; } const w = $('#stage').clientWidth, h = $('#stage').clientHeight; W.s = Math.min(w / (c - a + 8), h / (d - b + 24)); W.x = (w - (c - a) * W.s) / 2 - a * W.s; W.y = (h - (d - b) * W.s) / 2 - b * W.s + 16; draw(); }
function worldFocus(id) { if (!P.pos.has(id)) return; const r = P.rect(id); W.sel = id; W.x = $('#stage').clientWidth / 2 - (r.x + r.w / 2) * W.s; W.y = $('#stage').clientHeight / 2 - (r.y + r.h / 2) * W.s; worldBar(); draw(); }
function worldBar() {
  const b = $('#worldbar'), id = W.sel && P.pos.has(W.sel) ? W.sel : 0; let s = 'Trascina una mappa per spostarla. Doppio clic per aprirla.';
  if (W.tool === 'new') s = 'Disegna il riquadro della mappa nuova accanto alle altre.'; else if (id) { const t = P.touching(id), o = t.filter(x => x.overlap), l = t.filter(x => x.side && !x.overlap); s = `${P.name(id)}, ${P.maps.get(id).w}×${P.maps.get(id).h}. ` + (o.length ? `Si sovrappone a ${o.map(x => P.name(x.id)).join(', ')}` : l.length ? `Confina con ${l.map(x => P.name(x.id)).join(', ')}` : 'Non confina con nessuna mappa'); }
  b.innerHTML = `<button class="btn ${W.tool === 'new' ? 'on' : ''}" id="wn">+ Mappa nuova</button><button class="btn" id="wa">Vedi tutto</button><span>${esc(s)}</span>`;
  $('#wn').onclick = () => { W.tool = W.tool === 'new' ? 'move' : 'new'; worldBar(); draw(); }; $('#wa').onclick = worldAll; wc.style.cursor = W.tool === 'new' ? 'crosshair' : 'default';
}
function drawWorld() {
  const d = devicePixelRatio || 1, css = getComputedStyle(document.documentElement), acc = css.getPropertyValue('--acc'); WG.setTransform(d, 0, 0, d, 0, 0); const w = wc.width / d, h = wc.height / d; WG.fillStyle = css.getPropertyValue('--stage'); WG.fillRect(0, 0, w, h);
  const s = W.s, bad = new Set(overlaps().flat()), ids = [...P.pos.keys()].sort((a, b) => (a === W.sel) - (b === W.sel)), lab = [];
  for (const id of ids) { const r = P.rect(id), x = W.x + r.x * s, y = W.y + r.y * s; if (x > w || y > h || x + r.w * s < 0 || y + r.h * s < 0) continue;
    if (s > 10) { const t = TSC.get(P.maps.get(id).ts); if (t) { WG.save(); WG.setTransform(1, 0, 0, 1, 0, 0); WG.fillStyle = '#dcdce4'; WG.fillRect(x * d, y * d, r.w * s * d, r.h * s * d); WG.imageSmoothingEnabled = s * d < 32; layers(WG, P.maps.get(id), t, x * d, y * d, s * d, [0, 1, 2], wc.width, wc.height); WG.restore(); } else tileset(P.maps.get(id).ts).then(draw); }
    else { const t = thumb(id); if (t) { WG.imageSmoothingEnabled = true; WG.drawImage(t, x, y, r.w * s, r.h * s); } }
    if (bad.has(id)) { WG.fillStyle = '#e0202055'; WG.fillRect(x, y, r.w * s, r.h * s); } WG.strokeStyle = id === W.sel ? acc : '#0009'; WG.lineWidth = id === W.sel ? 3 : 1; WG.strokeRect(x, y, r.w * s, r.h * s); lab.push([id, x, y, r.w * s, r.h * s]); }
  WG.textAlign = 'center'; WG.textBaseline = 'middle';
  for (const [id, x, y, a, b] of lab) { const n = P.name(id), f = Math.min(13, Math.max(8, b * .5)); WG.font = `600 ${f}px -apple-system,Helvetica,Arial,sans-serif`; const m = WG.measureText(n).width; if (id !== W.sel && id !== W.hover && (m > a - 4 || b < 12)) continue; WG.fillStyle = '#000b'; WG.fillRect(x + a / 2 - m / 2 - 4, y + b / 2 - f * .75, m + 8, f * 1.5); WG.fillStyle = '#fff'; WG.fillText(n, x + a / 2, y + b / 2); }
  if (W.d && W.d.k === 'new') { const [x, y, a, b] = W.d.r; WG.fillStyle = '#ffffff66'; WG.fillRect(W.x + x * s, W.y + y * s, a * s, b * s); WG.strokeStyle = acc; WG.lineWidth = 2; WG.strokeRect(W.x + x * s, W.y + y * s, a * s, b * s); const t = `${a}×${b}`; WG.font = '600 14px -apple-system,Helvetica,Arial,sans-serif'; WG.fillStyle = '#000c'; WG.fillRect(W.x + (x + a / 2) * s - 34, W.y + (y + b / 2) * s - 11, 68, 22); WG.fillStyle = '#fff'; WG.fillText(t, W.x + (x + a / 2) * s, W.y + (y + b / 2) * s); }
}
const wpt = e => { const r = wc.getBoundingClientRect(); return [(e.clientX - r.left - W.x) / W.s, (e.clientY - r.top - W.y) / W.s]; };
const wat = ([x, y]) => { let f = 0; for (const id of P.pos.keys()) { const r = P.rect(id); if (x >= r.x && y >= r.y && x < r.x + r.w && y < r.y + r.h && (!f || id === W.sel)) f = id; } return f; };
function snapEdge(v, axis, skip) { // si aggancia ai bordi vicini
  let best = Math.round(v), bd = 8 / W.s; for (const id of P.pos.keys()) { if (id === skip) continue; const r = P.rect(id); for (const q of axis ? [r.y, r.y + r.h] : [r.x, r.x + r.w]) if (Math.abs(q - v) < bd) { bd = Math.abs(q - v); best = q; } } return best;
}
wc.onpointerdown = e => {
  closeMenu(); wc.setPointerCapture(e.pointerId); const p = wpt(e);
  if (W.tool === 'new' && e.button === 0 && !space) { const a = [snapEdge(p[0], 0), snapEdge(p[1], 1)]; W.d = { k: 'new', a, r: [...a, 0, 0] }; return; }
  const id = e.button === 0 && !space ? wat(p) : 0; W.sel = id || (e.button ? W.sel : 0); worldBar();
  W.d = id ? { k: 'map', id, p, from: P.pos.get(id).slice(), before: worldState() } : { k: 'pan', x: e.clientX - W.x, y: e.clientY - W.y }; draw();
};
wc.onpointermove = e => {
  const p = wpt(e), d = W.d; if (!d) { const h = wat(p); if (h !== W.hover) { W.hover = h; draw(); } return; }
  if (d.k === 'pan') { W.x = e.clientX - d.x; W.y = e.clientY - d.y; }
  else if (d.k === 'new') { const b = [snapEdge(p[0], 0), snapEdge(p[1], 1)]; d.r = [Math.min(d.a[0], b[0]), Math.min(d.a[1], b[1]), Math.abs(d.a[0] - b[0]), Math.abs(d.a[1] - b[1])]; }
  else { if (!d.moved && Math.hypot(p[0] - d.p[0], p[1] - d.p[1]) * W.s < 5) return; d.moved = true; const m = P.maps.get(d.id), q = [0, 1].map(i => { const v = d.from[i] + p[i] - d.p[i], n = i ? m.h : m.w, a = snapEdge(v, i, d.id), b = snapEdge(v + n, i, d.id) - n; return Math.abs(a - v) <= Math.abs(b - v) && a !== Math.round(v) || b === Math.round(v) ? a : b; }); P.pos.set(d.id, q); worldBar(); }
  draw();
};
wc.onpointerup = wc.onpointercancel = () => {
  const d = W.d; W.d = null; if (!d) return;
  if (d.k === 'map' && d.moved) { const q = P.pos.get(d.id); if (q[0] !== d.from[0] || q[1] !== d.from[1]) { st.treeUndo = null; W.undo.push(d.before); W.redo = []; P.relink(d.id); } worldBar(); ui(); }
  if (d.k === 'new' && d.r[2] > 1 && d.r[3] > 1) { W.tool = 'move'; const [x, y, w, h] = d.r; worldBar(); mapDialog(0, { w: Math.max(20, w), h: Math.max(15, h), pos: [x, y], like: nearest(d.r) }).then(() => { worldBar(); draw(); }); }
  draw();
};
function nearest([x, y, w, h]) { let b = 0, bd = 1e9; for (const id of P.pos.keys()) { const r = P.rect(id), q = Math.hypot(r.x + r.w / 2 - x - w / 2, r.y + r.h / 2 - y - h / 2); if (q < bd && P.isOutdoor(id)) { bd = q; b = id; } } return b; }
wc.ondblclick = e => { const id = wat(wpt(e)); if (id) { setWorld(false); openMap(id); } }; wc.oncontextmenu = e => { e.preventDefault(); const id = wat(wpt(e)); if (id) { W.sel = id; popup(mapMenu(id), e.clientX, e.clientY); } };
function worldWheel(e) { e.preventDefault(); if (e.ctrlKey || e.metaKey) { const r = wc.getBoundingClientRect(), mx = e.clientX - r.left, my = e.clientY - r.top, s = Math.max(.5, Math.min(48, W.s * Math.exp(-e.deltaY * .01))), q = s / W.s; W.x = mx - (mx - W.x) * q; W.y = my - (my - W.y) * q; W.s = s; } else { W.x -= e.deltaX; W.y -= e.deltaY; } draw(); }

// ================= avvio
function idb(op, v) { return new Promise(res => { const r = indexedDB.open('muia-editor', 1); r.onupgradeneeded = () => r.result.createObjectStore('k'); r.onerror = () => res(null); r.onsuccess = () => { const t = r.result.transaction('k', 'readwrite').objectStore('k'), q = op === 'get' ? t.get('root') : op === 'set' ? t.put(v, 'root') : t.delete('root'); q.onsuccess = () => res(q.result); q.onerror = () => res(null); }; }); }
async function findGame(h) { // va bene la cartella del gioco o quella che la contiene
  const ok = async d => { try { await (await d.getDirectoryHandle('Data')).getFileHandle('MapInfos.rxdata'); return true; } catch { return false; } };
  if (await ok(h)) return h; for await (const c of h.values()) if (c.kind === 'directory' && await ok(c)) return c; return null;
}
async function start(root) {
  const bar = $('#sprog'); $('#start').hidden = false; $('#sbtn').innerHTML = ''; $('#smsg').textContent = 'Carico le mappe…'; bar.hidden = false; bar.value = 0;
  try {
    const p = new Project(new Disk(root)); await p.open(v => bar.value = v); p.extraIds = (await p.disk.list('Data')).map(n => +(/^Map(\d{3})\.rxdata$/.exec(n) || [])[1] || 0); try { p.extraIds.push(+localStorage.muiaUsati || 0); } catch {}
    P = p; st.treeUndo = null; IMG.clear(); TSC.clear(); THUMB.clear(); st.map = null; st.palTs = 0; W.s = 0; W.undo = []; W.redo = []; st.world = false; showWorld(); $('#start').hidden = true;
    let id = 0; try { id = +localStorage.muiaMap; } catch {} await openMap(P.maps.has(id) ? id : P.maps.has(42) ? 42 : P.maps.keys().next().value); if (P.missing.length) toast(`Mancano i file delle mappe ${P.missing.join(', ')}`, 6000);
  } catch (e) { console.error(e); bar.hidden = true; welcome(`Non riesco ad aprire questa cartella: ${e.message}`); }
}
// dal sito del gioco si installa come app (icona sua nel Dock) e funziona anche senza internet
let install = null; addEventListener('beforeinstallprompt', e => { e.preventDefault(); install = e; if (!$('#start').hidden && $('#sprog').hidden && !asking) welcome(); });
if (location.protocol === 'https:' || location.hostname === 'localhost' && document.querySelector('link[rel=manifest]')) navigator.serviceWorker.register('sw.js').catch(e => console.warn(e));
const tell = m => { $('#smsg').textContent = m; };
let asking = false; // una sola finestra di Chrome per volta: due insieme restano bloccate
async function ask(f) { // f apre una finestra di Chrome; se non si vede niente, dopo un po' spiega come sbloccarla
  if (asking) return stuck(); asking = true; const t = setTimeout(stuck, 12000); try { return await f(); } finally { clearTimeout(t); asking = false; }
}
function stuck() { tell('Chrome sta aspettando una risposta. Guarda in alto in questa finestra, oppure dietro alle altre finestre. Se non vedi niente, premi "Sblocca" e riprova.'); if (!$('#unlock')) { const b = document.createElement('button'); b.className = 'btn'; b.id = 'unlock'; b.textContent = 'Sblocca'; b.onclick = () => location.reload(); $('#sbtn').append(b); } }
async function openRoot(h) { // chiede il permesso e apre; ogni esito si vede sullo schermo
  try {
    tell(`Chrome chiede il permesso di modificare "${h.name}". Nella finestrella in alto scegli "Consenti a ogni visita" se c'è, altrimenti "Salva modifiche".`);
    const r = await ask(() => h.requestPermission({ mode: 'readwrite' })); if (r === undefined) return;
    if (r !== 'granted') return welcome(`Chrome non ha avuto il permesso di modificare "${h.name}". Premi di nuovo "Riapri" e nella finestrella in alto scegli "Consenti a ogni visita" o "Salva modifiche", oppure trascina qui la cartella del gioco.`);
    const g = await findGame(h); if (!g) return welcome('In questa cartella non c\'è il gioco. Scegli quella che contiene "Game.rxproj" e la cartella "Data".'); await idb('set', g); await start(g);
  } catch (e) { console.warn(e); welcome(e.name === 'NotFoundError' ? `Non trovo più la cartella "${h.name}": forse è stata spostata o rinominata. Sceglila di nuovo o trascinala qui.` : `Non riesco ad aprire "${h.name}": ${e.message}`); }
}
async function choose() {
  try { const h = await ask(() => showDirectoryPicker({ mode: 'readwrite', id: 'muia' })); if (h) await openRoot(h); }
  catch (e) { if (e.name === 'AbortError') return welcome(); console.warn(e); if (/already active/i.test(e.message)) return stuck(); welcome(`Chrome non apre la scelta della cartella: ${e.message}. Puoi trascinare qui la cartella del gioco dal Finder.`); }
}
async function welcome(msg) {
  $('#start').hidden = false; $('#sprog').hidden = true; const b = $('#sbtn');
  if (!window.showDirectoryPicker) { b.innerHTML = ''; tell('Questo editor funziona con Google Chrome. Apri lo stesso file con Chrome.'); return; }
  const h = await idb('get'); b.innerHTML = ''; const add = (t, f, pri) => { const x = document.createElement('button'); x.className = 'btn' + (pri ? ' pri' : ''); x.textContent = t; x.onclick = f; b.append(x); };
  tell(msg || (h ? 'Riapri il gioco per continuare a lavorare sulle mappe. Puoi anche trascinare qui la cartella del gioco dal Finder.' : 'Scegli la cartella del gioco, quella che contiene "Game.rxproj", oppure trascinala qui dal Finder. È la cartella che GitHub Desktop ha scaricato sul Mac.'));
  if (h) add('Riapri ' + h.name, () => openRoot(h), true); add(h ? 'Scegli un\'altra cartella' : 'Scegli la cartella del gioco', choose, !h);
  if (install) add('Installa come app', async () => { const i = install; install = null; await i.prompt(); welcome(); });
}
// la cartella si può anche trascinare dal Finder: non passa dalla finestra di scelta
addEventListener('dragover', e => { if (![...e.dataTransfer.types].includes('Files')) return; e.preventDefault(); const on = !$('#start').hidden; e.dataTransfer.dropEffect = on ? 'copy' : 'none'; $('#start').classList.toggle('drop', on); });
addEventListener('dragleave', e => { if (!e.relatedTarget) $('#start').classList.remove('drop'); });
addEventListener('drop', async e => {
  $('#start').classList.remove('drop'); if (![...e.dataTransfer.types].includes('Files')) return; e.preventDefault(); const it = e.dataTransfer.items[0]; if ($('#start').hidden || !it || !it.getAsFileSystemHandle) return;
  try { const h = await it.getAsFileSystemHandle(); if (!h || h.kind !== 'directory') return welcome('Trascina la cartella del gioco, non un file.'); const g = await findGame(h); if (!g) return welcome('In questa cartella non c\'è il gioco. Trascina quella che contiene "Game.rxproj" e la cartella "Data".');
    await idb('set', g); if (await g.queryPermission({ mode: 'readwrite' }) === 'granted') return start(g); welcome(`Trovata "${g.name}". Premi "Riapri" e nella finestrella in alto scegli "Consenti a ogni visita" o "Salva modifiche".`); } catch (x) { console.warn(x); welcome(`Non riesco ad aprire la cartella: ${x.message}`); }
});
buildBar(); buildMenu();
(async () => { const h = await idb('get'); if (h && h.queryPermission && await h.queryPermission({ mode: 'readwrite' }) === 'granted') start(h); else welcome(); })();
