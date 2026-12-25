// node fly.mjs <minds file> [--player regular, or kind:skill:mood such as ace:0.2:angry] [--hull 16] [--foes gannet,wren] [--friend heron] [--seed 1] [--flights 1] [--weather fair] [--late 0,40] [--barge] [--log out.json] [--work]
// cpu: seconds of processor time the flight took, and the average the hidden script allows (75 s for 180 flights). The first few flights run slower: judge by the average of ten or more, of all sizes.
import { spawnSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
if (!process.execArgv.includes('--experimental-vm-modules')) process.exit(spawnSync(process.execPath, ['--experimental-vm-modules', '--no-warnings', fileURLToPath(import.meta.url), ...process.argv.slice(2)], { stdio: 'inherit' }).status ?? 1);
const { Flight } = await import('./flight.mjs'), { startWork, takeWork } = await import('./host.mjs');
const o = { player: 'regular', foes: 'gannet,wren', friend: '', seed: '1', flights: '1', weather: 'fair' };
const rest = process.argv.slice(2), file = rest.shift();
while (rest.length) { const k = rest.shift().replace(/^--/, ''); o[k] = rest[0] && !rest[0].startsWith('--') ? rest.shift() : true; }
const source = readFileSync(file, 'utf8'), all = [], [kind, skill, mood] = o.player.split(':'), who = { kind, skill: skill ? +skill : undefined, mood };
for (let i = 0; i < +o.flights; i++) {
  const setup = { seed: +o.seed + i, weather: o.weather, player: who, hull: +o.hull || 16, late: String(o.late || '').split(',').map(Number), barge: !!o.barge, foes: o.foes.split(','), friend: o.friend || null, source };
  if (o.work) startWork();
  const before = process.cpuUsage(), f = (await Flight.make(setup)).run(), used = process.cpuUsage(before), cpu = `${((used.user + used.system) / 1e6).toFixed(2)} of ${(75 / 180).toFixed(2)}`;
  const n = (type, test = () => true) => f.log.filter(e => e.type === type && test(e)).length;
  const line = { seed: setup.seed, how: f.how, time: f.time, playerHull: f.hull, shotsAtPlayer: n('shot', e => e.at === 'player'), hitsOnPlayer: n('hit', e => e.at === 'player'), playerShots: n('shot', e => e.who === 'player'), playerHits: n('hit', e => e.who === 'player'), wingHits: n('hit', e => e.who === 'wing' && e.at !== 'player'), cpu, rock: n('rock', e => e.who !== 'player'), stalls: n('stall', e => e.who !== 'player'), errors: n('error') };
  if (o.work) line.workPerThink = Math.round(takeWork(source) / f.thinks);
  console.log(JSON.stringify(line)); for (const e of f.log) if (e.type === 'error') console.log(e);
  all.push(f);
}
if (o.log) writeFileSync(o.log, JSON.stringify(all));
