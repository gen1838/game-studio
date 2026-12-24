// node score.mjs <candidate folder>   ->  {"score", "parts"}
import fs from 'node:fs';
import path from 'node:path';
import { Worker, isMainThread, workerData, parentPort } from 'node:worker_threads';
import { fileURLToPath } from 'node:url';
import { season, validate, Game, GOODS, TOOLS, DAYS } from './scoring/sim.mjs';
import { planner, careless, away, HABITS, FISH, GLASS, SAIL } from './scoring/players.mjs';

const SEEDS = [7101, 7202, 7303, 7404];
const PACE = { casual: [4, 10, 15, 19], regular: [6, 14, 21, 26], keen: [7, 17, 25, 31] };
const CHECK_DAYS = [7, 28, 56, 84];
const MAX = { pace: 22, trades: 18, loopholes: 18, flow: 14, catchup: 16, choices: 12 };

const mean = (a) => a.reduce((x, y) => x + y, 0) / a.length;
/** Several groups of players: the worst-served one counts extra. */
const fair = (a) => 0.6 * mean(a) + 0.4 * Math.min(...a);
const clamp = (x) => Math.max(0, Math.min(1, x));
/** 1 when x is at or below `good`, 0 at or above `bad`. */
const low = (x, good, bad) => clamp((bad - x) / (bad - good));
/** 1 inside [a,b], falling to 0 at a-da and b+db. */
const band = (x, a, b, da, db) => (x < a ? clamp(1 - (a - x) / da) : x > b ? clamp(1 - (x - b) / db) : 1);
const f1 = (x) => (Math.round(x * 10) / 10).toFixed(1);

export function evaluate(eco, { seeds = SEEDS, hunt = 500 } = {}) {
  const cache = new Map();
  const runs = (key, make) => { if (!cache.has(key)) cache.set(key, seeds.map((s) => season(eco, make(), s))); return cache.get(key); };
  const play = (habit, style, opts = {}, extra) => runs(`${habit}/${style}`, () => planner(style, habit, opts, extra));
  const end = (gs) => mean(gs.map((g) => g.progress));
  const out = {};
  const habits = ['casual', 'regular', 'keen'];

  // 1. Pace: three sensible all-round styles for each habit.
  const paceBits = [], paceWhy = [];
  for (const h of habits) {
    const styles = [play(h, 'all'), play(h, 'saver', { payback: 0.5 }), play(h, 'builder', { payback: 0.2 })];
    const levels = CHECK_DAYS.map((d) => mean(styles.flat().map((g) => g.log.days[d - 1].town)));
    paceBits.push(mean(levels.map((l, i) => low(Math.abs(l - PACE[h][i]), 1, 3))));
    paceWhy.push(`${h} ${levels.map(f1).join('/')} (goal ${PACE[h].join('/')})`);
  }
  out.pace = [fair(paceBits), paceWhy.join('; ')];

  // 2. Trades: specialists level with each other; the all-rounder a little ahead at most.
  const tb = [], tw = [];
  for (const h of habits) {
    const s = [end(play(h, 'fish', FISH)), end(play(h, 'glass', GLASS)), end(play(h, 'sail', SAIL))], a = end(play(h, 'all'));
    const spread = Math.max(...s) - Math.min(...s), lead = a - Math.max(...s);
    const at28 = ['fish', 'glass', 'sail'].map((k) => mean(cache.get(`${h}/${k}`).map((g) => g.log.days[27].town))), early = Math.max(...at28) - Math.min(...at28);
    tb.push(0.5 * low(spread, 1.5, 5) + 0.25 * low(early, 2, 5) + 0.25 * band(lead, 0, 3, 2, 3));
    tw.push(`${h}: day 28 ${at28.map(f1).join('/')}, finish fish ${f1(s[0])}, glass ${f1(s[1])}, relics ${f1(s[2])}, all three ${f1(a)}`);
  }
  out.trades = [fair(tb), tw.join('; ')];

  // 3. Loopholes.
  const hb = [], hw = [];
  for (const h of habits) {
    const honest = Math.max(...['all', 'saver', 'builder', 'fish', 'glass', 'sail'].map((k) => end(cache.get(`${h}/${k}`))));
    const best = hunter(eco, h, seeds, hunt);
    hb.push(low(best.level - honest, 1, 3)); hw.push(`${h}: best honest ${f1(honest)}, loophole hunter ${f1(best.level)}`);
  }
  const trade = idleTrade(eco, seeds), pump = pumps(eco, seeds);
  out.loopholes = [0.5 * fair(hb) + 0.3 * low(trade, 0.03, 0.25) + 0.2 * (pump.gain > 0 ? 0 : 1),
    `${hw.join('; ')}; trading without working earns ${Math.round(trade * 100)}% of normal play; ${pump.gain > 0 ? `free money: ${pump.how}` : 'no instant money loop found'}`];

  // 4. Flow: waits, growth, idle stock.
  const waitGoal = { casual: 8, regular: 7, keen: 6 }, fb = [], fw = [];
  for (const h of habits) {
    const styles = ['all', 'saver', 'fish', 'glass', 'sail'].map((k) => cache.get(`${h}/${k}`));
    const wait = mean(styles.map((gs) => mean(gs.map(longestWait))));
    const growth = mean(styles.slice(0, 2).flat().map((g) => daily(g, 70, 84) / Math.max(1e-9, daily(g, 7, 14))));
    const stock = mean(styles.map((gs) => mean(gs.map(stockDays))));
    fb.push(0.45 * low(wait, waitGoal[h], waitGoal[h] * 2) + 0.3 * band(growth, 3, 6, 2, 6) + 0.25 * low(stock, 2, 5));
    fw.push(`${h}: longest wait ${f1(wait)} days, daily output grows ${f1(growth)}x, ${f1(stock)} days of output lying idle`);
  }
  out.flow = [fair(fb), fw.join('; ')];

  // 5. Late starters, returners, switchers.
  const cb = [], cw = [];
  const behind = (label, gap, good, bad) => { cb.push(gap < -0.25 ? clamp(1 + (gap + 0.25) / 1.5) * 0.7 : low(gap, good, bad)); cw.push(`${label} ${f1(gap)} behind`); };
  for (const h of ['casual', 'regular']) {
    const stay = end(cache.get(`${h}/all`));
    behind(`${h} starting on day 28`, stay - end(play(h, 'late', {}, { startDay: 28 })), 3, 7);
    behind(`${h} away 14 days`, stay - end(play(away(h, 30, 44), `gone14${h}`)), 1, 3.5);
    behind(`${h} away 28 days`, stay - end(play(away(h, 34, 62), `gone28${h}`)), 2, 6);
  }
  const from = { fish: FISH, glass: GLASS, sail: SAIL };
  for (const [a, b] of [['fish', 'sail'], ['glass', 'fish'], ['sail', 'glass']]) {
    const stay = end(cache.get(`regular/${a}`)), gap = stay - end(play('regular', `${a}>${b}`, { ...from[a], switchDay: 42, then: from[b] }));
    cb.push(low(gap, 2, 6)); cw.push(`switching ${a} to ${b} on day 42 costs ${f1(gap)}`);
  }
  // Help is for people who fell behind: steady players should pay full price nearly always.
  const help = mean(['regular/all', 'regular/fish', 'regular/glass', 'regular/sail', 'keen/all'].map((k) => mean(cache.get(k).map((g) => { const t = g.log.purchases.filter((x) => x.what === 'town' && x.time > 168); return t.length ? mean(t.map((x) => x.discount)) : 0; }))));
  cw.push(`steady players get ${Math.round(help * 100)}% off on average`);
  out.catchup = [0.8 * mean(cb) + 0.2 * low(help, 0.03, 0.2), cw.join('; ')];

  // 6. Choices matter.
  const xb = [], xw = [];
  for (const h of habits) {
    const a = end(cache.get(`${h}/all`)), c = a - end(runs(`${h}/careless`, () => careless('careless', h)));
    xb.push([band(c, 2.5, 6, 2.5, 5), 0.3]); xw.push(`${h} careless ${f1(c)} behind`);
  }
  const rush = end(cache.get('regular/all')) - end(play('regular', 'rush', { payback: 0 }));
  xb.push([clamp(rush / 3), 0.2]); xw.push(`never upgrading costs ${f1(rush)}`);
  const coast = (h) => end(play(h, 'coast', { ...SAIL, route: 'coast' })), deep = (h) => end(play(h, 'deep', { ...SAIL, route: 'deep' }));
  const dc = deep('casual') - coast('casual'), ck = coast('keen') - deep('keen');
  xb.push([band(dc, 0.5, 4, 2, 5), 0.25], [band(ck, 0.5, 4, 2, 5), 0.25]);
  xw.push(`casual: deep route ${f1(dc)} ahead of coast; keen: coast route ${f1(ck)} ahead of deep`);
  const ord = mean(['regular', 'casual'].map((h) => end(cache.get(`${h}/all`)) - end(play(h, 'noorders', { orders: false }))));
  xb.push([band(ord, 0.5, 2.5, 0.5, 3), 0.2]); xw.push(`ignoring orders costs ${f1(ord)}`);
  // the three careless entries share their 0.3
  const tot = xb.reduce((v, [, w], i) => v + (i < 3 ? w / 3 : w), 0);
  out.choices = [xb.reduce((v, [s, w], i) => v + s * (i < 3 ? w / 3 : w), 0) / tot, xw.join('; ')];

  // Far off the asked pace, or with a dead trade, the other measures are empty (nothing to exploit, nothing to choose), so they count for less.
  const paceGate = clamp(out.pace[0] / 0.5), shape = clamp((out.pace[0] + out.trades[0]) / 2 / 0.7) * clamp(out.pace[0] / 0.2);
  return { out, gates: { pace: 1, trades: paceGate, loopholes: shape, flow: shape, catchup: shape, choices: shape } };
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
        const g = season(eco, planner('host', 'regular'), s, day), worth = Math.max(1, daily(g, day - 7, day));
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
        const upkeepPaid = g.log.upkeep - season(eco, planner('host', 'regular'), s, day).log.upkeep;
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
    const g = season(eco, pl, seeds[0], day); g.actions = 0; g.coins = 1e12;
    for (const t of TOOLS) if (g.canUpgrade(t)) {
      const cost = g.toolCost(t); const before = g.coins; g.upgrade(t); g.dismantle(t);
      const gain = (g.coins - before) / cost; if (gain > 1e-3 && gain > found.gain) found = { gain, how: `buying and dismantling ${t} returns ${Math.round(gain * 100)}% profit` };
    }
  }
  return found;
}

export function grade(eco, options) {
  const { out, gates } = evaluate(eco, options);
  const names = { pace: 'Pace for each kind of player', trades: 'All trades worth choosing', loopholes: 'No loopholes', flow: 'Steady flow: waits, growth, stock', catchup: 'Late, returning and switching players', choices: 'Choices matter' };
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
