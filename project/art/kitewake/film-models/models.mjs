// node models.mjs writes the four plain grey stand-ins for footage (D60) beside itself: film_kite, film_pilot, film_rival,
// film_rival_pilot. Test kite and faceless dummy, pure greys only. Rules: head of look/kite_model.gd. By art.
import { writeFileSync } from 'node:fs';
import { deflateSync, crc32 } from 'node:zlib';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const add = (a, b, k = 1) => a.map((v, i) => v + b[i] * k), sub = (a, b) => add(a, b, -1), dot = (a, b) => a.reduce((s, v, i) => s + v * b[i], 0);
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const unit = (a) => { const l = Math.hypot(...a) || 1; return a.map((v) => v / l); }, mix = (a, b, t) => a.map((v, i) => v + (b[i] - v) * t);

// One tile of the grid, 64 x 64: every face of the test shapes shows it once. Joints take its plain middle.
const N = 64, raw = Buffer.alloc((N * 3 + 1) * N);
for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) { const e = Math.min(x, y, N - 1 - x, N - 1 - y), c = e < 3 ? 255 : 196; raw.fill(c, y * (N * 3 + 1) + 1 + x * 3, y * (N * 3 + 1) + 4 + x * 3); }
const chunk = (type, data) => { const h = Buffer.alloc(8), t = Buffer.alloc(4); h.writeUInt32BE(data.length); h.write(type, 4); t.writeUInt32BE(crc32(Buffer.concat([h.subarray(4), data]))); return Buffer.concat([h, data, t]); };
const size = Buffer.alloc(13); size.writeUInt32BE(N); size.writeUInt32BE(N, 4); size.set([8, 2, 0, 0, 0], 8);
const PNG = Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', size), chunk('IDAT', deflateSync(raw)), chunk('IEND', Buffer.alloc(0))]);

// Everything in the file's space: +Z forward, +Y up, metres. A part holds loose corners; `given` is the second UV map.
const part = (name, origin = [0, 0, 0], extras) => ({ name, origin, extras, at: [], n: [], uv: [], uv2: [], tone: [], index: [] });
const put = (p, corners, normals, tone, uv, given) => { // a triangle or a square, its corners in turn
  const s = p.at.length; corners.forEach((c, i) => { p.at.push(c); p.n.push(normals[i]); p.uv.push(uv[i]); p.uv2.push(given ? given(c) : [0, 0]); p.tone.push(tone); });
  for (let i = 2; i < corners.length; i++) { const [a, b, c] = [corners[0], corners[i - 1], corners[i]], out = dot(cross(sub(b, a), sub(c, a)), normals[0]) > 0; p.index.push(s, out ? s + i - 1 : s + i, out ? s + i : s + i - 1); }
};
const TILE = [[0, 0], [1, 0], [1, 1], [0, 1]], PLAIN = [[.5, .5], [.5, .5], [.5, .5], [.5, .5]];
// A block given by a function from [0..1, 0..1, 0..1]; cut into squares, each one tile.
const block = (p, f, [nx, ny, nz], tone, given) => {
  const face_ = (g, a, b) => { for (let i = 0; i < a; i++) for (let j = 0; j < b; j++) {
    const c = [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]].map(([u, v]) => g(u / a, v / b)); let n = unit(cross(sub(c[1], c[0]), sub(c[3], c[0])));
    if (dot(n, sub(add(add(c[0], c[2]), [0, 0, 0]).map((v) => v / 2), f(.5 * 0 + (i + .5) / a * 0 + .5, .5, .5))) < 0) n = n.map((v) => -v);
    put(p, c, [n, n, n, n], tone, TILE, given); } };
  face_((u, v) => f(u, 1, v), nx, nz); face_((u, v) => f(u, 0, v), nx, nz); face_((u, v) => f(u, v, 0), nx, ny); face_((u, v) => f(u, v, 1), nx, ny); face_((u, v) => f(0, u, v), ny, nz); face_((u, v) => f(1, u, v), ny, nz);
};
// A round limb between two places with rounded ends, thick `r0` to `r1`; `flat` squeezes it. `tiles`: grid squares along it, 0 plain.
const limb = (p, a, b, r0, r1, tone, tiles, given, sides = 12) => {
  const along = unit(sub(b, a)), right = unit(cross(along, Math.abs(along[1]) < .9 ? [0, 1, 0] : [1, 0, 0])), up = cross(right, along), rings = [];
  for (let i = 0; i <= 3; i++) { const t = i / 3 * Math.PI / 2; rings.push([add(a, along, -r0 * Math.cos(t) * .8), Math.max(r0 * Math.sin(t), .0005), -Math.cos(t)]); }
  for (let i = 1; i < Math.max(tiles, 1); i++) { const t = i / Math.max(tiles, 1); rings.push([mix(a, b, t), r0 + (r1 - r0) * t, 0]); }
  for (let i = 3; i >= 0; i--) { const t = i / 3 * Math.PI / 2; rings.push([add(b, along, r1 * Math.cos(t) * .8), Math.max(r1 * Math.sin(t), .0005), Math.cos(t)]); }
  for (let i = 0; i < rings.length - 1; i++) for (let k = 0; k < sides; k++) {
    const body = tiles > 0 && i >= 3 && i < rings.length - 4, c = [], n = [];
    for (const [j, l] of [[i, k], [i, k + 1], [i + 1, k + 1], [i + 1, k]]) { const [at, r, lean] = rings[j], t = (l % sides) / sides * 2 * Math.PI, w = add(right.map((v) => v * Math.cos(t)), up, Math.sin(t)); c.push(add(at, w, r)); n.push(unit(add(w.map((v) => v * Math.sqrt(Math.max(1 - lean * lean, 0))), along, lean))); }
    const h = [k % 3, k % 3 + 1].map((v) => v / 3); put(p, c, n, tone, body ? [[h[0], 0], [h[1], 0], [h[1], 1], [h[0], 1]] : PLAIN, given);
  }
};
const egg = (p, at, r, tone, lean = 0, sides = 16, turns = 10) => { for (let i = 0; i < turns; i++) for (let k = 0; k < sides; k++) {
  const c = [], n = []; for (const [j, l] of [[i, k], [i, k + 1], [i + 1, k + 1], [i + 1, k]]) { const v = (j / turns - .5) * Math.PI, t = (l % sides) / sides * 2 * Math.PI, o = [Math.cos(t) * Math.cos(v), Math.sin(v), Math.sin(t) * Math.cos(v)];
    const q = (w) => [w[0], w[1] * Math.cos(lean) - w[2] * Math.sin(lean), w[1] * Math.sin(lean) + w[2] * Math.cos(lean)]; c.push(add(at, q(o.map((x, m) => x * r[m])))); n.push(q(unit(o.map((x, m) => x / r[m])))); }
  put(p, c, n, tone, PLAIN); } };

// The kite: a straight board with square ends, a boom, a tailplane and one upright board. `half` metres to each tip.
const kite = (half, LIGHT, DARK, aboard) => {
  const parts = [], HIGH = .92, FRONT = .72, BACK = -.58, lift = (x) => HIGH + .07 * Math.abs(x) / half;
  const tie = (c) => [5 - Math.min(Math.abs(c[0]) / half, .9999) * 5, Math.min(Math.max((FRONT - c[2]) / (FRONT - BACK), 0), 1)], still = () => [4.5, .35];
  for (const [name, s] of [['wing_l', 1], ['wing_r', -1]]) { const w = part(name, [0, 0, 0], { loose: .3 }); parts.push(w);
    block(w, (u, v, t) => [s * u * half, lift(u * half) + (v - .5) * .05, FRONT + (BACK - FRONT) * t], [Math.round(half / .33), 1, 4], LIGHT, tie); }
  const f = part('frame'); parts.push(f);
  block(f, (u, v, t) => [(u - .5) * .10, .82 + v * .07, .95 - t * 2.85], [1, 1, 9], DARK, still);
  for (const s of [1, -1]) for (const z of [.42, -.28]) block(f, (u, v, t) => [s * (.05 + u * (half * .8)), lift(u * half * .8) - .085 + v * .06, z + (t - .5) * .06], [8, 1, 1], DARK, tie);
  block(f, (u, v, t) => [(u - .5) * 1.5, .87 + v * .045, -1.45 - t * .5], [5, 1, 2], LIGHT, still);
  block(f, (u, v, t) => [(u - .5) * .045, .9 + v * .5, -1.4 - t * .5], [1, 2, 2], LIGHT, still);
  const b = part('bar'); parts.push(b); limb(b, [-.72, -.47, .2], [.72, -.47, .2], .032, .032, DARK, 0, still, 10);
  for (const s of [1, -1]) for (const z of [.42, -.28]) limb(b, [s * .62, -.47, .2], [s * .95, .86, z], .02, .02, DARK, 0, still, 8);
  const w = part('bell', [.5, .84, -.28]); parts.push(w); limb(w, [.5, .83, -.28], [.5, .66, -.28], .012, .012, DARK, 0, null, 6); limb(w, [.5, .64, -.28], [.5, .54, -.28], .05, .05, DARK, 0, null, 10); // only a weight
  const marks = { grip: [-.5, -.47, .2], mast: [0, 1, .4], tip_l: [half, lift(half), .07], tip_r: [-half, lift(half), .07] };
  if (aboard) for (const p of aboard.parts) { if (p.name.startsWith('far_')) continue; const by = [0, -.47 - aboard.marks.grip_l[1], .2 - aboard.marks.grip_l[2]]; parts.push({ ...p, origin: add(p.origin, by), at: p.at.map((q) => add(q, by)) }); }
  return { parts, marks };
};

// The dummy lies as the real pilot does. `m`: places of its joints, [y, z] for legs as LEGS in look/kite_mesh.gd has them.
const dummy = (m, LIGHT, DARK) => {
  const make = (far) => { const p = part(far ? 'far_pilot' : 'pilot'), h = part(far ? 'far_head' : 'head', m.neck), n = far ? 6 : 14, g = m.wide;
    const L = (a, b, r0, r1, tiles) => limb(p, a, b, r0 * g, r1 * g, LIGHT, tiles, null, n), J = (at, r) => egg(p, at, [r * g, r * g, r * g], DARK, 0, far ? 6 : 12, far ? 4 : 8);
    const chest = mix([0, 0, 0], m.neck, .62), back = Math.atan2(m.neck[2], m.neck[1]);
    egg(p, [0, 0, 0], [.135 * g, .105 * g, .10 * g], LIGHT, back, far ? 8 : 18, far ? 5 : 10);
    egg(p, mix([0, 0, 0], m.neck, .30), [.095 * g, .10 * g, .085 * g], DARK, back, far ? 8 : 18, far ? 5 : 10);
    egg(p, chest, [.165 * g, .165 * g, .115 * g], LIGHT, back, far ? 8 : 18, far ? 5 : 12);
    limb(p, mix([0, 0, 0], m.neck, .88), add(m.neck, [0, .03, .01]), .045, .042, DARK, 0, null, n);
    [1, -1].forEach((s, i) => { // i 0 is the leg at +x here, which is at -x in flight: LEGS' first
      const hand = [s * m.grip[0], m.grip[1], m.grip[2]], shoulder = add(chest, [s * .185 * g, .055, .045]), elbow = add(mix(shoulder, hand, .5), [s * .06, -.05, -.05]), wrist = add(hand, [0, .01, -.075]);
      J(shoulder, .056); L(shoulder, elbow, .040, .034, 3); J(elbow, .042); L(elbow, wrist, .034, .027, 3); J(wrist, .031);
      limb(p, add(hand, [-.035, 0, 0]), add(hand, [.035, 0, 0]), .040, .040, LIGHT, 0, null, n); limb(p, add(hand, [s * -.045, .01, -.03]), add(hand, [s * -.03, -.035, .012]), .014, .013, LIGHT, 0, null, n);
      const [ky, kz, ay, az] = m.legs[i], hip = [s * .085 * g, -.03, -.05], knee = [s * .15 * g, ky, kz], ankle = [s * .165 * g, ay, az];
      J(hip, .070); L(hip, knee, .066, .050, 4); J(knee, .057); L(knee, ankle, .050, .035, 4); J(ankle, .042);
      const heel = add(ankle, [0, .055, -.005]), toe = add(ankle, [0, .012, -.215]), across = [1, 0, 0], thick = unit(cross(across, sub(toe, heel)));
      block(p, (u, v, t) => add(add(mix(heel, toe, t), across, (u - .5) * (.075 + .025 * Math.sin(Math.PI * Math.min(t * 1.2, 1))) * g), thick, (thick[1] > 0 ? 1 : -1) * ((v - 1) * (.085 - .045 * t) + .01)), [1, 1, 2], LIGHT);
    });
    egg(h, add(m.neck, [0, .185, .045]), [.105, .145, .125], LIGHT, .12, far ? 10 : 24, far ? 7 : 16);
    limb(h, add(m.neck, [0, .02, .005]), add(m.neck, [0, .07, .02]), .046, .046, DARK, 0, null, n);
    return [p, h]; };
  return { parts: [...make(false), ...make(true)], marks: { grip_l: m.grip, grip_r: [-m.grip[0], m.grip[1], m.grip[2]] } };
};

const write = (file, { parts, marks }) => {
  const bin = [], views = [], accessors = [], nodes = [], meshes = []; let length = 0, triangles = 0;
  const store = (b) => { views.push({ buffer: 0, byteOffset: length, byteLength: b.length }); const pad = Buffer.alloc((4 - b.length % 4) % 4); bin.push(b, pad); length += b.length + pad.length; return views.length - 1; };
  const list = (values, type, kind = 5126) => { const flat = values.flat(), A = kind === 5123 ? Uint16Array : Float32Array, box = type === 'VEC3' ? { min: [0, 1, 2].map((i) => Math.min(...values.map((v) => Math.fround(v[i])))), max: [0, 1, 2].map((i) => Math.max(...values.map((v) => Math.fround(v[i])))) } : {};
    accessors.push({ bufferView: store(Buffer.from(new A(flat).buffer)), componentType: kind, count: values.length, type, ...box }); return accessors.length - 1; };
  for (const p of parts) { triangles += p.name.startsWith('far_') ? 0 : p.index.length / 3; const flying = !/pilot|head|bell/.test(p.name);
    meshes.push({ name: p.name, primitives: [{ attributes: { POSITION: list(p.at.map((q) => sub(q, p.origin)), 'VEC3'), NORMAL: list(p.n, 'VEC3'), TEXCOORD_0: list(p.uv, 'VEC2'), ...(flying ? { TEXCOORD_1: list(p.uv2, 'VEC2') } : {}), COLOR_0: list(p.tone.map((g) => { const l = g <= .04045 ? g / 12.92 : ((g + .055) / 1.055) ** 2.4; return [l, l, l, 1]; }), 'VEC4') }, indices: list(p.index, 'SCALAR', 5123), material: 0 }] });
    nodes.push({ name: p.name, mesh: meshes.length - 1, translation: p.origin, ...(p.extras ? { extras: p.extras } : {}) }); }
  for (const [name, translation] of Object.entries(marks)) nodes.push({ name, translation });
  const picture = store(PNG), json = Buffer.from(JSON.stringify({ asset: { version: '2.0', generator: 'Kitewake film models' }, scene: 0, scenes: [{ nodes: nodes.map((_, i) => i) }], nodes, meshes, materials: [{ name: 'grid', pbrMetallicRoughness: { baseColorTexture: { index: 0 }, metallicFactor: 0, roughnessFactor: 1 } }],
    textures: [{ source: 0 }], images: [{ name: 'grid', mimeType: 'image/png', bufferView: picture }], accessors, bufferViews: views, buffers: [{ byteLength: length }] }));
  const text = Buffer.concat([json, Buffer.alloc((4 - json.length % 4) % 4, 32)]), data = Buffer.concat(bin), head = (n, k) => { const b = Buffer.alloc(8); b.writeUInt32LE(n); b.writeUInt32LE(k, 4); return b; };
  const top = Buffer.alloc(12); top.write('glTF'); top.writeUInt32LE(2, 4); top.writeUInt32LE(28 + text.length + data.length, 8);
  writeFileSync(join(dirname(fileURLToPath(import.meta.url)), file), Buffer.concat([top, head(text.length, 0x4e4f534a), text, head(data.length, 0x004e4942), data])); console.log(`${file}: ${triangles} triangles, ${parts.map((p) => p.name).join(' ')}`);
};
const hero = { neck: [0, .211, .452], grip: [.325, .039, .7475], wide: 1, legs: [[-.12, -.35, .07, -.68], [-.11, -.36, .02, -.71]] };
const other = { neck: [0, .236, .5126], grip: [.3255, .0779, .8937], wide: 1.12, legs: [[-.10, -.39, .07, -.71], [-.11, -.40, .01, -.74]] };
const LIGHT = [.93, .60], DEEP = [.50, .30], rider = dummy(other, ...DEEP);
write('film_kite.glb', kite(3.36, ...LIGHT)); write('film_pilot.glb', dummy(hero, ...LIGHT));
write('film_rival.glb', kite(4.1, ...DEEP, rider)); write('film_rival_pilot.glb', rider);
