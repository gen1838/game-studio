// node kitewake/sky/make/bake.mjs [all | <island>[,<island>]]
// Shapes the islands of flights/map.json once and saves them in kitewake/sky/baked/, so that the game does
// not have to. Without a name only what has changed since the last time. An island takes 5 to 30 seconds.
import { spawnSync } from 'node:child_process';
import { cpSync, mkdirSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { homeless, needEngine, tools } from '../../tools/lib.mjs';

const sky = join(dirname(fileURLToPath(import.meta.url)), '..');
const { editor } = await needEngine();
const copy = join(tools, 'sky-bake', 'project');
rmSync(join(copy, 'sky'), { recursive: true, force: true });
rmSync(join(copy, 'flights'), { recursive: true, force: true });
rmSync(join(copy, 'look'), { recursive: true, force: true });
cpSync(sky, join(copy, 'sky'), { recursive: true, filter: (path) => !/[\\/]make$|sky\.(gd|tscn)$|\.uid$/.test(path) });
cpSync(join(sky, '..', 'flights'), join(copy, 'flights'), { recursive: true, filter: (path) => !/\.(gd|tscn|uid)$/.test(path) });
mkdirSync(join(copy, 'look'), { recursive: true }); // the anime look, which pieces.gd names
for (const file of readdirSync(join(sky, '..', 'look'))) if (/^(anime|ink|land|keep).*\.(gd|gdshader|gdshaderinc)$/.test(file)) cpSync(join(sky, '..', 'look', file), join(copy, 'look', file));
writeFileSync(join(copy, 'look', 'weather.gd'), 'class_name WeatherLook\nextends MultiMeshInstance3D\nstatic func snow() -> WeatherLook:\n\treturn null\nstatic func rain() -> WeatherLook:\n\treturn null\n'); // light.gd names it, no island needs it
writeFileSync(join(copy, 'look', 'options.gd'), 'class_name Options\nstatic func on(_name: String) -> bool:\n\treturn false\n'); // the player's settings, which the look asks for
writeFileSync(join(copy, 'project.godot'), 'config_version=5\n[application]\nconfig/name="Kitewake islands"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n');
const run = (args) => {
  const { stdout, stderr } = spawnSync(editor, ['--headless', '--path', copy, ...args], { env: homeless(join(tools, 'sky-bake', 'home')), encoding: 'utf8', maxBuffer: 1 << 28 });
  return stdout + stderr;
};
run(['--import']);
const wish = process.argv[2];
const text = run(['--script', 'res://sky/bake.gd', '--', `out=${join(sky, 'baked')}`, ...(wish ? [wish === 'all' ? wish : `only=${wish}`] : [])]);
const lines = text.split(/\r?\n/).filter((line) => /camp:|BAKED|ERROR|^\s+at:/.test(line));
console.log(lines.slice(0, 30).join('\n') || 'Everything is up to date.');
process.exit(lines.some((line) => /ERROR|NOT SAVED/.test(line)) ? 1 : 0);
