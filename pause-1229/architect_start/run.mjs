// node run.mjs <name> <check> [--keep] [--old] [--names <run>] [--day <n>] [--put <file>]: a check in a private copy:
// the last commit, art's set, my files from the tree, tests/ here.
// --keep: with the shader cache of the run before. --old: without my files. --names: shader names from that run's cache.
// --day: as on the first day n. --put: writes the names of this run to this file, under f/. f/ is laid over all.
import { readFileSync, readdirSync, mkdirSync, rmSync, existsSync, writeFileSync } from 'node:fs';
import { dirname } from 'node:path';
import * as lib from '/home/user/game-studio/kitewake/tools/lib.mjs';
const S = '/tmp/claude-0/s/599889995537/scratchpad/architect_start';
const K = '/tmp/claude-0/s/599889995537/scratchpad/look/set/kitewake';
const T = '/home/user/game-studio/kitewake';
const MINE = ['core/preparing.gd', 'core/lean_shaders.gd', 'core/game.gd', 'tests/test_core_lean.gd'];
const args = process.argv.slice(2);
const [from, day, put] = ['--names', '--day', '--put'].map((called) => lib.option(args, called));
const [name, check, ...rest] = args;
const ws = { base: `${S}/ws-${name}`, own: ['look/kite_ink.gdshader'] };
mkdirSync(ws.base, { recursive: true });
const namesOf = (run) => {
  const cache = `${S}/ws-${run}/home-run/Kitewake/shader_cache/SceneShaderGLES3`;
  return readdirSync(cache).flatMap((folder) => readdirSync(`${cache}/${folder}`)).map((file) => file.replace(/\.cache$/, '')).sort();
};
const src = lib.gather(ws);
const over = (folder) => {
  if (!existsSync(folder)) return;
  for (const e of readdirSync(folder, { recursive: true, withFileTypes: true })) if (e.isFile()) {
    const full = `${e.parentPath}/${e.name}`;
    src.set(full.slice(folder.length + 1), readFileSync(full));
  }
};
// The set may be an older copy of core/: that comes from the last commit, the driver from the tree.
const core = new Map([...src].filter(([path]) => path.startsWith('core/')));
over(K);
for (const [path, bytes] of core) src.set(path, bytes);
if (!rest.includes('--old')) {
  for (const file of MINE) src.set(file, readFileSync(`${T}/${file}`));
  over(`${S}/f`);
}
if (from) src.set('core/shaders.json', Buffer.from(JSON.stringify(namesOf(from))));
for (const e of readdirSync(`${S}/tests`)) src.set(`tests/${e}`, readFileSync(`${S}/tests/${e}`));
for (const path of [...src.keys()]) if (/(^|\/)\.|\.(md|uid|tmp)$|\/listen\//.test(path)) src.delete(path);
const made = await lib.testProgram(ws, src);
const home = `${ws.base}/home-run`;
if (!rest.includes('--keep')) rmSync(home, { recursive: true, force: true });
const run = await lib.runGame(ws, made.exe, ['--', `--check=${check}`, ...(day ? [`--day=${day}`] : [])], { window: true, size: '640x360', fps: 15, home, timeout: 1500000 });
console.log(made.id);
console.log(run.text.split('\n').filter((l) => /SAY|PICTURE|FAIL|rror|passed|TIME|^     /.test(l)).slice(0, 200).join('\n'));
if (put && run.text.includes('programs in')) {
  const names = namesOf(name);
  mkdirSync(dirname(`${S}/f/${put}`), { recursive: true });
  writeFileSync(`${S}/f/${put}`, `${JSON.stringify(names, null, 1)}\n`);
  console.log(`${names.length} names in f/${put}`);
}
console.log('exit', run.code);
