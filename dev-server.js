// Tiny local dev server: no dependencies, auto-reloads the browser when a file changes.
// Run with: npm run dev   (then open http://localhost:3000)
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
const port = Number(process.env.PORT) || 3000;
const types = { '.html':'text/html; charset=utf-8', '.js':'text/javascript; charset=utf-8', '.css':'text/css; charset=utf-8',
  '.json':'application/json', '.svg':'image/svg+xml', '.png':'image/png', '.jpg':'image/jpeg', '.pdf':'application/pdf', '.sql':'text/plain; charset=utf-8' };
const reloadScript = `<script>new EventSource('/__reload').onmessage=()=>location.reload()</script>`;
const clients = new Set();

// Recursive watching is not supported on Linux before Node 20: fall back to no auto-reload instead of crashing.
try {
  let timer;
  fs.watch(root, { recursive: true }, (_, file) => {
    if (file && /node_modules|\.git/.test(file)) return;
    clearTimeout(timer); // editors fire several events per save: reload once
    timer = setTimeout(() => clients.forEach(res => res.write('data: reload\n\n')), 80);
  });
} catch (e) { console.warn('  Auto-reload is off (' + e.code + '). Refresh the page by hand after edits.'); }

http.createServer((req, res) => {
  let url;
  try { url = decodeURIComponent(req.url.split('?')[0]); }
  catch { res.writeHead(400).end('Bad request'); return; } // a malformed URL like /%E0 used to crash the server
  if (url === '/__reload') {
    res.writeHead(200, { 'Content-Type': 'text/event-stream', 'Cache-Control': 'no-cache', Connection: 'keep-alive' });
    clients.add(res); req.on('close', () => clients.delete(res)); return;
  }
  let file = path.join(root, url === '/' ? 'index.html' : url);
  // root + separator, so a sibling folder like "pagewise-old" cannot be reached with ../
  if (file !== root && !file.startsWith(root + path.sep)) { res.writeHead(403).end('Forbidden'); return; }
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404, { 'Content-Type': 'text/plain' }).end('Not found'); return; }
    const ext = path.extname(file);
    if (ext === '.html') data = data.toString().replace('</body>', reloadScript + '</body>');
    res.writeHead(200, { 'Content-Type': types[ext] || 'application/octet-stream', 'Cache-Control': 'no-store' }).end(data);
  });
}).listen(port, () => console.log(`\n  Pagewise is running at http://localhost:${port}\n  Edit a file and the page reloads. Press Ctrl+C to stop.\n`));
