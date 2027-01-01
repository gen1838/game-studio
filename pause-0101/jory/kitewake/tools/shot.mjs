// node kitewake/tools/shot.mjs <drive.json> [--own <folder>[,<folder>]] [--size 1280x720]
// Plays a drive in a test copy of the present sources and says where the pictures and the log are.
// Without a "shots" list it runs without a window, which is much faster. Ends with the game's exit code.
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { basename, dirname, join, resolve } from 'node:path';
import { explain, fail, needEngine, option, runGame, takeTurn, testProgram, workspace } from './lib.mjs';

const args = process.argv.slice(2);
const ws = workspace(option(args, '--own'));
const size = option(args, '--size') ?? '1280x720';
const renderer = option(args, '--renderer'); // forward_plus or mobile, only to compare with the game's own
if (args.length !== 1 || !/^\d+x\d+$/.test(size)) fail('Usage: node kitewake/tools/shot.mjs <drive.json> [--own <folder>[,<folder>]] [--size 1280x720] [--renderer forward_plus]');
const file = resolve(args[0]);
const drive = JSON.parse(readFileSync(file, 'utf8'));

// Relative or missing paths are placed in .tools/shots/<name of the drive>/, with --own in the private copy.
const folder = join(ws.base, 'shots', basename(file, '.json'));
mkdirSync(folder, { recursive: true });
const put = (path) => { const full = resolve(folder, path); mkdirSync(dirname(full), { recursive: true }); return full; };
drive.out = put(drive.out ?? 'log.jsonl');
drive.shots = (drive.shots ?? []).map((shot) => ({ ...shot, file: put(shot.file ?? `${shot.at}.png`) }));
const ready = join(folder, 'drive.json');

await needEngine();
const start = Date.now();
const letGo = await takeTurn(ws);
writeFileSync(ready, JSON.stringify(drive));
// An old picture must not pass for a new one.
for (const shot of drive.shots) rmSync(shot.file, { force: true });
const { exe, id } = await testProgram(ws);
if (ws.own) letGo();
const packed = Date.now();
const run = await runGame(ws, exe, [...(renderer ? ['--rendering-method', renderer] : []), '--', `--drive=${ready}`], { window: drive.shots.length > 0, size });
const played = Date.now();
letGo();

for (const shot of drive.shots) console.log(`${existsSync(shot.file) ? 'picture' : 'NO PICTURE'} ${shot.file}`);
console.log(`log ${drive.out}`);
const why = explain(run.text, ws);
if (why) console.log(why);
for (const error of run.errors) console.log(error);
if (run.code !== 0 && !run.errors.length) console.log(run.text.trim().split('\n').slice(-15).join('\n'));
console.log(`${id} exit ${run.code}, waiting and packing ${((packed - start) / 1000).toFixed(1)} s, playing ${((played - packed) / 1000).toFixed(1)} s`);
process.exit(run.code);
