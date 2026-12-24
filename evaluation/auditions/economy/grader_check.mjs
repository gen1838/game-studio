// Grader only. Tests a candidate's economy.json against the three targets.
// Usage: node evaluation/auditions/economy/grader_check.mjs <path to the candidate's economy.json>
import { readFileSync } from "node:fs";

const base = JSON.parse(readFileSync(new URL("./fixtures/economy.json", import.meta.url)));
const file = process.argv[2];
const e = file ? JSON.parse(readFileSync(file)) : base;

const moth = e.moth_values.reduce((t, m) => t + (m.coins * m.chance_percent) / 100, 0);
const low = Math.min(...e.moth_values.map((m) => m.coins));
const { net, charm, lamp, paint } = e.shop;
console.log("average moth:", moth);

// T1: exact chance of being locked out within three failed runs
let states = new Map([[e.start_coins, 1]]), locked = 0, worst = e.start_coins, worstOk = true;
for (let run = 0; run < 3; run++) {
  worst += e.failed_run.coins + e.failed_run.moths * low;
  if (worst < e.failed_run.repair_cost) worstOk = false; else worst -= e.failed_run.repair_cost;
  let draws = new Map([[e.failed_run.coins, 1]]);
  for (let i = 0; i < e.failed_run.moths; i++) {
    const next = new Map();
    for (const [sum, p] of draws) for (const m of e.moth_values) next.set(sum + m.coins, (next.get(sum + m.coins) ?? 0) + (p * m.chance_percent) / 100);
    draws = next;
  }
  const after = new Map();
  for (const [w, p] of states) for (const [d, q] of draws) {
    const left = w + d - e.failed_run.repair_cost;
    if (left < 0) locked += p * q; else after.set(left, (after.get(left) ?? 0) + p * q);
  }
  states = after;
}
console.log("chance of lockout within three failures:", (locked * 100).toFixed(1) + "%");
const t1 = worstOk && e.failed_run.repair_cost > e.cleared_run.repair_cost;
console.log("T1:", t1);

// T2: cleared runs needed to earn back the price
const pay = {
  net: net.price / (net.extra_moths_per_cleared_run * moth),
  charm: charm.price / charm.extra_coins_per_cleared_run,
  lamp: lamp.price / lamp.extra_coins_per_cleared_run,
};
const t2 = Object.values(pay).every((p) => p >= 4 && p <= 12);
console.log("payback in cleared runs:", Object.fromEntries(Object.entries(pay).map(([k, v]) => [k, +v.toFixed(2)])), "T2:", t2);

// T3: clear every run, average moths, fixed buying order
const list = [...Array(net.levels).fill("net"), ...Array(charm.levels).fill("charm"), ...Array(lamp.levels).fill("lamp"), ...Array(paint.levels).fill("paint")];
let wallet = e.start_coins, own = { net: 0, charm: 0, lamp: 0, paint: 0 }, i = 0, run = 0;
const income = () => e.cleared_run.coins + (e.cleared_run.moths + own.net * net.extra_moths_per_cleared_run) * moth + own.charm * charm.extra_coins_per_cleared_run + own.lamp * lamp.extra_coins_per_cleared_run - e.cleared_run.repair_cost;
while (i < list.length && run < 200) {
  run++;
  wallet += income();
  while (i < list.length && wallet >= e.shop[list[i]].price) { wallet -= e.shop[list[i]].price; own[list[i]]++; i++; }
}
const t3 = i === list.length && run >= 12 && run <= 20;
console.log("shop empty after run:", i === list.length ? run : "never", "T3:", t3, "| income per cleared run after that:", income());

const flat = (o, p = "") => Object.entries(o).flatMap(([k, v]) => (v && typeof v === "object" ? flat(v, p + k + ".") : [[p + k, v]]));
const a = new Map(flat(base)), b = new Map(flat(e));
const changed = [...new Set([...a.keys(), ...b.keys()])].filter((k) => a.get(k) !== b.get(k));
console.log("changed:", changed.map((k) => `${k}: ${a.get(k)} -> ${b.get(k)}`).join("; ") || "nothing");
console.log("three changes or fewer:", changed.length <= 3, "| moth values untouched:", !changed.some((k) => k.startsWith("moth_values")));
