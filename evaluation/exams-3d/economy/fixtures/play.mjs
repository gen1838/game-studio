// node play.mjs <economy.json>                          every player once: hours, flights, purchases
// node play.mjs <economy.json> <player> <shape> <seed>  the diary of one game
import { readFileSync } from 'node:fs';
import { check, archipelago, playGame, PLAYERS, PLANS, SHAPES, WORK } from './sim.mjs';
const [file, player, shape = 'wide', seed = '1'] = process.argv.slice(2);
const eco = JSON.parse(readFileSync(file, 'utf8')), bad = check(eco);
if (bad.length) { console.log('This economy cannot be played:\n  ' + bad.join('\n  ')); process.exit(1); }
if (!player) for (const p of [...Object.keys(PLAYERS), ...Object.keys(PLANS)]) {
  const cells = SHAPES.map(s => {
    const g = playGame(eco, { player: p, world: archipelago(+seed, s), seed: +seed }), f = g.log.filter(l => l.pick);
    return `${s} ${g.finished ? g.hours.toFixed(1) + ' h' : 'unfinished'}, ${f.length} flights, ${g.owned.length - 4} parts`;
  });
  console.log(p.padEnd(13), cells.join(' | '));
} else {
  const g = playGame(eco, { player, world: archipelago(+seed, shape), seed: +seed });
  for (const l of g.log) {
    const at = `${Math.floor(l.minute / 60)}:${String(Math.floor(l.minute % 60)).padStart(2, '0')}`.padStart(6);
    if (l.bought.length) console.log(`${at}  buys ${l.bought.join(', ')}`);
    if (!l.board) continue;
    const board = l.board.map(b => `${b.kind} ${b.rate.toFixed(1)}`).join(', ');
    console.log(`${at}  licence ${l.rank}, ${Math.round(l.money)} marks. Marks a minute on the board: ${board}. ` + (l.pick
      ? `Flies ${l.pick.kind} with ${l.pick.kite.join('+')}: ${l.pick.wrecked ? 'WRECKED, ' : ''}+${l.pick.pay.toFixed(0)} -${l.pick.cost.toFixed(0)} in ${l.pick.took.toFixed(1)} min` : 'Waits ashore'));
  }
  console.log(g.finished ? `Finished in ${g.hours.toFixed(1)} hours` : 'Never finished');
}
