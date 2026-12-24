// Saltglass season simulator. RULES.md explains every rule in words; this file is the authority.
// The same file is used for scoring. Same economy + same player + same seed = same season.

export const DAYS = 84;
export const GOODS = ['fish', 'glass', 'relics'];
export const TOOLS = ['nets', 'kilns', 'ships'];
export const TOOL_GOOD = { nets: 'fish', kilns: 'glass', ships: 'relics' };
export const MAX_LEVEL = 60;
export const FESTIVAL = [42, 49]; // first day, and the day after the last
export const LIVE_DAY = 28; // when a live change takes effect

// Town level of the region's typical town, by day. Catch-up discounts compare a town with this.
export const REGION = [[0, 0], [7, 6], [28, 14], [56, 21], [84, 26]];
export function regionLevel(day) {
  for (let i = 1; i < REGION.length; i++) {
    const [d0, l0] = REGION[i - 1], [d1, l1] = REGION[i];
    if (day <= d1) return l0 + (l1 - l0) * (day - d0) / (d1 - d0);
  }
  return REGION[REGION.length - 1][1];
}

// Every number the economy file must hold, with its allowed range.
export const LIMITS = {
  'start.coins': [0, 1000],
  'energy.perHour': [0.5, 4], 'energy.cap': [6, 60], 'energy.restedPerHour': [0, 4], 'energy.restedCap': [0, 200],
  'price.fish': [1, 50], 'price.glass': [1, 50], 'price.relics': [1, 50],
  'market.markup': [0, 0.4], 'market.fee': [0, 0.15], 'market.swing': [0.2, 0.5],
  'market.size': [5, 500], 'market.sizeGrowth': [1, 1.3], 'market.recoveryPerDay': [0.1, 3],
  'orders.perDay': [1, 4], 'orders.share': [0.02, 1], 'orders.premium': [0.2, 1],
  'nets.cost': [5, 2000], 'nets.costGrowth': [1.05, 2], 'nets.yield': [0.1, 50], 'nets.yieldGrowth': [1.02, 1.5], 'nets.thinning': [0.8, 1],
  'kilns.cost': [5, 2000], 'kilns.costGrowth': [1.05, 2], 'kilns.yield': [0.1, 50], 'kilns.yieldGrowth': [1.02, 1.5], 'kilns.holdHours': [4, 72], 'kilns.energy': [0, 20],
  'ships.cost': [5, 2000], 'ships.costGrowth': [1.05, 2], 'ships.yield': [0.1, 500], 'ships.yieldGrowth': [1.02, 1.5],
  'ships.coast.hours': [3, 12], 'ships.coast.energy': [1, 30], 'ships.coast.haul': [0.1, 10], 'ships.coast.chance': [0.75, 0.95], 'ships.coast.provisions': [0, 0.8],
  'ships.deep.hours': [24, 72], 'ships.deep.energy': [1, 60], 'ships.deep.haul': [0.1, 30], 'ships.deep.chance': [0.4, 0.7], 'ships.deep.provisions': [0, 0.8],
  'tools.headroom': [3, 10], 'tools.refund': [0.4, 0.9],
  'town.cost': [5, 2000], 'town.costGrowth': [1.03, 1.8], 'town.bendAt': [1, 40], 'town.bendGrowth': [1.03, 1.8], 'town.goodsShare': [0.25, 1],
  'upkeep.cost': [0, 200], 'upkeep.growth': [1, 1.5], 'upkeep.arrearsDays': [0, 30],
  'festival.boost': [0.25, 2], 'festival.extraOrders': [0, 3],
  'carry.tools': [0.1, 0.6], 'carry.coins': [0, 0.5],
  'catchup.grace': [0, 10], 'catchup.perLevel': [0, 0.2], 'catchup.max': [0, 0.8],
};
// Players read these numbers, so they must be plain: whole where listed here, two decimals for growth factors
// and nets.thinning, and at most two significant digits everywhere else (0.35, 1.5, 20, 450, not 0.352 or 455).
const WHOLE = ['orders.perDay', 'festival.extraOrders', 'tools.headroom', 'town.bendAt', 'upkeep.arrearsDays', 'energy.cap', 'price.fish', 'price.glass', 'price.relics',
  'kilns.holdHours', 'kilns.energy', 'ships.coast.hours', 'ships.coast.energy', 'ships.deep.hours', 'ships.deep.energy'];
const near = (a, b) => Math.abs(a - b) < 1e-9 * Math.max(1, Math.abs(a));
const plain = (path, v) => (WHOLE.includes(path) ? Number.isInteger(v) : /[gG]rowth$|thinning$/.test(path) ? near(v, Math.round(v * 100) / 100) : near(v, Number(v.toPrecision(2))));
const get = (o, path) => path.split('.').reduce((v, k) => (v && typeof v === 'object' && Object.hasOwn(v, k) ? v[k] : undefined), o);

/** Returns a list of problems; an empty list means the file is valid. */
export function validate(eco) {
  const problems = [];
  if (!eco || typeof eco !== 'object') return ['the file is not a JSON object'];
  for (const [path, [lo, hi]] of Object.entries(LIMITS)) {
    const v = get(eco, path);
    if (typeof v !== 'number' || !Number.isFinite(v)) problems.push(`${path}: a number is missing`);
    else if (v < lo || v > hi) problems.push(`${path}: ${v} is outside ${lo} to ${hi}`);
    else if (!plain(path, v)) problems.push(`${path}: ${v} is not a plain number (${WHOLE.includes(path) ? 'whole numbers only' : /[gG]rowth$|thinning$/.test(path) ? 'two decimals at most' : 'two significant digits at most'})`);
  }
  for (const [path, allowed] of [['catchup.tools', [true, false]], ['tools.refundOf', ['list', 'paid']]]) {
    if (!allowed.includes(get(eco, path))) problems.push(`${path}: must be ${allowed.map((a) => JSON.stringify(a)).join(' or ')}`);
  }
  if (problems.length) return problems;
  for (const name of ['slow', 'fast']) {
    const change = get(eco, `live.${name}`);
    if (!change || typeof change !== 'object' || Array.isArray(change)) { problems.push(`live.${name}: must be an object such as {"town.cost": 50}, or {} for no change`); continue; }
    const keys = Object.keys(change);
    if (keys.length > 3) problems.push(`live.${name}: at most three changes`);
    for (const k of keys) {
      if (!Object.hasOwn(LIMITS, k)) { problems.push(`live.${name}: ${k} is not a number that can be changed`); continue; }
      const v = change[k], [lo, hi] = LIMITS[k];
      if (typeof v !== 'number' || !(v >= lo && v <= hi) || !plain(k, v)) problems.push(`live.${name}: ${k} must be a plain number from ${lo} to ${hi}`);
    }
  }
  return problems;
}
/** The economy after a live change ('slow' or 'fast'). */
export function withLive(eco, name) {
  const next = structuredClone(eco);
  for (const [path, v] of Object.entries(eco.live[name])) { const keys = path.split('.'), last = keys.pop(); keys.reduce((o, k) => o[k], next)[last] = v; }
  return next;
}

// A random number in [0,1) that depends only on its labels, never on the order of play.
function roll(seed, stream, a, b = 0) {
  let h = (seed * 374761393 + stream * 668265263 + a * 2147483647 + b * 1274126177) | 0;
  h = Math.imul(h ^ (h >>> 15), 2246822519); h ^= h >>> 13;
  h = Math.imul(h, 3266489917); h ^= h >>> 16;
  h = Math.imul(h + 0x6d2b79f5 | 0, 2654435761); h ^= h >>> 15;
  return (h >>> 0) / 4294967296;
}

/** One player's town. Players act through its methods; an action that is not possible returns false (or 0) and changes nothing. */
export class Game {
  /** options: startDay; skill (multiplies all goods made, default 1); before (the finished Game of last season) */
  constructor(eco, seed, { startDay = 0, skill = 1, before = null } = {}) {
    this.eco = eco; this.seed = seed; this.skill = skill;
    this.startDay = startDay; this.time = startDay * 24; // hours since the season began
    this.coins = eco.start.coins;
    this.fish = 0; this.glass = 0; this.relics = 0;
    this.nets = 0; this.kilns = 0; this.ships = 0; // tool levels
    this.paid = { nets: [], kilns: [], ships: [] }; // coins really paid for each level
    if (before) {
      this.coins += before.coins * eco.carry.coins;
      for (const t of TOOLS) { this[t] = Math.floor(before[t] * eco.carry.tools + 1e-9); this.paid[t] = Array(this[t]).fill(0); }
    }
    this.festivalGood = GOODS[Math.floor(roll(seed, 8, 0) * 3)]; // the trade this season's festival celebrates
    this.town = 0;
    this.energy = eco.energy.cap; this.rested = 0;
    this.kilnHours = 0; this.castsToday = 0; this.casts = 0; this.sailings = 0;
    this.ship = null; // {route, back, level}
    this.index = { fish: 1, glass: 1, relics: 1 };
    this.orders = []; // {good, amount, pay, until}
    this.arrears = 0;
    this.actions = 0;
    this.log = { purchases: [], days: [], work: 0, visits: 0, ordersSeen: 0, ordersFilled: 0, made: { fish: 0, glass: 0, relics: 0 }, output: 0, energySpent: 0, upkeep: 0 };
    this.#newDay();
  }

  // ---- looking ----
  get day() { return Math.floor(this.time / 24); }
  get daysLeft() { return DAYS - this.time / 24; }
  get festivalOn() { return this.time >= FESTIVAL[0] * 24 && this.time < FESTIVAL[1] * 24; }
  /** What the festival multiplies this good's output by right now. */
  boost(good) { return this.festivalOn && good === this.festivalGood ? 1 + this.eco.festival.boost : 1; }
  get energyNow() { return this.energy + this.rested; }
  /** Today's middle price of a good, before fee or markup. */
  price(good) {
    const e = this.eco;
    const today = 1 + e.market.swing * (2 * roll(this.seed, 1, this.day, GOODS.indexOf(good)) - 1);
    return e.price[good] * today * this.index[good];
  }
  get marketSize() { return this.eco.market.size * this.eco.market.sizeGrowth ** this.town; }
  sizeOf(good) { return this.marketSize * 10 / this.eco.price[good]; }
  quoteSell(good, n) { const s = this.sizeOf(good); return this.price(good) * s * (1 - Math.exp(-n / s)) * (1 - this.eco.market.fee); }
  quoteBuy(good, n) { const s = this.sizeOf(good); return this.price(good) * s * (Math.exp(n / s) - 1) * (1 + this.eco.market.markup); }
  /** Share taken off costs because this town is behind the region. */
  get discount() {
    const c = this.eco.catchup;
    return Math.min(c.max, Math.max(0, regionLevel(this.time / 24) - this.town - c.grace) * c.perLevel);
  }
  listCost(tool, level = this[tool]) { return this.eco[tool].cost * this.eco[tool].costGrowth ** level; }
  toolCost(tool) { return this.listCost(tool) * (this.eco.catchup.tools ? 1 - this.discount : 1); }
  canUpgrade(tool) { return this[tool] < Math.min(MAX_LEVEL, this.town + this.eco.tools.headroom); }
  refundFor(tool) {
    const l = this[tool]; if (l < 1) return 0;
    return this.eco.tools.refund * (this.eco.tools.refundOf === 'paid' ? this.paid[tool][l - 1] : this.listCost(tool, l - 1));
  }
  /** What the next town level needs: {coins, fish, glass, relics}. One good is not needed each time, in turn. */
  townCost() {
    const t = this.eco.town, l = this.town;
    const list = t.cost * t.costGrowth ** Math.min(l, t.bendAt) * t.bendGrowth ** Math.max(0, l - t.bendAt);
    const coins = list * (1 - this.discount), need = { coins };
    GOODS.forEach((g, i) => { need[g] = l % 3 === i ? 0 : coins * t.goodsShare / this.eco.price[g]; });
    return need;
  }
  castYield() { const n = this.eco.nets; return n.yield * n.yieldGrowth ** this.nets * n.thinning ** this.castsToday * this.boost('fish'); }
  kilnStore() { const k = this.eco.kilns; return k.yield * k.yieldGrowth ** this.kilns * Math.min(this.kilnHours, k.holdHours) * this.boost('glass'); }
  /** {energy, hours, chance, haul (relics if it goes well), provisions (coins, paid on leaving)} */
  route(name) {
    const s = this.eco.ships, r = s[name], haul = s.yield * s.yieldGrowth ** this.ships * r.haul;
    return { energy: r.energy, hours: r.hours, chance: r.chance, haul, provisions: r.provisions * r.chance * haul * this.eco.price.relics };
  }

  // ---- acting ----
  #ok() { return ++this.actions <= 400; } // at most 400 actions in one visit
  #useEnergy(n) {
    if (this.energyNow < n - 1e-9) return false;
    const a = Math.min(this.energy, n); this.energy -= a; this.rested = Math.max(0, this.rested - (n - a));
    this.log.energySpent += n; return true;
  }
  #make(good, n) { n *= this.skill; this[good] += n; this.log.made[good] += n; this.log.output += n * this.eco.price[good]; }
  cast() {
    if (!this.#ok() || !this.#useEnergy(1)) return false;
    this.#make('fish', this.castYield() * (0.7 + 0.6 * roll(this.seed, 2, this.casts++)));
    this.castsToday++; this.log.work++; return true;
  }
  collect() {
    if (!this.#ok() || this.kilnHours <= 0 || !this.#useEnergy(this.eco.kilns.energy)) return false;
    this.#make('glass', this.kilnStore()); this.kilnHours = 0; this.log.work++; return true;
  }
  sail(name) {
    if (!this.#ok() || this.ship || !['coast', 'deep'].includes(name)) return false;
    const r = this.route(name);
    if (this.coins < r.provisions || !this.#useEnergy(r.energy)) return false;
    this.coins -= r.provisions; this.log.output -= r.provisions;
    this.ship = { route: name, back: this.time + r.hours, haul: r.haul, chance: r.chance }; this.log.work++; return true;
  }
  sell(good, n) {
    if (!this.#ok() || !GOODS.includes(good) || !(n > 0) || n > this[good] + 1e-9) return 0;
    n = Math.min(n, this[good]);
    const got = this.quoteSell(good, n);
    this[good] -= n; this.coins += got; this.index[good] *= Math.exp(-n / this.sizeOf(good)); return got;
  }
  buy(good, n) {
    if (!this.#ok() || !GOODS.includes(good) || !(n > 0)) return false;
    const cost = this.quoteBuy(good, n);
    if (!(cost <= this.coins)) return false;
    this.coins -= cost; this[good] += n; this.index[good] *= Math.exp(n / this.sizeOf(good)); return true;
  }
  deliver(order) {
    const i = this.orders.indexOf(order);
    if (!this.#ok() || i < 0 || this[order.good] < order.amount - 1e-9) return false;
    this[order.good] = Math.max(0, this[order.good] - order.amount); this.coins += order.pay; this.orders.splice(i, 1); this.log.ordersFilled++; return true;
  }
  upgrade(tool) {
    if (!this.#ok() || !TOOLS.includes(tool) || !this.canUpgrade(tool)) return false;
    const cost = this.toolCost(tool); if (cost > this.coins) return false;
    this.log.purchases.push({ time: this.time, what: tool, cost, discount: this.eco.catchup.tools ? this.discount : 0 });
    this.coins -= cost; this.paid[tool].push(cost); this[tool]++; return true;
  }
  dismantle(tool) {
    if (!this.#ok() || !TOOLS.includes(tool) || this[tool] < 1) return 0;
    const back = this.refundFor(tool); this.coins += back; this.paid[tool].pop(); this[tool]--; return back;
  }
  build() {
    if (!this.#ok() || this.town >= MAX_LEVEL) return false;
    const need = this.townCost();
    if (this.coins < need.coins || GOODS.some((g) => this[g] < need[g] - 1e-9)) return false;
    this.log.purchases.push({ time: this.time, what: 'town', cost: need.coins, discount: this.discount });
    this.coins -= need.coins; for (const g of GOODS) this[g] = Math.max(0, this[g] - need[g]);
    this.town++; return true;
  }

  // ---- time ----
  #newDay() {
    const o = this.eco.orders;
    this.castsToday = 0;
    this.orders = this.orders.filter((x) => x.until > this.time);
    const count = o.perDay + (this.festivalOn ? this.eco.festival.extraOrders : 0);
    this.log.ordersSeen += count;
    for (let i = 0; i < count; i++) {
      const good = GOODS[Math.floor(roll(this.seed, 3, this.day, i) * 3)];
      const amount = this.sizeOf(good) * o.share * (0.6 + 0.8 * roll(this.seed, 4, this.day, i));
      this.orders.push({ good, amount, pay: amount * this.eco.price[good] * (1 + o.premium), until: this.time + 48 });
    }
  }
  #endDay() {
    const u = this.eco.upkeep, due = this.town > 0 ? u.cost * u.growth ** this.town : 0;
    this.log.days.push({ day: this.time / 24 - 1, town: this.town, coins: this.coins, goods: GOODS.reduce((v, g) => v + this[g] * this.eco.price[g], 0), output: this.log.output });
    this.arrears = Math.min(this.arrears + due, due * (1 + u.arrearsDays));
    const pay = Math.min(this.coins, this.arrears); this.coins -= pay; this.log.upkeep += pay;
    this.arrears = u.arrearsDays > 0 ? this.arrears - pay : 0;
  }
  #pass(h) {
    const e = this.eco.energy, toFull = Math.max(0, (e.cap - this.energy) / e.perHour);
    this.energy = Math.min(e.cap, this.energy + h * e.perHour);
    if (h > toFull) this.rested = Math.max(this.rested, Math.min(e.restedCap, this.rested + (h - toFull) * e.restedPerHour));
    this.kilnHours += h; this.time += h;
    for (const g of GOODS) this.index[g] = 1 + (this.index[g] - 1) * Math.exp(-this.eco.market.recoveryPerDay * h / 24);
    if (this.ship && this.time >= this.ship.back) {
      const s = this.ship; this.ship = null;
      const good = roll(this.seed, s.route === 'coast' ? 5 : 6, this.sailings++) < s.chance;
      this.#make('relics', s.haul * (good ? 1 : 0.15) * this.boost('relics'));
    }
  }
  /** Moves time on to the given hour, stopping at each midnight and each ship's return. */
  advanceTo(time) {
    this.actions = 0;
    while (this.time < time - 1e-9) {
      const midnight = (Math.floor(this.time / 24 + 1e-9) + 1) * 24;
      let next = Math.min(time, midnight);
      if (this.ship && this.ship.back > this.time) next = Math.min(next, this.ship.back);
      this.#pass(next - this.time);
      if (Math.abs(this.time - midnight) < 1e-9) { this.time = midnight; this.#endDay(); if (midnight < DAYS * 24) this.#newDay(); }
    }
  }
  /** Town level plus how far the town is towards affording the next one (0 to 1), counting coins and goods held. */
  get progress() {
    const need = this.townCost(); let cost = need.coins, have = Math.min(this.coins, need.coins);
    for (const g of GOODS) { const p = this.eco.price[g]; cost += need[g] * p; have += Math.min(this[g], need[g]) * p; }
    return this.town + Math.min(0.99, have / cost);
  }
}

/**
 * Plays one season. A player is:
 *   { name, visits(day, random) -> list of hours (0-23.9) at which the player opens the game that day,
 *     play(game, memory) -> acts during one visit, startDay (default 0), skill (default 1) }
 * random(n) gives a fixed random number in [0,1) for that seed, day and n.
 * options: untilDay; before (last season's finished Game, for a second season); live ('slow' or 'fast', applied on day 28).
 * Returns the finished Game: game.town, game.progress and game.log.
 */
export function season(eco, player, seed, { untilDay = DAYS, before = null, live = null } = {}) {
  const game = new Game(eco, seed, { startDay: player.startDay ?? 0, skill: player.skill ?? 1, before }), memory = {};
  for (let day = game.startDay; day < untilDay; day++) {
    if (live && day >= LIVE_DAY && game.eco === eco) { game.advanceTo(day * 24); game.eco = withLive(eco, live); }
    const hours = player.visits(day, (n) => roll(seed, 7, day, n)).slice().sort((a, b) => a - b);
    for (const h of hours) { game.advanceTo(day * 24 + h); game.log.visits++; player.play(game, memory); }
  }
  game.advanceTo(untilDay * 24);
  return game;
}
