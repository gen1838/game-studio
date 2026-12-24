// Slow Letters: the small picture engine. The studio keeps this file; changes you make to it are not used.
// One world unit is the same size at every depth. Depth only changes how fast a thing slides past.
export const WORLD_HEIGHT = 900; // the screen always shows 900 world units from top to bottom

// ---------- level helpers ----------
export function routeY(level, x) {
  const r = level.route;
  if (x <= r[0][0]) return r[0][1];
  for (let i = 1; i < r.length; i++) {
    const [x0, y0] = r[i - 1], [x1, y1] = r[i];
    if (x <= x1 && x1 > x0) return y0 + (y1 - y0) * (x - x0) / (x1 - x0);
  }
  return r[r.length - 1][1];
}
// The camera glides in straight lines from stop to stop. u = 0 is the first stop, u = 1 the second, and so on.
export function cameraAt(level, u) {
  const s = level.stops, i = Math.max(0, Math.min(s.length - 2, Math.floor(u))), k = Math.max(0, Math.min(1, u - i));
  return { x: s[i].x + (s[i + 1].x - s[i].x) * k, y: s[i].y + (s[i + 1].y - s[i].y) * k };
}
export function makeView({ width, height, camX, camY, hour, rain = 0, fog = 0, hideLandmark = false }) {
  const scale = height / WORLD_HEIGHT;
  return Object.freeze({
    width, height, scale, camX, camY, hour, rain, fog, hideLandmark,
    x: (wx, depth = 1) => width / 2 + (wx - camX) * depth * scale,
    y: (wy, depth = 1) => height / 2 + (wy - camY) * depth * scale,
  });
}

// ---------- the courier (drawn by the engine, between drawBack and drawFront) ----------
const mix = (a, b, k) => a.map((v, i) => Math.round(v + (b[i] - v) * k));
const css = (c) => `rgb(${c[0]},${c[1]},${c[2]})`;
export function daylight(hour) { // 0 at night, 1 in full day
  const h = ((hour % 24) + 24) % 24, up = Math.min(1, Math.max(0, (h - 5) / 2.2)), down = Math.min(1, Math.max(0, (19.6 - h) / 2.2));
  const k = Math.min(up, down); return k * k * (3 - 2 * k);
}
export function courierCoat(hour) { return mix([134, 118, 84], [214, 172, 72], daylight(hour)); }
export const COURIER = { width: 40, height: 96, coat: { left: -18, right: 18, top: -76, bottom: -26 } };
export function drawCourier(ctx, view, level, wx) {
  const s = view.scale, d = daylight(view.hour), coat = courierCoat(view.hour), dark = mix([30, 32, 44], [62, 50, 44], d);
  ctx.save(); ctx.translate(view.x(wx), view.y(routeY(level, wx))); ctx.scale(s, s);
  ctx.fillStyle = css(dark); ctx.fillRect(-10, -28, 8, 28); ctx.fillRect(4, -28, 8, 28); ctx.fillRect(-11, -4, 12, 4); ctx.fillRect(3, -4, 12, 4);
  ctx.fillStyle = css(coat); ctx.beginPath(); ctx.moveTo(-10, -76); ctx.lineTo(10, -76); ctx.lineTo(18, -26); ctx.lineTo(-18, -26); ctx.closePath(); ctx.fill();
  ctx.fillStyle = css(mix([110, 84, 74], [214, 160, 130], d)); ctx.beginPath(); ctx.arc(2, -84, 8, 0, 7); ctx.fill();
  ctx.fillStyle = css(coat); ctx.beginPath(); ctx.moveTo(-14, -87); ctx.lineTo(16, -87); ctx.lineTo(8, -98); ctx.lineTo(-7, -98); ctx.closePath(); ctx.fill();
  ctx.fillStyle = css(dark); ctx.fillRect(-20, -52, 17, 15); ctx.restore();
}

// ---------- cost counting ----------
export const cost = { on: false, calls: 0, points: 0, area: 0, forbidden: 0, heldPixels: 0 };
const P = CanvasRenderingContext2D.prototype, C = HTMLCanvasElement.prototype;
const native = {}; for (const k of Object.getOwnPropertyNames(P)) { const d = Object.getOwnPropertyDescriptor(P, k); if (typeof d.value === 'function') native[k] = d.value; }
const wd = Object.getOwnPropertyDescriptor(C, 'width'), hd = Object.getOwnPropertyDescriptor(C, 'height'), held = new WeakMap();
const track = (c) => { const a = wd.get.call(c) * hd.get.call(c); cost.heldPixels += a - (held.get(c) || 0); held.set(c, a); };
Object.defineProperty(C, 'width', { ...wd, set(v) { wd.set.call(this, v); track(this); } });
Object.defineProperty(C, 'height', { ...hd, set(v) { hd.set.call(this, v); track(this); } });
globalThis.OffscreenCanvas = undefined;
const S = new WeakMap();
const st = (c) => { let s = S.get(c); if (!s) S.set(c, s = { m: null, x0: 1e9, y0: 1e9, x1: -1e9, y1: -1e9, len: 0, lx: 0, ly: 0 }); return s; };
const mat = (c) => { const s = st(c); return s.m || (s.m = native.getTransform.call(c)); };
const wrap = (k, f) => { const n = native[k]; if (n) P[k] = function (...a) { if (cost.on) f(this, a); return n.apply(this, a); }; };
for (const k of ['save', 'restore', 'translate', 'scale', 'rotate', 'transform', 'setTransform', 'resetTransform', 'reset']) wrap(k, (c) => { st(c).m = null; });
const pt = (c, x, y, move) => { const m = mat(c), s = st(c), X = m.a * x + m.c * y + m.e, Y = m.b * x + m.d * y + m.f; if (!move) s.len += Math.hypot(X - s.lx, Y - s.ly); s.lx = X; s.ly = Y; if (X < s.x0) s.x0 = X; if (X > s.x1) s.x1 = X; if (Y < s.y0) s.y0 = Y; if (Y > s.y1) s.y1 = Y; };
wrap('beginPath', (c) => { const s = st(c); s.x0 = s.y0 = 1e9; s.x1 = s.y1 = -1e9; s.len = 0; });
wrap('moveTo', (c, a) => { cost.points++; pt(c, a[0], a[1], true); });
wrap('lineTo', (c, a) => { cost.points++; pt(c, a[0], a[1]); });
wrap('quadraticCurveTo', (c, a) => { cost.points += 2; pt(c, a[0], a[1]); pt(c, a[2], a[3]); });
wrap('bezierCurveTo', (c, a) => { cost.points += 3; pt(c, a[0], a[1]); pt(c, a[2], a[3]); pt(c, a[4], a[5]); });
wrap('arcTo', (c, a) => { cost.points += 2; pt(c, a[0], a[1]); pt(c, a[2], a[3]); });
const box = (c, x, y, w, h) => { pt(c, x, y, true); pt(c, x + w, y); pt(c, x + w, y + h); pt(c, x, y + h); pt(c, x, y); };
wrap('rect', (c, a) => { cost.points += 4; box(c, ...a); });
wrap('roundRect', (c, a) => { cost.points += 8; box(c, a[0], a[1], a[2], a[3]); });
wrap('arc', (c, a) => { cost.points += 4; box(c, a[0] - a[2], a[1] - a[2], 2 * a[2], 2 * a[2]); });
wrap('ellipse', (c, a) => { cost.points += 4; box(c, a[0] - a[2], a[1] - a[3], 2 * a[2], 2 * a[3]); });
const clipArea = (c, x0, y0, x1, y1) => { const W = wd.get.call(c.canvas), H = hd.get.call(c.canvas); return Math.max(0, Math.min(W, x1) - Math.max(0, x0)) * Math.max(0, Math.min(H, y1) - Math.max(0, y0)); };
const rectArea = (c, x, y, w, h) => { const m = mat(c), xs = [x, x + w], ys = [y, y + h]; let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9; for (const a of xs) for (const b of ys) { const X = m.a * a + m.c * b + m.e, Y = m.b * a + m.d * b + m.f; x0 = Math.min(x0, X); x1 = Math.max(x1, X); y0 = Math.min(y0, Y); y1 = Math.max(y1, Y); } return clipArea(c, x0, y0, x1, y1); };
const soft = (c) => { if (c.shadowBlur > 0 || (c.filter && c.filter !== 'none')) cost.forbidden++; };
// Path2D: its points are counted each time it is painted; its area is counted as the whole canvas unless it is small.
const N2 = globalThis.Path2D, P2 = new WeakMap();
const inP = { moveTo: 1, lineTo: 1, quadraticCurveTo: 2, bezierCurveTo: 3, arcTo: 2, arc: 4, ellipse: 4, rect: 4, roundRect: 8 };
globalThis.Path2D = class Path2D extends N2 {
  constructor(p) { super(p); P2.set(this, { n: typeof p === 'string' ? (p.match(/[\d.]+/g) || []).length / 2 : p ? (P2.get(p) || { n: 0 }).n : 0, b: typeof p === 'string' ? null : p && P2.get(p) ? P2.get(p).b && [...P2.get(p).b] : [1e9, 1e9, -1e9, -1e9] }); }
  addPath(p, m) { super.addPath(p, m); const s = P2.get(this); s.n += (P2.get(p) || { n: 0 }).n; s.b = null; }
};
for (const [k, n] of Object.entries(inP)) globalThis.Path2D.prototype[k] = function (...a) {
  N2.prototype[k].apply(this, a); const s = P2.get(this); s.n += n; if (!s.b) return; const g = (x, y) => { s.b[0] = Math.min(s.b[0], x); s.b[1] = Math.min(s.b[1], y); s.b[2] = Math.max(s.b[2], x); s.b[3] = Math.max(s.b[3], y); };
  if (k === 'arc') { g(a[0] - a[2], a[1] - a[2]); g(a[0] + a[2], a[1] + a[2]); } else if (k === 'ellipse') { g(a[0] - a[2], a[1] - a[3]); g(a[0] + a[2], a[1] + a[3]); }
  else if (k === 'rect' || k === 'roundRect') { g(a[0], a[1]); g(a[0] + a[2], a[1] + a[3]); } else for (let i = 0; i + 1 < a.length; i += 2) g(a[i], a[i + 1]);
};
const paintPath = (c, a, stroke) => {
  cost.calls++; soft(c);
  if (a[0] instanceof N2) { const s = P2.get(a[0]) || { n: 0 }; cost.points += s.n; cost.area += s.b ? rectArea(c, s.b[0], s.b[1], s.b[2] - s.b[0], s.b[3] - s.b[1]) * (stroke ? 0.2 : 1) : clipArea(c, 0, 0, 1e9, 1e9); return; }
  const s = st(c), full = clipArea(c, s.x0, s.y0, s.x1, s.y1), m = mat(c);
  cost.area += stroke ? Math.min(clipArea(c, 0, 0, 1e9, 1e9), s.len * c.lineWidth * Math.sqrt(Math.abs(m.a * m.d - m.b * m.c))) : full;
};
wrap('fill', (c, a) => paintPath(c, a, false)); wrap('stroke', (c, a) => paintPath(c, a, true));
wrap('clip', (c, a) => { cost.calls++; if (a[0] instanceof N2) cost.points += (P2.get(a[0]) || { n: 0 }).n; });
wrap('fillRect', (c, a) => { cost.calls++; soft(c); cost.area += rectArea(c, ...a); });
wrap('clearRect', (c, a) => { cost.calls++; cost.area += rectArea(c, ...a); });
wrap('strokeRect', (c, a) => { cost.calls++; soft(c); const m = mat(c); cost.area += 2 * (Math.abs(a[2]) + Math.abs(a[3])) * c.lineWidth * Math.abs(m.a || 1); });
wrap('drawImage', (c, a) => { cost.calls++; soft(c); const i = a[0]; cost.area += a.length >= 9 ? rectArea(c, a[5], a[6], a[7], a[8]) : a.length >= 5 ? rectArea(c, a[1], a[2], a[3], a[4]) : rectArea(c, a[1], a[2], i.width, i.height); });
for (const k of ['fillText', 'strokeText']) wrap(k, (c) => { cost.calls++; });
for (const k of ['createLinearGradient', 'createRadialGradient', 'createConicGradient', 'createPattern']) wrap(k, () => { cost.calls++; });
for (const k of ['getImageData', 'putImageData']) wrap(k, () => { cost.forbidden++; });
export function makeCanvas(w, h) { const c = document.createElement('canvas'); c.width = Math.max(1, Math.ceil(w)); c.height = Math.max(1, Math.ceil(h)); c.getContext('2d', { willReadFrequently: true }); return c; }

// ---------- one loaded place at one screen size ----------
export class Stage {
  constructor(level, width, height) {
    this.level = level; this.width = width; this.height = height;
    this.canvas = document.createElement('canvas'); this.canvas.width = width; this.canvas.height = height;
    this.ctx = this.canvas.getContext('2d', { willReadFrequently: true });
    this.base = cost.heldPixels;
  }
  async build(createPlace) { this.place = await createPlace({ level: structuredClone(this.level), width: this.width, height: this.height, makeCanvas }); return this; }
  // pass: 'all' (default), 'front' (only what is in front of the courier, on clear canvas)
  frame({ camX, camY, hour, rain = 0, fog = 0, hideLandmark = false, courierX = null, pass = 'all' }) {
    const view = makeView({ width: this.width, height: this.height, camX, camY, hour, rain, fog, hideLandmark }), ctx = this.ctx;
    native.reset.call(ctx); Object.assign(cost, { calls: 0, points: 0, area: 0, forbidden: 0 });
    if (pass !== 'front') {
      ctx.fillStyle = '#ff00ff'; ctx.fillRect(0, 0, this.width, this.height); // anything you leave unpainted stays magenta
      cost.on = true; try { this.place.drawBack(ctx, view); } finally { cost.on = false; }
      resetState(ctx);
      if (courierX !== null) drawCourier(ctx, view, this.level, courierX);
    }
    ctx.save(); cost.on = true; try { if (this.place.drawFront) this.place.drawFront(ctx, view); } finally { cost.on = false; }
    ctx.restore();
    const screen = this.width * this.height;
    return { calls: cost.calls, points: Math.round(cost.points), paintedScreens: +(cost.area / screen).toFixed(2), heldScreens: +((cost.heldPixels - this.base) / screen).toFixed(2), forbidden: cost.forbidden };
  }
}
function resetState(ctx) { // drop anything drawBack left behind (unbalanced saves, clips, blend modes) but keep the picture
  const c = ctx.canvas, w = c.width, h = c.height, keep = native.getImageData.call(ctx, 0, 0, w, h); native.reset.call(ctx); native.putImageData.call(ctx, keep, 0, 0);
}
