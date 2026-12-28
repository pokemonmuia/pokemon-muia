/*
 * Pokémon Muia: programma in background della pagina principale.
 *
 * Il gioco gira in un riquadro dentro la console del sito e il suo motore
 * funziona solo se anche la pagina che lo contiene arriva con le intestazioni
 * COOP/COEP, che GitHub Pages non manda. Qui si aggiungono alla pagina
 * principale e ai file di /gioca/ (finché non subentra web/gioca/sw.js, che ha
 * la precedenza lì dentro). Tutto il resto del sito passa senza essere toccato
 * e non si tiene nessuna copia.
 */
const RADICE = new URL(self.registration.scope).pathname;
const SENZA_CREDENZIALI = !/Chrome\/|Firefox\//.test(self.navigator.userAgent); // come web/gioca/sw.js

self.addEventListener("install", () => self.skipWaiting());
self.addEventListener("activate", (ev) => ev.waitUntil(self.clients.claim()));

self.addEventListener("fetch", (ev) => {
  const r = ev.request;
  const u = new URL(r.url);
  if (u.origin !== self.location.origin || (r.cache === "only-if-cached" && r.mode !== "same-origin")) {
    return;
  }
  const casa = r.mode === "navigate" && (u.pathname === RADICE || u.pathname === RADICE + "index.html");
  if (casa || u.pathname.startsWith(RADICE + "gioca/")) {
    ev.respondWith(fetch(r).then(conIntestazioni));
  }
});

const conIntestazioni = (risposta) => {
  if (risposta.status === 0) {
    return risposta;
  }
  const h = new Headers(risposta.headers);
  h.set("Cross-Origin-Embedder-Policy", SENZA_CREDENZIALI ? "credentialless" : "require-corp");
  h.set("Cross-Origin-Opener-Policy", "same-origin");
  return new Response(risposta.body, { status: risposta.status, statusText: risposta.statusText, headers: h });
};
