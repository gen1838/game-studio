export const clamp = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v)), lerp = (a, b, k) => a + (b - a) * k;
export const smooth = (k) => { k = clamp(k); return k * k * (3 - 2 * k); };
export const mix = (a, b, k) => [0, 1, 2].map((i) => a[i] + (b[i] - a[i]) * k);
export const css = (c, a = 1) => `rgba(${Math.round(c[0])},${Math.round(c[1])},${Math.round(c[2])},${a})`;
export function rng(seed) { let s = (seed * 2654435761) >>> 0; const f = () => { s = (s + 0x6d2b79f5) >>> 0; let t = Math.imul(s ^ (s >>> 15), 1 | s); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; f.in = (a, b) => a + (b - a) * f(); f.pick = (a) => a[Math.floor(f() * a.length)]; return f; }
const hash = (n) => { const s = Math.sin(n * 127.1 + 11.7) * 43758.5453; return s - Math.floor(s); };
export const noise = (x) => { const i = Math.floor(x), f = smooth(x - i); return lerp(hash(i), hash(i + 1), f) * 2 - 1; };
export const fbm = (x) => noise(x) * 0.6 + noise(x * 2.1 + 9) * 0.27 + noise(x * 4.3 + 31) * 0.13;
export const shade = (c, k) => k < 0 ? mix(c, [14, 14, 24], -k) : mix(c, [255, 236, 200], k);

// Colours of the day. Every number is a key on a 24 hour ring.
const KEYS = [
  [0, { M: [66, 82, 128], stars: 1, top: [7, 10, 27], low: [62, 86, 128], mist: [92, 116, 152], tint: [13, 21, 48], ta: 0.6, sun: [90, 120, 180], sa: 0.05, lamp: 1, cloud: [40, 52, 82] }],
  [4.4, { M: [70, 86, 132], stars: 1, top: [9, 12, 31], low: [66, 88, 130], mist: [94, 116, 152], tint: [14, 22, 50], ta: 0.59, sun: [90, 120, 180], sa: 0.05, lamp: 1, cloud: [44, 56, 88] }],
  [6.2, { M: [196, 168, 186], stars: 0.35, top: [84, 104, 152], low: [238, 186, 172], mist: [196, 176, 188], tint: [52, 50, 92], ta: 0.34, sun: [255, 170, 150], sa: 0.13, lamp: 0.7, cloud: [236, 168, 168] }],
  [8.2, { M: [240, 236, 232], stars: 0, top: [112, 154, 192], low: [232, 222, 204], mist: [214, 218, 216], tint: [80, 100, 130], ta: 0.12, sun: [255, 226, 180], sa: 0.12, lamp: 0.15, cloud: [246, 238, 226] }],
  [12.5, { M: [255, 255, 255], stars: 0, top: [98, 146, 188], low: [212, 224, 226], mist: [214, 224, 224], tint: [90, 116, 140], ta: 0.07, sun: [255, 246, 224], sa: 0.08, lamp: 0, cloud: [244, 246, 244] }],
  [15.4, { M: [255, 246, 228], stars: 0, top: [104, 144, 178], low: [234, 218, 184], mist: [226, 218, 196], tint: [96, 104, 120], ta: 0.07, sun: [255, 224, 168], sa: 0.12, lamp: 0, cloud: [250, 236, 210] }],
  [17, { M: [255, 222, 184], stars: 0, top: [92, 118, 152], low: [248, 206, 146], mist: [238, 208, 164], tint: [84, 66, 88], ta: 0.12, sun: [255, 186, 104], sa: 0.2, lamp: 0.25, cloud: [250, 204, 158] }],
  [18.4, { M: [226, 160, 148], stars: 0.2, top: [58, 64, 110], low: [240, 146, 104], mist: [196, 142, 136], tint: [50, 38, 74], ta: 0.34, sun: [255, 130, 80], sa: 0.17, lamp: 0.75, cloud: [226, 124, 112] }],
  [19.8, { M: [126, 112, 156], stars: 0.85, top: [26, 34, 70], low: [118, 98, 132], mist: [112, 104, 142], tint: [24, 26, 60], ta: 0.52, sun: [160, 110, 150], sa: 0.07, lamp: 1, cloud: [84, 70, 106] }],
  [21.6, { M: [68, 84, 130], stars: 1, top: [8, 11, 29], low: [62, 84, 126], mist: [92, 114, 152], tint: [14, 22, 50], ta: 0.6, sun: [90, 120, 180], sa: 0.05, lamp: 1, cloud: [44, 56, 88] }]];
export function dayColours(hour) {
  const h = ((hour % 24) + 24) % 24; let i = KEYS.length - 1; while (KEYS[i][0] > h) i--;
  const [a, A] = KEYS[i], [b0, B] = KEYS[(i + 1) % KEYS.length], b = i === KEYS.length - 1 ? 24 : b0, k = (h - a) / (b - a), o = {};
  for (const q in A) o[q] = Array.isArray(A[q]) ? mix(A[q], B[q], k) : lerp(A[q], B[q], k);
  const t = (h - 6) / 12.5; o.sunX = lerp(-0.12, 1.02, t); o.sunY = 0.56 - 0.5 * Math.sin(Math.PI * clamp(t, -0.2, 1.2)); o.sunUp = smooth((t + 0.09) / 0.09) * smooth((1.08 - t) / 0.09);
  const n = (((h - 18.8) + 24) % 24) / 10.6; o.moonX = lerp(0.02, 0.98, n); o.moonY = 0.5 - 0.38 * Math.sin(Math.PI * clamp(n)); o.moonUp = smooth(n / 0.14) * smooth((1 - n) / 0.14);
  o.shaft = smooth((h - 6.4) / 1.6) * smooth((18.7 - h) / 1.4); o.lean = lerp(0.75, -0.95, clamp(t)); // where light falls through a window: from the left in the morning, from the right in the evening
  return o;
}
