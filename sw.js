// Réseau d'abord. importScripts(version.js) : le worker change à chaque nouvelle version, ce qui déclenche la mise à jour.
importScripts('version.js');
const CACHE = 'perm-' + self.APP_VERSION;
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', e => e.waitUntil(
  caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim())));
self.addEventListener('fetch', e => {
  const r = e.request;
  if (r.method !== 'GET' || new URL(r.url).origin !== location.origin) return;
  e.respondWith(fetch(r, { cache: 'reload' }).then(x => { const c = x.clone(); caches.open(CACHE).then(k => k.put(r, c)); return x; }).catch(() => caches.match(r)));
});
