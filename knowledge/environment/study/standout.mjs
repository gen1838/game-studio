// Which marked thing is loudest in the picture, and is anything a flat slab? Node 22, nothing to install.
//   node standout.mjs boxes.json
// boxes.json: [{ "png": "door-day.png", "boxes": [
//   { "name": "exit", "role": "goal", "x": 700, "y": 300, "w": 80, "h": 130 },   pixels in that picture
//   { "name": "dead door", "role": "rival", ... }, { "name": "steam", "role": "danger", ... }, { "name": "tower", "role": "landmark", ... } ] }]
// Take the pictures at the size a player sees, in every hour and weather you ship. Limits are rough: a warning means look, silence is not proof.
// Goal against rival is only a hint. Blind viewers preferred a bright frame round the goal even where this number fell. Ask a fresh viewer.
// It cannot see bad shapes: striped steam with straight sides passes. A landmark you can see through (a pylon, a lattice) reads low.
import fs from 'node:fs'; import path from 'node:path'; import zlib from 'node:zlib';

function readPng(file) { // 8-bit RGB or RGBA, not interlaced: what a browser screenshot gives
  const b = fs.readFileSync(file); let p = 8, w, h, ch; const parts = [];
  while (p < b.length) {
    const n = b.readUInt32BE(p), type = b.toString('latin1', p + 4, p + 8), d = b.subarray(p + 8, p + 8 + n); p += 12 + n;
    if (type === 'IHDR') { w = d.readUInt32BE(0); h = d.readUInt32BE(4); ch = { 2: 3, 6: 4 }[d[9]]; if (d[8] !== 8 || !ch || d[12]) throw Error(`${file}: need an 8-bit RGB or RGBA png`); }
    if (type === 'IDAT') parts.push(d);
  }
  const raw = zlib.inflateSync(Buffer.concat(parts)), row = w * ch, px = Buffer.alloc(row * h);
  for (let y = 0; y < h; y++) {
    const f = raw[y * (row + 1)];
    for (let i = 0; i < row; i++) {
      const at = y * row + i, a = i >= ch ? px[at - ch] : 0, up = y ? px[at - row] : 0, c = y && i >= ch ? px[at - row - ch] : 0;
      let add = 0; if (f === 1) add = a; else if (f === 2) add = up; else if (f === 3) add = (a + up) >> 1;
      else if (f === 4) { const q = a + up - c, da = Math.abs(q - a), db = Math.abs(q - up), dc = Math.abs(q - c); add = da <= db && da <= dc ? a : db <= dc ? up : c; }
      px[at] = raw[y * (row + 1) + 1 + i] + add;
    }
  }
  return { w, h, ch, px };
}
const lin = (v) => ((v /= 255) <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4), f3 = (t) => (t > 0.008856 ? Math.cbrt(t) : 7.787 * t + 16 / 116);
function lab(img, x, y) {
  const i = (y * img.w + x) * img.ch, r = lin(img.px[i]), g = lin(img.px[i + 1]), b = lin(img.px[i + 2]);
  const X = f3((0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.9505), Y = f3(0.2126 * r + 0.7152 * g + 0.0722 * b), Z = f3((0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.089);
  return [116 * Y - 16, 500 * (X - Y), 200 * (Y - Z)];
}
const mean = (list) => [0, 1, 2].map((k) => list.reduce((s, v) => s + v[k], 0) / (list.length || 1));

function measure(img, q) {
  const pad = Math.round(q.ring ?? Math.max(10, Math.min(q.w, q.h) * 0.3)), inside = [], ring = [];
  const x0 = Math.round(q.x), y0 = Math.round(q.y), x1 = Math.round(q.x + q.w), y1 = Math.round(q.y + q.h);
  // The ring starts AT the box edge, so a frame or glow round the opening counts, as it does for the eye. No ring below: that is floor.
  for (let y = Math.max(0, y0 - pad); y < Math.min(img.h, y1); y++) for (let x = Math.max(0, x0 - pad); x < Math.min(img.w, x1 + pad); x++) (x >= x0 && x < x1 && y >= y0 ? inside : ring).push(lab(img, x, y));
  if (!inside.length || !ring.length) return null;
  const a = mean(inside), b = mean(ring), light = inside.map((v) => v[0]).sort((m, n) => m - n), mid = light[light.length >> 1];
  return { contrast: Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]), step: a[0] - b[0], flat: light.filter((v) => Math.abs(v - mid) < 5).length / light.length };
}

const list = process.argv[2]; if (!list) { console.error('usage: node standout.mjs boxes.json'); process.exit(2); }
let bad = 0; const warn = (t) => { bad++; console.log('   LOOK: ' + t); };
for (const pic of JSON.parse(fs.readFileSync(list, 'utf8'))) {
  const img = readPng(path.resolve(path.dirname(list), pic.png)), got = pic.boxes.map((q) => ({ ...q, m: measure(img, q) })).filter((q) => q.m);
  console.log(pic.png); for (const q of got) console.log(`   ${q.name.padEnd(16)} ${(q.role ?? '').padEnd(9)} contrast ${q.m.contrast.toFixed(1).padStart(5)}  light step ${q.m.step.toFixed(1).padStart(6)}  flat ${Math.round(q.m.flat * 100)}%`);
  const goal = got.filter((q) => q.role === 'goal').sort((a, b) => b.m.contrast - a.m.contrast)[0];
  for (const q of got) {
    if (q.role === 'rival' && goal && goal.m.contrast < 1.5 * q.m.contrast) warn(`${q.name} may compete with ${goal.name} (${(goal.m.contrast / q.m.contrast).toFixed(2)}): quiet the rival, do not dull the goal, and ask a fresh viewer`);
    if (q.role === 'rival' && q.m.contrast < 6) warn(`${q.name} has almost vanished; it should still read as what it is`);
    if (q.m.contrast < (q.role === 'danger' ? 12 : q.role === 'landmark' ? 5 : 0)) warn(`${q.name} is lost against what is behind it`);
    if (q.role === 'danger' && q.m.flat > 0.78) warn(`${q.name} is one flat tone (${Math.round(q.m.flat * 100)}%): right for a dark hole at night, wrong for steam, smoke, water or a hole by day`);
  }
}
console.log(bad ? `${bad} to look at` : 'nothing to look at'); process.exit(bad ? 1 : 0);
