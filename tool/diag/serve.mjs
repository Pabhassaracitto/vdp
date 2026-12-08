// Temporary diagnostic static server (gzip like a CDN), serves <dir> under /vdp/.
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';
const [,, dir, port] = process.argv;
const types = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json', '.wasm': 'application/wasm', '.png': 'image/png', '.ttf': 'font/ttf', '.otf': 'font/otf', '.bin': 'application/octet-stream', '.css': 'text/css', '.symbols': 'text/plain', '.txt': 'text/plain', '.md': 'text/plain' };
const gz = new Set(['.html', '.js', '.mjs', '.json', '.wasm', '.ttf', '.otf', '.css', '.bin', '.txt']);
http.createServer((req, res) => {
  let p = decodeURIComponent(req.url.split('?')[0]);
  if (!p.startsWith('/vdp/')) { res.writeHead(302, { Location: '/vdp/' }); return res.end(); }
  p = p.slice(5) || 'index.html';
  let f = path.join(dir, p);
  if (fs.existsSync(f) && fs.statSync(f).isDirectory()) f = path.join(f, 'index.html');
  if (!fs.existsSync(f)) { res.writeHead(404); return res.end('not found'); }
  const ext = path.extname(f);
  const headers = { 'Content-Type': types[ext] || 'application/octet-stream', 'Cache-Control': 'max-age=600' };
  if (gz.has(ext) && /gzip/.test(req.headers['accept-encoding'] || '')) {
    headers['Content-Encoding'] = 'gzip';
    res.writeHead(200, headers);
    fs.createReadStream(f).pipe(zlib.createGzip({ level: 6 })).pipe(res);
  } else {
    res.writeHead(200, headers);
    fs.createReadStream(f).pipe(res);
  }
}).listen(Number(port), '127.0.0.1');
