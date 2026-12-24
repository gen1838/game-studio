// node fixtures/serve.mjs [port]   then open http://localhost:8123/fixtures/index.html
// Serves the folder above fixtures/, so your ui.js is at /ui.js.
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';

const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml', '.png': 'image/png', '.woff2': 'font/woff2' };
export function serve(root, port = 0, fixtures = path.join(root, 'fixtures')) {
  const server = http.createServer((req, res) => {
    const url = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    const inside = url.startsWith('/fixtures/');
    const base = inside ? fixtures : root, file = path.join(base, path.normalize(inside ? url.slice(9) : url));
    if (!file.startsWith(path.resolve(base)) || !fs.existsSync(file) || fs.statSync(file).isDirectory()) { res.writeHead(404); return res.end(); }
    res.writeHead(200, { 'content-type': TYPES[path.extname(file)] ?? 'application/octet-stream', 'cache-control': 'no-store' });
    fs.createReadStream(file).pipe(res);
  });
  return new Promise((ok) => server.listen(port, '127.0.0.1', () => ok(server)));
}
if (process.argv[1]?.endsWith('serve.mjs')) {
  const root = path.resolve(path.dirname(process.argv[1]), '..');
  const server = await serve(root, Number(process.argv[2] ?? 8123));
  console.log(`http://localhost:${server.address().port}/fixtures/index.html`);
}
