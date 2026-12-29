// npc's number-only trials: no window, no sound. Run from the root of a checkout that has this folder's kitewake/ copied over it.
//   node project/npc/handover-29dec/run.mjs [bank|maud|metal|twelve|all] [at once, 6] [part of a line, "rocks expert"] [fights, 20]
// One process a fight. Writes project/npc/handover-29dec/results/<set>.txt with every fight, and prints the table.
import { appendFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
const root = process.cwd();
const { explain, gather, needEngine, runGame, takeTurn, testProgram, workspace } = await import(pathToFileURL(resolve(root, 'kitewake/tools/lib.mjs')).href);
const [set = 'all', atOnce = '6', only = '', fights = '20'] = process.argv.slice(2);
const out = resolve(root, 'project/npc/handover-29dec/results');
mkdirSync(out, { recursive: true });
await needEngine();
const ws = workspace();
const letGo = await takeTurn(ws);
const program = await testProgram(ws, gather(ws));
letGo();

const people = ['clumsy', 'beginner', 'expert'];
const jobs = [];
const add = (kind, line, check, env) => { if ((set === 'all' || set === kind) && line.includes(only)) jobs.push({ kind, line, check, env }); };
for (const way of ['rocks', 'waits', 'open', 'both', 'slips']) for (const who of people) for (let n = 1; n <= Number(fights); n++) {
  add('bank', `${way} ${who}`, 'test_flights_bank.gd:test_trying', { KITEWAKE_WHO: `${way} ${who}`, KITEWAKE_FIGHTS: fights, KITEWAKE_ONLY: String(n) });
}
for (const line of ['right clumsy', 'right beginner', 'right expert', 'up clumsy', 'up beginner', 'low clumsy', 'low beginner', 'low expert', 'laps beginner', 'laps expert']) {
  add('maud', line, 'test_pilots_maud.gd:test_duels', { KITEWAKE_WHO: line, KITEWAKE_DUELS: fights });
}
for (const who of [...people, 'asleep']) add('metal', who, 'test_pilots_metal.gd:test_waves', { KITEWAKE_WHO: who, KITEWAKE_FIGHTS: fights });
for (const way of ['climbing', 'weaving', 'wide', 'tight', 'level']) add('twelve', way, 'test_pilots_twelve.gd:test_a_long_line', { KITEWAKE_WHO: way });
for (const kind of new Set(jobs.map((job) => job.kind))) writeFileSync(join(out, `${kind}.txt`), `program ${program.id}, ${new Date().toISOString()}\n`);

const bank = new Map();
let broken = 0;
// test_what_they_cost measures time, so it runs alone at the end.
async function play(job, number) {
  const run = await runGame(ws, program.exe, ['--', `--check=${job.check}`], { home: join(ws.base, 'npc-home', String(number)), timeout: 1_500_000 }, Object.assign(process.env, job.env));
  const lines = run.text.split(/\r?\n/).filter((line) => /^(FLOWN|MAUD|METAL|TWELVE|FAIL|SCRIPT ERROR|ERROR)/.test(line));
  const said = lines.join('\n') || `NOTHING SAID, code ${run.code}: ${explain(run.text, ws)}`;
  appendFileSync(join(out, `${job.kind}.txt`), `${said}\n`);
  if (!lines.some((line) => /^(FLOWN|MAUD|METAL|TWELVE)/.test(line)) || lines.some((line) => /^FAIL|ERROR/.test(line))) { broken++; console.log(`BROKEN ${job.line}: ${said.slice(0, 400)}`); }
  if (job.kind !== 'bank') return console.log(lines.filter((line) => /^(MAUD|METAL|TWELVE) (?!FIGHT)/.test(line)).join('\n'));
  const found = said.match(/: (\d+) s, ended (\w+).*falls (\d+)/);
  if (found) bank.set(job.line, [...(bank.get(job.line) ?? []), { time: Number(found[1]), won: found[2] === 'true', falls: Number(found[3]) }]);
}
let next = 0;
await Promise.all(Array.from({ length: Number(atOnce) }, async (_, lane) => { while (next < jobs.length) await play(jobs[next++], lane); }));
if (set === 'twelve' || set === 'all') await play({ kind: 'twelve', line: 'cost', check: 'test_pilots_twelve.gd:test_what_they_cost', env: {} }, 0);
for (const [line, flown] of bank) {
  const times = flown.filter((one) => one.won).map((one) => one.time).sort((a, b) => a - b);
  const middle = times.length ? (times[Math.floor((times.length - 1) / 2)] + times[Math.ceil((times.length - 1) / 2)]) / 2 : '-';
  const row = `TABLE ${line}: won ${times.length}/${flown.length}, median of winners ${middle} s [${times}], falls ${flown.reduce((sum, one) => sum + one.falls, 0)}`;
  console.log(row);
  appendFileSync(join(out, 'bank.txt'), `${row}\n`);
}
console.log(broken ? `${broken} BROKEN` : 'all ran');
process.exit(broken ? 1 : 0);
