// node check.mjs [name.glb ...]: reads delivered files and says what is in them: triangles, corners, size, materials,
// open edges, faces that look inwards. Reads the file itself, so it knows nothing from Blender. By props.
import { readFileSync, readdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
const folder = process.env.PROPS_OUT ?? join(dirname(fileURLToPath(import.meta.url)), '..');
const names = process.argv.slice(2).length ? process.argv.slice(2) : readdirSync(folder).filter((name) => name.endsWith('.glb'));
let bad = 0;
for (const name of names) {
  const file = readFileSync(join(folder, name));
  const length = file.readUInt32LE(12);
  const doc = JSON.parse(file.subarray(20, 20 + length));
  const bin = file.subarray(28 + length);
  const read = (id) => {
    const a = doc.accessors[id], v = doc.bufferViews[a.bufferView];
    const parts = { SCALAR: 1, VEC2: 2, VEC3: 3, VEC4: 4 }[a.type];
    const [size, get] = { 5126: [4, 'readFloatLE'], 5123: [2, 'readUInt16LE'], 5125: [4, 'readUInt32LE'], 5121: [1, 'readUInt8'] }[a.componentType];
    const step = v.byteStride ?? size * parts, from = (v.byteOffset ?? 0) + (a.byteOffset ?? 0);
    return Array.from({ length: a.count }, (_, i) => Array.from({ length: parts }, (_, k) => bin[get](from + i * step + k * size)));
  };
  console.log(`${name}  ${(file.length / 1024).toFixed(0)} KB, materials: ${(doc.materials ?? []).map((m) => `${m.name}${m.doubleSided ? ' (both sides!)' : ''}`).join(', ')}, pictures: ${(doc.images ?? []).length}`);
  for (const node of doc.nodes) {
    const at = (node.translation ?? [0, 0, 0]).map((x) => +x.toFixed(3));
    if (node.rotation || node.scale) { console.log(`  !! ${node.name} has a rotation or scale of its own`); bad++; }
    if (node.mesh === undefined) { console.log(`  ${node.name}: empty at ${at.join(', ')}`); continue; }
    let triangles = 0, corners = 0, open = 0, inside = 0, parts = 0;
    const low = [1e9, 1e9, 1e9], high = [-1e9, -1e9, -1e9];
    // One object may have several materials. An edge between two of them is no hole, so all are looked at together.
    const edges = new Map(), ways = new Map(), root = new Map(), volume = new Map(), solid = [];
    const find = (a) => { while (root.get(a) !== a) { root.set(a, root.get(root.get(a))); a = root.get(a); } return a; };
    for (const p of doc.meshes[node.mesh].primitives) {
      const v = read(p.attributes.POSITION), n = read(p.attributes.NORMAL), index = p.indices === undefined ? v.map((_, i) => i) : read(p.indices).map(([i]) => i);
      if (p.attributes.COLOR_0 === undefined) { console.log(`  !! ${node.name} has no vertex colours`); bad++; }
      triangles += index.length / 3; corners += v.length;
      for (const q of v) for (let k = 0; k < 3; k++) { low[k] = Math.min(low[k], q[k]); high[k] = Math.max(high[k], q[k]); }
      const key = v.map((q) => q.map((x) => Math.round(x * 2000)).join());
      for (const k of key) if (!root.has(k)) root.set(k, k);
      for (let t = 0; t < index.length; t += 3) {
        const [a, b, c] = index.slice(t, t + 3);
        for (const [i, j] of [[a, b], [b, c], [c, a]]) {
          const id = key[i] < key[j] ? `${key[i]}|${key[j]}` : `${key[j]}|${key[i]}`;
          edges.set(id, (edges.get(id) ?? 0) + 1); ways.set(id, (ways.get(id) ?? 0) + (key[i] < key[j] ? 1 : -1)); root.set(find(key[i]), find(key[j]));
        }
        solid.push([key[a], v[a], v[b], v[c]]);
        const u = [0, 1, 2].map((k) => v[b][k] - v[a][k]), w = [0, 1, 2].map((k) => v[c][k] - v[a][k]);
        const face = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]];
        if (face[0] * n[a][0] + face[1] * n[a][1] + face[2] * n[a][2] < 0) inside++;
      }
    }
    open = [...edges.values()].filter((times) => times !== 2).length;
    // Neighbours run along their shared edge in opposite ways, and a closed part has its outside outside.
    const wire = node.name.endsWith('_mesh');
    const turned = wire ? 0 : [...ways.values()].filter((sum) => sum !== 0).length;
    for (const [k, a, b, c] of solid) volume.set(find(k), (volume.get(find(k)) ?? 0) + a[0] * (b[1] * c[2] - b[2] * c[1]) + a[1] * (b[2] * c[0] - b[0] * c[2]) + a[2] * (b[0] * c[1] - b[1] * c[0]));
    const hollow = wire ? 0 : [...volume.values()].filter((x) => x < -1e-6).length;
    parts = new Set([...root.keys()].map(find)).size;
    if (open || inside || turned || hollow) bad++;
    const size = high.map((x, k) => (x - low[k]).toFixed(2));
    console.log(`  ${node.name}: ${triangles} triangles, ${corners} corners, ${parts} parts, size ${size.join(' x ')} (width, height, depth), from ${low.map((x) => x.toFixed(2)).join(', ')}, origin at ${at.join(', ')}${open && !node.name.endsWith('_mesh') ? `  !! ${open} edges without two faces` : ''}${inside ? `  !! ${inside} faces against their normal` : ''}${turned ? `  !! ${turned} edges where a face looks inwards beside one that looks outwards` : ''}${hollow ? `  !! ${hollow} parts inside out` : ''}`);
  }
}
process.exit(bad ? 1 : 0);
