'use strict';
const { rng, Grid } = require('./geometry');
// Builds a marsh. style: 'sheds' (rooms, narrow doors), 'flats' (open ground, posts and reeds), 'banks' (long narrow lanes).
const STYLE = {
  sheds: { cols: 4, rows: 3, wide: [1, 2], loops: .55, posts: 1, reeds: 1, gates: 3 },
  flats: { cols: 3, rows: 2, wide: [2, 4], loops: 1, posts: 4, reeds: 3, gates: 2 },
  banks: { cols: 6, rows: 3, wide: [1, 1], loops: .7, posts: 0, reeds: 1, gates: 4 },
};
function makeMap(seed, style, opt = {}) {
  const S = { ...STYLE[style], ...opt }, r = rng(seed * 7919 + 13), W = opt.w || 42, H = opt.h || 26;
  const g = Array.from({ length: H }, (_, y) => Array.from({ length: W }, (_, x) => (!x || !y || x === W - 1 || y === H - 1) ? '#' : '.'));
  const xs = Array.from({ length: S.cols + 1 }, (_, i) => Math.round(i * (W - 1) / S.cols)), ys = Array.from({ length: S.rows + 1 }, (_, i) => Math.round(i * (H - 1) / S.rows));
  for (const x of xs) for (let y = 0; y < H; y++) g[y][x] = '#';
  for (const y of ys) for (let x = 0; x < W; x++) g[y][x] = '#';
  const N = S.cols * S.rows, edges = [];
  for (let c = 0; c < S.cols; c++) for (let q = 0; q < S.rows; q++) { if (c + 1 < S.cols) edges.push([q * S.cols + c, q * S.cols + c + 1]); if (q + 1 < S.rows) edges.push([q * S.cols + c, (q + 1) * S.cols + c]); }
  for (let i = edges.length - 1; i > 0; i--) { const j = Math.floor(r() * (i + 1)); [edges[i], edges[j]] = [edges[j], edges[i]]; }
  const up = Array.from({ length: N }, (_, i) => i), find = i => up[i] === i ? i : (up[i] = find(up[i]));
  let gates = S.gates; const adj = Array.from({ length: N }, () => []);
  for (const [a, b] of edges) {
    const tree = find(a) !== find(b); if (!tree && r() > S.loops) continue; up[find(a)] = find(b); adj[a].push(b); adj[b].push(a);
    const gate = !tree && gates > 0; if (gate) gates--;
    const n = gate ? 1 : S.wide[0] + Math.floor(r() * (S.wide[1] - S.wide[0] + 1)), ca = a % S.cols, ra = Math.floor(a / S.cols);
    if (b === a + 1) { const x = xs[ca + 1], lo = ys[ra] + 1, hi = ys[ra + 1] - n; const y = lo + Math.floor(r() * (hi - lo + 1)); for (let k = 0; k < n; k++) g[y + k][x] = gate ? 'G' : '.'; }
    else { const y = ys[ra + 1], lo = xs[ca] + 1, hi = xs[ca + 1] - n; const x = lo + Math.floor(r() * (hi - lo + 1)); for (let k = 0; k < n; k++) g[y][x + k] = gate ? 'G' : '.'; }
  }
  const room = i => ({ x0: xs[i % S.cols] + 1, x1: xs[i % S.cols + 1] - 1, y0: ys[Math.floor(i / S.cols)] + 1, y1: ys[Math.floor(i / S.cols) + 1] - 1 });
  for (let i = 0; i < N; i++) {
    const R = room(i), rw = R.x1 - R.x0, rh = R.y1 - R.y0;
    for (let k = 0; k < S.posts && rw > 4 && rh > 4; k++) { const x = R.x0 + 2 + Math.floor(r() * (rw - 4)), y = R.y0 + 2 + Math.floor(r() * (rh - 4)); g[y][x] = '#'; if (r() < .5) g[y][x + 1] = '#'; }
    for (let k = 0; k < S.reeds && rw > 4; k++) if (r() < .6) { const x = R.x0 + Math.floor(r() * (rw - 2)), y = R.y0 + Math.floor(r() * (rh - 1)); for (let a = 0; a < 3; a++) for (let b = 0; b < 2; b++) if (g[y + b][x + a] === '.') g[y + b][x + a] = '"'; }
  }
  const grid = new Grid(g.map(q => q.join('')));
  const spot = i => { const R = room(i); for (let k = 0; k < 60; k++) { const x = R.x0 + Math.floor(r() * (R.x1 - R.x0 + 1)) + .5, y = R.y0 + Math.floor(r() * (R.y1 - R.y0 + 1)) + .5; if (g[Math.floor(y)][Math.floor(x)] === '.' && grid.fits(x, y, .45)) return { x, y }; } return { x: R.x0 + .5, y: R.y0 + .5 }; };
  const hop = Array(N).fill(-1), start = Math.floor(r() * S.rows) * S.cols, q = [start]; hop[start] = 0;
  while (q.length) { const a = q.shift(); for (const b of adj[a]) if (hop[b] < 0) { hop[b] = hop[a] + 1; q.push(b); } }
  const far = Array.from({ length: N }, (_, i) => i).filter(i => i !== start).sort((a, b) => (hop[b] - hop[a]) || (a - b));
  const boat = spot(start), nShell = opt.shells || 6, shells = [], pool = far.slice();
  for (let k = 0; k < nShell; k++) { if (!pool.length) pool.push(...far); shells.push(spot(pool.splice(Math.floor(r() * pool.length), 1)[0])); }
  const TEMPERS = [['hothead', 'fox', 'sentry'], ['fox', 'hothead', 'sentry'], ['sentry', 'fox', 'hothead'], ['hothead', 'sentry', 'fox']][seed % 4];
  const kinds = opt.squad || ['reeve', 'reeve', 'slinger', 'reeve', 'slinger'], npcs = [];
  kinds.forEach((kind, id) => {
    const cand = far.filter(i => hop[i] >= 2 || N < 7), a = (cand.length ? cand : far)[Math.floor(r() * (cand.length || far.length))]; const beat = [spot(a)]; let c = a;
    for (let k = 0; k < 3; k++) { const o = adj[c].filter(z => z !== start); if (o.length) c = o[Math.floor(r() * o.length)]; beat.push(spot(c)); }
    let s = spot(a); for (let k = 0; k < 20 && npcs.some(n => Math.hypot(n.x - s.x, n.y - s.y) < 1.5); k++) s = spot(a);
    npcs.push({ id, kind, temper: (opt.tempers || TEMPERS)[id % (opt.tempers || TEMPERS).length], x: s.x, y: s.y, beat });
  });
  return { name: `${style}-${seed}`, rows: grid.rows, boat, shells, npcs };
}
module.exports = { makeMap };
