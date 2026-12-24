// node fixtures/run.mjs [economy file]    default: economy.json in the folder you run it from
import { readFileSync } from 'node:fs';
import { season, validate } from './sim.mjs';
import { PLAYERS } from './players.mjs';

const file = process.argv[2] ?? 'economy.json';
const eco = JSON.parse(readFileSync(file, 'utf8'));
const problems = validate(eco);
if (problems.length) { console.log('NOT VALID\n' + problems.join('\n')); process.exit(1); }
console.log(`${file} is valid\n\nplayer                  town level on day 7  28  56  84   finish   nets kilns ships`);
for (const player of PLAYERS) for (const seed of [1, 2]) {
  const g = season(eco, player, seed);
  const levels = [7, 28, 56, 84].map((d) => String(g.log.days[d - 1].town).padStart(3)).join(' ');
  console.log(`${player.name.padEnd(24)}seed ${seed}           ${levels}   ${g.progress.toFixed(2).padStart(6)}   ${g.nets} ${g.kilns} ${g.ships}`);
}
