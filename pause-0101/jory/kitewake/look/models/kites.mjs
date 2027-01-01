// node kitewake/look/models/kites.mjs [tam] writes <person>.glb: kites built the way of the approved picture
// project/kitewake/new-designs/kite-tam-1-gemini.png. One design below for each person, everything else is shared.
// Kite space: metres, forward -Z, up +Y, the pilot's right +X. Rules for the file: kite_model.gd. By art.
import { writeFileSync } from 'node:fs';
import { deflateSync, crc32 } from 'node:zlib';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const DESIGNS = {
  tam: {
    cloth: '#fff4dc', tip: '#e6824a', patch: '#dcc5a3', gusset: '#dbc09c', fold: '#ecd9b6', seam: '#7d6248',
    wood: '#a87856', batten: '#a5785a', rope: '#bda183', brass: '#dcae5c', lip: '#b98a42', iron: '#77797a', stock: '#8a5f44', streamer: '#f8ebd0',
    // Places are read off the approved picture through its own camera (the two mirrored halves give the depth).
    size: [1, 1], // width and depth, times everything below
    // Leading edge: middle, raised knuckle, pointed tip, and what bends the timber between them.
    nose: [0, 0.93, -0.45], sag: [0.6, 1.035, -0.34], knuckle: [1.2, 1.11, -0.62], bow: [2.4, 1.13, -0.41], end: [3.36, 0.82, 0.2],
    // Where the battens end at the back edge, from the tip inwards, and the middle of that edge.
    battens: [[2.67, 0.77, 0.21], [1.96, 0.745, 0.28], [1.2, 0.7, 0.325], [0.67, 0.78, 0.57]], tail: [0, 0.8, 0.82], scallop: 0.1,
    // Patches: [side, x, z, half width, half depth, turn]. Seams: [side, x, z, x, z, ...].
    patches: [[-1, 2.24, 0.06, 0.12, 0.08, -0.25], [1, 1.12, 0.06, 0.23, 0.12, -0.33]],
    seams: [[-1, 2.32, -0.37, 1.99, -0.29, 1.61, -0.18], [-1, 1.18, -0.14, 0.84, 0.02, 0.47, 0.24, 0.02, 0.5], [-1, 0.39, -0.4, 0.35, 0.12, 0.29, 0.62],
      [1, 0.39, -0.37, 0.41, 0.1, 0.52, 0.45, 0.6, 0.6], [1, 1.08, -0.33, 0.69, 0.1, 0.23, 0.48, 0.05, 0.6], [1, 2.3, -0.31, 2.08, -0.24, 1.75, -0.13, 1.26, -0.1]],
    // The hands are 1 m apart on this bar.
    bar: { y: -0.47, z: -0.2, half: 0.78, sail: 1.0, bow: -0.28 },
  },
};

const add = (a, b, k = 1) => a.map((v, i) => v + b[i] * k);
const sub = (a, b) => add(a, b, -1);
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const len = (a) => Math.hypot(...a);
const unit = (a) => { const l = len(a) || 1; return a.map((v) => v / l); };
const mix = (a, b, t) => a.map((v, i) => v + (b[i] - v) * t);
const curve = (a, b, c) => (t) => mix(mix(a, b, t), mix(b, c, t), t);
const row = (n, f) => Array.from({ length: n + 1 }, (_, i) => f(i / n));

function build(plan) {
  const [wide, deep] = plan.size, sized = ([x, y, z]) => [x * wide, y, z * deep];
  const d = { ...plan, battens: plan.battens.map(sized), seams: plan.seams.map(([s, ...at]) => [s, ...at.map((v, i) => v * (i % 2 ? deep : wide))]),
    patches: plan.patches.map(([s, x, z, ...rest]) => [s, x * wide, z * deep, ...rest]) };
  for (const name of ['nose', 'sag', 'knuckle', 'bow', 'end', 'tail']) d[name] = sized(plan[name]);
  const face = ([x, y, z]) => [-x, y, -z]; // the file faces +Z, as Blender's export would
  const parts = [];
  const part = (name, origin = [0, 0, 0], extras = {}) => { const p = { name, origin, extras, at: [], normal: [], uv: [], tie: [], color: [], index: [] }; parts.push(p); return p; };
  const linear = (hex) => [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16) / 255).map((v) => (v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4));

  // ---- The wing's shape: rays from the knuckle to the back edge, like fingers of a hand.
  const outer = curve(d.knuckle, d.bow, d.end), inner = curve(d.knuckle, d.sag, d.nose), K = d.knuckle;
  const straight = (to) => (t) => mix(K, to, t);
  const hollow = (a, b, deep) => (t) => { const p = mix(a, b, t); return add(p, unit(sub(K, p)), deep * 4 * t * (1 - t)); };
  const [b1, b2, b3, b4] = d.battens;
  const sectors = [
    { from: outer, to: straight(b1), edge: hollow(d.end, b1, d.scallop * 1.1) },
    { from: straight(b1), to: straight(b2), edge: hollow(b1, b2, d.scallop) },
    { from: straight(b2), to: straight(b3), edge: hollow(b2, b3, d.scallop) },
    { from: straight(b3), to: straight(b4), edge: hollow(b3, b4, d.scallop) },
    { from: straight(b4), to: straight(d.tail), edge: hollow(b4, d.tail, d.scallop) },
    { from: straight(d.tail), to: inner, edge: (t) => mix(d.tail, d.nose, t) },
  ];
  const on = (s, r, t) => { const a = s.from, b = s.to; const flat = mix(a(r), b(r), t); return add(flat, sub(s.edge(t), mix(a(1), b(1), t)), r); };
  // Front and back edge above each other, for the bending in kite_bend.gdshaderinc.
  const front = [...row(40, inner).reverse(), ...row(40, outer)];
  const back = [...row(10, sectors[4].edge).reverse(), ...[3, 2, 1, 0].flatMap((i) => row(10, sectors[i].edge).reverse())];
  const zAt = (line, x) => { for (let i = 1; i < line.length; i++) if (line[i][0] >= x) { const a = line[i - 1], b = line[i], w = b[0] - a[0]; return w < 1e-6 ? b[2] : a[2] + (b[2] - a[2]) * Math.max(0, (x - a[0]) / w); } return line.at(-1)[2]; };
  const depth = (p) => { const x = Math.abs(p[0]), a = zAt(front, x), b = zAt(back, x), c = Math.min(1, Math.max(0, (p[2] - a) / Math.max(b - a, 0.05)));
    // Where the wing is short it twists less, or the tips would fold up in a turn. 0.35 stands still.
    return 0.35 + (c - 0.35) * Math.min(1, Math.max(b - a, 0) / 1.1); };

  // ---- Making solids
  const WHITE = [0.5, 0.996];
  const quads = (p, rows, colors, flip = false, uv = () => WHITE, tie = (q) => [0, depth(q)]) => {
    const start = p.at.length, n = rows[0].length, normals = rows.map((r) => r.map(() => [0, 0, 0]));
    const faces = [];
    for (let i = 0; i < rows.length - 1; i++) for (let j = 0; j < n - 1; j++) {
      const a = [i, j], b = [i + 1, j], c = [i, j + 1], e = [i + 1, j + 1];
      for (const t of [[a, b, c], [c, b, e]]) faces.push(flip ? [t[0], t[2], t[1]] : t);
    }
    const get = ([i, j]) => rows[i][j], same = new Map(), key = (q) => q.map((v) => Math.round(v * 4000)).join();
    const kept = faces.filter((f) => len(cross(sub(get(f[1]), get(f[0])), sub(get(f[2]), get(f[0])))) > 1e-9);
    for (const f of kept) { const w = cross(sub(get(f[1]), get(f[0])), sub(get(f[2]), get(f[0]))); for (const c of f) same.set(key(get(c)), add(same.get(key(get(c))) ?? [0, 0, 0], w)); }
    rows.forEach((r, i) => r.forEach((q, j) => { normals[i][j] = unit(same.get(key(q)) ?? [0, 1, 0]); p.at.push(q); p.normal.push(normals[i][j]); p.uv.push(uv(q)); p.tie.push(tie(q, i, j)); p.color.push([...linear(typeof colors === 'string' ? colors : colors[i]), 1]); }));
    for (const f of kept) p.index.push(...f.map(([i, j]) => start + i * n + j));
  };
  const cap = (p, ring, color, tie) => { const c = ring.slice(0, -1).reduce((s, q) => add(s, q, 1 / (ring.length - 1)), ring[0].map(() => 0)); quads(p, [ring, ring.map(() => c)], color, false, undefined, tie); };
  // A closed round bar. `radii`: one or a function of 0..1.
  const bar = (p, path, radii, color, sides = 6, tie) => {
    const last = path.length - 1, radius = typeof radii === 'number' ? () => radii : radii;
    let right = null;
    const rings = path.map((at, i) => {
      const along = unit(sub(path[Math.min(i + 1, last)], path[Math.max(i - 1, 0)]));
      right = unit(right ? sub(right, along.map((v) => v * right.reduce((s, w, k) => s + w * along[k], 0))) : cross(along, Math.abs(along[1]) < 0.9 ? [0, 1, 0] : [1, 0, 0]));
      const up = cross(right, along), r = radius(i / last);
      return row(sides, (t) => add(add(at, right, Math.cos(t * 2 * Math.PI) * r), up, Math.sin(t * 2 * Math.PI) * r));
    });
    quads(p, rings, color, false, undefined, tie); cap(p, rings[0].slice().reverse(), color, tie); cap(p, rings[last], color, tie);
  };
  const mirror = (q, side) => [q[0] * side, q[1], q[2]];
  // Two turns of rope round a spot of a bar.
  const lash = (p, at, along, radius, wide = 0.05) => bar(p, row(4, (t) => add(at, unit(along), (t - 0.5) * 2 * wide)), (t) => radius + (Math.round(t * 4) % 2 ? 0.012 : 0.002), d.rope, 6);

  // ---- Cloth
  const picture = { x: 3.5, z0: -0.75, z1: 0.85 };
  const R = 6, T = 6;
  for (const side of [-1, 1]) {
    const wing = part(side < 0 ? 'wing_l' : 'wing_r', [0, 0, 0], { loose: 0.6 });
    const spot = (q) => [(Math.abs(q[0]) + 0.05) / picture.x, ((q[2] - picture.z0) / (picture.z1 - picture.z0) + (side < 0 ? 0 : 1)) * 0.495];
    // One surface over all sectors, so that light runs on across them. j counts round the knuckle.
    const grid = row(R, (r) => sectors.flatMap((s, k) => row(T, (t) => on(s, r, t)).slice(k ? 1 : 0)));
    const near = (q) => { const x = unit(sub(b4, K)), v = sub(q, K), k = v.reduce((s, w, i) => s + w * x[i], 0); return len(sub(v, x.map((w) => w * k))); };
    // The shader lifts the cloth by 1 - |2 * bay - 1| ** 3. Written so, it leaves a batten gently and does not swallow it.
    const soft = (t) => { const rest = Math.cos(Math.PI * t) ** 2 / 2; return t < 0.5 ? 0.5 - (2 * rest) ** (1 / 3) / 2 : 0.5 + (2 * rest) ** (1 / 3) / 2; };
    const tie = (q, i, j) => { const bay = j / T, k = Math.floor(bay); return [bay <= 4 ? k + soft(bay - k) : 4 + soft(0.5 * Math.min(1, near(grid[i][j]) / 0.6, Math.abs(q[0]) / 0.5)), depth(q)]; };
    const put = (up) => grid.map((r) => r.map((q) => mirror(add(q, [0, up, 0]), side)));
    quads(wing, put(0.008), '#ffffff', side > 0, spot, tie);
    quads(wing, put(-0.008), '#ffffff', side < 0, spot, tie);
    // The hem closes the back edge, the front edge and the middle.
    const rim = [...row(R, (r) => r).map((_, i) => [i, 0]), ...grid[R].map((_, j) => [R, j]).slice(1), ...row(R, (r) => r).map((_, i) => [R - i, grid[0].length - 1]).slice(1)];
    const hem = rim.map(([i, j]) => [0.008, -0.008].map((up) => mirror(add(grid[i][j], [0, up, 0]), side)));
    quads(wing, hem, '#ffffff', side < 0, spot, (q, k) => tie(q, ...rim[k]));
  }

  // The sail's own height at a place.
  const sail = (x, zz) => { let best = null; for (const s of sectors) for (let r = 0; r <= 1; r += 0.05) for (let t = 0; t <= 1; t += 0.1) { const q = on(s, r, t), w = Math.hypot(q[0] - x, q[2] - zz); if (!best || w < best[0]) best = [w, q]; } return best[1]; };

  // ---- Timber
  const frame = part('frame');
  const lift = (q, h) => add(q, [0, h, 0]);
  for (const side of [-1, 1]) {
    const lead = row(8, (t) => lift(inner(1 - t), 0.03)), out = row(10, (t) => lift(outer(t), 0.03));
    lead.push(add(lead.at(-1), unit(sub(lead.at(-1), lead.at(-2))), 0.16));
    out.unshift(add(out[0], unit(sub(out[0], out[1])), 0.16));
    out.push(add(out.at(-1), unit(sub(out.at(-1), out.at(-2))), 0.07));
    bar(frame, lead.map((q) => mirror(q, side)), 0.036, d.wood, 7);
    bar(frame, out.map((q) => mirror(q, side)), (t) => 0.036 - 0.016 * t, d.wood, 7);
    for (const b of d.battens) {
      const way = unit(sub(b, K));
      bar(frame, row(4, (t) => mirror(lift(mix(K, add(b, way, 0.07), t), 0.042), side)), (t) => 0.02 - 0.006 * t, d.batten, 5);
      lash(frame, mirror(lift(mix(K, b, 0.56), 0.032), side), mirror(way, side), 0.025, 0.026);
    }
    lash(frame, mirror(lift(K, 0.045), side), [1, 0.1 * side, 0], 0.05, 0.06);
    lash(frame, mirror(lift(K, 0.045), side), [0.1, 0, 1], 0.046, 0.05);
    for (const t of [0.38, 0.62, 0.85]) lash(frame, mirror(lift(outer(t), 0.03), side), mirror(sub(outer(t + 0.02), outer(t)), side), 0.037 - 0.015 * t, t === 0.38 ? 0.09 : 0.035);
    lash(frame, mirror(lift(inner(0.55), 0.03), side), mirror(sub(inner(0.57), inner(0.55)), side), 0.045, 0.05);
    // The slack line from the knuckles to the keel.
    bar(frame, row(8, (t) => { const q = mix(lift(K, 0.09), [0.03, 0.985, 0.07], t); return mirror([q[0], Math.max(q[1] - 0.24 * 4 * t * (1 - t), sail(q[0], q[2])[1] + 0.045 + 0.03 * Math.sin(Math.PI * t)), q[2]], side); }), 0.012, d.rope, 4);
  }
  const keel = [add(d.nose, [0, 0.08, -0.16]), add(d.nose, [0, 0.07, 0]), [0, 0.97, 0.07], add(d.tail, [0, 0.12, 0]), add(d.tail, [0, 0.1, 0.85])];
  bar(frame, keel, (t) => 0.044 - 0.01 * t, d.wood, 7);
  lash(frame, keel[1], [0, -0.1, 1], 0.05, 0.06); lash(frame, keel[1], [1, 0, 0], 0.05, 0.06); lash(frame, keel[2], [0, -0.1, 1], 0.056, 0.055); lash(frame, add(keel[3], [0, 0, 0.3]), [0, 0, 1], 0.045, 0.04);

  // ---- V-tail: two struts from the keel, cloth between them, a streamer on each.
  const still = () => [0, 0.35], root = add(d.tail, [0, 0.14, -0.02]), hub = add(d.tail, [0, 0.05, 0.66]), ends = [-1, 1].map((s) => add(d.tail, [s * 0.34, 0.12, 1.01]));
  const fan = part('fin');
  ends.forEach((end, i) => {
    const s = i ? 1 : -1, from = add(root, [s * 0.1, 0, 0]);
    bar(frame, [add(from, unit(sub(from, end)), 0.1), mix(from, end, 0.5), add(end, unit(sub(end, from)), 0.08)], 0.027, d.wood, 6, still);
    lash(frame, from, sub(end, from), 0.037, 0.04); lash(frame, end, sub(end, from), 0.035, 0.045);
    const rows = row(4, (r) => row(3, (t) => { const q = mix(mix(from, end, r), mix(from, hub, r), t); return add(q, unit(sub(from, q)), 0.06 * r * 4 * t * (1 - t)); }));
    const put = (up) => rows.map((r) => r.map((q) => add(q, [0, up, 0])));
    quads(fan, put(0.008), d.cloth, i === 1, undefined, still); quads(fan, put(-0.008), d.cloth, i === 0, undefined, still);
    const rim = [...rows.map((r) => r[0]), ...rows[4].slice(1), ...rows.map((r) => r[3]).reverse().slice(1)];
    quads(fan, rim.map((q) => [add(q, [0, 0.008, 0]), add(q, [0, -0.008, 0])]), d.cloth, i === 0, undefined, still);
    const streamer = part(i ? 'tail_2' : 'tail', end, { heavy: -0.17, wave: 0.1, aside: s * 0.06 + 0.1 });
    const wide = (t) => 0.03 + 0.055 * Math.min(1, t * 3), n = 14, L = 1.65;
    const cut = (up) => row(n, (t) => [-1, 0, 1].map((k) => add(end, [k * wide(t), up, 0.06 + t * L + (t === 1 ? (k ? 0.13 : -0.05) : 0)])));
    const over = cut(0.008), under = cut(-0.008);
    quads(streamer, over, d.streamer); quads(streamer, under, d.streamer, true);
    const edge = [...over.map((r, k) => [r[0], under[k][0]]), [over[n][1], under[n][1]], ...over.map((r, k) => [r[2], under[k][2]]).reverse(), [over[0][1], under[0][1]], [over[0][0], under[0][0]]];
    quads(streamer, edge, d.streamer, true);
  });

  // ---- Control bar on ropes, bell, crossbow
  const { y, z, half } = d.bar, hung = part('bar'), ropes = part('rope');
  // Three strands twisted, a knot at both ends. First number of the tie: how far it may hang through, see _ties.
  const cord = (low, top, side) => {
    const n = 7, along = unit(sub(top, low)), right = unit(cross(along, [0, 0, 1])), up = cross(right, along);
    const tie = (t) => [Math.sin(Math.PI * t), 0.35 + (depth(top) - 0.35) * t], ring = (t) => row(3, (k) => { const a = (k + t * 3) * 2 * Math.PI, p = mix(low, top, t); return add(add(p, right, Math.cos(a) * 0.0085), up, Math.sin(a) * 0.0085); });
    const rings = row(n, ring); quads(ropes, rings, d.rope, false, undefined, (q, i) => tie(i / n));
    cap(ropes, rings[0].slice().reverse(), d.rope, () => tie(0)); cap(ropes, rings[n], d.rope, () => tie(1));
    for (const t of [0.045, 0.94]) bar(ropes, [-0.022, 0, 0.022].map((h) => add(mix(low, top, t), along, h)), (k) => (k === 0.5 ? 0.021 : 0.008), d.rope, 5, () => tie(t));
  };
  bar(hung, [[-half, y, z], [-half / 2, y, z], [half / 2, y, z], [half, y, z]], 0.032, d.wood, 7, still);
  for (const side of [-1, 1]) {
    const hand = [side * (half - 0.1), y, z];
    for (const [x, zz, from] of [[d.bar.sail + 0.35, 0.1, 0], [d.bar.sail - 0.4, 0.3, 0.03], [0.35, -0.3, -0.06]]) {
      const top = mirror(sail(x, zz), side), low = add(hand, [-side * Math.abs(from), 0, 0]);
      cord(low, top, side);
    }
    lash(hung, hand, [1, 0, 0], 0.036, 0.045);
  }
  const hook = [-0.5, sail(0.5, 0.35)[1] - 0.29, 0.35], bell = part('bell', hook);
  const turned = (p, at, shape, color, n = 10) => { const rings = shape.map(([h, r]) => row(n, (t) => add(at, [Math.cos(t * 2 * Math.PI) * r, h, -Math.sin(t * 2 * Math.PI) * r]))); quads(p, rings, color); };
  bar(bell, [add(hook, [0, 0.28, 0]), hook], 0.009, d.rope, 4);
  const BELL = 0.72; // as large as drawn
  // Crown, waist and a wide lip in a darker brass, dark inside, with a clapper that shows below.
  turned(bell, hook, [[0.015, 0], [0.005, 0.03], [-0.018, 0.058], [-0.06, 0.068], [-0.12, 0.077], [-0.127, 0.079], [-0.165, 0.105], [-0.178, 0.105], [-0.17, 0.085], [-0.1, 0]].map(([h, r]) => [h * BELL, r * BELL]),
    [d.brass, d.brass, d.brass, d.brass, d.brass, d.lip, d.lip, d.lip, d.lip, d.lip], 12);
  bar(bell, [-0.12, -0.18, -0.215].map((h) => add(hook, [0, h * BELL, 0])), (t) => [0.008, 0.03, 0.02][Math.round(t * 2)], d.lip, 6);
  const bow = part('crossbow'), at = (x, yy, zz) => [x + d.bar.bow, y + 0.075 + yy, z + zz];
  // The stock, and a butt that drops behind the bar like a rifle's. It lies beside her head, not in front of it.
  bar(bow, [at(0, 0, -0.56), at(0, 0, -0.3), at(0, 0, 0.0), at(0, -0.045, 0.1), at(0, -0.09, 0.2)], (t) => [0.028, 0.034, 0.036, 0.034, 0.05][Math.round(t * 4)], d.stock, 6, still);
  bar(bow, row(8, (t) => { const s = t * 2 - 1; return at(s * 0.42, 0.012, -0.5 + 0.17 * s * s); }), (t) => 0.024 - 0.012 * Math.abs(t * 2 - 1), d.iron, 5, still);
  for (const s of [-1, 1]) bar(bow, [at(s * 0.42, 0.012, -0.33), at(0, 0.04, -0.12)], 0.007, d.rope, 3, still);
  bar(bow, [at(0, 0.05, -0.12), at(0, 0.05, -0.57)], 0.01, d.batten, 4, still);
  bar(bow, [at(0, 0.05, -0.55), at(0, 0.05, -0.58), at(0, 0.05, -0.67)], (t) => [0.012, 0.03, 0.002][Math.round(t * 2)], d.iron, 4, still);
  const gear = (c, r, teeth) => { const ring = (k) => row(teeth * 4, (t) => { const n = Math.round(t * teeth * 4) % 4, q = n < 2 ? r : r * 0.78; const a = t * 2 * Math.PI; return add(c, [k * 0.014, Math.sin(a) * q, Math.cos(a) * q]); });
    const a = ring(-1), b = ring(1); quads(bow, [b, a], d.brass, true, undefined, still); cap(bow, a.slice().reverse(), d.brass, still); cap(bow, b, d.brass, still);
    bar(bow, [add(c, [-0.024, 0, 0]), add(c, [0.024, 0, 0])], r * 0.3, d.iron, 6, still); };
  for (const s of [-1, 1]) { gear(at(s * 0.052, 0.045, -0.02), 0.065, 9); gear(at(s * 0.055, -0.005, -0.14), 0.045, 7); }
  const marks = { grip: [0.5, y, z], mast: [0, 1.0, -0.4], tip_l: mirror(d.end, -1), tip_r: d.end };
  return { parts, marks, face, png: paint(d, sectors, on, picture) };
}

// The one picture: both halves of the sail from above, flat colours, seams and patches. Its last rows are white.
function paint(d, sectors, on, view) {
  const W = 1024, H = 1408, half = Math.round(H * 0.495), raw = Buffer.alloc((W * 3 + 1) * H, 255), rgb = (hex) => [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16));
  for (let y = 0; y < H; y++) raw[y * (W * 3 + 1)] = 0;
  const cloth = rgb(d.cloth), seam = rgb(d.seam);
  const line = (points) => { let run = 0; return points.slice(1).map((b, i) => { const a = points[i], l = Math.hypot(b[0] - a[0], b[1] - a[1]), one = [a, b, run, l]; run += l; return one; }); };
  // Distance to a line, and the way along it.
  const off = (lines, x, z) => { let best = [9, 0]; for (const [a, b, run, l] of lines) { const k = Math.min(1, Math.max(0, ((x - a[0]) * (b[0] - a[0]) + (z - a[1]) * (b[1] - a[1])) / (l * l))); const w = Math.hypot(a[0] + (b[0] - a[0]) * k - x, a[1] + (b[1] - a[1]) * k - z); if (w < best[0]) best = [w, run + k * l]; } return best; };
  const smooth = (p) => p.flatMap((b, i) => { if (!i) return [b]; const a = p[i - 1], u = p[i - 2] ?? a, v = p[i + 1] ?? b; return [0.25, 0.5, 0.75, 1].map((t) => [0, 1].map((k) => 0.5 * (2 * a[k] + (b[k] - u[k]) * t + (2 * u[k] - 5 * a[k] + 4 * b[k] - v[k]) * t * t + (3 * a[k] - u[k] - 3 * b[k] + v[k]) * t ** 3))); });
  const K = [d.knuckle[0], d.knuckle[2]], plan = (q) => [q[0], q[2]];
  // The orange tip starts a little inside the first batten's end and runs up to the front edge.
  const tipLine = [plan(on(sectors[0], 0.63, 0)), plan(on(sectors[0], 0.8, 0.5)), plan(d.battens[0])], tip = line(smooth(tipLine));
  const beyond = (x, z) => { let s = 9, side = 0; for (const [a, b] of tip) { const w = off([[a, b, 0, Math.hypot(b[0] - a[0], b[1] - a[1])]], x, z)[0]; if (w < s) { s = w; side = (b[0] - a[0]) * (z - a[1]) - (b[1] - a[1]) * (x - a[0]); } } return side < 0; };
  // Cloth pulls towards the ends of the battens, and away from the knuckle.
  const turn = ([x, z], a) => [x * Math.cos(a) - z * Math.sin(a), x * Math.sin(a) + z * Math.cos(a)];
  const folds = d.battens.flatMap((b, i) => [[-0.3, 0.42], [0.24, 0.55], [0.5, 0.3]].slice(i % 2, 2 + i % 2).map(([a, l]) => { const e = plan(b), v = turn(unit([K[0] - e[0], K[1] - e[1]]), a); return [[e[0] + v[0] * 0.05, e[1] + v[1] * 0.05], [e[0] + v[0] * l, e[1] + v[1] * l], 0.028]; }));
  for (const [a, l] of [[0.5, 0.95], [1.05, 0.8], [1.5, 1.0], [2.05, 0.85], [2.75, 1.0]]) { const v = [Math.cos(a), Math.sin(a)]; folds.push([[K[0] + v[0] * 0.3, K[1] + v[1] * 0.3], [K[0] + v[0] * l, K[1] + v[1] * l], 0.045]); }
  for (const side of [-1, 1]) {
    const seams = d.seams.filter((s) => s[0] === side).map((s) => line(smooth(Array.from({ length: (s.length - 1) / 2 }, (_, i) => [s[1 + i * 2], s[2 + i * 2]]))));
    const patches = d.patches.filter((p) => p[0] === side);
    for (let y = 0; y < half; y++) for (let px = 0; px < W; px++) {
      const x = (px + 0.5) / W * view.x - 0.05, z = view.z0 + (y + 0.5) / half * (view.z1 - view.z0);
      let c = cloth;
      const stitched = (lines, rail = 0.0045) => { const [w, run] = off(lines, x, z); const k = run % 0.066; if (w < rail || (w < 0.02 && run > 0.02 && k < 0.009)) c = seam; };
      for (const [a, b, w] of folds) { // drawn folds: long thin wedges
        const l = Math.hypot(b[0] - a[0], b[1] - a[1]), k = ((x - a[0]) * (b[0] - a[0]) + (z - a[1]) * (b[1] - a[1])) / (l * l), away = Math.abs((x - a[0]) * (b[1] - a[1]) - (z - a[1]) * (b[0] - a[0])) / l;
        if (k > 0 && k < 1 && away < w * (1 - k)) c = rgb(d.fold);
      }
      for (const s of seams) stitched(s);
      const far = Math.hypot(x - K[0], z - K[1]), way = Math.atan2(z - K[1], x - K[0]), ring = 0.44 + 0.05 * Math.cos(way * 7);
      if (far < ring) c = rgb(d.gusset);
      for (const [, cx, cz, w, h, turn] of patches) {
        const u = (x - cx) * Math.cos(turn) + (z - cz) * Math.sin(turn), v = (z - cz) * Math.cos(turn) - (x - cx) * Math.sin(turn), in_ = Math.max(Math.abs(u) - w, Math.abs(v) - h);
        if (in_ < 0) c = rgb(d.patch);
        if (Math.abs(in_) < 0.0045 || (Math.abs(in_) < 0.013 && ((Math.abs(u) > w - 0.013 ? v : u) + 9) % 0.045 < 0.008)) c = seam;
      }
      if (beyond(x, z)) c = rgb(d.tip);
      stitched(tip, 0.005);
      const k = ((side < 0 ? 0 : half) + y) * (W * 3 + 1) + 1 + px * 3;
      raw[k] = c[0]; raw[k + 1] = c[1]; raw[k + 2] = c[2];
    }
  }
  const chunk = (type, data) => { const head = Buffer.alloc(8); head.writeUInt32BE(data.length); head.write(type, 4); const tail = Buffer.alloc(4); tail.writeUInt32BE(crc32(Buffer.concat([head.subarray(4), data]))); return Buffer.concat([head, data, tail]); };
  const size = Buffer.alloc(13); size.writeUInt32BE(W); size.writeUInt32BE(H, 4); size.set([8, 2, 0, 0, 0], 8);
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', size), chunk('IDAT', deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]);
}

function save(person, { parts, marks, face, png }) {
  const bin = [], views = [], accessors = [];
  let length = 0, triangles = 0;
  const store = (buffer) => { views.push({ buffer: 0, byteOffset: length, byteLength: buffer.length }); const pad = Buffer.alloc((4 - (buffer.length % 4)) % 4); bin.push(buffer, pad); length += buffer.length + pad.length; return views.length - 1; };
  const list = (values, type, whole) => { const flat = values.flat(), range = type === 'VEC3' ? { min: [0, 1, 2].map((i) => values.reduce((m, v) => Math.min(m, v[i]), Infinity)), max: [0, 1, 2].map((i) => values.reduce((m, v) => Math.max(m, v[i]), -Infinity)) } : {};
    accessors.push({ bufferView: store(Buffer.from((whole ? new Uint16Array(flat) : new Float32Array(flat)).buffer)), componentType: whole ? 5123 : 5126, count: values.length, type, ...range }); return accessors.length - 1; };
  const nodes = [], meshes = [], told = [];
  for (const p of parts) {
    const at = p.at.map((q) => face(sub(q, p.origin)).map((v) => Math.fround(+v.toFixed(5))));
    meshes.push({ name: p.name, primitives: [{ attributes: { POSITION: list(at, 'VEC3'), NORMAL: list(p.normal.map(face), 'VEC3'), TEXCOORD_0: list(p.uv, 'VEC2'), TEXCOORD_1: list(p.tie, 'VEC2'), COLOR_0: list(p.color, 'VEC4') }, indices: list(p.index, 'SCALAR', true), material: 0 }] });
    nodes.push({ name: p.name, mesh: meshes.length - 1, translation: face(p.origin), extras: p.extras });
    triangles += p.index.length / 3; told.push(`${p.name} ${p.index.length / 3}`);
  }
  for (const [name, at] of Object.entries(marks)) nodes.push({ name, translation: face(at) });
  const image = store(png);
  const json = Buffer.from(JSON.stringify({ asset: { version: '2.0', generator: 'Kitewake kites.mjs' }, scene: 0, scenes: [{ nodes: nodes.map((_, i) => i) }], nodes, meshes,
    materials: [{ name: 'paint', pbrMetallicRoughness: { baseColorTexture: { index: 0 }, metallicFactor: 0, roughnessFactor: 1 } }],
    textures: [{ source: 0 }], images: [{ name: `${person}_sail`, mimeType: 'image/png', bufferView: image }], accessors, bufferViews: views, buffers: [{ byteLength: length }] }));
  const text = Buffer.concat([json, Buffer.alloc((4 - (json.length % 4)) % 4, 32)]), data = Buffer.concat(bin);
  const header = (size, kind) => { const b = Buffer.alloc(8); b.writeUInt32LE(size); b.writeUInt32LE(kind, 4); return b; };
  const top = Buffer.alloc(12); top.write('glTF'); top.writeUInt32LE(2, 4); top.writeUInt32LE(12 + 8 + text.length + 8 + data.length, 8);
  const file = join(process.env.KITES_TO ?? dirname(fileURLToPath(import.meta.url)), `${person}.glb`);
  writeFileSync(file, Buffer.concat([top, header(text.length, 0x4e4f534a), text, header(data.length, 0x004e4942), data]));
  console.log(`${file}: ${triangles} triangles (${told.join(', ')})`);
}

for (const person of process.argv.length > 2 ? process.argv.slice(2) : Object.keys(DESIGNS)) save(person, build(DESIGNS[person]));
