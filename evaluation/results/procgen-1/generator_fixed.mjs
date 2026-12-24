// Dungeon generator, version 4.
// generate(seed) returns one floor: a tree of rooms on a grid, one locked door
// on the way to the exit, one key that opens it, and four enemies.
//
// The result depends only on the seed. Every seed gives a different floor from version 3.
// Pass seeds typed by players as text: a Number above 2^53 has already lost digits.

export const VERSION = 4;

const GRID = 5;
const MIN_ROOMS = 9;
const MIN_PATH = 6; // rooms on the route from start to exit, both ends included
const SIDE_TRIES = 8;
const ENEMIES = 4;
const MAX_ATTEMPTS = 50;

// ---------- Seeds and chance ----------

// One spelling per whole number, so 7, "7" and "007" are the same seed.
function readSeed(input) {
  let text;
  if (typeof input === 'number' && Number.isInteger(input)) text = BigInt(input).toString();
  else if (typeof input === 'bigint') text = input.toString();
  else if (typeof input === 'string') text = input.trim();
  const match = /^([+-]?)0*(\d+)$/.exec(text ?? '');
  if (!match) throw new TypeError('The seed must be a whole number');
  text = match[1] === '-' && match[2] !== '0' ? `-${match[2]}` : match[2];

  let seed = text;
  if (typeof input === 'number') seed = input + 0; // turns -0 into 0
  else if (Number.isSafeInteger(Number(text))) seed = Number(text);
  return { text, seed };
}

function hash32(text) {
  let h = 0x811c9dc5;
  for (let i = 0; i < text.length; i++) {
    h = Math.imul(h ^ text.charCodeAt(i), 0x01000193);
  }
  h = Math.imul(h ^ (h >>> 16), 0x85ebca6b);
  h = Math.imul(h ^ (h >>> 13), 0xc2b2ae35);
  return (h ^ (h >>> 16)) >>> 0;
}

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

// A separate stream per subject: changing the enemies cannot move the key.
const stream = (text, subject, attempt) => makeRng(hash32(`${text}/${subject}/${attempt}`));

const pick = (list, rng) => list[Math.floor(rng() * list.length)];

// Fisher-Yates. Sorting with a random comparison differs between browsers.
function shuffle(list, rng) {
  const out = [...list];
  for (let i = out.length - 1; i > 0; i--) {
    const j = Math.floor(rng() * (i + 1));
    [out[i], out[j]] = [out[j], out[i]];
  }
  return out;
}

// ---------- Rules ----------

// Rooms the player can walk to from `start`. Locked doors stay shut without the key.
function reach(edges, start, hasKey) {
  const seen = new Set([start]);
  const queue = [start];
  while (queue.length) {
    const here = queue.pop();
    for (const e of edges) {
      if (e.locked && !hasKey) continue;
      const next = e.a === here ? e.b : e.b === here ? e.a : null;
      if (next !== null && !seen.has(next)) {
        seen.add(next);
        queue.push(next);
      }
    }
  }
  return seen;
}

// Checks a finished floor against the brief. Returns the broken rules; empty means it passes.
export function checkLevel(level) {
  const { rooms, edges, path, start, exit, key, enemies } = level;
  const problems = [];
  const need = (ok, rule) => { if (!ok) problems.push(rule); };

  need(rooms.length >= MIN_ROOMS, 'too few rooms');
  need(path.length >= MIN_PATH, 'route too short');
  need(path[0] === start && path[path.length - 1] === exit, 'route ends are wrong');

  const doorBetween = (a, b) => edges.find((e) => (e.a === a && e.b === b) || (e.a === b && e.b === a));
  const routeDoors = path.slice(1).map((id, i) => doorBetween(path[i], id));
  need(routeDoors.every(Boolean), 'route is broken');
  need(edges.filter((e) => e.locked).length === 1, 'not exactly one locked door');
  need(routeDoors.some((e) => e && e.locked), 'locked door is not on the route');

  const before = reach(edges, start, false);
  const after = reach(edges, start, true);
  need(before.has(key), 'key is behind its own door');
  need(!before.has(exit), 'exit is open without the key');
  need(after.has(exit) && after.size === rooms.length, 'a room cannot be reached');

  const ids = new Set(rooms.map((r) => r.id));
  const allowed = (id) => ids.has(id) && id !== start && id !== exit;
  need(allowed(key), 'key is in the start, the exit or nowhere');
  need(enemies.length === ENEMIES, 'wrong number of enemies');
  need(enemies.every((e) => allowed(e.room)), 'enemy is in the start, the exit or nowhere');
  return problems;
}

// ---------- Layout ----------

function makePlan() {
  const rooms = [];
  const edges = [];
  const at = new Map();
  const addRoom = (x, y) => {
    const id = rooms.length;
    rooms.push({ id, x, y });
    at.set(`${x},${y}`, id);
    return id;
  };
  return { rooms, edges, at, addRoom };
}

function makeLayout(rng) {
  const { rooms, edges, at, addRoom } = makePlan();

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
  for (let i = 0; i < SIDE_TRIES; i++) {
    const from = pick(rooms, rng);
    const [dx, dy] = pick([[1, 0], [-1, 0], [0, 1], [0, -1]], rng);
    const sx = from.x + dx;
    const sy = from.y + dy;
    if (sx < 0 || sy < 0 || sx >= GRID || sy >= GRID || at.has(`${sx},${sy}`)) continue;
    edges.push({ a: from.id, b: addRoom(sx, sy), locked: false });
  }

  return { rooms, edges, path };
}

// Stored layout, used only if every attempt is rejected: a route of 7 rooms and 3 side rooms.
function fallbackLayout() {
  const { rooms, edges, addRoom } = makePlan();
  const path = [[1, 0], [1, 1], [2, 1], [2, 2], [3, 2], [3, 3], [3, 4]].map(([x, y]) => addRoom(x, y));
  for (let i = 1; i < path.length; i++) edges.push({ a: path[i - 1], b: path[i], locked: false });
  for (const [from, x, y] of [[0, 2, 0], [1, 0, 1], [4, 4, 2]]) {
    edges.push({ a: path[from], b: addRoom(x, y), locked: false });
  }
  return { rooms, edges, path };
}

// ---------- Door, key and enemies ----------

function furnish(seed, text, attempt, { rooms, edges, path }) {
  const start = path[0];
  const exit = path[path.length - 1];

  // 3. Lock one door on the route and put the key on the start's side of it.
  // The first door can be locked only if the start has a side room to hold the key.
  // Every later door has path[1] before it, so there is always a choice.
  const options = [];
  for (let i = 0; i < path.length - 1; i++) { // the first edges are the route, in order
    const shut = edges.map((e, n) => ({ ...e, locked: n === i }));
    const before = reach(shut, start, false);
    const keyRooms = rooms.map((r) => r.id).filter((id) => id !== start && before.has(id));
    if (keyRooms.length) options.push({ door: i, keyRooms });
  }
  const lockRng = stream(text, 'lock', attempt);
  const { door, keyRooms } = pick(options, lockRng);
  edges[door].locked = true;
  const key = pick(keyRooms, lockRng);

  // 4. Enemies, one to a room.
  const enemyRng = stream(text, 'enemies', attempt);
  const candidates = rooms.map((r) => r.id).filter((id) => id !== start && id !== exit);
  const enemies = shuffle(candidates, enemyRng)
    .slice(0, ENEMIES)
    .map((room) => ({ room, hp: 2 + Math.floor(enemyRng() * 3) }));

  return { seed, rooms, edges, path, start, exit, key, enemies };
}

// ---------- Generate ----------

// For batch tests: the floor, plus what was thrown away to get it.
export function generateWithReport(input) {
  const { text, seed } = readSeed(input);
  const rejected = { path: 0, rooms: 0, rules: 0 };
  for (let attempt = 0; attempt < MAX_ATTEMPTS; attempt++) {
    // A rejected attempt draws again from this seed, never from a neighbour's.
    const layout = makeLayout(stream(text, 'layout', attempt));
    if (layout.path.length < MIN_PATH) { rejected.path++; continue; }
    if (layout.rooms.length < MIN_ROOMS) { rejected.rooms++; continue; }
    const level = furnish(seed, text, attempt, layout);
    if (checkLevel(level).length) { rejected.rules++; continue; }
    return { level, attempts: attempt + 1, rejected, fallback: false };
  }
  const level = furnish(seed, text, MAX_ATTEMPTS, fallbackLayout());
  return { level, attempts: MAX_ATTEMPTS, rejected, fallback: true };
}

export function generate(seed) {
  return generateWithReport(seed).level;
}
