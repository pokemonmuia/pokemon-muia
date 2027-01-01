/*
 * Pokémon Muia: account, partita online e conteggio dei giocatori.
 *
 * Lo usano la pagina principale (docs/sito/sito.js) e il gioco (web/gioca/main.ts:
 * dentro la console prende quello della pagina, da solo carica questo file).
 * Dall'altra parte c'è Supabase: istruzioni e SQL in docs/SUPABASE.md ("Account").
 *
 * La partita: il file Game.rxdata, compresso. Ogni salvataggio online ha un numero
 * che cresce. Qui si ricorda l'ultimo numero e l'impronta della partita che erano
 * uguali da tutte e due le parti, così si capisce chi è cambiato:
 *   solo online -> si scarica; solo qui -> si manda; tutti e due -> si chiede.
 * Prima di sostituire una partita se ne tiene sempre una copia: qui in
 * Game.rxdata.prima.bak, online nella colonna "riserva".
 */
{
const ATTIVO = false;                // true quando su Supabase sono stati fatti i passaggi di docs/SUPABASE.md ("Account")
const locale = ['localhost', '127.0.0.1'].includes(location.hostname), prova = locale && new URLSearchParams(location.search).get('conto');   // prove in casa: ?conto=indirizzo,chiave
const [BASE, CHIAVE] = prova ? prova.split(',') : ['https://ellahsesuazpqfjcwqyr.supabase.co', 'sb_publishable_BHeU64bQJB5X8jXLKALP7g_1elUDjR5'];   // chiave pubblica
const DOMINIO = '@giocatori.pokemonmuia.github.io';   // Supabase vuole un'email: è finta, non ci arriva niente
const FILE = 'Game.rxdata', CASA = ['mkxp-z', 'mkxp-z', 'mkxp-z', 'Saves', 'Pokemon Muia-'];   // dove il gioco tiene il salvataggio
const esc = s => String(s).replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);

const PAROLE = {
  vec: { titolo: 'Do partide diverse', testo: 'La partida su sto dispositivo e quela del tuo account no xe la stessa. Quala te vol tignir?', qui: 'Quela de qua', online: 'Quela del account', dopo: 'Decido dopo', nota: 'De quela che no te scegli resta una copia.', bolli: 'boli', bollo: 'bolo', salvata: 'salvada el' },
  it: { titolo: 'Due partite diverse', testo: 'La partita su questo dispositivo e quella del tuo account non sono la stessa. Quale vuoi tenere?', qui: 'Quella di qui', online: "Quella dell'account", dopo: 'Decido dopo', nota: 'Di quella che non scegli resta una copia.', bolli: 'bolli', bollo: 'bollo', salvata: 'salvata il' },
  en: { titolo: 'Two different games', testo: 'The game on this device and the one in your account are not the same. Which one do you want to keep?', qui: 'The one on this device', online: 'The one in my account', dopo: 'Decide later', nota: 'A copy of the other one is kept.', bolli: 'stamps', bollo: 'stamp', salvata: 'saved on' }
};
const leggi = (k, d = null) => { try { return JSON.parse(localStorage.getItem(k)) ?? d; } catch { return d; } };
const scrivi = (k, v) => { try { v === null ? localStorage.removeItem(k) : localStorage.setItem(k, JSON.stringify(v)); } catch {} };
const lingua = () => { const l = leggi('muia-sito', {}).lingua; return PAROLE[l] ? l : 'vec'; };

/* ---------- lo stato su questo dispositivo ---------- */
/* { id, nome, at, rt, scade, n, imp, sn, simp }: n e imp = partita uguale qui e online, sn e simp = lo stesso per le impostazioni */
const MIO = 'muia-account';
const stato = () => leggi(MIO), metti = q => { const s = { ...stato(), ...q }; scrivi(MIO, s); return s; };

/* ---------- rete ---------- */
class Errore extends Error { constructor(tipo, status = 0) { super(tipo); this.tipo = tipo; this.status = status; } }
async function chiama(dove, { metodo = 'POST', corpo, gettone, testa = {}, ms = 15000, ...altro } = {}) {
  const json = corpo !== undefined && !(corpo instanceof Blob);
  let r;
  try {
    r = await fetch(BASE + dove, { method: metodo, headers: { apikey: CHIAVE, ...(gettone && { Authorization: 'Bearer ' + gettone }), ...(json && { 'Content-Type': 'application/json' }), ...testa }, body: json ? JSON.stringify(corpo) : corpo, signal: AbortSignal.timeout(ms), cache: 'no-store', ...altro });
  } catch { throw new Errore('rete'); }
  if (r.ok) return r;
  let c = {}; try { c = await r.json(); } catch {}
  const k = c.error_code || c.code || '';
  throw new Errore(r.status === 429 ? 'troppi' : r.status >= 500 ? 'rete' : String(k || r.status), r.status);
}
const corpoDi = async r => { const t = await r.text(); return t ? JSON.parse(t) : null; };
const inFila = (nome, f) => navigator.locks ? navigator.locks.request(nome, f) : f();
function entrato(s) { return { at: s.access_token, rt: s.refresh_token, scade: Date.now() + (s.expires_in - 60) * 1000 }; }
const gettone = () => inFila('muia-gettone', async () => {   // uno alla volta: il gettone di rinnovo vale una volta sola
  const s = stato();
  if (!s?.rt) throw new Errore('fuori');
  if (s.at && Date.now() < s.scade) return s.at;
  try { return metti(entrato(await corpoDi(await chiama('/auth/v1/token?grant_type=refresh_token', { corpo: { refresh_token: s.rt } })))).at; }
  catch (e) { if (e.status >= 400 && e.status < 500 && e.tipo !== 'troppi') { metti({ at: null, rt: null }); avvisa(); throw new Errore('fuori'); } throw e; }
});
async function mia(dove, o = {}) {
  try { return await chiama(dove, { ...o, gettone: await gettone() }); }
  catch (e) { if (e.status !== 401) throw e; metti({ scade: 0 }); return chiama(dove, { ...o, gettone: await gettone() }); }
}
const funzione = async (nome, corpo) => corpoDi(await mia('/rest/v1/rpc/' + nome, { corpo }));
async function profilo(ms = 15000) {
  const l = await corpoDi(await mia('/rest/v1/giocatori?select=nome,impostazioni,impostazioni_n,partita,partita_n,impronta,dettagli,salvata,riserva', { metodo: 'GET', ms }));
  return l[0] || null;
}

/* ---------- la partita su questo dispositivo ---------- */
/* La cartella Saves sta nella memoria del browser (OPFS), come in web/gioca/main.ts */
async function cerca(dir, parti, livello, trovate) {
  for await (const [nome, h] of dir.entries()) {
    if (h.kind === 'directory') { if (livello < 8) await cerca(h, [...parti, nome], livello + 1, trovate); }
    else if (nome === FILE && parti.includes('Saves')) trovate.push({ parti, h });
  }
  return trovate;
}
async function radice() { try { return await navigator.storage.getDirectory(); } catch { return null; } }
async function partitaQui() {        // null se non ce n'è; se ce n'è più di una vale l'ultima salvata
  const r = await radice(); if (!r) return null;
  let saves; try { saves = await r.getDirectoryHandle('saves'); } catch { return null; }
  let meglio = null;
  for (const { parti, h } of await cerca(saves, [], 0, [])) {
    const f = await h.getFile();
    if (f.size && (!meglio || f.lastModified > meglio.quando)) meglio = { parti, f, quando: f.lastModified };
  }
  if (!meglio) return null;
  const dati = new Uint8Array(await meglio.f.arrayBuffer());
  return { parti: meglio.parti, dati, quando: meglio.quando, impronta: await impronta(dati) };
}
/* Safari non ha createWritable: lì si scrive da un lavoratore a parte */
const LAVORO = `onmessage = async e => { const { parti, nome, dati } = e.data; try { let d = await navigator.storage.getDirectory(); for (const p of parti) d = await d.getDirectoryHandle(p, { create: true });
  const a = await (await d.getFileHandle(nome, { create: true })).createSyncAccessHandle(); a.truncate(0); a.write(dati, { at: 0 }); a.flush(); a.close(); postMessage('ok'); } catch (x) { postMessage(String(x)); } };`;
async function scriviQui(parti, nome, dati) {
  parti = ['saves', ...parti];
  if (window.FileSystemFileHandle?.prototype.createWritable) {
    let d = await radice(); for (const p of parti) d = await d.getDirectoryHandle(p, { create: true });
    const w = await (await d.getFileHandle(nome, { create: true })).createWritable(); await w.write(dati); return w.close();
  }
  const u = URL.createObjectURL(new Blob([LAVORO], { type: 'text/javascript' })), w = new Worker(u);
  try { await new Promise((si, no) => { w.onmessage = e => e.data === 'ok' ? si() : no(new Error(e.data)); w.onerror = no; w.postMessage({ parti, nome, dati }); }); }
  finally { w.terminate(); URL.revokeObjectURL(u); }
}
const esadecimale = b => [...new Uint8Array(b)].map(x => x.toString(16).padStart(2, '0')).join('');
const impronta = async dati => esadecimale(await crypto.subtle.digest('SHA-256', dati));
const passaPer = async (dati, flusso) => new Uint8Array(await new Response(new Blob([dati]).stream().pipeThrough(flusso)).arrayBuffer());

/* Nome, bolli e tempo si leggono dal salvataggio (formato Marshal di Ruby): il primo "@nome" è quello di chi gioca */
function racconta(dati) {
  const t = new TextDecoder('latin1').decode(dati), dopo = k => { const s = ':' + String.fromCharCode(k.length + 5) + k, i = t.indexOf(s); return i < 0 ? '' : t.slice(i + s.length, i + s.length + 80); }, d = {};
  const numero = s => { const c = s.charCodeAt(1); if (s[0] === 'f') return parseFloat(s.slice(2, 2 + c - 5)); if (s[0] !== 'i') return NaN; if (!c) return 0; if (c > 4 && c < 128) return c - 5; if (c > 4) return NaN; let n = 0; for (let i = 0; i < c; i++) n += s.charCodeAt(2 + i) * 256 ** i; return n; };
  try { const n = dopo('@name'); if (n.startsWith('I"')) d.nome = new TextDecoder().decode(Uint8Array.from(n.slice(3, 3 + n.charCodeAt(2) - 5), c => c.charCodeAt(0))).slice(0, 20); } catch {}
  const b = dopo('@badges'); if (b[0] === '[') d.bolli = (b.slice(2).match(/^[TF0]*/)[0].match(/T/g) || []).length;
  const s = numero(dopo('@play_time')); if (s >= 0) d.secondi = Math.round(s);
  return d;
}
const tempo = s => `${Math.floor(s / 3600)}h ${String(Math.floor(s / 60) % 60).padStart(2, '0')}m`;
function riga(d, quando) {           // "Pino · 3 bolli · 12h 05m"
  const p = PAROLE[lingua()], l = [];
  if (d?.nome) l.push(d.nome);
  if (d?.bolli != null) l.push(`${d.bolli} ${d.bolli === 1 ? p.bollo : p.bolli}`);
  if (d?.secondi != null) l.push(tempo(d.secondi));
  return { uno: l.join(' · '), due: `${p.salvata} ${new Date(quando).toLocaleString(lingua() === 'en' ? 'en-GB' : 'it-IT', { day: 'numeric', month: 'long', hour: '2-digit', minute: '2-digit' })}` };
}

/* ---------- mandare e prendere la partita ---------- */
const spazio = nome => `/storage/v1/object/salvataggi/${stato().id}/${nome}`;
const togli = nomi => Promise.all(nomi.filter(Boolean).map(n => mia(spazio(n), { metodo: 'DELETE' }).catch(() => {})));
async function pulisci(p) {          // file rimasti indietro da un invio interrotto
  const l = await corpoDi(await mia('/storage/v1/object/list/salvataggi', { corpo: { prefix: stato().id, limit: 20 } }));
  await togli(l.map(x => x.name).filter(n => n !== p.partita && n !== p.riserva));
}
async function manda(q, p, scelta = false) {   // true se è andata, false se intanto è arrivata una partita da un altro dispositivo
  const nome = esadecimale(crypto.getRandomValues(new Uint8Array(12))) + '.gz', corpo = new Blob([await passaPer(q.dati, new CompressionStream('gzip'))], { type: 'application/gzip' });
  const invia = () => mia(spazio(nome), { corpo, testa: { 'Content-Type': 'application/gzip' }, ms: 60000, keepalive: corpo.size < 60000 });
  try { await invia(); } catch (e) { if (e.tipo === 'rete' || e.tipo === 'fuori') throw e; await pulisci(p ||= await profilo()); await invia(); }
  const base = scelta ? p.partita_n : stato().n || 0;
  p ||= await profilo();
  const n = await funzione('salva_partita', { p_base: base, p_file: nome, p_impronta: q.impronta, p_dettagli: { ...racconta(q.dati), parti: q.parti }, p_scelta: scelta });
  if (n === null) { await togli([nome]); return false; }
  metti({ n, imp: q.impronta });
  togli(scelta ? [p.riserva] : [p.partita]);
  return true;
}
const parteBuona = x => typeof x === 'string' && /^[^\\/\0]{1,80}$/.test(x) && x !== '.' && x !== '..';
async function prendi(p, q) {
  const r = await mia(spazio(p.partita), { metodo: 'GET', ms: 60000 }), dati = await passaPer(new Uint8Array(await r.arrayBuffer()), new DecompressionStream('gzip'));
  if (await impronta(dati) !== p.impronta) throw new Errore('rotta');
  const l = p.dettagli?.parti, parti = q?.parti || (Array.isArray(l) && l.length < 9 && l.includes('Saves') && l.every(parteBuona) ? l : CASA);
  if (q) await scriviQui(parti, FILE + '.prima.bak', q.dati);
  await scriviQui(parti, FILE, dati);
  metti({ n: p.partita_n, imp: p.impronta });
}

let chiedo = null;
function scegli(doc, q, p) {         // due partite diverse: 'qui', 'online' o null (decido dopo)
  const t = PAROLE[lingua()], a = riga(racconta(q.dati), q.quando), b = riga(p.dettagli, p.salvata), d = doc.createElement('dialog');
  const voce = (k, nome, r) => `<button type="button" data-v="${k}"><b>${nome}</b><span>${esc(r.uno)}</span><small>${esc(r.due)}</small></button>`;
  d.id = 'muia-scelta'; d.setAttribute('aria-labelledby', 'muia-scelta-t');
  d.innerHTML = `<style>#muia-scelta{box-sizing:border-box;width:min(540px,calc(100vw - 24px));max-height:calc(100vh - 24px);overflow:auto;margin:auto;padding:20px;border:3px solid #2c4687;border-radius:14px;background:#fbfbf6;color:#2b3350;font:400 19px/1.25 "Power Green",system-ui,sans-serif;user-select:none}#muia-scelta::backdrop{background:#0d1c3fcc}#muia-scelta h2{margin:0 0 .4em;font:inherit;font-size:27px;line-height:1.1;color:#2c4687}#muia-scelta p{margin:0 0 .8em}#muia-scelta button{display:block;width:100%;margin:0 0 10px;padding:12px 14px;border:3px solid #2c4687;border-radius:10px;background:#fff;color:inherit;font:inherit;text-align:left;cursor:pointer;touch-action:manipulation}#muia-scelta button:focus{background:#ffe08a;border-color:#d8432b;outline:0}#muia-scelta b,#muia-scelta span,#muia-scelta small{display:block;font-weight:400;overflow-wrap:anywhere}#muia-scelta b{color:#2c4687}#muia-scelta small{font-size:16px;color:#56607f}#muia-scelta .dopo{margin:0;text-align:center}</style>
    <h2 id="muia-scelta-t">${t.titolo}</h2><p>${t.testo}</p>${voce('qui', t.qui, a)}${voce('online', t.online, b)}<button type="button" class="dopo" data-v="">${t.dopo}</button><p style="margin:.8em 0 0"><small>${t.nota}</small></p>`;
  (doc.fullscreenElement || doc.body).append(d); d.showModal();
  const bot = [...d.querySelectorAll('button')]; bot[0].focus();
  return new Promise(si => {
    const fine = v => { if (!chiedo) return; chiedo = null; d.remove(); si(v || null); };
    const muovi = n => bot[(Math.max(0, bot.indexOf(doc.activeElement)) + n + 3) % 3].focus();
    chiedo = { su: () => muovi(-1), giu: () => muovi(1), a: () => bot[Math.max(0, bot.indexOf(doc.activeElement))].click(), b: () => fine() };   // i tasti della console
    d.onclick = e => { const k = e.target.closest('button'); if (k) fine(k.dataset.v); };
    d.oncancel = e => { e.preventDefault(); fine(); };
    d.onkeydown = e => { e.stopPropagation(); const f = { ArrowUp: 'su', ArrowDown: 'giu', x: 'b' }[e.key]; if (f) { e.preventDefault(); chiedo?.[f](); } };
  });
}

/* Prima di giocare, e appena si entra: mette d'accordo le due partite.
   Torna 'uguali', 'mandata', 'presa', 'dopo', 'fuori' o 'rete' (si gioca lo stesso con quella di qui) */
const allinea = doc => inFila('muia-partita', async () => {
  if (!api.chi()) return 'fuori';
  try {
    const [p, q] = await Promise.all([profilo(7000), partitaQui()]), s = stato();
    if (!p) return 'fuori';
    await impostazioni(p).catch(() => {});
    if (!p.partita) return q && await manda(q, p) ? 'mandata' : 'uguali';
    if (q?.impronta === p.impronta) { metti({ n: p.partita_n, imp: p.impronta }); return 'uguali'; }
    const nuovaOnline = p.partita_n !== (s.n || 0), nuovaQui = q && q.impronta !== s.imp;
    if (!q || !nuovaQui) { await prendi(p, q); return 'presa'; }
    if (!nuovaOnline) return await manda(q, p) ? 'mandata' : 'dopo';
    const v = await scegli(doc, q, p);
    if (v === 'online') { await prendi(p, q); return 'presa'; }
    if (v === 'qui') return await manda(q, p, true) ? 'mandata' : 'dopo';
    return 'dopo';
  } catch (e) { console.warn('account:', e); return e.tipo === 'fuori' ? 'fuori' : 'rete'; }
});
/* Mentre si gioca: se la partita è cambiata la manda. Torna 'mandata', 'altrove' (c'è una partita nuova da un altro dispositivo) o null */
const salvata = () => inFila('muia-partita', async () => {
  if (!api.chi()) return null;
  try {
    const q = await partitaQui(), s = stato();
    if (!q || q.impronta === s.imp || q.impronta === s.ferma) return null;
    if (await manda(q)) return 'mandata';
    metti({ ferma: q.impronta }); return 'altrove';
  } catch (e) { console.warn('account:', e); return e.tipo === 'fuori' ? 'fuori' : null; }
});

/* ---------- colori e comandi ---------- */
/* Suono, luminosità e forma della console restano di ogni dispositivo */
const DEL_SITO = ['lingua', 'scocca', 'tasti', 'schedina', 'pezzi', 'visto'];
const raccolte = () => { const s = leggi('muia-sito', {}); return { sito: Object.fromEntries(DEL_SITO.filter(k => k in s).map(k => [k, s[k]])), joystick: leggi('muia-joystick', {}), tastiera: leggi('muia-tasti-v1') }; };
const ordina = v => Array.isArray(v) ? v.map(ordina) : v && typeof v === 'object' ? Object.fromEntries(Object.keys(v).sort().map(k => [k, ordina(v[k])])) : v;   // il database cambia l'ordine delle voci
const firma = v => JSON.stringify(ordina(v));
async function impostazioni(p) {     // quelle online vincono se sono più nuove, se no si mandano quelle di qui
  const s = stato(), qui = raccolte();
  if (p?.impostazioni && p.impostazioni_n !== (s.sn || 0)) {
    const o = p.impostazioni, colore = k => /^#[0-9a-f]{6}$/i.test(o.sito?.[k]), sito = {};
    if (firma(o) !== firma(qui)) {
      for (const k of DEL_SITO) if (o.sito && k in o.sito && (!['scocca', 'tasti', 'schedina'].includes(k) || colore(k))) sito[k] = o.sito[k];
      scrivi('muia-sito', { ...leggi('muia-sito', {}), ...sito }); scrivi('muia-joystick', o.joystick || {}); scrivi('muia-tasti-v1', o.tastiera ?? null);
      api.cambiateOnline?.();
    }
    metti({ sn: p.impostazioni_n, simp: firma(raccolte()) }); return;
  }
  if (firma(qui) === s.simp) return;
  const sn = await funzione('salva_impostazioni', { p: qui }); metti({ sn, simp: firma(qui) });
}
let fraPoco = 0;
function cambiate() {                // chiamata a ogni ritocco: si manda quando ci si ferma
  if (!api.chi()) return;
  clearTimeout(fraPoco); fraPoco = setTimeout(() => impostazioni().catch(() => {}), 2500);
}

/* ---------- entrare e uscire ---------- */
const posta = nome => nome.trim().toLowerCase() + DOMINIO;
function dentro(s) {
  const prima = stato(), stesso = prima?.id === s.user.id;   // stesso account di prima: si sa già che cosa era uguale
  scrivi(MIO, { ...(stesso ? prima : {}), id: s.user.id, nome: s.user.user_metadata?.nome || s.user.email.split('@')[0], ...entrato(s) });
}
async function entra(nome, password) {
  dentro(await corpoDi(await chiama('/auth/v1/token?grant_type=password', { corpo: { email: posta(nome), password } })));
  let codice = null;
  if (!await profilo()) codice = await funzione('nuovo_codice', { p_password: password });   // iscrizione rimasta a metà
  avvisa(); return codice;
}
async function iscrivi(nome, password) {
  const s = await corpoDi(await chiama('/auth/v1/signup', { corpo: { email: posta(nome), password, data: { nome: nome.trim() } } }));
  if (!s.access_token) throw new Errore('spento');   // in Supabase è ancora acceso "Confirm email"
  dentro(s);
  const codice = await funzione('nuovo_codice', { p_password: password });
  avvisa(); return codice;
}
async function recupera(nome, codice, password) {
  const nuovo = await corpoDi(await chiama('/rest/v1/rpc/recupera_account', { corpo: { p_nome: nome, p_codice: codice, p_password: password } }));
  await entra(nome, password).catch(() => {}); return nuovo;
}
async function esci() {              // la partita resta su questo dispositivo
  await salvata(); const s = stato();
  if (s?.at) chiama('/auth/v1/logout?scope=local', { gettone: s.at }).catch(() => {});
  metti({ at: null, rt: null, nome: null }); avvisa();
}
async function cancella(password) {
  await chiama('/auth/v1/token?grant_type=password', { corpo: { email: posta(stato().nome), password } });   // prima si controlla la password, poi si toglie tutto
  const l = await corpoDi(await mia('/storage/v1/object/list/salvataggi', { corpo: { prefix: stato().id, limit: 20 } }));
  await togli(l.map(x => x.name)); await funzione('cancella_account', { p_password: password });
  scrivi(MIO, null); avvisa();
}
const avvisa = () => { try { api.cambiato?.(); } catch {} };

/* ---------- quanti giocano ---------- */
/* Si manda solo "uno in più": chi sta giocando lo sa solo questo dispositivo */
let conta = 0, ultimo = 0;
async function battito() {
  if (document.hidden || Date.now() - ultimo < 290000) return;
  ultimo = Date.now();
  const oggi = new Date().toLocaleDateString('sv-SE', { timeZone: 'Europe/Rome' }), v = leggi('muia-contato', '');
  try { await chiama('/rest/v1/rpc/conta', { corpo: { p_giorno: v !== oggi, p_mese: v.slice(0, 7) !== oggi.slice(0, 7), p_nuovo: !v } }); scrivi('muia-contato', oggi); } catch {}
}

const api = window.MuiaAccount = {
  attivo: ATTIVO || !!prova,
  chi: () => { const s = api.attivo && stato(); return s?.rt ? s.nome : null; },
  profilo, allinea, salvata, impostazioni, cambiate, entra, iscrivi, recupera, esci, cancella, riga,
  nuovoCodice: password => funzione('nuovo_codice', { p_password: password }),
  tasto: k => chiedo ? (chiedo[k]?.(), true) : false,   // i tasti della console mentre si sceglie la partita
  gioca() { if (api.attivo && !conta) { battito(); conta = setInterval(battito, 300000); } },
  smetti() { clearInterval(conta); conta = 0; },
  cambiato: null, cambiateOnline: null
};
addEventListener('storage', e => { if (e.key === 'muia-tasti-v1' || e.key === 'muia-joystick') cambiate(); });   // cambiati dentro al gioco
}
