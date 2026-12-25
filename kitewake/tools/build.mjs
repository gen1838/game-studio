// node kitewake/tools/build.mjs test|windows|linux [folder]
// Prints the build ID. "test" is for this computer and holds the test driver; the others never do.
import { copyFileSync, existsSync, mkdirSync, statSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { exportStage, fail, needEngine, place, program, project, stage, testProgram, withLock } from './lib.mjs';

const [target, wish] = process.argv.slice(2);
if (!['test', 'windows', 'linux'].includes(target)) fail('Usage: node kitewake/tools/build.mjs test|windows|linux [folder]');
await needEngine();
withLock(() => {
  mkdirSync(join(project, 'builds'), { recursive: true });
  writeFileSync(join(project, 'builds', '.gdignore'), '');
  const into = (id) => {
    const folder = wish ? resolve(wish) : join(project, 'builds', `${id}-${target}`);
    mkdirSync(folder, { recursive: true });
    return folder;
  };
  let id, file;
  if (target === 'test') {
    const built = testProgram();
    id = built.id;
    file = join(into(id), program('Kitewake'));
    place(built.exe, file);
    copyFileSync(built.pack, join(into(id), 'Kitewake.pck'));
  } else {
    const staged = stage('release');
    id = staged.id;
    file = join(into(id), target === 'windows' ? 'Kitewake.exe' : 'Kitewake.x86_64');
    // The file is there to look at, but a release with errors does not count as built.
    if (exportStage(staged, target === 'windows' ? 'Windows' : 'Linux', 'release', file).length) process.exitCode = 1;
  }
  const missing = ['sky/sky.tscn', 'flight/kite.tscn', 'flight/chase_camera.gd', 'flight/player_pilot.gd', 'flights/runner.gd', 'ui/ui.tscn', 'sound/sound.tscn', 'story/lines.json']
    .filter((path) => !existsSync(join(project, path)));
  if (missing.length) console.error(`Not made yet, so left out or replaced by a stand-in: ${missing.join(', ')}`);
  console.error(`${file} (${Math.round(statSync(file).size / 1e6)} MB)`);
  console.log(id);
});
