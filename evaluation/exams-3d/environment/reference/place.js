import * as THREE from 'three';
import { solidDistance } from './solids.js';

const TAU = Math.PI * 2, V = (x, y, z) => new THREE.Vector3(x, y, z), C = (h) => new THREE.Color(h);
const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x)), lerp = (a, b, t) => a + (b - a) * t, sm = (a, b, x) => { const t = clamp((x - a) / (b - a)); return t * t * (3 - 2 * t); };
const h3 = (x, y, z) => { let n = Math.imul(x, 374761393) + Math.imul(y, 668265263) + Math.imul(z, 2147483647 ^ 0x5bd1e995) | 0; n = Math.imul(n ^ (n >>> 13), 1274126177); return ((n ^ (n >>> 16)) >>> 0) / 4294967296; };
function noise(x, y, z) { const X = Math.floor(x), Y = Math.floor(y), Z = Math.floor(z), f = (t) => t * t * (3 - 2 * t), u = f(x - X), v = f(y - Y), w = f(z - Z); let s = 0; for (let i = 0; i < 8; i++) s += h3(X + (i & 1), Y + ((i >> 1) & 1), Z + (i >> 2)) * (i & 1 ? u : 1 - u) * (i & 2 ? v : 1 - v) * (i & 4 ? w : 1 - w); return s; }
const fbm = (x, y, z) => noise(x, y, z) * 0.55 + noise(x * 2.1, y * 2.1, z * 2.1) * 0.3 + noise(x * 4.3, y * 4.3, z * 4.3) * 0.15;

class Batch {
  constructor() { this.p = []; this.n = []; this.c = []; this.w = []; }
  put(g, m, col, sway = 0) {
    g = g.index ? g.toNonIndexed() : g; const p = g.attributes.position, n = g.attributes.normal, a = V(), b = V(), nm = new THREE.Matrix3().getNormalMatrix(m), k = new THREE.Color();
    for (let i = 0; i < p.count; i++) { a.fromBufferAttribute(p, i); const l = a.clone(); a.applyMatrix4(m); b.fromBufferAttribute(n, i).applyMatrix3(nm).normalize(); this.p.push(a.x, a.y, a.z); this.n.push(b.x, b.y, b.z); if (typeof col === 'function') k.copy(col(a, b, l)); else k.copy(col); this.c.push(k.r, k.g, k.b); this.w.push(typeof sway === 'function' ? sway(l) : sway); }
  }
  mesh(mat, soft, cast = true) { const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(this.p, 3)); g.setAttribute('normal', new THREE.Float32BufferAttribute(this.n, 3)); g.setAttribute('color', new THREE.Float32BufferAttribute(this.c, 3)); g.setAttribute('sway', new THREE.Float32BufferAttribute(this.w, 1)); const m = new THREE.Mesh(g, mat); m.castShadow = cast; m.receiveShadow = true; m.userData.soft = !!soft; return m; }
}
const BOX = new THREE.BoxGeometry(1, 1, 1).toNonIndexed(), CYL = new THREE.CylinderGeometry(1, 1, 1, 8).toNonIndexed(), CONE = new THREE.ConeGeometry(1, 1, 7).toNonIndexed(), BALL = new THREE.IcosahedronGeometry(1, 1), BLOB = (() => { const g = new THREE.IcosahedronGeometry(1, 1), p = g.attributes.position; g.setAttribute('normal', p.clone()); return g; })();
const PRISM = (() => { const g = new THREE.BufferGeometry(); const a = [-0.5, 0, 0.5], b = [0.5, 0, 0.5], c = [0, 1, 0.5], d = [-0.5, 0, -0.5], e = [0.5, 0, -0.5], f = [0, 1, -0.5]; g.setAttribute('position', new THREE.Float32BufferAttribute([a, b, c, e, d, f, b, e, f, b, f, c, d, a, c, d, c, f].flat(), 3)); g.computeVertexNormals(); return g; })();

export async function build({ renderer, layout }) {
  let sd = layout.seed * 48271 % 2147483647; const R = () => ((sd = (sd * 16807) % 2147483647) / 2147483647), U = (a, b) => a + (b - a) * R(), pick = (a) => a[Math.floor(R() * a.length)];
  const { weather, toSun, windBlowsToward: wind, windSpeed } = layout.sky, storm = weather === 'storm', haze = weather === 'haze', low = toSun[1] < 0.5;
  const { trade, fortune } = layout.people, poor = fortune === 'failing';
  const scene = new THREE.Scene(), W = V(...wind), sunDir = V(...toSun);

  // ---- light and air ----
  const air = storm ? { top: 0x27343f, mid: 0x566875, hor: 0x8d9ca0, fog: 0x7f8f96, d: 0.00115 } : haze ? { top: 0x8fa3ad, mid: 0xc9b795, hor: 0xf0cf98, fog: 0xdcc196, d: 0.00135 } : { top: 0x1f5fae, mid: 0x66a8dc, hor: low ? 0xf6d7a8 : 0xcfe6f2, fog: low ? 0xb9cbd8 : 0xaecde2, d: 0.00055 };
  renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.toneMappingExposure = storm ? 1.25 : 1.05;
  renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFShadowMap;
  scene.fog = new THREE.FogExp2(air.fog, air.d);
  scene.add(new THREE.HemisphereLight(storm ? 0xa9bccb : haze ? 0xc3cde0 : 0x9cc4ee, storm ? 0x59605a : 0xa08a68, storm ? 2.6 : haze ? 2.0 : 1.9));
  const sun = new THREE.DirectionalLight(storm ? 0xe4e8dc : low ? 0xffc27a : 0xfff0d2, storm ? 1.5 : haze ? 4.4 : low ? 4.4 : 3.9);
  sun.position.copy(sunDir).multiplyScalar(320); sun.castShadow = true; sun.shadow.mapSize.set(2048, 2048); Object.assign(sun.shadow.camera, { left: -150, right: 150, top: 110, bottom: -110, near: 10, far: 700 }); sun.shadow.normalBias = 0.8; sun.shadow.bias = -0.0006; sun.shadow.radius = 3; scene.add(sun);

  const clock = { value: 0 };
  const skyMat = new THREE.ShaderMaterial({ side: THREE.BackSide, depthWrite: false, fog: false, uniforms: { a: { value: C(air.top) }, b: { value: C(air.mid) }, c: { value: C(air.hor) }, s: { value: sunDir }, k: { value: storm ? 0 : haze ? 0.8 : 1 }, st: { value: storm ? 1 : 0 }, w: { value: W }, t: clock },
    vertexShader: 'varying vec3 d;void main(){d=position;gl_Position=projectionMatrix*vec4(mat3(modelViewMatrix)*position,1.);}',
    fragmentShader: `varying vec3 d;uniform vec3 a,b,c,s,w;uniform float k,st,t;
      float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5);}float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
      float fb(vec2 p){float s=0.,m=.5;for(int i=0;i<5;i++){s+=m*n(p);p=p*2.03+7.;m*=.5;}return s;}
      void main(){vec3 v=normalize(d);float y=max(v.y,0.);vec3 q=mix(c,b,smoothstep(0.,.22,y));q=mix(q,a,smoothstep(.15,.8,y));
      vec2 u=v.xz/(v.y+.18);vec2 al=vec2(dot(u,w.xz),dot(u,vec2(-w.z,w.x)));float f=fb(al*vec2(.8,2.2)+vec2(-t*.02,0.));
      float cl=smoothstep(st>.5?.28:.52,st>.5?.72:.8,f)*smoothstep(.02,.16,v.y);q=mix(q,st>.5?mix(a*.75,c*1.05,fb(al*2.+3.)):vec3(1.,.97,.92)*1.05,cl*(st>.5?.9:.55*k));
      float m=max(dot(v,s),0.);q+=k*vec3(1.,.75,.45)*(pow(m,8.)*.25+pow(m,120.)*.6+smoothstep(.9994,.9998,m)*6.);q=mix(q,c,smoothstep(.03,-.12,v.y));gl_FragColor=vec4(q,1.);
      #include <tonemapping_fragment>
      #include <colorspace_fragment>
      }` });
  const sky = new THREE.Mesh(new THREE.SphereGeometry(4000, 32, 20), skyMat); sky.frustumCulled = false; sky.renderOrder = -5; scene.add(sky);

  // ---- materials: one for everything hard, one for cloth and leaves ----
  const grain = `float gh(vec3 p){return fract(sin(dot(p,vec3(12.9,78.2,37.7)))*43758.5);}float gn(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(mix(gh(i),gh(i+vec3(1,0,0)),f.x),mix(gh(i+vec3(0,1,0)),gh(i+vec3(1,1,0)),f.x),f.y),mix(mix(gh(i+vec3(0,0,1)),gh(i+vec3(1,0,1)),f.x),mix(gh(i+vec3(0,1,1)),gh(i+vec3(1,1,1)),f.x),f.y),f.z);}`;
  const mat = (sway, o = {}) => { const m = new THREE.MeshStandardMaterial({ vertexColors: true, roughness: storm ? 0.7 : 0.92, ...o }); m.onBeforeCompile = (s) => { s.uniforms.clock = clock; s.uniforms.wd = { value: W.clone().multiplyScalar(windSpeed / 10) };
    s.vertexShader = 'varying vec3 vW;attribute float sway;uniform float clock;uniform vec3 wd;\n' + s.vertexShader.replace('#include <begin_vertex>', `#include <begin_vertex>\n${sway ? 'float ph=dot(position,vec3(.35,.2,.3));transformed+=sway*(wd*(.75+.25*sin(clock*3.+ph))+vec3(-wd.z,.35,wd.x)*.35*sin(clock*5.-ph*2.4));' : ''}\nvW=transformed;`);
    s.fragmentShader = 'varying vec3 vW;\n' + grain + '\n' + s.fragmentShader.replace('#include <color_fragment>', '#include <color_fragment>\nfloat fd=1.-smoothstep(60.,220.,length(vViewPosition));float g1=gn(vW*vec3(.35,1.3,.35)),g2=gn(vW*vec3(2.2,6.,2.2));diffuseColor.rgb*=.84+.26*g1+(.26*g2-.13)*fd;'); }; m.customProgramCacheKey = () => 'g' + sway; return m; };
  const hardMat = mat(false, { side: THREE.DoubleSide, shadowSide: THREE.FrontSide }), softMat = mat(true, { side: THREE.DoubleSide });
  const hard = new Batch(), soft = new Batch(), rockB = new Batch(), glow = new Batch(), shrub = new Batch();
  const M = (x, y, z, turn = 0, sx = 1, sy = 1, sz = 1) => new THREE.Matrix4().compose(V(x, y, z), new THREE.Quaternion().setFromAxisAngle(V(0, 1, 0), turn), V(sx, sy, sz));
  const at = (s) => { const m = M(...s.at, s.turn || 0); return (x, y, z, sx, sy, sz, rx = 0, ry = 0, rz = 0) => m.clone().multiply(new THREE.Matrix4().compose(V(x, y, z), new THREE.Quaternion().setFromEuler(new THREE.Euler(rx, ry, rz)), V(sx, sy, sz))); };
  const beam = (b, p, q, r, col) => { const d = q.clone().sub(p); b.put(CYL, new THREE.Matrix4().compose(p.clone().add(q).multiplyScalar(0.5), new THREE.Quaternion().setFromUnitVectors(V(0, 1, 0), d.clone().normalize()), V(r, d.length(), r)), col); };
  const vary = (c, a = 0.1) => c.clone().multiplyScalar(U(1 - a, 1 + a));

  const S = layout.solids, rocks = S.filter((s) => s.kind === 'rock'), houses = S.filter((s) => s.kind === 'house'), shop = S.find((s) => s.kind === 'workshop'), deck = S.find((s) => s.kind === 'deck'), tower = S.find((s) => s.kind === 'tower'), bridge = S.find((s) => s.kind === 'bridge'), masts = S.filter((s) => s.kind === 'mast');
  const topOf = (s) => s.at[1] + (s.height || s.size[1]) / 2, built = S.filter((s) => s.kind !== 'rock');
  const fwd = (s) => V(Math.sin(s.turn), 0, Math.cos(s.turn)), sideOf = (s) => V(Math.cos(s.turn), 0, -Math.sin(s.turn)), P = (s) => V(...s.at);
  const ground = (x, z) => { let y = -999; for (const r of rocks) if (Math.hypot(x - r.at[0], z - r.at[2]) < r.top - 1) y = Math.max(y, topOf(r)); return y; };
  const laneClear = (x, y, z, r = 1.5) => layout.lanes.every((l) => { const a = V(...l.from), b = V(...l.to).sub(a), t = clamp(V(x, y, z).sub(a).dot(b) / b.lengthSq()); return V(x, y, z).distanceTo(a.addScaledVector(b, t)) > l.radius + r; });
  // paths join deck, workshop, bridge and houses
  const hub = P(deck).addScaledVector(fwd(deck), -34).setY(0), paths = [[P(deck), hub], [hub, P(shop).addScaledVector(fwd(shop), 9)], [hub, P(bridge)]];
  for (const h of houses) if (h.at[1] < 8) paths.push([hub, P(h).addScaledVector(fwd(h), 5)]);
  const pathD = (x, z) => { let d = 99; for (const [a, b] of paths) { const ux = b.x - a.x, uz = b.z - a.z, t = clamp(((x - a.x) * ux + (z - a.z) * uz) / (ux * ux + uz * uz)); d = Math.min(d, Math.hypot(x - a.x - ux * t, z - a.z - uz * t)); } return d; };

  // ---- rock ----
  const grassA = C(poor ? 0x9a9150 : 0x86a04c), grassB = C(poor ? 0x7a7a44 : 0x678542), dirt = C(poor ? 0x9a8562 : 0xb0946a), cliffs = [0x5b5049, 0x77685a, 0x4a4543, 0x8b7a66].map(C), moss = C(0x5d6d3c), stones = [0x5a4438, 0x9c8c74, 0xb7a184, 0x8a6a52].map(C);
  const shopP = P(shop).addScaledVector(fwd(shop), 13), flowers = [0xc7a23d, 0x9a6fa8, 0xd0c3b0].map(C);
  rocks.forEach((s, ri) => {
    const seg = Math.round(clamp(s.top * 1.7, 40, 92)), rings = 16, T = topOf(s), g = new THREE.BufferGeometry(), pos = [], idx = [];
    const inner = Math.round(clamp(s.top / 2.2, 8, 24));
    const rad = (a, v) => { const y = T - v * s.height, r = lerp(s.top, s.bottom, v), nx = Math.sin(a), nz = Math.cos(a), k = sm(0, 0.12, v); const layer = Math.floor(y / 5 + noise(nx * 3 + ri, 0, nz * 3) * 2); return r + k * ((fbm(nx * 4 + ri * 7, y * 0.05, nz * 4) - 0.5) * 11 + (h3(layer, ri, 5) - 0.5) * 3.2); };
    for (let i = 0; i <= inner; i++) for (let j = 0; j < seg; j++) { const a = j / seg * TAU, r = (i / inner) * (s.top + (noise(Math.sin(a) * 5 + ri, 1, Math.cos(a) * 5) - 0.5) * 2.4); pos.push(s.at[0] + Math.sin(a) * r, T + 0.05 - (i === inner ? 0.5 : 0), s.at[2] + Math.cos(a) * r); }
    for (let i = 1; i <= rings; i++) for (let j = 0; j < seg; j++) { const a = j / seg * TAU, v = i / rings, r = Math.max(1, rad(a, v)); pos.push(s.at[0] + Math.sin(a) * r, T - v * s.height + (i === rings ? (noise(j * 0.8, ri, 3) - 0.6) * 4 : (noise(Math.sin(a) * 6, i, Math.cos(a) * 6) - 0.5) * 1.6), s.at[2] + Math.cos(a) * r); }
    const tip = pos.length / 3; pos.push(s.at[0], T - s.height - 4.6, s.at[2]); const row = inner + rings;
    for (let i = 0; i < row; i++) for (let j = 0; j < seg; j++) { const a = i * seg + j, b = i * seg + (j + 1) % seg, c = a + seg, d = b + seg; if (i) idx.push(a, c, b, b, c, d); else idx.push(a, c, d); }
    for (let j = 0; j < seg; j++) idx.push(row * seg + j, tip, row * seg + (j + 1) % seg);
    g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setIndex(idx); const f = g.toNonIndexed(); f.computeVertexNormals();
    const k = new THREE.Color(), raised = T > 5;
    rockB.put(f, new THREE.Matrix4(), (p, n) => {
      if (n.y > 0.75 && p.y > T - 1.2) { k.copy(grassA).lerp(grassB, sm(0.35, 0.65, fbm(p.x * 0.06, 0, p.z * 0.06)));
        if (Math.abs(T) < 1) { const d = pathD(p.x, p.z) + (noise(p.x * 0.5, 0, p.z * 0.5) - 0.5) * 2; k.lerp(dirt, 1 - sm(1.4, 3.2, d)); k.lerp(dirt, 0.8 * (1 - sm(8, 13, Math.hypot(p.x - shopP.x, p.z - shopP.z)))); }
        if (trade === 'beekeepers') { const q = fbm(p.x * 0.09 + 9, 3, p.z * 0.09); if (q > 0.52) k.lerp(flowers[Math.floor(noise(p.x * 0.07, 9, p.z * 0.07) * 2.99)], poor ? 0.3 : 0.55); }
        return k; }
      const y = p.y + (noise(p.x * 0.08, 0, p.z * 0.08) - 0.5) * 9, b = Math.floor(y / 4.2); k.copy(cliffs[Math.floor(h3(b, 3, 7) * 3.99)]); k.lerp(stones[raised ? 2 : ri === 0 ? 0 : ri === rocks.length - 1 ? 3 : 1], 0.62).multiplyScalar((ri === 0 ? 0.8 : raised ? 1.2 : 1.12) * (1 - 0.25 * sm(-10, -60, p.y)));
      if (n.y > 0.42) k.lerp(moss, 0.6); return k; });
  });

  // ---- houses ----
  const thatch = C(poor ? 0x8f8160 : 0xc49a55); const wallC = (poor ? [0xb5a98f, 0xa89f8c, 0xbcab88] : [0xc9ae84, 0xbda07c, 0xc4b190]).map(C), roofC = (poor ? [0x474c52, 0x54504a, 0x3f474c] : [0x35566c, 0x3f5f68, 0x2f4a66]).map(C), wood = C(0x5d452f), woodD = C(0x3f3126), lamp = C(0xffb65c), dark = C(0x1d1b1a), sail = C(0xb9ab90);
  const lit = storm || low || haze; let hi = 0, rn = 0;
  const house = (s, big) => {
    const [w, h, d] = s.size, m = at(s), rh = Math.min(h * 0.36, 3.2), wh = h - rh, b0 = -h / 2, wc = pick(wallC), rc = !big && (++rn % 3 === 0) ? thatch : pick(roofC), empty = poor && !big && hi++ % 2 === 0;
    hard.put(BOX, m(0, b0 + 0.5, 0, w * 0.97, 1.3, d * 0.97), vary(C(0x6f685f)));
    hard.put(BOX, m(0, b0 + wh / 2, 0, w * 0.9, wh, d * 0.9), (p, n, l) => wc.clone().multiplyScalar(l.y < 0 ? 0.72 : 1));
    hard.put(PRISM, m(0, b0 + wh, 0, w * 0.9, rh * 0.92, d * 0.9), wc);
    for (const e of [-1, 1]) { const run = Math.hypot(w / 2 + 0.35, rh), an = Math.atan2(rh, w / 2 + 0.35), rows = big ? 7 : 5, cols = big ? 5 : 4;
      for (let i = 0; i < rows; i++) for (let j = 0; j < cols; j++) { if (empty && h3(i, j, hi * 3 + e) < 0.28) continue; const t = (i + 0.5) / rows; hard.put(BOX, m(e * (w / 2 + 0.35) * (1 - t), b0 + wh + rh * t - 0.05 + 0.14, ((j + 0.5) / cols - 0.5) * (d + 0.7), run / rows * 1.12, 0.2, (d + 0.7) / cols * 1.0, 0, 0, -e * (an + 0.03) ), vary(rc, 0.16)); }
      for (const z of [-1, 1]) hard.put(BOX, m(e * w * 0.45, b0 + wh / 2, z * d * 0.45, 0.4, wh, 0.4), wood); }
    hard.put(BOX, m(0, b0 + h - 0.05, 0, 0.45, 0.35, d + 0.9), woodD);
    for (const z of [-1, 1]) { hard.put(BOX, m(0, b0 + wh, z * d * 0.455, w * 0.92, 0.35, 0.35), wood); if ((big && z < 0) || (!big && h > 8)) hard.put(BOX, m(0, b0 + wh * 0.52, z * d * 0.455, w * 0.92, 0.3, 0.3), wood); }
    hard.put(BOX, m(big ? 0 : w * 0.16, b0 + (big ? 2.3 : 1.35), d * 0.455, big ? 5.2 : 1.5, big ? 4.6 : 2.6, 0.25), big ? dark : woodD);
    if (big) for (const e of [-1, 1]) hard.put(BOX, m(e * 3.9, b0 + 2.3, d * 0.5 + 0.5, 2.5, 4.4, 0.2, 0, e * -0.7), vary(wood));
    const win = (x, y, z, ry) => { const on = lit && !empty && R() < (poor ? 0.45 : 0.85); (on ? glow : hard).put(BOX, m(x, y, z, 1.1, 1.3, 0.22, 0, ry), on ? lamp : dark); if (empty) for (const q of [-0.35, 0.4]) hard.put(BOX, m(x, y + q, z + (ry ? 0 : 0.18 * Math.sign(z)), 1.7, 0.28, 0.2, 0, ry, q * 0.6), sail); else for (const q of [-0.95, 0.95]) hard.put(BOX, m(x + (ry ? 0 : q), y, z + (ry ? q : 0), 0.6, 1.5, 0.26, 0, ry), C(poor ? 0x5f6a66 : 0x4f7a78)); };
    const floors = h > 8 ? [2.1, 4.8] : [2.2]; for (const f of floors) { for (const z of [-1, 1]) for (const x of big ? [-7.4, 7.4] : [-w * 0.24]) win(x, b0 + f, z * d * 0.455, 0); for (const e of [-1, 1]) win(e * w * 0.455, b0 + f, 0, Math.PI / 2); }
    if (!big) { hard.put(BOX, m(w * 0.22, b0 + h - 0.5, -d * 0.2, 0.9, 2.4, 0.9), vary(C(0x7a6a5e))); if (!empty) smoke(P(s).add(V(0, h / 2 + 1, 0)), 0.55, 9); }
    if (empty) for (let i = 0; i < 7; i++) soft.put(BALL, m(U(-w / 2, w / 2), b0 + U(0, 1.4), d * 0.5 + U(0, 0.8), U(0.6, 1.3), U(0.5, 1.2), U(0.5, 1)), vary(grassB, 0.25), 0.05);
    else if (!poor) { for (let i = 0; i < 3; i++) hard.put(BOX, m(U(-w * 0.4, 0), b0 + 0.5, d * 0.5 + 0.5, U(0.7, 1), U(0.7, 1), 0.8, 0, U(0, 1)), vary(wood, 0.3)); }
  };
  // smoke: soft puffs carried by the wind
  const puffs = []; const smoke = (p, size, n) => { for (let i = 0; i < n; i++) { const t = (i + R() * 0.6) / n; puffs.push([p.clone().addScaledVector(W, t * t * windSpeed * 2.4 * size + t * 4).add(V(U(-1, 1) * t * 1.4, t * lerp(16, 7, clamp(windSpeed / 20)) * size + 0.4, U(-1, 1) * t * 1.4)), (0.6 + t * 3) * size, t]); } };
  houses.forEach((h) => house(h, false)); house(shop, true);

  // ---- deck: the brightest, plainest thing on the island ----
  const dm = at(deck), [dw, dh, dl] = deck.size, dt = dh / 2, pale = C(0xf7ecd2), red = C(0xc8311f);
  for (let i = 0; i < 24; i++) hard.put(BOX, dm(0, 0, ((i + 0.5) / 24 - 0.5) * dl, dw, dh * 0.9, dl / 24 * 0.95), vary(poor && h3(i, 1, 1) < 0.25 ? C(0xcdbf9f) : pale, 0.05));
  for (const e of [-1, 1]) { hard.put(BOX, dm(e * (dw / 2 - 0.7), 0.12, 0, 1.6, dh, dl), red); hard.put(BOX, dm(0, 0.12, e * (dl / 2 - 0.7), dw, dh, 1.6), red); for (const z of [-0.3, 0.02, 0.34]) { const a = V(e * dw * 0.45, -dt, z * dl).applyMatrix4(M(...deck.at, deck.turn)); beam(hard, a, a.clone().add(fwd(deck).multiplyScalar(-1.5)).add(V(0, -1.4, 0)), 0.35, wood); } }
  hard.put(new THREE.RingGeometry(3.1, 4.3, 28), dm(0, dt + 0.14, 1, 1, 1, 1, -Math.PI / 2), red);
  const cloth = (o, u, v, w, h, col, nx = 5, ny = 4, k = 1) => { // a sheet from o along u (fixed edge) hanging along v
    const g = new THREE.PlaneGeometry(1, 1, nx, ny), m = new THREE.Matrix4().makeBasis(u.clone().multiplyScalar(w), v.clone().multiplyScalar(-h), u.clone().cross(v).normalize()).setPosition(o); g.translate(0.5, -0.5, 0); soft.put(g, m, col, (l) => -l.y * h * 0.16 * k); };
  const flagpole = (p, h, col, w = 3.6, fh = 2) => { beam(hard, p, p.clone().add(V(0, h, 0)), 0.16, woodD); const g = new THREE.PlaneGeometry(1, 1, 7, 1); g.translate(0.5, 0, 0); const up = V(0, 1, 0); soft.put(g, new THREE.Matrix4().makeBasis(W.clone().multiplyScalar(w), up.multiplyScalar(fh), V(-W.z, 0, W.x)).setPosition(p.clone().add(V(0, h - fh / 2, 0))), typeof col === 'function' ? col : col, (l) => l.x * 0.12); };
  for (const e of [-1, 1]) for (const z of [-0.47, 0.0, 0.47]) { const p = V(e * (dw / 2 - 0.4), dt, z * dl).applyMatrix4(M(...deck.at, deck.turn)); if (z < 0.4) flagpole(p, z < -0.4 ? 9 : 4.4, red, z < -0.4 ? 6 : 3.2, z < -0.4 ? 3.4 : 1.7); glow.put(BALL, M(p.x, p.y + 1.1, p.z, 0, 0.55, 0.65, 0.55), C(0xffd890)); }

  // ---- tower, bridge, masts, lines ----
  { const h = tower.height, b = tower.at[1] - h / 2, stone = [0x857b6d, 0x746b60, 0x91866f].map(C); for (let i = 0; i < 10; i++) { const t = (i + 0.5) / 10, r = lerp(tower.bottom, tower.top, t); hard.put(new THREE.CylinderGeometry(r - 0.1, r + 0.12, h * 0.8 / 10, 14), M(tower.at[0], b + t * h * 0.8, tower.at[2]), vary(stone[i % 3], 0.07)); }
    hard.put(new THREE.CylinderGeometry(tower.top + 1, tower.top + 0.2, 0.9, 14), M(tower.at[0], b + h * 0.8, tower.at[2]), wood); for (let i = 0; i < 7; i++) { const a = i / 7 * TAU; beam(hard, V(tower.at[0] + Math.sin(a) * tower.top, b + h * 0.8, tower.at[2] + Math.cos(a) * tower.top), V(tower.at[0] + Math.sin(a) * tower.top, b + h * 0.93, tower.at[2] + Math.cos(a) * tower.top), 0.25, woodD); }
    glow.put(BALL, M(tower.at[0], b + h * 0.86, tower.at[2], 0, 1.5, 1.4, 1.5), C(storm ? 0xffc56a : 0xd99a4a)); hard.put(new THREE.ConeGeometry(tower.top + 1.2, 3.4, 14), M(tower.at[0], b + h + 0.2, tower.at[2]), vary(roofC[0])); flagpole(V(tower.at[0], b + h + 1.5, tower.at[2]), 5.5, sail, 6, 2.2); }
  { const m = at(bridge), [w, h, l] = bridge.size, n = Math.round(l / 1.1); for (let i = 0; i < n; i++) if (!(poor && h3(i, 9, 9) < 0.07)) hard.put(BOX, m(0, h * 0.2, ((i + 0.5) / n - 0.5) * l, w, 0.4, l / n * 0.86), vary(C(0x86694a), 0.18)); hard.put(BOX, m(0, -h * 0.2, 0, w * 0.6, h * 0.5, l), woodD); for (const e of [-1, 1]) { hard.put(BOX, m(e * w * 0.48, h / 2 + 1, 0, 0.14, 0.14, l), sail); for (let i = 0; i <= n; i += 5) hard.put(BOX, m(e * w * 0.48, h / 2 + 0.5, (i / n - 0.5) * l, 0.2, 1.1, 0.2), wood); } }
  for (const s of masts) { const b = s.at[1] - s.height / 2; beam(hard, V(s.at[0], b, s.at[2]), V(s.at[0], b + s.height, s.at[2]), 0.42, woodD); for (let i = 1; i < 5; i += 2) hard.put(CYL, M(s.at[0], b + s.height * (0.45 + i * 0.1), s.at[2], 0, 0.55, s.height * 0.08, 0.55), pale); }
  const crim = C(0x1d3a5c), cream = C(0xfff4dc);
  for (const l of layout.lines) { const a = V(...l.from), b = V(...l.to), L = a.distanceTo(b); beam(hard, a, b, 0.14, woodD); const n = Math.round(L / 3), u = b.clone().sub(a).normalize(); for (let i = 0; i < n; i++) { const p = a.clone().lerp(b, (i + 0.5) / n); if (p.distanceTo(a) < 3 || p.distanceTo(b) < 2) continue; const c = i % 2 ? crim : cream; cloth(p.clone().addScaledVector(u, -0.95), u, V(0, -1, 0).addScaledVector(W, windSpeed * 0.035).normalize(), 1.9, 2.4, c, 1, 3, 1); } }

  // ---- what they live from ----
  const f = fwd(shop), q = sideOf(shop), y0 = shop.at[1] - shop.size[1] / 2, yard = (a, b, y = 0) => P(shop).setY(y0 + y).addScaledVector(q, a).addScaledVector(f, 6 + b);
  const okAt = (p, r = 1.5) => Math.abs(ground(p.x, p.z) - p.y) < 0.6 && built.every((s) => solidDistance(s, p.x, p.y + 1, p.z) > r) && laneClear(p.x, p.y + 2, p.z);
  const spots = []; for (let i = 0; i < 900; i++) { const r = pick(rocks), a = U(0, TAU), d = Math.sqrt(R()) * (r.top - 3), x = r.at[0] + Math.sin(a) * d, z = r.at[2] + Math.cos(a) * d, y = topOf(r), p = V(x, y, z); if (okAt(p, 2.2) && pathD(x, z) > 3) spots.push(p); }
  const dyes = [0x8e2f5a, 0x2f5c9a, 0xc08a2a, 0x3d7d68, 0x6b3f8c, 0xb2502c].map((h) => poor ? C(h).lerp(C(0x8d8578), 0.32) : C(h));
  const rack = (o, u, len, h, hang) => { const v = V(0, -1, 0); for (const t of [0, 1]) beam(hard, o.clone().addScaledVector(u, t * len), o.clone().addScaledVector(u, t * len).add(V(0, h, 0)), 0.16, wood); beam(hard, o.clone().add(V(0, h, 0)), o.clone().addScaledVector(u, len).add(V(0, h, 0)), 0.1, wood); const n = Math.floor(len / 2.4); for (let i = 0; i < n; i++) if (R() < hang) cloth(o.clone().addScaledVector(u, i * len / n + 0.2).add(V(0, h, 0)), u, v, len / n - 0.35, h * U(0.65, 0.9), pick(dyes), 3, 5, 0.55); };
  if (trade === 'dyers') {
    for (const [a, b] of [[-7.5, 1.6], [-4.6, 3.6], [4.6, 3.6], [7.6, 1.8], [-7.8, 5], [7.9, 5.4]]) { const p = yard(a, b), c = pick(dyes); hard.put(new THREE.CylinderGeometry(1.35, 1.2, 1.5, 12), M(p.x, p.y + 0.75, p.z), vary(C(0x6d5238))); hard.put(CYL, M(p.x, p.y + 1.46, p.z, 0, 1.2, 0.12, 1.2), poor && R() < 0.5 ? dark : c); hard.put(new THREE.CircleGeometry(2.1, 9), M(p.x, p.y + 0.09, p.z).multiply(new THREE.Matrix4().makeRotationX(-Math.PI / 2)), c.clone().lerp(dirt, 0.55)); }
    for (const [a, b] of [[-9, 8.5], [2, 9.5], [-6, 13]]) rack(yard(a, b), q, 8.5, 4.6, poor ? 0.45 : 1);
    let n = 0; for (const p of spots) if (n < (poor ? 6 : 12) && okAt(p.clone().addScaledVector(V(-W.z, 0, W.x), 7), 1.5)) { rack(p, V(-W.z, 0, W.x), 7, 5, poor ? 0.5 : 1); n++; }
    for (const h of houses) if (R() < (poor ? 0.35 : 0.8)) { const m = P(h).addScaledVector(fwd(h), h.size[2] / 2 + 0.2).add(V(0, h.size[1] * 0.14, 0)).addScaledVector(sideOf(h), -h.size[0] * 0.44); cloth(m, sideOf(h), V(0, -1, 0), 1.5, 3, pick(dyes), 2, 4, 0.3); }
  } else if (trade === 'bellfounders') {
    const bronze = C(poor ? 0x5f7a64 : 0xb07c34), bell = (p, r) => { const g = new THREE.LatheGeometry([[0.05, 1.5], [0.42, 1.42], [0.55, 1.1], [0.62, 0.6], [0.78, 0.25], [1, 0], [0.92, 0]].map((v) => new THREE.Vector2(...v)), 14); hard.put(g, M(p.x, p.y, p.z, 0, r, r, r), vary(bronze)); hard.put(BALL, M(p.x, p.y + 0.02 * r, p.z, 0, r * 0.2, r * 0.25, r * 0.2), dark); };
    const frame = (o, u, len, h, r) => { for (const t of [0, 1]) { const b = o.clone().addScaledVector(u, t * len), v = V(-u.z, 0, u.x); for (const e of [-1, 1]) beam(hard, b.clone().addScaledVector(v, e * h * 0.25), b.clone().add(V(0, h, 0)), 0.2, wood); } beam(hard, o.clone().add(V(0, h, 0)), o.clone().addScaledVector(u, len).add(V(0, h, 0)), 0.26, woodD); if (r) bell(o.clone().addScaledVector(u, len / 2).add(V(0, h - r * 1.5 - 0.2, 0)), r); };
    frame(yard(-9.5, 4), q, 5, 5.6, 2); frame(yard(4.6, 4), q, 5, 5.6, poor ? 0 : 1.9); frame(yard(-3, 11), q, 4.4, 5, poor ? 0 : 1.6); for (const [a, b, r] of [[-5.6, 2.6, 0.9], [-7.4, 1.4, 0.7], [4.8, 1.6, 1], [6.8, 1.6, 0.8], [8.4, 2.6, 0.6]]) if (!poor || R() < 0.6) bell(yard(a, b), r);
    const k = yard(-6.2, -4.5, shop.size[1] - 0.4); hard.put(new THREE.CylinderGeometry(0.9, 1.5, 4.6, 10), M(k.x, k.y - 0.6, k.z), vary(C(0x7c4f3d))); if (!poor || true) smoke(k.clone().add(V(0, 1.8, 0)), poor ? 0.7 : 1.7, poor ? 8 : 20); glow.put(BOX, at(shop)(0, -shop.size[1] / 2 + 1.1, shop.size[2] * 0.47, 2.4, 2, 0.2), C(poor ? 0x7a2f12 : 0xff7a26));
    for (let i = 0; i < 14; i++) { const p = yard(U(8.6, 9.4), U(3, 6), U(0, 0.8)); hard.put(BALL, M(p.x, p.y + 0.3, p.z, R() * 6, 0.6, 0.5, 0.6), vary(C(0x2b2a2a), 0.3)); } for (const e of [-1, 1]) bell(P(bridge).addScaledVector(fwd(bridge), e * bridge.size[2] * 0.46).add(V(0, 0.9, 0)), 0.8);
    let n = 0; for (const p of spots) if (n < 6) { frame(p, V(-W.z, 0, W.x), 3.6, 4.4, poor && n % 2 ? 0 : 1.4); n++; }
  } else {
    const straw = C(poor ? 0xa68d58 : 0xcf9f45), hive = (p, r, off) => { hard.put(BOX, M(p.x, p.y + 0.4, p.z, r, 1.3, 0.8, 1.3), wood); if (off) { hard.put(new THREE.CylinderGeometry(0.62, 0.62, 1.1, 9), new THREE.Matrix4().compose(V(p.x + 1.1, p.y + 0.6, p.z), new THREE.Quaternion().setFromEuler(new THREE.Euler(1.4, r, 0.3)), V(1, 1, 1)), vary(C(0x7a6a4a))); return; } for (let i = 0; i < 5; i++) hard.put(new THREE.CylinderGeometry([0.72, 0.68, 0.56, 0.38, 0.14][i], [0.74, 0.74, 0.7, 0.58, 0.4][i], 0.3, 10), M(p.x, p.y + 0.95 + i * 0.29, p.z, r), vary(straw, 0.12)); hard.put(BOX, M(p.x, p.y + 1, p.z, r + shop.turn).multiply(M(0, 0, 0.7, 0, 0.35, 0.25, 0.2)), dark); };
    for (let i = 0; i < 12; i++) { const p = yard(-9 + (i % 6) * 3.4 + (i > 5 ? 1.5 : 0), 2.4 + Math.floor(i / 6) * 3.8); if (Math.abs(-9 + (i % 6) * 3.4) < 2 && i < 6) continue; hive(p, shop.turn, poor && R() < 0.4); }
    let n = 0; for (const p of spots) { if (n >= 9) break; n++; for (let i = 0; i < 5; i++) { const w = p.clone().add(V(-W.z * i * 2.1, 0, W.x * i * 2.1)); if (okAt(w, 1)) hive(w, 0.3, poor && R() < 0.45); } }
    for (let i = 0; i < 6; i++) { const p = yard(6.6 + (i % 3) * 1.1, 0.5 + Math.floor(i / 3) * 1); hard.put(CYL, M(p.x, p.y + 0.55, p.z, 0, 0.45, 1.1, 0.45), vary(C(0xb8791f))); }
    const fl = [0xd9b23c, 0xa36bb0, 0xe0d5bf, 0xc77a45].map(C); let c = 0; for (const p of spots) { if (c++ > (poor ? 90 : 190)) break; const k = pick(fl); for (let i = 0; i < 5; i++) { const x = p.x + U(-1.8, 1.8), z = p.z + U(-1.8, 1.8); soft.put(CONE, new THREE.Matrix4().compose(V(x, p.y + 0.4, z), new THREE.Quaternion().setFromEuler(new THREE.Euler(Math.PI, 0, 0)), V(0.5, 0.8, 0.5)), vary(poor && R() < 0.4 ? C(0x7a6d45) : k), 0.05); } }
  }
  // fortune: work in progress, or things left where they fell
  const spare = spots.slice(200);
  if (poor) for (const p of spare.slice(0, 26)) { const a = R() * 6; hard.put(BOX, M(p.x, p.y + 0.15, p.z, a, U(1.5, 3), 0.22, 0.3), vary(C(0x6b6358), 0.2)); hard.put(BOX, M(p.x + 0.4, p.y + 0.35, p.z, a + 1.1, U(1.2, 2.4), 0.2, 0.3), vary(C(0x6b6358), 0.2)); }
  else { for (const h of [...houses].slice(0, 2)) { const m = at(h), [w, hh, d] = h.size; for (const e of [-1, 0, 1]) hard.put(BOX, m(e * w * 0.48, 0, d / 2 + 1.1, 0.2, hh, 0.2), C(0xc49a5c)); for (const y of [-0.15, 0.2]) hard.put(BOX, m(0, y * hh, d / 2 + 0.8, w, 0.18, 1.2), C(0xc49a5c)); }
    for (const p of spare.slice(0, 14)) for (let i = 0; i < 4; i++) hard.put(BOX, M(p.x + U(-0.8, 0.8), p.y + 0.45 + (i > 2 ? 0.9 : 0), p.z + U(-0.8, 0.8), R(), 0.9, 0.9, 0.9), vary(C(0x9a744a), 0.2));
    for (let i = 0; i + 1 < houses.length; i += 2) { const a = houses[i], b = houses[i + 1], pa = P(a).setY(topOf(a) - 1), pb = P(b).setY(topOf(b) - 1), L = pa.distanceTo(pb); if (L > 40) continue; let ok = true; for (let t = 0.1; t < 0.9; t += 0.05) { const p = pa.clone().lerp(pb, t); if (!laneClear(p.x, p.y, p.z, 2)) ok = false; } if (!ok) continue; const u = pb.clone().sub(pa).normalize(); for (let t = 2; t < L - 2; t += 1.8) { const p = pa.clone().addScaledVector(u, t).add(V(0, -Math.sin(t / L * Math.PI) * 1.6, 0)); cloth(p, u, V(0, -1, 0), 0.9, 1, pick([0xb58a3c, 0x7f9a86, 0xa86a4c].map(C)), 1, 1, 0.5); } } }

  // ---- trees, leaning with the wind ----
  let nt = 0; const leaf = [0x3f5a32, 0x4d6637, 0x5a6b36].map((h) => poor ? C(h).lerp(C(0x7a6a3c), 0.4) : C(h));
  for (const p of spots.slice(60)) { if (nt >= 48) break; if (p.distanceTo(shopP) < 17 || p.distanceTo(hub) < 9) continue; const h = U(3.5, 6.5); if (!laneClear(p.x, p.y + h, p.z, 2.5)) continue; nt++; const top = p.clone().add(V(0, h, 0)).addScaledVector(W, h * 0.05 * windSpeed / 4); beam(soft, p, top, 0.2, woodD); if (poor && R() < 0.35) { for (let i = 0; i < 4; i++) beam(soft, p.clone().lerp(top, 0.6), top.clone().add(V(U(-1.6, 1.6), U(0, 1.4), U(-1.6, 1.6))), 0.09, woodD); continue; } const c = pick(leaf); for (let i = 0; i < 4; i++) { const r = U(1.2, 2); soft.put(BALL, M(top.x + U(-1.3, 1.3) + W.x * i * 0.35, top.y - 0.6 + U(-0.9, 1.1), top.z + U(-1.3, 1.3) + W.z * i * 0.35, R() * 6, r, r * 0.8, r), (q2, n) => c.clone().multiplyScalar(0.75 + 0.35 * n.y + 0.1 * R()), 0.07); } }
  for (const r of rocks) for (let i = 0; i < r.top * 0.4; i++) { const a = R() * TAU, x = r.at[0] + Math.sin(a) * r.top, z = r.at[2] + Math.cos(a) * r.top, y = topOf(r); if (built.some((s) => solidDistance(s, x, y, z) < 2) || !laneClear(x, y, z, 2)) continue; for (let k = 0; k < 3; k++) shrub.put(BALL, M(x + U(-1, 1), y - k * 1.1, z + U(-1, 1), 0, U(0.8, 1.6), U(0.6, 1.3), U(0.8, 1.6)), vary(grassB, 0.2), 0.03); }

  scene.add(rockB.mesh(hardMat), hard.mesh(hardMat), soft.mesh(softMat, true), shrub.mesh(softMat, true, false));
  const gm = glow.mesh(new THREE.MeshBasicMaterial({ vertexColors: true, fog: true }), false, false); gm.material.color.setScalar(lit ? 1.7 : 1.1); scene.add(gm);

  const sprite = new THREE.ShaderMaterial({ transparent: true, depthWrite: false, uniforms: { c: { value: C(storm ? 0x9aa3a6 : 0xe9e4da) }, s: { value: C(storm ? 0x4a5257 : 0x9a938c) } }, vertexShader: 'attribute vec2 k;varying vec2 u;varying float a;void main(){u=uv;a=k.y;vec4 p=viewMatrix*vec4(instanceMatrix[3].xyz,1.);p.xy+=position.xy*k.x*2.6;gl_Position=projectionMatrix*p;}', fragmentShader: 'uniform vec3 c,s;varying vec2 u;varying float a;void main(){vec2 q=u*2.-1.;float d=1.-dot(q,q);if(d<0.)discard;gl_FragColor=vec4(mix(s,c,clamp(u.y+a*.4,0.,1.)),smoothstep(0.,.8,d)*(1.-a)*.45);\n#include <tonemapping_fragment>\n#include <colorspace_fragment>\n}' });
  if (puffs.length) { const g = new THREE.PlaneGeometry(1, 1), im = new THREE.InstancedMesh(g, sprite, puffs.length), k = []; puffs.forEach(([p, s, a], i) => { im.setMatrixAt(i, new THREE.Matrix4().setPosition(p)); k.push(s, a); }); g.setAttribute('k', new THREE.InstancedBufferAttribute(new Float32Array(k), 2)); im.frustumCulled = false; im.userData.soft = true; scene.add(im); }

  // ---- sea of cloud, clouds, far islands ----
  { const g = new THREE.PlaneGeometry(6400, 6400, 92, 92); g.rotateX(-Math.PI / 2); const p = g.attributes.position, c = [], k = new THREE.Color(), hi2 = C(storm ? 0x9aa6aa : haze ? 0xf2dcb4 : 0xffffff), lo = C(storm ? 0x4d5b64 : haze ? 0xb79f86 : 0x86a9c9); for (let i = 0; i < p.count; i++) { const x = p.getX(i), z = p.getZ(i), n = fbm(x * 0.0075, 1, z * 0.0075), r = Math.hypot(x, z); p.setY(i, layout.cloudTop - 26 + n * 62 * sm(0, 400, r + 100) - 6); k.copy(lo).lerp(hi2, sm(0.3, 0.68, n)); c.push(k.r, k.g, k.b); } g.computeVertexNormals(); g.setAttribute('color', new THREE.Float32BufferAttribute(c, 3)); const m = new THREE.Mesh(g, new THREE.MeshStandardMaterial({ vertexColors: true, roughness: 1, emissive: hi2, emissiveIntensity: storm ? 0.05 : 0.14 })); scene.add(m); }
  { const far = new Batch(); for (let i = 0; i < 8; i++) { const a = i / 8 * TAU + U(-0.3, 0.3), d = U(650, 1700), x = Math.sin(a) * d, z = Math.cos(a) * d, y = U(-20, 110), r = U(45, 120); for (let j = 0; j < 3; j++) { const rr = r * (j ? U(0.35, 0.6) : 1), hh = r * U(0.7, 1.25), g = new THREE.CylinderGeometry(rr, rr * 0.14, hh, 26, 7), p = g.attributes.position; for (let q = 0; q < p.count; q++) { const X = p.getX(q), Y = p.getY(q), Z = p.getZ(q), t = 0.5 - Y / hh, L = Math.hypot(X, Z) || 1, e = 1 + (fbm(X / L * 3 + i * 5 + j, t * 3, Z / L * 3) - 0.5) * 0.9 * sm(0, 0.1, t) + (t > 0.02 ? 0.12 * Math.sin(t * 9) : 0); p.setX(q, X * e); p.setZ(q, Z * e); if (Y > hh * 0.49) p.setY(q, Y + (fbm(X * 0.03 + i, j, Z * 0.03) - 0.45) * r * 0.28); } g.computeVertexNormals(); const f = g.toNonIndexed(); f.computeVertexNormals(); far.put(f, M(x + (j ? U(-r, r) * 0.7 : 0), y - hh / 2 - j * r * 0.12, z + (j ? U(-r, r) * 0.7 : 0)), (p2, n) => n.y > 0.6 ? grassA : stones[1]); }
      for (let q = 0; q < 6; q++) { const X = x + U(-r, r) * 0.45, Z = z + U(-r, r) * 0.45; far.put(BOX, M(X, y + 5, Z, R(), 9, 14, 9), pick(wallC)); far.put(PRISM, M(X, y + 12, Z, R(), 11, 6, 11), roofC[0]); } } scene.add(far.mesh(hardMat, false, false)); }
  if (!storm) { const cu = new Batch(), a = C(haze ? 0xf7e3bd : 0xffffff), b = C(haze ? 0xc9ab86 : 0x9db4cd); for (let i = 0; i < 13; i++) { const an = i / 13 * TAU + U(-0.2, 0.2), d = U(700, 1900), cx = Math.sin(an) * d, cz = Math.cos(an) * d, w = U(90, 220), y = layout.cloudTop + U(-10, 20); for (let j = 0; j < 12; j++) { const t = R(), e = Math.pow(1 - Math.abs(t - 0.5) * 2, 0.8), r = w * U(0.16, 0.3) * (0.6 + e); cu.put(BLOB, M(cx + Math.cos(an) * (t - 0.5) * w * 2, y + e * w * R() * 1.1, cz - Math.sin(an) * (t - 0.5) * w * 2, R() * 6, r, r * 0.85, r), (p, n) => b.clone().lerp(a, sm(-0.5, 0.7, n.y * 0.6 + n.dot(sunDir) * 0.7))); } } const m = cu.mesh(new THREE.MeshBasicMaterial({ vertexColors: true }), true, false); m.receiveShadow = false; scene.add(m); }
  if (storm) { const p = [], n = 2600; for (let i = 0; i < n; i++) { const x = U(-90, 90), y = U(-60, 60), z = U(-90, 90); p.push(x, y, z, x - W.x * 1.6, y + 2.4, z - W.z * 1.6); } const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(p, 3)); const rain = new THREE.LineSegments(g, new THREE.LineBasicMaterial({ color: 0xc9d6da, transparent: true, opacity: 0.2, depthWrite: false, fog: false })); rain.userData.soft = true; rain.frustumCulled = false; scene.add(rain); scene.userData.rain = rain; }
  return { scene, update(t, camera) { clock.value = t; if (scene.userData.rain) scene.userData.rain.position.copy(camera.position); } };
}
