// node kitewake/tools/measure.mjs [--full] [--size 1920x1080] [--flights a,b] [--seconds 600] [--again] [--own <folder>[,<folder>]]
// Flies flights 1 to 3 by itself in real time, V-Sync off, and says how long the pictures took. Nobody has to
// steer. Uses the release program with the test pack, so scripts are as fast as in the player's game.
// Shaders are compiled afresh, as on a player's first day; --again keeps those of the last run.
// Results: slow.csv (a line for each picture over 16.7 ms) and summary.txt, in the folder it names at the end.
import { copyFileSync, existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { engine, fail, host, needEngine, option, place, program, runGame, takeTurn, testProgram, workspace } from './lib.mjs';

const args = process.argv.slice(2);
const flag = (name) => args.includes(name) && args.splice(args.indexOf(name), 1).length > 0;
const ws = workspace(option(args, '--own'));
const size = option(args, '--size') ?? '1920x1080';
const flights = (option(args, '--flights') ?? 'the_letter,pascos_stairs,first_whistle').split(',');
const seconds = Number(option(args, '--seconds') ?? 600);
const [full, again] = [flag('--full'), flag('--again')];
if (args.length || !/^\d+x\d+$/.test(size) || !(seconds > 0)) fail('Usage: node kitewake/tools/measure.mjs [--full] [--size 1920x1080] [--flights a,b] [--seconds 600] [--again] [--own <folder>]');

await needEngine();
const letGo = await takeTurn(ws);
const built = await testProgram(ws);
const folder = join(ws.base, 'measure');
const home = join(folder, 'home');
if (!again) rmSync(home, { recursive: true, force: true });
mkdirSync(folder, { recursive: true });
const exe = join(folder, program('Kitewake'));
place(engine().template(host, 'release'), exe);
copyFileSync(built.pack, join(folder, 'Kitewake.pck'));
if (ws.own) letGo();
for (const name of ['slow.csv', 'summary.txt']) rmSync(join(folder, name), { force: true });
const wish = join(folder, 'measure.json');
writeFileSync(wish, JSON.stringify({ flights, out: folder.replaceAll('\\', '/'), full, seconds }));
console.log(`${built.id}: flying ${flights.join(', ')}. Please leave the computer alone until this ends, at most ${Math.ceil(flights.length * seconds / 60) + 5} minutes.`);
const run = await runGame(ws, exe, ['--', `--measure=${wish.replaceAll('\\', '/')}`], { window: true, size, fps: 0, sound: true, home, timeout: (flights.length * seconds + 300) * 1000 });
letGo();
writeFileSync(join(folder, 'output.txt'), run.text);
const summary = join(folder, 'summary.txt');
if (existsSync(summary)) console.log(readFileSync(summary, 'utf8').trim());
else console.log(`No summary: exit ${run.code}\n${run.text.trim().split('\n').slice(-15).join('\n')}`);
for (const error of run.errors) console.log(error);
console.log(`Results: ${folder}`);
process.exit(existsSync(summary) ? 0 : 1);
