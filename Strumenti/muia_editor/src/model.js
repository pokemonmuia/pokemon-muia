// Dati del gioco: mappe, tileset, collegamenti, file su disco.
const AT_PAT = [[27,28,33,34],[5,28,33,34],[27,6,33,34],[5,6,33,34],[27,28,33,12],[5,28,33,12],[27,6,33,12],[5,6,33,12],[27,28,11,34],[5,28,11,34],[27,6,11,34],[5,6,11,34],[27,28,11,12],[5,28,11,12],[27,6,11,12],[5,6,11,12],[25,26,31,32],[25,6,31,32],[25,26,31,12],[25,6,31,12],[15,16,21,22],[15,16,21,12],[15,16,11,22],[15,16,11,12],[29,30,35,36],[29,30,11,36],[5,30,35,36],[5,30,11,36],[39,40,45,46],[5,40,45,46],[39,6,45,46],[5,6,45,46],[25,30,31,36],[15,16,45,46],[13,14,19,20],[13,14,19,12],[17,18,23,24],[17,18,11,24],[41,42,47,48],[5,42,47,48],[37,38,43,44],[37,6,43,44],[13,18,19,24],[13,14,43,44],[37,42,43,48],[17,18,47,48],[13,18,43,48],[1,2,7,8]];
const AT_IDX = '46 44 46 44 43 41 43 40 46 44 46 44 43 41 43 40 42 32 42 32 35 19 35 18 42 32 42 32 34 17 34 16 46 44 46 44 43 41 43 40 46 44 46 44 43 41 43 40 42 32 42 32 35 19 35 18 42 32 42 32 34 17 34 16 45 39 45 39 33 31 33 29 45 39 45 39 33 31 33 29 37 27 37 27 23 15 23 13 37 27 37 27 22 11 22 9 45 39 45 39 33 31 33 29 45 39 45 39 33 31 33 29 36 26 36 26 21 7 21 5 36 26 36 26 20 3 20 1 46 44 46 44 43 41 43 40 46 44 46 44 43 41 43 40 42 32 42 32 35 19 35 18 42 32 42 32 34 17 34 16 46 44 46 44 43 41 43 40 46 44 46 44 43 41 43 40 42 32 42 32 35 19 35 18 42 32 42 32 34 17 34 16 45 38 45 38 33 30 33 28 45 38 45 38 33 30 33 28 37 25 37 25 23 14 23 12 37 25 37 25 22 10 22 8 45 38 45 38 33 30 33 28 45 38 45 38 33 30 33 28 36 24 36 24 21 6 21 4 36 24 36 24 20 2 20 0'.split(' ').map(Number);

const isAuto = v => v >= 48 && v < 384;
const autoBase = v => isAuto(v) ? v - v % 48 : v;
const mapFile = id => `Data/Map${String(id).padStart(3, '0')}.rxdata`;
const sameBytes = (a, b) => { if (!a || !b || a.length !== b.length) return false; for (let i = 0; i < a.length; i++) if (a[i] !== b[i]) return false; return true; };
const utf = new TextEncoder(), unutf = new TextDecoder('utf-8');

// ---------- file
class Disk {
  constructor(root) { this.root = root; }
  async dir(path, create) { let d = this.root; for (const p of path) d = await d.getDirectoryHandle(p, { create }); return d; }
  async handle(path, create) { const p = path.split('/'), n = p.pop(); return (await this.dir(p, create)).getFileHandle(n, { create }); }
  async file(path) { return (await this.handle(path)).getFile(); }
  async read(path) { return new Uint8Array(await (await this.file(path)).arrayBuffer()); }
  async tryRead(path) { try { return await this.read(path); } catch (e) { if (e.name === 'NotFoundError') return null; throw e; } }
  async write(path, bytes) { const w = await (await this.handle(path, true)).createWritable(); await w.write(bytes); await w.close(); }
  async remove(path) { const p = path.split('/'), n = p.pop(); await (await this.dir(p)).removeEntry(n); }
  async list(path) { const r = []; try { for await (const [n, h] of (await this.dir(path.split('/'))).entries()) if (h.kind === 'file') r.push(n); } catch (e) { if (e.name !== 'NotFoundError') throw e; } return r; }
}

// ---------- mappa
class GameMap {
  constructor(id, node) { this.id = id; this.node = node; this.reload(); this.undo = []; this.redo = []; }
  reload() { const t = RM.table(RM.get(this.node, '@data')); this.a = t.a; this.w = t.x; this.h = t.y; this.z = t.z; this.readEvents(); }
  readEvents() { this.events = RM.get(this.node, '@events').h.map(([k, n]) => ({ id: k.v, node: n, x: RM.num(RM.get(n, '@x')), y: RM.num(RM.get(n, '@y')) })); }
  get ts() { return RM.num(RM.get(this.node, '@tileset_id')); }
  at(x, y, l) { return this.a[x + this.w * (y + this.h * l)]; }
  put(x, y, l, v) { this.a[x + this.w * (y + this.h * l)] = v; }
  inside(x, y) { return x >= 0 && y >= 0 && x < this.w && y < this.h; }
  eventAt(x, y) { return this.events.find(e => e.x === x && e.y === y); }
  snap() { return { a: this.a.slice(), w: this.w, h: this.h, ev: this.events.map(e => ({ ...e })), ts: this.ts }; }
  restore(s) { this.a = s.a.slice(); this.w = s.w; this.h = s.h; this.events = s.ev.map(e => ({ ...e })); RM.set(this.node, '@tileset_id', RM.int(s.ts)); }
  // ricalcola la forma degli autotile nelle caselle toccate e attorno
  fixAuto(cells, l) {
    const done = new Set();
    for (const [cx, cy] of cells) for (let y = cy - 1; y <= cy + 1; y++) for (let x = cx - 1; x <= cx + 1; x++) {
      if (!this.inside(x, y)) continue; const k = x + y * this.w; if (done.has(k)) continue; done.add(k);
      const v = this.at(x, y, l); if (isAuto(v)) this.put(x, y, l, autoBase(v) + this.shape(x, y, l));
    }
  }
  shape(x, y, l) {
    const b = autoBase(this.at(x, y, l)); let i = 0;
    [[0,-1],[1,-1],[1,0],[1,1],[0,1],[-1,1],[-1,0],[-1,-1]].forEach(([dx, dy], n) => { const X = x + dx, Y = y + dy; if (!this.inside(X, Y) || autoBase(this.at(X, Y, l)) === b) i |= 1 << n; });
    return AT_IDX[i];
  }
  resize(w, h, dx, dy) {
    const o = this.a, ow = this.w, oh = this.h, a = new Int16Array(w * h * this.z);
    for (let l = 0; l < this.z; l++) for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const X = x - dx, Y = y - dy; if (X >= 0 && Y >= 0 && X < ow && Y < oh) a[x + w * (y + h * l)] = o[X + ow * (Y + oh * l)]; }
    this.a = a; this.w = w; this.h = h;
    this.events.forEach(e => { e.x += dx; e.y += dy; }); this.events = this.events.filter(e => this.inside(e.x, e.y));
  }
  shift(dx, dy) {
    const { a: o, w, h } = this, a = new Int16Array(o.length), m = (v, n) => ((v % n) + n) % n;
    for (let l = 0; l < this.z; l++) for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) a[m(x + dx, w) + w * (m(y + dy, h) + h * l)] = o[x + w * (y + h * l)];
    this.a = a; this.events.forEach(e => { e.x = m(e.x + dx, w); e.y = m(e.y + dy, h); });
  }
  bytes() {
    RM.get(this.node, '@data').b = RM.tableBytes({ dim: 3, x: this.w, y: this.h, z: this.z, a: this.a });
    RM.set(this.node, '@width', RM.int(this.w)); RM.set(this.node, '@height', RM.int(this.h));
    for (const e of this.events) { const p = (k, v) => { if (RM.num(RM.get(e.node, k)) !== v) RM.set(e.node, k, RM.int(v)); }; p('@x', e.x); p('@y', e.y); p('@id', e.id); }
    const h = RM.get(this.node, '@events'), old = new Map(h.h.map(([k, n]) => [k.v, k]));
    h.h = this.events.map(e => [old.get(e.id) || RM.int(e.id), e.node]);
    return RM.dump(this.node);
  }
}

// toglie da un testo PBS le sezioni [numero] delle mappe eliminate, con la riga di trattini sopra
function dropSections(L, ids) {
  const r = []; let skip = false;
  L.forEach((l, i) => { const m = /^\[(\d+)/.exec(l); if (m) { skip = ids.has(+m[1]); if (skip && r.length && r[r.length - 1].startsWith('#---')) r.pop(); } else if (skip && l.startsWith('#---')) skip = false; if (!skip) r.push(l); });
  if (L[L.length - 1] === '' && r[r.length - 1] !== '') r.push(''); return r;
}

// ---------- progetto
class Project {
  constructor(disk) { this.disk = disk; this.maps = new Map(); this.orig = new Map(); this.dirty = new Set(); this.newFiles = new Map(); this.removed = new Set(); }
  async loadFile(path) { const b = await this.disk.read(path); this.orig.set(path, b); return b; }
  async open(progress = () => {}) {
    this.infos = RM.parse(await this.loadFile('Data/MapInfos.rxdata'));
    this.tsNode = RM.parse(await this.loadFile('Data/Tilesets.rxdata'));
    this.tilesets = this.tsNode.a.map((n, i) => n.t !== 'o' ? null : this.readTileset(n, i));
    this.conns = []; this.meta = null; this.missing = [];
    const c = await this.disk.tryRead('Data/map_connections.dat');
    if (c) {
      this.orig.set('Data/map_connections.dat', c); this.connNode = RM.parse(c); this.connRows = this.connNode.a.map(RM.js);
      const t = await this.disk.tryRead('PBS/map_connections.txt'); if (t) this.orig.set('PBS/map_connections.txt', t);
    }
    const m = await this.disk.tryRead('Data/map_metadata.dat');
    if (m) { this.orig.set('Data/map_metadata.dat', m); this.meta = RM.parse(m); const t = await this.disk.tryRead('PBS/map_metadata.txt'); if (t) this.orig.set('PBS/map_metadata.txt', t); }
    this.enc = null; const w = await this.disk.tryRead('Data/encounters.dat');
    if (w) { this.orig.set('Data/encounters.dat', w); this.enc = RM.parse(w); const t = await this.disk.tryRead('PBS/encounters.txt'); if (t) this.orig.set('PBS/encounters.txt', t); }
    let n = 0; const ids = this.infos.h.map(x => x[0].v);
    for (const id of ids) {
      const b = await this.disk.tryRead(mapFile(id)); progress(++n / ids.length);
      if (!b) { this.missing.push(id); continue; }
      this.orig.set(mapFile(id), b); this.maps.set(id, new GameMap(id, RM.parse(b)));
    }
    // collegamenti in coordinate: [mappa1,x1,y1,mappa2,x2,y2]
    const edge = (id, e, o) => { const g = this.maps.get(id); return typeof e !== 'string' ? [e, o] : e === 'N' ? [o, 0] : e === 'S' ? [o, g ? g.h : 0] : e === 'W' ? [0, o] : [g ? g.w : 0, o]; };
    this.conns = (this.connRows || []).map(r => [r[0], ...edge(r[0], r[1], r[2]), r[3], ...edge(r[3], r[4], r[5])]);
    this.layout();
  }
  info(id) { return RM.hget(this.infos, id); }
  name(id) { const i = this.info(id); return i ? RM.text(RM.get(i, '@name')) : `Mappa ${id}`; }
  order(id) { return RM.num(RM.get(this.info(id), '@order')); }
  parent(id) { return RM.num(RM.get(this.info(id), '@parent_id')); }
  children(id) { return [...this.maps.keys()].filter(k => this.parent(k) === id).sort((a, b) => this.order(a) - this.order(b)); }

  within(id, anc) { for (let k = id, n = 0; k && n < 999; n++) { if (k === anc) return true; k = this.info(k) ? this.parent(k) : 0; } return false; }
  treeState() { return this.infos.h.map(([k, v]) => [k.v, RM.num(RM.get(v, '@parent_id')), RM.num(RM.get(v, '@order'))]); }
  setTree(rows) { for (const [id, p, o] of rows) { const i = this.info(id); if (!i) continue; if (this.parent(id) !== p) { RM.set(i, '@parent_id', RM.int(p)); this.dirty.add('infos'); } if (this.order(id) !== o) { RM.set(i, '@order', RM.int(o)); this.dirty.add('infos'); } } }
  moveInTree(id, to, where) { // where: 'in' (dentro), 'before', 'after'; to 0 = in fondo all'elenco
    if (!this.info(id) || to && this.within(to, id)) return false;
    const kids = new Map(); for (const [k, p] of this.treeState().sort((a, b) => a[2] - b[2])) { const q = this.info(p) ? p : 0; (kids.get(q) || kids.set(q, []).get(q)).push(k); }
    const old = kids.get(this.info(this.parent(id)) ? this.parent(id) : 0); old.splice(old.indexOf(id), 1);
    const par = !to ? 0 : where === 'in' ? to : this.info(this.parent(to)) ? this.parent(to) : 0, L = kids.get(par) || kids.set(par, []).get(par);
    L.splice(!to || where === 'in' ? L.length : L.indexOf(to) + (where === 'after' ? 1 : 0), 0, id);
    const rows = [], walk = p => (kids.get(p) || []).forEach(k => { rows.push([k, p, rows.length + 1]); walk(k); }); walk(0); this.setTree(rows); return true;
  }

  // ----- piano delle mappe
  layout() {
    this.pos = new Map(); this.conflicts = 0; const adj = new Map();
    for (const c of this.conns) { if (!this.maps.has(c[0]) || !this.maps.has(c[3])) continue;
      const dx = c[1] - c[4], dy = c[2] - c[5];
      (adj.get(c[0]) || adj.set(c[0], []).get(c[0])).push([c[3], dx, dy]); (adj.get(c[3]) || adj.set(c[3], []).get(c[3])).push([c[0], -dx, -dy]); }
    const groups = [];
    for (const s of adj.keys()) {
      if (this.pos.has(s)) continue; const g = [s], P = new Map([[s, [0, 0]]]);
      for (let i = 0; i < g.length; i++) { const [x, y] = P.get(g[i]); for (const [k, dx, dy] of adj.get(g[i])) { if (P.has(k)) { const q = P.get(k); if (q[0] !== x + dx || q[1] !== y + dy) this.conflicts++; } else { P.set(k, [x + dx, y + dy]); g.push(k); } } }
      g.forEach(k => this.pos.set(k, P.get(k))); groups.push(g);
    }
    for (const id of this.maps.keys()) if (!this.pos.has(id) && this.isOutdoor(id)) { this.pos.set(id, [0, 0]); groups.push([id]); }
    groups.sort((a, b) => b.length - a.length); let X = 0, main = null;
    for (const g of groups) {
      const x0 = Math.min(...g.map(k => this.pos.get(k)[0])), y0 = Math.min(...g.map(k => this.pos.get(k)[1])), x1 = Math.max(...g.map(k => this.pos.get(k)[0] + this.maps.get(k).w));
      const y1 = Math.max(...g.map(k => this.pos.get(k)[1] + this.maps.get(k).h));
      let dx, dy; if (!main) { dx = -x0; dy = -y0; main = { h: y1 - y0 }; } else { dx = X - x0; dy = main.h + 25 - y0; X += x1 - x0 + 25; }
      g.forEach(k => { const p = this.pos.get(k); this.pos.set(k, [p[0] + dx, p[1] + dy]); });
    }
  }
  rect(id) { const m = this.maps.get(id), [x, y] = this.pos.get(id); return { x, y, w: m.w, h: m.h }; }
  touching(id) { // mappe che confinano: lato o angolo in comune
    if (!this.pos.has(id)) return []; const a = this.rect(id), r = [];
    for (const k of this.pos.keys()) { if (k === id) continue; const b = this.rect(k);
      const ox = Math.min(a.x + a.w, b.x + b.w) - Math.max(a.x, b.x), oy = Math.min(a.y + a.h, b.y + b.h) - Math.max(a.y, b.y);
      if (ox >= 0 && oy >= 0) r.push({ id: k, overlap: ox > 0 && oy > 0, side: ox > 0 || oy > 0 }); }
    return r;
  }
  relink(id) { // rifà i collegamenti di una mappa in base a dove sta sul piano
    this.conns = this.conns.filter(c => c[0] !== id && c[3] !== id);
    const a = this.rect(id);
    for (const t of this.touching(id)) { if (t.overlap) continue; const b = this.rect(t.id); this.conns.push(this.makeConn(id, a, t.id, b)); }
    this.dirty.add('conns');
  }
  resized(id, dx, dy) { // la mappa ha cambiato misura: le vicine restano dove sono
    for (const c of this.conns) { if (c[0] === id) { c[1] += dx; c[2] += dy; } else if (c[3] === id) { c[4] += dx; c[5] += dy; } }
    if (!this.pos.has(id)) return; const p = this.pos.get(id); this.pos.set(id, [p[0] - dx, p[1] - dy]);
    const T = new Map(this.touching(id).map(t => [t.id, t]));
    this.conns = this.conns.map(c => { const o = c[0] === id ? c[3] : c[3] === id ? c[0] : 0, t = o && T.get(o); return t && !t.overlap ? this.makeConn(c[0], this.rect(c[0]), c[3], this.rect(c[3])) : c; });
    if (this.conns.some(c => c[0] === id || c[3] === id)) this.dirty.add('conns');
  }
  makeConn(i, a, j, b) {
    if (a.x + a.w === b.x) return [i, a.w, 0, j, 0, a.y - b.y];
    if (b.x + b.w === a.x) return [i, 0, 0, j, b.w, a.y - b.y];
    if (a.y + a.h === b.y) return [i, 0, a.h, j, a.x - b.x, 0];
    return [i, 0, 0, j, a.x - b.x, b.h];
  }
  connText() {
    const old = this.orig.get('PBS/map_connections.txt'), eol = old && unutf.decode(old).includes('\r\n') ? '\r\n' : '\n';
    const nn = c => { c = c.slice(); if ((c[1] < 0) !== (c[4] < 0)) [c[1], c[4]] = [-c[4] || 0, -c[1] || 0]; if ((c[2] < 0) !== (c[5] < 0)) [c[2], c[5]] = [-c[5] || 0, -c[2] || 0]; return c; };
    const L = ['# See the documentation on the wiki to learn how to edit this file.', '#-------------------------------'];
    for (const o of this.conns) { const c = nn(o), A = this.maps.get(c[0]), B = this.maps.get(c[3]); if (!A || !B) continue;
      L.push(`# ${this.name(c[0])} (${c[0]}) - ${this.name(c[3])} (${c[3]})`);
      L.push(c[1] === 0 && c[4] === B.w ? `${c[0]},West,${c[2]},${c[3]},East,${c[5]}` : c[2] === 0 && c[5] === B.h ? `${c[0]},North,${c[1]},${c[3]},South,${c[4]}`
        : c[1] === A.w && c[4] === 0 ? `${c[0]},East,${c[2]},${c[3]},West,${c[5]}` : c[2] === A.h && c[5] === 0 ? `${c[0]},South,${c[1]},${c[3]},North,${c[4]}` : c.join(',')); }
    return L.join(eol) + eol;
  }
  connBytes() { return RM.dump({ t: 'a', a: this.conns.map(c => ({ t: 'a', a: c.map(RM.int) })) }); }

  // ----- dati Essentials della mappa
  metaOf(id) { return this.meta && RM.hget(this.meta, id); }
  isOutdoor(id) { const m = this.metaOf(id); return !!m && RM.get(m, '@outdoor_map').t === 'true'; }
  metaInfo(id) { const m = this.metaOf(id); if (!m) return null; const g = k => RM.js(RM.get(m, k)); return { name: g('@real_name') || '', outdoor: !!g('@outdoor_map'), area: !!g('@announce_location'), bike: !!g('@can_bicycle'), pos: g('@town_map_position') }; }
  setMeta(id, v, like) { // v: {name,outdoor,area,bike,pos}
    if (!this.meta) return; let m = this.metaOf(id);
    if (!m) {
      const src = this.metaOf(like) || this.meta.h[0][1]; m = RM.clone(src);
      const keep = this.metaOf(like) ? ['@weather', '@battle_background', '@battle_environment', '@town_map_position'] : [];
      for (const e of m.v) if (!keep.includes(e[0].n)) e[1] = e[0].n === '@flags' ? { t: 'a', a: [] } : e[0].n === '@pbs_file_suffix' ? e[1] : RM.NIL;
      RM.set(m, '@id', RM.int(id)); RM.hset(this.meta, id, m);
    }
    const cur = this.metaInfo(id), b = (k, x, was) => { if (x !== was) RM.set(m, k, x ? RM.TRUE : RM.NIL); };
    const nm = RM.get(m, '@real_name'), like2 = RM.get(this.meta.h[0][1], '@real_name');
    if (nm.t !== 'str' || RM.text(nm) !== v.name) RM.set(m, '@real_name', RM.str(v.name, like2));
    b('@outdoor_map', v.outdoor, cur.outdoor); b('@announce_location', v.area, cur.area); b('@can_bicycle', v.bike, cur.bike);
    if (v.pos && JSON.stringify(v.pos) !== JSON.stringify(cur.pos)) RM.set(m, '@town_map_position', { t: 'a', a: v.pos.map(RM.int) });
    (this.metaEdits ||= new Set()).add(id); this.dirty.add('meta');
  }
  metaText() { // cambia nel testo PBS solo le righe delle mappe modificate
    const old = this.orig.get('PBS/map_metadata.txt'); if (!old) return null;
    let s = unutf.decode(old); const bom = old[0] === 0xef && old[1] === 0xbb ? '\ufeff' : '', eol = s.includes('\r\n') ? '\r\n' : '\n'; let L = s.split(/\r?\n/);
    for (const id of this.metaEdits || []) {
      const i = this.metaInfo(id), m = this.metaOf(id), tag = `[${String(id).padStart(3, '0')}]`; let a = L.findIndex(l => l.startsWith(tag));
      const want = { Name: i.name, Outdoor: i.outdoor && 'true', ShowArea: i.area && 'true', Bicycle: i.bike && 'true', MapPosition: i.pos && i.pos.join(',') };
      if (a < 0) {
        while (L.length && L[L.length - 1] === '') L.pop();
        const g = k => RM.js(RM.get(m, k)), w = g('@weather'), x = [];
        if (w) x.push('Weather = ' + w.join(',')); if (g('@battle_background')) x.push('BattleBack = ' + g('@battle_background')); if (g('@battle_environment')) x.push('Environment = ' + g('@battle_environment'));
        L.push('#-------------------------------', `${tag}   # ${this.name(id)}`, ...Object.entries(want).filter(e => e[1]).map(e => e.join(' = ')), ...x, ''); continue;
      }
      let e = a + 1; while (e < L.length && !L[e].startsWith('#---') && !L[e].startsWith('[')) e++;
      for (const [k, v] of Object.entries(want)) { let r = -1; for (let q = a + 1; q < e; q++) if (new RegExp(`^${k}\\s*=`).test(L[q])) r = q;
        if (r >= 0 && v) L[r] = `${k} = ${v}`; else if (r >= 0) { L.splice(r, 1); e--; } else if (v) { let q = e; while (q > a + 1 && L[q - 1] === '') q--; L.splice(q, 0, `${k} = ${v}`); e++; } }
    }
    return bom + dropSections(L, this.removed).join(eol);
  }

  // ----- mappa nuova: sempre con un numero mai usato
  newMap(o) {
    const id = Math.max(0, ...this.infos.h.map(x => x[0].v), ...this.maps.keys(), ...(this.extraIds || [])) + 1; if (id > 999) throw new Error('RPG Maker XP arriva a 999 mappe');
    const src = this.maps.get(o.like) || this.maps.values().next().value, n = RM.clone(src.node);
    RM.set(n, '@events', { t: 'h', h: [] }); RM.set(n, '@encounter_list', { t: 'a', a: [] }); RM.set(n, '@tileset_id', RM.int(o.ts));
    RM.get(n, '@data').b = RM.tableBytes({ dim: 3, x: o.w, y: o.h, z: 3, a: new Int16Array(o.w * o.h * 3) });
    RM.set(n, '@width', RM.int(o.w)); RM.set(n, '@height', RM.int(o.h));
    const inf = RM.clone(this.info(src.id)); RM.set(inf, '@name', RM.str(o.name, RM.get(inf, '@name'))); RM.set(inf, '@parent_id', RM.int(o.parent || 0));
    RM.set(inf, '@order', RM.int(Math.max(...this.infos.h.map(x => RM.num(RM.get(x[1], '@order')))) + 1)); RM.set(inf, '@expanded', RM.FALSE); RM.set(inf, '@scroll_x', RM.int(0)); RM.set(inf, '@scroll_y', RM.int(0));
    RM.hset(this.infos, id, inf); this.maps.set(id, new GameMap(id, n)); this.dirty.add('map:' + id); this.dirty.add('infos');
    if (o.meta) this.setMeta(id, o.meta, o.like);
    if (o.pos) { this.pos.set(id, o.pos); this.relink(id); }
    return id;
  }
  // ----- mappa eliminata: sparisce da elenco, piano, dati del gioco e Pokémon selvatici; restituisce come rimetterla
  deleteMap(id) {
    const map = this.maps.get(id), mk = 'map:' + id, was = { infos: this.infos.h.slice(), tree: this.treeState(), meta: this.meta && this.meta.h.slice(), enc: this.enc && this.enc.h.slice(), conns: this.conns, pos: new Map(this.pos), maps: new Map(this.maps), dirty: this.dirty.has(mk), edit: !!this.metaEdits && this.metaEdits.has(id) };
    const up = this.parent(id), mine = e => +String(e[0].n).split('_')[0] === id;
    for (const [k, v] of this.infos.h) if (k.v !== id && RM.num(RM.get(v, '@parent_id')) === id) RM.set(v, '@parent_id', RM.int(up));
    this.infos.h = this.infos.h.filter(e => e[0].v !== id); this.dirty.add('infos'); this.maps.delete(id); this.pos.delete(id); this.dirty.delete(mk); this.removed.add(id);
    if (this.conns.some(c => c[0] === id || c[3] === id)) { this.conns = this.conns.filter(c => c[0] !== id && c[3] !== id); this.dirty.add('conns'); }
    if (this.metaOf(id)) { this.meta.h = this.meta.h.filter(e => e[0].v !== id); if (this.metaEdits) this.metaEdits.delete(id); this.dirty.add('meta'); }
    if (this.enc && this.enc.h.some(mine)) { this.enc.h = this.enc.h.filter(e => !mine(e)); this.dirty.add('enc'); }
    return () => { this.infos.h = was.infos; this.setTree(was.tree); if (was.meta) this.meta.h = was.meta; if (was.enc) this.enc.h = was.enc; this.conns = was.conns; this.pos = was.pos; this.maps = was.maps; this.removed.delete(id); if (was.dirty) this.dirty.add(mk); if (was.edit) (this.metaEdits ||= new Set()).add(id); return map; };
  }
  encText() { const old = this.orig.get('PBS/encounters.txt'); if (!old) return null; const s = unutf.decode(old), bom = old[0] === 0xef && old[1] === 0xbb ? '\ufeff' : ''; return bom + dropSections(s.split(/\r?\n/), this.removed).join(s.includes('\r\n') ? '\r\n' : '\n'); }
  async usesOf(id) { // dove il gioco nomina questa mappa. stop: non si può eliminare; warn: da sapere prima
    const stop = [], warn = [], obj = async (p, f) => { const b = await this.disk.tryRead(p); if (b) try { return f(RM.parse(b)); } catch (e) { console.warn(p, e.message); } };
    if (await obj('Data/System.rxdata', o => RM.num(RM.get(o, '@start_map_id'))) === id) stop.push('il gioco comincia qui');
    if (await obj('Data/metadata.dat', o => o.h.some(e => (RM.js(RM.get(e[1], '@home')) || [])[0] === id))) stop.push('è la casa dove si torna dopo una sconfitta');
    const from = [...this.maps.values()].filter(m => m.id !== id && this.transfersTo(id, m)).map(m => this.name(m.id)); if (from.length) warn.push(`Ci sono porte o passaggi che portano qui da: ${from.join(', ')}. Vanno tolti, altrimenti il gioco si blocca quando li usi.`);
    const near = [...new Set(this.conns.filter(c => c[0] === id || c[3] === id).map(c => this.name(c[0] === id ? c[3] : c[0])))]; if (near.length) warn.push(`È collegata a: ${near.join(', ')}. Da quel lato non si passerà più.`);
    const t = await this.disk.tryRead('PBS/town_map.txt'); if (t && unutf.decode(t).split(/\r?\n/).some(l => /^Point\s*=/.test(l) && +l.split(',')[4] === id)) warn.push('È una meta del Volo nella mappa della regione.');
    const re = new RegExp(`(^|[^\\w.])${id}\\s*=>`, 'm'), seen = [];
    try { for await (const [n, h] of (await this.disk.dir(['Plugins'])).entries()) if (h.kind === 'directory' && n.startsWith('Muia')) for (const f of await this.disk.list('Plugins/' + n)) if (f.endsWith('.rb') && re.test(unutf.decode(await this.disk.read(`Plugins/${n}/${f}`)).replace(/#.*$/gm, ''))) { seen.push(n); break; } } catch (e) { if (e.name !== 'NotFoundError') throw e; }
    if (seen.length) warn.push(`Il suo numero compare negli script: ${seen.join(', ')}.`);
    return { stop, warn };
  }
  transfersTo(id, only) { // passaggi (comando 201) che portano in questa mappa
    let n = 0; for (const m of only ? [only] : this.maps.values()) for (const e of m.events) for (const p of RM.get(e.node, '@pages').a) for (const c of RM.get(p, '@list').a) if (RM.num(RM.get(c, '@code')) === 201) { const q = RM.get(c, '@parameters').a; if (RM.num(q[0]) === 0 && RM.num(q[1]) === id) n++; }
    return n;
  }

  // ----- salvataggio
  pending() {
    const f = new Map(), D = this.dirty;
    for (const d of D) if (d.startsWith('map:')) { const id = +d.slice(4); f.set(mapFile(id), this.maps.get(id).bytes()); }
    if (D.has('infos')) f.set('Data/MapInfos.rxdata', RM.dump(this.infos));
    if (D.has('conns')) { f.set('PBS/map_connections.txt', utf.encode(this.connText())); f.set('Data/map_connections.dat', this.connBytes()); }
    if (D.has('meta')) { const t = this.metaText(); if (t !== null) f.set('PBS/map_metadata.txt', utf.encode(t)); f.set('Data/map_metadata.dat', RM.dump(this.meta)); }
    if (D.has('enc')) { const t = this.encText(); if (t !== null) f.set('PBS/encounters.txt', utf.encode(t)); f.set('Data/encounters.dat', RM.dump(this.enc)); }
    if (D.has('tilesets')) { for (const [p, b] of this.newFiles) f.set(p, b); f.set('Data/Tilesets.rxdata', RM.dump(this.tsNode)); }
    for (const [p, b] of f) if (sameBytes(b, this.orig.get(p))) f.delete(p);
    for (const id of this.removed) if (this.orig.has(mapFile(id))) f.set(mapFile(id), null); // null = file da togliere, per ultimo
    return f;
  }
  async save(confirmChanged) {
    const f = this.pending(), changed = [];
    for (const p of f.keys()) { const now = await this.disk.tryRead(p), was = this.orig.get(p); if (now ? !was || !sameBytes(now, was) : !!was && f.get(p) !== null) changed.push(p); }
    if (changed.length && !await confirmChanged(changed)) return null;
    const d = new Date(), z = n => String(n).padStart(2, '0'), stamp = `${d.getFullYear()}-${z(d.getMonth() + 1)}-${z(d.getDate())}_${z(d.getHours())}${z(d.getMinutes())}${z(d.getSeconds())}`;
    for (const p of f.keys()) { const now = await this.disk.tryRead(p); if (now) await this.disk.write(`Copie_Editor/${stamp}/${p.split('/').pop()}.bak`, now); }
    for (const [p, b] of f) { if (b === null) { if (await this.disk.tryRead(p)) await this.disk.remove(p); this.orig.delete(p); continue; } await this.disk.write(p, b); if (!sameBytes(await this.disk.read(p), b)) throw new Error('Il file ' + p + ' non è stato scritto bene'); this.orig.set(p, b); }
    this.dirty.clear(); this.newFiles.clear(); this.removed.clear(); this.metaEdits = null; return [...f.keys()];
  }
}
if (typeof module !== 'undefined') module.exports = { GameMap, Project, Disk, AT_IDX, AT_PAT, isAuto, autoBase };
