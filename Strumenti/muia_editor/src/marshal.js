// Lettore/scrittore del formato Ruby Marshal 4.8 (.rxdata / .dat).
// Conserva simboli, riferimenti e codifiche: leggere e riscrivere dà gli stessi byte.
const RM = (() => {
  const latin = b => { let s = ''; for (let i = 0; i < b.length; i++) s += String.fromCharCode(b[i]); return s; };
  const unlatin = s => Uint8Array.from(s, c => c.charCodeAt(0));
  const enc = new TextEncoder(), dec = new TextDecoder('utf-8');
  const NIL = { t: 'nil' }, TRUE = { t: 'true' }, FALSE = { t: 'false' };

  function parse(buf) {
    let p = 2; const syms = [], objs = [];
    if (buf[0] !== 4 || buf[1] !== 8) throw new Error('Non è un file di RPG Maker XP');
    const byte = () => { if (p >= buf.length) throw new Error('File troncato'); return buf[p++]; };
    const long = () => {
      let c = byte(); if (c > 127) c -= 256;
      if (c === 0) return 0;
      if (c > 4) return c - 5;
      if (c < -4) return c + 5;
      const n = Math.abs(c); let v = c > 0 ? 0 : -1;
      for (let i = 0; i < n; i++) { v &= ~(0xff << (8 * i)); v |= byte() << (8 * i); }
      return c > 0 ? v >>> 0 : v;
    };
    const bytes = () => { const n = long(); if (p + n > buf.length) throw new Error('File troncato'); const b = buf.slice(p, p + n); p += n; return b; };
    const sym = () => {
      const c = byte();
      if (c === 0x3a) { const s = { t: 'sym', n: latin(bytes()) }; syms.push(s); return s; }
      if (c === 0x3b) return syms[long()];
      if (c === 0x49) { byte(); const s = { t: 'sym', n: latin(bytes()) }; syms.push(s); s.iv = pairs(); return s; }
      throw new Error('Simbolo non valido');
    };
    const pairs = () => { const n = long(), r = []; for (let i = 0; i < n; i++) { const k = sym(); r.push([k, value()]); } return r; };
    const reg = o => { objs.push(o); return o; };
    function value() {
      const c = String.fromCharCode(byte());
      switch (c) {
        case '0': return NIL; case 'T': return TRUE; case 'F': return FALSE;
        case 'i': return { t: 'i', v: long() };
        case ':': case ';': p--; return sym();
        case '@': return objs[long()];
        case 'I': {
          if (buf[p] === 0x3a) { p--; return sym(); }
          const o = value(); const iv = pairs(); if (o.t === 'u') o.iv = iv; else o.iv = iv; return o;
        }
        case 'e': case 'C': { const s = sym(); const o = value(); (o.pre ||= []).unshift([c, s]); return o; }
        case '"': return reg({ t: 'str', b: bytes() });
        case '/': { const o = reg({ t: 're', b: bytes() }); o.f = byte(); return o; }
        case 'f': return reg({ t: 'f', b: bytes() });
        case 'l': { const s = byte(), n = long(); const o = reg({ t: 'l', s, b: buf.slice(p, p + n * 2) }); p += n * 2; return o; }
        case 'c': case 'm': case 'M': return reg({ t: 'cls', k: c, b: bytes() });
        case '[': { const o = reg({ t: 'a', a: [] }); const n = long(); for (let i = 0; i < n; i++) o.a.push(value()); return o; }
        case '{': case '}': {
          const o = reg({ t: 'h', h: [] }); const n = long();
          for (let i = 0; i < n; i++) { const k = value(); o.h.push([k, value()]); }
          if (c === '}') o.def = value(); return o;
        }
        case 'o': { const cls = sym(); const o = reg({ t: 'o', cls }); o.v = pairs(); return o; }
        case 'S': { const cls = sym(); const o = reg({ t: 'S', cls }); o.v = pairs(); return o; }
        case 'u': { const cls = sym(); const o = { t: 'u', cls, b: bytes() }; o.late = true; return regLate(o); }
        case 'U': { const cls = sym(); const o = reg({ t: 'U', cls }); o.o = value(); return o; }
      }
      throw new Error('Tipo sconosciuto "' + c + '" a ' + p);
    }
    const regLate = o => reg(o);
    const r = value();
    if (p !== buf.length) throw new Error('Dati in più in fondo al file');
    return r;
  }

  function dump(root) {
    let out = new Uint8Array(1 << 16), p = 0; const syms = new Map(), objs = new Map();
    const need = n => { if (p + n > out.length) { const o = new Uint8Array(Math.max(out.length * 2, p + n)); o.set(out); out = o; } };
    const byte = b => { need(1); out[p++] = b; };
    const raw = b => { need(b.length); out.set(b, p); p += b.length; };
    const long = v => {
      if (v === 0) return byte(0);
      if (v > 0 && v < 123) return byte(v + 5);
      if (v < 0 && v > -124) return byte((v - 5) & 255);
      const b = []; let x = v;
      for (let i = 0; i < 4; i++) { b.push(x & 255); x = x >> 8; if (v > 0 && v > 0x7fffffff && i < 3) x &= 0xffffff; if (x === 0 || x === -1) break; }
      byte(v < 0 ? 256 - b.length : b.length); b.forEach(byte);
    };
    const bytes = b => { long(b.length); raw(b); };
    const sym = s => {
      if (syms.has(s.n)) { byte(0x3b); long(syms.get(s.n)); return; }
      if (s.iv) byte(0x49);
      byte(0x3a); bytes(unlatin(s.n)); syms.set(s.n, syms.size);
      if (s.iv) pairs(s.iv);
    };
    const pairs = v => { long(v.length); for (const [k, x] of v) { sym(k); val(x); } };
    const ch = c => byte(c.charCodeAt(0));
    function val(o) {
      switch (o.t) {
        case 'nil': return ch('0'); case 'true': return ch('T'); case 'false': return ch('F');
        case 'i': if (o.v > 0x3fffffff || o.v < -0x40000000) throw new Error('Numero troppo grande'); ch('i'); return long(o.v);
        case 'sym': return sym(o);
      }
      if (objs.has(o)) { ch('@'); return long(objs.get(o)); }
      objs.set(o, objs.size);
      if (o.iv) ch('I');
      if (o.pre) for (const [c, s] of o.pre) { ch(c); sym(s); }
      switch (o.t) {
        case 'str': ch('"'); bytes(o.b); break;
        case 're': ch('/'); bytes(o.b); byte(o.f); break;
        case 'f': ch('f'); bytes(o.b); break;
        case 'l': ch('l'); byte(o.s); long(o.b.length / 2); raw(o.b); break;
        case 'cls': ch(o.k); bytes(o.b); break;
        case 'a': ch('['); long(o.a.length); o.a.forEach(val); break;
        case 'h': ch(o.def ? '}' : '{'); long(o.h.length); for (const [k, v] of o.h) { val(k); val(v); } if (o.def) val(o.def); break;
        case 'o': case 'S': ch(o.t); sym(o.cls); pairs(o.v); break;
        case 'u': ch('u'); sym(o.cls); bytes(o.b); break;
        case 'U': ch('U'); sym(o.cls); val(o.o); break;
        default: throw new Error('Nodo sconosciuto ' + o.t);
      }
      if (o.iv) pairs(o.iv);
    }
    byte(4); byte(8); val(root);
    return out.slice(0, p);
  }

  // ---- comodità
  const S = n => ({ t: 'sym', n }), int = v => ({ t: 'i', v }), bool = v => v ? TRUE : FALSE;
  const get = (o, k) => { const e = o.v.find(x => x[0].n === k); return e ? e[1] : NIL; };
  const set = (o, k, v) => { const e = o.v.find(x => x[0].n === k); if (e) e[1] = v; else o.v.push([S(k), v]); };
  const text = o => o && o.t === 'str' ? dec.decode(o.b) : '';
  // testo nuovo: stessa "etichetta" di codifica della stringa vecchia
  const str = (s, like) => { const r = { t: 'str', b: enc.encode(s) }; if (like && like.iv) r.iv = like.iv; return r; };
  const num = o => o && o.t === 'i' ? o.v : 0;
  const js = o => { // valore semplice da mostrare
    if (!o) return null;
    switch (o.t) { case 'nil': return null; case 'true': return true; case 'false': return false; case 'i': return o.v; case 'str': return text(o); case 'sym': return o.n; case 'a': return o.a.map(js); case 'f': return parseFloat(latin(o.b)); }
    return o;
  };
  const hget = (h, k) => { const e = h.h.find(x => x[0].t === 'i' && x[0].v === k); return e && e[1]; };
  const hset = (h, k, v) => { const e = h.h.find(x => x[0].t === 'i' && x[0].v === k); if (e) e[1] = v; else h.h.push([int(k), v]); };
  function clone(o, m = new Map()) {
    if (!o || typeof o !== 'object' || o === NIL || o === TRUE || o === FALSE) return o;
    if (o instanceof Uint8Array) return o.slice();
    if (m.has(o)) return m.get(o);
    const r = Array.isArray(o) ? [] : {}; m.set(o, r);
    if (Array.isArray(o)) o.forEach(x => r.push(clone(x, m))); else for (const k in o) r[k] = clone(o[k], m);
    return r;
  }
  function table(o) {
    const d = new DataView(o.b.buffer, o.b.byteOffset, o.b.byteLength), n = d.getInt32(16, true);
    const a = new Int16Array(n); for (let i = 0; i < n; i++) a[i] = d.getInt16(20 + i * 2, true);
    return { dim: d.getInt32(0, true), x: d.getInt32(4, true), y: d.getInt32(8, true), z: d.getInt32(12, true), a };
  }
  function tableBytes(t) {
    const b = new Uint8Array(20 + t.a.length * 2), d = new DataView(b.buffer);
    [t.dim, t.x, t.y, t.z, t.a.length].forEach((v, i) => d.setInt32(i * 4, v, true));
    for (let i = 0; i < t.a.length; i++) d.setInt16(20 + i * 2, t.a[i], true);
    return b;
  }
  return { parse, dump, S, int, bool, get, set, text, str, num, js, hget, hset, clone, table, tableBytes, NIL, TRUE, FALSE };
})();
if (typeof module !== 'undefined') module.exports = RM;
