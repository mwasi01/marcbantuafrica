/* Marcbantu Africa — BantuTube scoped Service Worker.
   Scoped to /bantutube* so it installs as its own app.
   Does NOT interfere with the main Marcbantu service worker.
   Caches only the shell; video bytes always stream from Cloudflare. */
const CACHE = 'bantutube-shell-v2';
const SHELL = [
  '/bantutube',
  '/assets/css/bantutube.css',
  '/assets/js/bantutube.js',
  '/assets/js/api.js',
  '/assets/js/app.js',
  '/assets/icons/bantutube-192.png',
  '/assets/icons/bantutube-512.png',
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE).then((cache) =>
      Promise.all(SHELL.map((u) => cache.add(u).catch(() => {})))
    )
  );
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k)))
    )
  );
  self.clients.claim();
});

self.addEventListener('fetch', (event) => {
  const req = event.request;
  const url = new URL(req.url);

  // Never cache Cloudflare Stream video bytes
  if (url.hostname.includes('cloudflarestream.com') || url.hostname.includes('videodelivery.net')) return;
  if (url.hostname.includes('api.cloudflare.com')) return;

  // Only handle GETs for our origin
  if (req.method !== 'GET') return;
  if (url.origin !== self.location.origin) return;

  // API calls: network only
  if (url.pathname.startsWith('/api/')) return;

  // Navigation: network first, fallback to shell
  if (req.mode === 'navigate') {
    event.respondWith(
      fetch(req).catch(() => caches.match('/bantutube'))
    );
    return;
  }

  // Static assets: cache first, update in background
  event.respondWith(
    caches.match(req).then((cached) => {
      const net = fetch(req).then((res) => {
        if (res && res.ok) {
          // Clone synchronously — res.clone() must be called before res is consumed
          const copy = res.clone();
          caches.open(CACHE).then((c) => c.put(req, copy)).catch(() => {});
        }
        return res;
      }).catch(() => cached);
      return cached || net;
    })
  );
});
