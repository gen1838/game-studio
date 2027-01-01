// node kitewake/look/models/stand_in.mjs writes stand_in.glb: a plain kite that follows the rules in kite_model.gd.
// It proves the way from a glTF file to the screen until the approved designs arrive. Not a design itself.
import { writeFileSync } from 'node:fs';
import { deflateSync, crc32 } from 'node:zlib';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const add = (a, b, k = 1) => a.map((v, i) => v + b[i] * k);
const sub = (a, b) => add(a, b, -1);
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const dot = (a, b) => a.reduce((s, v, i) => s + v * b[i], 0);
const unit = (a) => { const l = Math.hypot(...a) || 1; return a.map((v) => v / l); };
const mix = (a, b, t) => a.map((v, i) => v + (b[i] - v) * t);

// Everything below is in kite space (forward -Z). The file is turned to face +Z, as Blender's export would be.
const face = ([x, y, z]) => [-x, y, -z];
const parts = [];
const materials = [];
const material = (name, color, textured = false) => {
  const linear = [1, 3, 5].map((i) => (parseInt(color.slice(i, i + 2), 16) / 255) ** 2.2);
  materials.push({ name, doubleSided: true, pbrMetallicRoughness: { baseColorFactor: [...linear, 1], metallicFactor: 0, roughnessFactor: 1, ...(textured ? { baseColorTexture: { index: 0 } } : {}) } });
  return materials.length - 1;
};
const CLOTH = material('cloth', '#ffffff', true), WOOD = material('wood', '#a9804c'), COAT = material('coat', '#4c5f70');
const TROUSERS = material('trousers', '#39404f'), SKIN = material('skin', '#a3704b'), HAIR = material('hair', '#3a2f33');
const SCARF = material('scarf', '#e96f24'), BRASS = material('brass', '#dfa03a'), TAIL = material('tail', '#c9bfa8');

const part = (name, origin) => { const p = { name, origin, pieces: new Map() }; parts.push(p); return p; };
const piece = (p, m) => { if (!p.pieces.has(m)) p.pieces.set(m, { at: [], uv: [], index: [] }); return p.pieces.get(m); };
// rows of points become a sheet
const sheet = (p, m, rows) => {
  const g = piece(p, m), start = g.at.length, n = rows[0].length;
  rows.forEach((row, i) => row.forEach((point, j) => { g.at.push(point); g.uv.push([i / (rows.length - 1), j / (n - 1)]); }));
  for (let i = 0; i < rows.length - 1; i++) for (let j = 0; j < n - 1; j++) { const a = start + i * n + j; g.index.push(a, a + n, a + 1, a + 1, a + n, a + n + 1); }
};
const tube = (p, m, path, radii, sides = 6) => sheet(p, m, path.map((at, i) => {
  const along = unit(sub(path[Math.min(i + 1, path.length - 1)], path[Math.max(i - 1, 0)]));
  const right = unit(cross(along, Math.abs(along[2]) < 0.9 ? [0, 0, 1] : [1, 0, 0])), up = cross(right, along);
  return Array.from({ length: sides + 1 }, (_, k) => { const t = (k / sides) * 2 * Math.PI; return add(add(at, right, Math.cos(t) * radii[i]), up, Math.sin(t) * radii[i]); });
}));
const ball = (p, m, at, size, sides = 8, turns = 5) => sheet(p, m, Array.from({ length: turns + 1 }, (_, i) => Array.from({ length: sides + 1 }, (_, k) => {
  const v = (i / turns - 0.5) * Math.PI, t = (-k / sides) * 2 * Math.PI, r = Math.max(Math.cos(v), 0.01);
  return add(at, [Math.cos(t) * r * size[0], Math.sin(v) * size[1], Math.sin(t) * r * size[2]]);
})));

// Wings: 12 by 5, swept, tips up, hollow back edge between the ribs.
for (const side of [-1, 1]) {
  const wing = part(side < 0 ? 'wing_l' : 'wing_r', [0, 0, 0]), rows = [];
  for (let i = 0; i <= 12; i++) {
    const s = i / 12, lead = [s * 4, 0.3 + 1.1 * s ** 1.6, -1.25 + 1.45 * s ** 1.5], trail = [s * 4.15, -0.15 + 1.2 * s ** 1.6, 0.75 + 0.75 * s ** 1.4];
    const bay = Math.abs(((s * 4) % 1) * 2 - 1), end = mix(trail, lead, 0.12 * (1 - bay * bay));
    rows.push(Array.from({ length: 6 }, (_, j) => { const c = j / 5, q = add(mix(lead, end, c), [0, 0.13 * Math.sin(Math.PI * c ** 0.65), 0]); return [q[0] * side, q[1], q[2]]; }));
  }
  sheet(wing, CLOTH, rows);
}
const frame = part('frame', [0, 0, 0]);
tube(frame, WOOD, [[0, 0.3, -1.45], [0, 0.05, 0], [0, -0.18, 1.5]], [0.05, 0.05, 0.04]);
for (const side of [-1, 1]) {
  tube(frame, WOOD, [0, 0.25, 0.5, 0.75, 1].map((s) => [side * s * 4, 0.28 + 1.1 * s ** 1.6, -1.25 + 1.45 * s ** 1.5]), [0.05, 0.05, 0.045, 0.04, 0.03]);
  for (const s of [0.25, 0.5, 0.75]) { const y = 1.1 * s ** 1.6; tube(frame, WOOD, [[side * s * 4, 0.28 + y, -1.25 + 1.45 * s ** 1.5], [side * s * 4.1, -0.2 + y * 1.09, 0.75 + 0.75 * s ** 1.4]], [0.025, 0.02], 4); }
  tube(frame, WOOD, [[side * 0.6, 0.2, 0.05], [side * 0.55, 0.7, -0.15]], [0.03, 0.03]);
}
tube(frame, WOOD, [[-0.62, 0.68, -0.15], [0.62, 0.68, -0.15]], [0.035, 0.035]);

// The pilot rides behind the wing, leaning forward 45 degrees. Origin at the hips.
const hips = [0, 0.1, 1.2], up = unit([0, 0.75, -0.66]), out = unit([0, 0.66, 0.75]);
const on = (h, x = 0, o = 0) => add(add(add(hips, up, h), out, o), [1, 0, 0], x);
const pilot = part('pilot', hips);
sheet(pilot, COAT, [[-0.14, 0.05, 0.04], [-0.08, 0.24, 0.17], [0.12, 0.23, 0.18], [0.38, 0.32, 0.22], [0.58, 0.31, 0.2], [0.68, 0.13, 0.12], [0.76, 0.1, 0.1]].map(([h, w, d]) =>
  Array.from({ length: 11 }, (_, k) => { const t = (k / 10) * 2 * Math.PI; return on(h, Math.cos(t) * w, Math.sin(t) * d); })));
for (const side of [-1, 1]) {
  tube(pilot, COAT, [on(0.56, side * 0.26), on(0.4, side * 0.5, -0.02), [side * 0.52, 0.66, -0.02]], [0.11, 0.09, 0.065]);
  ball(pilot, SKIN, [side * 0.52, 0.7, -0.14], [0.08, 0.08, 0.09], 6, 4);
  tube(pilot, TROUSERS, [on(0, side * 0.13), [side * 0.16, -0.3, 1.52], [side * 0.15, -0.5, 1.98]], [0.14, 0.11, 0.08]);
  ball(pilot, WOOD, [side * 0.15, -0.56, 2.1], [0.09, 0.1, 0.17], 6, 4);
}
// The scarf goes once round the neck.
tube(pilot, SCARF, Array.from({ length: 9 }, (_, k) => { const t = (k / 8) * 2 * Math.PI; return on(0.72 + 0.03 * Math.sin(t), Math.cos(t) * 0.16, Math.sin(t) * 0.15); }), Array(9).fill(0.085), 6);

const neck = on(0.74);
const head = part('head', neck), middle = add(neck, [0, 0.27, -0.06]);
ball(head, SKIN, middle, [0.2, 0.25, 0.23], 10, 6);
ball(head, HAIR, add(middle, [0, 0.07, 0.05]), [0.235, 0.245, 0.235], 9, 5);
ball(head, SKIN, add(middle, [0, -0.03, -0.24]), [0.045, 0.05, 0.06], 5, 3);
for (const side of [-1, 1]) { ball(head, SKIN, add(middle, [side * 0.22, -0.02, 0]), [0.04, 0.07, 0.05], 5, 3); tube(head, HAIR, [add(middle, [side * 0.1, 0.12, 0.2]), add(middle, [side * 0.2, 0.2, 0.42])], [0.09, 0.01], 5); }
tube(head, HAIR, [add(middle, [0, 0.0, 0.2]), add(middle, [0, 0.02, 0.46])], [0.1, 0.01], 5);

const strip = (p, m, from, length, width, cuts, fork) => sheet(p, m, Array.from({ length: cuts + 1 }, (_, i) => { const t = i / cuts, w = width(t);
  return [-1, 0, 1].map((k) => add(from, [k * w, 0, t * length + (i === cuts ? (k ? 0.12 : -0.12) * fork : 0)])); }));
const nape = add(on(0.72), out, 0.2);
strip(part('scarf', nape), SCARF, nape, 4.2, (t) => 0.13 + 0.12 * t, 22, 1);
for (const side of [-1, 1]) { const from = [side * 1.1, -0.12, 1.02]; strip(part(side < 0 ? 'tail' : 'tail_2', from), TAIL, from, 2.6, (t) => 0.1 * (1 - 0.6 * t), 10, 0); }

const hook = [0.85, -0.02, 0.8], bell = part('bell', hook);
sheet(bell, BRASS, [[0, 0.02], [-0.08, 0.02], [-0.1, 0.07], [-0.2, 0.09], [-0.28, 0.16], [-0.3, 0.02]].map(([y, r]) => Array.from({ length: 9 }, (_, k) => { const t = (-k / 8) * 2 * Math.PI; return add(hook, [Math.cos(t) * r, y, Math.sin(t) * r]); })));
const marks = { grip: [0.52, 0.7, -0.15], mast: [0, 0.5, -0.2], tip_l: [-4.1, 1.3, 0.9], tip_r: [4.1, 1.3, 0.9] };

// A small picture for the wings: canvas, darker front edge, seams.
const W = 256, H = 64, raw = Buffer.alloc((W * 3 + 1) * H);
for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
  const u = x / W, v = y / H, seam = Math.abs(((u * 4 + 0.5) % 1) - 0.5) < 0.012, hem = v < 0.09 || v > 0.94, bar = u > 0.75;
  const c = seam ? [120, 104, 82] : hem ? [176, 150, 112] : bar ? [186, 98, 62] : [234, 220, 190], k = y * (W * 3 + 1) + 1 + x * 3, n = 1 - 0.05 * ((x * 7 + y * 13) % 5) / 4;
  c.forEach((value, i) => { raw[k + i] = value * n; });
}
const chunk = (type, data) => { const head = Buffer.alloc(8); head.writeUInt32BE(data.length); head.write(type, 4); const tail = Buffer.alloc(4); tail.writeUInt32BE(crc32(Buffer.concat([head.subarray(4), data]))); return Buffer.concat([head, data, tail]); };
const size = Buffer.alloc(13); size.writeUInt32BE(W); size.writeUInt32BE(H, 4); size.set([8, 2, 0, 0, 0], 8);
const png = Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', size), chunk('IDAT', deflateSync(raw)), chunk('IEND', Buffer.alloc(0))]);

const bin = [], views = [], accessors = [];
let length = 0;
const store = (buffer) => { views.push({ buffer: 0, byteOffset: length, byteLength: buffer.length }); const pad = Buffer.alloc((4 - (buffer.length % 4)) % 4); bin.push(buffer, pad); length += buffer.length + pad.length; return views.length - 1; };
const list = (values, type, whole) => { const flat = values.flat(), range = type === 'VEC3' ? { min: [0, 1, 2].map((i) => Math.min(...values.map((v) => v[i]))), max: [0, 1, 2].map((i) => Math.max(...values.map((v) => v[i]))) } : {};
  accessors.push({ bufferView: store(Buffer.from((whole ? new Uint16Array(flat) : new Float32Array(flat)).buffer)), componentType: whole ? 5123 : 5126, count: values.length, type, ...range }); return accessors.length - 1; };

let triangles = 0;
const nodes = [], meshes = [];
for (const p of parts) {
  const primitives = [...p.pieces].map(([m, g]) => {
    const points = g.at.map((q) => face(q).map((v, i) => v - face(p.origin)[i])).map((q) => q.map((v) => +v.toFixed(5))), normals = points.map(() => [0, 0, 0]);
    // Corners in the same place share one normal, so that round things look round.
    const same = new Map(points.map((q) => [q.join(), [0, 0, 0]]));
    for (let i = 0; i < g.index.length; i += 3) { const [a, b, c] = g.index.slice(i, i + 3), n = cross(sub(points[b], points[a]), sub(points[c], points[a])); for (const k of [a, b, c]) same.set(points[k].join(), add(same.get(points[k].join()), n)); }
    points.forEach((q, i) => { normals[i] = unit(same.get(q.join())); });
    triangles += g.index.length / 3;
    return { attributes: { POSITION: list(points, 'VEC3'), NORMAL: list(normals, 'VEC3'), TEXCOORD_0: list(g.uv, 'VEC2') }, indices: list(g.index, 'SCALAR', true), material: m };
  });
  meshes.push({ name: p.name, primitives });
  nodes.push({ name: p.name, mesh: meshes.length - 1, translation: face(p.origin) });
}
for (const [name, at] of Object.entries(marks)) nodes.push({ name, translation: face(at) });
const picture = store(png);
const json = Buffer.from(JSON.stringify({ asset: { version: '2.0', generator: 'Kitewake stand_in.mjs' }, scene: 0, scenes: [{ nodes: nodes.map((_, i) => i) }], nodes, meshes, materials,
  textures: [{ source: 0 }], images: [{ name: 'canvas', mimeType: 'image/png', bufferView: picture }], accessors, bufferViews: views, buffers: [{ byteLength: length }] }));
const text = Buffer.concat([json, Buffer.alloc((4 - (json.length % 4)) % 4, 32)]), data = Buffer.concat(bin);
const header = (size, kind) => { const b = Buffer.alloc(8); b.writeUInt32LE(size); b.writeUInt32LE(kind, 4); return b; };
const top = Buffer.alloc(12); top.write('glTF'); top.writeUInt32LE(2, 4); top.writeUInt32LE(12 + 8 + text.length + 8 + data.length, 8);
const file = join(dirname(fileURLToPath(import.meta.url)), 'stand_in.glb');
writeFileSync(file, Buffer.concat([top, header(text.length, 0x4e4f534a), text, header(data.length, 0x004e4942), data]));
console.log(`${file}: ${triangles} triangles, ${parts.length} parts`);
