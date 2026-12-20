/* Service worker: deixa o app abrir sem internet e sempre busca a versão nova
   quando há sinal (rede primeiro, cópia guardada se a rede falhar ou demorar). */
const CACHE = 'wsb-v2';
const CORE = ['./', './index.html', './config.js', './vendor/supabase.js', './manifest.webmanifest', './icons/icon-192.png', './icons/icon-512.png'];
self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(CORE)).then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  const fonte = url.hostname === 'fonts.googleapis.com' || url.hostname === 'fonts.gstatic.com';
  if (url.origin !== location.origin && !fonte) return; // Supabase e outros: direto na rede
  e.respondWith((async () => {
    const cache = await caches.open(CACHE);
    const rede = fetch(req).then(r => {
      if (r && (r.ok || r.type === 'opaque')) cache.put(req, r.clone());
      return r;
    });
    const guardado = await cache.match(req, { ignoreSearch: req.mode === 'navigate' });
    if (!guardado) return rede.catch(() => caches.match('./index.html'));
    if (fonte) { rede.catch(() => {}); return guardado; }
    const lento = new Promise(r => setTimeout(() => r(null), 4000));
    try { return (await Promise.race([rede, lento])) || guardado; } catch { return guardado; }
  })());
});
