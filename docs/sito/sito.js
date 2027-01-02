{
const $ = (s, r = document) => r.querySelector(s), $$ = (s, r = document) => [...r.querySelectorAll(s)];
const esc = s => String(s).replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);
const lim = (v, a, b) => Math.max(a, Math.min(b, v));
const mix = (a, b, t) => a + (b - a) * t;
const tratto = (p, a, b) => { const t = lim((p - a) / (b - a), 0, 1); return t * t * (3 - 2 * t); };
const calmo = matchMedia('(prefers-reduced-motion: reduce)').matches;
const html = document.documentElement, con = $('#console'), lcd = $('#dentro'), video = $('#trailer video'), film = $('#apertura'), rapporto = $('#rapporto'), tela3d = $('#tela3d'), cart = $('#cartuccia');

/* ---------- impostazioni salvate nel browser ---------- */
const COLORI = ['#2b4fb3', '#d8432b', '#f0b92f', '#3b9a4a', '#25a0c9', '#6b43b8', '#ee6fa6', '#c9ced8', '#262932'];
const BASE = { lingua: 'vec', triestino: 1, scocca: COLORI[0], tasti: COLORI[2], schedina: COLORI[2], forma: 'auto', suono: 3, luce: 0, pezzi: { v: {}, o: {} }, bozza: {} };
let S = structuredClone(BASE);
try {
  const prima = JSON.parse(localStorage.getItem('muia-sito') || '{}');
  if (!prima.triestino && prima.lingua === 'it') delete prima.lingua;   // fino alla 2.67 si partiva in italiano: una volta sola si passa al triestino, poi vale la scelta
  S = { ...S, ...prima, triestino: 1 };
} catch {}
if ('suoni' in S) { if (!S.suoni) S.suono = 0; delete S.suoni; }   // prima della 2.49 i suoni erano solo accesi o spenti
if (![0, 1, 2, 3].includes(S.suono)) S.suono = 3;
const chiesta = new URLSearchParams(location.search).get('lingua');
if (TESTI[chiesta]) S.lingua = chiesta;
if (!TESTI[S.lingua]) S.lingua = BASE.lingua;
const conto = window.MuiaAccount;     // account e partita online (account.js)
const salva = () => { try { localStorage.setItem('muia-sito', JSON.stringify(S)); } catch {} conto.cambiate(); };
const T = () => TESTI[S.lingua];
const chiaro = c => { const n = parseInt(c.slice(1), 16); return (n >> 16) * .3 + (n >> 8 & 255) * .59 + (n & 255) * .11 > 140; };
function vesti() {
  const st = html.style;
  st.setProperty('--scocca', S.scocca); st.setProperty('--tasti', S.tasti); st.setProperty('--schedina', S.schedina);
  st.setProperty('--scritta-scocca', chiaro(S.scocca) ? '#1c2438' : '#fff');
  st.setProperty('--scritta-tasti', chiaro(S.tasti) ? '#20242e' : '#fff');
}
function scritte() {
  const t = T();
  html.lang = S.lingua === 'en' ? 'en' : 'it';
  $('#invito span').textContent = matchMedia('(pointer: coarse)').matches ? t.scorri : t.spazio;
  $('#accendi').innerHTML = t.accendi; for (const [e, x] of [[$('.via', rapporto), t.rp.chiudi], [rapporto, t.rp.titolo]]) e.setAttribute('aria-label', x); $('#chiudi').title = t.chiudi; $('#chiudi').setAttribute('aria-label', t.chiudi);
  servizio(); $('#fatto').textContent = t.fatto; $('#azzera').textContent = t.reset;
  $('#attrezzi output').textContent = t.parti[scelta];
  $$('#tasti button').forEach(b => b.setAttribute('aria-label', { su: '▲', giu: '▼', sx: '◀', dx: '▶' }[b.dataset.k] || b.textContent));
}

/* ---------- pulsantini: suoni, luminosità, schermo intero ---------- */
const BUIO = [0, .28, .52, .72], VOLUME = [0, .16, .42, 1];   // suono: 3 forte, 2 medio, 1 piano, 0 spento
function servizio() {
  const t = T(), n = t.servizio, dai = (id, x) => { const b = $(id); b.title = x; b.setAttribute('aria-label', x); };
  dai('#esci', t.esci); dai('#sposta', t.modifica); dai('#suono', `${n.suono}: ${n.livelli[S.suono]}`); dai('#luce', n.luce); dai('#intero', dito.matches ? n.ruota : n.intero); dai('#riduci', n.riduci);
  $('#suono').dataset.livello = S.suono; $('#suono').classList.toggle('muto', !S.suono); $('#buio').style.opacity = BUIO[S.luce] || 0;
  if (vista === 'gioco') motore()?.volume(VOLUME[S.suono]);
}
let spegniTacche = 0;
function tacche(accese, quante, nome) {      // la barretta che compare sullo schermo per suono e luminosità
  $$('#tacche i').forEach((e, i) => { e.hidden = i >= quante; e.classList.toggle('si', i < accese); });
  $('#tacche b').textContent = nome; $('#tacche').classList.add('su');
  clearTimeout(spegniTacche); spegniTacche = setTimeout(() => $('#tacche').classList.remove('su'), 1100);
}
$('#luce').onclick = () => {
  S.luce = (S.luce + 1) % 4; salva(); servizio(); bip(600 - S.luce * 60);
  tacche(4 - S.luce, 4, T().servizio.luce);
};
$('#suono').onclick = () => {               // forte, medio, piano, spento
  S.suono = (S.suono + 3) % 4; salva(); servizio(); bip(740);
  tacche(S.suono, 3, $('#suono').title); if (vista === 'impostazioni') rifai();
};

/* ---------- suoni ---------- */
let audio;
function bip(f = 660, d = .06, tipo = 'square') {
  if (!S.suono) return;
  try {
    audio ||= new AudioContext(); audio.resume();
    const o = audio.createOscillator(), g = audio.createGain(), n = audio.currentTime;
    o.type = tipo; o.frequency.value = f; g.gain.setValueAtTime(.035 * VOLUME[S.suono], n); g.gain.exponentialRampToValueAtTime(.0001, n + d);
    o.connect(g).connect(audio.destination); o.start(n); o.stop(n + d);
  } catch {}
}

/* ---------- dove stanno i pezzi ---------- */
const PARTI = ['schermo', 'croce', 'a', 'b', 'select', 'start', 'marchio', 'griglia', 'griglia2'];
const EL = { schermo: $('#schermo'), croce: $('#croce'), a: $('#tasto-a'), b: $('#tasto-b'), select: $('#tasto-select'), start: $('#tasto-start'), marchio: $('#marchio'), griglia: $('#griglia'), griglia2: $('#griglia2') };
const FORI = ['griglia', 'griglia2'], SECONDE = ['marchio', ...FORI];   // la grafica che si sposta da sola se un tasto la copre
const vive = o => o === 'v' ? PARTI.filter(p => p !== 'griglia2') : PARTI;   // un altoparlante in verticale, due in orizzontale
let pieno = false, gira = 0, scalaGiro = 1;   // pieno: solo lo schermo; gira: gradi della console (90 sul telefono in piedi)
const bordo = () => orient === 'v' ? .016 : .044;   // cornice nera attorno al gioco: in verticale è un filo, così il gioco è più grande
const altezza = (p, w) => p === 'schermo' ? pieno ? w * .75 : w * (.75 + .5 * bordo()) : p === 'select' || p === 'start' ? w * .36 : p === 'marchio' ? w * .86 : p.startsWith('griglia') ? w * (orient === 'v' ? .92 : .74) : w;
let W = 0, H = 0, orient = 'v', modo = 'menu', box = {}, parti = {}, scelta = 'schermo', anim = null;

const dito = matchMedia('(pointer: coarse)');
let ruotata = false;                 // sul telefono la gira solo il pulsante ruota
const versoGioco = () => dito.matches && ruotata ? 'o' : S.forma === 'auto' ? (innerWidth > innerHeight * 1.05 ? 'o' : 'v') : S.forma;
const girata = o => o === 'o' && dito.matches && innerHeight > innerWidth;   // telefono in piedi: la console si mette di traverso
function spazio(o) {                 // finestra vista dalla console, già girata se serve
  const g = girata(o);
  return g ? { w: innerHeight, h: innerWidth, m: Math.max(tetto, 4) } : { w: innerWidth, h: innerHeight, m: 4 };
}
function posti(o, dove) { const ora = orient; orient = o; try { return calcola(o, dove); } finally { orient = ora; } }
function calcola(o, dove) {            // dove: 'menu' (tra le fasce della pagina) o 'gioca' (un po' più grande, stessa forma)
  const gioca = dove === 'gioca', P = {}, F = gioca ? spazio(o) : { w: W, h: H, m: 0 };
  let b;
  if (gioca && pieno) {
    b = { x: 0, y: 0, w: F.w, h: F.h }; P.schermo = { x: F.w / 2, y: F.h / 2, w: Math.min(F.w, F.h * 4 / 3) };
    for (const p of PARTI.slice(1)) P[p] = { x: 0, y: 0, w: 60 };
    return { box: b, parti: P };
  }
  if (o === 'v') {
    // sul telefono, mentre si gioca, scocca e gioco prendono tutta la larghezza; se la finestra è bassa si stringono per lasciare posto ai tasti
    const tel = gioca && dito.matches, menu = Math.min(W - 20, (H - 40) / 1.88, 620), bw = tel ? Math.min(F.w, (F.h - 12) / 1.5) : gioca ? Math.min(F.w - 8, (F.h - 24) / 1.88, menu * 1.12) : menu;
    b = { w: bw, h: tel ? Math.min(F.h - 12, bw * 1.95) : bw * 1.88 };
    b.x = (F.w - b.w) / 2; b.y = (F.h - b.h) / 2 - (gioca ? 0 : 4);
    const { w, h } = b, k = Math.min(w, h * .62), sw = tel ? w : w * .93, sh = altezza('schermo', sw), sotto = tel ? w * .045 + sh : w * .7448;
    P.schermo = { x: w / 2, y: sotto - sh / 2, w: sw };
    const y0 = sotto + w * .075 + k * .06, bh = h - y0, c = w / 2, m = Math.min(k, bh * 1.02);
    P.croce = { x: c - k * .26, y: y0 + bh * .37, w: m * .4 };
    P.a = { x: c + k * .36, y: y0 + bh * .28, w: m * .2 };
    P.b = { x: c + k * .15, y: y0 + bh * .44, w: m * .2 };
    P.select = { x: c - k * .13, y: y0 + bh * .82, w: m * .18 };
    P.start = { x: c + k * .13, y: y0 + bh * .82, w: m * .18 };
    P.marchio = { x: w * .15, y: h * .885, w: w * .145 };
    P.griglia = { x: w * .845, y: h - Math.min(w * .15, (h - piegaDi(P.schermo, b)[1]) * .2) - w * .012, w: 88 * lim(w * .0021, .6, 1.05) }; P.griglia2 = { ...P.griglia };
  } else {
    const tel = gioca && dito.matches, menu = Math.min(W - 24, (H - 64) * 1.95, 1240);
    if (tel) { const bh = Math.min(F.h - 16, (F.w - 2 * F.m) / 1.6), bw = Math.min(F.w - 2 * F.m, bh * 2.3); b = { w: bw, h: bh }; }   // sul telefono si adatta a tutto lo schermo
    else { const bw = gioca ? Math.min(F.w - 12, (F.h - 34) * 1.95, menu * 1.1) : menu; b = { w: bw, h: bw / 1.95 }; }
    b.x = (F.w - b.w) / 2; b.y = (F.h - b.h) / 2 + (gioca ? b.h * .008 : 8);
    const { w, h } = b, sw = Math.min(h * .84 / .772, w * .62), sh = altezza('schermo', sw);
    P.schermo = { x: w / 2, y: h * .47, w: sw };
    const l = (w - sw) / 2, m = Math.min(l * .7, h * .36, 250), t = Math.min(l * .34, h * .19, 112), q = Math.min(l * .5, 205);
    P.croce = { x: l - q, y: h * .4, w: m };
    P.a = { x: w - l + q + t * .56, y: h * .34, w: t };
    P.b = { x: w - l + q - t * .56, y: h * .46, w: t };
    const pw = Math.min(l * .3, 80);
    P.select = { x: l - q - pw * .62, y: h * .675, w: pw };
    P.start = { x: l - q + pw * .62, y: h * .675, w: pw };
    P.marchio = { x: w - l / 2, y: h * .145, w: Math.min(h * .115, l * .3) };
    P.griglia = { x: w - l / 2, y: h * .845, w: Math.min(88 * lim(w / 1200, .7, 1.1), l * .5) }; P.griglia2 = { ...P.griglia, x: l / 2 };
  }
  const mio = gioca || acceso;          // da accesa la console tiene i tasti dove li ha messi chi gioca, anche nel menu
  if (mio) for (const p of vive(o)) {
    const m = S.pezzi[o]?.[p];
    if (m) { P[p] = { x: m.x * b.w, y: m.y * b.h, w: P[p].w * m.s }; contieni(p, P[p], b); }
  }
  if (mio) faiPosto(P, b, o, structuredClone(P));
  return { box: b, parti: P };
}
function piegaDi(s, b) {             // la cerniera sta sotto allo schermo, o sopra se lo si porta in basso: [inizio, metà, altezza]
  const ch = lim(b.w * .06, 18, 30), m = altezza('schermo', s.w) / 2, sotto = s.y + m + b.w * .028, y = sotto + ch < b.h * .74 ? sotto : Math.max(ch, s.y - m - b.w * .028 - ch);
  return [y, y + ch / 2, ch];
}
function postoServizio(s, b, o) {    // i tre pulsantini: dove stanno e quanto sono grandi
  const v = o === 'v', d = v ? b.w * .058 : lim(b.h * .05, 19, 36);
  return { x: v ? b.w / 2 : s.x, y: v ? piegaDi(s, b)[1] + b.w * .092 : Math.min(b.h - d * .75, (s.y + altezza('schermo', s.w) / 2 + b.h) / 2), d };
}
/* logo e fori ci sono sempre: se un tasto finisce lì sopra si spostano da soli nel posto libero più vicino, a meno che non li abbia messi lì chi gioca */
function faiPosto(P, b, o, casa, tranne) {
  const se = postoServizio(P.schermo, b, o), ce = piegaDi(P.schermo, b), fermi = [[se.x, se.y, se.d * 5, se.d * 1.3]];
  if (o === 'v') fermi.push([b.w / 2, ce[1], b.w, ce[2]]);
  const mossa = p => SECONDE.includes(p) && p !== tranne && !S.pezzi[o]?.[p], qui = vive(o);
  for (const p of qui) if (!mossa(p)) fermi.push([P[p].x, P[p].y, P[p].w, altezza(p, P[p].w) * (p === 'select' || p === 'start' ? 1.7 : 1)]);
  for (const p of qui) if (mossa(p)) {
    const z = casa[p]; let meglio = null;
    for (const k of [1, .82, .66]) {
      const w = z.w * k, h = altezza(p, w), sopra = (x, y) => fermi.reduce((a, f) => a + Math.max(0, (w + f[2]) / 2 + 5 - Math.abs(x - f[0])) * Math.max(0, (h + f[3]) / 2 + 5 - Math.abs(y - f[1])), 0);
      const prova = (x, y) => { const c = sopra(x, y) * 1e4 + Math.hypot(x - z.x, y - z.y); if (!meglio || c < meglio.c - .01) meglio = { c, x, y, w }; };
      prova(z.x, z.y);
      if (meglio.c > 1) { const m = b.w * .05, n = b.w * .022; for (let x = m + w / 2; x <= b.w - m - w / 2; x += n) for (let y = m + h / 2; y <= b.h - m - h / 2; y += n) prova(x, y); }
      if (meglio.c < 1e4) break;
    }
    P[p] = { x: meglio.x, y: meglio.y, w: meglio.w }; fermi.push([meglio.x, meglio.y, meglio.w, altezza(p, meglio.w)]);
  }
}
function contieni(p, r, b) {
  r.w = lim(r.w, p === 'schermo' ? 180 : p === 'select' || p === 'start' ? 40 : SECONDE.includes(p) ? 26 : 44, Math.min(p === 'schermo' ? b.w : b.w - 4, p === 'schermo' ? (b.h - 4) / .772 : Math.min(b.w, b.h) * .7));
  const h = altezza(p, r.w), m = p === 'schermo' ? 0 : 2;
  r.x = lim(r.x, r.w / 2 + m, b.w - r.w / 2 - m); r.y = lim(r.y, h / 2 + 2, b.h - h / 2 - 2);
}
const pos = (el, x, y, w, h) => { el.style.transform = `translate(${x}px, ${y}px)`; el.style.width = w + 'px'; if (h != null) el.style.height = h + 'px'; };

function disegna() {                 // mette giù la scocca attorno ai pezzi, ovunque siano
  const { w, h } = box, v = orient === 'v', s = parti.schermo, sh = altezza('schermo', s.w);
  EL.schermo.style.padding = pieno ? 0 : s.w * bordo() + 'px'; con.style.setProperty('--larga', w + 'px');
  con.style.width = w + 'px'; con.style.height = h + 'px';
  con.style.setProperty('--r', lim(w * (v ? .06 : .02), 14, 34) + 'px');
  $('#tasti').style.width = w + 'px';
  for (const p of PARTI) { const r = parti[p], e = EL[p], a = altezza(p, r.w); e.style.width = r.w + 'px'; e.style.height = a + 'px'; e.style.left = r.x - r.w / 2 + 'px'; e.style.top = r.y - a / 2 + 'px'; }
  for (const p of ['a', 'b']) $('button', EL[p]).style.fontSize = parti[p].w * .38 + 'px';
  let piega = h;
  if (v) {                           // la cerniera segue lo schermo: sotto, o sopra se lo si porta in basso
    const [y, , ch] = piegaDi(s, box); piega = y;
    const ce = $('#cerniera'); ce.style.cssText = `left:${w * .03}px;width:${w * .94}px;top:${piega}px;height:${ch}px`;
    $('#base').style.cssText = `left:0;width:${w}px;top:${piega + ch / 2}px;height:${h - piega - ch / 2}px`;
    $('#dorso').style.cssText = `top:${piega + ch / 2}px;height:${h - piega - ch / 2}px`; aperto = -1;
    piega += ch / 2;
    for (const [q, l] of [['l', -5], ['r', w * .82 + 5]]) $('#spalla-' + q).style.cssText = `left:${l}px;width:${w * .18}px;top:${piega + 2}px;height:${ch * 1.2}px`;
  } else for (const [q, l] of [['l', w * .003], ['r', w * .757]]) $('#spalla-' + q).style.cssText = `left:${l}px;width:${w * .24}px;top:${-h * .022}px;height:${h * .3}px`;
  const co = $('#coperchio'); co.style.width = w + 'px'; co.style.height = piega + 'px';
  const { x: sx, y: sy, d } = postoServizio(s, box, orient);
  $('#servizio').style.cssText = `left:${sx}px;top:${sy}px;--d:${d}px;--passo:${d * (v ? .72 : .95)}px`;
  for (const p of FORI) $('.fori', EL[p]).style.scale = parti[p].w / 88;
  // la conca che tiene insieme A e B, finché stanno vicini
  const a = parti.a, b = parti.b, dx = a.x - b.x, dy = a.y - b.y, l = Math.hypot(dx, dy), t = Math.max(a.w, b.w) * 1.42, c = $('#vasca');
  c.hidden = l > t * 1.6 || l < t * .4;
  c.style.cssText = `left:${(a.x + b.x - l - t) / 2}px;top:${(a.y + b.y - t) / 2}px;width:${l + t}px;height:${t}px;rotate:${Math.atan2(dy, dx)}rad`;
  for (const p of PARTI.slice(1)) {
    const r = parti[p], a = altezza(p, r.w);
    EL[p].classList.toggle('sopra', Math.abs(r.x - s.x) < (r.w + s.w) / 2 - 8 && Math.abs(r.y - s.y) < (a + sh) / 2 - 8);
  }
}
let tetto = 0;
function misura() {
  const so = $('#sonda'), cs = getComputedStyle(so);
  W = html.clientWidth; H = so.offsetHeight || innerHeight; tetto = parseFloat(cs.paddingTop) || 0;
  orient = modo === 'gioca' ? versoGioco() : S.forma === 'auto' ? (innerWidth > innerHeight * 1.05 ? 'o' : 'v') : S.forma;
  con.classList.toggle('oriz', orient === 'o');
  $('#spazio').style.height = H * 6.75 + 'px';
  basi(); Console3D.carica?.(orient, () => scena());
  if (!anim) { const q = posti(orient, modo); box = q.box; parti = q.parti; gira = modo === 'gioca' && girata(orient) ? 90 : 0; scalaGiro = 1; disegna(); }
  const s = parti.schermo, sw = s.w * (1 - 2 * bordo()); Object.assign($('#accendi').style, { width: sw + 'px', height: sw * .75 + 'px', fontSize: Math.max(15, sw * .075) + 'px' });
  scena();
}

/* ---------- lo scroll: logo, cartuccia, console ---------- */
let acceso = false, avviso = 0;
const palco = $('#palco'), quanto = () => lim(scrollY / Math.max(1, html.scrollHeight - palco.offsetHeight), 0, 1);
let qui = 0, base = {};
/* anteprima per i beta tester: con false spariscono scritta, introduzione e modulo delle segnalazioni, e il menu riparte da Gioca */
const BETA = true;
const SEGNALAZIONI = true;           // true quando su Supabase c'è la tabella "segnalazioni" (docs/SUPABASE.md): accende il modulo in Supporta
const SCRITTA = '<svg class="scritta-beta" viewBox="0 0 1100 844" aria-hidden="true"><text x="550" y="852" text-anchor="middle" textLength="290">BETA</text></svg>';
if (BETA) $('.logo.sopra', film).innerHTML = SCRITTA;
const logo = $('.logo', film), logo2 = $('.logo.sopra', film), scrittaBeta = $('.scritta-beta', film), fondale = $('.fondale', film), etich = $('.etichetta', film), [lMuia, lPoke, lCaput] = $$('.logo > img', film), alone = $('.alone'), lustro = $('.lustro');
const ZL = .2, FERMO = .932;         // la prima parte dello scroll è il logo; a FERMO la console è pronta, spenta
/* il logo: tre colpi (Pokémon, Muia, Caput Mundi), poi un riflesso. l va da 0 a 1 */
const COLPI = BETA ? [.18, .35, .52, .66] : [.2, .4, .6], VOLO = .15;
const scossa = q => q <= 0 ? 0 : Math.sin(q * 28) * Math.exp(-q * 17);   // il rimbalzo dopo un colpo
function animaLogo(l) {
  const h = base.lw * 844 / 1100, pezzo = (e, n, da, y0, giro) => {
    const k = lim((l - COLPI[n] + VOLO) / VOLO, 0, 1), c = k * k * k;
    let s = mix(da, 1, c) - .07 * scossa(l - COLPI[n]), y = mix(y0 * h, 0, c);
    for (let i = n + 1; i < COLPI.length; i++) { const q = scossa(l - COLPI[i]); s -= .022 * q; y += (n - i) * -.006 * h * q; }   // chi c'è già sente i colpi dopo
    e.style.opacity = lim(k * 2.4, 0, 1);
    e.style.transform = `translate(0, ${y}px) rotate(${mix(giro, 0, c)}deg) scale(${s})`;
  };
  pezzo(lPoke, 0, 2.3, -.5, -7); pezzo(lMuia, 1, 2.9, 0, 0); pezzo(lCaput, 2, 2.3, .5, 5); if (scrittaBeta) pezzo(scrittaBeta, 3, 2.6, 0, 0);
  const q = lim((l - COLPI[1]) / .3, 0, 1); alone.style.opacity = q > 0 ? (1 - q) ** 2 : 0; alone.style.transform = `scale(${.7 + .5 * q})`;
  const r = lim((l - .68) / .24, 0, 1), si = r > 0 && r < 1; lustro.style.display = si ? 'block' : 'none'; if (si) lustro.firstChild.style.transform = `translateX(${mix(-110, 300, r)}%) skewX(-16deg)`;
  return COLPI.reduce((a, c) => a + scossa(l - c), 0);
}
function basi() {                    // misure fisse: con lo scroll cambiano solo posizione e scala, così resta fluido
  const HL = palco.offsetHeight, cw = Math.min(W * .84, H * .8), lw = Math.min(W * .92, H * .84 * 1100 / 844, 1150);
  base = { HL, cw, lw };              // lw: il logo grande dell'apertura
  cart.style.width = cw + 'px'; cart.style.height = cw * .6 + 'px';
  film.style.width = W + 'px'; film.style.height = HL + 'px';
  const metti = (e, w, h) => Object.assign(e.style, { width: w + 'px', height: h + 'px', left: (W - w) / 2 + 'px', top: (HL - h) / 2 + 'px' });
  const fw = base.fw = Math.max(W, HL * 1150 / 600), iw = base.iw = cw * 314 / 420;
  metti(fondale, fw, fw * 600 / 1150); metti(logo, lw, lw * 844 / 1100); metti(logo2, lw, lw * 844 / 1100); metti(etich, iw, iw * 600 / 1150);
}
let aperto = -1;
function sportello(d) {              // 0 chiuso, 1 aperto: si muove solo lui, la scocca resta ferma
  if (d === aperto) return; aperto = d;
  const f = $('#fronte'), r = $('#dorso'), su = d >= .5;
  f.style.visibility = su ? 'visible' : 'hidden'; r.style.visibility = su ? 'hidden' : 'visible';
  if (su) f.style.transform = `perspective(2600px) rotateX(${-Math.acos(2 * d - 1)}rad)`;
  else r.style.transform = `perspective(2600px) rotateX(${Math.acos(1 - 2 * d)}rad)`;
  con.classList.toggle('chiuso', !su);
}
function ferma() {                   // console nel gioco: al centro della finestra, girata di traverso sul telefono in piedi
  if (!gira && scalaGiro === 1) con.style.transform = `translate(${box.x}px, ${box.y}px)`;
  else con.style.transform = `translate(${innerWidth / 2}px, ${innerHeight / 2}px) rotate(${gira}deg) scale(${scalaGiro}) translate(${-box.w / 2}px, ${-box.h / 2}px)`;
  const a = $('#attrezzi'), F = gira ? { w: innerHeight, h: innerWidth } : { w: innerWidth, h: innerHeight };
  a.style.transform = `translate(${innerWidth / 2}px, ${innerHeight / 2}px) rotate(${gira}deg) translate(${-a.offsetWidth / 2}px, ${orient === 'v' ? 14 - F.h / 2 + box.w * .3 : F.h / 2 - a.offsetHeight - 10}px)`;   // in verticale sta sopra allo schermo, così non copre i tasti
}
function scena() {
  if (modo === 'gioca' || anim) { ferma(); tela3d.style.visibility = 'hidden'; con.style.opacity = 1; sportello(1); $('#accendi').style.visibility = $('#invito').style.visibility = 'hidden'; return; }
  const L = calmo ? 1 : lim(qui / ZL, 0, 1), p = acceso && qui > .89 ? 1 : Math.max(0, (qui - ZL) / (1 - ZL)), v = orient === 'v', A = tratto(p, .03, .3), B = tratto(p, .33, .52), C = tratto(p, .53, .66), D = tratto(p, .68, .88), M = box;
  const HV = H, HL = base.HL, piega = $('#coperchio').offsetHeight;

  // console: arriva chiusa dall'alto (verticale) o da sotto (orizzontale), girando nello spazio; dal menu in poi resta ferma
  const attesa = v ? HV * .36 - piega - (M.h - piega) / 2 : HV * .46, fuori = v ? -M.h - 60 : HL + 60;
  const cy = mix(mix(fuori, attesa, B), M.y, D);
  // mentre arriva e si apre la disegna Console3D; appena è pronta la pagina prende il suo posto, uguale e ferma
  const giro = calmo ? 0 : 1 - tratto(p, .38, .6), apre = v && !calmo ? Math.sin(Math.PI * D) : 0, tre = Console3D.pronta(orient) && p < .905;
  con.style.transform = `translate(${M.x}px, ${cy}px)`;
  con.style.visibility = B > 0 ? 'visible' : 'hidden'; con.style.opacity = tre && p < .882 ? 0 : 1;
  const vista = v && !tre ? D : 1;          // finché si vede quella in 3D, questa sotto resta già aperta e ferma
  sportello(vista);
  $('#ombra').style.transform = v ? `scaleY(${mix((M.h - piega) / M.h, 1, lim(2 * vista - 1, 0, 1))})` : 'none';
  tela3d.style.visibility = tre && B > 0 ? 'visible' : 'hidden';
  if (tre && B > 0) {
    tela3d.style.opacity = 1 - tratto(p, .885, .905);
    Console3D.disegna({ forma: orient, x: M.x, y: cy, k: M.w / (v ? 400 : 1200), W, H: HL, gx: v ? 16 * giro + 22 * apre : -26 * giro, gy: (v ? -30 : 24) * giro - 15 * apre, d: v ? D : 1, viva: 1 - tratto(p, .8, .885),
      scocca: S.scocca, tasti: S.tasti, scrittaScocca: chiaro(S.scocca) ? '#1c2438' : '#ffffff', scrittaTasti: chiaro(S.tasti) ? '#20242e' : '#ffffff' });
  }

  // cartuccia: in verticale entra da sotto, capovolta come in quella vera
  const cw = mix(base.cw, v ? M.w * .66 : M.w * .29, B), ch = cw * .6;
  const fondo = tre && B > 0 && v ? Console3D.dove(200, 752, -20)[1] : cy + M.h;
  const finale = v ? fondo - ch + 13 : cy - 15, fermo = v ? HV * .7 : HV * .44 - ch - 6;
  const y = mix(mix((HV - ch) / 2, fermo, B), finale, C), x = (W - cw) / 2;
  cart.style.transform = `translate(${x}px, ${y}px) scale(${cw / base.cw})`; cart.style.opacity = tratto(p, .16, .27); cart.classList.toggle('gira', v);
  if (modo === 'menu') cart.style.visibility = film.style.visibility = 'visible';

  // il logo: prima a tutta finestra, poi rimpicciolisce fino a diventare l'etichetta
  const lw = cw * 314 / 420, lh = ch * 164 / 252, ly = ch * (v ? 252 - 215 : 51) / 252;
  const fw = mix(W, lw, A), fh = mix(HL, lh, A), fx = mix(0, x + (cw - lw) / 2, A), fy = mix(0, y + ly, A), mx = (W - fw) / 2, my = (HL - fh) / 2;
  film.style.transform = `translate(${fx - mx}px, ${fy - my}px)`;
  film.style.clipPath = `inset(${my}px ${mx}px round ${A * 9}px)`;
  const copre = Math.max(fw, fh * 1150 / 600), colpo = A < 1 ? animaLogo(L) : 0;   // quanto è largo il fondo per coprire il riquadro
  fondale.style.transform = `scale(${copre / base.fw * (1.06 - .06 * A) - .012 * colpo})`; $('.ombre', film).style.opacity = 1 - A;
  const grande = mix(base.lw * (1 + .035 * lim((L - .6) / .4, 0, 1)), copre * 730 / 1150, A);
  logo2.style.transform = logo.style.transform = `scale(${Math.min(grande, fw * .96, fh * .9334 * 1100 / 844) / base.lw})`;   // sempre intero dentro al riquadro
  logo2.style.opacity = 1 - (calmo ? lim(p / .03, 0, 1) : lim((L - .93) / .07, 0, 1));   // BETA sparisce prima che il logo si rimpicciolisca
  etich.style.opacity = tratto(A, .9, 1); etich.style.transform = `scale(${copre / base.iw})`;
  const inv = $('#invito'), mostraInvito = calmo ? p < .1 : partita && !corsa && verso < 0 && qui < ZL * 1.1;
  inv.style.visibility = mostraInvito ? 'visible' : 'hidden';

  // "Premi A per accendere", finché lo schermo si vede ed è spento
  const acc = $('#accendi'), luce = acceso ? 0 : v ? tratto(D, .86, 1) : tratto(p, .6, .66), sc = parti.schermo;
  acc.style.visibility = luce ? 'visible' : 'hidden'; acc.style.opacity = luce;
  acc.style.transform = `translate(${M.x + sc.x - sc.w * (.5 - bordo())}px, ${cy + sc.y - sc.w * (.5 - bordo()) * .75}px)`;

  con.classList.toggle('aspetta', luce > .9);   // il tasto A lampeggia
  if (p < .9 && acceso) spegni();
}
/* mai portare lo scroll da programma fino in fondo: su Chrome per Android, con la barra dell'indirizzo aperta, in alto resta una banda nera */
const sosta = () => (html.scrollHeight - palco.offsetHeight) * FERMO;
/* ---------- va da sola ---------- */
let corsa = 0, partita = false, verso = 1, segnata = -1, pausa = 0;
function infila(fino = FERMO, svelta = 1, poi) {   // porta avanti lo scroll da sola: il logo in 3,9 secondi, poi cartuccia e console
  fermaCorsa();
  const alto = html.scrollHeight - palco.offsetHeight;
  if (calmo) { scrollTo(0, alto * fino); poi?.(); return; }
  let s = quanto(), n = 0; verso = 1;
  const passo = t => {
    if (n && Math.abs(scrollY - segnata) > 3) { corsa = 0; return muove(); }   // ha scorso chi guarda: comanda lui
    s = Math.min(fino, s + Math.min(50, n ? t - n : 0) * svelta * (s < ZL ? ZL / 3900 : (1 - ZL) / 4600)); n = t; qui = s;
    scrollTo(0, alto * s); segnata = scrollY; scena();
    corsa = s < fino ? requestAnimationFrame(passo) : 0; if (!corsa) poi?.();
  };
  segnata = scrollY; corsa = requestAnimationFrame(passo);
}
function fermaCorsa() { cancelAnimationFrame(corsa); corsa = 0; clearTimeout(pausa); }
function muove() {                   // chi guarda scorre: se poi si ferma a metà, dopo un attimo si va avanti da soli; non se è tornato indietro
  clearTimeout(pausa); atteso ||= requestAnimationFrame(insegue);
  if (!partita || calmo || tocco || acceso || modo !== 'menu' || verso < 0) return;
  if (quanto() < FERMO - .001) pausa = setTimeout(() => { if (!acceso && modo === 'menu' && !tocco) infila(); }, 900);
}
let tocco = false;
addEventListener('wheel', e => { if (e.deltaY) verso = Math.sign(e.deltaY); if (corsa) { fermaCorsa(); muove(); } }, { passive: true });
addEventListener('touchstart', () => { tocco = true; fermaCorsa(); }, { passive: true });
for (const e of ['touchend', 'touchcancel']) addEventListener(e, () => { tocco = false; muove(); }, { passive: true });
async function apriDaSola() {        // appena il logo è pronto; se la pagina è già a metà (ricaricata) si resta lì
  const pronte = Promise.all($$('img', film).map(i => i.decode().catch(() => {})));
  await Promise.race([pronte, new Promise(r => setTimeout(r, 4000))]);
  if (document.hidden) await new Promise(r => document.addEventListener('visibilitychange', r, { once: true }));
  partita = true; if (!calmo && !acceso && modo === 'menu' && quanto() < ZL && !tocco) infila(FERMO);
}
function premiA() {                  // console spenta: A la accende; prima che sia aperta fa andare avanti più in fretta
  if (acceso || modo !== 'menu' || anim) return;
  const pronta = calmo || $('#accendi').style.visibility === 'visible';   // la scritta si vede già: vale come accensione
  if (qui >= FERMO - .002) accendi(); else infila(FERMO, 2, pronta ? accendi : null);
}
$('#accendi').onclick = premiA;

/* ---------- il trailer: da Info, grande quanto la finestra ---------- */
const cinema = $('#trailer');
function trailer() {                 // in piedi sul telefono, largo sul computer
  if (cinema.open) return;
  const f = innerWidth > innerHeight ? 'o' : 'v'; molla();
  video.poster = `sito/img/teaser-${f}.webp`; video.src = `sito/img/teaser-${f}.mp4`; video.volume = VOLUME[S.suono]; video.muted = !S.suono;
  html.classList.add('fermo'); cinema.showModal(); video.focus();
  video.play().catch(() => { video.muted = true; video.play().catch(() => {}); });
}
$('#chiudi').onclick = () => cinema.close(); video.onended = () => cinema.close();
/* ---------- la segnalazione dei beta tester: un foglio grande quanto la finestra ---------- */
const CAMPI = ['tipo', 'gravita', 'cosa', 'prima', 'momento', 'dopo', 'dove', 'frequenza', 'atteso', 'chi'], ALTI = { cosa: [5, 2000], prima: [3, 1000], atteso: [3, 1000] };
function apriRapporto() {
  if (rapporto.open) return;
  molla(); foglioRapporto(); html.classList.add('fermo'); rapporto.showModal(); rapporto.scrollTop = 0; $('h2', rapporto).focus();
}
function foglioRapporto() {
  const r = T().rp, b = S.bozza, campo = k => {
    const [nome, nota] = r.campi[k], scelte = r.scelte[k], a = `id="r-${k}" name="${k}"${nota ? ` aria-describedby="n-${k}"` : ''}`;
    return `<div class="campo ${ALTI[k] ? 'largo' : ''}"><label for="r-${k}">${nome}</label>${nota ? `<small id="n-${k}">${nota}</small>` : ''}${
      scelte ? `<select ${a}><option value="">${r.scegli}</option>${scelte.map((x, i) => `<option value="${i}"${b[k] === String(i) ? ' selected' : ''}>${x}</option>`).join('')}</select>`
      : ALTI[k] ? `<textarea ${a} rows="${ALTI[k][0]}" maxlength="${ALTI[k][1]}">${esc(b[k] || '')}</textarea>`
      : `<input type="text" ${a} maxlength="${k === 'chi' ? 40 : 200}" autocomplete="${k === 'chi' ? 'nickname' : 'off'}" value="${esc(b[k] || '')}">`}</div>`;
  };
  $('.pagina', rapporto).innerHTML = `<form novalidate><h2 tabindex="-1">${r.titolo}</h2><p>${r.intro}</p>${r.parti.map(([t, l]) => `<fieldset><legend>${t}</legend>${l.map(campo).join('')}</fieldset>`).join('')}<p class="nota">${r.auto}</p><p class="avviso" role="status" hidden></p><button type="submit" class="bottone manda">${r.manda}</button></form>`;
  const f = $('form', rapporto);
  f.oninput = e => { S.bozza[e.target.name] = e.target.value; salva(); };
  f.onsubmit = e => { e.preventDefault(); mandaRapporto(f); };
}
async function mandaRapporto(f) {
  const r = T().rp, b = $('.manda', f), v = {}, di = (s, dove) => { const e = $('.avviso', f); e.textContent = s; e.hidden = false; e.scrollIntoView({ block: 'nearest' }); dove?.focus(); };
  if (b.disabled) return;
  for (const k of CAMPI) { const x = f.elements[k].value.trim(), l = TESTI.it.rp.scelte[k]; v[k] = l ? l[x] || '' : x; }   // le scelte arrivano sempre in italiano
  if (!v.cosa) return di(r.vuoto, f.elements.cosa);
  if (Date.now() - (S.mandata || 0) < 20000) return di(T().su.aspetta);
  const { chi, ...q } = v, riga = { ...q, nome: chi, versione: novita[0]?.v || '', lingua: S.lingua, apparecchio: `${dito.matches ? 'touch' : 'mouse'}, schermo ${screen.width}x${screen.height}, finestra ${innerWidth}x${innerHeight}, ${navigator.userAgent}`.slice(0, 400) };
  b.disabled = true; di(r.invio);
  let ok = false;
  try { const e = await spedisci('segnalazioni', riga); ok = e.ok || (e.status === 404 && (await spedisci('richieste', aPezzi(riga))).ok); } catch {}
  if (!ok) { b.disabled = false; return di(r.errore); }
  S.mandata = Date.now(); S.bozza = { chi }; salva(); bip(1319, .2);
  if (!f.isConnected) return;
  $('.pagina', rapporto).innerHTML = `<div class="grazie"><h2 tabindex="-1">${r.fatta}</h2><p>${r.grazie}</p><button type="button" class="bottone" data-r="altra">${r.altra}</button><button type="button" class="bottone" data-r="chiudi">${r.torna}</button></div>`;
  $('h2', rapporto).focus();
  $('[data-r=altra]', rapporto).onclick = () => { foglioRapporto(); rapporto.scrollTop = 0; $('h2', rapporto).focus(); }; $('[data-r=chiudi]', rapporto).onclick = () => rapporto.close();
}
const spedisci = (tabella, corpo) => fetch(ARCHIVIO + tabella, { method: 'POST', headers: { apikey: CHIAVE, 'Content-Type': 'application/json', Prefer: 'return=minimal' }, body: JSON.stringify(corpo), signal: AbortSignal.timeout(15000) });
/* finché la tabella "segnalazioni" non esiste si usa quella vecchia, "richieste": 600 caratteri per riga, quindi il testo va diviso */
function aPezzi({ nome, ...q }) {
  const t = Object.entries(q).filter(([, x]) => x).map(([k, x]) => `${k.toUpperCase()}: ${x}`).join('\n'), l = t.match(/[^]{1,560}/g), id = Math.random().toString(36).slice(2, 6);
  return l.map((x, i) => ({ nome, testo: `[BETA ${id} ${i + 1}/${l.length}]\n${x}` }));
}
$('.via', rapporto).onclick = () => rapporto.close();
rapporto.addEventListener('close', () => { sblocca(); rapporto.setAttribute('aria-label', T().rp.titolo); $('.via', rapporto).setAttribute('aria-label', T().rp.chiudi); const f = dopoFoglio; dopoFoglio = null; f?.(); if (vista === 'supporta' || vista === 'account') rifai(); });

/* ---------- account: iscrizione, accesso e recupero, nello stesso foglio delle segnalazioni ---------- */
const NOME = /^[A-Za-z0-9_]{3,16}$/;
let dopoFoglio = null, scrittoConto = '', allineo = false;   // scrittoConto: l'ultima cosa successa, si legge nella vista account
const guasto = e => { const a = T().ac.errori; return a[{ invalid_credentials: 'sbagliati', PT403: 'sbagliati', user_already_exists: 'preso', email_exists: 'preso', weak_password: 'debole', troppi: 'troppi', rete: 'rete', fuori: 'fuori' }[e.tipo]] || (console.warn('account:', e), a.altro); };
function foglioConto(modo) {
  const c = T().ac, m = c.fogli[modo], nome = modo !== 'codice' && modo !== 'cancella';
  const campo = (k, tipo, extra) => `<div class="campo"><label for="c-${k}">${c.campi[k][0]}</label>${c.campi[k][1] ? `<small id="n-${k}">${c.campi[k][1]}</small>` : ''}<input id="c-${k}" name="${k}" type="${tipo}" ${c.campi[k][1] ? `aria-describedby="n-${k}"` : ''} autocapitalize="none" spellcheck="false" ${extra}></div>`;
  const nuova = modo === 'crea' || modo === 'recupera';
  if (!rapporto.open) { molla(); html.classList.add('fermo'); rapporto.showModal(); }
  rapporto.setAttribute('aria-label', m.titolo); $('.via', rapporto).setAttribute('aria-label', c.chiudi);
  $('.pagina', rapporto).innerHTML = `<form class="stretto" novalidate><h2 tabindex="-1">${m.titolo}</h2><p>${m.testo}</p><fieldset>${nome ? campo('nome', 'text', 'maxlength="16" autocomplete="username"') : ''}${modo === 'recupera' ? campo('codice', 'text', 'maxlength="24" autocomplete="off"') : ''}${campo(nuova ? 'nuova' : 'password', 'password', `maxlength="72" autocomplete="${nuova ? 'new' : 'current'}-password"`)}<label class="spunta"><input type="checkbox">${c.vedi}</label></fieldset><p class="avviso" role="status" hidden></p><button type="submit" class="bottone manda">${m.fai}</button>${modo === 'entra' ? `<button type="button" class="scritta" data-c="recupera">${c.dimenticata}</button><br><button type="button" class="scritta" data-c="crea">${c.nonHo}</button>` : modo === 'crea' ? `<button type="button" class="scritta" data-c="entra">${c.hoGia}</button>` : ''}</form>`;
  rapporto.scrollTop = 0; const f = $('form', rapporto), v = f.elements, pw = v.nuova || v.password;
  (v.nome || pw).focus();
  $('.spunta input', f).onchange = e => { pw.type = e.target.checked ? 'text' : 'password'; };
  $$('[data-c]', f).forEach(b => b.onclick = () => { const n = v.nome.value; foglioConto(b.dataset.c); $('#c-nome').value = n; });
  f.onsubmit = async e => {
    e.preventDefault(); const b = $('.manda', f), a = $('.avviso', f), di = (s, dove) => { a.textContent = s; a.hidden = false; a.scrollIntoView({ block: 'nearest' }); dove?.focus(); };
    if (b.disabled) return;
    const n = v.nome?.value.trim();
    if (nome && !NOME.test(n)) return di(c.errori.nome, v.nome);
    if (modo === 'recupera' && v.codice.value.replace(/[^a-z0-9]/gi, '').length !== 16) return di(c.errori.codice, v.codice);
    if (nuova ? pw.value.length < 8 || new TextEncoder().encode(pw.value).length > 72 : !pw.value) return di(nuova ? c.errori.corta : c.errori.vuota, pw);
    b.disabled = true; di(c.attesa);
    try {
      let codice = null;
      if (modo === 'crea') codice = await conto.iscrivi(n, pw.value);
      else if (modo === 'entra') codice = await conto.entra(n, pw.value);
      else if (modo === 'recupera') codice = await conto.recupera(n, v.codice.value, pw.value);
      else if (modo === 'codice') codice = await conto.nuovoCodice(pw.value);
      else { await conto.cancella(pw.value); scrittoConto = c.cancellato; }
      bip(1319, .2); if (nome) dopoFoglio = allineaConto;
      if (!f.isConnected) return;
      codice ? mostraCodice(codice) : rapporto.close();
    } catch (x) { b.disabled = false; di(modo === 'recupera' && x.tipo === 'PT403' ? c.errori.recupero : guasto(x)); }
  };
}
function mostraCodice(codice) {      // si vede una volta sola: chi perde password e codice perde l'account
  const c = T().ac;
  $('.pagina', rapporto).innerHTML = `<div class="stretto"><h2 tabindex="-1">${c.codice.titolo}</h2><p>${c.codice.testo}</p><p class="codice">${codice}</p><button type="button" class="bottone" data-c="copia">${c.codice.copia}</button><button type="button" class="bottone manda" data-c="fatto">${c.codice.fatto}</button></div>`;
  $('h2', rapporto).focus(); rapporto.scrollTop = 0;
  $('[data-c=copia]', rapporto).onclick = async e => { const b = e.currentTarget; try { await navigator.clipboard.writeText(codice); b.textContent = c.codice.copiato; } catch { getSelection().selectAllChildren($('.codice', rapporto)); } };
  $('[data-c=fatto]', rapporto).onclick = () => rapporto.close();
}
async function allineaConto() {      // appena entrati: partita e impostazioni dell'account arrivano qui, o viceversa
  const c = T().ac;
  if (!conto.chi()) return;
  if (riquadro) { scrittoConto = c.aperto; return; }   // il gioco è aperto: si fa alla prossima partenza
  allineo = true; scrittoConto = c.attesa; if (vista === 'account') rifai();
  const e = await conto.allinea(document); allineo = false; scrittoConto = T().ac.esiti[e] || '';
  if (vista === 'account') mostra('account', {}, false);
}
conto.cambiato = () => { if (vista === 'account' && !rapporto.open) mostra('account', {}, false); };
conto.cambiateOnline = () => {       // sono arrivati colori e comandi dall'account
  try { S = { ...S, ...JSON.parse(localStorage.getItem('muia-sito')) }; if (!TESTI[S.lingua]) S.lingua = BASE.lingua; mappe = JSON.parse(localStorage.getItem('muia-joystick')) || {}; } catch {}
  vesti(); scritte(); if (!anim) misura(); if (vista === 'impostazioni' || vista === 'comandi' || vista === 'menu') rifai();
};


cinema.addEventListener('close', () => { video.pause(); video.removeAttribute('src'); video.load(); sblocca(); });

/* ---------- tasti del joystick ---------- */
/* Una mappa per ogni modello: comando -> tasti (numero del tasto, o "4+" / "4-" per una levetta). La legge anche il gioco (web/gioca/controller.ts): tenere uguali formato e tasti di partenza */
const COMANDI = ['a', 'b', 'x', 'select', 'start', 'su', 'giu', 'sx', 'dx'];
let mappe = {}, usato = '', attesa = null, zitto = false;
try { mappe = JSON.parse(localStorage.getItem('muia-joystick')) || {}; } catch {}
const salvaMappe = () => { try { localStorage.setItem('muia-joystick', JSON.stringify(mappe)); } catch {} conto.cambiate(); };
addEventListener('storage', e => {   // cambiati dal gioco (Conza el zogo, Joystick)
  if (e.key !== 'muia-joystick') return;
  try { mappe = JSON.parse(e.newValue) || {}; } catch { mappe = {}; }
  if (vista === 'comandi' && !attesa) rifai();
});
const joysticks = () => { try { return [...navigator.getGamepads()].filter(c => c?.connected); } catch { return []; } };
const padUsato = () => { const g = joysticks(); return g.find(c => c.id === usato) || g[0]; };
function mappaDi(c) {
  const n = /057e|nintendo|joy-?con|switch/i.test(c.id), croce = c.mapping === 'standard';   // sui Nintendo A e B sono scambiati di posto: conta la scritta
  const m = { a: [n ? 1 : 0], b: [n ? 0 : 1], x: [n ? 3 : 2], select: [8, n ? 2 : 3], start: [9], su: croce ? [12] : [], giu: croce ? [13] : [], sx: croce ? [14] : [], dx: croce ? [15] : [] }, s = mappe[c.id];
  for (const k of COMANDI) if (Array.isArray(s?.[k])) m[k] = [...s[k]];
  return m;
}
const tenuto = (c, v) => typeof v === 'number' ? !!c.buttons[v]?.pressed : c.axes[parseInt(v)] * (v.endsWith('-') ? -1 : 1) > .5;
function disegnoTasto(c, v) {        // i quattro tasti a destra si disegnano per posto, perché ogni marca ci scrive lettere diverse
  const j = T().joy;
  if (typeof v !== 'number') return `${j.leva} ${v}`;
  if (c.mapping !== 'standard') return `${j.tasto} ${v + 1}`;
  if (v < 4) return `<i class="rombo" role="img" aria-label="${['▼', '▶', '◀', '▲'][v]}">${[3, 2, 1, 0].map(n => `<b class="${n === v ? 'si' : ''}"></b>`).join('')}</i>`;
  return ['L1', 'R1', 'L2', 'R2', 'Select', 'Start', 'L3', 'R3', '▲', '▼', '◀', '▶', 'Home'][v - 4] || `${j.tasto} ${v + 1}`;
}

/* ---------- viste dentro lo schermo ---------- */
let vista = null, cur = 0, dati = {}, timer = [];
const dopo = (f, ms) => timer.push(setTimeout(f, ms));
function mostra(nome, d = {}, animato = true) {
  timer.forEach(clearTimeout); timer = []; vista = nome; dati = d; cur = d.cur || 0;
  $$('.addita', con).forEach(e => e.classList.remove('addita')); con.classList.toggle('in-gioco', nome === 'gioco'); lcd.innerHTML = VISTE[nome].html();
  if (!animato) $('.vista', lcd)?.style.setProperty('animation', 'none');
  VISTE[nome].pronto?.();
}
function rifai() { const y = $('.corre', lcd)?.scrollTop || 0, c = cur; mostra(vista, { ...dati, cur: c }, false); const e = $('.corre', lcd); if (e) e.scrollTop = y; segna(); }
function segna() { $$('[data-i]', lcd).forEach(e => { const q = +e.dataset.i === cur; e.classList.toggle('qui', q); if (q && dati.mosso) e.scrollIntoView({ block: 'nearest' }); }); }
const muovi = (d, n) => { cur = (cur + d + n) % n; dati.mosso = 1; segna(); bip(520); };
const corri = d => $('.corre', lcd)?.scrollBy({ top: d * lcd.parentElement.clientHeight * .38, behavior: calmo ? 'auto' : 'smooth' });
const voci = () => conto.attivo ? [...T().menu.slice(0, 5), T().ac.voce, T().menu[5]] : T().menu;   // l'account c'è solo se è acceso in account.js
const IMP = conto.attivo ? 6 : 5;    // il posto di Impostazioni, sempre l'ultimo
const cima = i => `<div class="cima"><span>${voci()[i]}</span><span>B ◀</span></div>`;
const tornaMenu = i => () => { bip(330); mostra('menu', { cur: i }); };
const scatole = (c, i) => `<button type="button" class="${c}" data-i="${i}"`;
const RIGHE = ['scocca', 'tasti', 'schedina', 'lingua', 'forma', 'suoni', 'joystick', 'sposta', 'azzera'];

const MARCA = '<div class="marca"><img src="sito/img/logo-muia.webp" alt=""><img src="sito/img/logo-pokemon.webp" alt=""><img src="sito/img/logo-caput.webp" alt=""></div>';
const MINI = `<svg class="mini" viewBox="-2 -3 424 256" aria-hidden="true"><path d="${$('.corpo .plastica').getAttribute('d')}"/><image href="sito/img/etichetta.webp" x="53" y="51" width="314" height="164"/></svg>`;
const RICHIESTE = false;            // true quando le richieste arrivano anche per email (docs/SUPABASE.md): riaccende il modulo in Supporta
const CARTE = BETA ? ['beta', 'trama', 'film'] : ['trama', 'film'];
const pagine = (testi, foto, fine) => ({   // una scena per pagina, come i dialoghi del gioco; foto: i numeri di sito/img/t*.webp
  html() { const n = dati.n || 0, l = T()[testi]; return `<div class="vista scena" style="background-image:url(sito/img/t${foto[n]}.webp)"><div class="quadro">${l[n]}<span class="giu">▼</span><span class="conto">${n + 1}/${l.length}</span></div></div>`; },
  vai(d) { const n = (dati.n || 0) + d; if (n < 0 || n >= foto.length) { bip(330); return fine(); } bip(600); mostra(testi, { n }, false); },
  a() { this.vai(1); }, dx() { this.vai(1); }, giu() { this.vai(1); }, sx() { if (dati.n) this.vai(-1); }, su() { this.sx(); }, b() { this.vai(-1); }, tocca() { this.vai(1); }
});
/* le battute che si scrivono da sole, una lettera alla volta, come i dialoghi del gioco; il testo intero c'è già, trasparente, così il riquadro non cambia misura */
const DITA = [['#croce'], ['#tasto-a', '#tasto-b'], ['#tasto-start', '#tasto-select'], ['#servizio']];   // cosa si illumina nei primi passi del giro
const battuta = (x, conto) => `<div class="quadro battuta"><p><span></span><i>${esc(x)}</i></p><b class="giu">▼</b><small>${conto}</small></div>`;
function detto(n) { const [s, i] = $('.battuta p', lcd).children, x = s.textContent + i.textContent; s.textContent = x.slice(0, n); i.textContent = x.slice(n); if (n >= x.length) { dati.finita = true; $('.battuta', lcd).classList.add('finita'); } }
function scandisci() { let n = calmo ? 1e3 : 0; const passo = () => { detto(n += 1); if (!dati.finita) dopo(passo, 24); }; passo(); }
function avanti() { if (dati.finita) return this.vai(1); timer.forEach(clearTimeout); timer = []; detto(1e3); }   // A a metà battuta la finisce
function dietro() { this.vai(-1); }
const sfoglia = { a: avanti, dx: avanti, giu: avanti, tocca: avanti, b: dietro, sx: dietro, su: dietro };
const VISTE = {
  spento: { html: () => '' },
  avvio: {                           // il logo al centro, poi va a destra mentre il menu entra da sinistra
    html: () => VISTE.menu.html().replace('vista menu', 'vista menu avvio'),
    pronto() { segna(); dopo(() => { bip(988, .1); dopo(() => bip(1319, .35), 90); }, calmo ? 0 : 500); dopo(() => this.a(), calmo ? 100 : 1500); },
    a() {                            // la prima volta, prima del menu, il benvenuto e il giro dei tasti
      if (!S.visto) return mostra(BETA ? 'beta' : 'giro', { prima: true }, false);
      timer.forEach(clearTimeout); timer = []; vista = 'menu'; $('.menu', lcd).classList.remove('avvio');
    }
  },
  menu: {
    html: () => `<div class="vista menu"><ul class="quadro">${voci().map((m, i) => `<li>${scatole('voce', i)}>${i === 1 && riquadro ? T().continua : m}${i === 2 && daVedere() ? `<i class="pallino" role="img" aria-label="${T().nw.nuova}"></i>` : ''}${i === 4 && !RICHIESTE && !SEGNALAZIONI ? `<i class="presto">${T().su.presto}</i>` : ''}</button></li>`).join('')}</ul>${MARCA}<div class="aiuto">${T().aiuto}</div></div>`,
    pronto: segna, su: () => muovi(-1, IMP + 1), giu: () => muovi(1, IMP + 1), start: () => VISTE.menu.a(),
    a() { bip(880, .09); [() => mostra('info'), gioca, () => mostra('news'), () => mostra('classifica'), () => mostra('supporta'), ...(conto.attivo ? [() => { scrittoConto = ''; mostra('account'); }] : []), () => mostra('impostazioni')][cur](); }
  },
  news: {                            // l'elenco delle ultime versioni, poi una alla volta
    html() {
      const n = T().nw, c = dati.fallita ? n.errore : n.carico;
      return `<div class="vista fondo">${cima(2)}<div class="corre">${novita.length ? novita.map((v, i) => `${scatole('bottone versione', i)}><b>${esc(v.v)}</b><span>${esc(notizia(v)[0])}<small>${giorno(v.data)}</small></span>${nuove.has(v.v) ? `<i class="pallino" role="img" aria-label="${n.nuova}"></i>` : ''}</button>`).join('') : `<p role="status">${c}</p>`}</div></div>`;
    },
    pronto() { segna(); if (novita.length) return viste(); if (dati.fallita) return; const io = dati; prendiNovita().then(() => { if (dati === io) { io.fallita = !novita.length; rifai(); } }); },
    su() { if (novita.length) muovi(-1, novita.length); }, giu() { if (novita.length) muovi(1, novita.length); },
    a() { if (novita.length) { bip(880); nuove.delete(novita[cur].v); mostra('notizia', { n: cur }); } }, dx() { this.a(); }, b: tornaMenu(2)
  },
  notizia: {
    html() { const v = novita[dati.n], [t, x] = notizia(v); return `<div class="vista fondo">${cima(2)}<div class="corre foglio"><p class="nota">${T().nw.versione} ${esc(v.v)} · ${giorno(v.data)}</p><h3>${esc(t)}</h3><p>${esc(x)}</p></div><div class="aiuto">${T().nw.altre}</div></div>`; },
    vai(d) { const n = dati.n + d; if (n < 0 || n >= novita.length) return bip(220); bip(600); nuove.delete(novita[n].v); mostra('notizia', { n }, false); },
    su: () => corri(-1), giu: () => corri(1), sx() { this.vai(-1); }, dx() { this.vai(1); }, a() { this.vai(1); }, b() { bip(330); mostra('news', { cur: dati.n }); }
  },
  info: {                            // la storia o il trailer
    html: () => `<div class="vista fondo">${cima(0)}<div class="carte c${CARTE.length}">${CARTE.map((k, i) => `${scatole('carta ' + k, i)}><span style="background-image:url(sito/img/${{ beta: 'avvio', trama: 't1', film: 'teaser-o' }[k]}.webp)"></span><b>${T().info[k]}</b></button>`).join('')}</div></div>`,
    pronto: segna, su: () => muovi(-1, CARTE.length), giu: () => muovi(1, CARTE.length), sx: () => muovi(-1, CARTE.length), dx: () => muovi(1, CARTE.length), start() { this.a(); }, b: tornaMenu(0),
    a() { bip(880, .09); CARTE[cur] === 'film' ? trailer() : mostra(CARTE[cur]); }
  },
  trama: pagine('trama', [1, 2, 3, 4, 5], () => mostra('info', { cur: CARTE.indexOf('trama') })),
  beta: {                            // il benvenuto: la prima volta dopo il logo, poi si rilegge da Info
    frasi: () => SEGNALAZIONI ? T().beta : [...T().beta.slice(0, -1), T().betaPresto],
    html() { const l = this.frasi(), n = dati.n || 0; return `<div class="vista muggia">${battuta(l[n], `${n + 1}/${l.length}`)}<div class="aiuto">${dati.prima ? T().giro.aiuto : T().dialogo}</div></div>`; },
    pronto: scandisci,
    vai(d) { const n = (dati.n || 0) + d; if (n < 0 && dati.prima) return bip(220); if (n < 0 || n >= this.frasi().length) return this.fine(); bip(600); mostra('beta', { prima: dati.prima, n }, false); },
    fine() { bip(330); dati.prima ? mostra('giro') : mostra('info'); }, start() { this.fine(); },
    ...sfoglia
  },
  giro: {                            // il giro dei tasti e del menu, solo la prima volta
    passi: () => { const g = T().giro; return [...g.tasti, g.schermo[+dito.matches], ...g.menu.slice(0, 5).map((x, i) => i === 4 && !SEGNALAZIONI ? g.presto : x), ...(conto.attivo ? [T().ac.giro] : []), g.menu[5]]; },
    html() {
      const n = dati.n || 0, l = this.passi(), voce = n - DITA.length, q = battuta(l[n], `${n + 1}/${l.length}`), aiuto = `<div class="aiuto">${T().giro.aiuto}</div>`;
      return voce < 0 ? `<div class="vista muggia">${q}${aiuto}</div>` : `<div class="vista menu guidato${voce || dati.indietro ? '' : ' entra'}"><ul class="quadro" inert>${voci().map((m, i) => `<li><span class="voce${i === voce ? ' qui' : ''}">${m}</span></li>`).join('')}</ul>${q}${aiuto}</div>`;
    },
    pronto() { (DITA[dati.n || 0] || []).forEach(s => $(s).classList.add('addita')); scandisci(); },
    vai(d) { const n = (dati.n || 0) + d; if (n < 0) return bip(220); if (n >= this.passi().length) return this.fine(); bip(600); mostra('giro', { n, indietro: d < 0 }, false); },
    fine() { S.visto = true; salva(); bip(1047, .2); mostra('menu', { cur: 0 }, false); }, start() { this.fine(); },
    ...sfoglia
  },
  classifica: {
    html() {
      const c = T().cl, r = tempi, testa = c.testa.map(x => `<th scope="col">${x}</th>`).join('');
      const tavola = r?.length ? `<table><thead><tr>${testa}</tr></thead><tbody>${r.map((q, i) => `<tr class="${q.posto < 4 ? 'podio' : ''}"><td>${q.posto}</td><td>${esc(q.nome)}</td><td>${durata(q.secondi)}</td><td>${SQUADRE[q.squadra] || '-'}</td></tr>`).join('')}</tbody></table>` : `<p role="status">${r ? c.vuota : dati.fallita ? c.errore : c.carico}</p>`;
      return `<div class="vista fondo">${cima(3)}<div class="corre" tabindex="-1">${tavola}<h3>${c.come}</h3><ol>${c.punti.map(x => `<li>${x}</li>`).join('')}</ol></div></div>`;
    },
    pronto() { if (dati.presa) return; const io = dati; io.presa = true; prendiTempi().catch(() => { io.fallita = !tempi; }).then(() => { if (vista === 'classifica' && dati.presa) { dati.fallita = io.fallita; rifai(); } }); },
    su: () => corri(-1), giu: () => corri(1), a: () => corri(1), b: tornaMenu(3)
  },
  supporta: {
    html() {
      const s = T().su;
      if (SEGNALAZIONI) return `<div class="vista fondo">${cima(4)}<div class="corre foglio"><h3>${T().rp.titolo}</h3><p>${T().rp.invito}</p><button type="button" class="bottone qui" data-fa="rapporto">${CAMPI.some(k => k !== 'chi' && S.bozza[k]) ? T().rp.riprendi : T().rp.scrivi}</button><p class="nota">${s.crediti}</p></div><div class="aiuto">${T().rp.aiuto}</div></div>`;
      if (!RICHIESTE) return `<div class="vista fondo">${cima(4)}<div class="corre foglio"><h3>${s.chiusoTitolo}</h3><p>${s.chiuso}</p><p class="nota">${s.crediti}</p></div></div>`;
      return `<div class="vista fondo">${cima(4)}<div class="corre"><p class="avviso" role="status" hidden></p><p>${s.intro}</p><label for="chi">${s.nome}</label><input type="text" id="chi" maxlength="40" value="${esc(S.bozza.chi || '')}"><label for="cosa">${s.testo}</label><textarea id="cosa" rows="3" maxlength="600">${esc(S.bozza.cosa || '')}</textarea><button type="button" class="bottone qui" data-fa="manda">${s.manda}</button><p class="nota">${s.crediti}</p></div></div>`;
    },
    pronto() { $$('input, textarea', lcd).forEach(e => e.oninput = () => { S.bozza[e.id] = e.value; salva(); }); },
    su: () => corri(-1), giu: () => corri(1), b: tornaMenu(4),
    async a() {
      if (SEGNALAZIONI) { bip(880, .09); return apriRapporto(); }
      if (!RICHIESTE) return corri(1);
      const s = T().su, testo = $('#cosa').value.trim(), nome = $('#chi').value.trim(), b = $('[data-fa=manda]', lcd);
      if (b.disabled) return;
      bip(880);
      if (!testo) return dici(s.vuoto);
      if (Date.now() - (S.mandata || 0) < 20000) return dici(s.aspetta);
      b.disabled = true; dici(s.invio);
      let ok = false;
      try { ok = (await fetch(ARCHIVIO + 'richieste', { method: 'POST', headers: { apikey: CHIAVE, 'Content-Type': 'application/json', Prefer: 'return=minimal' }, body: JSON.stringify({ nome, testo }), signal: AbortSignal.timeout(15000) })).ok; } catch {}
      if (ok) { S.mandata = Date.now(); delete S.bozza.cosa; salva(); }
      if (!b.isConnected) return;
      b.disabled = false; if (ok) { $('#cosa').value = ''; bip(1319, .2); } dici(ok ? s.fatta : s.errore);
    }
  },
  account: {
    fai: () => conto.chi() ? ['esci', 'codice', 'cancella'] : ['crea', 'entra'],
    html() {
      const c = T().ac, chi = conto.chi(), p = dati.p, r = p?.partita && conto.riga(p.dettagli, p.salvata);
      const online = !chi ? '' : r ? `<p>${c.online}<br>${esc(r.uno)}<br><small>${esc(r.due)}</small></p>` : p ? `<p>${c.niente}</p>` : '';
      return `<div class="vista fondo">${cima(5)}<div class="corre foglio"><h3>${chi ? `${c.ciao} ${esc(chi)}` : c.titolo}</h3>${scrittoConto ? `<p class="avviso" role="status">${scrittoConto}</p>` : ''}${chi ? online : `<p>${c.testo}</p>`}${allineo ? '' : this.fai().map((k, i) => `${scatole('bottone', i)}>${c.bottoni[k]}</button>`).join('')}${chi ? `<p class="nota">${c.resta}</p>` : ''}</div><div class="aiuto">${c.aiuto}</div></div>`;
    },
    pronto() { segna(); if (!conto.chi() || dati.p || dati.presa || allineo) return; const io = dati; io.presa = true; conto.profilo().then(p => { if (dati === io && !rapporto.open) { io.p = p; rifai(); } }).catch(() => {}); },
    su() { muovi(-1, this.fai().length); }, giu() { muovi(1, this.fai().length); }, b: tornaMenu(5),
    a() {
      if (allineo) return;
      bip(880, .09); const k = this.fai()[cur];
      if (k !== 'esci') return foglioConto(k);
      allineo = true; scrittoConto = T().ac.attesa; rifai();
      conto.esci().finally(() => { allineo = false; scrittoConto = T().ac.uscito; if (vista === 'account') mostra('account', {}, false); });
    }
  },
  impostazioni: {
    html() {
      const t = T().im, val = { lingua: T().nome, forma: t.forme[S.forma], suoni: T().servizio.livelli[S.suono] };
      const palla = (k, c) => `<button type="button" data-col="${k}" data-v="${c}" style="background:${c}" class="${S[k] === c ? 'si' : ''}" aria-label="${c}"></button>`;
      return `<div class="vista fondo">${cima(IMP)}<div class="corre">${RIGHE.map((r, i) => `<div class="riga" data-i="${i}">` + (i < 3
        ? `<div><span>${t[r]}</span>${r === 'schedina' ? MINI : ''}</div><div class="colori">${COLORI.map(c => palla(r, c)).join('')}<label class="${COLORI.includes(S[r]) ? '' : 'si'}"><span class="nascosto">${t.altro}</span><input type="color" id="col-${r}" data-r="${r}" value="${S[r]}"></label></div>`
        : i < 6 ? `<div><span>${t[r]}</span><span class="val"><button type="button" class="freccia" data-gira="-1" aria-label="◀">◀</button>${val[r]}<button type="button" class="freccia" data-gira="1" aria-label="▶">▶</button></span></div>`
        : `<div><span>${t[r]}</span><button type="button" class="val" data-fa="riga">${[t.cambia, t.apri, t.ok][i - 6]} ▶</button></div>`) + '</div>').join('')}</div></div>`;
    },
    pronto() { segna(); $$('input[type=color]', lcd).forEach(e => { e.oninput = () => { S[e.dataset.r] = e.value; vesti(); salva(); }; e.onchange = rifai; }); },
    su: () => muovi(-1, 9), giu: () => muovi(1, 9), sx() { this.gira(-1); }, dx() { this.gira(1); }, b: tornaMenu(IMP),
    gira(d) {
      const r = RIGHE[cur], ciclo = (l, v) => l[(l.indexOf(v) + d + l.length) % l.length];
      if (cur > 5) return;
      if (cur < 3) S[r] = ciclo(COLORI, S[r]);
      else if (r === 'lingua') S.lingua = ciclo(['vec', 'it', 'en'], S.lingua);
      else if (r === 'forma') S.forma = ciclo(['auto', 'v', 'o'], S.forma);
      else S.suono = ciclo([3, 2, 1, 0], S.suono);
      salva(); vesti(); scritte(); bip(740); if (r === 'forma') misura(); rifai();
    },
    a() {
      if (cur < 6) return this.gira(1);
      bip(880);
      if (cur === 6) return mostra('comandi');
      if (cur === 7) return provaTasti();
      mappe = {}; salvaMappe(); S = { ...structuredClone(BASE), vista: S.vista, visto: S.visto, bozza: S.bozza }; salva(); vesti(); scritte(); misura(); rifai();
    }
  },
  comandi: {                         // i tasti del joystick: si sceglie il comando, poi si preme il tasto da dargli
    html() {
      const j = T().joy, c = padUsato(), m = c && mappaDi(c), aiuto = !c ? j.nessuno : attesa ? j.premi : j.scegli;
      return `<div class="vista fondo">${cima(IMP)}<div class="corre foglio">${COMANDI.map((k, i) => `${scatole('bottone comando' + (attesa?.k === k ? ' ascolta' : ''), i)}><span>${j[k]}</span><span class="val">${attesa?.k === k ? '…' : m ? m[k].map(v => disegnoTasto(c, v)).join(' ') || '-' : ''}</span></button>`).join('')}${scatole('bottone', COMANDI.length)}>${j.azzera}</button></div><div class="aiuto" role="status">${aiuto}</div></div>`;
    },
    pronto: segna, su() { if (!attesa) muovi(-1, COMANDI.length + 1); }, giu() { if (!attesa) muovi(1, COMANDI.length + 1); },
    b() { if (attesa) { attesa = null; bip(330); return rifai(); } bip(330); mostra('impostazioni', { cur: 6 }); },
    a() {
      const c = padUsato();
      if (cur === COMANDI.length) { attesa = null; if (c) delete mappe[c.id]; salvaMappe(); bip(740); return rifai(); }
      if (!c) return bip(220);
      bip(880); attesa = { k: COMANDI[cur], fino: performance.now() + 9000, libero: false }; rifai();
    }
  },
  prova: { html: () => '<div class="vista scena" style="background-image:url(sito/img/t2.webp)"></div>' },   // si spostano i tasti senza far partire il gioco
  gioco: { html: () => `<div class="vista carica"><div>${T().carica}</div></div>` }
};
function dici(s) { const e = $('.avviso', lcd); e.textContent = s; e.hidden = false; e.scrollIntoView({ block: 'nearest' }); }

lcd.addEventListener('click', e => {
  const V = VISTE[vista], q = e.target.closest('[data-i]'), col = e.target.closest('[data-col]'), gi = e.target.closest('[data-gira]'), fa = e.target.closest('[data-fa]');
  if (e.target.closest('.cima span:last-child')) return V.b?.();
  if (q) { cur = +q.dataset.i; dati.mosso = 0; segna(); }
  if (col) { S[col.dataset.col] = col.dataset.v; vesti(); salva(); bip(740); return rifai(); }
  if (gi) return V.gira(+gi.dataset.gira);
  if (fa) return V.a();
  if (V.scegli && q) return V.scegli();
  if (q && q.matches('button')) return V.a();
  if (V.tocca) V.tocca();
});
const spostati = () => Object.keys(S.pezzi[orient] || {}).length > 0;
function accendi(subito) {
  if (acceso) return;
  const nuvole = $('#nuvole');         // col menu acceso le nuvole non servono: ferme o no, consumano batteria
  if (nuvole) { nuvole.style.cssText = 'transition:opacity .6s;opacity:0'; setTimeout(() => nuvole.remove(), 700); }
  fermaCorsa(); acceso = true; scena(); con.classList.add('acceso'); mostra('avvio', { cur: BETA ? 0 : 1 });
  if (!spostati()) return;           // la console 3D dell'apertura ha i tasti di partenza: qui vanno al posto scelto da chi gioca
  if (subito === true) misura(); else { blocca(); passa('menu', sblocca); }
}
function spegni() { acceso = false; con.classList.remove('acceso'); mostra('spento'); if (spostati()) misura(); }

/* ---------- news, classifica e richieste ---------- */
const ARCHIVIO = 'https://ellahsesuazpqfjcwqyr.supabase.co/rest/v1/', CHIAVE = 'sb_publishable_BHeU64bQJB5X8jXLKALP7g_1elUDjR5';   // chiave pubblica: la sicurezza sta nel database (docs/SUPABASE.md)
const SQUADRE = { cinghio: 'Cinghio', henry: 'Henry' };
const due = n => String(n).padStart(2, '0'), durata = s => `${Math.floor(s / 3600)}h ${due(Math.floor(s / 60) % 60)}m ${due(s % 60)}s`;
const giorno = d => new Date(d + 'T12:00').toLocaleDateString(S.lingua === 'en' ? 'en-GB' : 'it-IT', { day: 'numeric', month: 'long', year: 'numeric' });
let tempi = null, novita = [];
const nuove = new Set();             // versioni da guardare: tengono il pallino finché non si aprono
async function prendiTempi() {
  const r = await fetch(ARCHIVIO + 'classifica?select=nome,secondi,squadra&order=secondi.asc,creato.asc&limit=100', { headers: { apikey: CHIAVE }, signal: AbortSignal.timeout(15000) });
  if (!r.ok) throw r.status;
  const l = await r.json(); let posto = 0;
  tempi = l.map((q, i) => { if (!i || l[i - 1].secondi !== q.secondi) posto = i + 1; return { ...q, posto }; });   // stesso tempo, stesso posto
}
const numero = v => { const [a, b] = v.split('.'); return a * 100 + +b; };
const notizia = v => v[S.lingua] || v.vec;
const daVedere = () => novita.length > 0 && numero(novita[0].v) > numero(S.vista || '0.00');
async function prendiNovita() {      // novita.json lo prepara Strumenti/novita.py a ogni pubblicazione
  if (novita.length) return;
  try {
    const l = await (await fetch('novita.json', { cache: 'no-cache' })).json();
    novita = l; l.filter((v, i) => S.vista ? numero(v.v) > numero(S.vista) : !i).forEach(v => nuove.add(v.v));
  } catch {}
}
function viste() { if (daVedere()) { S.vista = novita[0].v; salva(); } }
prendiNovita().then(() => { if (vista === 'menu') rifai(); });

/* ---------- il gioco vero: gira in un riquadro dentro allo schermo ---------- */
let riquadro = null, vivo = false, dopoTasti = null;
const motore = () => { try { return riquadro?.contentWindow.muiaGioco; } catch { return null; } };
const daSola = () => { location.href = 'gioca/'; };   // se nel riquadro non va, il gioco si apre a pagina intera
const fuoco = () => { if (vista === 'gioco' && !html.classList.contains('modifica')) riquadro?.contentWindow.focus(); };
window.muiaCornice = {               // quello che il gioco può chiedere alla console (web/gioca/index.html e main.ts)
  vivo() { vivo = true; }, volume: () => VOLUME[S.suono], daSola,
  tasto: (k, si) => si ? abbassa(k) : alza(k),
  intiero: () => { if (!dito.matches) intero(!pieno); },
  fora() { setTimeout(() => { riquadro?.remove(); riquadro = null; if (vista === 'gioco') esci(); }, 1200); }   // il tempo di mettere via il salvataggio
};
function apriGioco() {
  if (riquadro) { motore()?.riprendi(); servizio(); return fuoco(); }
  vivo = false; riquadro = document.createElement('iframe');
  riquadro.title = 'Pokémon Muia'; riquadro.allow = 'cross-origin-isolated; autoplay; gamepad; fullscreen; screen-wake-lock; clipboard-write'; riquadro.src = 'gioca/' + location.search;
  const io = riquadro; io.onload = () => { fuoco(); setTimeout(() => { if (riquadro === io && !vivo) daSola(); }, 4000); };
  $('#gioco').append(io);
}
/* il motore vuole la pagina "isolata", e ci pensa sw.js: la prima volta in assoluto bisogna ricaricare, poi si riparte da qui */
const torna = { get si() { try { return sessionStorage.getItem('muia-torna') === '1'; } catch { return false; } }, set si(v) { try { v ? sessionStorage.setItem('muia-torna', '1') : sessionStorage.removeItem('muia-torna'); } catch {} } };
const sw = navigator.serviceWorker; sw?.register('sw.js').catch(() => {});
async function isolata() {
  if (window.crossOriginIsolated) { torna.si = false; return true; }
  if (sw && !torna.si) {
    await Promise.race([sw.ready, new Promise(r => setTimeout(r, 5000))]);
    torna.si = true; if (torna.si) { location.reload(); return false; }
  }
  torna.si = false; daSola(); return false;
}
function riparti() {                 // dopo quella ricarica: dritti alla console, col gioco che parte
  if (!torna.si) return;
  scrollTo(0, sosta()); qui = FERMO; accendi(true); mostra('menu', { cur: 1 }, false); gioca();
}

/* ---------- entrare e uscire dal gioco ---------- */
function passa(verso, poi) {         // la console cresce un pelo; sul telefono si gira e diventa quella orizzontale
  const da = { box: { ...box }, parti: structuredClone(parti), o: orient, g: gira };
  if (modo === 'menu') da.box.y = M_y();
  modo = verso; pieno = false; html.classList.remove('pieno');
  const o = verso === 'gioca' ? versoGioco() : S.forma === 'auto' ? (innerWidth > innerHeight * 1.05 ? 'o' : 'v') : S.forma;
  const a = posti(o, verso), g = verso === 'gioca' && girata(o) ? 90 : 0, n = performance.now(), cambio = o !== da.o, d = calmo ? 1 : cambio ? 1000 : 700;
  if (verso === 'menu') html.classList.remove('gioca');
  anim = 1;
  const metti = q => { orient = q; con.classList.toggle('oriz', q === 'o'); con.classList.remove('chiuso'); };
  const passo = t => {
    const k = lim((t - n) / d, 0, 1);
    if (cambio) {                    // a metà del giro una console prende il posto dell'altra
      const e = k * k * (3 - 2 * k), prima = e < .5, verso90 = g || da.g || 90, q = prima ? da : a;
      gira = da.g + ((g || da.g ? g : 0) - da.g) * e; if (g === da.g) gira = verso90 * (prima ? e : e - 1);
      scalaGiro = 1 - .42 * Math.sin(Math.PI * e);
      if (orient !== (prima ? da.o : o) || k === 0 || !passo.fatto || passo.fatto !== prima + 1) { metti(prima ? da.o : o); box = { ...q.box }; parti = structuredClone(q.parti); disegna(); passo.fatto = prima + 1; }
      scena(); con.style.opacity = lim(Math.abs(e - .5) * 7, 0, 1);
    } else {
      const e = 1 - (1 - k) ** 4;
      for (const c of 'xywh') box[c] = mix(da.box[c], a.box[c], e);
      for (const p of PARTI) for (const c of 'xyw') parti[p][c] = mix(da.parti[p][c], a.parti[p][c], e);
      disegna(); scena();
    }
    if (k < 1) return requestAnimationFrame(passo);
    anim = null; con.style.opacity = 1; metti(o); misura(); poi?.();
  };
  requestAnimationFrame(passo);
}
const M_y = () => new DOMMatrix(getComputedStyle(con).transform).m42;
const blocca = () => { html.classList.add('fermo'); film.style.visibility = cart.style.visibility = 'hidden'; };
const sblocca = () => { html.classList.remove('fermo'); scrollTo(0, sosta()); };
function ruota() {                   // telefono: verticale o orizzontale, nel menu e nel gioco
  if (anim) return;
  chiudiModifica(); molla(); ruotata = !ruotata; bip(620); blocca();
  if (ruotata || html.classList.contains('gioca')) passa('gioca'); else passa('menu', sblocca);
}
function entra(nome, poi) {
  if (anim || html.classList.contains('gioca')) return;
  blocca(); html.classList.add('gioca'); mostra(nome); passa('gioca', poi);
}
function gioca(pienoSubito) {
  bip(1047, .2);
  entra('gioco', async () => { if (!await isolata()) return; if (!riquadro && conto.chi()) { await conto.allinea(document); if (vista !== 'gioco') return; } apriGioco(); if (pienoSubito === true) intero(true); });
}
function provaTasti() { dopoTasti = () => esci('impostazioni', { cur: 7 }); entra('prova', apriModifica); }
function esci(dove = 'menu', d = { cur: 1 }) {
  if (anim) return;
  if (pieno) intero(false);
  dopoTasti = null; chiudiModifica(); molla(); const g = vista === 'gioco' && motore();
  mostra(dove, d); bip(330); ruotata = false; passa('menu', sblocca); if (g) { g.volume(0); g.ferma(); }
}
$('#esci').onclick = () => esci(); $('#sposta').onclick = () => html.classList.contains('gioca') ? apriModifica() : spostaQui();
function spostaQui() {               // dal menu: si spostano i tasti con le misure del gioco, poi si torna dov'era
  if (anim || !acceso || vista === 'avvio' || vista === 'spento') return;
  const v = vista, d = { ...dati, cur }, girataPrima = modo === 'gioca';
  bip(620); dopoTasti = () => { if (!girataPrima) return esci(v, d); html.classList.remove('gioca'); mostra(v, d); };
  entra('prova', apriModifica);
}
/* schermo intero: prova quello vero del browser, altrimenti riempie la finestra */
function intero(si) {
  if (si === pieno || anim) return;
  chiudiModifica(); molla(); pieno = si; html.classList.toggle('pieno', si); desta(); misura();
  fuoco();
  try { if (si) html.requestFullscreen?.({ navigationUI: 'hide' })?.then(() => navigator.keyboard?.lock?.(['Escape'])).catch(() => {}); else if (document.fullscreenElement) document.exitFullscreen()?.catch(() => {}); } catch {}
}
$('#intero').onclick = () => dito.matches ? ruota() : modo === 'gioca' ? intero(true) : gioca(true);
$('#riduci').onclick = () => intero(false);
document.addEventListener('fullscreenchange', () => { if (!document.fullscreenElement && pieno) intero(false); });
let sonno = 0;
function desta() { if (!pieno) return html.classList.remove('desto'); html.classList.add('desto'); clearTimeout(sonno); sonno = setTimeout(() => html.classList.remove('desto'), 2600); }
for (const e of ['pointermove', 'pointerdown']) addEventListener(e, desta, { passive: true });

/* ---------- spostare e ingrandire tasti e schermo ---------- */
function apriModifica() { if (pieno) intero(false); molla(); html.classList.add('modifica'); scegli(scelta); ferma(); }
function chiudiModifica() { html.classList.remove('modifica'); const f = dopoTasti; dopoTasti = null; f ? f() : fuoco(); }
function scegli(p) { scelta = p; PARTI.forEach(q => EL[q].classList.toggle('scelta', q === p)); etichetta(); }
const iniziali = () => { const tieni = S.pezzi[orient]; S.pezzi[orient] = {}; const q = posti(orient, 'gioca').parti; S.pezzi[orient] = tieni; return q; };
let origine = null;                  // dove stavano i pezzi in partenza
function etichetta() {
  origine = iniziali(); const r = parti[scelta], z = origine[scelta], pari = Math.abs(r.w - z.w) < .5;
  $('#attrezzi output').textContent = `${T().parti[scelta]} ${Math.round(r.w / z.w * 100)}%`;
  EL[scelta].classList.toggle('tornato', pari && Math.abs(r.x - z.x) < .5 && Math.abs(r.y - z.y) < .5); ferma();
}
function ricorda(p) {
  const z = iniziali()[p], r = parti[p], m = { x: r.x / box.w, y: r.y / box.h, s: r.w / z.w };
  if (Math.abs(r.x - z.x) < .5 && Math.abs(r.y - z.y) < .5 && Math.abs(m.s - 1) < .004) delete S.pezzi[orient][p]; else S.pezzi[orient][p] = m;
  salva();
}
function cambia(f) { const r = parti[scelta]; f(r); contieni(scelta, r, box); faiPosto(parti, box, orient, origine, scelta); disegna(); scena(); etichetta(); }
/* agganci: gli altri pezzi, il centro della console, il posto e la misura di partenza */
let agganciato = '';
function aggancia(r) {
  const z = origine[scelta], altri = vive(orient).filter(p => p !== scelta && !(SECONDE.includes(p) && !S.pezzi[orient]?.[p] && !SECONDE.includes(scelta))).map(p => parti[p]), h = altezza(scelta, r.w);
  const cerca = (v, liste) => { let m = 9, t = null; for (const [a, delta, peso = 0] of liste) { const q = Math.abs(v - a + delta) + peso; if (q < m) { m = q; t = [a - delta, a]; } } return t; };
  const lati = (c, mia) => altri.flatMap(o => { const w = c === 'x' ? o.w / 2 : altezza(PARTI.find(p => parti[p] === o), o.w) / 2; return [[o[c], 0, o === parti.schermo ? 7 : 0], [o[c] - w, -mia, 4], [o[c] + w, mia, 4]]; });
  if (Math.hypot(r.x - z.x, r.y - z.y) < 11) { r.x = z.x; r.y = z.y; righe(z.x, z.y); return scatta('casa'); }
  const X = cerca(r.x, [[z.x, 0], [box.w / 2, 0, 7], ...lati('x', r.w / 2)]), Y = cerca(r.y, [[z.y, 0], [box.h / 2, 0, 7], ...lati('y', h / 2)]);
  if (X) r.x = X[0]; if (Y) r.y = Y[0];
  righe(X?.[1], Y?.[1]); scatta(`${X?.[1]}/${Y?.[1]}`);
}
const aCasa = r => { const z = origine[scelta]; if (Math.hypot(r.x - z.x, r.y - z.y) < 24) { r.x = z.x; r.y = z.y; } };
function agganciaMisura(r) {
  const pari = { a: 'b', b: 'a', select: 'start', start: 'select', ...(orient === 'o' && { griglia: 'griglia2', griglia2: 'griglia' }) }[scelta], z = origine[scelta].w;
  const t = [z, pari && parti[pari].w].find(w => w && Math.abs(r.w / w - 1) < .06);
  if (t) r.w = t; if (t === z) aCasa(r); scatta(t ? 'm' + t : '');
}
function righe(x, y) { const a = $('#guida-x'), b = $('#guida-y'); a.classList.toggle('si', x != null); b.classList.toggle('si', y != null); if (x != null) a.style.transform = `translateX(${x - 1}px)`; if (y != null) b.style.transform = `translateY(${y - 1}px)`; }
function scatta(q) { if (q !== agganciato && q && !q.startsWith('undefined/undefined')) navigator.vibrate?.(8); agganciato = q; }
$('#piu').onclick = () => passoMisura(1); $('#meno').onclick = () => passoMisura(-1);
function passoMisura(d) { const z = iniziali()[scelta].w; cambia(r => { r.w = z * (Math.round(r.w / z * 20) + d) / 20; if (Math.abs(r.w - z) < .1) { r.w = z; aCasa(r); } }); ricorda(scelta); }   // passi del 5%, così il 100% si ritrova sempre
$('#azzera').onclick = () => { S.pezzi[orient] = {}; salva(); misura(); etichetta(); };
$('#fatto').onclick = () => { chiudiModifica(); bip(880); };
/* dal punto toccato alle misure della console, anche quando è girata */
const punto = e => { const x = e.clientX - innerWidth / 2, y = e.clientY - innerHeight / 2; return gira === 90 ? [y + box.w / 2, -x + box.h / 2] : [e.clientX - box.x, e.clientY - box.y]; };
const dita = new Map();
let presa = null;
con.addEventListener('pointerdown', e => {
  if (!html.classList.contains('modifica')) return;
  const el = e.target.closest('.parte'); if (!el) return;
  e.preventDefault(); if (!dita.size) scegli(el.dataset.p);
  con.setPointerCapture(e.pointerId); dita.set(e.pointerId, punto(e)); afferra(!!e.target.closest('.maniglia'));
});
function afferra(tira) { const r = parti[scelta], d = [...dita.values()]; presa = { ...r, d, tira, dist: d[1] && Math.hypot(d[0][0] - d[1][0], d[0][1] - d[1][1]) }; }
con.addEventListener('pointermove', e => {
  if (!dita.has(e.pointerId) || !presa) return;
  dita.set(e.pointerId, punto(e)); const d = [...dita.values()];
  cambia(r => {
    if (d[1] && presa.dist) r.w = presa.w * Math.hypot(d[0][0] - d[1][0], d[0][1] - d[1][1]) / presa.dist, agganciaMisura(r);
    else if (presa.tira) { const f = c => Math.hypot(c[0] - presa.x, c[1] - presa.y); r.w = presa.w * f(d[0]) / Math.max(12, f(presa.d[0])); agganciaMisura(r); }
    else { r.x = presa.x + d[0][0] - presa.d[0][0]; r.y = presa.y + d[0][1] - presa.d[0][1]; aggancia(r); }
  });
});
for (const n of ['pointerup', 'pointercancel']) con.addEventListener(n, e => { if (!dita.delete(e.pointerId)) return; if (dita.size) afferra(false); else { presa = null; righe(); ricorda(scelta); etichetta(); } });

/* ---------- tasti: sullo schermo e sulla tastiera ---------- */
const giu = new Set();
function premi(k) {
  if (giu.has(k)) return; giu.add(k); abbassa(k);
  if (conto.tasto(k)) return;
  if (cinema.open) { if (k === 'b') cinema.close(); else if (k === 'a') video.paused ? video.play() : video.pause(); return; }
  if (rapporto.open) { if (k === 'b') rapporto.close(); else if (k === 'su' || k === 'giu') rapporto.scrollBy({ top: (k === 'su' ? -.4 : .4) * innerHeight, behavior: calmo ? 'auto' : 'smooth' }); return; }
  if (!acceso && modo === 'menu') { if (k === 'a') premiA(); return; }
  if (html.classList.contains('modifica') || !vista || anim) return;
  if (vista === 'gioco') return motore()?.schicia(k);
  VISTE[vista][k]?.();
}
function lascia(k) { if (giu.delete(k) && riquadro) motore()?.mola(k); alza(k); }
function abbassa(k) { EL[k]?.classList.add('premuto'); if ('su giu sx dx'.split(' ').includes(k)) EL.croce.classList.add(k); }
function alza(k) { EL[k]?.classList.remove('premuto'); EL.croce.classList.remove(k); }
function molla() { [...giu].forEach(lascia); }
$$('.tondo button, .lungo button').forEach(b => {
  b.onpointerdown = e => { e.preventDefault(); b.setPointerCapture(e.pointerId); navigator.vibrate?.(10); premi(b.dataset.k); };
  b.onpointerup = b.onpointercancel = b.onlostpointercapture = () => lascia(b.dataset.k);
  b.onclick = e => { if (!e.detail) { premi(b.dataset.k); lascia(b.dataset.k); } };
});
let dir = null;
const versoDi = e => { const r = EL.croce.getBoundingClientRect(), a = e.clientX - r.left - r.width / 2, b = e.clientY - r.top - r.height / 2, [x, y] = gira === 90 ? [b, -a] : [a, b]; return Math.hypot(x, y) < r.width * .1 ? dir : Math.abs(x) > Math.abs(y) ? (x > 0 ? 'dx' : 'sx') : (y > 0 ? 'giu' : 'su'); };
const volta = d => { if (d === dir) return; if (dir) lascia(dir); dir = d; if (d) { navigator.vibrate?.(5); premi(d); } };
EL.croce.addEventListener('pointerdown', e => { if (html.classList.contains('modifica')) return; e.preventDefault(); EL.croce.setPointerCapture(e.pointerId); volta(versoDi(e)); });
EL.croce.addEventListener('pointermove', e => { if (dir) volta(versoDi(e)); });
for (const n of ['pointerup', 'pointercancel', 'lostpointercapture']) EL.croce.addEventListener(n, () => volta(null));
con.addEventListener('contextmenu', e => e.preventDefault());

const TASTIERA = { ArrowUp: 'su', ArrowDown: 'giu', ArrowLeft: 'sx', ArrowRight: 'dx', Enter: 'a', ' ': 'a', z: 'a', a: 'a', x: 'b', Backspace: 'b', Escape: 'b', Shift: 'select', p: 'start' };
addEventListener('keydown', e => {
  if (e.ctrlKey || e.metaKey || e.altKey || cinema.open || rapporto.open) return;
  const k = TASTIERA[e.key.length === 1 ? e.key.toLowerCase() : e.key], f = document.activeElement;
  if (pieno && e.key === 'Escape') { e.preventDefault(); return intero(false); }
  if (e.key.toLowerCase() === 'f' && modo === 'gioca' && !dito.matches && !f?.matches('input, textarea')) return intero(!pieno);
  if (f?.matches('input, textarea')) { if (e.key === 'Escape') { f.blur(); e.preventDefault(); } return; }
  if (html.classList.contains('modifica')) {
    if (e.key === 'Escape') return chiudiModifica();
    const m = { ArrowUp: [0, -6], ArrowDown: [0, 6], ArrowLeft: [-6, 0], ArrowRight: [6, 0] }[e.key];
    if (m) { e.preventDefault(); cambia(r => { r.x += m[0]; r.y += m[1]; }); ricorda(scelta); }
    return;
  }
  if (!k || (f?.matches('button') && f.matches(':focus-visible') && (e.key === 'Enter' || e.key === ' '))) return;
  if (!acceso && modo === 'menu') { if (k === 'a') { e.preventDefault(); if (!e.repeat) { abbassa('a'); premiA(); } } return; }
  e.preventDefault(); if (!e.repeat || (vista !== 'gioco' && 'su giu'.includes(k))) { giu.delete(k); premi(k); }
});
addEventListener('keyup', e => { const k = TASTIERA[e.key.length === 1 ? e.key.toLowerCase() : e.key]; if (k) { lascia(k); alza(k); } if (!giu.size) fuoco(); });
addEventListener('blur', molla);
/* controller: A e B, SELECT, START, croce o levetta */
const pad = new Set();
function joystick() {
  const g = joysticks();
  if (!g.length) { pad.forEach(lascia); pad.clear(); ascolta = 0; if (attesa) attesa = null; if (vista === 'comandi') rifai(); return; }
  if (vista === 'gioco' && vivo) { pad.clear(); ascolta = requestAnimationFrame(joystick); return; }   // mentre si gioca il controller lo legge il gioco
  const attivo = g.find(c => c.buttons.some(b => b.pressed)); if (attivo && attivo.id !== usato) { usato = attivo.id; if (vista === 'comandi' && !attesa) rifai(); }
  if (attesa && vista !== 'comandi') attesa = null;
  if (attesa) { ascoltaTasto(padUsato()); ascolta = requestAnimationFrame(joystick); return; }
  const ora = new Set();
  for (const c of g) {
    const m = mappaDi(c), [x = 0, y = 0] = c.axes;
    for (const k of COMANDI) if (k !== 'x' && m[k].some(v => tenuto(c, v))) ora.add(k);
    if (y < -.5) ora.add('su'); if (y > .5) ora.add('giu'); if (x < -.5) ora.add('sx'); if (x > .5) ora.add('dx');
  }
  if (zitto) { if (ora.size || g.some(c => c.buttons.some(b => b.pressed))) { ascolta = requestAnimationFrame(joystick); return; } zitto = false; }   // il tasto appena scelto non deve anche fare qualcosa
  for (const k of ora) if (!pad.has(k)) { pad.add(k); if (!acceso && modo === 'menu') { if (k === 'a') premiA(); } else premi(k); }
  for (const k of [...pad]) if (!ora.has(k)) { pad.delete(k); lascia(k); }
  ascolta = requestAnimationFrame(joystick);
}
function ascoltaTasto(c) {           // aspetta che si molli tutto, poi il primo tasto premuto diventa quello del comando
  if (performance.now() > attesa.fino) { attesa = null; return rifai(); }
  const premuto = c.buttons.findIndex(b => b.pressed), assi = [...c.axes];
  if (!attesa.libero) { if (premuto < 0) { attesa.libero = true; attesa.assi = assi; } return; }
  const n = assi.findIndex((v, i) => i > 1 && Math.abs(attesa.assi[i]) <= 1 && Math.abs(v) <= 1 && Math.abs(v) > .6 && Math.abs(v - attesa.assi[i]) > .6);
  const v = premuto >= 0 ? premuto : n >= 0 ? n + (assi[n] > 0 ? '+' : '-') : null;
  if (v === null) return;
  const m = mappaDi(c), k = attesa.k, prima = m[k];
  for (const q of COMANDI) if (q !== k && m[q].includes(v)) { m[q] = m[q].filter(z => z !== v); if (!m[q].length) m[q] = prima.filter(z => z !== v).slice(0, 1); }   // se era di un altro comando, i due si scambiano
  m[k] = [v]; mappe[c.id] = m; salvaMappe();
  attesa = null; zitto = true; bip(1319, .15); rifai();
}
let ascolta = 0;
addEventListener('gamepadconnected', () => { ascolta ||= requestAnimationFrame(joystick); if (vista === 'comandi') rifai(); });
$('#invito').onclick = () => infila();
for (const b of $$('#palco > button, #servizio button, #attrezzi button')) b.addEventListener('click', () => { b.blur(); fuoco(); });

/* ---------- via ---------- */
for (const p of FORI) $('.fori', EL[p]).innerHTML = '<i></i>'.repeat(5);
$('#nuvole').innerHTML = [[0, 0, 163, 61, 7, 1.7, 70, -10], [0, 63, 229, 86, 22, 2, 96, -60], [0, 151, 144, 73, 58, 1.8, 84, -34], [0, 226, 58, 28, 78, 2.4, 60, -48]]
  .map(([x, y, w, h, t, s, d, r]) => `<div class="nuvola" style="top:${t}%;width:${w}px;height:${h}px;background-position:${-x}px ${-y}px;--s:${s};animation-duration:${d}s;animation-delay:${r}s"></div>`).join('');
vesti(); scritte(); mostra('spento'); qui = quanto(); misura();
let atteso = 0;
let prima = 0;
function insegue(t) {                // segue lo scroll con dolcezza, anche con la rotella a scatti
  const m = quanto(), dt = Math.min(50, t - prima || 16); prima = t;
  qui = calmo || Math.abs(m - qui) < .0004 ? m : qui + (m - qui) * (1 - Math.exp(-dt / 75));
  scena();
  atteso = qui === m ? 0 : requestAnimationFrame(insegue);
}
let prec = scrollY;
addEventListener('scroll', () => {
  const d = scrollY - prec; prec = scrollY; if (corsa) return;
  if (d) verso = d; muove();
}, { passive: true });
let larga = innerWidth, alta = innerHeight;
addEventListener('resize', () => {
  if (modo === 'menu' && innerWidth === larga && matchMedia('(pointer: coarse)').matches && Math.abs(innerHeight - alta) < 160) return;
  larga = innerWidth; alta = innerHeight; misura();
});
riparti(); apriDaSola();
if (conto.chi() && !torna.si) conto.profilo().then(p => p && conto.impostazioni(p)).catch(() => {});   // colori e comandi cambiati da un altro dispositivo
}
