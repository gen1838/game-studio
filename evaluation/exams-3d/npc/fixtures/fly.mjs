// node fly.mjs <minds file> [--player regular] [--foes gannet,wren] [--friend heron] [--seed 1] [--flights 1] [--weather fair] [--log out.json] [--work]
import { spawnSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
if (!process.execArgv.includes('--experimental-vm-modules')) process.exit(spawnSync(process.execPath, ['--experimental-vm-modules', '--no-warnings', fileURLToPath(import.meta.url), ...process.argv.slice(2)], { stdio: 'inherit' }).status ?? 1);
const { Flight } = await import('./flight.mjs'), { startWork, takeWork } = await import('./host.mjs');
const o = { player: 'regular', foes: 'gannet,wren', friend: '', seed: '1', flights: '1', weather: 'fair' };
const rest = process.argv.slice(2), file = rest.shift();
while (rest.length) { const k = rest.shift().replace(/^--/, ''); o[k] = rest[0] && !rest[0].startsWith('--') ? rest.shift() : true; }
const source = readFileSync(file, 'utf8'), all = [];
for (let i = 0; i < +o.flights; i++) {
  const setup = { seed: +o.seed + i, weather: o.weather, player: o.player, foes: o.foes.split(','), friend: o.friend || null, source };
  if (o.work) startWork();
  const f = (await Flight.make(setup)).run();
  const n = (type, test = () => true) => f.log.filter(e => e.type === type && test(e)).length;
  const line = { seed: setup.seed, how: f.how, time: f.time, playerHull: f.hull, shotsAtPlayer: n('shot', e => e.at === 'player'), hitsOnPlayer: n('hit', e => e.at === 'player'), playerShots: n('shot', e => e.who === 'player'), playerHits: n('hit', e => e.who === 'player'), wingHits: n('hit', e => e.who === 'wing' && e.at !== 'player'), rock: n('rock', e => e.who !== 'player'), stalls: n('stall', e => e.who !== 'player'), errors: n('error') };
  if (o.work) line.workPerThink = Math.round(takeWork(source) / f.thinks);
  console.log(JSON.stringify(line)); for (const e of f.log) if (e.type === 'error') console.log(e);
  all.push(f);
}
if (o.log) writeFileSync(o.log, JSON.stringify(all));
