// Offline shell: cache-first for same-origin static files, network-only for everything else (API calls are never cached).
const CACHE = 'rakiza-v2';
const SHELL = ['./', 'index.html', 'manifest.webmanifest', 'css/app.css', 'css/fonts-inter.css', 'css/fonts-plex.css',
  'js/main.js', 'js/schema.js', 'js/i18n.js', 'js/ui.js', 'js/data.js', 'js/auth.js', 'js/config.js',
  'fonts/plex-arabic-400.woff2', 'fonts/plex-arabic-500.woff2', 'fonts/plex-arabic-600.woff2', 'fonts/plex-arabic-700.woff2', 'fonts/inter-latin.woff2', 'fonts/inter-latin-ext.woff2',
  'icons/icon-192.png', 'icons/icon-512.png', 'icons/favicon.svg'];
self.addEventListener('install', (e) => { e.waitUntil(caches.open(CACHE).then((c) => c.addAll(SHELL)).then(() => self.skipWaiting())); });
self.addEventListener('activate', (e) => { e.waitUntil(caches.keys().then((ks) => Promise.all(ks.filter((k) => k !== CACHE).map((k) => caches.delete(k)))).then(() => self.clients.claim())); });
self.addEventListener('fetch', (e) => {
  const u = new URL(e.request.url);
  if (e.request.method !== 'GET' || u.origin !== self.location.origin) return;
  e.respondWith(fetch(e.request).then((r) => { const copy = r.clone(); caches.open(CACHE).then((c) => c.put(e.request, copy)); return r; }).catch(() => caches.match(e.request).then((m) => m || caches.match('index.html'))));
});
