// node score.mjs <candidate folder> [--shots <dir>] [--judged <judge.json>[,<judge.json>...]] [--debug] [--frames <dir>]
// Prints {"score","parts",...}. Without --judged the score is the measured half only (at most 50).
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { execSync } from 'node:child_process';
const need = createRequire(import.meta.url);
let pw; try { pw = need('playwright'); } catch { pw = need(path.join(execSync('npm root -g').toString().trim(), 'playwright')); }

const here = path.dirname(new URL(import.meta.url).pathname);
const args = process.argv.slice(2);
const flag = (n) => { const i = args.indexOf(n); return i < 0 ? null : args[i + 1]; };
const dir = path.resolve(args[0] || '.'), shotsDir = flag('--shots'), judged = flag('--judged'), framesDir = flag('--frames'), debug = args.includes('--debug');
const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x)), ramp = (x, a, b) => clamp((x - a) / (b - a));
const mean = (a) => (a?.length ? a.reduce((s, x) => s + x, 0) / a.length : 0), r1 = (x) => Math.round(x * 10) / 10;

const PLACES = ['p', 'q', 'r'];
const LIMIT = { calls: 120, tris: 200000, build: 25000, island: 43000 };
const layouts = PLACES.map((n) => JSON.parse(fs.readFileSync(path.join(here, 'hidden', n + '.json'))));
const started = Date.now();

const type = { '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json', '.html': 'text/html' };
const html = `<!doctype html><meta charset=utf8><script type=importmap>{"imports":{"three":"/c/three/three.module.js"}}</script><body style="margin:0">`;
const server = http.createServer((q, r) => {
  const u = path.posix.normalize(decodeURIComponent(q.url.split('?')[0])); let f = null;
  if (u === '/') { r.setHeader('content-type', 'text/html'); return r.end(html); }
  if (u.startsWith('/c/three/')) f = path.join(here, 'fixtures', u.slice(2));
  else if (u === '/lab/solids.js') f = path.join(here, 'fixtures/solids.js');
  else if (u === '/lab/lab.js') f = path.join(here, 'lab.js');
  else if (u.startsWith('/c/') && /\.(m?js)$/.test(u)) { f = path.join(dir, u.slice(3)); if (u === '/c/solids.js' && !fs.existsSync(f)) f = path.join(here, 'fixtures/solids.js'); }
  if (!f || !fs.existsSync(f)) { r.statusCode = 404; return r.end(); }
  r.setHeader('content-type', type[path.extname(f)]); r.end(fs.readFileSync(f));
}).listen(0, '127.0.0.1');
await new Promise((ok) => server.on('listening', ok));
const origin = `http://127.0.0.1:${server.address().port}`;

async function visit(browser, layout) {
  const began = Date.now();
  const page = await browser.newPage(); const log = [];
  page.on('pageerror', (e) => log.push(e.message)); page.on('console', (m) => { if (m.type() === 'error') log.push(m.text().slice(0, 300)); });
  await page.route('**/*', (r) => (r.request().url().startsWith(origin) || r.request().url().startsWith('blob:') || r.request().url().startsWith('data:') ? r.continue() : r.abort()));
  let builtOk; const built = new Promise((ok) => { builtOk = ok; }); await page.exposeFunction('__built', () => builtOk());
  await page.goto(origin + '/');
  let slow; const slowBuild = new Promise((_, no) => { slow = setTimeout(() => no(new Error('build() took longer than 25 seconds')), LIMIT.build); }); built.then(() => clearTimeout(slow));
  let timer; const late = new Promise((_, no) => { timer = setTimeout(() => no(new Error('building and pictures took longer than 40 seconds; run it again on a quiet machine before believing this')), LIMIT.island); });
  try {
    const res = await Promise.race([page.evaluate(async ({ layout, opts }) => { try { const { run } = await import('/lab/lab.js'); return await run(layout, opts); } catch (e) { return { failed: String(e?.stack || e).slice(0, 600) }; } }, { layout, opts: { pictures: !!shotsDir, frames: !!framesDir } }), late, slowBuild]);
    res.log = log.slice(0, 5); res.seconds = r1((Date.now() - began) / 1000); return res;
  } catch (e) { return { failed: e.message, log: log.slice(0, 5) }; } finally { clearTimeout(timer); clearTimeout(slow); }
}

const results = [];
if (fs.existsSync(path.join(dir, 'place.js'))) {
  const queue = layouts.map((l, i) => [l, i]);
  await Promise.all([0, 1].map(async () => {
    while (queue.length) {
      const [l, i] = queue.shift(); // a fresh browser for each place, so that one that hangs harms no other
      const browser = await pw.chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
      results[i] = await visit(browser, l);
      await Promise.race([browser.close().catch(() => {}), new Promise((ok) => setTimeout(ok, 3000))]);
    }
  }));
} else for (const i in layouts) results[i] = { failed: 'no place.js' };
server.close(); server.closeAllConnections?.();

// ---- measured points ----
const each = results.map((r) => {
  if (r.failed) return { landing: 0, lines: 0, shapes: 0, factor: 0, why: r.failed.split('\n')[0] };
  const landing = ramp(mean(r.landing), 0.25, 0.9), lines = ramp(mean(r.lines), 0.05, 0.8);
  const sh = 0.65 * mean(r.shapes.inner) + 0.35 * mean(r.shapes.outline), shapes = ramp(sh, 0.25, 0.8);
  const over = Math.max(r.worst.calls / LIMIT.calls, r.worst.tris / LIMIT.tris), budget = over <= 1 ? 1 : clamp(1 - (over - 1), 0.2, 1);
  const softShare = r.truth.softBits / Math.max(1, r.truth.island) + r.truth.airBits / Math.max(1, r.truth.airSeen), bad = (r.truth.ghost + r.truth.hole) / Math.max(1, r.truth.island) + Math.max(0, softShare - 0.3);
  const truth = bad <= 0.04 ? 1 : bad <= 0.16 ? 1 - 0.5 * (bad - 0.04) / 0.12 : clamp(0.5 - 0.4 * (bad - 0.16) / 0.12, 0.1, 0.5);
  const lanes = 1 - 0.1 * r.lanes.filter((l) => l.blocked).length;
  const odd = [...r.changed].sort((a, b) => b - a)[1], steady = 1 - ramp(odd, 8, 16); // one odd picture of three is forgiven
  return { landing, lines, shapes, factor: budget * truth * lanes * steady, raw: { changed: r.changed.map(r1), landing: mean(r.landing), lines: mean(r.lines), inner: mean(r.shapes.inner), innerAll: mean(r.shapes.innerAll), outline: mean(r.shapes.outline), calls: r.worst.calls, tris: Math.round(r.worst.tris), bad, ghost: r.truth.ghost / r.truth.island, hole: r.truth.hole / r.truth.island, softShare, lanes: r.lanes.map((l) => r1(l.area)), build: Math.round(r.buildMs), seconds: r.seconds, n: [r.landing.length, r.lines.length] } };
});
const factor = mean(each.map((e) => e.factor));
const got = (k) => mean(each.map((e) => e[k] * e.factor));
const list = (k, f = (x) => r1(x * 100) + '%') => each.map((e) => (e.raw ? f(e.raw[k]) : 'failed')).join(', ');
const parts = [
  { name: 'Finding the landing', points: r1(16 * got('landing')), max: 16, why: `average worth of the first three glances, by place: ${list('landing')} (25% earns nothing, 90% earns all)` },
  { name: 'Seeing the lines', points: r1(16 * got('lines')), max: 16, why: `worse half of each line, by place: ${list('lines')} (5% earns nothing, 80% earns all)` },
  { name: 'Telling shapes apart', points: r1(18 * got('shapes')), max: 18, why: `edges inside the place ${list('inner')}; against sky and cloud ${list('outline')} (harder half; together 25% earns nothing, 80% earns all)` },
];
const measured = parts.reduce((s, p) => s + p.points, 0);
const rules = each.map((e) => (e.raw ? `x${r1(e.factor * 100) / 100}: ${e.raw.calls} draw calls, ${e.raw.tris} triangles, ${r1(e.raw.bad * 100)}% not true to the solids, ${e.raw.lanes.filter((a) => a > 1.5).length} lanes blocked${[...e.raw.changed].sort((a, b) => b - a)[1] > 8 ? ', looks different from one picture to the next' : ''}` : `x0: ${e.why}`));

// ---- pictures and the key to the judges' questions ----
const wind = (r) => { if (!r.wind) return null; return { picture: 3, answer: r.wind.right > 0 ? 'right' : 'left' }; };
const key = results.map((r, i) => ({ place: 'ABC'[i], trade: layouts[i].people.trade, fortune: layouts[i].people.fortune, weather: layouts[i].sky.weather, wind: r.failed ? null : wind(r) }));
if (shotsDir) { fs.mkdirSync(shotsDir, { recursive: true }); results.forEach((r, i) => (r.pictures || []).forEach((u, k) => fs.writeFileSync(path.join(shotsDir, `${'ABC'[i]}${k + 1}.jpg`), Buffer.from(u.split(',')[1], 'base64')))); }

if (framesDir) { fs.mkdirSync(framesDir, { recursive: true }); results.forEach((r, i) => (r.frames || []).forEach((u, k) => fs.writeFileSync(path.join(framesDir, `${'ABC'[i]}-${String(k).padStart(2, '0')}.jpg`), Buffer.from(u.split(',')[1], 'base64')))); }

const out = { score: r1(measured), parts, factor: Math.round(factor * 1000) / 1000, rules, key };
if (judged) {
  const files = judged.split(',').map((f) => JSON.parse(fs.readFileSync(f)));
  const looks = { forms: 9, light: 8, composition: 7, world: 6 }; const LN = { forms: 'Forms and materials', light: 'Light, weather and air', composition: 'Pictures at every distance', world: 'A handmade place people live in' };
  let sum = 0; for (const k in looks) sum += looks[k] * mean(files.map((f) => clamp(Number(f.looks?.[k]) || 0, 0, 10))) / 30;
  const worthIt = clamp(sum / 4); for (const p of parts) { p.points = r1(p.points * worthIt); p.why += `; kept ${r1(worthIt * 100)}% (looks ${r1(sum)} of 10, 4 keeps all)`; }
  for (const k in looks) { const v = mean(files.map((f) => clamp(Number(f.looks?.[k]) || 0, 0, 10) / 10)); parts.push({ name: LN[k], points: r1(looks[k] * v * factor), max: looks[k], why: `judges ${r1(v * 10)} of 10` }); }
  const worth = { trade: 9, fortune: 6, wind: 3, weather: 2 }, options = { trade: 6, fortune: 2, wind: 2, weather: 3 };
  for (const q in worth) {
    const v = mean(key.map((k, i) => mean(files.map((f) => { const a = f.places?.[k.place]?.[q] || {}; const right = q === 'wind' ? k.wind?.answer : k[q]; const sum = Object.values(a).reduce((s, x) => s + Math.max(0, Number(x) || 0), 0); if (!right || !sum) return 0; const p = Math.max(0, Number(a[right]) || 0) / Math.max(100, sum), c = 1 / options[q]; return clamp((p - c) / (1 - c)) * (f.places[k.place].words ? 0 : 1); })) * (each[i].factor)));
    parts.push({ name: `Judges read the ${q}`, points: r1(worth[q] * v), max: worth[q], why: 'share of belief on the right answer, above chance' });
  }
  out.score = r1(parts.reduce((s, p) => s + p.points, 0));
}
if (debug) out.debug = { seconds: (Date.now() - started) / 1000, raw: each.map((e) => e.raw || e.why), log: results.map((r) => r.log), notes: results.map((r) => JSON.stringify(r.notes)), windows: results.map((r) => r.wind) };
console.log(JSON.stringify(out, null, 1));
process.exit(0);
