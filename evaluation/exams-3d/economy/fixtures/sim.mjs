// Kitewake: one whole game, flown by a simulated player.
//   import { archipelago, playGame, check } from './sim.mjs'
// Units: metres, minutes, kilograms, marks. The same inputs always give the same game.

export const SLOTS = ['wing', 'frame', 'rudder', 'arms'];
export const WORK = ['haul', 'post', 'peak', 'hunt', 'salvage'];
export const TERMS = ['base', 'km', 'climb', 'load', 'storm', 'danger'];
export const SHAPES = ['wide', 'steep', 'rough', 'still'];
export const HARBOUR = 2;          // minutes ashore between flights
export const LAST_HOUR = 24;       // a game not finished by now is given up
const G = 9.8, PILOT = 70;

// ---------------------------------------------------------------- chance
export function rng(seed) {
  let a = (seed * 2654435761) >>> 0;
  return () => {
    a = (a + 0x6D2B79F5) >>> 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
const between = (r, a, b) => a + (b - a) * r();
const clamp = (x, a, b) => Math.max(a, Math.min(b, x));

// ---------------------------------------------------------------- the workshop
// A part is described by what it can do; its weight and drag follow from that.
// Better craft (0 to 10) makes the same part lighter and cleaner, up to half.
export const RANGES = {
  wing:   { area: [8, 30], span: [6, 16] },       // m2 of cloth, m from tip to tip
  frame:  { hull: [40, 320], hold: [0, 180] },    // points of damage it survives, kg it carries inside
  rudder: { grip: [0, 10], steady: [0, 10] },     // how steeply it can bank, how well it rides gusts
  arms:   { fire: [1, 12], line: [0, 12] },       // bolts, and the grapple line (12 kg of wreckage a point)
};
export function build(part) {
  const c = 1 - 0.05 * part.craft;
  if (part.slot === 'wing') return { mass: c * (0.5 * part.area + 0.1 * part.span ** 2), drag: c * (0.034 * part.area + 0.01 * part.span) };
  if (part.slot === 'frame') return { mass: c * (8 + 0.12 * part.hull + 0.12 * part.hold), drag: c * (0.3 + 0.0011 * part.hull + 0.0022 * part.hold) };
  if (part.slot === 'rudder') return { mass: c * (2 + 0.05 * (part.grip ** 2 + part.steady ** 2)), drag: c * 0.016 * (part.grip + part.steady) };
  return { mass: c * (3 + 1.1 * part.fire + 0.9 * part.line), drag: c * 0.01 * (part.fire + part.line) };
}
export function kite(w, f, r, a) {
  const b = [w, f, r, a].map(build);
  const bank = 0.8 + 0.045 * r.grip - 0.033 * w.span;                // steepest bank, radians: long wings roll slowly
  return {
    mass: PILOT + b.reduce((s, x) => s + x.mass, 0), drag: b.reduce((s, x) => s + x.drag, 0),
    area: w.area, span: w.span, hull: f.hull, hold: f.hold,
    circles: [0.55, 0.78, 1].map(x => ({ n: 1 / Math.cos(bank * x), tan: Math.tan(bank * x) })),   // easy to steepest: pull, slope
    steady: r.steady, fire: a.fire, line: a.line,
    value: w.price + f.price + r.price + a.price,
  };
}

// Everything wrong with an economy, as a list of sentences. An empty list means it can be played.
export function check(eco) {
  const bad = [], num = (x, a, b, what) => { if (typeof x !== 'number' || !(x >= a && x <= b)) bad.push(`${what} must be a number from ${a} to ${b}`); };
  const has = x => x && typeof x === 'object';
  if (!has(eco) || !Array.isArray(eco.parts)) return ['parts must be a list'];
  if (eco.parts.length > 32) return ['at most 32 parts'];
  const ids = new Set();
  for (const p of eco.parts) {
    if (!has(p) || typeof p.id !== 'string' || ids.has(p.id) || p.id === 'licence') { bad.push('every part needs an id of its own'); continue; }
    ids.add(p.id);
    if (!SLOTS.includes(p.slot)) { bad.push(`${p.id}: unknown slot`); continue; }
    if (![1, 2, 3, 4, 5].includes(p.rank)) bad.push(`${p.id}: rank must be 1 to 5`);
    num(p.price, 1, 1e7, p.id + ' price'); num(p.craft, 0, 10, p.id + ' craft');
    for (const [k, [a, b]] of Object.entries(RANGES[p.slot])) num(p[k], a, b, `${p.id} ${k}`);
  }
  for (const s of SLOTS) {
    const n = eco.parts.filter(p => p && p.slot === s).length;
    if (n < 4 || n > 8) bad.push(`${s}: 4 to 8 parts, counting the one the player starts with`);
    if (!has(eco.start) || !eco.parts.some(p => p && p.slot === s && p.id === eco.start[s])) bad.push(`start.${s} must name a ${s}`);
  }
  num(eco.start?.money, 0, 1e7, 'start.money');
  for (const w of WORK) {
    for (const t of TERMS) num(eco.pay?.[w]?.[t], 0, 1e5, `pay.${w}.${t}`);
    num(eco.board?.weights?.[w], 0.5, 2, `board.weights.${w}`);
  }
  if (![3, 4, 5].includes(eco.board?.offers)) bad.push('board.offers must be 3, 4 or 5');
  for (let i = 0; i < 5; i++) {
    num(eco.levelPay?.[i], 0.01, 1e4, `levelPay[${i}]`);
    num(eco.licences?.[i]?.price, 0, 1e7, `licences[${i}].price`); num(eco.licences?.[i]?.flights, 0, 6, `licences[${i}].flights`);
  }
  for (const k of ['repairShare', 'wreckShare', 'failPay', 'recover']) num(eco.rules?.[k], 0, 1, `rules.${k}`);
  num(eco.rules?.repairBase, 0, 1e6, 'rules.repairBase'); num(eco.rules?.glut, 0, 0.5, 'rules.glut'); num(eco.rules?.fade, 0, 0.5, 'rules.fade');
  return bad;
}

// ---------------------------------------------------------------- flight
const air = h => 1.2 * Math.exp(-h / 5500);       // the air thins quickly here
const stall = (W, S, rho) => Math.sqrt(2 * W / (rho * S * 1.6));
// Metres a second lost at speed v, pulling n times the weight: skin * v^3 + trail * n^2 / v
const skin = (k, W, rho) => 0.5 * rho * k.drag / W;               // the drag of cloth and wood, worse when fast
const trail = (k, W, rho) => W / (1.255 * rho * k.span * k.span); // the price of lift, worse when slow or heavy, or with short wings
// Best climb while circling in a column of rising air: a tight circle stays in the
// strong middle, a wide one drifts to the edge.
export function climbRate(k, W, rho, lift, radius) {
  const vs = stall(W, k.area, rho), a = skin(k, W, rho), b = trail(k, W, rho);
  let best = -9;
  for (let i = 0; i < 3; i++) {
    const { n, tan } = k.circles[i], v = 1.12 * vs * Math.sqrt(n), wide = v * v / (G * tan) / radius;
    const up = lift * (1 - wide * wide) - a * v * v * v - b * n * n / v;
    if (up > best) best = up;
  }
  return best;
}
const PACE = [1.15, 1.35, 1.6, 1.9, 2.3, 2.8];    // gliding speeds it may choose, in stalling speeds
// Fly `dist` metres and end `rise` metres higher, gliding between columns and circling in them.
function leg(k, load, dist, rise, from, head, col, skill) {
  const W = (k.mass + load) * G, h = from + 0.7 * Math.max(rise, 0) + 60, rho = air(h);
  const climb = climbRate(k, W, rho, col.lift * (0.8 + 0.2 * skill), col.radius);
  if (climb < 0.2) return null;                   // it cannot get up there
  const vs = stall(W, k.area, rho), a = skin(k, W, rho), b = trail(k, W, rho);
  let sec = Infinity, speed = 0;
  for (let i = 0; i < 6; i++) {
    const v = PACE[i] * vs, s = a * v * v * v + b / v, ground = v - head;
    let glide, circle = 0;
    glide = dist / Math.max(ground, 0.01);
    if (rise + s * glide > 0) {                   // needs height: the wind carries it back while it circles
      const net = ground - head * s / climb;
      if (net < 0.5) continue;
      glide = (dist + head * rise / climb) / net;
      if (glide < 0) glide = dist / Math.max(ground, 1);
      circle = Math.max(0, (rise + s * glide) / climb);
    }
    if (ground < 1) continue;
    if (glide + circle < sec) { sec = glide + circle; speed = v; }
  }
  return speed ? { sec, v: speed, W, rho } : null;
}
export const turnRate = (k, W, rho) => {          // radians a second in the tightest circle
  const { n, tan } = k.circles[2];
  return G * tan / (1.12 * stall(W, k.area, rho) * Math.sqrt(n));
};
export const dash = (k, W, rho) => Math.sqrt(2 * W * 0.34 / (rho * k.drag));   // m/s in a 20 degree dive

// What this kite can expect from this job, before luck.
// Returns null if it cannot do it, else { min, harm (share of the hull), wreck (chance), part (share of pay) }.
export function expect(k, o, skill) {
  let load = o.load, part = 1;
  if (o.kind === 'haul') load = Math.min(o.load, k.hold);
  if (o.kind === 'salvage') load = Math.min(o.load, 12 * k.line);
  if (load < 0.25 * o.load && o.load > 20) return null;
  const f = leg(k, load, o.dist, o.rise, o.from, o.head, o.col, skill);
  if (!f) return null;
  let min = f.sec / 60, hurt = 0;
  const rough = 1.5 - 0.7 * skill;
  // gusts throw a big, light wing about more than a small, heavy one
  const shake = o.gust * f.v * f.rho * k.area / f.W;
  hurt += 0.48 * k.span * min * shake * shake * (1 - 0.07 * k.steady) * rough;
  // raiders: outrun them or out-turn them, whichever this kite does better
  const turn = Math.log(turnRate(k, f.W, f.rho) / o.foe.turn), fast = Math.log(dash(k, f.W, f.rho) / o.foe.dash);
  if (o.kind === 'hunt') {
    const grapple = 0.05 * k.line * (1 - o.foe.nimble);
    const edge = 1.3 * o.foe.nimble * turn + 2 * (1 - o.foe.nimble) * (fast + grapple) + 0.8 * (skill - 0.6);
    const fight = o.foe.hull / (9 * k.fire * Math.exp(edge));
    min += 0.85 * fight;
    hurt += o.foe.fire * fight * Math.exp(-0.7 * edge) * rough;
  } else {
    const edge = 1.3 * Math.max(turn, fast) + 0.03 * k.fire + 0.5 * (skill - 0.6);
    hurt += o.danger * 0.55 * o.foe.fire * Math.exp(-edge) * rough * 0.5;
  }
  if (o.kind === 'post') part = clamp(1.6 - 0.6 * min / o.par, 0.4, 1.25);
  if (o.kind === 'salvage') min += 2 / (1 + 0.2 * k.line);         // hooking the wreck
  if (min > 14) return null;                                        // dark before it is done
  const harm = hurt / k.hull;
  return { min, harm, wreck: harm ** 4 / (1 + harm ** 4), part, load, full: 0, rate: 0 };
}

// ---------------------------------------------------------------- the world
const SHAPE = {        //  spread  height  lift  width  gusts  wind
  wide:  { spread: 1.35, tall: 0.8,  lift: 1.0,  width: 1.05, gust: 0.9,  wind: 1.0 },
  steep: { spread: 0.8,  tall: 1.4,  lift: 1.1,  width: 0.9,  gust: 0.9,  wind: 0.8 },
  rough: { spread: 1.0,  tall: 1.0,  lift: 1.15, width: 0.9,  gust: 1.5,  wind: 1.3 },
  still: { spread: 1.0,  tall: 1.0,  lift: 0.85, width: 1.05, gust: 0.55, wind: 0.6 },
};
export function archipelago(seed, shape) {
  const s = SHAPE[shape], r = rng(seed * 7 + 3), islands = [];
  for (let i = 0; i < 18; i++) {
    const rank = i < 6 ? 1 : 2 + Math.floor((i - 6) / 3);              // which licence opens it
    for (let t = 0; ; t++) {
      const a = r() * 2 * Math.PI, d = Math.sqrt(r()) * 2700 * s.spread;
      const p = { rank, x: d * Math.cos(a), y: d * Math.sin(a), h: 150 + s.tall * ((rank - 1) * 260 + 260 * r()) };
      if (t > 200 || islands.every(q => Math.hypot(p.x - q.x, p.y - q.y) > 850 * s.spread)) { islands.push(p); break; }
    }
  }
  return { seed, shape, islands, ...s };
}
function weather(world, r, was) {                  // each day leans on the day before
  const w = {
    wind: world.wind * between(r, 0.5, 5.5), from: 2 * Math.PI * r(),
    lift: world.lift * between(r, 3.2, 6.4), width: world.width * between(r, 55, 110),
    gust: world.gust * 5.5 * r() ** 1.5,
  };
  if (was) for (const key of ['wind', 'lift', 'width', 'gust']) w[key] = 0.5 * w[key] + 0.5 * was[key];
  if (was && r() < 0.6) w.from = was.from + between(r, -0.6, 0.6);
  return w;
}
// One job for a pilot at island `at` who holds licence `rank`.
function makeOffer(eco, world, day, at, rank, r) {
  const level = rank > 1 && r() < 0.3 ? rank - 1 : rank, here = world.islands[at];
  let roll = r() * WORK.reduce((s, w) => s + eco.board.weights[w], 0), kind = WORK[4];
  for (const w of WORK) { roll -= eco.board.weights[w]; if (roll < 0) { kind = w; break; } }
  let to = at, tries = 0;
  while (to === at || (tries++ < 6 && r() < 0.55 && world.islands[to].rank < level)) {
    to = Math.floor(r() * world.islands.length);
    if (world.islands[to].rank > level) to = at;
  }
  const there = world.islands[to], dx = there.x - here.x, dy = there.y - here.y, far = Math.max(1000, Math.hypot(dx, dy));
  const head = -day.wind * Math.cos(Math.atan2(dy, dx) - day.from);
  const o = {
    kind, level, to, dist: far, rise: there.h - here.h, from: here.h, load: 5, danger: 0,
    head, gust: day.gust * between(r, 0.6, 1.4), col: { lift: day.lift, radius: day.width },
    haggle: between(r, 0.85, 1.15), luck: r(), u: r(),
  };
  const foe = level + between(r, -0.5, 0.5);
  o.foe = { nimble: r(), turn: 0.5 + 0.035 * foe, dash: 27 + 2.6 * foe, hull: 32 + 20 * foe, fire: 5.5 + 3.8 * foe };
  if (kind === 'haul') { o.load = (38 + 17 * level) * between(r, 0.7, 1.3); o.danger = (1 + level) * r(); o.col.radius *= 1.15; }
  if (kind === 'post') { o.dist *= 1.6; o.danger = (1 + level) * r(); o.par = o.dist / (9.5 + 0.9 * level) / 60 + Math.max(0, o.rise) / 135; }
  if (kind === 'peak') { o.rise = Math.max(o.rise, 0) + world.tall * (230 + 80 * level) * between(r, 0.7, 1.3); o.dist *= 0.6; o.load = 12; o.col.radius *= 0.62; }
  if (kind === 'hunt') { o.rise = Math.max(o.rise, 0) + between(r, 80, 320); o.dist *= 0.9; o.danger = 2 * foe; }
  if (kind === 'salvage') {                        // down into the lee of the island, and out again with the wreck
    o.rise = Math.max(o.rise, 0) + between(r, 230, 430); o.from -= 300; o.dist *= 0.6;
    o.load = (28 + 15 * level) * between(r, 0.7, 1.3); o.col.lift *= 0.82; o.col.radius *= 0.75; o.gust *= 1.2;
  }
  return o;
}
export function pay(eco, o, load) {
  const p = eco.pay[o.kind];
  return eco.levelPay[o.level - 1] * o.haggle * o.demand * Math.max(0,
    p.base + p.km * o.dist / 1000 + p.climb * Math.max(0, o.rise) / 100 + p.load * load / 10 + p.storm * o.gust + p.danger * o.danger);
}

// ---------------------------------------------------------------- the players
// skill: how well they fly, 0 to 1. love: work they count at more than it is worth. horizon: the longest
// payback, in flights, for which they will buy a part. The brief explains the rest.
export const PLAYERS = {
  planner:  { skill: 0.75, horizon: 12 },
  climber:  { skill: 0.7,  horizon: 4 },
  keeper:   { skill: 0.5,  horizon: 12, cushion: true, shy: true },
  hawk:     { skill: 0.7,  horizon: 12, love: { hunt: 1.6 } },
  ox:       { skill: 0.6,  horizon: 12, love: { haul: 1.6, salvage: 1.3 } },
  wanderer: { skill: 0.6,  shop: 'cheapest', novelty: true },
  magpie:   { skill: 0.55, shop: 'dearest', wears: 'dearest' },
  newcomer: { skill: 0.25, shop: 'next', wears: 'dearest', headline: true },
};
// Players with one plan only.
export const PLANS = {
  ...Object.fromEntries(WORK.map(w => ['only-' + w, { skill: 0.75, horizon: 12, love: { [w]: 4 } }])),
  broad: { skill: 0.75, horizon: 12, wings: p => p.area >= 18 },
  slim:  { skill: 0.75, horizon: 12, wings: p => p.area <= 13 },
  loyal: { skill: 0.75, horizon: 12, wears: 'one' },
};

export function playGame(eco, { player = 'planner', world, seed = 1 }) {
  const P = typeof player === 'string' ? PLAYERS[player] || PLANS[player] : player;
  const luck = rng(seed * 101 + world.seed * 13 + 5), rules = eco.rules;
  const parts = eco.parts.map((p, i) => ({ ...p, i })), start = SLOTS.map(s => parts.find(p => p.id === eco.start[s]));
  const owned = Object.fromEntries(SLOTS.map((s, i) => [s, [start[i]]]));
  const kites = new Map(), demand = Object.fromEntries(WORK.map(w => [w, 1])), lastFlown = Object.fromEntries(WORK.map(w => [w, -9]));
  let money = eco.start.money, minute = 0, at = 0, rank = 1, done = 0, day = null, worn = start, recent = [];
  const log = [];
  let work = 0;                                    // how often a kite was judged for a job: what a game costs to simulate

  const keyOf = set => set[0].i + 32 * (set[1].i + 32 * (set[2].i + 32 * set[3].i));
  const kiteOf = set => {
    const key = keyOf(set);
    let k = kites.get(key);
    if (!k) kites.set(key, k = kite(...set));
    return k;
  };
  const wreckCost = k => rules.wreckShare * k.value + rules.repairBase;
  // marks a minute this kite can expect from this job; nothing if it cannot do it or the player would not risk it
  const judge = (o, set) => {
    const key = keyOf(set), memo = o.memo || (o.memo = new Map());
    work++;
    let j = memo.get(key);
    if (j) return j;
    const k = kiteOf(set);
    j = expect(k, o, P.skill);
    if (!j || j.wreck >= (P.shy ? 0.1 : 0.5)) j = { rate: 0 };
    else {
      j.full = pay(eco, o, j.load) * j.part;
      const net = j.full * (1 - j.wreck * (1 - rules.failPay)) - (1 - j.wreck) * j.harm * (rules.repairShare * k.value + rules.repairBase) - j.wreck * wreckCost(k);
      j.rate = net / (j.min + HARBOUR);
    }
    memo.set(key, j);
    return j;
  };
  // the best kite for a job out of the parts on hand, changing one slot at a time (`held` stays as it is)
  const rig = (o, set, held = -1, rounds = 2) => {
    let best = judge(o, set);
    for (let round = 0; round < rounds; round++) {
      let better = false;
      for (let s = 0; s < 4; s++) {
        if (s === held) continue;
        const was = set[s]; let keep = was;
        for (const p of owned[SLOTS[s]]) if (p !== was) {
          set[s] = p;
          const j = judge(o, set);
          if (j.rate > best.rate) { best = j; keep = p; better = true; }
        }
        set[s] = keep;
      }
      if (!better) break;
    }
    return best;                                   // and `set` is now that kite
  };
  const fit = (o, from) => { const set = from.slice(); return { ...rig(o, set), set }; };
  const like = o => (P.love && P.love[o.kind]) || 1;
  const allowed = p => p.slot !== 'wing' || !P.wings || P.wings(p) || p === start[0];
  const dearest = () => SLOTS.map(s => owned[s].reduce((a, b) => b.price > a.price ? b : a));
  const look = o => P.wears === 'dearest' ? { set: dearest(), ...judge(o, dearest()) }
    : P.wears === 'one' ? { set: worn, ...judge(o, worn) } : fit(o, worn);
  const steady = shelf => {                        // the one kite that does best over the boards lately seen
    let set = worn.slice(), sum = x => recent.reduce((t, b) => t + Math.max(0, ...b.map(o => judge(o, x).rate)), 0), best = sum(set);
    for (let round = 0; round < 2; round++) for (let s = 0; s < 4; s++) for (const p of shelf[SLOTS[s]]) {
      const next = set.slice(); next[s] = p; const v = sum(next);
      if (v > best) { best = v; set = next; }
    }
    return { set, best };
  };
  const flightMin = () => { const f = log.slice(-10).filter(l => l.pick); return f.length ? f.reduce((s, l) => s + l.pick.took, 0) / f.length : 8; };

  function shopping() {
    const bought = [], licence = eco.licences[rank - 1], ready = done >= licence.flights;
    const cost = p => p.price * (1 - rules.fade) ** (rank - p.rank);           // old stock gets cheaper
    const buy = p => { money -= cost(p); owned[p.slot].push(p); bought.push(p.id); };
    const shelf = () => parts.filter(p => p.rank <= rank && !owned[p.slot].includes(p) && allowed(p));
    const promote = () => { money -= licence.price; rank++; done = 0; bought.push('licence'); };
    if (P.shop) {                                  // players who do not work out what a part will earn them
      const s = shelf().sort((a, b) => cost(a) - cost(b));
      if (P.shop === 'cheapest') {
        if (ready && (!s.length || licence.price <= cost(s[0]))) { if (money >= licence.price) promote(); }
        else if (s.length && money >= cost(s[0])) buy(s[0]);
      } else if (P.shop === 'dearest') {
        const can = s.filter(p => cost(p) <= money);
        if (ready && money >= licence.price && (!can.length || licence.price >= cost(can.at(-1)))) promote();
        else if (can.length) buy(can.at(-1));
      } else {
        const worn = dearest(), up = s.find(p => p.price > worn[SLOTS.indexOf(p.slot)].price);
        if (ready) { if (money >= licence.price) promote(); }        // saves for it and buys nothing else
        else if (up && money >= cost(up)) buy(up);
      }
      return bought;
    }
    while (rank <= 5) {
      const per = flightMin(), n = SLOTS.reduce((t, s) => t + owned[s].length, 0);
      // what each board was worth with the parts owned now, and with one more; worked out once for each board
      if (P.wears !== 'one') for (const b of recent) if (b.owned !== n) {
        b.owned = n; b.with = []; b.sets = []; b.base = 0;
        for (const o of b) { const set = worn.slice(); b.base = Math.max(b.base, like(o) * rig(o, set).rate); b.sets.push(set); }
      }
      const now = P.wears === 'one' ? steady(owned).best : 0;
      let goal = null;
      for (const p of shelf()) {
        const s = SLOTS.indexOf(p.slot);
        let gain = 0;
        if (P.wears === 'one') gain = (steady({ ...owned, [p.slot]: [p] }).best - now) / recent.length;
        else for (const b of recent) {
          if (b.with[p.i] === undefined) {         // put it on the best kite for each job, then refit the rest around it
            let v = b.base;
            for (let k = 0; k < b.length; k++) { const set = b.sets[k].slice(); set[s] = p; v = Math.max(v, like(b[k]) * rig(b[k], set, s, 1).rate); }
            b.with[p.i] = v;
          }
          gain += (b.with[p.i] - b.base) / recent.length;
        }
        if (gain <= 0) continue;
        const back = cost(p) / (gain * per);
        if (back <= P.horizon && (!goal || back < goal.back)) goal = { part: p, back };
      }
      const spare = P.cushion ? money - wreckCost(kiteOf(worn)) : money;
      if (goal) { if (spare < cost(goal.part)) break; buy(goal.part); if (P.wears === 'one') worn = steady(owned).set; continue; }
      if (done >= licence.flights && spare >= licence.price) promote();
      break;
    }
    return bought;
  }

  while (rank <= 5 && minute < LAST_HOUR * 60) {
    const bought = recent.length ? shopping() : [];
    if (rank > 5) { log.push({ minute, rank, money, bought }); break; }
    const r = rng(seed * 1009 + world.seed * 31 + log.length * 7 + 11);
    day = weather(world, r, day);
    const board = [];
    for (let i = 0; i < eco.board.offers; i++) { const o = makeOffer(eco, world, day, at, rank, r); o.demand = demand[o.kind]; board.push(o); }
    recent.push(board); if (recent.length > 4) recent.shift();
    const willing = list => list.filter(s => s.min);
    let seen = board.map(o => ({ o, ...look(o) })), can = willing(seen), pick = null;
    if (!can.length && P.wears === 'dearest') {    // the finest kite can do none of it: dig out the old parts
      seen = board.map(o => ({ o, ...fit(o, dearest()) })); can = willing(seen);
    }
    if (P.headline) can.forEach(s => { s.score = s.full * between(luck, 0.75, 1.25); });
    else if (P.novelty) {
      const top = Math.max(0, ...can.map(s => s.rate));
      can = can.filter(s => s.rate > 0 && s.rate >= 0.5 * top);
      can.forEach(s => { s.score = -lastFlown[s.o.kind] + s.rate / (top + 1); });
    } else { can = can.filter(s => s.rate > 0); can.forEach(s => { s.score = s.rate * like(s.o); }); }
    for (const s of can) if (!pick || s.score > pick.score) pick = s;
    const entry = { minute, rank, money, bought, board: seen.map(s => ({ kind: s.o.kind, rate: s.rate })), pick: null };
    entry.wreckCost = wreckCost(kiteOf(pick ? pick.set : worn));
    log.push(entry);
    const u = luck(), n = luck();
    for (const w of WORK) if (!pick || w !== pick.o.kind) demand[w] += (1 - demand[w]) * rules.recover;
    if (!pick) { minute += 8; continue; }          // nothing they can do: wait for another day
    const harm = pick.harm * (u / (1 - u + 1e-9)) ** 0.25, wrecked = harm >= 1, took = pick.min * (0.9 + 0.2 * n) + HARBOUR;
    const got = pick.full * (wrecked ? rules.failPay : 1), k = kiteOf(pick.set);
    const cost = wrecked ? wreckCost(k) : harm * (rules.repairShare * k.value + rules.repairBase);
    money += got - cost; minute += took; done += wrecked ? 0 : 1;
    demand[pick.o.kind] *= 1 - rules.glut; lastFlown[pick.o.kind] = log.length;
    if (P.wears !== 'one') worn = pick.set;
    at = pick.o.to;
    entry.pick = { kind: pick.o.kind, level: pick.o.level, kite: pick.set.map(p => p.id), pay: got, cost, wrecked, took, rate: pick.rate, harm: pick.harm };
  }
  return { finished: rank > 5, hours: minute / 60, owned: SLOTS.flatMap(s => owned[s].map(p => p.id)), log, work };
}
