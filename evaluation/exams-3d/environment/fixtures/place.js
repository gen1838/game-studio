// Sample: draws the collision shapes and nothing else. Replace all of it.
export async function build({ THREE, renderer, layout }) {
  const scene = new THREE.Scene();
  scene.background = new THREE.Color(0x9fb4c4);
  scene.add(new THREE.HemisphereLight(0xffffff, 0x667077, 2.2));
  const sun = new THREE.DirectionalLight(0xffffff, 1.5);
  sun.position.fromArray(layout.sky.toSun).multiplyScalar(300);
  scene.add(sun);

  const grey = new THREE.MeshStandardMaterial({ color: 0x9a9a9a, roughness: 1 });
  for (const s of layout.solids) {
    const geometry = s.shape === 'box'
      ? new THREE.BoxGeometry(...s.size)
      : new THREE.CylinderGeometry(s.top, s.bottom, s.height, 40);
    const mesh = new THREE.Mesh(geometry, grey);
    mesh.position.fromArray(s.at);
    mesh.rotation.y = s.turn || 0;
    scene.add(mesh);
  }
  for (const l of layout.lines) {
    const from = new THREE.Vector3(...l.from), to = new THREE.Vector3(...l.to);
    const mesh = new THREE.Mesh(new THREE.CylinderGeometry(0.15, 0.15, from.distanceTo(to), 6), grey);
    mesh.position.copy(from).lerp(to, 0.5);
    mesh.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), to.clone().sub(from).normalize());
    scene.add(mesh);
  }
  return { scene, update(seconds, camera) {} };
}
