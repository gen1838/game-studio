// The collision shapes of a layout, as the game uses them.
// distance(layout, x, y, z): metres to the nearest solid, negative inside one.

export function solidDistance(s, x, y, z) {
  const px = x - s.at[0], py = y - s.at[1], pz = z - s.at[2];
  if (s.shape === 'box') {
    const c = Math.cos(s.turn || 0), n = Math.sin(s.turn || 0);
    // Same turn as a three.js object with rotation.y = turn.
    const lx = px * c - pz * n, lz = px * n + pz * c;
    const qx = Math.abs(lx) - s.size[0] / 2, qy = Math.abs(py) - s.size[1] / 2, qz = Math.abs(lz) - s.size[2] / 2;
    const ox = Math.max(qx, 0), oy = Math.max(qy, 0), oz = Math.max(qz, 0);
    return Math.sqrt(ox * ox + oy * oy + oz * oz) + Math.min(Math.max(qx, qy, qz), 0);
  }
  // drum: an upright cylinder whose top and bottom radius may differ
  const h = s.height / 2, r1 = s.bottom, r2 = s.top;
  const qx = Math.hypot(px, pz), qy = py;
  const cax = Math.max(0, qx - (qy < 0 ? r1 : r2)), cay = Math.abs(qy) - h;
  const k2x = r2 - r1, k2y = 2 * h;
  let t = ((r2 - qx) * k2x + (h - qy) * k2y) / (k2x * k2x + k2y * k2y);
  t = Math.min(1, Math.max(0, t));
  const cbx = qx - r2 + k2x * t, cby = qy - h + k2y * t;
  const sign = cbx < 0 && cay < 0 ? -1 : 1;
  return sign * Math.sqrt(Math.min(cax * cax + cay * cay, cbx * cbx + cby * cby));
}

export function lineDistance(l, x, y, z) {
  const [ax, ay, az] = l.from, bx = l.to[0] - ax, by = l.to[1] - ay, bz = l.to[2] - az;
  const px = x - ax, py = y - ay, pz = z - az;
  const t = Math.min(1, Math.max(0, (px * bx + py * by + pz * bz) / (bx * bx + by * by + bz * bz)));
  return Math.hypot(px - bx * t, py - by * t, pz - bz * t) - 0.15;
}

export function distance(layout, x, y, z) {
  let d = Infinity;
  for (const s of layout.solids) d = Math.min(d, solidDistance(s, x, y, z));
  for (const l of layout.lines) d = Math.min(d, lineDistance(l, x, y, z));
  return d;
}
