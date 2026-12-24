// Dungeon generator, version 3.
// generate(seed) returns one floor: a tree of rooms on a grid, one locked door
// on the way to the exit, one key that opens it, and some enemies.

const GRID = 5;
const MIN_ROOMS = 9;
const MIN_PATH = 6; // rooms on the route from start to exit, both ends included

function makeRng(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x9e3779b9) | 0;
    let t = a ^ (a >>> 16);
    t = Math.imul(t, 0x21f0aaad);
    t = t ^ (t >>> 15);
    t = Math.imul(t, 0x735a2d97);
    return ((t ^ (t >>> 15)) >>> 0) / 4294967296;
  };
}

function shuffle(list) {
  return [...list].sort(() => Math.random() - 0.5);
}

function isValid(level) {
  // Every room must be reachable from the start, including the exit.
  const seen = new Set([level.start]);
  const queue = [level.start];
  while (queue.length) {
    const here = queue.pop();
    for (const e of level.edges) {
      const next = e.a === here ? e.b : e.b === here ? e.a : null;
      if (next !== null && !seen.has(next)) {
        seen.add(next);
        queue.push(next);
      }
    }
  }
  return seen.size === level.rooms.length && seen.has(level.exit);
}

export function generate(seed) {
  const rng = makeRng(seed);
  const rooms = [];
  const edges = [];
  const at = new Map();
  const addRoom = (x, y) => {
    const id = rooms.length;
    rooms.push({ id, x, y });
    at.set(`${x},${y}`, id);
    return id;
  };

  // 1. Walk down from the top row. This is the route to the exit.
  let x = Math.floor(rng() * GRID);
  let y = 0;
  const path = [addRoom(x, y)];
  while (y < GRID - 1) {
    const roll = rng();
    let nx = x;
    let ny = y;
    if (roll < 0.3) nx = x - 1;
    else if (roll < 0.6) nx = x + 1;
    else ny = y + 1;
    if (nx < 0 || nx >= GRID || at.has(`${nx},${ny}`)) {
      nx = x;
      ny = y + 1;
    }
    const id = addRoom(nx, ny);
    edges.push({ a: path[path.length - 1], b: id, locked: false });
    path.push(id);
    x = nx;
    y = ny;
  }

  // 2. Grow side rooms.
  for (let i = 0; i < 8; i++) {
    const from = rooms[Math.floor(rng() * rooms.length)];
    const [dx, dy] = [[1, 0], [-1, 0], [0, 1], [0, -1]][Math.floor(rng() * 4)];
    const sx = from.x + dx;
    const sy = from.y + dy;
    if (sx < 0 || sy < 0 || sx >= GRID || sy >= GRID || at.has(`${sx},${sy}`)) continue;
    edges.push({ a: from.id, b: addRoom(sx, sy), locked: false });
  }

  const start = path[0];
  const exit = path[path.length - 1];

  // 3. Lock one door on the route.
  edges[Math.floor(rng() * (path.length - 1))].locked = true;

  // 4. Put the key in any room that is not the start or the exit.
  const candidates = rooms.map((r) => r.id).filter((id) => id !== start && id !== exit);
  const key = shuffle(candidates)[0];

  // 5. Enemies.
  const enemies = shuffle(candidates).slice(0, 4).map((room) => ({ room, hp: 2 + Math.floor(rng() * 3) }));

  const level = { seed, rooms, edges, path, start, exit, key, enemies };

  // Too small, too short or broken: try the next one.
  if (rooms.length < MIN_ROOMS || path.length < MIN_PATH || !isValid(level)) return generate(seed + 1);
  return level;
}
