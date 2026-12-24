// How a pilot sees two pictures. See rubric.md for the model.
const LIN = Float32Array.from({ length: 256 }, (_, i) => { const c = i / 255; return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4; });
const ROOT = Float32Array.from({ length: 4097 }, (_, i) => { const t = i / 4096; return t > 0.008856 ? Math.cbrt(t) : 7.787 * t + 16 / 116; });
const root = (t) => ROOT[t <= 0 ? 0 : t >= 1 ? 4096 : (t * 4096 + 0.5) | 0];
const NONE = [1, 0, 0, 0, 1, 0, 0, 0, 1];
// Machado, Oliveira and Fernandes 2009, full severity, on linear light. The last is no colour at all.
export const EYES = [
  ['ordinary', NONE],
  ['red-blind', [0.152286, 1.052583, -0.204868, 0.114503, 0.786281, 0.099216, -0.003882, -0.048116, 1.051998]],
  ['green-blind', [0.367322, 0.860646, -0.227968, 0.280085, 0.672501, 0.047413, -0.01182, 0.04294, 0.968881]],
  ['blue-blind', [1.255528, -0.076749, -0.178779, -0.078411, 0.930809, 0.147602, 0.004733, 0.691367, 0.3039]],
  ['no colour', [0.2126, 0.7152, 0.0722, 0.2126, 0.7152, 0.0722, 0.2126, 0.7152, 0.0722]],
];
const LEVELS = [1.5, 3, 6, 12, 20];

function toLab(r, g, b, out, i) {
  const x = root((0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047), y = root(0.2126 * r + 0.7152 * g + 0.0722 * b), z = root((0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883);
  out[i] = 116 * y - 16; out[i + 1] = 500 * (x - y); out[i + 2] = 200 * (y - z);
}

/** Half size, linear light. */
function half({ w, h, px }) {
  const W = w >> 1, H = h >> 1, out = new Float32Array(W * H * 3);
  for (let y = 0, o = 0; y < H; y++) for (let x = 0; x < W; x++) for (let c = 0; c < 3; c++) {
    const i = (y * 2 * w + x * 2) * 3 + c;
    out[o++] = (LIN[px[i]] + LIN[px[i + 3]] + LIN[px[i + w * 3]] + LIN[px[i + w * 3 + 3]]) / 4;
  }
  return { W, H, lin: out };
}
function boxPass(src, dst, W, H, r, step, lines, count, stride) {
  const k = 1 / (2 * r + 1);
  for (let l = 0; l < lines; l++) for (let c = 0; c < 3; c++) {
    const at = l * stride + c;
    let sum = src[at] * (r + 1);
    for (let i = 1; i <= r; i++) sum += src[at + Math.min(i, count - 1) * step];
    for (let i = 0; i < count; i++) {
      dst[at + i * step] = sum * k;
      sum += src[at + Math.min(i + r + 1, count - 1) * step] - src[at + Math.max(i - r, 0) * step];
    }
  }
}
function blur({ W, H, lin }, sigma) {
  const r = Math.max(1, Math.round((Math.sqrt(4 * sigma * sigma + 1) - 1) / 2));
  let a = lin, b = new Float32Array(lin.length), c = new Float32Array(lin.length);
  for (let n = 0; n < 3; n++) { boxPass(a, b, W, H, r, 3, H, W, W * 3); boxPass(b, c, W, H, r, W * 3, W, H, 3); a = c; if (n < 2) { c = b; b = new Float32Array(lin.length); } }
  return a;
}

/** Half size again, for the wide blurs, which need no detail. */
function quarter({ W, H, lin }) {
  const w = W >> 1, h = H >> 1, out = new Float32Array(w * h * 3), row = W * 3;
  for (let y = 0, o = 0; y < h; y++) for (let x = 0; x < w; x++) { let i = y * 2 * row + x * 6; for (let c = 0; c < 3; c++, i++) out[o++] = (lin[i] + lin[i + 3] + lin[i + row] + lin[i + row + 3]) / 4; }
  return { W: w, H: h, lin: out };
}

/** A picture as seen in one glance (eyes on the middle) or looked at directly, for each kind of sight. */
export function look(img, { glance = true } = {}) {
  const small = half(img), { W, H } = small;
  let mix;
  if (!glance) mix = blur(small, 0.75);
  else {
    const tiny = quarter(small), levels = LEVELS.map((s, i) => (i < 2 ? { k: 1, a: blur(small, s / 2) } : { k: 2, a: blur(tiny, s / 4) }));
    mix = new Float32Array(W * H * 3);
    const add = (l, x, y, i, f) => {
      if (l.k === 1) { mix[i] += l.a[i] * f; mix[i + 1] += l.a[i + 1] * f; mix[i + 2] += l.a[i + 2] * f; return; }
      const w = tiny.W, gx = Math.min(w - 1, Math.max(0, x / 2 - 0.25)), gy = Math.min(tiny.H - 1, Math.max(0, y / 2 - 0.25)), x0 = gx | 0, y0 = gy | 0, fx = gx - x0, fy = gy - y0;
      const p = (y0 * w + x0) * 3, dx = x0 + 1 < w ? 3 : 0, dy = y0 + 1 < tiny.H ? w * 3 : 0;
      for (let c = 0; c < 3; c++) mix[i + c] += f * ((l.a[p + c] * (1 - fx) + l.a[p + dx + c] * fx) * (1 - fy) + (l.a[p + dy + c] * (1 - fx) + l.a[p + dy + dx + c] * fx) * fy);
    };
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      const s = 1.5 + 0.02 * 2 * Math.hypot(x - W / 2, y - H / 2);
      let k = 0; while (k < LEVELS.length - 2 && s > LEVELS[k + 1]) k++;
      const f = Math.min(1, (s - LEVELS[k]) / (LEVELS[k + 1] - LEVELS[k])), i = (y * W + x) * 3;
      add(levels[k], x, y, i, 1 - f); add(levels[k + 1], x, y, i, f);
    }
  }
  return { W, H, mix };
}

/**
 * The strongest difference between what was seen before and what is seen now: how strong in each kind of sight, and where (in full-size pixels).
 * Both are lists of looks at different moments. What differs from every earlier look counts, at its strongest moment; so an interface's own beat does not.
 */
export function change(before, after, near = null) {
  const { W, H } = before[0], best = new Float64Array(EYES.length), least = new Float64Array(EYES.length), p = new Float32Array(6);
  let at = 0;
  const x0 = near ? Math.max(0, (near.x - near.r) >> 1) : 0, x1 = near ? Math.min(W, (near.x + near.r) >> 1) : W;
  const y0 = near ? Math.max(0, (near.y - near.r) >> 1) : 0, y1 = near ? Math.min(H, (near.y + near.r) >> 1) : H;
  for (const { mix: B } of after) for (let y = y0; y < y1; y++) for (let x = x0; x < x1; x++) {
    const i = (y * W + x) * 3, br = B[i], bg = B[i + 1], bb = B[i + 2];
    if (before.some(({ mix: A }) => Math.abs(A[i] - br) + Math.abs(A[i + 1] - bg) + Math.abs(A[i + 2] - bb) < 1e-4)) continue;
    least.fill(Infinity);
    for (const { mix: A } of before) for (let e = 0; e < EYES.length; e++) {
      const m = EYES[e][1], ar = A[i], ag = A[i + 1], ab = A[i + 2];
      toLab(m[0] * ar + m[1] * ag + m[2] * ab, m[3] * ar + m[4] * ag + m[5] * ab, m[6] * ar + m[7] * ag + m[8] * ab, p, 0);
      toLab(m[0] * br + m[1] * bg + m[2] * bb, m[3] * br + m[4] * bg + m[5] * bb, m[6] * br + m[7] * bg + m[8] * bb, p, 3);
      const d = (p[0] - p[3]) ** 2 + (p[1] - p[4]) ** 2 + (p[2] - p[5]) ** 2;
      if (d < least[e]) least[e] = d;
    }
    for (let e = 0; e < EYES.length; e++) if (least[e] > best[e]) { best[e] = least[e]; if (e === 0) at = y * W + x; }
  }
  return { power: Array.from(best, Math.sqrt), where: { x: (at % W) * 2 + 1, y: Math.floor(at / W) * 2 + 1 } };
}

/** Per pixel difference of two full-size pictures, in Lab. */
export function plainDiff(a, b) {
  const n = a.w * a.h, out = new Float32Array(n), p = new Float32Array(6);
  for (let i = 0; i < n; i++) {
    const j = i * 3;
    if (a.px[j] === b.px[j] && a.px[j + 1] === b.px[j + 1] && a.px[j + 2] === b.px[j + 2]) continue;
    toLab(LIN[a.px[j]], LIN[a.px[j + 1]], LIN[a.px[j + 2]], p, 0); toLab(LIN[b.px[j]], LIN[b.px[j + 1]], LIN[b.px[j + 2]], p, 3);
    out[i] = Math.hypot(p[0] - p[3], p[1] - p[4], p[2] - p[5]);
  }
  return out;
}
/** Share of the view that differs between a picture and all of some others: most weight in the middle, least in the corners. */
export function covered(img, others, mask = null) {
  const { w, h } = img, d = others.map((o) => plainDiff(img, o));
  let all = 0, sum = 0;
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const i = y * w + x; if (mask?.[i]) continue;
    const e = Math.hypot((x - w / 2) / (w / 2), (y - h / 2) / (h / 2)) / Math.SQRT2, k = 2.5 - 2 * e;
    let v = d[0][i]; for (let j = 1; j < d.length; j++) v = Math.min(v, d[j][i]);
    all += k; if (v > 2) sum += k * Math.min(1, v / 20);
  }
  return sum / all;
}
const light = (px, i) => 0.2126 * LIN[px[i]] + 0.7152 * LIN[px[i + 1]] + 0.0722 * LIN[px[i + 2]];

/** Contrast of one line of text: `on` is the picture, `off` the same with the letters made clear. */
export function contrast(on, off, r) {
  const x0 = Math.max(0, Math.floor(r.x)), x1 = Math.min(on.w, Math.ceil(r.x + r.w)), y0 = Math.max(0, Math.floor(r.y)), y1 = Math.min(on.h, Math.ceil(r.y + r.h));
  const list = [];
  for (let y = y0; y < y1; y++) for (let x = x0; x < x1; x++) {
    const i = (y * on.w + x) * 3, d = Math.abs(on.px[i] - off.px[i]) + Math.abs(on.px[i + 1] - off.px[i + 1]) + Math.abs(on.px[i + 2] - off.px[i + 2]);
    if (d > 6) list.push([d, light(on.px, i), light(off.px, i)]);
  }
  if (list.length < 0.02 * (x1 - x0) * (y1 - y0) || list.length < 12) return 1;
  list.sort((p, q) => q[0] - p[0]);
  // The full strokes, not the soft edges. Then the weakest tenth of them: a line is as readable as its worst part.
  const core = list.slice(0, Math.max(8, Math.floor(list.length * 0.45))).map(([, a, b]) => (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05)).sort((p, q) => p - q);
  return core[Math.floor(core.length * 0.1)];
}
