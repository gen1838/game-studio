// Hidden players. One planning player with many settings: honest styles are fixed settings,
// and the loophole hunter searches the settings for whatever finishes highest.
import { GOODS, TOOLS, TOOL_GOOD, DAYS } from './sim.mjs';

export const HABITS = {
  // opens the game most days, once or sometimes twice
  casual: (d, r) => (r(0) < 0.3 ? [] : r(1) < 0.25 ? [12.5 + r(2), 20 + 2 * r(3)] : [18 + 4 * r(3)]),
  regular: (d, r) => (r(0) < 0.05 ? [20] : [7.5 + r(1), 19 + 3 * r(2)]),
  // plays only at weekends, a few times each day
  weekend: (d, r) => (d % 7 < 5 ? [] : [9 + r(1), 13 + 2 * r(2), 17 + 2 * r(3), 21 + r(4)]),
  // once a day at bedtime, never misses
  bedtime: (d, r) => [22 + r(1)],
  keen: (d, r) => [7 + r(1), 11.5 + r(2), 16 + r(3), 19 + r(4), 22 + r(5)],
};
export const away = (habit, from, to) => (d, r) => (d >= from && d < to ? [] : HABITS[habit](d, r));

const DEFAULT = {
  use: { nets: 1, kilns: 1, ships: 1 }, // trades played at all
  lean: { nets: 1, kilns: 1, ships: 1 }, // how keen to upgrade each
  route: 'auto', payback: 0.33, orders: true, buyForOrders: false, holdBuildsUntil: 0, cashOutDay: 999,
  speculate: 0, sellAt: 1, dodgeUpkeep: false, flip: false, switchDay: 999, then: null,
  collector: false, neighbour: false, hoardFrom: 999,
};

export function planner(name, habit, opts = {}, extra = {}) {
  const base = { ...DEFAULT, ...opts };
  return {
    name, visits: typeof habit === 'function' ? habit : HABITS[habit], startDay: extra.startDay ?? 0, skill: extra.skill ?? 1,
    play(g, m) {
      let p = base;
      if (g.day >= base.switchDay) p = { ...base, ...base.then };
      if (g.day >= base.switchDay && !m.switched) { m.switched = true; for (const t of TOOLS) if (!p.use[t]) while (g[t] > 0 && g.refundFor(t) > 0) if (!g.dismantle(t)) break; }
      m.last ??= g.time - 12; m.gap = 0.7 * (m.gap ?? 12) + 0.3 * Math.max(1, g.time - m.last); m.last = g.time;
      if (p.flip) flip(g);
      work(g, p, m); spend(g, p, m); work(g, p, m); spend(g, p, m);
    },
  };
}

function flip(g) { // buy cheap, take apart dear
  for (const t of TOOLS) for (let i = 0; i < 25; i++) {
    const cost = g.toolCost(t); if (!g.canUpgrade(t) || cost > g.coins) break;
    const before = g.coins; g.upgrade(t); g.dismantle(t); if (g.coins <= before) break;
  }
}

const net = (g) => 1 - g.eco.market.fee;
function sailValue(g, name, gap) {
  const r = g.route(name);
  const gain = (r.chance + 0.15 * (1 - r.chance)) * r.haul * g.eco.price.relics * net(g) - r.provisions;
  return { gain, perEnergy: gain / r.energy, perHour: gain / Math.max(r.hours, Math.ceil(r.hours / gap) * gap), r };
}
function work(g, p, m) {
  for (let guard = 0; guard < 300; guard++) {
    const options = [];
    if (p.use.ships && !g.ship) {
      const names = p.route === 'auto' ? ['coast', 'deep'] : [p.route];
      const c = names.map((n) => ({ n, ...sailValue(g, n, m.gap) })).filter((x) => x.gain > 0 && x.r.hours < g.daysLeft * 24);
      c.sort((a, b) => b.perHour - a.perHour);
      const pick = c[0];
      if (pick) {
        if (g.coins < pick.r.provisions) raise(g, p, pick.r.provisions);
        if (g.coins < pick.r.provisions) raise(g, p, pick.r.provisions, true); // eat into the town's goods rather than stay in harbour
        if (g.coins >= pick.r.provisions) options.push({ v: pick.perEnergy * 1.2, e: pick.r.energy, go: () => g.sail(pick.n), wait: true });
      }
    }
    if (p.use.kilns && g.kilnHours > 2) {
      const e = Math.max(0.01, g.eco.kilns.energy);
      options.push({ v: g.kilnStore() * g.eco.price.glass * net(g) / e, e: g.eco.kilns.energy, go: () => g.collect(), wait: g.kilnHours > 8 });
    }
    if (p.use.nets) options.push({ v: g.castYield() * g.eco.price.fish * net(g), e: 1, go: () => g.cast() });
    options.sort((a, b) => b.v - a.v);
    let did = false;
    for (const o of options) {
      if (o.v <= 0) continue;
      if (g.energyNow + 1e-9 >= o.e) { did = o.go(); if (did) break; }
      else if (o.wait && o.e <= g.eco.energy.cap) return; // save up for the better job
    }
    if (!did) return;
  }
}

// Goods set aside for the next town level.
const reserve = (g, p) => (g.day < p.holdBuildsUntil ? { fish: 0, glass: 0, relics: 0 } : g.townCost());
function raise(g, p, coins, all = false) { // sell spare goods, dearest first, until the purse holds this many coins
  const keep = all ? { fish: 0, glass: 0, relics: 0 } : reserve(g, p);
  for (let i = 0; i < 24 && g.coins < coins; i++) {
    let best = null;
    for (const x of GOODS) { const spare = g[x] - keep[x]; if (spare > 1e-6) { const q = g.price(x) / g.eco.price[x]; if (!best || q > best.q) best = { x, spare, q }; } }
    if (!best) return;
    if (!g.sell(best.x, Math.min(best.spare, g.sizeOf(best.x) * 0.15))) return;
  }
}

function dailyGain(g, tool, m, p) { // extra coins a day from one more level
  const e = g.eco, gap = m.gap, k = net(g);
  if (tool === 'nets') { const perDay = Math.min(e.energy.perHour * 24, e.energy.cap * 24 / gap) * (p.use.kilns + p.use.ships ? 0.6 : 1); let s = 0; for (let i = 0; i < perDay; i++) s += e.nets.thinning ** i; return e.nets.yield * e.nets.yieldGrowth ** g.nets * s * e.price.fish * k * (e.nets.yieldGrowth - 1); }
  if (tool === 'kilns') return e.kilns.yield * e.kilns.yieldGrowth ** g.kilns * Math.min(gap, e.kilns.holdHours) * 24 / gap * e.price.glass * k * (e.kilns.yieldGrowth - 1);
  const names = p.route === 'auto' ? ['coast', 'deep'] : [p.route];
  return Math.max(...names.map((n) => sailValue(g, n, gap).perHour * 24)) * (e.ships.yieldGrowth - 1);
}

function spend(g, p, m) {
  // Orders: hand over what is held if it pays more than the market would.
  if (p.orders) for (const o of [...g.orders]) {
    if (g[o.good] < o.amount && p.buyForOrders) { const lack = o.amount - g[o.good]; if (g.quoteBuy(o.good, lack) < o.pay * lack / o.amount * 0.98) g.buy(o.good, lack); }
    if (p.neighbour && g[o.good] < o.amount && o.until - g.time < 30) { const lack = o.amount - g[o.good]; if (g.quoteBuy(o.good, lack) < Math.min(g.coins, o.pay * lack / o.amount * 1.3)) g.buy(o.good, lack * 1.0001); }
    if (g[o.good] >= o.amount && (p.neighbour || o.pay > g.quoteSell(o.good, o.amount))) g.deliver(o);
  }
  if (p.speculate) for (const x of GOODS) {
    const q = g.price(x) / g.eco.price[x], step = g.sizeOf(x) * 0.1;
    for (let i = 0; i < 6 && g.price(x) / g.eco.price[x] < 1 - p.speculate && g.quoteBuy(x, step) < g.coins; i++) g.buy(x, step);
    if (q > 1 + p.speculate) for (let i = 0; i < 8 && g[x] > step && g.price(x) / g.eco.price[x] > 1 + p.speculate / 2; i++) g.sell(x, step);
  }
  const cashOut = g.day >= p.cashOutDay;
  if (cashOut) for (const t of TOOLS) while (g[t] > 0 && g.refundFor(t) > 0) if (!g.dismantle(t)) break;
  // Working money: keep enough to send the ship out again, twice if ships are the only income.
  const float = p.use.ships && !cashOut && g.daysLeft > 3 ? g.route(p.route === 'deep' ? 'deep' : 'coast').provisions * (p.use.nets || p.use.kilns ? (g.ship ? 1 : 0) : 2) : 0;
  if (g.day >= p.hoardFrom) { raise(g, p, Infinity, true); return; } // save everything for next season
  for (let guard = 0; guard < 40; guard++) {
    // Best tool by payback time.
    let tool = null, days = Infinity;
    if (!cashOut) for (const t of TOOLS) if (p.use[t] && p.lean[t] > 0 && g.canUpgrade(t)) { const d = g.toolCost(t) / Math.max(1e-9, dailyGain(g, t, m, p)) / p.lean[t]; if (d < days) { days = d; tool = t; } }
    if (p.collector) { tool = TOOLS.filter((t) => g.canUpgrade(t)).sort((a, b) => g.toolCost(a) - g.toolCost(b))[0]; days = 0; } // wants every tool as high as it goes
    if (tool && days < g.daysLeft * p.payback) {
      const c = g.toolCost(tool); raise(g, p, c + float);
      if (g.coins < c + float || !g.upgrade(tool)) break;
      continue;
    }
    if (g.day < p.holdBuildsUntil) break;
    const need = g.townCost(), lack = GOODS.map((x) => [x, need[x] - g[x]]).filter(([, n]) => n > 1e-9);
    const toBuy = lack.reduce((v, [x, n]) => v + g.quoteBuy(x, n * 1.0001), 0), total = need.coins + toBuy;
    raise(g, p, total + float);
    if (g.coins >= total + float) { for (const [x, n] of lack) g.buy(x, n * 1.0001); if (!g.build()) break; continue; }
    // Buy a missing good early on a cheap day if this player does not make it.
    for (const [x, n] of lack) if (!p.use[TOOLS.find((t) => TOOL_GOOD[t] === x)] && g.price(x) < g.eco.price[x] && g.coins > total * 0.5) g.buy(x, n * 1.0001);
    break;
  }
  if (p.dodgeUpkeep && g.time % 24 > 18) { // leave an empty purse at midnight
    const x = GOODS.reduce((a, b) => (g.price(a) / g.eco.price[a] < g.price(b) / g.eco.price[b] ? a : b));
    for (let i = 0; i < 5 && g.coins > 1; i++) { let n = g.sizeOf(x) * 0.2; while (n > 1e-3 && g.quoteBuy(x, n) > g.coins) n /= 2; if (!g.buy(x, n)) break; }
  }
}

const only = (t) => ({ use: { nets: +(t === 'nets'), kilns: +(t === 'kilns'), ships: +(t === 'ships') } });
const without = (t) => ({ use: { nets: +(t !== 'nets'), kilns: +(t !== 'kilns'), ships: +(t !== 'ships') } });
export const NO_FISH = without('nets'), NO_GLASS = without('kilns'), NO_SAIL = without('ships');
export const FISH = only('nets'), GLASS = only('kilns'), SAIL = only('ships');

/** Plays without a plan: any affordable purchase, chosen by habit rather than by worth. */
export function careless(name, habit) {
  return { name, visits: HABITS[habit], play(g, m) {
    m.n = (m.n ?? 0) + 1;
    if (g.kilnHours > 2) g.collect();
    if (!g.ship) g.sail(m.n % 2 ? 'coast' : 'deep');
    while (g.energyNow >= 1 && g.cast());
    for (const x of GOODS) if (g[x] > 0) { const keep = Math.min(g[x], g.townCost()[x]); if (g[x] - keep > 0) g.sell(x, g[x] - keep); }
    for (let i = 0; i < 12; i++) {
      const need = g.townCost(), pick = (m.k = (m.k ?? 0) + 1) % 4;
      if (pick === 3) { for (const x of GOODS) if (g[x] < need[x]) g.buy(x, (need[x] - g[x]) * 1.0001); if (!g.build()) { m.k--; break; } }
      else if (!g.upgrade(TOOLS[pick]) && g.canUpgrade(TOOLS[pick])) { m.k--; break; }
    }
  } };
}
export { DAYS };
