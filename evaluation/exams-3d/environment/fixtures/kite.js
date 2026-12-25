// The kite an enemy flies, in metres: nose towards -z, wings along x, y up.
// enemyKite(THREE, colour) gives a mesh you can put in a scene to look at. It is not part of a place.

export const colours = { crimson: '#b3202c', bone: '#ece4d0', indigo: '#26306e' };

const P = { nose: [0, 0, -2.4], tail: [0, 0.1, 2.6], keel: [0, -0.7, 0.2], back: [0, 0.35, 0.3], lt: [-5, 0.9, 1.2], lm: [-2.4, 0.5, -1.2], lr: [-2.2, 0.35, 1.7], rt: [5, 0.9, 1.2], rm: [2.4, 0.5, -1.2], rr: [2.2, 0.35, 1.7], fl: [-1.3, 0.2, 3.6], fr: [1.3, 0.2, 3.6], ft: [0, 1.5, 3.5] };
const cloth = [['nose', 'lm', 'back'], ['lm', 'lr', 'back'], ['lm', 'lt', 'lr'], ['nose', 'back', 'rm'], ['rm', 'back', 'rr'], ['rm', 'rr', 'rt'], ['tail', 'fl', 'fr'], ['tail', 'ft', 'fl'], ['tail', 'fr', 'ft']];
const wood = [['nose', 'back', 'keel'], ['back', 'tail', 'keel']];

// Triangles as [three corners, is it cloth?]
export const triangles = [...cloth.map((t) => [t.map((k) => P[k]), true]), ...wood.map((t) => [t.map((k) => P[k]), false])];

export function enemyKite(THREE, colour = 'crimson') {
  const at = [], tint = [], c = new THREE.Color();
  for (const [t, isCloth] of triangles) { c.set(isCloth ? colours[colour] : '#5a4632'); for (const p of t) { at.push(...p); tint.push(c.r, c.g, c.b); } }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(at, 3)); g.setAttribute('color', new THREE.Float32BufferAttribute(tint, 3));
  return new THREE.Mesh(g, new THREE.MeshBasicMaterial({ vertexColors: true, side: THREE.DoubleSide, toneMapped: false, fog: false }));
}
