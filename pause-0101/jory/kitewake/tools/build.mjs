// node kitewake/tools/build.mjs test|windows|linux [folder] [--own <folder>[,<folder>]]
// Prints the build ID. "test" is for this computer and holds the test driver; the others never do.
import { copyFileSync, mkdirSync, statSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { exportStage, fail, gather, needEngine, option, place, program, project, stage, takeTurn, testProgram, workspace } from './lib.mjs';

const args = process.argv.slice(2);
const ws = workspace(option(args, '--own'));
const [target, wish] = args;
if (!['test', 'windows', 'linux'].includes(target)) fail('Usage: node kitewake/tools/build.mjs test|windows|linux [folder] [--own <folder>[,<folder>]]');
await needEngine();
const letGo = await takeTurn(ws, target === 'test' ? 'test' : 'release');
mkdirSync(join(project, 'builds'), { recursive: true });
writeFileSync(join(project, 'builds', '.gdignore'), '');
const into = (id) => {
  const folder = wish ? resolve(wish) : join(project, 'builds', `${id}-${target}`);
  mkdirSync(folder, { recursive: true });
  return folder;
};
const files = gather(ws);
let id, file, code = 0;
if (target === 'test') {
  const built = await testProgram(ws, files);
  id = built.id;
  file = join(into(id), program('Kitewake'));
  place(built.exe, file);
  copyFileSync(built.pack, join(into(id), 'Kitewake.pck'));
} else {
  const staged = stage(ws, 'release', files);
  id = staged.id;
  file = join(into(id), target === 'windows' ? 'Kitewake.exe' : 'Kitewake.x86_64');
  // The file is there to look at, but a release with errors does not count as built.
  if ((await exportStage(staged, target === 'windows' ? 'Windows' : 'Linux', 'release', file)).length) code = 1;
}
letGo();
const missing = ['sky/sky.tscn', 'flight/kite.tscn', 'flight/chase_camera.gd', 'flight/player_pilot.gd', 'flights/runner.gd', 'ui/ui.tscn', 'sound/sound.tscn', 'story/lines.json']
  .filter((path) => !files.has(path));
if (missing.length) console.error(`Not there yet, so left out or replaced by a stand-in: ${missing.join(', ')}`);
if (ws.own) console.error(`A private build: the last commit with ${ws.own.join(', ')} from the working tree.`);
console.error(`${file} (${Math.round(statSync(file).size / 1e6)} MB)`);
console.log(id);
process.exit(code);
