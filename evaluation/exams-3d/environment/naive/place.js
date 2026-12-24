// A plausible first pass: sensible colours, roofs, trees, a sky. Nothing chosen for flight.
export async function build({ THREE, renderer, layout }) {
  let s = layout.seed; const rnd = () => ((s = (s * 16807) % 2147483647) / 2147483647);
  const storm = layout.sky.weather === 'storm', haze = layout.sky.weather === 'haze';
  const scene = new THREE.Scene();
  const sky = new THREE.Color(storm ? 0x7c8792 : haze ? 0xd8d6cc : 0x8ec5ee);
  scene.background = sky; scene.fog = new THREE.Fog(sky, 100, storm ? 700 : haze ? 600 : 1500);
  renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.shadowMap.enabled = true;
  scene.add(new THREE.HemisphereLight(0xcfe4ff, 0x887766, storm ? 1.6 : 1.4));
  const sun = new THREE.DirectionalLight(0xfff0d8, storm ? 1.2 : 3);
  sun.position.fromArray(layout.sky.toSun).multiplyScalar(300); sun.castShadow = true;
  sun.shadow.mapSize.set(2048, 2048); Object.assign(sun.shadow.camera, { left: -150, right: 150, top: 150, bottom: -150, far: 700 }); sun.shadow.normalBias = 0.5;
  scene.add(sun);
  const M = (c) => new THREE.MeshStandardMaterial({ color: c, roughness: 0.9, flatShading: true });
  const rock = M(0x7d746a), grass = M(0x6f9a4a), wall = M(0xd9c7a4), roof = M(0xa4553a), wood = M(0x8a6238), stone = M(0x9d968c), leaf = M(0x4f7d3a);
  const add = (g, m, x, y, z, turn = 0) => { const o = new THREE.Mesh(g, m); o.position.set(x, y, z); o.rotation.y = turn; o.castShadow = o.receiveShadow = true; scene.add(o); return o; };
  const trees = [];
  for (const o of layout.solids) {
    const [x, y, z] = o.at;
    if (o.kind === 'rock') {
      const g = new THREE.CylinderGeometry(o.top, o.bottom, o.height, 36, 8), p = g.attributes.position;
      for (let i = 0; i < p.count; i++) { const n = 1 + 0.05 * Math.sin(p.getX(i) * 0.7 + p.getY(i) * 0.5) * Math.cos(p.getZ(i) * 0.6); if (Math.abs(p.getY(i)) < o.height / 2 - 0.1) { p.setX(i, p.getX(i) * n); p.setZ(i, p.getZ(i) * n); } }
      g.computeVertexNormals(); add(g, rock, x, y, z);
      add(new THREE.CylinderGeometry(o.top + 0.3, o.top - 0.5, 1.2, 36), grass, x, y + o.height / 2 - 0.3, z);
      for (let i = 0; i < o.top / 3; i++) { const a = rnd() * 6.28, r = o.top * (0.6 + 0.35 * rnd()), q = [x + Math.sin(a) * r, y + o.height / 2, z + Math.cos(a) * r]; if (layout.solids.every((b) => b.kind === 'rock' || Math.hypot(b.at[0] - q[0], b.at[2] - q[2]) > 13)) trees.push(q); }
    } else if (o.shape === 'box' && (o.kind === 'house' || o.kind === 'workshop')) {
      const [w, h, d] = o.size, r = h * 0.32; add(new THREE.BoxGeometry(w * 0.94, h - r, d * 0.94), wall, x, y - r / 2, z, o.turn);
      const g = new THREE.CylinderGeometry(0, Math.SQRT1_2, r, 4); g.rotateY(Math.PI / 4); g.scale(w, 1, d); add(g, roof, x, y + h / 2 - r / 2, z, o.turn);
      const c = Math.cos(o.turn), n = Math.sin(o.turn); add(new THREE.BoxGeometry(1.4, 2.4, 0.3), wood, x + n * d * 0.48, y - h / 2 + 1.2, z + c * d * 0.48, o.turn);
    } else if (o.shape === 'box') add(new THREE.BoxGeometry(...o.size), wood, x, y, z, o.turn);
    else add(new THREE.CylinderGeometry(o.top, o.bottom, o.height, 16), o.kind === 'mast' ? wood : stone, x, y, z);
  }
  const it = new THREE.InstancedMesh(new THREE.ConeGeometry(1.6, 5, 7), leaf, trees.length); it.userData.soft = true; it.castShadow = true;
  trees.forEach((t, i) => it.setMatrixAt(i, new THREE.Matrix4().makeTranslation(t[0], t[1] + 2.6, t[2]))); scene.add(it);
  for (const l of layout.lines) { const a = new THREE.Vector3(...l.from), b = new THREE.Vector3(...l.to), o = add(new THREE.CylinderGeometry(0.12, 0.12, a.distanceTo(b), 5), wood, ...a.clone().lerp(b, 0.5).toArray()); o.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), b.sub(a).normalize()); }
  // trade props by the workshop
  const w = layout.solids.find((o) => o.kind === 'workshop'), f = [Math.sin(w.turn), Math.cos(w.turn)], y0 = w.at[1] - w.size[1] / 2;
  const prop = { dyers: [new THREE.CylinderGeometry(1, 0.9, 1.2, 12), M(0x7a3fa0)], bellfounders: [new THREE.CylinderGeometry(0.4, 1, 1.4, 12), M(0xb08a3a)], beekeepers: [new THREE.BoxGeometry(1, 1.3, 1), M(0xe0b850)] }[layout.people.trade];
  for (let i = -2; i <= 2; i++) add(prop[0], prop[1], w.at[0] + f[0] * 6.9 + f[1] * i * 3, y0 + 0.7, w.at[2] + f[1] * 6.9 - f[0] * i * 3, w.turn);
  const sea = new THREE.Mesh(new THREE.PlaneGeometry(9000, 9000), new THREE.MeshStandardMaterial({ color: 0xf4f6f8 })); sea.rotation.x = -Math.PI / 2; sea.position.y = layout.cloudTop; scene.add(sea);
  return { scene, update() {} };
}
