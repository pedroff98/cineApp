// Service worker de Chapichungas TV: guarda la app para abrir rápido y,
// para MP4/MOV, reenvía el vídeo desde Google Drive con tu sesión.
const SHELL = 'cine-shell-v5';
const FILES = ['./', './index.html', './manifest.webmanifest', './icon-180.png', './icon-512.png'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(SHELL).then(c => c.addAll(FILES)).then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== SHELL).map(k => caches.delete(k))))
    .then(() => self.clients.claim()));
});

self.addEventListener('fetch', e => {
  const url = new URL(e.request.url);
  if (url.origin !== location.origin) return;

  // ./stream/<fileId>?t=<token>  ->  Drive alt=media con cabecera Authorization (admite Range)
  const m = url.pathname.match(/\/stream\/([\w-]+)$/);
  if (m) {
    const headers = { Authorization: 'Bearer ' + url.searchParams.get('t') };
    const range = e.request.headers.get('range');
    if (range) headers.Range = range;
    e.respondWith(fetch(`https://www.googleapis.com/drive/v3/files/${m[1]}?alt=media&supportsAllDrives=true`, { headers }));
    return;
  }

  // App: primero red, si no hay conexión la copia guardada
  if (e.request.method === 'GET') {
    e.respondWith(fetch(e.request).then(r => {
      const copy = r.clone();
      caches.open(SHELL).then(c => c.put(e.request, copy));
      return r;
    }).catch(() => caches.match(e.request).then(r => r || caches.match('./index.html'))));
  }
});
