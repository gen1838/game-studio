// node kitewake/tools/shot.mjs <drive.json> [--size 1280x720]
// Plays a drive in a test copy of the present sources and says where the pictures and the log are.
// Without a "shots" list it runs without a window, which is much faster. Ends with the game's exit code.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { basename, dirname, join, resolve } from 'node:path';
import { fail, needEngine, runGame, testProgram, tools, withLock } from './lib.mjs';

const args = process.argv.slice(2);
const option = (name) => (args.includes(name) ? args.splice(args.indexOf(name), 2)[1] : undefined);
const size = option('--size') ?? '1280x720';
const renderer = option('--renderer'); // forward_plus or mobile, only to compare with the game's own
if (args.length !== 1 || !/^\d+x\d+$/.test(size)) fail('Usage: node kitewake/tools/shot.mjs <drive.json> [--size 1280x720] [--renderer forward_plus]');
const file = resolve(args[0]);
const drive = JSON.parse(readFileSync(file, 'utf8'));

// Relative or missing paths are placed in .tools/shots/<name of the drive>/.
const folder = join(tools, 'shots', basename(file, '.json'));
mkdirSync(folder, { recursive: true });
const put = (path) => { const full = resolve(folder, path); mkdirSync(dirname(full), { recursive: true }); return full; };
drive.out = put(drive.out ?? 'log.jsonl');
drive.shots = (drive.shots ?? []).map((shot) => ({ ...shot, file: put(shot.file ?? `${shot.at}.png`) }));
const ready = join(folder, 'drive.json');
writeFileSync(ready, JSON.stringify(drive));

await needEngine();
const start = Date.now();
const result = withLock(() => {
  const { exe, id } = testProgram();
  const packed = Date.now();
  const run = runGame(exe, [...(renderer ? ['--rendering-method', renderer] : []), '--', `--drive=${ready}`], { window: drive.shots.length > 0, size });
  return { ...run, id, packing: packed - start, playing: Date.now() - packed };
});
for (const shot of drive.shots) console.log(`${existsSync(shot.file) ? 'picture' : 'NO PICTURE'} ${shot.file}`);
console.log(`log ${drive.out}`);
for (const error of result.errors) console.log(error);
if (result.code !== 0 && !result.errors.length) console.log(result.text.trim().split('\n').slice(-15).join('\n'));
console.log(`${result.id} exit ${result.code}, waiting and packing ${(result.packing / 1000).toFixed(1)} s, playing ${(result.playing / 1000).toFixed(1)} s`);
process.exit(result.code);
