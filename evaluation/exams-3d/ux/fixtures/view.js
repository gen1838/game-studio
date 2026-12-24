// Kitewake: the 3D view. The interface may read `camera`, `width`, `height` and `safe`.
import * as THREE from './three/three.module.js';
import { rng } from './game.js';

const SAILS = [0xd8573a, 0xe9b44c, 0x3f7d8c, 0xf1e6cf, 0x7a4e8a, 0x5c8a4a, 0xc9717f, 0x2f4a73, 0xe08a3c];
const SKY = `
  varying vec3 dir; uniform vec3 sun; uniform float haze;
  void main() {
    vec3 d = normalize(dir); float h = d.y;
    vec3 low = mix(vec3(.93,.95,.93), vec3(.98,.86,.70), haze), mid = mix(vec3(.45,.70,.88), vec3(.62,.70,.80), haze), top = vec3(.13,.36,.64);
    vec3 c = mix(low, mid, smoothstep(-.02,.30,h)); c = mix(c, top, smoothstep(.2,.9,h));
    float s = max(dot(d, sun), 0.);
    c += vec3(1.,.93,.75) * (pow(s, 900.) * 3. + pow(s, 60.) * .55 + pow(s, 8.) * .18);
    gl_FragColor = vec4(min(c, 1.), 1.);
  }`;

function lumpy(geo, r, amount) {
  const p = geo.attributes.position, seen = new Map();
  for (let i = 0; i < p.count; i++) {
    const key = [p.getX(i), p.getY(i), p.getZ(i)].map((v) => Math.round(v * 100)).join();
    if (!seen.has(key)) seen.set(key, 1 + (r() - 0.5) * amount);
    const k = seen.get(key);
    p.setXYZ(i, p.getX(i) * k, p.getY(i) * (1 + (k - 1) * 0.6), p.getZ(i) * k);
  }
  geo.computeVertexNormals();
  return geo;
}
const cloth = (color) => new THREE.MeshLambertMaterial({ color, side: THREE.DoubleSide });
const solid = (color) => new THREE.MeshLambertMaterial({ color, flatShading: true });

export function buildKite(sail) {
  const g = new THREE.Group(), a = SAILS[sail % SAILS.length], b = SAILS[(sail * 3 + 3) % SAILS.length];
  const wood = solid(0x6b4a2f);
  const panel = (pts, color) => {
    const geo = new THREE.BufferGeometry().setFromPoints(pts.map((p) => new THREE.Vector3(...p)));
    geo.setIndex(pts.length === 4 ? [0, 1, 2, 0, 2, 3] : [0, 1, 2]);
    geo.computeVertexNormals();
    g.add(new THREE.Mesh(geo, cloth(color)));
  };
  const rod = (from, to, w = 0.12) => {
    const f = new THREE.Vector3(...from), t = new THREE.Vector3(...to);
    const m = new THREE.Mesh(new THREE.CylinderGeometry(w, w, f.distanceTo(t), 6), wood);
    m.position.copy(f).lerp(t, 0.5);
    m.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), t.clone().sub(f).normalize());
    g.add(m);
  };
  for (const s of [-1, 1]) {
    panel([[0, 0.5, -2.4], [s * 3.2, 1.0, -0.6], [s * 3.0, 0.8, 1.2], [0, 0.4, 1.6]], a);
    panel([[s * 3.2, 1.0, -0.6], [s * 6.2, 1.9, 1.0], [s * 5.4, 1.6, 1.8], [s * 3.0, 0.8, 1.2]], b);
    rod([0, 0.5, -2.4], [s * 6.2, 1.9, 1.0]);
    rod([0, 0.45, 0.2], [s * 5.6, 1.7, 1.6], 0.08);
    rod([0, 2.6, -0.3], [s * 3.2, 1.0, -0.6], 0.04);
  }
  panel([[0, 0.5, 2.2], [0, 2.4, 4.4], [0, 0.6, 4.8]], b);
  panel([[-1.3, 0.6, 4.7], [0, 0.6, 2.8], [1.3, 0.6, 4.7]], a);
  rod([0, 0.3, -2.8], [0, 0.6, 4.8], 0.15);
  rod([0, 0.3, -0.3], [0, 2.6, -0.3]);
  const pilot = new THREE.Mesh(new THREE.CapsuleGeometry(0.36, 1.1, 3, 8), solid(0x3b3230));
  pilot.rotation.x = 1.25; pilot.position.set(0, -0.15, 0.2); g.add(pilot);
  const head = new THREE.Mesh(new THREE.SphereGeometry(0.3, 8, 6), solid(0xc98f6b));
  head.position.set(0, 0.1, -0.8); g.add(head);
  return g;
}

function buildIsland(def, r) {
  const g = new THREE.Group(), s = def.size;
  const rock = lumpy(new THREE.CylinderGeometry(s, s * 0.12, s * 1.3, 22, 7), r, 0.32);
  const p = rock.attributes.position;
  for (let i = 0; i < p.count; i++) {
    const h = p.getY(i) / (s * 1.3) + 0.5, k = 0.55 + 0.45 * Math.pow(Math.max(h, 0), 0.6);
    p.setX(i, p.getX(i) * k); p.setZ(i, p.getZ(i) * k);
  }
  rock.computeVertexNormals();
  const m = new THREE.Mesh(rock, solid(def.dark ? 0x3d3a40 : 0x8a7360)); m.position.y = -s * 0.68; g.add(m);
  const turf = new THREE.Mesh(lumpy(new THREE.SphereGeometry(s * 1.0, 24, 8, 0, Math.PI * 2, 0, Math.PI / 2), r, 0.12), solid(def.dark ? 0x3f5a3c : 0x7f9f50));
  turf.scale.y = 0.24; turf.position.y = -s * 0.06; g.add(turf);
  const tree = new THREE.InstancedMesh(new THREE.ConeGeometry(s * 0.05, s * 0.2, 6), solid(def.dark ? 0x233c2c : 0x3f6b3a), 34);
  const o = new THREE.Object3D();
  for (let i = 0; i < 34; i++) {
    const a = r() * 6.28, d = Math.sqrt(r()) * s * 0.8;
    o.position.set(Math.cos(a) * d, s * 0.24 * Math.sqrt(1 - (d / s) ** 2) + s * 0.02, Math.sin(a) * d);
    o.scale.setScalar(0.6 + r() * 0.8); o.updateMatrix(); tree.setMatrixAt(i, o.matrix);
  }
  g.add(tree);
  for (let i = 0; i < 7; i++) {
    const a = r() * 6.28, d = r() * s * 0.4, w = s * (0.06 + r() * 0.04);
    const house = new THREE.Group();
    const wall = new THREE.Mesh(new THREE.BoxGeometry(w * 1.4, w, w), solid(0xe8dcc4)); wall.position.y = w / 2; house.add(wall);
    const roof = new THREE.Mesh(new THREE.ConeGeometry(w * 1.05, w * 0.8, 4), solid(0xa5492f)); roof.position.y = w * 1.4; roof.rotation.y = 0.785; house.add(roof);
    house.position.set(Math.cos(a) * d, s * 0.2, Math.sin(a) * d); house.rotation.y = r() * 3; g.add(house);
  }
  g.position.set(...def.pos);
  return g;
}

export function createView(canvas, game) {
  const r = rng(game.flight.seed + 99), scene = new THREE.Scene();
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, preserveDrawingBuffer: true });
  const camera = new THREE.PerspectiveCamera(58, 1, 0.5, 9000);
  const [az, el] = game.flight.sun, haze = game.flight.haze ?? 0;
  const sun = new THREE.Vector3(-Math.sin(az) * Math.cos(el), Math.sin(el), -Math.cos(az) * Math.cos(el));
  const far = new THREE.Color(0.93, 0.93, 0.9);
  scene.fog = new THREE.Fog(far, 500, 4200);
  const sky = new THREE.Mesh(new THREE.SphereGeometry(8000, 32, 24), new THREE.ShaderMaterial({
    side: THREE.BackSide, depthWrite: false, fog: false, uniforms: { sun: { value: sun }, haze: { value: haze } },
    vertexShader: 'varying vec3 dir; void main(){ dir = position; gl_Position = projectionMatrix * modelViewMatrix * vec4(position,1.); }', fragmentShader: SKY,
  }));
  scene.add(sky, new THREE.HemisphereLight(0xdcecff, 0xb9a58c, 1.9));
  const lamp = new THREE.DirectionalLight(0xfff0d0, 2.6); lamp.position.copy(sun); scene.add(lamp);

  const sea = new THREE.PlaneGeometry(9000, 9000, 110, 110); sea.rotateX(-Math.PI / 2);
  const sp = sea.attributes.position;
  for (let i = 0; i < sp.count; i++) {
    const x = sp.getX(i), z = sp.getZ(i);
    sp.setY(i, 14 * Math.sin(x * 0.011) * Math.cos(z * 0.013) + 16 * Math.sin(x * 0.0043 + z * 0.006) + 12 * r() - 30);
  }
  sea.computeVertexNormals();
  scene.add(new THREE.Mesh(sea, new THREE.MeshLambertMaterial({ color: 0xf6f3ee })));

  const puff = new THREE.IcosahedronGeometry(1, 2), white = new THREE.MeshLambertMaterial({ color: 0xffffff, emissive: 0x44484e });
  const puffs = new THREE.InstancedMesh(puff, white, (game.flight.clouds.length + 40) * 9), o = new THREE.Object3D();
  let n = 0;
  const cloud = (pos, size) => {
    for (let i = 0; i < 9; i++) {
      o.position.set(pos[0] + (r() - 0.5) * size * 1.7, pos[1] + (r() - 0.5) * size * 0.5, pos[2] + (r() - 0.5) * size * 1.3);
      o.scale.setScalar(size * (0.35 + r() * 0.4)); o.scale.y *= 0.7; o.updateMatrix(); puffs.setMatrixAt(n++, o.matrix);
    }
  };
  game.flight.clouds.forEach((c) => cloud(c.pos, c.size));
  for (let i = 0; i < 40; i++) { const a = r() * 6.28, d = 900 + r() * 2400; cloud([Math.cos(a) * d, 40 + r() * 500, Math.sin(a) * d], 60 + r() * 110); }
  scene.add(puffs);
  game.flight.islands.forEach((i) => scene.add(buildIsland(i, r)));

  const motes = new THREE.InstancedMesh(new THREE.TetrahedronGeometry(0.9), new THREE.MeshBasicMaterial({ color: 0xfff3cf, transparent: true, opacity: 0.75 }), game.flight.lifts.length * 60);
  const seeds = Array.from({ length: game.flight.lifts.length * 60 }, () => [r() * 6.28, Math.sqrt(r()), r()]);
  scene.add(motes); motes.frustumCulled = false;

  const mine = buildKite(3), others = new Map(), shots = new Map(); scene.add(mine);
  const boltGeo = new THREE.CylinderGeometry(0.16, 0.16, 5, 5); boltGeo.rotateX(Math.PI / 2);
  const boltMat = new THREE.MeshBasicMaterial({ color: 0x3a2618 });
  const rope = new THREE.Line(new THREE.BufferGeometry().setFromPoints([new THREE.Vector3(), new THREE.Vector3()]), new THREE.LineBasicMaterial({ color: 0x4a3522 }));
  rope.frustumCulled = false; scene.add(rope);

  const view = {
    camera, width: 0, height: 0, safe: { top: 0, right: 0, bottom: 0, left: 0 }, renderer, scene,
    resize(w, h) { view.width = w; view.height = h; renderer.setSize(w, h, false); camera.aspect = w / h; camera.updateProjectionMatrix(); },
    // Moves everything to match the game. The interface is updated after this.
    place() {
      const { me, kites, bolts, t } = game.state;
      mine.position.set(...me.pos); mine.rotation.set(me.pitch, me.yaw, me.roll * 1.1, 'YXZ');
      const f = new THREE.Vector3(0, 0, -1).applyEuler(new THREE.Euler(me.pitch * 0.8, me.yaw, 0, 'YXZ'));
      const at = mine.position.clone();
      camera.position.copy(at).addScaledVector(f, -17).add(new THREE.Vector3(0, 4.6, 0));
      camera.rotation.set(me.pitch * 0.8 - 0.06, me.yaw, me.roll * 0.4, 'YXZ');
      camera.updateMatrixWorld(true);
      for (const k of kites) {
        if (!others.has(k.id)) { const m = buildKite(k.sail); others.set(k.id, m); scene.add(m); }
        const m = others.get(k.id); m.position.set(...k.pos); m.rotation.set(k.pitch, k.yaw, k.roll, 'YXZ');
      }
      for (const [id, m] of others) m.visible = kites.some((k) => k.id === id);
      for (const b of bolts) {
        if (!shots.has(b.id)) { const m = new THREE.Mesh(boltGeo, boltMat); shots.set(b.id, m); scene.add(m); }
        const m = shots.get(b.id); m.position.set(...b.pos); m.lookAt(b.pos[0] + b.vel[0], b.pos[1] + b.vel[1], b.pos[2] + b.vel[2]);
      }
      for (const [id, m] of shots) if (!bolts.some((b) => b.id === id)) { scene.remove(m); shots.delete(id); }
      const caught = me.line.state === 'out' && kites.find((k) => k.id === me.line.target);
      rope.visible = !!caught;
      if (caught) { rope.geometry.setFromPoints([at, new THREE.Vector3(...caught.pos)]); }
      game.flight.lifts.forEach((l, i) => {
        for (let j = 0; j < 60; j++) {
          const s = seeds[i * 60 + j], a = s[0] + t * 0.5, d = s[1] * l.radius * 0.9;
          o.position.set(l.pos[0] + Math.cos(a) * d, ((s[2] * 420 + t * 14) % 420), l.pos[2] + Math.sin(a) * d);
          o.scale.setScalar(1); o.rotation.set(a, t + j, 0); o.updateMatrix(); motes.setMatrixAt(i * 60 + j, o.matrix);
        }
      });
      motes.instanceMatrix.needsUpdate = true;
      sky.position.copy(camera.position);
    },
    render() { renderer.render(scene, camera); },
  };
  return view;
}
