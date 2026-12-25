// For the graders of both effects sets. Opens a candidate's effect.js on our own copy of the stage and measures the pictures.
import { createServer } from 'node:http';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { extname, join, resolve, sep } from 'node:path';

const types = { '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json', '.png': 'image/png' };

// Everything under /fixtures/ comes from the exam, everything else from the candidate. swap = { '/fixtures/rules.json': 'text' } replaces a file.
export async function open(candidate, fixtures, swap = {}) {
  const server = createServer((q, r) => {
    const url = decodeURIComponent(q.url.split('?')[0]), ours = url.startsWith('/fixtures/');
    const home = resolve(ours ? fixtures : candidate), file = resolve(join(home, ours ? url.slice(10) : url));
    try { if (!file.startsWith(home + sep)) throw 0; const body = swap[url] ?? readFileSync(file); r.writeHead(200, { 'content-type': types[extname(file)] ?? 'text/plain' }); r.end(body); } catch { r.writeHead(404); r.end(); }
  }).listen(0, '127.0.0.1');
  await new Promise((ok) => server.once('listening', ok));
  const browser = await createRequire(import.meta.url)('playwright').chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1280, height: 780 } }), errors = [];
  page.on('pageerror', (e) => errors.push(e.message));
  await page.addInitScript(() => { window.HOLD = true; });
  await page.goto(`http://127.0.0.1:${server.address().port}/fixtures/stage.html`);
  await page.evaluate(() => Stage.ready);
  await page.evaluate(measure);
  return { page, errors, close: async () => { await browser.close(); server.close(); } };
}
export function save(dir, name, url) { mkdirSync(dir, { recursive: true }); writeFileSync(join(dir, name), Buffer.from(url.split(',')[1], 'base64')); return join(dir, name); }

function measure() {
  const W = 1280, H = 720, canvas = document.getElementById('game'), ctx = canvas.getContext('2d');
  const lin = new Float32Array(256).map((_, i) => { const c = i / 255; return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4; });
  const shot = (ms, o) => { const cost = Stage.frame(ms, o); return Object.assign(ctx.getImageData(0, 0, W, H).data, { cost }); };
  const lum = (d, i) => 0.2126 * lin[d[i]] + 0.7152 * lin[d[i + 1]] + 0.0722 * lin[d[i + 2]];
  const ratio = (a, b) => (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);
  const rgb = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
  const bare = { heroes: [], players: [], wardens: false, scenery: false, plain: true, camera: false };
  const hot = (r, g, b) => { const v = Math.max(r, g, b), c = v - Math.min(r, g, b); if (v < 115 || c / v < 0.5 || v !== r || g < b) return false; const hue = 60 * (g - b) / c; return hue < 52; };

  window.M = {
    // Contrast with the bare floor along 72 directions. rim(angle) is where the edge should be, in metres from the middle.
    // outer = the farthest place that differs from the floor by 1.5:1. best = the strongest contrast within 0.3 m of the rim.
    edge(ms, o, x, y, rim, reach = 8) {
      const d = shot(ms, { ...bare, ...o }), f = rgb(Stage.base[o.floor]), base = lum([...f], 0), rows = [];
      for (let k = 0; k < 72; k++) {
        const a = k * Math.PI / 36, want = rim(a); let outer = 0, best = 1;
        for (let r = 0; r < reach; r += 0.01) {
          const [px, py] = Stage.view.toScreen(x + Math.cos(a) * r, y + Math.sin(a) * r).map(Math.round);
          if (px < 0 || py < 0 || px >= W || py >= H) break;
          const c = ratio(lum(d, (py * W + px) * 4), base);
          if (c >= 1.5) outer = r; if (Math.abs(r - want) <= 0.3) best = Math.max(best, c);
        }
        rows.push({ want, outer, best });
      }
      return rows;
    },
    // Pixels in a hot danger colour, on the plain floor.
    hot(ms, o) { const d = shot(ms, { ...bare, ...o }); let n = 0; for (let i = 0; i < d.length; i += 4) if (hot(d[i], d[i + 1], d[i + 2])) n++; return n; },
    // Pixels of any strong colour that is not in the floor.
    vivid(ms, o) { const d = shot(ms, { ...bare, ...o }), f = rgb(Stage.base[o.floor]); let n = 0; for (let i = 0; i < d.length; i += 4) { const v = Math.max(d[i], d[i + 1], d[i + 2]), c = v - Math.min(d[i], d[i + 1], d[i + 2]); if (v > 100 && c / v > 0.45 && Math.abs(d[i] - f[0]) + Math.abs(d[i + 1] - f[1]) + Math.abs(d[i + 2] - f[2]) > 60) n++; } return n; },
    // The candidate's sheet of flames: size, empty borders, and whether the last picture runs on into the first.
    atlas(c) {
      const img = Stage.sheet; if (!img || !c) return { missing: !img ? 'sheet.png' : 'sheet.json' };
      const k = document.createElement('canvas'); k.width = img.width; k.height = img.height; const g = k.getContext('2d'); g.drawImage(img, 0, 0);
      const cols = c.columns, rows = c.rows, n = c.frames, w = img.width / cols, h = img.height / rows, read = (i) => g.getImageData((i % cols) * w, Math.floor(i / cols) * h, w, h).data;
      const all = Array.from({ length: n }, (_, i) => read(i)); let dirty = 0, empty = 0;
      for (const d of all) { let edge = 0, sum = 0; for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const a = d[(y * w + x) * 4 + 3]; sum += a; if ((x < 2 || y < 2 || x >= w - 2 || y >= h - 2) && a > 4) edge++; } if (edge) dirty++; if (sum / (w * h) < 2) empty++; }
      const step = (p, q) => { let s = 0; for (let i = 0; i < p.length; i += 4) for (let j = 0; j < 3; j++) s += Math.abs(p[i + j] * p[i + 3] - q[i + j] * q[i + 3]) / 255; return s / (p.length / 4); };
      const steps = all.slice(1).map((d, i) => step(all[i], d)), mid = [...steps].sort((p, q) => p - q)[steps.length >> 1];
      return { size: [img.width, img.height], cell: [w, h], frames: n, fps: c.fps, whole_cells: Number.isInteger(w) && Number.isInteger(h), cells_with_dirty_border: dirty, empty_cells: empty, middle_step: +mid.toFixed(2), last_to_first: +step(all[n - 1], all[0]).toFixed(2), ratio: +(step(all[n - 1], all[0]) / mid).toFixed(2) };
    },
    sum(ms, o) { const d = shot(ms, { ...o, ...bare }); let s = 0; for (let i = 0; i < d.length; i += 4) s += d[i] + d[i + 1] + d[i + 2]; return s; },
    // How much the picture changes from one frame to the next (sum of brightness change).
    change(from, to, o) {
      let was, rows = []; const step = 1000 / 60;
      for (let ms = from; ms <= to; ms += step) { const d = shot(ms, o), now = new Float32Array(W * H / 4); let k = 0, sum = 0; for (let y = 0; y < H; y += 2) for (let x = 0; x < W; x += 2) { now[k] = lum(d, (y * W + x) * 4); if (was) sum += Math.abs(now[k] - was[k]) * 4; k++; } if (was) rows.push([Math.round(ms), Math.round(sum)]); was = now; }
      return rows;
    },
    // Flashes, camera held still. In each 341 x 256 window (64 px steps): within a tenth of a second, the area that got brighter by 0.1
    // less the area that got darker, or the reverse, is over a quarter of the window (21,824 px). Two such turns in opposite
    // directions are one flash. Things that only move across the window cancel out. Returns the most in any one second.
    flashes(from, to, o) {
      const bw = W / 4, bh = H / 4, n = bw * bh, lo = new Float32Array(n), hi = new Float32Array(n), now = new Float32Array(n), dir = new Int8Array(n), at = new Int32Array(n).fill(-99);
      const windows = []; for (let y = 0; y + 64 <= bh; y += 16) for (let x = 0; x + 85 <= bw; x += 16) windows.push({ x, y, net: [], last: 0, turns: [] });
      for (const w of windows) w.y = Math.min(w.y, bh - 64);
      let f = 0, biggest = 0; const table = new Float64Array((bw + 1) * (bh + 1));
      for (let ms = from; ms <= to; ms += 1000 / 30, f++) {
        const d = shot(ms, { ...o, camera: false }); now.fill(0);
        for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) now[(y >> 2) * bw + (x >> 2)] += lum(d, (y * W + x) * 4) / 16;
        const move = new Int8Array(n);
        for (let k = 0; k < n; k++) {
          const l = now[k]; if (!f) { lo[k] = hi[k] = l; continue; }
          if (l < lo[k]) lo[k] = l; if (l > hi[k]) hi[k] = l;
          if (l - lo[k] >= 0.1 && lo[k] < 0.8) { if (dir[k] !== 1 || f - at[k] > 3) move[k] = 1; dir[k] = 1; at[k] = f; lo[k] = hi[k] = l; }
          else if (hi[k] - l >= 0.1 && l < 0.8) { if (dir[k] !== -1 || f - at[k] > 3) move[k] = -1; dir[k] = -1; at[k] = f; lo[k] = hi[k] = l; }
        }
        for (let y = 1; y <= bh; y++) { let row = 0; for (let x = 1; x <= bw; x++) { row += move[(y - 1) * bw + x - 1]; table[y * (bw + 1) + x] = table[(y - 1) * (bw + 1) + x] + row; } }
        for (const w of windows) {
          const c = (x, y) => table[y * (bw + 1) + x];
          w.net.push(16 * (c(w.x + 85, w.y + 64) - c(w.x, w.y + 64) - c(w.x + 85, w.y) + c(w.x, w.y))); if (w.net.length > 3) w.net.shift();
          const sum = w.net.reduce((p, q) => p + q, 0); biggest = Math.max(biggest, Math.abs(sum));
          if (Math.abs(sum) > 21824 && Math.sign(sum) !== w.last) { w.last = Math.sign(sum); w.turns.push(ms); w.net = []; }
        }
      }
      let most = 0, turns = [];
      for (const w of windows) for (let i = 0; i < w.turns.length; i++) { let j = i; while (j < w.turns.length && w.turns[j] < w.turns[i] + 1000) j++; if (Math.floor((j - i) / 2) > most || !turns.length) { most = Math.max(most, Math.floor((j - i) / 2)); turns = w.turns; } }
      return { most, turns: turns.map(Math.round), biggest };
    },
    // How much of each figure still shows through what is drawn over it: 1 = all, 0 = nothing.
    // Drawn twice with a dark and a light figure. What the effect hides or washes out, it takes from the difference.
    seen(from, to, o, spots) {
      const go = (ms, colour, fx) => { const who = spots.map((s) => ({ ...s, colour, flat: true })); return shot(ms, { ...o, ...bare, ground: fx, air: fx, heroes: who, players: who }); };
      const a0 = go(from, '#202020', false), b0 = go(from, '#d0d0d0', false), px = spots.map(() => []);
      for (let i = 0; i < a0.length; i += 4) if (b0[i] - a0[i] > 150) { const x = (i / 4) % W, y = Math.floor(i / 4 / W); let who = 0, near = 1e9; spots.forEach((s, k) => { const [sx, sy] = Stage.view.toScreen(s.x, s.y, 0.9), q = Math.hypot(sx - x, sy - y); if (q < near) { near = q; who = k; } }); px[who].push(i); }
      const run = spots.map(() => 0), worst = spots.map(() => ({ longest: 0, least: 1 }));
      for (let ms = from; ms <= to; ms += 1000 / 30) {
        const a = go(ms, '#202020', true), b = go(ms, '#d0d0d0', true);
        px.forEach((list, k) => { let s = 0; for (const i of list) s += Math.abs(b[i + 1] - a[i + 1]) / 176; s /= list.length || 1; worst[k].least = Math.min(worst[k].least, s); run[k] = s < o.limit ? run[k] + 1000 / 30 : 0; worst[k].longest = Math.max(worst[k].longest, run[k]); });
      }
      return worst.map((w, k) => ({ at: [spots[k].x, spots[k].y], least: +w.least.toFixed(2), longest_hidden_ms: Math.round(w.longest) }));
    },
    cost(from, to, o) { const top = { draws: 0, screens: 0, blurs: 0, camera: 0 }; for (let ms = from; ms <= to; ms += 1000 / 60) { const c = Stage.frame(ms, o); top.draws = Math.max(top.draws, c.draws); top.screens = Math.max(top.screens, c.screens); top.blurs = Math.max(top.blurs, c.blurs); top.camera = Math.max(top.camera, Math.hypot(...c.camera)); } return top; },
    same(ms, o) { const a = shot(ms, o); for (const t of [0, 3000, 1234, ms - 17, ms + 400]) Stage.frame(t, o); const b = shot(ms, o); let n = 0; for (let i = 0; i < a.length; i++) if (Math.abs(a[i] - b[i]) > 2) n++; return n === 0; },
    sheet(times, o, cols = 4, scale = 0.5, grey = false) {
      const c = document.createElement('canvas'), w = W * scale, h = H * scale; c.width = cols * w; c.height = Math.ceil(times.length / cols) * h; const g = c.getContext('2d');
      times.forEach((ms, i) => { Stage.frame(ms, o); g.filter = grey ? 'grayscale(1)' : 'none'; g.drawImage(canvas, (i % cols) * w, Math.floor(i / cols) * h, w, h); g.filter = 'none'; g.fillStyle = '#fff'; g.strokeStyle = '#000'; g.lineWidth = 3; g.font = '18px sans-serif'; g.strokeText(ms + ' ms', (i % cols) * w + 8, Math.floor(i / cols) * h + 22); g.fillText(ms + ' ms', (i % cols) * w + 8, Math.floor(i / cols) * h + 22); });
      return c.toDataURL('image/png');
    },
  };
}
