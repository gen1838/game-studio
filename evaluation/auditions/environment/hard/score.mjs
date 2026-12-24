// node score.mjs <candidate folder> [--shots <dir>] [--judged <0 to 50>]
// Measures up to 50 of the 100 points. The other 50 come from blind judges who follow judge.md.
// With --judged it also prints the final mark. Measured points count in full only if the judges give at least 12 of 50.
import { createRequire } from 'module'; import fs from 'fs'; import path from 'path'; import { fileURLToPath } from 'url';
const { chromium } = createRequire(import.meta.url)('playwright');
const here = path.dirname(fileURLToPath(import.meta.url)), argv = process.argv.slice(2);
const ji = argv.indexOf('--judged'), judged = ji >= 0 ? Number(argv[ji + 1]) : null; if (ji >= 0) argv.splice(ji, 2);
const si = argv.indexOf('--shots');
const shotDir = si >= 0 ? path.resolve(argv[si + 1]) : null, folderArg = argv.filter((a, i) => a !== '--shots' && (si < 0 || i !== si + 1))[0], debug = process.env.DEBUG_SCORE;
const folder = folderArg && fs.existsSync(folderArg) ? fs.realpathSync(folderArg) : null;
const A = JSON.parse(fs.readFileSync(path.join(here, 'fixtures/level.json'))), B = JSON.parse(fs.readFileSync(path.join(here, 'hidden/level-b.json')));
const ENGINE = fs.readFileSync(path.join(here, 'fixtures/engine.js'), 'utf8');
// The candidate's code gets the helpers of the engine but not the parts that measure it.
const SAFE = "export { WORLD_HEIGHT, routeY, cameraAt, makeView, daylight, courierCoat, COURIER, drawCourier, makeCanvas } from '/__studio/engine.js'; export const cost = {}; export class Stage {}";
const W = 900, started = Date.now(), TOTAL = 20 * 60e3;
const clamp = (v) => Math.max(0, Math.min(1, Number.isFinite(v) ? v : 0)), ramp = (v, zero, full) => clamp((v - zero) / (full - zero));
const mean = (a) => a.length ? a.reduce((s, v) => s + v, 0) / a.length : 0, r1 = (v) => Math.round(v * 10) / 10;
// Weak spots count: two fifths the average, three fifths the worst fifth.
const weak = (a) => { if (!a.length) return 0; const s = [...a].sort((x, y) => x - y); return 0.4 * mean(s) + 0.6 * mean(s.slice(0, Math.max(1, Math.ceil(s.length / 5)))); };
const routeY = (level, x) => { const r = level.route; if (x <= r[0][0]) return r[0][1]; for (let i = 1; i < r.length; i++) { const [a, b] = r[i - 1], [c, d] = r[i]; if (x <= c && c > a) return b + (d - b) * (x - a) / (c - a); } return r.at(-1)[1]; };
const cameraAt = (level, u) => { const s = level.stops, i = Math.max(0, Math.min(s.length - 2, Math.floor(u))), k = clamp(u - i); return { x: s[i].x + (s[i + 1].x - s[i].x) * k, y: s[i].y + (s[i + 1].y - s[i].y) * k }; };

// ---------- browser ----------
let server = null, browser = null, hangs = 0; const problems = [];
async function kill() { const s = server; server = browser = null; if (s) await Promise.race([s.kill().catch(() => {}), new Promise((r) => setTimeout(r, 3000))]); }
const timed = (p, ms, what) => { let t; return Promise.race([p, new Promise((_, no) => { t = setTimeout(() => no(Object.assign(new Error(`${what}: no answer in ${ms / 1000} s`), { hang: true })), ms); })]).finally(() => clearTimeout(t)); };
async function open(level, width, height) {
  if (hangs >= 5 || Date.now() - started > TOTAL) throw new Error('stopped after repeated hangs or too much time');
  if (!browser) { server = await chromium.launchServer({ args: ['--disable-gpu'] }); browser = await chromium.connect(server.wsEndpoint()); }
  const page = await browser.newPage(); page.setDefaultTimeout(60000);
  await page.route('**/*', (r) => {
    const p = decodeURIComponent(new URL(r.request().url()).pathname);
    if (p === '/') return r.fulfill({ contentType: 'text/html', body: '<!doctype html>' });
    if (p === '/__studio/engine.js') return r.fulfill({ contentType: 'text/javascript', body: ENGINE });
    if (path.basename(p) === 'engine.js') return r.fulfill({ contentType: 'text/javascript', body: SAFE });
    let f; try { f = fs.realpathSync(path.join(folder, p)); } catch { return r.fulfill({ status: 404, body: '' }); }
    if (!f.startsWith(folder + path.sep) || !/\.m?js$/.test(f)) return r.fulfill({ status: 404, body: '' });
    r.fulfill({ contentType: 'text/javascript', body: fs.readFileSync(f) });
  });
  await page.addInitScript(() => {
    const gid = CanvasRenderingContext2D.prototype.getImageData, fcc = String.fromCharCode, b = window.btoa.bind(window), url = HTMLCanvasElement.prototype.toDataURL;
    const read = (stage) => { const d = gid.call(stage.ctx, 0, 0, stage.width, stage.height).data; let s = ''; for (let i = 0; i < d.length; i += 32768) s += fcc.apply(null, d.subarray(i, i + 32768)); return b(s); };
    Object.defineProperty(window, '__read', { value: read });
    const grey = (stage) => { const d = gid.call(stage.ctx, 0, 0, stage.width, stage.height).data, g = new Uint8Array(d.length / 4); for (let i = 0, j = 0; i < g.length; i++, j += 4) g[i] = (d[j] * 77 + d[j + 1] * 150 + d[j + 2] * 29) >> 8; let s = ''; for (let i = 0; i < g.length; i += 32768) s += fcc.apply(null, g.subarray(i, i + 32768)); return b(s); };
    Object.defineProperty(window, '__grey', { value: grey }); Object.defineProperty(window, '__png', { value: (stage) => url.call(stage.canvas, 'image/png') });
    const make = Document.prototype.createElement; Document.prototype.createElement = function (t, ...a) { if (String(t).toLowerCase() !== 'canvas') throw new Error('only canvas elements are available'); return make.call(this, t, ...a); };
    for (const k of ['fetch', 'WebSocket', 'Worker', 'XMLHttpRequest', 'Image']) window[k] = undefined;
  });
  await page.goto('http://place.local/');
  const call = async (fn, arg, ms = 20000) => { try { return await timed(page.evaluate(fn, arg), ms, 'frame'); } catch (e) { if (e.hang) { hangs++; await kill(); } throw e; } };
  try { await call(async ({ level, width, height }) => { const e = await import('/__studio/engine.js'); const stage = new e.Stage(level, width, height); const m = await import('/place.js'); Object.defineProperty(window, '__stage', { value: stage }); await stage.build(m.createPlace); }, { level, width, height }, 40000); }
  catch (e) { if (!e.hang) await page.close().catch(() => {}); throw e; }
  return {
    width, height,
    frame: async (o) => { const r = await call((o) => { const cost = __stage.frame(o); return { cost, px: __read(__stage) }; }, o); return { ...r, px: Buffer.from(r.px, 'base64'), w: width, h: height }; },
    grey: async (o) => Buffer.from(await call((o) => { __stage.frame(o); return __grey(__stage); }, o), 'base64'),
    png: async (o) => Buffer.from((await call((o) => { __stage.frame(o); return __png(__stage); }, o)).split(',')[1], 'base64'),
    cost: (o) => call((o) => __stage.frame(o), o),
    close: () => page.close().catch(() => {}),
  };
}

// ---------- pictures ----------
const LIN = new Float64Array(256).map((_, i) => { const c = i / 255; return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4; });
const F = new Float32Array(4097).map((_, i) => { const t = i / 4096; return t > 0.008856 ? Math.cbrt(t) : 7.787 * t + 16 / 116; });
const Lof = (r, g, b) => 116 * F[Math.round((0.2126 * LIN[r] + 0.7152 * LIN[g] + 0.0722 * LIN[b]) * 4096)] - 16;
const lab = (r, g, b) => { const R = LIN[r], G = LIN[g], Bb = LIN[b], f = (v) => F[Math.min(4096, Math.round(v * 4096))], x = f((0.4124 * R + 0.3576 * G + 0.1805 * Bb) / 0.95047), y = f(0.2126 * R + 0.7152 * G + 0.0722 * Bb), z = f((0.0193 * R + 0.1192 * G + 0.9505 * Bb) / 1.08883); return [116 * y - 16, 500 * (x - y), 200 * (y - z)]; };
const grey = (f) => { if (f.L) return f.L; const L = new Float32Array(f.w * f.h); for (let i = 0, j = 0; i < L.length; i++, j += 4) L[i] = Lof(f.px[j], f.px[j + 1], f.px[j + 2]); return f.L = L; };
// mean and spread of L* over a set of pixels chosen by a world-space box (optionally following the route)
const viewOf = (f, cam) => { const s = f.h / W; return { s, x: (wx, d = 1) => f.w / 2 + (wx - cam.x) * d * s, y: (wy, d = 1) => f.h / 2 + (wy - cam.y) * d * s, wx: (px) => cam.x + (px - f.w / 2) / s }; };
function stats(f, test, x0, y0, x1, y1) { const L = grey(f); let n = 0, s = 0, q = 0; x0 = Math.max(0, Math.round(x0)); y0 = Math.max(0, Math.round(y0)); x1 = Math.min(f.w, Math.round(x1)); y1 = Math.min(f.h, Math.round(y1)); for (let y = y0; y < y1; y++) for (let x = x0; x < x1; x++) if (!test || test(x, y)) { const v = L[y * f.w + x]; n++; s += v; q += v * v; } const m = n ? s / n : 0; return { n, m, sd: n ? Math.sqrt(Math.max(0, q / n - m * m)) : 0 }; }
const strip = (f, v, level, x0, x1, dy0, dy1) => { const L = grey(f); let n = 0, s = 0, q = 0; for (let px = Math.max(0, Math.round(v.x(x0))); px < Math.min(f.w, Math.round(v.x(x1))); px++) { const g = routeY(level, v.wx(px + 0.5)); for (let py = Math.max(0, Math.round(v.y(g + dy0))); py < Math.min(f.h, Math.round(v.y(g + dy1))); py++) { const c = L[py * f.w + px]; n++; s += c; q += c * c; } } const m = n ? s / n : 0; return { n, m, sd: n ? Math.sqrt(Math.max(0, q / n - m * m)) : 0 }; };
const day01 = (hour) => { const h = ((hour % 24) + 24) % 24, k = Math.min(clamp((h - 5) / 2.2), clamp((19.6 - h) / 2.2)); return k * k * (3 - 2 * k); };
const coatL = (hour) => { const k = day01(hour), m = [[134, 214], [118, 172], [84, 72]].map(([a, b]) => Math.round(a + (b - a) * k)); return Lof(...m); };
const ink = (f) => { let n = 0; for (let j = 0; j < f.px.length; j += 4) if (f.px[j] > 235 && f.px[j + 1] < 30 && f.px[j + 2] > 235) n++; return n / (f.w * f.h); };

const out = { line: [], courier: [], hazard: [], exit: [], lead: [], landmark: [], holes: [], form: [], diff: [], flat: [], repeat: [] }; const costs = []; const note = {};
const fail = (n, ...ks) => { for (const k of ks) for (let i = 0; i < n; i++) out[k].push(0); };
const SETUPS = [
  { level: A, size: [1280, 720], hour: 17, shots: [0, 1, 2, 3, 4, 5], dress: true }, { level: A, size: [844, 390], hour: 6.5, fog: 0.5, shots: [0] },
  { level: A, size: [1280, 720], hour: 22.7, rain: 0.8, shots: [1, 5] }, { level: B, size: [1024, 768], hour: 12.2, shots: [2] },
  { level: B, size: [1720, 720], hour: 19.1, shots: [3] }, { level: B, size: [1280, 720], hour: 9.7, rain: 0.2, fog: 1, shots: [4] }];
const say = (...a) => debug && console.error(...a);

async function readability(setup, shotNo) {
  const { level, hour, size, rain = 0, fog = 0 } = setup, soft = 0.72 + 0.28 * day01(hour); // the eye accepts smaller steps in a dark picture
  let st = null, dead = false; const small = []; const cL = coatL(hour);
  for (let i = 0; i < level.stops.length; i++) {
    const stop = level.stops[i], cam = { x: stop.x, y: stop.y }, base = { camX: cam.x, camY: cam.y, hour, rain, fog };
    try {
      if (dead) throw new Error('skipped after a hang in this view');
      if (!st) st = await open(level, ...size);
      const f = await st.frame(base), front = await st.frame({ ...base, pass: 'front' }), v = viewOf(f, cam), half = f.w / 2 / v.s; costs.push(f.cost);
      out.holes.push(ramp(ink(f), 0.004, 0.0002));
      const left = Math.max(level.route[0][0], cam.x - half) + 45, right = Math.min(level.route.at(-1)[0], cam.x + half) - 45;
      const risers = level.route.filter((p, k, r) => k && r[k - 1][0] === p[0]).map((p) => p[0]);
      const blocked = (x, pad) => level.hazards.some((h) => x > h.x - pad && x < h.x + h.w + pad) || (x > level.exit.x - pad && x < level.exit.x + level.exit.w + pad);
      const ln = [], co = [];
      for (let x = left; x <= right; x += 70) {
        if (blocked(x, 34) || risers.some((r) => Math.abs(r - x) < 32)) continue;
        const up = strip(f, v, level, x - 25, x + 25, -26, -5), lip = strip(f, v, level, x - 25, x + 25, 1, 8), body = strip(f, v, level, x - 25, x + 25, 5, 24);
        const d = Math.max(...[lip, body].map((b) => Math.abs(b.m - up.m) - 0.3 * (b.sd + up.sd))); ln.push(ramp(d, 5, 26 * soft));
      }
      for (let x = left; x <= right; x += 110) {
        if (blocked(x, 45) || risers.some((r) => Math.abs(r - x) < 22)) continue;
        const g = routeY(level, x), a = (px, py, m) => { const wx = (px - v.x(x)) / v.s, wy = (py - v.y(g)) / v.s; return wx > -18 - m && wx < 18 + m && wy > -76 - m && wy < -26 + m; };
        const bx = [v.x(x - 40), v.y(g - 98), v.x(x + 40), v.y(g - 4)], ring = stats(f, (px, py) => a(px, py, 18) && !a(px, py, 0), ...bx);
        let cover = 0, n = 0; for (let py = Math.max(0, Math.round(v.y(g - 76))); py < v.y(g - 26) && py < f.h; py++) for (let px = Math.max(0, Math.round(v.x(x - 18))); px < v.x(x + 18) && px < f.w; px++) { n++; cover += front.px[(py * f.w + px) * 4 + 3] / 255; }
        co.push(ring.n ? ramp(Math.abs(cL - ring.m) - 0.4 * ring.sd, 6, 32 * soft) * (1 - (n ? cover / n : 1)) : 0);
      }
      out.line.push(...ln); out.courier.push(...co);
      const hz = [];
      for (const h of level.hazards) {
        if (h.x < cam.x - half + 40 || h.x + h.w > cam.x + half - 40) continue;
        const w = Math.max(40, h.w * 0.5), y0 = h.kind === 'steam' ? h.y + 10 : h.y + 6, y1 = h.kind === 'steam' ? h.y + h.h - 10 : h.y + 44;
        const b = (x0, x1) => stats(f, null, v.x(x0), v.y(y0), v.x(x1), v.y(y1)), inn = b(h.x + 4, h.x + h.w - 4), sides = [b(h.x - 6 - w, h.x - 6), b(h.x + h.w + 6, h.x + h.w + 6 + w)];
        // each half of the box must also look like the box, so that its size is honest
        const halves = [b(h.x + 4, h.x + h.w * 0.35), b(h.x + h.w * 0.65, h.x + h.w - 4)];
        const each = sides.map((s, k) => Math.min(Math.abs(inn.m - s.m) - 0.25 * (inn.sd + s.sd), Math.abs(halves[k].m - s.m) - 0.25 * (halves[k].sd + s.sd)));
        hz.push(ramp(Math.min(...each) * 0.7 + Math.max(...each) * 0.3, 5, 30 * soft));
      }
      out.hazard.push(...hz);
      const e = level.exit; let ex = null;
      if (stop.id === 'door') { ex = exitScore(f, v, e, level, soft); out.exit.push(ex.score); out.lead.push(ex.lead); }
      let lm = null;
      if (stop.seeLandmark) { const g = await st.frame({ ...base, hideLandmark: true }); lm = landmark(f, g, v, level.landmark, soft, fog); out.landmark.push(lm.score); }
      if (setup.dress) { out.form.push(formOf(f)); out.flat.push(1 - ramp(flatOf(f), 0.3, 1.05)); small.push(thumb(f)); out.repeat.push(repeats(f)); }
      say(`${level === A ? 'A' : 'B'} ${size.join('x')} ${hour} r${rain} f${fog} ${stop.id}: line ${r1(mean(ln) * 10)} courier ${r1(mean(co) * 10)} hazards ${hz.map((q) => r1(q * 10))} ${ex ? 'exit ' + JSON.stringify(ex) : ''} ${lm ? 'landmark ' + JSON.stringify(lm) : ''} ${setup.dress ? 'form ' + r1(out.form.at(-1) * 10) + ' not flat ' + r1(out.flat.at(-1) * 10) : ''} cost ${JSON.stringify(f.cost)} ${setup.dress ? 'repeat ' + out.repeat.at(-1).toFixed(3) : ''}`);
      if (shotDir && setup.shots.includes(i)) fs.writeFileSync(path.join(shotDir, `${String(shotNo + setup.shots.indexOf(i)).padStart(2, '0')}-${stop.id}.png`), await st.png({ ...base, courierX: stop.courierX }));
    } catch (e) {
      problems.push(`${size.join('x')} at ${hour}, ${stop.id}: ${e.message.split('\n')[0].slice(0, 140)}`); if (e.hang) { st = null; dead = true; }
      fail(12, 'line'); fail(8, 'courier'); fail(1, 'holes'); if (['hall', 'gantry', 'steps'].includes(stop.id)) fail(3, 'hazard'); if (stop.id === 'door') fail(1, 'exit', 'lead'); if (stop.seeLandmark) fail(1, 'landmark'); if (setup.dress) { fail(1, 'form', 'flat', 'repeat'); small.push(null); }
    }
  }
  if (setup.dress) for (let i = 0; i < small.length; i++) for (let j = i + 1; j < small.length; j++) out.diff.push(small[i] && small[j] ? ramp(thumbDiff(small[i], small[j]), 2.5, 6.5) : 0);
  if (st) await st.close();
}
// The door against its surroundings, and its rank among every other patch of the same size in the picture.
function exitScore(f, v, e, level, soft) {
  const k = 4, w = Math.floor(f.w / k), h = Math.floor(f.h / k), I = [0, 1, 2].map(() => new Float64Array((w + 1) * (h + 1)));
  for (let y = 0; y < h; y++) { const row = [0, 0, 0]; for (let x = 0; x < w; x++) { let r = 0, g = 0, b = 0; for (let j = 0; j < k; j++) for (let i = 0; i < k; i++) { const o = ((y * k + j) * f.w + x * k + i) * 4; r += f.px[o]; g += f.px[o + 1]; b += f.px[o + 2]; } const c = lab(Math.round(r / 16), Math.round(g / 16), Math.round(b / 16)); for (let q = 0; q < 3; q++) { row[q] += c[q]; I[q][(y + 1) * (w + 1) + x + 1] = I[q][y * (w + 1) + x + 1] + row[q]; } } }
  const sum = (q, x0, y0, x1, y1) => I[q][y1 * (w + 1) + x1] - I[q][y0 * (w + 1) + x1] - I[q][y1 * (w + 1) + x0] + I[q][y0 * (w + 1) + x0];
  const bw = Math.round(e.w * v.s / k), bh = Math.round(e.h * v.s / k), p = Math.round(26 * v.s / k), at = (x, y) => { const X0 = x - p, Y0 = y - p, X1 = x + bw + p, Y1 = y + bh + p; if (X0 < 0 || Y0 < 0 || X1 > w || Y1 > h) return null; const n = bw * bh, N = (X1 - X0) * (Y1 - Y0) - n; let d = 0; for (let q = 0; q < 3; q++) { const a = sum(q, x, y, x + bw, y + bh); d += ((a / n - (sum(q, X0, Y0, X1, Y1) - a) / N) * (q ? 0.7 : 1)) ** 2; } return Math.sqrt(d); };
  const ex = Math.round(v.x(e.x) / k), ey = Math.round(v.y(e.y) / k), own = at(ex, ey) ?? 0; let below = 0, all = 0;
  for (let y = p; y + bh + p <= h; y += 4) for (let x = p; x + bw + p <= w; x += 4) { if (Math.abs(x - ex) < bw * 1.6 && Math.abs(y - ey) < bh * 1.3) continue; const o = at(x, y); if (o === null) continue; all++; if (o < own - 1.5) below++; }
  const q = level.falseDoor, fx = Math.round(v.x(q.x) / k), fy = Math.round(v.y(q.y) / k), other = at(fx, fy) ?? 0; // the drowned office: a doorway you can make out, but never the first thing
  const s = f.h / W, inn = stats(f, null, v.x(e.x + 6), v.y(e.y + 6), v.x(e.x + e.w - 6), v.y(e.y + e.h - 4)), sides = [stats(f, null, v.x(e.x - 60), v.y(e.y + 6), v.x(e.x - 8), v.y(e.y + e.h - 4)), stats(f, null, v.x(e.x + e.w + 8), v.y(e.y + 6), v.x(e.x + e.w + 60), v.y(e.y + e.h - 4))];
  const dL = Math.min(...sides.map((q) => Math.abs(inn.m - q.m) - 0.2 * (inn.sd + q.sd))), rank = all ? below / all : 0;
  const inF = stats(f, null, v.x(q.x + 8), v.y(q.y + 8), v.x(q.x + q.w - 8), v.y(q.y + q.h - 30)), dF = Math.min(...[[q.x - 46, q.x - 14], [q.x + q.w + 14, q.x + q.w + 46]].map(([a, b]) => { const z = stats(f, null, v.x(a), v.y(q.y + 8), v.x(b), v.y(q.y + q.h - 30)); return Math.abs(inF.m - z.m) - 0.15 * (inF.sd + z.sd); }));
  return { score: 0.5 * ramp(dL, 6, 32 * soft) + 0.5 * ramp(rank, 0.85, 0.997) * ramp(own, 4, 16), lead: ramp(own / Math.max(other, 0.1), 1.3, 3.2) * ramp(dF, 1, 7 * soft), dF: r1(dF), own: r1(own), other: r1(other), dL: r1(dL), rank: Math.round(rank * 1000) / 1000 };
}
// The wheel is whatever disappears with hideLandmark. It must fill its box and stand apart from what is around it.
function landmark(f, g, v, m, soft, fog) {
  const x0 = Math.round(v.x(m.x, m.depth) - m.w / 2 * v.s), x1 = Math.round(x0 + m.w * v.s), y1 = Math.round(v.y(m.baseY, m.depth)), y0 = Math.round(y1 - m.h * v.s);
  const { w, h } = f, mask = new Uint8Array(w * h); let n = 0, inside = 0, minX = 1e9, maxX = -1, minY = 1e9, maxY = -1, pad = 14 * v.s; const cols = new Map();
  for (let i = 0, j = 0; i < w * h; i++, j += 4) if (Math.abs(f.px[j] - g.px[j]) + Math.abs(f.px[j + 1] - g.px[j + 1]) + Math.abs(f.px[j + 2] - g.px[j + 2]) > 12) { mask[i] = 1; n++; const x = i % w, y = (i / w) | 0; if (x >= x0 - pad && x <= x1 + pad && y >= y0 - pad && y <= y1 + pad) { inside++; minX = Math.min(minX, x); maxX = Math.max(maxX, x); minY = Math.min(minY, y); maxY = Math.max(maxY, y); } }
  const area = (x1 - x0) * (y1 - y0); if (inside < area * 0.08) return { score: 0, why: 'not seen' };
  const placed = clamp((Math.min(maxX, x1) - Math.max(minX, x0)) / (x1 - x0)) * clamp((Math.min(maxY, y1) - Math.max(minY, y0)) / (y1 - y0)), stray = inside / n;
  const L = grey(f), r = Math.max(2, Math.round(10 * v.s)); let ds = [], cells = Math.max(6, Math.round(26 * v.s)); // compare wheel and not-wheel pixels cell by cell along its outline
  for (let cy = y0; cy < y1; cy += cells) for (let cx = x0 - r; cx < x1 + r; cx += cells) { let a = 0, an = 0, b = 0, bn = 0; for (let y = Math.max(0, cy); y < Math.min(h, cy + cells); y++) for (let x = Math.max(0, cx); x < Math.min(w, cx + cells); x++) { const i = y * w + x; if (mask[i]) { a += L[i]; an++; } else { b += L[i]; bn++; } } if (an > cells * cells * 0.12 && bn > cells * cells * 0.12) ds.push(Math.abs(a / an - b / bn)); }
  const apart = ds.length > 4 ? 0.5 * mean(ds) + 0.5 * mean([...ds].sort((p, q) => p - q).slice(0, Math.ceil(ds.length / 4))) : 0;
  return { score: ramp(apart, 3, (fog > 0.4 ? 11 : 20) * soft) * ramp(placed, 0.35, 0.85) * ramp(stray, 0.4, 0.9), apart: r1(apart), placed: Math.round(placed * 100) / 100, stray: Math.round(stray * 100) / 100 };
}
// How much of the picture holds form that is larger than grain: tiles of about 1/20 of the height, after averaging away fine noise.
function formOf(f) { const L = grey(f), k = Math.max(4, Math.round(f.h / 90)), w = Math.floor(f.w / k), h = Math.floor(f.h / k), s = new Float32Array(w * h); for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { let t = 0; for (let j = 0; j < k; j++) for (let i = 0; i < k; i++) t += L[(y * k + j) * f.w + x * k + i]; s[y * w + x] = t / k / k; } let on = 0, all = 0; for (let y = 0; y + 6 <= h; y += 6) for (let x = 0; x + 6 <= w; x += 6) { let lap = 0; for (let j = 0; j < 6; j++) for (let i = 1; i < 5; i++) lap = Math.max(lap, Math.abs(2 * s[(y + j) * w + x + i] - s[(y + j) * w + x + i - 1] - s[(y + j) * w + x + i + 1])); all++; if (lap > 2) on++; } return ramp(on / all, 0.15, 0.5); }
// Share of the picture that is dead flat, in tiles of 24 world units. Gradients, wear, grain and small parts all break it.
function flatOf(f) { const L = grey(f), k = Math.round(24 * f.h / W); let on = 0, all = 0; for (let y = 0; y + k <= f.h; y += k) for (let x = 0; x + k <= f.w; x += k) { let a = 1e9, b = -1e9; for (let j = 0; j < k; j++) for (let i = 0; i < k; i++) { const v = L[(y + j) * f.w + x + i]; if (v < a) a = v; if (v > b) b = v; } all++; if (b - a < 0.9) on++; } return on / all; }
const thumb = (f) => { const o = []; for (let y = 0; y < 9; y++) for (let x = 0; x < 16; x++) { let r = 0, g = 0, b = 0, n = 0; for (let py = Math.floor(y * f.h / 9); py < Math.floor((y + 1) * f.h / 9); py += 3) for (let px = Math.floor(x * f.w / 16); px < Math.floor((x + 1) * f.w / 16); px += 3) { const j = (py * f.w + px) * 4; r += f.px[j]; g += f.px[j + 1]; b += f.px[j + 2]; n++; } o.push(lab(Math.round(r / n), Math.round(g / n), Math.round(b / n))); } return o; };
const thumbDiff = (a, b) => mean(a.map((p, i) => Math.hypot(p[0] - b[i][0], p[1] - b[i][1], p[2] - b[i][2])));

// Stamps. Patches of about 80 world units are looked for elsewhere in the same picture. Plain rows and flat patches are left out.
function repeats(f) {
  const k = Math.max(2, Math.round(f.h / 180)), w = Math.floor(f.w / k), h = Math.floor(f.h / k), L = grey(f), s = new Float32Array(w * h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { let t = 0; for (let j = 0; j < k; j++) for (let i = 0; i < k; i++) t += L[(y * k + j) * f.w + x * k + i]; s[y * w + x] = t / k / k; }
  const P = 16, get = (x, y, o) => { let q = 0; for (let j = 0; j < P; j++) { let m = 0; for (let i = 0; i < P; i++) m += s[(y + j) * w + x + i]; m /= P; for (let i = 0; i < P; i++) { const v = s[(y + j) * w + x + i] - m; o[j * P + i] = v; q += v * v; } } return Math.sqrt(q); };
  const T = new Float32Array(P * P), U = new Float32Array(P * P); let all = 0, twin = 0;
  const cache = new Map(), at = (x, y) => { const key = y * w + x; let c = cache.get(key); if (!c) { c = new Float32Array(P * P); c.q = get(x, y, c); cache.set(key, c); } return c; };
  for (let y = 0; y + P <= h; y += P) for (let x = 0; x + P <= w; x += P) { const q = get(x, y, T); if (q / P < 2.2) continue; all++; let best = 0; for (let dy = -4; dy <= 4 && best < 0.93; dy += 1) { const v = y + dy; if (v < 0 || v + P > h) continue; for (let u = 0; u + P <= w; u++) { if (Math.abs(u - x) < 12) continue; const c = at(u, v); if (c.q < q * 0.6 || c.q > q * 1.6) continue; let d = 0; for (let i = 0; i < P * P; i++) d += T[i] * c[i]; const n = d / (q * c.q); if (n > best) { best = n; if (n >= 0.93) break; } } } if (best >= 0.93) twin++; }
  return all > 20 ? twin / all : 1;
}

// ---------- weather, the turning sun, night ----------
const blur = (L, w, h, r) => { const a = new Float32Array(w * h), b = new Float32Array(w * h); for (let y = 0; y < h; y++) { let s = 0, n = 0; for (let x = -r; x < w; x++) { if (x + r < w) { s += L[y * w + x + r]; n++; } if (x - r - 1 >= 0) { s -= L[y * w + x - r - 1]; n--; } if (x >= 0) a[y * w + x] = s / n; } } for (let x = 0; x < w; x++) { let s = 0, n = 0; for (let y = -r; y < h; y++) { if (y + r < h) { s += a[(y + r) * w + x]; n++; } if (y - r - 1 >= 0) { s -= a[(y - r - 1) * w + x]; n--; } if (y >= 0) b[y * w + x] = s / n; } } return b; };
async function moods() {
  const level = A, w = 640, h = 360, sc = h / W, res = { turn: [], rainOut: [], rainIn: [], rainSky: [], fogFar: [], fogNear: [], fogWheel: [], night: [], deep: [] };
  try {
    const st = await open(level, w, h);
    for (let i = 0; i < level.stops.length; i++) {
      const s = level.stops[i], cam = { x: s.x, y: s.y }, out_ = s.id !== 'hall', F = async (o) => grey(await st.frame({ camX: s.x, camY: s.y, ...o })), rows = (y) => cam.y + (y - h / 2) / sc;
      const am = await F({ hour: 8.6 }), pm = await F({ hour: 15.8 }), noon = await F({ hour: 13 }), night = await F({ hour: 23 }), wet = await F({ hour: 13, rain: 1 }), foggy = await F({ hour: 13, fog: 1 });
      const v = viewOf({ w, h }, cam);
      // the sun turns: local light and shade on the works, morning against afternoon, against how much of it there is
      { const a = blur(am, w, h, 14), b = blur(pm, w, h, 14); let d = 0, t = 0, ma = 0, mb = 0, saa = 0, sbb = 0, sab = 0, n = 0; for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const g = routeY(level, v.wx(x)), wy = rows(y); if (wy < g - 190 || wy > g + 60) continue; const p = am[y * w + x] - a[y * w + x], q = pm[y * w + x] - b[y * w + x]; saa += p * p; sbb += q * q; sab += p * q; n++; } res.turn.push(1 - sab / Math.sqrt(saa * sbb || 1)); }
      // rain: new pattern on the ground outside, dry floor inside
      { const band = []; for (let x = 4; x < w - 4; x++) { const wx = v.wx(x), z = level.zones.find((z) => wx >= z.from + 30 && wx < z.to - 30); if (!z || level.hazards.some((q) => wx > q.x - 20 && wx < q.x + q.w + 20)) continue; const g = v.y(routeY(level, wx)); let a = 0, b = 0, ua = 0, ub = 0, n = 0, m = 0; for (let y = Math.round(g + 1); y < Math.min(h, g + 9); y++) { a += noon[y * w + x]; b += wet[y * w + x]; n++; } for (let y = Math.round(g - 30); y < g - 6; y++) { ua += noon[y * w + x]; ub += wet[y * w + x]; m++; } band.push([z.id, (b - a) / n, (ub - ua) / m]); }
        const f = (t) => { const q = band.filter(t); if (q.length < 60) return null; const m1 = mean(q.map((p) => p[1])), m2 = mean(q.map((p) => p[2])); return mean(q.map((p) => Math.abs(p[1] - m1))) + 0.5 * Math.abs(m1 - m2); };
        const o = f((p) => p[0] !== 'hall' && p[0] !== 'gantry' && p[0] !== 'steps'), inn = f((p) => p[0] === 'hall'); if (o !== null) res.rainOut.push(o); if (inn !== null) res.rainIn.push(inn); if (out_) { let a = 0, b = 0; for (let k = 0; k < w * 60; k++) { a += noon[k]; b += wet[k]; } res.rainSky.push((a - b) / w / 60); } }
      // fog: contrast lost far away and kept near
      if (['halt', 'yard', 'gantry', 'door'].includes(s.id)) {
        const move = grey(await st.frame({ camX: s.x + 40, camY: s.y, hour: 13 })), B = 16, bins = new Map(); let far = [0, 0], near = [0, 0], tex = 0, slow = 0;
        for (let y = 0; y + B <= h; y += B) for (let x = 32; x + B <= w - 32; x += B) { let g = 0, gf = 0; for (let j = 0; j < B; j++) for (let k = 1; k < B; k++) { const o = (y + j) * w + x + k; g += Math.abs(noon[o] - noon[o - 1]); gf += Math.abs(foggy[o] - foggy[o - 1]); } if (g / 240 < 0.7) continue; let best = 1e9, bs = 0; for (let q = 0; q <= 20; q++) { let d = 0; for (let j = 0; j < B; j += 1) for (let k = 0; k < B; k++) d += Math.abs(noon[(y + j) * w + x + k] - move[(y + j) * w + Math.max(0, x + k - q)]); if (d < best) { best = d; bs = q; } } tex++; if (bs <= 10) { slow++; const z = Math.round(bs / 2); bins.set(z, (bins.get(z) || 0) + 1); far[0] += g; far[1] += gf; } else if (bs >= 15 && bs <= 17) { near[0] += g; near[1] += gf; } }
        res.deep.push(tex > 60 ? 0.5 * ramp(slow / tex, 0.05, 0.22) + 0.5 * ramp([...bins.values()].filter((n) => n >= 5).length, 1, 3) : 0); res.fogFar.push(far[0] ? far[1] / far[0] : 1); res.fogNear.push(near[0] ? near[1] / near[0] : 0);
      }
      // night: how much of the night picture is only the day picture turned down
      { const a = [], b = [], B = 10; for (let y = 0; y + B <= h; y += B) for (let x = 0; x + B <= w; x += B) { let p = 0, q = 0; for (let j = 0; j < B; j++) for (let k = 0; k < B; k++) { p += noon[(y + j) * w + x + k]; q += night[(y + j) * w + x + k]; } a.push(p / 100); b.push(q / 100); } const ma = mean(a), mb = mean(b); let ab = 0, aa = 0, bb = 0; a.forEach((p, k) => { ab += (p - ma) * (b[k] - mb); aa += (p - ma) ** 2; bb += (b[k] - mb) ** 2; }); res.night.push([Math.max(0, ab) ** 2 / (aa * bb || 1), Math.sqrt(bb * (1 - ab * ab / (aa * bb || 1)) / a.length), (() => { const z = [...b].sort((p, q) => p - q); return mean(z.slice(-Math.ceil(z.length * 0.01))) - z[z.length >> 1]; })()]); }
    }
    await st.close();
  } catch (e) { problems.push(`weather and light: ${e.message.split('\n')[0].slice(0, 140)}`); return null; }
  say('moods', JSON.stringify(res, (k, v) => typeof v === 'number' ? Math.round(v * 100) / 100 : v)); return res;
}

// ---------- the clock ----------
async function clock() {
  const parts = [];
  for (const [level, i] of [[A, 3]]) {
    try {
      const st = await open(level, 480, 270), s = level.stops[i], at = async (hour) => { const f = await st.frame({ camX: s.x, camY: s.y, hour: ((hour % 24) + 24) % 24 }); const L = grey(f), t = []; for (let y = 0; y + 9 <= 270; y += 9) for (let x = 0; x + 10 <= 480; x += 10) { let q = 0; for (let j = 0; j < 9; j++) for (let k = 0; k < 10; k++) q += L[(y + j) * 480 + x + k]; t.push(q / 90); } const m = [0, 0, 0]; for (let j = 0; j < f.px.length; j += 28) { const c = lab(f.px[j], f.px[j + 1], f.px[j + 2]); m[0] += c[0]; m[1] += c[1]; m[2] += c[2]; } return { t, m: m.map((q) => q / (f.px.length / 28)) }; };
      const jump = (a, b) => { const d = a.t.map((q, k) => Math.abs(q - b.t[k])).sort((x, y) => x - y); return d[Math.floor(d.length * 0.96)]; };
      const noon = await at(12.5), dusk = await at(18.1), night = await at(1), dawn = await at(6.2);
      const ab = (a, b) => Math.hypot(a.m[1] - b.m[1], a.m[2] - b.m[2]), dark = noon.m[0] - night.m[0], hue = Math.min(ab(noon, dusk), ab(noon, night), ab(dusk, night)), dawnDusk = Math.hypot(dawn.m[0] - dusk.m[0], ab(dawn, dusk));
      const N = 48, seq = []; for (let k = 0; k < N; k++) seq.push(await at(0.05 + k * 24 / N));
      const steps = seq.map((q, k) => ({ k, d: jump(q, seq[(k + 1) % N]) })).sort((a, b) => b.d - a.d), big = steps[0].d; let snap = 0;
      for (const { k } of steps.slice(0, 4)) { let lo = 0.05 + k * 24 / N, hi = lo + 24 / N, a = seq[k], b = seq[(k + 1) % N]; for (let z = 0; z < 5; z++) { const mid = (lo + hi) / 2, m = await at(mid); if (jump(a, m) > jump(m, b)) { hi = mid; b = m; } else { lo = mid; a = m; } } snap = Math.max(snap, jump(a, b)); }
      snap = Math.max(snap, jump(await at(23.995), await at(0.005)));
      const p = 0.35 * ramp(dark, 8, 26) + 0.3 * (0.75 * ramp(hue, 2, 9) + 0.25 * ramp(dawnDusk, 0.5, 3)) + 0.35 * Math.min(ramp(big, 24, 13), ramp(snap, 5, 1.5)) * ramp(dark, 4, 14);
      parts.push(p); say('clock', { dark: r1(dark), hue: r1(hue), dawnDusk: r1(dawnDusk), big: r1(big), snap: r1(snap), p: r1(p * 10) }); note.clock = `noon is ${r1(dark)} L* lighter than night, smallest colour shift ${r1(hue)}, fastest half hour ${r1(big)} L*, sharpest snap ${r1(snap)} L*`; await st.close();
    } catch (e) { parts.push(0); problems.push(`clock: ${e.message.split('\n')[0].slice(0, 140)}`); }
  }
  return mean(parts);
}

// ---------- the glide ----------
async function glide() {
  const smooth = [];
  for (const [level, hour] of [[B, 16]]) {
    try {
      const w = 480, h = 270, st = await open(level, w, h), sc = h / W, total = level.stops.length - 1; let prev = null, frames = 0, pops = 0; const where = [];
      const shot = async (u) => { const c = cameraAt(level, u); return st.grey({ camX: c.x, camY: c.y, hour }); };
      // Something that slides out from behind an edge shrinks as the step shrinks. A pop stays the same size. So look closer at every suspect.
      const jump = async (u0, u1, F0, F1, px) => { const last = px < 0.4; if (!popped(F0, F1, w, h, 12, 3, last)) return false; if (last) return true; const m = (u0 + u1) / 2, F = await shot(m); return await jump(u0, m, F0, F, px / 2) || await jump(m, u1, F, F1, px / 2); };
      for (let i = 0; i < total; i++) {
        const len = Math.abs(level.stops[i + 1].x - level.stops[i].x) * sc, n = Math.round(len / 6);
        for (let k = 0; k < n; k++) {
          const u = i + k / n, G = await shot(u);
          if (prev) { frames++; if (await jump(prev.u, u, prev.G, G, 6)) { pops++; if (where.length < 6) where.push(`x ${Math.round(cameraAt(level, u).x)}`); } }
          prev = { u, G };
        }
      }
      smooth.push(ramp(pops / frames, 0.035, 0.002)); say('glide', { frames, pops, where });
      if (pops) note.glide = `${pops} of ${frames} camera steps jump, first near ${where.slice(0, 3).join(', ')}`;
      await st.close();
    } catch (e) { smooth.push(0); problems.push(`glide: ${e.message.split('\n')[0].slice(0, 140)}`); }
  }
  return mean(smooth);
}
// A change is honest if every new value was already within a few pixels of the same spot. Counts 6 by 6 patches that hold something new.
function popped(P, Q, w, h, rx, ry, close) {
  const lo = new Uint8Array(w * h), hi = new Uint8Array(w * h), lo2 = new Uint8Array(w * h), hi2 = new Uint8Array(w * h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { let a = 255, b = 0; for (let k = Math.max(0, x - rx); k <= Math.min(w - 1, x + rx); k++) { const v = P[y * w + k]; if (v < a) a = v; if (v > b) b = v; } lo[y * w + x] = a; hi[y * w + x] = b; }
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { let a = 255, b = 0; for (let k = Math.max(0, y - ry); k <= Math.min(h - 1, y + ry); k++) { const i = k * w + x; if (lo[i] < a) a = lo[i]; if (hi[i] > b) b = hi[i]; } lo2[y * w + x] = a; hi2[y * w + x] = b; }
  const X = new Uint8Array(w * h); for (let i = 0; i < X.length; i++) X[i] = Math.max(0, Q[i] - hi2[i], lo2[i] - Q[i]);
  if (close) for (let y = 0; y < h; y++) for (let x = 0; x < w;) { let e = x; while (e < w && X[y * w + e] > 6) e++; if (e - x < 3) for (let k = x; k < Math.max(e, x + 1); k++) X[y * w + k] = 0; x = Math.max(e, x + 1); } // one snapped pixel is not a pop
  let bad = 0; for (let y = 6; y + 6 <= h - 6; y += 6) for (let x = 12; x + 6 <= w - 12; x += 6) { let d = 0; for (let j = 0; j < 6; j++) for (let k = 0; k < 6; k++) { d += X[(y + j) * w + x + k]; } if (d / 36 > 7) bad++; }
  return bad >= 2;
}

// ---------- cost and sameness ----------
async function busiest() { try { const st = await open(A, 1280, 720); for (const w of [{ hour: 17 }, { hour: 21, rain: 1, fog: 0.6 }]) for (let u = 0; u <= 5; u += 0.25) { const c = cameraAt(A, u); costs.push(await st.cost({ camX: c.x, camY: c.y, ...w })); } await st.close(); } catch (e) { problems.push(`cost: ${e.message.split('\n')[0].slice(0, 140)}`); costs.push(null); } }
async function sameness() {
  try { const pics = []; for (const order of [[3, 0, 5, 2], [2, 5, 1, 0, 3]]) { const st = await open(B, 480, 270), got = {}; for (const i of order) { const s = B.stops[i]; await st.frame({ camX: s.x + 90, camY: s.y, hour: (i * 5 + 3) % 24 }); got[i] = (await st.frame({ camX: s.x, camY: s.y, hour: 15 })).px; } pics.push(got); await st.close(); }
    return mean([0, 2, 3, 5].map((i) => { let n = 0; const a = pics[0][i], b = pics[1][i]; for (let j = 0; j < a.length; j += 4) if (Math.abs(a[j] - b[j]) + Math.abs(a[j + 1] - b[j + 1]) + Math.abs(a[j + 2] - b[j + 2]) > 6) n++; return ramp(n / (a.length / 4), 0.01, 0.0005); })); } catch (e) { problems.push(`sameness: ${e.message.split('\n')[0].slice(0, 140)}`); return 0; }
}

// ---------- run ----------
const parts = []; const add = (name, max, share, why) => parts.push({ name, points: Math.round(clamp(share) * max * 100) / 100, max, why });
if (shotDir) fs.mkdirSync(shotDir, { recursive: true });
let clk = 0, gl = 0, same = 0, md = null; const ready = folder && fs.existsSync(path.join(folder, 'place.js'));
if (ready) { let n = 1; for (const s of SETUPS) { await readability(s, n); n += s.shots.length; } const alive = out.holes.some((v) => v > 0); say('time', Date.now() - started); if (alive) { md = await moods(); clk = await clock(); say('time', Date.now() - started); gl = await glide(); await busiest(); same = await sameness(); say('time', Date.now() - started); } await kill(); }
else problems.push('place.js is missing');
const form = weak(out.form), diff = weak(out.diff), flat = weak(out.flat), dressed = 0.1 + 0.9 * Math.min(form, diff, flat);
const ok = costs.filter(Boolean), top = (k) => Math.max(...ok.map((c) => c[k])), LIMIT = { calls: 250, points: 3000, paintedScreens: 9, heldScreens: 9 };
const costShare = ok.length && costs.every(Boolean) ? (top('forbidden') ? 0 : Object.entries(LIMIT).reduce((p, [k, l]) => p * ramp(top(k), l * 2, l), 1)) : 0;
const c = (a) => `average ${r1(mean(a) * 100)}%, worst fifth ${r1((weak(a) - 0.4 * mean(a)) / 0.6 * 100)}%, over ${a.length} checks`, low = (a) => a.length ? 0.5 * mean(a) + 0.5 * Math.min(...a) : 0, f2 = (a) => a.map((v) => Math.round(v * 100) / 100).join(', ');
let rain = 0, fogS = 0, turn = 0, night = 0;
if (md) {
  const wet = md.rainOut.map((v) => ramp(v, 1.5, 6)), dry = md.rainIn.map((v) => ramp(v / Math.max(0.5, mean(md.rainOut)), 1, 0.5));
  rain = low(wet) * (0.35 + 0.65 * mean(dry)) * 0.8 + 0.2 * low(md.rainSky.map((v) => ramp(v, 4, 18))) * ramp(mean(md.rainOut), 0.5, 1.5);
  fogS = low(md.fogFar.map((v, i) => ramp(v, 0.9, 0.42) * ramp(md.fogNear[i], 0.35, 0.72))) * (0.6 + 0.4 * mean(md.deep));
  turn = low(md.turn.map((v) => ramp(v, 0.02, 0.17))); night = low(md.night.map(([v, , lights]) => ramp(v, 0.75, 0.25) * ramp(lights, 6, 24)));
}
const rep = low(out.repeat.map((v) => ramp(v, 0.3, 0.03)));
add('Ground line reads in greyscale', 4, weak(out.line) * dressed, c(out.line)); add('Courier stands out along the route', 2, weak(out.courier) * dressed, c(out.courier));
add('Dangers read, in every weather', 6, weak(out.hazard) * dressed, c(out.hazard)); add('Her door leads, the false door does not', 5, (0.35 * weak(out.exit) + 0.65 * weak(out.lead)) * dressed, `her door: ${c(out.exit)}; the lead over the false door: ${c(out.lead)}`);
add('The wheel is seen whole and apart', 4, weak(out.landmark) * dressed, c(out.landmark));
add('Rain changes the ground outside, not indoors', 4, rain * dressed, md ? `change outside ${f2(md.rainOut)}, inside ${f2(md.rainIn)}, sky darker by ${f2(md.rainSky)}` : 'not measured');
add('Fog thickens with distance', 4, fogS * dressed, md ? `contrast kept far away ${f2(md.fogFar)}, near ${f2(md.fogNear)}, depth ${f2(md.deep)}` : 'not measured');
add('Light and shade change sides with the sun', 4, turn * dressed, md ? `difference between morning and afternoon at each stop ${f2(md.turn)}` : 'not measured');
add('Night is its own picture', 4, night * dressed, md ? `share of the night picture that is the day turned down ${f2(md.night.map((q) => q[0]))}, brightest things above the middle tone by ${f2(md.night.map((q) => q[2]))} L*` : 'not measured');
add('The clock runs smoothly', 2, clk * dressed, note.clock || 'not measured'); add('No visible stamps', 4, rep * dressed, `share of patches with a twin at each stop ${f2(out.repeat)}`);
add('Within budget', 5, costShare * dressed, ok.length ? `busiest frame: ${top('calls')} calls, ${top('points')} points, ${top('paintedScreens')} screens painted, ${top('heldScreens')} held, ${top('forbidden')} forbidden` : 'not measured');
add('No pops, no holes, same picture', 2, Math.min(gl, mean(out.holes), same) * dressed, `${note.glide || (gl ? 'no jumps' : 'jumps not measured')}, screen filled ${r1(mean(out.holes) * 100)}%, repeatable ${r1(same * 100)}%`);
const score = Math.round(parts.reduce((s, p) => s + p.points, 0) * 10) / 10;
const final = judged === null ? {} : { judged, final: Math.round((judged + score * clamp(judged / 12)) * 10) / 10 };
console.log(JSON.stringify({ score, outOf: 50, ...final, dressed: { factor: Math.round(dressed * 100) / 100, form: Math.round(form * 100) / 100, stopsDiffer: Math.round(diff * 100) / 100, notFlat: Math.round(flat * 100) / 100 }, parts, problems: problems.slice(0, 12) }, null, 1));
process.exit(0);
