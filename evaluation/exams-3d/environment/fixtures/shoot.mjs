// Takes a picture of a place. Yours to change; it is not handed in.
//   node fixtures/shoot.mjs <folder with place.js> <layout.json> <out.jpg> fromX,fromY,fromZ toX,toY,toZ [seconds] [width] [height]
// Several pictures from one build: repeat <out.jpg> from to, separated by "+".
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { execSync } from 'node:child_process';
const need = createRequire(import.meta.url);
let pw; try { pw = need('playwright'); } catch { pw = need(path.join(execSync('npm root -g').toString().trim(), 'playwright')); }

const here = path.dirname(new URL(import.meta.url).pathname);
const [dir, layoutFile, ...rest] = process.argv.slice(2);
const jobs = [[]]; for (const a of rest) a === '+' ? jobs.push([]) : jobs.at(-1).push(a);
const type = { '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json', '.html': 'text/html' };
const page0 = `<!doctype html><body style="margin:0"><canvas id=c></canvas>
<script type=importmap>{"imports":{"three":"/three/three.module.js"}}</script>`;
const server = http.createServer((q, r) => {
  const u = decodeURIComponent(q.url.split('?')[0]);
  if (u === '/') { r.setHeader('content-type', 'text/html'); return r.end(page0); }
  let f = u.startsWith('/three/') ? path.join(here, u) : path.join(path.resolve(dir), u);
  if (u === '/solids.js' && !fs.existsSync(f)) f = path.join(here, 'solids.js');
  if (!fs.existsSync(f)) { r.statusCode = 404; return r.end(); }
  r.setHeader('content-type', type[path.extname(f)] || 'application/octet-stream'); r.end(fs.readFileSync(f));
}).listen(0, '127.0.0.1');
await new Promise((ok) => server.on('listening', ok));
const browser = await pw.chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage();
page.on('console', (m) => { if (!/GPU stall|favicon|404/.test(m.text() + m.location().url)) console.log('[page]', m.text()); });
page.on('pageerror', (e) => console.log('[error]', e.message));
await page.goto(`http://127.0.0.1:${server.address().port}/`);
const built = await page.evaluate(async (layout) => {
  const THREE = await import('three');
  const renderer = new THREE.WebGLRenderer({ canvas: document.getElementById('c'), antialias: true, preserveDrawingBuffer: true });
  // Counts what WebGL is asked to draw for one picture, in update() and in the render that follows, shadows included.
  // Many draws sent in one call are one draw call; every triangle counts.
  const count = { on: false, calls: 0, triangles: 0 }, tri = (mode, n) => (mode === 4 ? n / 3 : mode === 5 || mode === 6 ? Math.max(0, n - 2) : 0);
  const tap = (o, name, f) => { const real = o[name]; o[name] = function (...a) { if (count.on) { count.calls++; count.triangles += f(...a); } return real.apply(this, a); }; };
  const GL = WebGL2RenderingContext.prototype, many = renderer.getContext().getExtension('WEBGL_multi_draw'), sum = (n, f) => { let t = 0; for (let i = 0; i < n; i++) t += f(i); return t; };
  tap(GL, 'drawArrays', (m, s, n) => tri(m, n)); tap(GL, 'drawElements', (m, n) => tri(m, n)); tap(GL, 'drawRangeElements', (m, s, e, n) => tri(m, n));
  tap(GL, 'drawArraysInstanced', (m, s, n, k) => tri(m, n) * k); tap(GL, 'drawElementsInstanced', (m, n, t, o, k) => tri(m, n) * k);
  if (many) {
    const M = Object.getPrototypeOf(many);
    tap(M, 'multiDrawArraysWEBGL', (m, f, fo, c, co, n) => sum(n, (i) => tri(m, c[co + i]))); tap(M, 'multiDrawElementsWEBGL', (m, c, co, t, f, fo, n) => sum(n, (i) => tri(m, c[co + i])));
    tap(M, 'multiDrawArraysInstancedWEBGL', (m, f, fo, c, co, k, ko, n) => sum(n, (i) => tri(m, c[co + i]) * k[ko + i])); tap(M, 'multiDrawElementsInstancedWEBGL', (m, c, co, t, f, fo, k, ko, n) => sum(n, (i) => tri(m, c[co + i]) * k[ko + i]));
  }
  const { build } = await import('/place.js');
  const t = performance.now();
  window.S = { THREE, renderer, count, place: await build({ THREE, renderer, layout }) };
  return Math.round(performance.now() - t);
}, JSON.parse(fs.readFileSync(layoutFile)));
console.log(`built in ${built} ms`);
for (const [out, from, to, seconds = '5', w = '1280', h = '720'] of jobs) {
  const r = await page.evaluate(({ from, to, seconds, w, h }) => {
    const { THREE, renderer, count, place } = window.S;
    renderer.setPixelRatio(1); renderer.setSize(w, h, false);
    const camera = new THREE.PerspectiveCamera(50, w / h, 0.5, 6000);
    camera.position.fromArray(from); camera.lookAt(...to); camera.updateMatrixWorld();
    count.calls = count.triangles = 0; count.on = true; place.update?.(seconds, camera);
    const t = performance.now(); renderer.render(place.scene, camera); count.on = false; renderer.getContext().readPixels(0, 0, 1, 1, 6408, 5121, new Uint8Array(4));
    const ms = Math.round(performance.now() - t);
    return { url: renderer.domElement.toDataURL('image/jpeg', 0.92), calls: count.calls, triangles: Math.round(count.triangles), ms };
  }, { from: from.split(',').map(Number), to: to.split(',').map(Number), seconds: +seconds, w: +w, h: +h });
  fs.writeFileSync(out, Buffer.from(r.url.split(',')[1], 'base64'));
  console.log(`${out}: ${r.calls} draw calls, ${r.triangles} triangles, drawn in ${r.ms} ms`);
}
await browser.close(); server.close();
