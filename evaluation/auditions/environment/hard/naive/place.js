// A quick first draft: sky, hills, simple buildings per zone, a dark overlay at night.
import { routeY } from './engine.js';
const KEYS = [[0, '#0a1230', '#1b2850'], [5, '#141c40', '#3a3a60'], [7, '#7aa0c8', '#f0c8a0'], [12, '#6fb0e0', '#cfe6f0'], [17, '#7a9cc0', '#f0c890'], [18.5, '#40406a', '#e08050'], [20, '#141a3a', '#3a3558'], [24, '#0a1230', '#1b2850']];
const hex = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
const mixc = (a, b, k) => { a = hex(a); b = hex(b); return `rgb(${a.map((v, i) => Math.round(v + (b[i] - v) * k)).join(',')})`; };
export function createPlace({ level }) {
  const houses = [], trees = [], stones = [];
  for (let i = 0; i < 26; i++) houses.push({ x: i * 190 - 400, w: 90 + (i * 37) % 80, h: 120 + (i * 53) % 120 });
  for (let i = 0; i < 60; i++) trees.push({ x: i * 170 - 900 + (i * 71) % 90, h: 60 + (i * 31) % 70 });
  for (let i = 0; i < 500; i++) stones.push({ x: Math.random() * 11000 - 1500, y: 30 + Math.random() * 300, r: 3 + Math.random() * 9 });
  const zone = Object.fromEntries(level.zones.map((z) => [z.id, z]));
  function drawBack(ctx, v) {
    const W = v.width, H = v.height, s = v.scale; let i = 0; while (KEYS[i + 1][0] < v.hour) i++;
    const [h0, t0, l0] = KEYS[i], [h1, t1, l1] = KEYS[i + 1], k = (v.hour - h0) / (h1 - h0);
    const g = ctx.createLinearGradient(0, 0, 0, H); g.addColorStop(0, mixc(t0, t1, k)); g.addColorStop(0.7, mixc(l0, l1, k)); ctx.fillStyle = g; ctx.fillRect(0, 0, W, H);
    const seen = (x, d = 1) => v.x(x, d) > -20 && v.x(x, d) < W + 20;
    ctx.fillStyle = '#8c95a5'; ctx.beginPath(); ctx.moveTo(0, H); for (let x = 0; x <= W + 20; x += 20) ctx.lineTo(x, H * 0.55 - Math.sin((x / s + v.camX * 0.1) * 0.005) * 60 * s - Math.sin((x / s + v.camX * 0.1) * 0.013) * 25 * s); ctx.lineTo(W, H); ctx.fill();
    const lm = level.landmark;
    if (!v.hideLandmark) { const x = v.x(lm.x, lm.depth), y = v.y(lm.baseY, lm.depth), r = lm.w / 2 * s, cy = y - (lm.h * s - r); ctx.fillStyle = '#7a4a3c'; ctx.fillRect(x - 40 * s, cy, 80 * s, y - cy); ctx.strokeStyle = '#4a4038'; ctx.lineWidth = 12 * s; ctx.beginPath(); ctx.arc(x, cy, r - 6 * s, 0, 7); ctx.stroke(); ctx.lineWidth = 5 * s; for (let a = 0; a < 8; a++) { ctx.beginPath(); ctx.moveTo(x, cy); ctx.lineTo(x + Math.cos(a * 0.785) * r * 0.95, cy + Math.sin(a * 0.785) * r * 0.95); ctx.stroke(); } }
    for (const h of houses) { if (!seen(h.x + h.w / 2, 0.4)) continue; ctx.fillStyle = '#7d6a62'; const x = v.x(h.x, 0.4), y = H * 0.68 - h.h * s; ctx.fillRect(x, y, h.w * s, H); ctx.fillStyle = '#3c3a44'; for (let a = 0; a < 3; a++) for (let b = 0; b < 3; b++) ctx.fillRect(x + (12 + a * 26) * s, y + (14 + b * 34) * s, 12 * s, 18 * s); }
    for (const z of level.zones) { // back walls
      const x = v.x(z.from), w = (z.to - z.from) * s, y = v.y(routeY(level, (z.from + z.to) / 2));
      if (z.id === 'hall') { ctx.fillStyle = '#6b5148'; ctx.fillRect(x, y - 480 * s, w, 480 * s); ctx.fillStyle = '#b8ccd0'; for (let q = z.from + 80; q < z.to - 120; q += 220) if (seen(q + 50)) ctx.fillRect(v.x(q), y - 380 * s, 110 * s, 170 * s); }
      if (z.id === 'steps') { ctx.fillStyle = '#75584c'; ctx.fillRect(x, y - 330 * s, w, 480 * s); }
      if (z.id === 'yard') for (let q = z.from + 60; q < z.to - 100; q += 150) { if (!seen(q + 50)) continue; const by = v.y(routeY(level, q)); ctx.fillStyle = '#5a4636'; ctx.fillRect(v.x(q), by - 280 * s, 8 * s, 280 * s); ctx.fillStyle = (q | 0) % 100 < 50 ? '#3f5f94' : '#a04038'; ctx.fillRect(v.x(q + 14), by - 270 * s, 110 * s, 180 * s); }
      if (z.id === 'halt') { const q = z.from + 200, by = v.y(routeY(level, q)); ctx.fillStyle = '#5c6a60'; ctx.fillRect(v.x(q), by - 190 * s, 260 * s, 20 * s); ctx.fillRect(v.x(q + 10), by - 170 * s, 10 * s, 170 * s); ctx.fillRect(v.x(q + 240), by - 170 * s, 10 * s, 170 * s); }
    }
    for (const t of trees) if (seen(t.x) && (t.x < zone.halt.to || t.x > zone.door.from)) { const by = v.y(routeY(level, t.x)); ctx.fillStyle = '#4d6340'; ctx.beginPath(); ctx.moveTo(v.x(t.x), by - t.h * s * 1.5); ctx.lineTo(v.x(t.x + 30), by); ctx.lineTo(v.x(t.x - 30), by); ctx.fill(); }
    const o = level.falseDoor; ctx.fillStyle = '#6e6660'; ctx.fillRect(v.x(o.x - 50), v.y(o.y - 40), (o.w + 100) * s, (o.h + 40) * s); ctx.fillStyle = '#3a3634'; ctx.fillRect(v.x(o.x), v.y(o.y), o.w * s, o.h * s);
    const e = level.exit; ctx.fillStyle = '#8a8078'; ctx.fillRect(v.x(e.x - 160), v.y(e.y - 80), 420 * s, (e.h + 80) * s); ctx.fillStyle = '#6a3f38'; ctx.beginPath(); ctx.moveTo(v.x(e.x - 190), v.y(e.y - 80)); ctx.lineTo(v.x(e.x + 50), v.y(e.y - 200)); ctx.lineTo(v.x(e.x + 290), v.y(e.y - 80)); ctx.fill();
    ctx.fillStyle = '#5b4a3e'; ctx.beginPath(); ctx.moveTo(0, H); const L = v.camX - W / 2 / s, R = v.camX + W / 2 / s; ctx.lineTo(0, v.y(routeY(level, L))); for (const p of level.route) if (p[0] > L && p[0] < R) ctx.lineTo(v.x(p[0]), v.y(p[1])); ctx.lineTo(W, v.y(routeY(level, R))); ctx.lineTo(W, H); ctx.fill();
    ctx.fillStyle = '#6f5c4e'; for (const q of stones) if (seen(q.x)) { ctx.beginPath(); ctx.arc(v.x(q.x), v.y(routeY(level, q.x) + q.y), q.r * s, 0, 7); ctx.fill(); }
    for (const h of level.hazards) { ctx.fillStyle = h.kind === 'vat' ? '#2f6f9a' : h.kind === 'gap' ? '#a8b4bc' : 'rgba(235,235,235,0.6)'; ctx.fillRect(v.x(h.x), v.y(h.y), h.w * s, (h.kind === 'gap' ? 400 : h.h) * s); }
    if (v.fog) { ctx.fillStyle = `rgba(200,206,210,${0.5 * v.fog})`; ctx.fillRect(0, 0, W, H); }
    if (v.rain) { ctx.fillStyle = `rgba(60,70,84,${0.35 * v.rain})`; ctx.fillRect(0, 0, W, H); ctx.strokeStyle = `rgba(220,230,240,${0.4 * v.rain})`; ctx.lineWidth = 1; ctx.beginPath(); for (let q = 0; q < 200; q++) { const x = (q * 7919) % W, y = (q * 6271) % H; ctx.moveTo(x, y); ctx.lineTo(x - 4 * s, y + 24 * s); } ctx.stroke(); }
    const day = Math.max(0, Math.min(1, (v.hour - 5) / 2, (20 - v.hour) / 2)); ctx.fillStyle = `rgba(10,16,48,${0.6 * (1 - day)})`; ctx.fillRect(0, 0, W, H);
    ctx.fillStyle = day < 0.5 ? '#ffd070' : '#8a4a30'; ctx.fillRect(v.x(e.x), v.y(e.y), e.w * s, e.h * s);
  }
  return { drawBack, drawFront() {} };
}
