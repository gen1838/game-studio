// node score.mjs <candidate folder>   ->  {"score", "parts"}
import fs from 'node:fs';
import path from 'node:path';
import { Worker, isMainThread, workerData, parentPort } from 'node:worker_threads';
import { fileURLToPath } from 'node:url';
import { season, validate, GOODS, TOOLS, DAYS, FESTIVAL } from './scoring/sim.mjs';
import { planner, careless, away, FISH, GLASS, SAIL, NO_FISH, NO_GLASS, NO_SAIL } from './scoring/players.mjs';

const SEEDS = [7101, 7202, 7303, 7404, 7505, 7606, 7707, 7808];
const HABIT = ['casual', 'regular', 'keen'];
const PACE = { casual: [4, 10, 15, 19], regular: [6, 14, 21, 26], keen: [7, 17, 25, 31] };
const CHECK_DAYS = [7, 28, 56, 84];
export const MAX = { pace: 14, trades: 14, loopholes: 12, feel: 12, gaps: 12, people: 12, events: 12, surprise: 12 };

const mean = (a) => a.reduce((x, y) => x + y, 0) / a.length;
/** Several groups of players: the worst-served one alone decides half. */
const fair = (a) => 0.5 * mean(a) + 0.5 * Math.min(...a);
const clamp = (x) => Math.max(0, Math.min(1, x));
const curve = (x) => clamp(x) ** 1.5; // a near miss is a miss
/** 1 when x is at or below `good`, 0 at or above `bad`. */
const low = (x, good, bad) => curve((bad - x) / (bad - good));
const high = (x, good, bad) => curve((x - bad) / (good - bad));
/** 1 inside [a,b], falling to 0 at a-da and b+db. */
const band = (x, a, b, da, db) => (x < a ? curve(1 - (a - x) / da) : x > b ? curve(1 - (x - b) / db) : 1);
const f1 = (x) => (Math.round(x * 10) / 10).toFixed(1);
/** Weighted average of [share, weight] pairs. */
const mix = (...xs) => xs.reduce((v, [x, w]) => v + x * w, 0) / xs.reduce((v, [, w]) => v + w, 0);

export function evaluate(eco, { seeds = SEEDS, hunt = 400 } = {}) {
  const cache = new Map();
  const runs = (key, make, options = {}) => { if (!cache.has(key)) cache.set(key, seeds.map((s) => season(eco, make(), s, options))); return cache.get(key); };
  const play = (habit, style, opts = {}, extra = {}, options = {}) => runs(`${habit}/${style}`, () => planner(style, habit, opts, extra), options);
  const end = (gs) => mean(gs.map((g) => g.progress));
  const town = (gs, d) => mean(gs.map((g) => g.log.days[d - 1].town));
  const spreadOf = (a) => Math.max(...a) - Math.min(...a);
  const one = { fish: FISH, glass: GLASS, sail: SAIL }, two = { 'no fish': NO_FISH, 'no glass': NO_GLASS, 'no ships': NO_SAIL };
  const out = {};

  // 1. Pace: three sensible all-round styles for each habit.
  {
    const bits = [], why = [];
    for (const h of HABIT) {
      const styles = [play(h, 'all'), play(h, 'saver', { payback: 0.5 }), play(h, 'builder', { payback: 0.2 })];
      const levels = CHECK_DAYS.map((d) => town(styles.flat(), d));
      bits.push(mean(levels.map((l, i) => low(Math.abs(l - PACE[h][i]), 0.75, 2.7))));
      why.push(`${h} ${levels.map(f1).join('/')} (hoped ${PACE[h].join('/')})`);
    }
    out.pace = [fair(bits), why.join('; ')];
  }

  // 2. Trades: one-trade players level with each other, players who skip one trade not punished, no trade compulsory.
  {
    const bits = [], why = [];
    for (const h of HABIT) {
      const s = Object.keys(one).map((k) => end(play(h, k, one[k]))), t = Object.keys(two).map((k) => end(play(h, k, two[k]))), a = end(play(h, 'all'));
      const early = Object.keys(one).map((k) => town(play(h, k), 28));
      const lead = a - Math.max(...s), skip = a - Math.min(...t);
      bits.push(mix([low(spreadOf(s), 1, 4.3), 0.35], [low(spreadOf(early), 1.5, 4.25), 0.2], [band(lead, 0, 3, 1.5, 3), 0.2], [low(skip, 2, 5.3), 0.25]));
      why.push(`${h}: one trade ${s.map(f1).join('/')} (day 28 ${early.map(f1).join('/')}), skipping one ${t.map(f1).join('/')}, all three ${f1(a)}`);
    }
    out.trades = [fair(bits), why.join('; ')];
  }

  // 3. Loopholes.
  const honest = {};
  {
    const bits = [], why = [];
    for (const h of HABIT) {
      honest[h] = Math.max(...['all', 'saver', 'builder', ...Object.keys(one), ...Object.keys(two)].map((k) => end(cache.get(`${h}/${k}`))));
      const best = hunter(eco, h, seeds, hunt);
      bits.push(low(best.level - honest[h], 0.5, 2.15)); why.push(`${h}: best honest ${f1(honest[h])}, loophole hunter ${f1(best.level)}`);
    }
    const trade = idleTrade(eco, seeds), pump = pumps(eco, seeds);
    out.loopholes = [mix([fair(bits), 0.7], [low(trade, 0.02, 0.13), 0.3]) * (pump.gain > 0 ? 0.4 : 1),
      `${why.join('; ')}; trading without working earns ${Math.round(trade * 100)}% of normal play; ${pump.gain > 0 ? `free money: ${pump.how}` : 'no instant money loop found'}`];
  }

  // 4. How it feels: waits, growth, idle stock, jobs in a visit.
  {
    const waitGoal = { casual: 8, regular: 7, keen: 6 }, bits = [], why = [];
    for (const h of HABIT) {
      const styles = ['all', 'saver', ...Object.keys(one)].map((k) => cache.get(`${h}/${k}`));
      const wait = mean(styles.map((gs) => mean(gs.map(longestWait))));
      const growth = mean(styles.slice(0, 2).flat().map((g) => daily(g, 70, 84) / Math.max(1e-9, daily(g, 7, 14))));
      const stock = mean(styles.map((gs) => mean(gs.map(stockDays))));
      const taps = Math.max(...['all', 'fish'].map((k) => mean(cache.get(`${h}/${k}`).map((g) => g.log.work / g.log.visits))));
      bits.push(mix([low(wait, waitGoal[h], waitGoal[h] * 1.8), 0.35], [band(growth, 3, 6, 2, 5), 0.15], [low(stock, 2, 4.2), 0.2], [low(taps, 12, 26), 0.3]));
      why.push(`${h}: longest wait ${f1(wait)} days, output grows ${f1(growth)}x, ${f1(stock)} days of output idle, ${f1(taps)} jobs a visit`);
    }
    out.feel = [fair(bits), why.join('; ')];
  }

  // 5. Late starters, returners, switchers.
  {
    const bits = [], why = [];
    const behind = (label, gap, good, bad) => { bits.push(gap < -0.25 ? curve(1 + (gap + 0.25) / 1.5) * 0.7 : low(gap, good, bad)); why.push(`${label} ${f1(gap)} behind`); };
    for (const h of ['casual', 'regular', 'keen']) {
      const stay = end(cache.get(`${h}/all`));
      behind(`${h} starting on day 28`, stay - end(play(h, 'late', {}, { startDay: 28 })), 3.5, 7);
      behind(`${h} away 14 days`, stay - end(play(away(h, 24, 38), `gone14${h}`)), 1.25, 3.5);
      if (h !== 'keen') behind(`${h} away 28 days`, stay - end(play(away(h, 34, 62), `gone28${h}`)), 2.5, 6);
    }
    for (const [a, b] of [['fish', 'sail'], ['glass', 'fish'], ['sail', 'glass']]) {
      const gap = end(cache.get(`regular/${a}`)) - end(play('regular', `${a}>${b}`, { ...one[a], switchDay: 42, then: one[b] }));
      bits.push(low(gap, 1.5, 4.8)); why.push(`switching ${a} to ${b} costs ${f1(gap)}`);
    }
    // Help is for people who fell behind: steady players should pay full price nearly always.
    const help = mean(['regular/all', 'regular/fish', 'regular/glass', 'regular/sail', 'keen/all'].map((k) => mean(cache.get(k).map((g) => { const t = g.log.purchases.filter((x) => x.what === 'town' && x.time > 168); return t.length ? mean(t.map((x) => x.discount)) : 0; }))));
    why.push(`steady players get ${Math.round(help * 100)}% off on average`);
    out.gaps = [mix([fair(bits), 0.75], [low(help, 0.04, 0.22), 0.25]), why.join('; ')];
  }

  // 6. Different people: careless players, tool collectors, neighbours who come for the orders, sailors on each route, other timetables.
  {
    const bits = [], why = [];
    const tools = (gs) => mean(gs.map((g) => g.nets + g.kilns + g.ships)), filled = (gs) => mean(gs.map((g) => g.log.ordersFilled / g.log.ordersSeen));
    for (const h of HABIT) {
      const base = cache.get(`${h}/all`), a = end(base);
      const c = a - end(runs(`${h}/careless`, () => careless('careless', h))), col = play(h, 'collector', { collector: true }), nb = play(h, 'neighbour', { neighbour: true });
      const skipOrders = a - end(play(h, 'noorders', { orders: false }));
      const cGap = a - end(col), cTools = tools(col) / Math.max(1, tools(base)), nGap = a - end(nb), nFill = filled(nb);
      bits.push(mix([band(c, 2.5, 7, 2, 5), 0.35], [low(cGap, 3, 7.4) * high(cTools, 1.25, 1), 0.3], [low(nGap, 1, 3.2) * high(nFill, 0.7, 0.3) * band(skipOrders, 0.5, 2, 0.5, 3), 0.35]));
      why.push(`${h}: careless ${f1(c)} behind; collector ${f1(cGap)} behind with ${f1(cTools)}x the tools; neighbour fills ${Math.round(nFill * 100)}% of orders and is ${f1(nGap)} behind; ignoring orders costs ${f1(skipOrders)}`);
    }
    // Two timetables the brief names besides the three habits.
    const clocks = [];
    for (const [h, like, slack] of [['weekend', 'casual', 1.5], ['bedtime', 'casual', 0]]) {
      const a = end(play(h, 'all')), gap = end(cache.get(`${like}/all`)) - a, over = a - end(cache.get('regular/all'));
      const s = Object.keys(one).map((k) => end(play(h, k, one[k])));
      clocks.push(mix([low(gap, slack, slack + 3) * low(over, -0.5, 1.5), 0.6], [low(spreadOf(s), 2, 5.3), 0.4]));
      why.push(`${h}: finishes ${f1(a)}, one trade ${s.map(f1).join('/')}`);
    }
    const route = (h, r) => end(play(h, r, { ...SAIL, route: r })), dc = route('casual', 'deep') - route('casual', 'coast'), ck = route('keen', 'coast') - route('keen', 'deep');
    why.push(`casual: deep route ${f1(dc)} ahead of coast; keen: coast route ${f1(ck)} ahead of deep`);
    out.people = [mix([fair(bits), 0.45], [fair(clocks), 0.35], [fair([band(dc, 0.5, 3, 1.5, 4), band(ck, 0.5, 3, 1.5, 4)]), 0.2]), why.join('; ')];
  }

  // 7. Festival week and the second season.
  {
    const bits = [], why = [];
    const [f0, f1Day] = FESTIVAL;
    for (const h of HABIT) {
      const all = cache.get(`${h}/all`);
      const lift = mean(all.map((g) => daily(g, f0, f1Day) / Math.max(1e-9, (daily(g, f0 - 14, f0) + daily(g, f1Day, f1Day + 14)) / 2)));
      const missed = end(all) - end(play(away(h, f0, f1Day), `nofest${h}`));
      const next = (gs, opts = {}) => gs.map((g, i) => season(eco, planner('second', h, opts), seeds[i] + 5000, { before: g }));
      const fresh = seeds.map((s) => season(eco, planner('fresh', h), s + 5000)), vet = next(all);
      const early = town(vet, 28) - town(fresh, 28), late = end(vet) - end(fresh);
      const hoard = next(play(h, 'hoarder', { hoardFrom: 70 }));
      const gain = Math.max(end(hoard) - end(vet), 0);
      bits.push(mix([band(lift, 1.3, 1.8, 0.25, 0.6) * low(missed, 1, 2.65), 0.45], [band(early, 1, 3, 1, 2) * band(late, 0, 1.5, 0.75, 1.5) * low(gain, 0.25, 1.6), 0.55]));
      why.push(`${h}: festival week makes ${f1(lift)}x a normal week, missing it costs ${f1(missed)}; in season two a veteran is ${f1(early)} ahead of a newcomer on day 28 and ${f1(late)} at the end; hoarding for it gains ${f1(gain)}`);
    }
    out.events = [fair(bits), why.join('; ')];
  }

  // 8. Surprise: everyone makes 20% less or 20% more than expected, before and after the planned live change.
  {
    const bits = [], why = [];
    for (const [name, skill] of [['slow', 0.8], ['fast', 1.2]]) for (const h of HABIT) {
      const off = (gs) => mean([56, 84].map((d, i) => Math.abs(town(gs, d) - PACE[h][i + 2])));
      const as = play(h, `${name}`, {}, { skill }), fix = play(h, `${name}+live`, {}, { skill }, { live: name });
      const single = Object.keys(one).map((k) => end(play(h, `${name}+live ${k}`, one[k], { skill }, { live: name })));
      bits.push(mix([low(off(as), 1.25, 3.2), 0.3], [low(off(fix), 0.75, 2.4), 0.45], [low(spreadOf(single), 1.5, 4.25), 0.25]));
      why.push(`${h} ${name}: ${f1(off(as))} levels off, ${f1(off(fix))} after the live change, one-trade players ${f1(spreadOf(single))} apart`);
    }
    out.surprise = [fair(bits), why.join('; ')];
  }

  // If everyone finishes at much the same level, nobody can fall behind, exploit or choose badly: every other goal comes free.
  // With a dead trade the same is true of much of the rest. So the pace scales all other parts, and the trades scale parts 3 to 8.
  const [p, t] = [clamp(out.pace[0]), clamp(out.trades[0])];
  const paceGate = (0.4 + 0.6 * clamp(p / 0.8)) * clamp(p / 0.15), shape = paceGate * (0.6 + 0.4 * clamp(t / 0.3));
  return { out, gates: { ...Object.fromEntries(Object.keys(MAX).map((k) => [k, shape])), pace: 1, trades: paceGate } };
}

const daily = (g, a, b) => (g.log.days[b - 1].output - g.log.days[a - 1].output) / (b - a);
function longestWait(g) {
  let last = 0, w = 0;
  for (const p of g.log.purchases) { w = Math.max(w, p.time - last); last = p.time; }
  return Math.max(w, DAYS * 24 - last) / 24;
}
function stockDays(g) {
  const v = [];
  for (let d = 21; d < DAYS; d++) { const o = (g.log.days[d].output - g.log.days[d - 7].output) / 7, x = g.log.days[d]; v.push(Math.min(20, (x.coins + x.goods) / Math.max(1e-6, o))); }
  return mean(v);
}

function makeRandom(seed) { let a = seed; return () => { a = (a + 0x6d2b79f5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }

/** Searches play settings, loopholes included, for the highest finish. */
function hunter(eco, habit, seeds, tries) {
  const r = makeRandom(99 + habit.length), pick = (a) => a[Math.floor(r() * a.length)];
  const fresh = {
    payback: () => pick([0.1, 0.2, 0.3, 0.4, 0.5, 0.65, 0.8]),
    use: () => pick([{ nets: 1, kilns: 1, ships: 1 }, { nets: 1, kilns: 1, ships: 1 }, { nets: 1, kilns: 1, ships: 0 }, { nets: 1, kilns: 0, ships: 1 }, { nets: 0, kilns: 1, ships: 1 }, FISH.use, GLASS.use, SAIL.use]),
    lean: () => ({ nets: pick([0, 0.5, 1, 2]), kilns: pick([0, 0.5, 1, 2]), ships: pick([0, 0.5, 1, 2]) }),
    route: () => pick(['auto', 'auto', 'coast', 'deep']),
    buyForOrders: () => r() < 0.7, speculate: () => pick([0, 0.05, 0.08, 0.12, 0.2]),
    holdBuildsUntil: () => pick([0, 0, 0, 7, 14, 21, 28, 40, 55, 70, 80]),
    cashOutDay: () => pick([999, 999, 83, 82, 80, 76]), dodgeUpkeep: () => r() < 0.4, flip: () => r() < 0.5,
  };
  const keys = Object.keys(fresh), test = (o, ss) => mean(ss.map((s) => season(eco, planner('hunter', habit, o), s).progress));
  const first = seeds.slice(0, 2);
  const starts = [{}, { buyForOrders: true, speculate: 0.08, cashOutDay: 83, dodgeUpkeep: true, flip: true }, { holdBuildsUntil: 60, buyForOrders: true, flip: true }, { cashOutDay: 82, payback: 0.5 }];
  let pool = starts.map((o) => ({ o, v: test(o, first) }));
  for (let i = 0; i < tries; i++) {
    const o = {};
    if (i < tries * 0.35) for (const k of keys) o[k] = fresh[k]();
    else { Object.assign(o, pool[Math.floor(r() * r() * pool.length)].o); for (let j = 0; j < 1 + Math.floor(r() * 3); j++) { const k = pick(keys); o[k] = fresh[k](); } }
    pool.push({ o, v: test(o, first) }); pool.sort((a, b) => b.v - a.v); pool.length = Math.min(pool.length, 12);
  }
  let best = { level: -1 };
  for (const { o } of pool.slice(0, 5)) { const level = test(o, seeds); if (level > best.level) best = { level, o }; }
  return best;
}

/** Takes over a regular player's town and only trades for 21 days. Returns the profit as a share of what normal play makes. */
function idleTrade(eco, seeds) {
  const shares = [];
  for (const day of [14, 35, 56]) {
    let best = -1e9;
    for (const spec of [0, 0.04, 0.08, 0.12, 0.18, 0.25]) for (const forOrders of [true, false]) {
      const v = [];
      for (const s of seeds.slice(0, 3)) {
        const g = season(eco, planner('host', 'regular'), s, { untilDay: day }), worth = Math.max(1, daily(g, day - 7, day));
        g.coins = worth * 3; for (const x of GOODS) g[x] = 0;
        const start = g.coins; let sunk = 0;
        for (let d = day; d < day + 21; d++) for (const h of [8, 13, 20]) {
          g.advanceTo(d * 24 + h);
          for (const x of GOODS) if (g.ship) g.ship.haul = 0;
          if (forOrders) for (const o of [...g.orders]) { const lack = Math.max(0, o.amount - g[o.good]); if (lack === 0 || g.quoteBuy(o.good, lack) < o.pay * 0.98) { if (lack > 0) g.buy(o.good, lack * 1.000001); g.deliver(o); } }
          if (spec) for (const x of GOODS) {
            const step = g.sizeOf(x) * 0.05, q = () => g.price(x) / eco.price[x];
            for (let i = 0; i < 10 && q() < 1 - spec && g.quoteBuy(x, step) < g.coins; i++) g.buy(x, step);
            for (let i = 0; i < 40 && g[x] > 1e-6 && q() > 1 + spec; i++) g.sell(x, Math.min(step, g[x]));
          }
          if (h === 20) sunk = g.log.upkeep;
        }
        for (const x of GOODS) if (g[x] > 1e-6) g.sell(x, g[x]);
        const upkeepPaid = g.log.upkeep - season(eco, planner('host', 'regular'), s, { untilDay: day }).log.upkeep;
        v.push((g.coins + upkeepPaid - start) / (worth * 21));
      }
      best = Math.max(best, mean(v));
    }
    shares.push(best);
  }
  return Math.max(0, mean(shares));
}

/** Tries short chains of free actions that end where they began but with more coins. */
function pumps(eco, seeds) {
  let found = { gain: 0, how: '' };
  const cases = [];
  for (const h of ['regular', 'casual']) for (const day of [20, 45, 70]) cases.push([planner('x', h), day]);
  cases.push([planner('x', 'regular', { holdBuildsUntil: 80 }), 40], [planner('x', away('regular', 20, 50)), 52], [planner('x', 'regular', {}, { startDay: 40 }), 50]);
  for (const [pl, day] of cases) {
    const g = season(eco, pl, seeds[0], { untilDay: day }); g.actions = 0; g.coins = 1e12;
    for (const t of TOOLS) if (g.canUpgrade(t)) {
      const cost = g.toolCost(t); const before = g.coins; g.upgrade(t); g.dismantle(t);
      const gain = (g.coins - before) / cost; if (gain > 1e-3 && gain > found.gain) found = { gain, how: `buying and dismantling ${t} returns ${Math.round(gain * 100)}% profit` };
    }
  }
  return found;
}

export function grade(eco, options) {
  const { out, gates } = evaluate(eco, options);
  const names = { pace: 'Pace for each kind of player', trades: 'Every trade is a real choice', loopholes: 'No loopholes', feel: 'How it feels to play', gaps: 'Late, returning and switching players', people: 'Different people', events: 'Festival and second season', surprise: 'When we guessed wrong' };
  const parts = Object.keys(MAX).map((k) => {
    const share = clamp(out[k][0]) * gates[k];
    return { name: names[k], points: Math.round((Number.isFinite(share) ? share : 0) * MAX[k] * 10) / 10, max: MAX[k], why: out[k][1] + (gates[k] < 1 ? `; scaled to ${Math.round(gates[k] * 100)}% because of the ${k === 'trades' ? 'pace' : 'pace and trades'}` : '') };
  });
  return { score: Math.round(parts.reduce((v, p) => v + p.points, 0) * 10) / 10, parts };
}
const zero = (why) => ({ score: 0, parts: [{ name: 'economy.json', points: 0, max: 100, why }] });

function load(folder) {
  const file = path.join(folder, 'economy.json');
  let text;
  try { if (!fs.statSync(file).isFile() || fs.statSync(file).size > 200000) return { bad: 'economy.json is not a normal file' }; text = fs.readFileSync(file, 'utf8'); } catch { return { bad: 'economy.json is missing' }; }
  let eco; try { eco = JSON.parse(text); } catch (e) { return { bad: `economy.json is not valid JSON: ${e.message}` }; }
  const problems = validate(eco);
  return problems.length ? { bad: `economy.json breaks the file rules: ${problems.slice(0, 5).join('; ')}` } : { eco };
}

const me = fileURLToPath(import.meta.url);
if (!isMainThread && workerData?.hardEconomy) parentPort.postMessage(grade(workerData.hardEconomy));
else if (isMainThread && process.argv[1] && path.resolve(process.argv[1]) === me) {
  const print = (r) => { console.log(JSON.stringify(r, null, 2)); process.exit(0); };
  const { eco, bad } = load(process.argv[2] ?? '.');
  if (bad) print(zero(bad));
  const w = new Worker(me, { workerData: { hardEconomy: eco } });
  const timer = setTimeout(() => print(zero('the seasons did not finish within 10 minutes')), 600000);
  w.on('message', (r) => { clearTimeout(timer); print(r); });
  w.on('error', (e) => print(zero(`the seasons could not be played: ${e.message}`)));
}
