// Prima la rete (così l'editor è sempre aggiornato), poi la copia salvata se manca internet.
const NOME = 'muia-editor', FILE = ['./', 'manifest.webmanifest', 'icona-192.png', 'icona-512.png'];
self.addEventListener('install', e => { self.skipWaiting(); e.waitUntil(caches.open(NOME).then(c => c.addAll(FILE))); });
self.addEventListener('activate', e => e.waitUntil(self.clients.claim()));
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET' || new URL(e.request.url).origin !== location.origin) return;
  e.respondWith((async () => {
    const c = await caches.open(NOME);
    try { const r = await fetch(e.request.url, { cache: 'no-cache', signal: AbortSignal.timeout(6000) }); if (r.ok) await c.put(e.request.url, r.clone()); return r; }
    catch (x) { const r = await c.match(e.request.url, { ignoreSearch: true }); if (r) return r; throw x; }
  })());
});
