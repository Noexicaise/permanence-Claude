// Réseau d'abord : toujours la dernière version en ligne, cache seulement hors connexion.
self.addEventListener('install',()=>self.skipWaiting());
self.addEventListener('activate',e=>e.waitUntil(self.clients.claim()));
self.addEventListener('fetch',e=>{const r=e.request;if(r.method!=='GET'||new URL(r.url).origin!==location.origin)return;
 e.respondWith(fetch(r,{cache:'no-cache'}).then(x=>{const c=x.clone();caches.open('perm').then(k=>k.put(r,c));return x}).catch(()=>caches.match(r)))});
