// The sky: vectors, seeded chance, islands, clouds, air and sight. y is up; units are metres, seconds and radians.
export const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
export const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
export const add = (a, b, k = 1) => [a[0] + b[0] * k, a[1] + b[1] * k, a[2] + b[2] * k];
export const mul = (a, k) => [a[0] * k, a[1] * k, a[2] * k];
export const len = a => Math.hypot(a[0], a[1], a[2]);
export const unit = a => { const l = Math.hypot(a[0], a[1], a[2]); return l > 1e-9 ? [a[0] / l, a[1] / l, a[2] / l] : [0, 0, 1]; };
export const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
export const clamp = (x, a, b) => x < a ? a : x > b ? b : x;
export const angle = (a, b) => Math.acos(clamp(dot(a, b), -1, 1)); // of two unit vectors
export function chance(seed) {
  let s = (seed ^ 0x9e3779b9) >>> 0;
  const r = () => { s = (s + 0x6d2b79f5) >>> 0; let t = s; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
  r(); r();
  r.range = (a, b) => a + (b - a) * r();
  r.normal = () => Math.sqrt(-2 * Math.log(1 - r())) * Math.cos(6.283185307 * r());
  r.pick = a => a[Math.floor(r() * a.length)];
  return r;
}

export const RULES = {
  radius: 900, ceiling: 800, sight: 700, blind: 130, dazzle: 9, whistle: 250,
  boltSpeed: 150, boltLife: 1.9, reload: 0.45, swivel: 8, spread: 1, hitRadius: 2.5, helpedRadius: 4,
  stall: 14, unstall: 20, thrust: 4, drag: 0.0035, gravity: 9.8, step: 0.05, think: 0.1, flight: 240,
};

export const WEATHER = {
  fair: { islands: [5, 7], clouds: [6, 9], wind: [1, 3], sun: [30, 60] },
  cloudy: { islands: [4, 6], clouds: [14, 18], wind: [1, 4], sun: [25, 50] },
  crowded: { islands: [10, 13], clouds: [5, 8], wind: [1, 4], sun: [25, 60] },
  windy: { islands: [5, 8], clouds: [6, 10], wind: [6, 8], sun: [15, 45] },
  bare: { islands: [2, 3], clouds: [2, 4], wind: [1, 4], sun: [12, 35] },
};

// Islands are ellipsoids. Warm air is a column from sea to ceiling. Sinking air lies downwind of each island.
export function makeSky(seed, weather = 'fair') {
  const r = chance(seed * 7919 + 13), w = WEATHER[weather], n = k => Math.round(r.range(...w[k]));
  const islands = [], clouds = [], warm = [];
  for (let i = n('islands'), guard = 0; islands.length < i && guard < 400; guard++) {
    const a = r.range(0, 6.2832), d = 780 * Math.sqrt(r()), rx = r.range(35, 95), rz = rx * r.range(0.7, 1.3), ry = r.range(25, 70);
    const c = { x: Math.cos(a) * d, y: r.range(120, 560), z: Math.sin(a) * d, rx, ry, rz };
    if (d < 170) continue;
    if (islands.every(o => Math.hypot(o.x - c.x, o.z - c.z) > Math.max(o.rx, o.rz) + Math.max(rx, rz) + 60 || Math.abs(o.y - c.y) > o.ry + ry + 90)) islands.push(c);
  }
  for (let i = n('clouds'); clouds.length < i;) {
    const a = r.range(0, 6.2832), d = 800 * Math.sqrt(r());
    clouds.push({ x: Math.cos(a) * d, y: r.range(120, 620), z: Math.sin(a) * d, r: r.range(45, 100) });
  }
  for (let i = 0; i < 5; i++) { const a = r.range(0, 6.2832), d = 700 * Math.sqrt(r()); warm.push({ x: Math.cos(a) * d, z: Math.sin(a) * d, r: r.range(55, 90), lift: r.range(6, 9) }); }
  const wa = r.range(0, 6.2832), ws = r.range(...w.wind), sa = r.range(0, 6.2832), se = r.range(...w.sun) * Math.PI / 180;
  return { seed, weather, radius: RULES.radius, ceiling: RULES.ceiling, islands, clouds, warm, wind: [Math.cos(wa) * ws, 0, Math.sin(wa) * ws], sun: [Math.cos(sa) * Math.cos(se), Math.sin(se), Math.sin(sa) * Math.cos(se)] };
}

export function airAt(sky, p) {
  let up = 0;
  for (const c of sky.warm) { const q = ((p[0] - c.x) ** 2 + (p[2] - c.z) ** 2) / (c.r * c.r); if (q < 1) up += c.lift * (1 - q * q); }
  const [wx, , wz] = sky.wind, ws = Math.hypot(wx, wz);
  for (const o of sky.islands) {
    const dx = p[0] - o.x, dz = p[2] - o.z, along = (dx * wx + dz * wz) / ws, size = Math.max(o.rx, o.rz);
    if (along < 0 || along > size * 3.5 || Math.abs(p[1] - o.y) > o.ry + 25) continue;
    if (Math.abs(dx * wz - dz * wx) / ws < size) up -= ws * 0.9 * (1 - along / (size * 3.5));
  }
  return [wx, up, wz];
}

// Below 1 is inside the rock.
export const rockAt = (o, p) => Math.hypot((p[0] - o.x) / o.rx, (p[1] - o.y) / o.ry, (p[2] - o.z) / o.rz);
function rockBetween(o, a, b) {
  const ax = (a[0] - o.x) / o.rx, ay = (a[1] - o.y) / o.ry, az = (a[2] - o.z) / o.rz;
  const dx = (b[0] - a[0]) / o.rx, dy = (b[1] - a[1]) / o.ry, dz = (b[2] - a[2]) / o.rz;
  const t = clamp(-(ax * dx + ay * dy + az * dz) / (dx * dx + dy * dy + dz * dz + 1e-9), 0, 1);
  return (ax + dx * t) ** 2 + (ay + dy * t) ** 2 + (az + dz * t) ** 2 < 1;
}
function cloudBetween(c, a, d, l) { // metres of this cloud on the line from a along d
  const ox = a[0] - c.x, oy = a[1] - c.y, oz = a[2] - c.z, b = ox * d[0] + oy * d[1] + oz * d[2];
  const h = b * b - (ox * ox + oy * oy + oz * oz - c.r * c.r);
  if (h <= 0) return 0;
  const s = Math.sqrt(h);
  return Math.max(0, Math.min(l, -b + s) - Math.max(0, -b - s));
}
// Why a cannot see b, whichever way a faces: '' when nothing is in the way.
export function hiddenBy(sky, a, b) {
  const v = sub(b, a), l = len(v), d = mul(v, 1 / (l + 1e-9));
  if (l > RULES.sight) return 'distance';
  if (l > 60 && dot(d, sky.sun) > Math.cos(RULES.dazzle * Math.PI / 180)) return 'sun';
  for (const o of sky.islands) if (rockBetween(o, a, b)) return 'rock';
  if (l > 35) { let m = 0; for (const c of sky.clouds) if ((m += cloudBetween(c, a, d, l)) > 20) return 'cloud'; }
  return '';
}
const BLIND = Math.cos(RULES.blind * Math.PI / 180);
export const facing = (a, dir, b) => dot(unit(sub(b, a)), dir) > BLIND;
