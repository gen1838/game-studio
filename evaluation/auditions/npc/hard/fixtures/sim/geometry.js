'use strict';
// Shared geometry: rng, map helpers, sight lines, path finding.
function rng(seed) {
  let a = (seed >>> 0) || 1;
  const f = () => { a = (a + 0x6D2B79F5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
  f.gauss = () => Math.sqrt(-2 * Math.log(1 - f())) * Math.cos(6.283185307 * f());
  return f;
}
const dist = (a, b) => Math.hypot(a.x - b.x, a.y - b.y);

class Grid {
  // rows: '#' wall, '.' floor, '"' reeds (walkable, hides), 'G' gate tile (walkable when open)
  constructor(rows) {
    this.rows = rows; this.h = rows.length; this.w = rows[0].length;
    this.gates = [];
    this.wall = new Uint8Array(this.w * this.h); this.reed = new Uint8Array(this.w * this.h);
    this.gateAt = new Int8Array(this.w * this.h).fill(-1);
    rows.forEach((r, y) => { for (let x = 0; x < this.w; x++) {
      const c = r[x], i = y * this.w + x;
      if (c === '#') this.wall[i] = 1;
      if (c === '"') this.reed[i] = 1;
      if (c === 'G') { this.gateAt[i] = this.gates.length; this.gates.push({ id: this.gates.length, x: x + .5, y: y + .5, open: true, until: 0 }); }
    } });
  }
  solid(tx, ty) { // for bodies: walls and closed gates
    if (tx < 0 || ty < 0 || tx >= this.w || ty >= this.h) return true;
    const i = ty * this.w + tx; return this.wall[i] === 1 || (this.gateAt[i] >= 0 && !this.gates[this.gateAt[i]].open);
  }
  fits(x, y, r) {
    return !(this.solid(Math.floor(x - r), Math.floor(y - r)) || this.solid(Math.floor(x + r), Math.floor(y - r)) ||
      this.solid(Math.floor(x - r), Math.floor(y + r)) || this.solid(Math.floor(x + r), Math.floor(y + r)));
  }
  // Sight line. Closed gates are bars: they stop bodies and blows, not eyes.
  // Reeds hide whatever stands in them from anyone more than 2 tiles away, and block sight through them.
  sight(a, b, reeds = true) {
    const d = dist(a, b), n = Math.ceil(d * 4);
    for (let k = 0; k <= n; k++) {
      const t = n ? k / n : 0, x = Math.floor(a.x + (b.x - a.x) * t), y = Math.floor(a.y + (b.y - a.y) * t);
      if (x < 0 || y < 0 || x >= this.w || y >= this.h) return false;
      const i = y * this.w + x;
      if (this.wall[i]) return false;
      if (reeds && d > 2 && this.reed[i] && t * d > .8) return false;
    }
    return true;
  }
  clear(a, b, r) { // can a body of radius r walk (or a stone fly) straight from a to b?
    const d = dist(a, b), n = Math.ceil(d * 5);
    for (let k = 0; k <= n; k++) { const t = n ? k / n : 0; if (!this.fits(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, r)) return false; }
    return true;
  }
  // 8-way A*. blocked(i) says which tiles may not be used; extra(i) adds cost.
  path(from, to, blocked, extra) {
    const w = this.w, h = this.h, sx = Math.floor(from.x), sy = Math.floor(from.y), gx = Math.floor(to.x), gy = Math.floor(to.y);
    if (gx < 0 || gy < 0 || gx >= w || gy >= h || sx < 0 || sy < 0 || sx >= w || sy >= h) return null;
    const S = sy * w + sx, T = gy * w + gx; if (this.wall[T] || blocked(T)) return null;
    const g = new Float32Array(w * h).fill(1e9), prev = new Int32Array(w * h).fill(-1), done = new Uint8Array(w * h);
    const heap = [], push = (f, i) => { let c = heap.length; heap.push([f, i]); while (c) { const p = (c - 1) >> 1; if (heap[p][0] <= heap[c][0]) break; [heap[p], heap[c]] = [heap[c], heap[p]]; c = p; } };
    const pop = () => { const top = heap[0], l = heap.pop(); if (heap.length) { heap[0] = l; let c = 0; for (;;) { let m = 2 * c + 1; if (m >= heap.length) break; if (m + 1 < heap.length && heap[m + 1][0] < heap[m][0]) m++; if (heap[c][0] <= heap[m][0]) break; [heap[m], heap[c]] = [heap[c], heap[m]]; c = m; } } return top; };
    const H = i => Math.hypot(i % w - gx, Math.floor(i / w) - gy);
    g[S] = 0; push(H(S), S);
    const free = i => !this.wall[i] && !blocked(i);
    while (heap.length) {
      const [, i] = pop(); if (done[i]) continue; done[i] = 1; if (i === T) break;
      const x = i % w, y = (i - x) / w;
      for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) {
        if (!dx && !dy) continue; const nx = x + dx, ny = y + dy; if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
        const j = ny * w + nx; if (done[j] || !free(j)) continue;
        if (dx && dy && (!free(y * w + nx) || !free(ny * w + x))) continue;
        const c = g[i] + (dx && dy ? 1.4142 : 1) + (extra ? extra(j) : 0);
        if (c < g[j]) { g[j] = c; prev[j] = i; push(c + H(j), j); }
      }
    }
    if (!done[T]) return null;
    const out = []; for (let i = T; i !== -1; i = prev[i]) out.push({ x: i % w + .5, y: Math.floor(i / w) + .5 });
    out.reverse(); out.cost = g[T]; return out;
  }
}
module.exports = { rng, dist, Grid };
