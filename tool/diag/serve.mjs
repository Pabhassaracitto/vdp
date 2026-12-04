// Temporary diagnostic static server: serves <dir> under /vdp/ like GitHub Pages.
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
const [,, dir, port] = process.argv;
const types = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json', '.wasm': 'application/wasm', '.png': 'image/png', '.ttf': 'font/ttf', '.otf': 'font/otf', '.bin': 'application/octet-stream', '.css': 'text/css', '.symbols': 'text/plain' };
http.createServer((req, res) => {
  let p = decodeURIComponent(req.url.split('?')[0]);
  if (!p.startsWith('/vdp/')) { res.writeHead(302, { Location: '/vdp/' }); return res.end(); }
  p = p.slice(5) || 'index.html';
  let f = path.join(dir, p);
  if (fs.existsSync(f) && fs.statSync(f).isDirectory()) f = path.join(f, 'index.html');
  if (!fs.existsSync(f)) { res.writeHead(404); return res.end('not found'); }
  res.writeHead(200, { 'Content-Type': types[path.extname(f)] || 'application/octet-stream', 'Cache-Control': 'max-age=600' });
  fs.createReadStream(f).pipe(res);
}).listen(Number(port), '127.0.0.1');
