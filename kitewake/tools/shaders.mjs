// node kitewake/tools/shaders.mjs [--own <folder>[,<folder>]]
// Writes core/shaders.json, the names under which the engine stores the shaders of all flights (core/lean_shaders.gd).
// Run it after any change to a shader of the world: test_drawn_lean_shaders says when. Draws, so it takes minutes.
// --day: writes tests/days/<number>.json instead, for measure.mjs --day <number>. A number is good for one measurement
// on one computer, because the graphics driver remembers the shaders after it.
import { mkdirSync, readdirSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fail, needEngine, option, project, runGame, takeTurn, testProgram, workspace } from './lib.mjs';

const args = process.argv.slice(2);
const ws = workspace(option(args, '--own'));
const day = option(args, '--day');
if (args.length || (day && !(Number(day) > 0))) fail('Usage: node kitewake/tools/shaders.mjs [--day <number>] [--own <folder>[,<folder>]]');
await needEngine();
const letGo = await takeTurn(ws);
const built = await testProgram(ws);
if (ws.own) letGo();
const home = join(ws.base, 'home-shaders');
rmSync(home, { recursive: true, force: true });
mkdirSync(home, { recursive: true });
const run = await runGame(ws, built.exe, ['--', '--check=test_core_lean.gd:test_drawn_lean_shaders', ...(day ? [`--day=${day}`] : [])], { home, window: true, size: '640x360', fps: 15, timeout: 1_500_000 });
letGo();
// Without this line the flights were not all drawn, and names would be missing.
if (!run.text.includes('programs in')) fail(`Not finished, nothing written.\n${run.text.trim().split('\n').slice(-10).join('\n')}`);
// The game lays out empty files for the names of the old list. Those still empty belong to no shader of today.
const EMPTY = 28;
const names = [...new Set(readdirSync(home, { recursive: true }).map(String).filter((path) => path.endsWith('.cache') && statSync(join(home, path)).size > EMPTY).map((path) => path.replaceAll('\\', '/'))
  .map((path) => path.match(/\/SceneShaderGLES3\/\w+\/(\w+)\.cache$/)?.[1]).filter(Boolean))].sort();
if (names.length < 10) fail(`Only ${names.length} shaders found, nothing written.`);
const target = day ? join(project, 'tests', 'days', `${day}.json`) : join(project, 'core', 'shaders.json');
mkdirSync(dirname(target), { recursive: true });
writeFileSync(target, `${JSON.stringify(names, null, 1)}\n`);
console.log(`${built.id}: ${names.length} names written to ${target}`);
