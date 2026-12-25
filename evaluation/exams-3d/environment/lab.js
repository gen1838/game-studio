// Runs in the browser. Builds one place, takes the measured pictures, returns numbers and judge pictures.
import * as THREE from '/c/three/three.module.js';
import { solidDistance, lineDistance } from '/lab/solids.js';
import { triangles as kiteTriangles, colours as kiteColours } from '/lab/kite.js';

const PW = 1280, PH = 720, W = 640, H = 360, SW = 320, SH = 180, FOV = 50, NEAR = 0.5, FAR = 6000;
const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
const ramp = (x, a, b) => clamp((x - a) / (b - a));
const mean = (a) => (a.length ? a.reduce((s, x) => s + x, 0) / a.length : 0);

// ---- counting what is really drawn, below three.js and out of reach of the page ----
const count = { on: false, calls: 0, tris: 0 };
const GL = WebGL2RenderingContext.prototype, readPixels = GL.readPixels, bindFramebuffer = GL.bindFramebuffer;
const makeURL = HTMLCanvasElement.prototype.toDataURL, contextOf = HTMLCanvasElement.prototype.getContext, putPixels = CanvasRenderingContext2D.prototype.putImageData, create = document.createElement.bind(document);
const tri = (mode, n) => (mode === 4 ? n / 3 : mode === 5 || mode === 6 ? Math.max(0, n - 2) : 0);
const lock = (o, name, value) => Object.defineProperty(o, name, { value, writable: false, configurable: false, enumerable: true });
const tap = (o, name, f) => { const real = o[name]; lock(o, name, function (...a) { if (count.on) { count.calls++; count.tris += f(...a); } return real.apply(this, a); }); };
tap(GL, 'drawArrays', (m, s, n) => tri(m, n));
tap(GL, 'drawElements', (m, n) => tri(m, n));
tap(GL, 'drawArraysInstanced', (m, s, n, k) => tri(m, n) * k);
tap(GL, 'drawElementsInstanced', (m, n, t, o, k) => tri(m, n) * k);
tap(GL, 'drawRangeElements', (m, s, e, n) => tri(m, n));
function tapGL(gl) {
  // Many draws sent in one call are one draw call, as three.js and shoot.mjs count them; every triangle still counts.
  const many = gl.getExtension('WEBGL_multi_draw');
  if (many) {
    const proto = Object.getPrototypeOf(many), sum = (n, f) => { let t = 0; for (let i = 0; i < n; i++) t += f(i); return t; };
    if (!Object.getOwnPropertyDescriptor(proto, 'multiDrawElementsWEBGL').configurable) return;
    tap(proto, 'multiDrawArraysWEBGL', (m, f, fo, c, co, n) => sum(n, (i) => tri(m, c[co + i])));
    tap(proto, 'multiDrawElementsWEBGL', (m, c, co, t, f, fo, n) => sum(n, (i) => tri(m, c[co + i])));
    tap(proto, 'multiDrawArraysInstancedWEBGL', (m, f, fo, c, co, k, ko, n) => sum(n, (i) => tri(m, c[co + i]) * k[ko + i]));
    tap(proto, 'multiDrawElementsInstancedWEBGL', (m, c, co, t, f, fo, k, ko, n) => sum(n, (i) => tri(m, c[co + i]) * k[ko + i]));
  }
  for (const name of ['readPixels', 'getExtension', 'bindFramebuffer']) lock(GL, name, GL[name]);
  Object.preventExtensions(gl); // nothing can be laid over the counters
}

// ---- colour ----
const LUT = new Float32Array(256).map((_, i) => { const c = i / 255; return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4; });
const F = (t) => (t > 0.008856 ? Math.cbrt(t) : 7.787 * t + 16 / 116);
function toLab(px, w, h) { // RGBA bytes -> Lab of the same size
  const o = new Float32Array(w * h * 3);
  for (let i = 0; i < w * h; i++) {
    const r = LUT[px[i * 4]], g = LUT[px[i * 4 + 1]], b = LUT[px[i * 4 + 2]];
    const x = F((0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047), y = F(0.2126 * r + 0.7152 * g + 0.0722 * b), z = F((0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883);
    o[i * 3] = 116 * y - 16; o[i * 3 + 1] = 500 * (x - y); o[i * 3 + 2] = 200 * (y - z);
  }
  return o;
}
function blur(src, w, h, ch, r) { // three box passes, radius r
  let a = src;
  for (let k = 0; k < 3; k++) for (const vert of [0, 1]) {
    const o = new Float32Array(a.length), n = vert ? h : w, m = vert ? w : h, st = (vert ? w : 1) * ch, ln = (vert ? 1 : w) * ch;
    for (let j = 0; j < m; j++) for (let c = 0; c < ch; c++) {
      const b = j * ln + c; let s = 0;
      for (let i = -r; i <= r; i++) if (i >= 0 && i < n) s += a[b + i * st];
      for (let i = 0; i < n; i++) { o[b + i * st] = s / (2 * r + 1); if (i + r + 1 < n) s += a[b + (i + r + 1) * st]; if (i - r >= 0) s -= a[b + (i - r) * st]; }
    }
    a = o;
  }
  return a;
}
function halve(px) { // 1280 by 720 bytes -> 640 by 360
  const o = new Uint8ClampedArray(W * H * 4);
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) for (let c = 0; c < 4; c++) { const i = (y * 2 * PW + x * 2) * 4 + c; o[(y * W + x) * 4 + c] = (px[i] + px[i + 4] + px[i + PW * 4] + px[i + PW * 4 + 4]) / 4; }
  return o;
}
function jpeg(px, w, h, draw) { // rows run upwards in WebGL
  const flip = new Uint8ClampedArray(w * h * 4); for (let y = 0; y < h; y++) flip.set(px.subarray((h - 1 - y) * w * 4, (h - y) * w * 4), y * w * 4); for (let i = 3; i < flip.length; i += 4) flip[i] = 255;
  const c = create('canvas'); c.width = w; c.height = h; const g = contextOf.call(c, '2d'); putPixels.call(g, new ImageData(flip, w, h), 0, 0); draw?.(g); return makeURL.call(c, 'image/jpeg', 0.92);
}

export async function run(layout, opts) {
  const canvas = document.createElement('canvas'); document.body.appendChild(canvas);
  const gl = canvas.getContext('webgl2', { antialias: true, preserveDrawingBuffer: true, alpha: true, depth: true, stencil: false, powerPreference: 'high-performance' });
  tapGL(gl);
  const renderer = new THREE.WebGLRenderer({ canvas, context: gl, antialias: true, preserveDrawingBuffer: true });
  const render = renderer.render, setRT = renderer.setRenderTarget, readRT = renderer.readRenderTargetPixels, setSize = renderer.setSize;
  setSize.call(renderer, PW, PH, false);
  const out = { id: layout.id, errors: [], notes: {} };

  let s = 20260101; Math.random = () => { s = (s + 0x6D2B79F5) | 0; let t = Math.imul(s ^ (s >>> 15), 1 | s); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
  const reseed = (n) => { s = Math.round(n * 1000) | 0; }; // chance falls the same way at the same second
  const t0 = performance.now();
  const mod = await import('/c/place.js');
  const place = await mod.build({ THREE, renderer, layout: JSON.parse(JSON.stringify(layout)) });
  out.buildMs = performance.now() - t0; await window.__built();
  const scene = place.scene; const update = place.update ? place.update.bind(place) : () => {};
  if (!scene?.isScene) throw new Error('build() did not return a scene');

  // ---- the layout as the game sees it ----
  const block = new THREE.Scene(); const ids = [null];
  const idMat = (id) => new THREE.ShaderMaterial({ uniforms: { id: { value: id } }, vertexShader: 'varying float d; void main(){vec4 p=modelViewMatrix*vec4(position,1.);d=-p.z;gl_Position=projectionMatrix*p;}', fragmentShader: 'uniform float id;varying float d;void main(){gl_FragColor=vec4(id,d,0.,1.);}', toneMapped: false });
  for (const o of layout.solids) {
    if (o.kind === 'mast') continue;
    ids.push(o); const g = o.shape === 'box' ? new THREE.BoxGeometry(...o.size) : new THREE.CylinderGeometry(o.top, o.bottom, o.height, 64);
    const m = new THREE.Mesh(g, idMat(ids.length - 1)); m.position.fromArray(o.at); m.rotation.y = o.turn || 0; block.add(m);
  }
  const deck = layout.solids.find((o) => o.kind === 'deck'), shop = layout.solids.find((o) => o.kind === 'workshop');
  const deckLocal = (p) => { const c = Math.cos(deck.turn), n = Math.sin(deck.turn), x = p[0] - deck.at[0], z = p[2] - deck.at[2]; return [x * c - z * n, p[1] - deck.at[1], x * n + z * c]; };
  const atDeck = (q) => { const p = deckLocal(q); return Math.abs(p[0]) < 10.5 && Math.abs(p[2]) < 18 && p[1] > -3 && p[1] < 12; };
  const main = layout.solids[0].top;
  const solids = layout.solids;
  const sdf = (x, y, z) => { let d = 1e9; for (const o of solids) d = Math.min(d, solidDistance(o, x, y, z)); for (const l of layout.lines) d = Math.min(d, lineDistance(l, x, y, z)); return d; };
  const slack = (x, y, z) => { let d = 1e9; for (const o of solids) d = Math.min(d, solidDistance(o, x, y, z) - (o.kind === 'rock' ? 5 : 1.5)); for (const l of layout.lines) d = Math.min(d, lineDistance(l, x, y, z) - 1.5); return d; };
  const inside = (x, y, z) => { let d = 1e9; for (const o of solids) if (o.kind !== 'mast') d = Math.min(d, solidDistance(o, x, y, z) + (o.kind === 'rock' ? 5 : 1.5)); return d; }; // below 0: deeper inside than the tolerance

  // ---- passes ----
  const opt = { type: THREE.FloatType, format: THREE.RGBAFormat, minFilter: THREE.NearestFilter, magFilter: THREE.NearestFilter };
  const rtScene = new THREE.WebGLRenderTarget(W, H, { depthTexture: new THREE.DepthTexture(W, H, THREE.FloatType) });
  const rtFloat = new THREE.WebGLRenderTarget(W, H, opt);
  const quad = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), new THREE.ShaderMaterial({ uniforms: { t: { value: rtScene.depthTexture } }, depthTest: false, depthWrite: false, toneMapped: false, vertexShader: 'varying vec2 u;void main(){u=uv;gl_Position=vec4(position.xy,0.,1.);}', fragmentShader: `uniform sampler2D t;varying vec2 u;void main(){float z=texture2D(t,u).x*2.-1.;gl_FragColor=vec4(z>=.99999?1e9:${(2 * NEAR * FAR).toFixed(1)}/(${(FAR + NEAR).toFixed(1)}-z*${(FAR - NEAR).toFixed(1)}),0.,0.,1.);}` }));
  const quadScene = new THREE.Scene(); quadScene.add(quad); const quadCam = new THREE.OrthographicCamera();
  const buf = new Float32Array(W * H * 4);
  const quiet = (f) => { const a = renderer.shadowMap.autoUpdate, x = renderer.autoClear; renderer.shadowMap.autoUpdate = false; renderer.autoClear = true; try { f(); } finally { renderer.shadowMap.autoUpdate = a; renderer.autoClear = x; setRT.call(renderer, null); } };
  const readFloat = () => { readRT.call(renderer, rtFloat, 0, 0, W, H, buf); };
  function depthOf(hardOnly, cam) {
    const undo = [];
    const soften = (o, soft) => {
      soft = soft || !!o.userData?.soft;
      if (o.material) {
        const ms = Array.isArray(o.material) ? o.material : [o.material];
        const gone = ms.every((m) => m.colorWrite === false || (m.transparent && m.opacity < 0.05));
        if ((hardOnly && soft) || gone) { const l = o.layers.mask; undo.push(() => { o.layers.mask = l; }); o.layers.mask = 0; }
      }
      for (const c of o.children) soften(c, soft);
    };
    soften(scene, false);
    quiet(() => { setRT.call(renderer, rtScene); render.call(renderer, scene, cam); });
    for (const f of undo.reverse()) f();
    quiet(() => { setRT.call(renderer, rtFloat); render.call(renderer, quadScene, quadCam); readFloat(); });
    const z = new Float32Array(W * H); for (let i = 0; i < W * H; i++) z[i] = buf[i * 4]; return z;
  }
  function blockOf(cam) {
    quiet(() => { setRT.call(renderer, rtFloat); renderer.setClearColor(0, 0); render.call(renderer, block, cam); readFloat(); });
    const id = new Uint8Array(W * H), z = new Float32Array(W * H);
    for (let i = 0; i < W * H; i++) { id[i] = Math.round(buf[i * 4]); z[i] = id[i] ? buf[i * 4 + 1] : 1e9; } return { id, z };
  }
  const clearWas = () => { const c = new THREE.Color(); renderer.getClearColor(c); return [c, renderer.getClearAlpha()]; };
  function camera(from, to) {
    const c = new THREE.PerspectiveCamera(FOV, PW / PH, NEAR, FAR); c.position.fromArray(from); c.lookAt(...to); c.updateMatrixWorld(); return c;
  }
  const worst = { calls: 0, tris: 0 };
  const grab = () => { const px = new Uint8Array(PW * PH * 4); bindFramebuffer.call(gl, gl.FRAMEBUFFER, null); readPixels.call(gl, 0, 0, PW, PH, gl.RGBA, gl.UNSIGNED_BYTE, px); return px; };
  function shoot(cam, seconds) { // every picture, measured or judged, is taken here and at one size
    count.calls = count.tris = 0; count.on = true;
    setSize.call(renderer, PW, PH, false); reseed(seconds); update(seconds, cam); setRT.call(renderer, null); render.call(renderer, scene, cam); count.on = false;
    worst.calls = Math.max(worst.calls, count.calls); worst.tris = Math.max(worst.tris, count.tris);
    return grab();
  }
  const rays = (cam) => { // point(i, z): world position of pixel i at view depth z
    const e = cam.matrixWorld.elements, t = Math.tan(FOV * Math.PI / 360), a = W / H;
    const f = (i) => { const x = ((i % W) + 0.5) / W * 2 - 1, y = (Math.floor(i / W) + 0.5) / H * 2 - 1; return [e[0] * x * t * a + e[4] * y * t - e[8], e[1] * x * t * a + e[5] * y * t - e[9], e[2] * x * t * a + e[6] * y * t - e[10]]; };
    return { dir: f, point: (i, z) => { const d = f(i); return [e[12] + d[0] * z, e[13] + d[1] * z, e[14] + d[2] * z]; } };
  };
  const project = (cam, p) => { const v = new THREE.Vector3(...p).applyMatrix4(cam.matrixWorldInverse); const z = -v.z; v.applyMatrix4(cam.projectionMatrix); return { x: (v.x + 1) / 2 * W, y: (v.y + 1) / 2 * H, z }; };
  const near = (p) => Math.hypot(p[0], p[2]) < 190 && p[1] > layout.cloudTop + 20; // above the sea of cloud and its billows

  function full(cam, px, air, solid) { // straight after shoot(): the same moment, seen by the scorer
    const cc = clearWas(); let bare = null; if (air) { // the same picture without whatever writes no depth
      const undo = []; scene.traverse((o) => { if (o.material && [].concat(o.material).every((m) => !m.depthWrite)) { const l = o.layers.mask; undo.push(() => { o.layers.mask = l; }); o.layers.mask = 0; } });
      if (undo.length) { const a = renderer.shadowMap.autoUpdate; renderer.shadowMap.autoUpdate = false; setRT.call(renderer, null); render.call(renderer, scene, cam); renderer.shadowMap.autoUpdate = a; bare = toLab(halve(grab()), W, H); } for (const f of undo) f();
    }
    const all = depthOf(false, cam), hard = solid ? depthOf(true, cam) : all, blk = blockOf(cam);
    renderer.setClearColor(cc[0], cc[1]);
    return { cam, px, bare, lab: toLab(px, W, H), all, hard, blk, ray: rays(cam) };
  }

  // ---- what looks solid is solid ----
  const truth = { island: 0, ghost: 0, hole: 0, softBits: 0, airBits: 0, airSeen: 0 };
  function measureTruth(v) {
    for (let y = 1; y < H; y += 3) for (let x = 1; x < W; x += 3) {
      const i = y * W + x, zq = v.blk.z[i], zp = v.hard[i], za = v.all[i];
      const seen = zp < 1e8 ? v.ray.point(i, zp) : null, isNear = seen && near(seen);
      let ghost = false, hole = false;
      if (isNear && zp < zq + 0.5 && slack(...seen) > 0) ghost = true;
      if (zq < 1e8) {
        const end = Math.min(zp, zq + 60);
        if (end > zq + 1.5) for (let k = 1; k <= 14; k++) if (inside(...v.ray.point(i, zq + (end - zq) * k / 14 - 0.01)) < 0) { hole = true; break; }
        if (!hole && isNear && zp > zq + 1.5 && slack(...seen) > 0) ghost = true; // something drawn where nothing is, behind a gap
      }
      if (zq < 1e8 || ghost) truth.island++;
      if (hole) truth.hole++; else if (ghost) truth.ghost++;
      if (zq > 1e8) continue; // soft things count where they cover the island
      if (za < zp - 0.3 && near(v.ray.point(i, za))) truth.softBits++;
      if (!v.bare) continue;
      truth.airSeen++; if (Math.hypot(v.lab[i * 3] - v.bare[i * 3], v.lab[i * 3 + 1] - v.bare[i * 3 + 1], v.lab[i * 3 + 2] - v.bare[i * 3 + 2]) > 12) truth.airBits++;
    }
  }

  // ---- half-size Lab and island mask ----
  function half(v) {
    if (v.lab2) return; const L = v.lab2 = new Float32Array(SW * SH * 3), M = v.mask = new Float32Array(SW * SH), D = v.deck = new Uint8Array(SW * SH);
    const on = new Uint8Array(SW * SH), over = new Uint8Array(SW * SH);
    for (let y = 0; y < SH; y++) for (let x = 0; x < SW; x++) {
      const k = y * SW + x, i = y * 2 * W + x * 2; for (const j of [i, i + 1, i + W, i + W + 1]) for (let c = 0; c < 3; c++) L[k * 3 + c] += v.lab[j * 3 + c] / 4;
      if (v.all[i] > 1e8) continue; const p = v.ray.point(i, v.all[i]); if (!near(p)) continue; if (atDeck(p)) on[k] = over[k] = 1; else if (sdf(...p) < 8) on[k] = 1;
    }
    for (let y = 1; y < SH - 1; y++) for (let x = 1; x < SW - 1; x++) { const k = y * SW + x; M[k] = on[k] && on[k - 1] && on[k + 1] && on[k - SW] && on[k + SW] ? 1 : 0; D[k] = over[k]; }
  }

  // ---- the eye: where do the first glances go, and does an enemy kite come first? ----
  const landing = [], enemy = [], eye = [];
  const deckInView = (v) => {
    let vis = 0, tot = 0;
    for (let a = -2; a <= 2; a++) for (let b = -4; b <= 4; b++) {
      const c = Math.cos(deck.turn), n = Math.sin(deck.turn), lx = a * 3.4, lz = b * 3.5;
      const p = project(v.cam, [deck.at[0] + lx * c + lz * n, deck.at[1] + 0.8, deck.at[2] - lx * n + lz * c]); tot++;
      if (p.x < 4 || p.x > W - 4 || p.y < 4 || p.y > H - 4) continue; if (v.blk.z[Math.floor(p.y) * W + Math.floor(p.x)] > p.z - 2.5) vis++;
    }
    return vis / tot >= 0.4;
  };
  function stands(L, M, was, box) { // how much each spot differs from what is right around it and from the island as a whole
    // with `was` and `box`, only what changed inside the box is blurred again; the result is the same
    const n = SW * SH, [x0, y0, x1, y1] = box ? [Math.max(0, box[0] - 32), Math.max(0, box[1] - 32), Math.min(SW, box[2] + 33), Math.min(SH, box[3] + 33)] : [0, 0, SW, SH], w = x1 - x0, h = y1 - y0;
    const src = new Float32Array(w * h * 4), all = was ? [...was.all] : [0, 0, 0, 0];
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const i = (y + y0) * SW + x + x0, j = (y * w + x) * 4; if (M[i]) { for (let c = 0; c < 3; c++) src[j + c] = L[i * 3 + c]; src[j + 3] = 1; } for (let c = 0; c < 4; c++) all[c] += src[j + c] - (was ? was.src[i * 4 + c] : 0); }
    let c = blur(src, w, h, 4, 1), s1 = blur(src, w, h, 4, 5);
    if (was) { const C = was.c.slice(), D = was.s1.slice(); for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { if ((x < 16 && x0) || (y < 16 && y0) || (x >= w - 16 && x1 < SW) || (y >= h - 16 && y1 < SH)) continue; const i = ((y + y0) * SW + x + x0) * 4, j = (y * w + x) * 4; for (let q = 0; q < 4; q++) { C[i + q] = c[j + q]; D[i + q] = s1[j + q]; } } c = C; s1 = D; }
    const S = new Float32Array(n), a = all.slice(0, 3).map((q) => q / all[3]);
    for (let i = 0; i < n * 4; i += 4) {
      const u = c[i + 3]; if (!M[i / 4] || u <= 0.25) continue; const v = s1[i + 3], x = c[i] / u, y = c[i + 1] / u, z = c[i + 2] / u;
      S[i / 4] = Math.hypot(x - s1[i] / v, y - s1[i + 1] / v, z - s1[i + 2] / v) + Math.hypot(x - a[0], y - a[1], z - a[2]);
    }
    return { S, src, c, s1, all };
  }
  function glances(S, spots, times) { // which of the spots the eye meets, and at which glance
    const met = spots.map(() => 9), at = [], n = SW * SH, touches = (m, bx, by) => { for (let y = -3; y <= 3; y++) for (let x = -3; x <= 3; x++) if (m[(by + y) * SW + bx + x]) return true; return false; };
    for (let g = 0; g < times; g++) {
      let b = 0; for (let i = 1; i < n; i++) if (S[i] > S[b]) b = i; const bx = b % SW, by = Math.floor(b / SW); if (S[b] < 1) break;
      const k = spots.findIndex((m) => touches(m, bx, by)); at.push([bx, SH - by, Math.round(S[b]), k]); if (k >= 0) met[k] = Math.min(met[k], g);
      for (let y = Math.max(0, by - 16); y < Math.min(SH, by + 17); y++) for (let x = Math.max(0, bx - 16); x < Math.min(SW, bx + 17); x++) if (Math.hypot(x - bx, y - by) <= 16) S[y * SW + x] = 0;
    }
    return { met, at };
  }
  const sun = new THREE.Vector3(...layout.sky.toSun).normalize();
  function withKite(v, at, turn, colour) { // the same picture with a kite painted over it, always in the same light
    const R = new THREE.Matrix4().makeRotationFromEuler(new THREE.Euler(...turn, 'YXZ')), box = [1e9, 1e9, -1e9, -1e9], tris = [];
    for (const [t, cloth] of kiteTriangles) {
      const w = t.map((p) => new THREE.Vector3(...p).applyMatrix4(R)), n = w[1].clone().sub(w[0]).cross(w[2].clone().sub(w[0])).normalize(), lit = 0.55 + 0.45 * Math.abs(n.dot(sun));
      const q = w.map((p) => { const s = project(v.cam, [p.x + at[0], p.y + at[1], p.z + at[2]]); return [s.x * 2, s.y * 2, s.z]; });
      for (const [x, y] of q) { box[0] = Math.min(box[0], x); box[1] = Math.min(box[1], y); box[2] = Math.max(box[2], x); box[3] = Math.max(box[3], y); }
      const c = new THREE.Color(cloth ? colour : '#5a4632').multiplyScalar(lit).convertLinearToSRGB(); tris.push([q, [c.r * 255, c.g * 255, c.b * 255]]);
    }
    const x0 = Math.max(0, Math.floor(box[0] / 4)), y0 = Math.max(0, Math.floor(box[1] / 4)), x1 = Math.min(SW - 1, Math.floor(box[2] / 4)), y1 = Math.min(SH - 1, Math.floor(box[3] / 4));
    const bw = (x1 - x0 + 1) * 4, bh = (y1 - y0 + 1) * 4, z = new Float32Array(bw * bh).fill(1e9), col = new Array(bw * bh);
    for (const [[a, b, c], paint] of tris) {
      const area = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1]); if (Math.abs(area) < 1e-6) continue;
      for (let y = 0; y < bh; y++) for (let x = 0; x < bw; x++) {
        const X = x0 * 4 + x + 0.5, Y = y0 * 4 + y + 0.5, u = ((b[0] - X) * (c[1] - Y) - (c[0] - X) * (b[1] - Y)) / area, w = ((c[0] - X) * (a[1] - Y) - (a[0] - X) * (c[1] - Y)) / area, t = 1 - u - w;
        if (u < 0 || w < 0 || t < 0) continue; const d = u * a[2] + w * b[2] + t * c[2]; if (d < z[y * bw + x]) { z[y * bw + x] = d; col[y * bw + x] = paint; }
      }
    }
    const L = v.lab2.slice(), M = v.mask.slice(), kite = new Uint8Array(SW * SH), bit = new Uint8ClampedArray(16);
    for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) {
      let on = 0; const o = [0, 0, 0];
      for (let k = 0; k < 4; k++) {
        const wx = x * 2 + (k & 1), wy = y * 2 + (k >> 1), s = [0, 0, 0], i = (wy * W + wx) * 4;
        for (let j = 0; j < 4; j++) { const p = col[((wy - y0 * 2) * 2 + (j >> 1)) * bw + (wx - x0 * 2) * 2 + (j & 1)]; if (p) on++; for (let c = 0; c < 3; c++) s[c] += (p ? p[c] : v.px[i + c]) / 4; }
        for (let c = 0; c < 3; c++) bit[k * 4 + c] = s[c];
      }
      if (!on) continue; const l = toLab(bit, 4, 1); for (let k = 0; k < 4; k++) for (let c = 0; c < 3; c++) o[c] += l[k * 3 + c] / 4;
      const q = y * SW + x; for (let c = 0; c < 3; c++) L[q * 3 + c] = o[c]; if (on >= 8) M[q] = kite[q] = 1;
    }
    return { L, M, kite, box: [x0, y0, x1, y1] };
  }
  const chance = (n) => () => { n = (n * 1103515245 + 12345) & 0x7fffffff; return n / 0x7fffffff; };
  function measureEye(v, which) {
    half(v); const inView = deckInView(v);
    const bare = stands(v.lab2, v.mask), plain = glances(bare.S.slice(), [v.deck], 3); out.notes.glances ||= [];
    // kites cross in front of the island, clear of the deck; where depends on the layout alone
    const rnd = chance(layout.seed * 101 + which * 7907 + Math.round((layout.sky.toSun[0] + 2) * 1000)), deckId = ids.indexOf(deck), places = [], isDeck = [];
    for (let i = 0; i < W * H; i += 5) if (v.blk.id[i] === deckId) isDeck.push([i % W, Math.floor(i / W)]);
    for (let k = 0; k < 1200 && places.length < 6; k++) {
      const x = 40 + Math.floor(rnd() * (W - 80)), y = 40 + Math.floor(rnd() * (H - 80)), i = y * W + x, far = 55 + rnd() * 45, turn = [rnd() * 0.5 - 0.25, rnd() * 2 * Math.PI, rnd() * 1.6 - 0.8];
      if (!v.blk.id[i] || v.blk.z[i] < far + 10 || isDeck.some(([a, b]) => Math.hypot(a - x, b - y) < 50)) continue;
      places.push([v.ray.point(i, far), turn]);
    }
    const seen = [];
    for (const [at, turn] of places) { let least = 1; for (const name in kiteColours) {
      const p = withKite(v, at, turn, kiteColours[name]), g = glances(stands(p.L, p.M, bare, p.box).S, [p.kite, v.deck], 4), [e, d] = g.met;
      const E = [1, 0.4, 0.1][e] || 0, D = [1, 0.5, 0.2][d > e ? d - 1 : d] || 0; least = Math.min(least, E * D); if (inView) { enemy.push(E); landing.push(D); } seen.push([name, e, d, g.at.map((a) => a[2]).join('/')]);
    } if (inView) eye.push(least); }
    out.notes.glances.push([which, inView, plain.at, seen]);
  }

  // ---- shapes: can one thing be told from the next? ----
  const shapes = { outline: [], inner: [] };
  function measureShapes(v) {
    half(v); const drawn = (x, y) => { const i = y * 2 * W + x * 2; return v.all[i] < 1e8 && near(v.ray.point(i, v.all[i])); }; // rock may stray from its solid: read each side where the picture agrees
    const id = (x, y) => v.blk.id[y * 2 * W + x * 2], z = (x, y) => v.blk.z[y * 2 * W + x * 2];
    const patch = (x, y, want) => { const o = [0, 0, 0]; let n = 0; for (let b = -1; b <= 1; b++) for (let a = -1; a <= 1; a++) { const X = x + a, Y = y + b; if (X < 0 || Y < 0 || X >= SW || Y >= SH || id(X, Y) !== want || drawn(X, Y) !== want > 0) continue; for (let c = 0; c < 3; c++) o[c] += v.lab2[(Y * SW + X) * 3 + c]; n++; } return n >= 6 ? o.map((q) => q / n) : null; };
    const put = { outline: [], inner: [] };
    for (let y = 5; y < SH - 6; y += 2) for (let x = 5; x < SW - 6; x += 2) for (const [dx, dy] of [[1, 0], [0, 1]]) for (const o of [0, 1]) {
      const X = x + o * dy, Y = y + o * dx; const a = id(X, Y), b = id(X + dx, Y + dy); if (a === b) continue;
      const jump = Math.abs(z(X, Y) - z(X + dx, Y + dy)), ka = ids[a]?.kind, kb = ids[b]?.kind; if (a && b && ka === kb && jump < 5) continue;
      const pa = patch(X - 3 * dx, Y - 3 * dy, a), pb = patch(X + 4 * dx, Y + 4 * dy, b); if (!pa || !pb) continue;
      put[a && b ? 'inner' : 'outline'].push(ramp(Math.hypot(pa[0] - pb[0], pa[1] - pb[1], pa[2] - pb[2]), 5, 25));
    }
    for (const k in put) if (put[k].length > 8) { const a = put[k].sort((p, q) => p - q); shapes[k].push(mean(a.slice(0, Math.ceil(a.length / 2)))); (shapes[k + 'All'] ||= []).push(mean(a)); }
  }

  // ---- lines ----
  const lineScores = [];
  function measureLines(v) {
    for (const l of layout.lines) {
      const len = Math.hypot(...l.from.map((a, k) => a - l.to[k])), n = Math.max(3, Math.round(len / 10)), at = (t) => l.from.map((a, k) => a + (l.to[k] - a) * t);
      const mid = project(v.cam, at(0.5)); if (mid.z < 60 || mid.z > 350) continue;
      const bits = [];
      for (let q = 0; q < n; q++) {
        const pts = [0.1, 0.3, 0.5, 0.7, 0.9].map((u) => project(v.cam, at((q + u) / n)));
        if (pts.some((p) => p.z < 5 || p.x < 14 || p.y < 14 || p.x > W - 14 || p.y > H - 14 || v.blk.z[Math.floor(p.y) * W + Math.floor(p.x)] < p.z - 1)) continue;
        const rad = 3 / (pts[2].z * Math.tan(FOV * Math.PI / 360) * 2 / H) + 1;
        const x0 = Math.floor(Math.min(...pts.map((p) => p.x)) - rad), x1 = Math.ceil(Math.max(...pts.map((p) => p.x)) + rad), y0 = Math.floor(Math.min(...pts.map((p) => p.y)) - rad), y1 = Math.ceil(Math.max(...pts.map((p) => p.y)) + rad);
        const mine = new Set();
        for (let y = Math.max(5, y0); y <= Math.min(H - 6, y1); y++) for (let x = Math.max(5, x0); x <= Math.min(W - 6, x1); x++) {
          const i = y * W + x; if (v.all[i] > 1e8) continue; const p = v.ray.point(i, v.all[i]);
          if (lineDistance(l, ...p) > 2.6) continue; const t = l.from.reduce((s2, a, k) => s2 + (p[k] - a) * (l.to[k] - a), 0) / (len * len); if (t < q / n || t > (q + 1) / n) continue; mine.add(i);
        }
        let sig = 0;
        for (const i of mine) { // against what is right behind and beside it
          const b = [0, 0, 0]; let m = 0; for (let y = -5; y <= 5; y++) for (let x = -5; x <= 5; x++) { const j = i + y * W + x; if (mine.has(j)) continue; for (let c = 0; c < 3; c++) b[c] += v.lab[j * 3 + c]; m++; }
          if (m < 12) { sig += 12; continue; }
          sig += Math.max(0, Math.hypot(v.lab[i * 3] - b[0] / m, v.lab[i * 3 + 1] - b[1] / m, v.lab[i * 3 + 2] - b[2] / m) - 6);
        }
        bits.push(ramp(sig * (mid.z / 130) ** 0.5, 250, 1500));
      }
      if (bits.length < 3) continue; bits.sort((a, b) => a - b); lineScores.push(mean(bits.slice(0, Math.ceil(bits.length / 3)))); (out.notes.lines ||= []).push([Math.round(mid.z), Math.round(lineScores.at(-1) * 100)]);
    }
  }

  let r = layout.seed * 7919 + Math.round((layout.sky.toSun[0] + 2) * 1000); const rnd = () => { r = (r * 1103515245 + 12345) & 0x7fffffff; return r / 0x7fffffff; };

  // ---- where the judges' pictures are taken from ----
  const dir = (a) => [Math.sin(a), 0, Math.cos(a)], add = (p, d, k) => p.map((v, i) => v + d[i] * k);
  const db = Math.atan2(deck.at[0], deck.at[2]), out3 = dir(db), side = dir(db + Math.PI / 2), up = [0, 1, 0];
  const islet = layout.solids.filter((o) => o.kind === 'bridge')[0], ib = Math.atan2(islet.at[0], islet.at[2]); let dd = Math.atan2(Math.sin(ib - db), Math.cos(ib - db)); const sgn = Math.sign(dd);
  const front = dir(shop.turn), sSide = dir(shop.turn + Math.PI / 2), ground = shop.at[1] - shop.size[1] / 2;
  const clearView = (a, b, slackEnd) => { for (let k = 0; k <= 40; k++) { const p = a.map((v, i) => v + (b[i] - v) * k / 40 * slackEnd); if (sdf(...p) < 0.6) return false; } return sdf(...a) > 2.5; };
  let work = null; for (const d of [26, 22, 30, 18]) for (const o of [9, -9, 4, -4, 14, -14]) { const c = add(add(add([shop.at[0], ground, shop.at[2]], front, d), sSide, o), up, 6); if (!work && clearView(c, [shop.at[0], ground + 4, shop.at[2]], 0.62)) work = c; }
  if (!work) work = add(add([shop.at[0], ground, shop.at[2]], front, 24), up, 14);
  const wide = dir(db + sgn * 0.6);
  const pass = () => { const b = db + Math.PI - sgn * (0.35 + rnd() * 0.3), d = dir(b); for (let h = 15 + rnd() * 5; ; h += 3) { const p = add(d.map((v) => v * (main + 28)), up, h); if (sdf(...p) > 14) return p; } }; // close by, on the side away from the deck
  const shots = [
    [add(wide.map((v) => v * (192 + rnd() * 20)), up, 50 + rnd() * 12), [0, -6, 0]],
    [add(add(out3.map((v) => v * (main + 85)), side, -sgn * 26), up, 24), [0, 6, 0]],
    [add(add(add(deck.at, out3, 36), up, 12), side, sgn * 9), add([0, 4, 0], out3, 5)],
    [work, [shop.at[0], ground + 3.5, shop.at[2]]],
    [pass(), [0, 4, 0]],
  ];

  // ---- the measured flight around the place ----
  const flights = []; const n = 9;
  for (let i = 0; i < n; i++) {
    const kind = i % 3, dist = [130, 200, 300][kind] * (0.92 + rnd() * 0.16), bearing = (i * 80 + rnd() * 24) * Math.PI / 180, y = [[14, 40, 65], [20, 60, 100], [25, 75, 120]][kind][Math.floor(i / 3)] + rnd() * 10, aim = [rnd() * 40 - 20, 2 + rnd() * 12, rnd() * 40 - 20];
    const from = (b) => { for (let h = y; ; h += 8) { const p = [Math.sin(b) * dist, h, Math.cos(b) * dist]; if (sdf(...p) > 18) return p; } };
    flights.push({ kind, cam: camera(from(bearing), aim), from, bearing });
  }
  // one of the near ones is turned until the elder's house and three others are in plain view; judges see it too
  const elder = ids.indexOf(layout.solids[layout.people.elder]); let marks = null;
  { const f = flights[3], spot = (cam, id) => { const o = ids[id], p = project(cam, [o.at[0], o.at[1] + o.size[1] / 2 + 3.5, o.at[2]]); return [id, p.x * 2, PH - p.y * 2]; }; let best = null;
    for (let k = 0; k < 24; k++) {
      const b = f.bearing + (k % 2 ? 1 : -1) * Math.ceil(k / 2) * Math.PI / 12, cam = camera(f.from(b), [0, 8, 0]), blk = blockOf(cam), count = new Map(), show = [];
      for (let i = 0; i < W * H; i += 2) if (ids[blk.id[i]]?.kind === 'house') count.set(blk.id[i], (count.get(blk.id[i]) || 0) + 2);
      for (const [id] of [[elder], ...[...count].filter(([id]) => id !== elder).sort((p, q) => q[1] - p[1])]) { const p = spot(cam, id); if (show.length < 4 && show.every((q) => Math.hypot(p[1] - q[1], p[2] - q[2]) > 45)) show.push(p); }
      const least = show.length < 4 ? 0 : Math.min(...show.map((p) => count.get(p[0]) || 0));
      if (!best || least > best.least) best = { least, cam, show };
      if (least >= 450) break;
    }
    f.cam = best.cam; marks = best.show.sort((p, q) => p[1] - q[1]); out.elder = { answer: 'abcd'[marks.findIndex((m) => m[0] === elder)], least: best.least }; }
  const drawMarks = (g) => marks.forEach(([, x, y], k) => { g.fillStyle = '#fff'; g.strokeStyle = '#000'; g.lineWidth = 1.5; g.beginPath(); g.moveTo(x, y + 9); g.lineTo(x, y + 22); g.stroke(); g.beginPath(); g.arc(x, y, 9, 0, 7); g.fill(); g.stroke(); g.fillStyle = '#000'; g.font = 'bold 13px sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText('abcd'[k], x, y + 0.5); });

  // ---- all pictures, measured and judged alike, in a mixed order at mixed times ----
  const jobs = [...flights, ...shots.map(([p, q], i) => ({ shot: i, cam: camera(p, q) })).filter((j) => (opts.close ? j.shot < 4 : j.shot === 1 || j.shot === 4))];
  for (const j of jobs) j.seconds = Math.round((3 + rnd() * 50) * 10) / 10;
  const order = [...jobs]; for (let i = order.length - 1; i > 0; i--) { const k = Math.floor(rnd() * (i + 1)); [order[i], order[k]] = [order[k], order[i]]; }
  const again = order.slice(0, 6).filter((j) => j.shot === undefined || j.shot < 2).slice(0, 3).map((j) => ({ again: j, cam: j.cam, seconds: j.seconds })); // three early pictures, taken once more later on
  again.forEach((j, i) => order.splice(9 + i * 2, 0, j));
  const coarse = (px) => { const o = new Float32Array(40 * 22 * 3); const L = toLab(px, W, H); for (let y = 0; y < 352; y++) for (let x = 0; x < W; x++) for (let c = 0; c < 3; c++) o[(Math.floor(y / 16) * 40 + Math.floor(x / 16)) * 3 + c] += L[(y * W + x) * 3 + c] / 256; return o; };
  const same = new Set(again.map((j) => j.again));
  out.pictures = []; if (opts.frames) out.frames = [];
  for (const j of order) {
    const raw = shoot(j.cam, j.seconds), px = halve(raw);
    if (j.again || same.has(j)) j.coarse = coarse(px);
    if (j.again) continue;
    if (j.shot !== undefined) { if (opts.pictures) out.pictures[j.shot] = jpeg(raw, PW, PH); if (j.shot >= 2) measureTruth(full(j.cam, px, j.shot === 2, true)); continue; }
    if (j === flights[3] && opts.pictures && opts.close) out.pictures[4] = jpeg(raw, PW, PH, drawMarks);
    const which = flights.indexOf(j), v = full(j.cam, px, j.kind < 1 && which !== 3, j.kind < 1); measureEye(v, which);
    if (opts.frames) out.frames[which] = jpeg(px, W, H, (g) => out.notes.glances.at(-1)[2].forEach(([x, y], k) => { g.strokeStyle = ['#0f0', '#ff0', '#f0f'][k]; g.beginPath(); g.arc(x * 2, y * 2, 14, 0, 7); g.stroke(); }));
    if (j.kind < 1) measureTruth(v); if (j.kind < 2) measureShapes(v); measureLines(v);
  }
  // the same camera at the same second must show the same place
  out.changed = again.map((j) => { let s = 0; const a = j.coarse, b = j.again.coarse; for (let i = 0; i < a.length; i += 3) s += Math.hypot(a[i] - b[i], a[i + 1] - b[i + 1], a[i + 2] - b[i + 2]); return s / (a.length / 3); });

  // ---- lanes ----
  out.lanes = layout.lanes.map((l) => {
    let area = 0; const len = Math.hypot(...l.from.map((a, k) => a - l.to[k]));
    for (const [a, b] of [[l.from, l.to], [l.to, l.from]]) {
      const cam = camera(a, b); update(8, cam); const cc = clearWas(); const z = depthOf(false, cam); renderer.setClearColor(cc[0], cc[1]); const ray = rays(cam); let m2 = 0;
      for (let i = 0; i < W * H; i++) { if (z[i] > len * 1.05) continue; const p = ray.point(i, z[i]); const t = a.reduce((q, c, k) => q + (p[k] - c) * (b[k] - c), 0) / (len * len); if (t < 0.02 || t > 0.98) continue; if (Math.hypot(...a.map((c, k) => p[k] - c - (b[k] - c) * t)) < l.radius * 0.9) m2 += (z[i] * 2 * Math.tan(FOV * Math.PI / 360) / H) ** 2; }
      area = Math.max(area, m2);
    }
    return { name: l.name, blocked: area > 1.5, area };
  });

  const ws = layout.sky.windBlowsToward, e3 = camera(...shots[1]).matrixWorld.elements;
  out.wind = { right: ws[0] * e3[0] + ws[2] * e3[2], away: -(ws[0] * e3[8] + ws[2] * e3[10]) };

  out.worst = worst; out.truth = truth; out.landing = landing; out.enemy = enemy; out.eye = eye; out.lines = lineScores; out.shapes = shapes;
  return out;
}
