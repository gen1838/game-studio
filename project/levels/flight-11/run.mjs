// levels, flight 11: a series, numbers only, no window, no sound. From the root of a checkout that has this folder's kitewake/ copied over it.
//   node project/levels/flight-11/run.mjs [at once, 6] [fights a line, 20] [part of a line, "clumsy", or "all" for the whole fights too]
import { appendFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
const root = process.cwd();
const { explain, gather, needEngine, runGame, takeTurn, testProgram, workspace } = await import(pathToFileURL(resolve(root, 'kitewake/tools/lib.mjs')).href);
const [atOnce = '6', fights = '20', only = ''] = process.argv.slice(2);
const out = resolve(root, 'project/levels/flight-11/results');
mkdirSync(out, { recursive: true });
await needEngine();
const ws = workspace();
const letGo = await takeTurn(ws);
const program = await testProgram(ws, gather(ws));
letGo();
const file = join(out, 'series.txt');
writeFileSync(file, `program ${program.id}, ${new Date().toISOString()}\n`);
const lines = (only === 'all' ? ['clumsy win', 'beginner win', 'expert win', 'beginner refuses'] : []).concat(['clumsy goes', 'beginner goes', 'clumsy refuses']).filter((line) => only === 'all' || line.includes(only));
const jobs = lines.flatMap((line) => Array.from({ length: Number(fights) }, (_, i) => ({ line, number: i + 1 })));
const found = new Map(lines.map((line) => [line, []]));
let broken = 0;
let next = 0;
async function play({ line, number }, lane) {
  const run = await runGame(ws, program.exe, ['--', '--check=test_flights_wrong_note.gd:test_trying'], { home: join(ws.base, 'series-home', String(lane)), timeout: 1_500_000 }, Object.assign(process.env, { KITEWAKE_WHO: line, KITEWAKE_ONLY: String(number) }));
  const said = run.text.split(/\r?\n/).filter((one) => /^(FLOWN|SERIES|FAIL|SCRIPT ERROR|ERROR)/.test(one));
  appendFileSync(file, `${said.join('\n') || `NOTHING SAID, code ${run.code}: ${explain(run.text, ws)}`}\n`);
  const row = said.find((one) => one.startsWith(`SERIES ${line} ${number} `));
  if (!row) { broken++; console.log(`BROKEN ${line} ${number}`); return; }
  const parts = row.split(' ').slice(4);
  const [seconds, won, falls, lost] = parts.map(Number);
  // Seconds from the first whistle at his bell to the first opening: a number, "none" (he never opened) or "never" (no strike).
  found.get(line).push({ seconds, won, falls, lost, open: parts[4], sprung: Number(parts[5]) });
}
await Promise.all(Array.from({ length: Number(atOnce) }, async (_, lane) => { while (next < jobs.length) await play(jobs[next++], lane); }));
const middle = (list) => { const a = [...list].sort((x, y) => x - y); return a.length ? (a[(a.length - 1) >> 1] + a[a.length >> 1]) / 2 : '-'; };
const mean = (list) => (list.length ? (list.reduce((x, y) => x + y, 0) / list.length).toFixed(1) : '-');
for (const [line, all] of found) {
  const row = `TABLE ${line}: done ${all.filter((one) => one.won).length}/${all.length}, seconds median ${middle(all.map((one) => one.seconds))}, hull lost median ${middle(all.map((one) => one.lost))} mean ${mean(all.map((one) => one.lost))}, falls ${all.reduce((sum, one) => sum + one.falls, 0)}`;
  console.log(row);
  appendFileSync(file, `${row}\n`);
  if (/goes|refuses/.test(line)) {
    const each = `EACH ${line}: whistle at his bell to first opening ${all.map((one) => one.open).join(' ')}; strikes there ${all.map((one) => one.sprung).join(' ')}`;
    console.log(each);
    appendFileSync(file, `${each}\n`);
  }
}
// The limits stand in project/kitewake/design/second-turns.md, "The trap in 11", for 20 fights a line.
const limit = (line, what, count, most, least) => {
  const all = found.get(line);
  if (!all || all.length !== 20) return;
  const n = all.filter(count).length;
  const row = `LIMIT ${line}, ${what}: ${n}/20, ${most === undefined ? `at least ${least}` : `at most ${most}`}: ${(most === undefined ? n >= least : n <= most) ? 'met' : 'MISSED'}`;
  console.log(row);
  appendFileSync(file, `${row}\n`);
};
const late = (one) => one.open === 'none' || Number(one.open) >= 15;
limit('clumsy goes', 'strikes and 15 s to the first opening', late, undefined, 18);
limit('beginner goes', 'strikes and 15 s to the first opening', late, undefined, 18);
limit('clumsy goes', 'half his hull in 300 s', (one) => one.won, undefined, 15);
limit('clumsy goes', 'fights with a fall', (one) => one.falls > 0, 6);
limit('beginner goes', 'half his hull in 300 s', (one) => one.won, undefined, 18);
limit('clumsy refuses', 'no strike at his bell', (one) => one.sprung === 0, undefined, 19);
console.log(broken ? `${broken} BROKEN` : 'all ran');
process.exit(broken ? 1 : 0);
