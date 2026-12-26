// ================= Tileset, come nel Database di RPG Maker XP
const TERR = ['Nessuno', 'Gradino da saltare', 'Erba (incontri)', 'Sabbia', 'Roccia', 'Acqua profonda', 'Acqua ferma', 'Acqua', 'Cascata', 'Cima della cascata', 'Erba alta', 'Alghe', 'Ghiaccio', 'Neutro (non conta)', 'Erba con cenere', 'Ponte', 'Pozzanghera', 'Nessun effetto'];
// forme di autotile che restano libere quando si blocca solo il bordo (il quadratino di RPG Maker)
const EDGE_FREE = new Set([20, 21, 22, 23, 33, 34, 35, 36, 37, 42, 43, 45, 46, 47]);
const MODES = [['pass', 'Passaggio', 'Passage', 'Clic: O si cammina, X non si passa. Sugli autotile c\'è anche □, bloccato solo il bordo.'], ['dir', 'Passaggio (4 dir.)', 'Passage (4 dir)', 'Clic su una freccia: apre o chiude quel lato della casella.'], ['prio', 'Priorità', 'Priority', 'Clic: aumenta, tasto destro: diminuisce. • sta sotto al personaggio, da 1 a 5 lo copre.'], ['bush', 'Cespuglio', 'Bush Flag', 'Clic: accende o spegne. Copre i piedi del personaggio.'], ['counter', 'Bancone', 'Counter Flag', 'Clic: accende o spegne. Si parla con chi sta dall\'altra parte.'], ['terr', 'Terreno', 'Terrain Tag', 'Scegli il terreno a destra, poi clicca o trascina sulle caselle.']];

Project.prototype.pngSize = b => b.length > 24 && b[0] === 137 && b[1] === 80 ? { w: new DataView(b.buffer, b.byteOffset).getUint32(16), h: new DataView(b.buffer, b.byteOffset).getUint32(20) } : null;
Project.prototype.readTileset = function (n, i) {
  const s = k => RM.text(RM.get(n, k));
  return { id: i, name: s('@name'), file: s('@tileset_name'), autos: RM.js(RM.get(n, '@autotile_names')), pass: RM.table(RM.get(n, '@passages')).a, prio: RM.table(RM.get(n, '@priorities')).a, terr: RM.table(RM.get(n, '@terrain_tags')).a,
    pano: s('@panorama_name'), fog: s('@fog_name'), back: s('@battleback_name'), nums: Object.fromEntries(FOGN.map(([k]) => [k, RM.num(RM.get(n, '@' + k))])) };
};
const FOGN = [['panorama_hue', 'Tinta del panorama', 0, 360], ['fog_hue', 'Tinta della nebbia', 0, 360], ['fog_opacity', 'Opacità nebbia', 0, 255], ['fog_blend_type', 'Fusione (0-2)', 0, 2], ['fog_zoom', 'Zoom nebbia', 100, 800], ['fog_sx', 'Scorre X', -256, 256], ['fog_sy', 'Scorre Y', -256, 256]];
Project.prototype.writeTileset = function (t) { // scrive nel nodo solo quello che è cambiato
  let n = this.tsNode.a[t.id], ch = false;
  if (!n) { n = RM.clone(this.tsNode.a[1]); RM.set(n, '@id', RM.int(t.id)); this.tsNode.a[t.id] = n; ch = true; }
  const old = this.readTileset(n, t.id), s = (k, v, was) => { if (v !== was) { RM.set(n, k, RM.str(v, RM.get(n, k))); ch = true; } };
  s('@name', t.name, old.name); s('@tileset_name', t.file, old.file); s('@panorama_name', t.pano, old.pano); s('@fog_name', t.fog, old.fog); s('@battleback_name', t.back, old.back);
  const au = RM.get(n, '@autotile_names'); t.autos.forEach((v, i) => { if (v !== old.autos[i]) { au.a[i] = RM.str(v, au.a[i]); ch = true; } });
  for (const [k] of FOGN) if (t.nums[k] !== old.nums[k]) { RM.set(n, '@' + k, RM.int(t.nums[k])); ch = true; }
  for (const [k, a, b] of [['@passages', t.pass, old.pass], ['@priorities', t.prio, old.prio], ['@terrain_tags', t.terr, old.terr]]) {
    let m = a; if (!t.resized) { let e = a.length; while (e > b.length && a[e - 1] === 0) e--; m = a.slice(0, Math.max(b.length, e)); }
    if (m.length !== b.length || m.some((v, i) => v !== b[i])) { RM.get(n, k).b = RM.tableBytes({ dim: 1, x: m.length, y: 1, z: 1, a: m }); ch = true; }
  }
  if (ch) { this.tilesets[t.id] = this.readTileset(n, t.id); this.dirty.add('tilesets'); } return ch;
};
const grow = (a, n) => { const r = new Int16Array(n); r.set(a.subarray(0, n)); return r; };

function tsHead() { // scelta del tileset sopra la tavolozza
  const s = $('#tssel'), m = st.map; if (!m) return; s.innerHTML = P.tilesets.filter(t => t && (t.file || t.id === m.ts)).map(t => `<option value="${t.id}" ${t.id === m.ts ? 'selected' : ''}>${String(t.id).padStart(3, '0')}: ${esc(t.name || t.file)}</option>`).join('');
}
async function setMapTileset(id) { const m = st.map, b = m.snap(); RM.set(m.node, '@tileset_id', RM.int(id)); commit(b); st.palTs = id; $('#palbox').scrollTop = 0; st.palRect = [0, 0, 1, 1]; st.brush = { w: 1, h: 1, c: [0] }; await drawPalette(); tsHead(); draw(); if (m.a.some(v => v >= P.tilesets[id].pass.length)) toast('Questa mappa usa caselle che nel tileset nuovo non ci sono: lì resterà vuoto. ⌘Z per tornare indietro.', 6000); }

async function tilesetDialog(first) {
  if (!P || $('#dlg').open) return; const work = new Map(), files = new Map(); let cur, mode = 'pass', tval = 2, undoS = [], armed = false, seq = 0;
  const names = async d => [...new Set([...(await P.disk.list('Graphics/' + d)), ...[...P.newFiles.keys()].filter(k => k.startsWith('Graphics/' + d + '/')).map(k => k.split('/').pop())].filter(n => /\.(png|jpg|gif|bmp)$/i.test(n)).map(n => n.replace(/\.\w+$/, '')))].sort((a, b) => a.localeCompare(b));
  const L = {}; for (const d of ['Tilesets', 'Autotiles', 'Panoramas', 'Fogs', 'Battlebacks']) L[d] = await names(d); L.Battlebacks = [...new Set(L.Battlebacks.filter(n => /_bg$/.test(n)).map(n => n.replace(/_bg$/, '')))];
  const get = id => { if (!work.has(id)) { const t = P.tilesets[id]; const w = P.readTileset(P.tsNode.a[id], id); work.set(id, { ...w, autos: w.autos.slice(), nums: { ...w.nums } }); } return work.get(id); };
  const opts = (l, v) => ['', ...new Set([...l, v].filter(Boolean))].map(n => `<option value="${esc(n)}" ${n === v ? 'selected' : ''}>${esc(n || '(nessuno)')}</option>`).join('');
  const changed = () => files.size > 0 || [...work.values()].some(t => !P.tsNode.a[t.id] || JSON.stringify(sig(t)) !== t.sig0); const sig = t => [t.name, t.file, t.autos, t.pano, t.fog, t.back, t.nums, trim(t.pass), trim(t.prio), trim(t.terr)], trim = a => { let e = a.length; while (e && !a[e - 1]) e--; return Array.from(a.subarray(0, e)); };
  const done = dialog(`<h2>Tileset</h2><div class="tsd"><div class="tl" id="tl"></div><div class="tp" id="tp"></div><div class="tg"><div class="tgs" id="tgs"><canvas id="tgc"></canvas><div id="tgsp"></div></div><p class="note" id="tgn"></p></div>
   <div class="tm" id="tm">${MODES.map(m => `<button type="button" class="btn" data-m="${m[0]}" title="${m[2]}">${m[1]}</button>`).join('')}<div id="tv"></div></div></div>${acts()}`, async () => {
    for (const [p, f] of files) { P.newFiles.set(p, f.b); if (f.was) P.orig.set(p, f.was); IMG.delete(p); }
    let ch = false; for (const t of [...work.values()].sort((a, b) => a.id - b.id)) ch = P.writeTileset(t) || ch; if (files.size) P.dirty.add('tilesets');
    if (ch || files.size) { TSC.clear(); THUMB.clear(); if (st.map) { st.palTs = st.map.ts; await drawPalette(); } toast(`Tileset aggiornato. Premi ${CMD}S per salvare.`); } tsHead(); ui(); draw();
  }, { cls: 'wide', cancel: () => { if (!changed() || armed) return true; armed = true; toast('Le modifiche ai tileset si perdono. Annulla di nuovo per confermare.'); setTimeout(() => armed = false, 4000); return false; } });
  const can = $('#tgc'), box = $('#tgs'), K = 40; let im = null, au = [];
  const load = async (dir, n) => { if (!n) return null; const p = `Graphics/${dir}/${n}.png`, f = files.get(p); if (f) return createImageBitmap(new Blob([f.b])); return image(p); };
  const list = () => { const ids = [...new Set([...P.tilesets.filter(Boolean).map(t => t.id), ...work.keys()])].sort((a, b) => a - b); $('#tl').innerHTML = `<div class="tll">${ids.map(i => { const t = work.get(i) || P.tilesets[i]; return `<button type="button" data-i="${i}" class="${cur && i === cur.id ? 'on' : ''}">${String(i).padStart(3, '0')}: ${esc(t.name)}</button>`; }).join('')}</div><button type="button" class="btn" id="tadd">+ Tileset nuovo</button>`;
    $('#tl').querySelectorAll('[data-i]').forEach(b => b.onclick = () => show(+b.dataset.i)); $('#tadd').onclick = () => { const id = Math.max(...ids) + 1, c = cur, p = new Int16Array(384); const q = p.slice(); q[0] = 5; const w = { id, name: 'Tileset nuovo', file: '', autos: c.autos.slice(), pass: c.pass.slice(0, 384), prio: c.prio.slice(0, 384), terr: c.terr.slice(0, 384), pano: '', fog: '', back: '', nums: { ...c.nums }, resized: true }; w.sig0 = ''; work.set(id, w); show(id); }; const on = $('#tl .on'); if (on) on.scrollIntoView({ block: 'nearest' }); };
  async function show(id) { cur = get(id); if (cur.sig0 === undefined) cur.sig0 = JSON.stringify(sig(cur)); undoS = []; list(); props(); await gfx(true); }
  function props() {
    const t = cur, sel = (l, k, d, v) => `<label class="${k.startsWith('auto') ? 'au' : ''}">${l}<span class="pick"><select data-k="${k}">${opts(L[d], v)}</select>${d === 'Tilesets' || d === 'Autotiles' ? `<button type="button" class="btn" data-imp="${k}" title="Prendi un'immagine PNG dal computer">Importa…</button>` : ''}</span></label>`;
    $('#tp').innerHTML = `<label>Nome<input data-k="name" value="${esc(t.name)}"></label>${sel('Immagine del tileset', 'file', 'Tilesets', t.file)}<h3>Autotile</h3>${t.autos.map((a, i) => sel(`${i + 1}`, 'auto' + i, 'Autotiles', a)).join('')}<h3>Sfondi</h3>${sel('Panorama', 'pano', 'Panoramas', t.pano)}${sel('Nebbia', 'fog', 'Fogs', t.fog)}${sel('Sfondo di lotta', 'back', 'Battlebacks', t.back)}<div class="f">${FOGN.map(([k, l, a, b]) => `<label>${l}<input type="number" min="${a}" max="${b}" data-n="${k}" value="${t.nums[k]}"></label>`).join('')}</div><input type="file" id="tfile" accept="image/png" hidden>`;
    $('#tp').onchange = e => { const k = e.target.dataset.k, n = e.target.dataset.n; if (n) { t.nums[n] = Math.max(+e.target.min, Math.min(+e.target.max, Math.round(+e.target.value) || 0)); return; } if (k === 'name') { t.name = e.target.value; list(); return; } if (k) choose(k, e.target.value); };
    $('#tp').onclick = e => { const b = e.target.closest('[data-imp]'); if (!b) return; const f = $('#tfile'); f.value = ''; f.onchange = ev => { ev.stopPropagation(); if (f.files[0]) importa(b.dataset.imp, f.files[0]); }; f.click(); };
  }
  async function choose(k, v) {
    const t = cur; if (k.startsWith('auto')) { t.autos[+k.slice(4)] = v; await gfx(); return; } if (k !== 'file') { t[k] = v; return; }
    const i = await load('Tilesets', v); if (v && !i) { props(); return toast('Non riesco a leggere questa immagine'); } if (i && i.width !== 256) { props(); return toast(`Questa immagine è larga ${i.width} px. Un tileset deve essere largo 256 px (8 caselle da 32).`, 6000); }
    const n = 384 + (i ? Math.ceil(i.height / 32) * 8 : 0), used = [...P.maps.values()].filter(m => m.ts === t.id && m.a.some(x => x >= n)).map(m => P.name(m.id));
    t.file = v; for (const q of ['pass', 'prio', 'terr']) t[q] = grow(t[q], n); t.resized = true; undoS = []; props(); await gfx(true);
    if (used.length) toast(`Attenzione: l'immagine è più corta e ${used.length} mappe usano caselle che non ci sono più (${used.slice(0, 3).join(', ')}${used.length > 3 ? '…' : ''}).`, 8000);
  }
  async function importa(k, f) {
    const b = new Uint8Array(await f.arrayBuffer()), z = P.pngSize(b), ts = k === 'file'; if (!z) return toast('Serve un\'immagine PNG');
    if (ts ? z.w !== 256 || z.h % 32 : !(z.h === 32 && z.w % 32 === 0 || z.h === 128 && z.w % 96 === 0)) return toast(ts ? `Questa immagine è ${z.w}×${z.h} px. Un tileset deve essere largo 256 px e alto un multiplo di 32.` : `Questa immagine è ${z.w}×${z.h} px. Un autotile è 96×128 px (o più fotogrammi affiancati), oppure alto 32.`, 7000);
    const d = ts ? 'Tilesets' : 'Autotiles', n = f.name.replace(/\.png$/i, '').normalize('NFC'), p = `Graphics/${d}/${n}.png`, was = await P.disk.tryRead(p);
    if (was && !sameBytes(was, b) && imp !== p) { imp = p; return toast(`C'è già "${n}" nel gioco, con un disegno diverso. Importala di nuovo per sostituirla ovunque, oppure cambia nome al file.`, 8000); } imp = '';
    if (!was || !sameBytes(was, b)) files.set(p, { b, was }); if (!L[d].includes(n)) L[d].push(n); if (!ts) { cur.autos[+k.slice(4)] = n; props(); await gfx(); } else await choose(k, n);
  } let imp = '';
  async function gfx(top) {
    const me = ++seq, t = cur, [a, ...b] = await Promise.all([load('Tilesets', t.file), ...t.autos.map(n => load('Autotiles', n))]); if (me !== seq || !$('#tgc')) return; im = a; au = b;
    const n = 384 + (im ? Math.ceil(im.height / 32) * 8 : 0); for (const q of ['pass', 'prio', 'terr']) if (t[q].length < n) t[q] = grow(t[q], n);
    $('#tgsp').style.height = (1 + (im ? Math.ceil(im.height / 32) : 0)) * K + 'px'; if (top) box.scrollTop = 0; modes(); paintG();
  }
  function modes() {
    $('#tm').querySelectorAll('[data-m]').forEach(b => { b.classList.toggle('on', b.dataset.m === mode); b.onclick = () => { mode = b.dataset.m; modes(); paintG(); }; }); $('#tgn').textContent = MODES.find(m => m[0] === mode)[3];
    $('#tv').innerHTML = mode === 'terr' ? TERR.map((n, i) => `<label class="tvr"><input type="radio" name="tv" value="${i}" ${i === tval ? 'checked' : ''}><b>${i}</b> ${n}</label>`).join('') : ''; $('#tv').onchange = e => tval = +e.target.value;
  }
  const idx = (x, y) => y ? 384 + (y - 1) * 8 + x : x * 48; // primo id della casella
  const pstate = v => { const t = cur; if (v < 384) { const s = t.pass.subarray(v, v + 48); return s.every(q => (q & 15) === 15) ? 'X' : s.every(q => !(q & 15)) ? 'O' : '□'; } const q = t.pass[v] & 15; return q === 15 ? 'X' : q ? '△' : 'O'; };
  function paintG() {
    const d = devicePixelRatio || 1, H = box.clientHeight, W8 = K * 8; can.width = W8 * d; can.height = H * d; can.style.height = H + 'px'; const g = can.getContext('2d'), t = cur; g.setTransform(d, 0, 0, d, 0, 0); g.imageSmoothingEnabled = false; const y0 = Math.floor(box.scrollTop / K), rows = 1 + (im ? Math.ceil(im.height / 32) : 0);
    g.textAlign = 'center'; g.textBaseline = 'middle';
    for (let y = y0; y <= y0 + Math.ceil(H / K) && y < rows; y++) for (let x = 0; x < 8; x++) {
      const X = x * K, Y = y * K - box.scrollTop, v = idx(x, y); g.fillStyle = (x + y) % 2 ? '#d9dade' : '#eceded'; g.fillRect(X, Y, K, K); if (y) g.drawImage(im, x * 32, (y - 1) * 32, 32, 32, X, Y, K, K); else if (x && au[x - 1]) g.drawImage(au[x - 1], 0, 0, 32, 32, X, Y, K, K); if (!v) continue;
      const lab = (s, dim, sz = 20) => { g.globalAlpha = dim ? .55 : 1; g.font = `700 ${sz}px -apple-system,Helvetica,Arial,sans-serif`; g.lineWidth = 4; g.strokeStyle = '#000c'; g.strokeText(s, X + K / 2, Y + K / 2 + 1); g.fillStyle = '#fff'; g.fillText(s, X + K / 2, Y + K / 2 + 1); g.globalAlpha = 1; };
      if (mode === 'pass') { const s = pstate(v); if (s === 'X') { g.fillStyle = '#d0202044'; g.fillRect(X, Y, K, K); } lab(s); }
      else if (mode === 'dir') { const q = t.pass[v]; for (const [b, cx, cy, a] of [[8, .5, .2, 0], [1, .5, .8, 2], [2, .2, .5, 3], [4, .8, .5, 1]]) { g.save(); g.translate(X + cx * K, Y + cy * K); g.rotate(a * Math.PI / 2); g.beginPath(); if (q & b) g.arc(0, 0, 2.500, 0, 7); else { g.moveTo(0, -6); g.lineTo(6, 4); g.lineTo(-6, 4); g.closePath(); } g.lineWidth = 3; g.strokeStyle = '#000c'; g.stroke(); g.fillStyle = q & b ? '#ff6a5e' : '#fff'; g.fill(); g.restore(); } }
      else if (mode === 'prio') lab(t.prio[v] ? String(t.prio[v]) : '•', !t.prio[v]); else if (mode === 'terr') lab(String(t.terr[v]), !t.terr[v], 17); else lab(t.pass[v] & (mode === 'bush' ? 64 : 128) ? '✔' : '•', !(t.pass[v] & (mode === 'bush' ? 64 : 128)));
      g.strokeStyle = '#0003'; g.lineWidth = 1; g.strokeRect(X + .5, Y + .5, K, K);
    }
  }
  let dr = null; const each = (v, f) => { for (let i = v; i < (v < 384 ? v + 48 : v + 1); i++) f(i); };
  const put = (v, o) => { if (!v || v >= cur.pass.length) return; const t = cur; each(v, i => {
    if (o.p !== undefined) t.pass[i] = (t.pass[i] & ~31) | (o.p === 'X' ? 15 : o.p === '□' ? (EDGE_FREE.has(i - v) ? 16 : 31) : 0); else if (o.bit) t.pass[i] = o.on ? t.pass[i] | o.bit : t.pass[i] & ~o.bit; else if (o.prio !== undefined) t.prio[i] = o.prio; else if (o.terr !== undefined) t.terr[i] = o.terr; }); };
  const at = e => { const r = box.getBoundingClientRect(), x = (e.clientX - r.left) / K, y = (e.clientY - r.top + box.scrollTop) / K; return x < 0 || x >= 8 || y < 0 ? null : { v: idx(Math.floor(x), Math.floor(y)), fx: x % 1 - .5, fy: y % 1 - .5 }; };
  box.onpointerdown = e => { const c = at(e); if (!c || !c.v || c.v >= cur.pass.length) return; e.preventDefault(); const r = e.button === 2 || e.ctrlKey, v = c.v, t = cur; undoS.push([t.pass.slice(), t.prio.slice(), t.terr.slice()]); if (undoS.length > 60) undoS.shift(); let o;
    if (mode === 'pass') { const s = pstate(v); o = { p: v < 384 ? { O: 'X', X: '□', '□': 'O' }[s] : s === 'X' ? 'O' : 'X' }; } else if (mode === 'dir') { const b = Math.abs(c.fx) > Math.abs(c.fy) ? (c.fx > 0 ? 4 : 2) : c.fy > 0 ? 1 : 8; o = { bit: b, on: !(t.pass[v] & b) }; } else if (mode === 'prio') o = { prio: (t.prio[v] + (r ? 5 : 1)) % 6 }; else if (mode === 'terr') o = { terr: r ? 0 : tval }; else { const b = mode === 'bush' ? 64 : 128; o = { bit: b, on: !(t.pass[v] & b) }; }
    dr = { o, last: v }; box.setPointerCapture(e.pointerId); put(v, o); paintG(); };
  box.onpointermove = e => { const c = at(e); if (!dr || !c || c.v === dr.last) return; dr.last = c.v; const o = dr.o; put(c.v, o.p === '□' && c.v >= 384 ? { p: 'X' } : o); paintG(); }; box.onpointerup = box.onpointercancel = () => dr = null; box.oncontextmenu = e => e.preventDefault(); box.onscroll = paintG;
  $('#dlg').onkeydown = e => { if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'z' && !(e.target.matches('input:not([type=radio])'))) { e.preventDefault(); const u = undoS.pop(); if (u) { [cur.pass, cur.prio, cur.terr] = u; paintG(); } } };
  await show(first && P.tilesets[first] ? first : 1); await done; $('#dlg').onkeydown = null;
}
