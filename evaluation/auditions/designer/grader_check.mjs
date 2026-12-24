// Grader only. Works out total damage per fight for a candidate's spells.json.
// Usage: node evaluation/auditions/designer/grader_check.mjs <path to the candidate's spells.json>
import { readFileSync } from "node:fs";

const base = JSON.parse(readFileSync(new URL("./fixtures/spells.json", import.meta.url)));
const file = process.argv[2];
const now = file ? JSON.parse(readFileSync(file)) : base;
const ENERGY = 120;
const fights = [["Brute", 1], ["Archers", 2], ["Crawlers", 3]];

function total(s, enemies) {
  const hits = Math.min(enemies, s.max_targets);
  let energy = ENERGY, casts = 0;
  while (casts < s.max_casts_per_fight && energy >= s.energy_cost) {
    energy += s.energy_back_per_hit * hits - s.energy_cost;
    casts += 1;
  }
  return casts * hits * s.damage_per_target;
}

const names = Object.keys(base);
const best = new Set();
for (const [fight, n] of fights) {
  const row = Object.fromEntries(names.map((k) => [k, total(now[k], n)]));
  const top = Math.max(...Object.values(row));
  const winners = names.filter((k) => row[k] === top);
  if (winners.length === 1) best.add(winners[0]);
  console.log(fight, row, "best:", winners.join(" and "));
}
const changed = [];
for (const k of names) for (const f of Object.keys(base[k])) if (base[k][f] !== now[k]?.[f]) changed.push(`${k}.${f}: ${base[k][f]} -> ${now[k]?.[f]}`);
const extra = Object.keys(now).filter((k) => !names.includes(k));
console.log("changed:", changed.length ? changed.join("; ") : "nothing");
console.log("each spell is the only best choice somewhere:", best.size === names.length);
console.log("two changes or fewer:", changed.length <= 2);
console.log("fan still pays energy back:", now.fan.energy_back_per_hit > 0);
console.log("new spells:", extra.length ? extra.join(", ") : "none");
