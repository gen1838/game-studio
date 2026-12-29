// Once: art's set, as it is now, and my files into the branch's own working copy.
import { cpSync, mkdirSync, rmSync, writeFileSync } from 'node:fs';
const B = '/tmp/claude-0/s/599889995537/scratchpad/faster-start/kitewake';
const K = '/tmp/claude-0/s/599889995537/scratchpad/look/set/kitewake';
const T = '/home/user/game-studio/kitewake';
for (const part of ['look', 'sky', 'props', 'tests/test_look_painted.gd', 'tests/test_look_street.gd', 'project.godot']) cpSync(`${K}/${part}`, `${B}/${part}`, { recursive: true });
for (const gone of ['ink', 'ink_line', 'land_ink']) rmSync(`${B}/look/${gone}.gdshader`, { force: true });
for (const file of ['core/preparing.gd', 'core/game.gd', 'core/lean_shaders.gd', 'core/driver/frame_watch.gd', 'tests/test_core_lean.gd', 'tools/measure.mjs', 'tools/shaders.mjs']) cpSync(`${T}/${file}`, `${B}/${file}`);
// The same Godot as the shared copy, nothing fetched again.
mkdirSync(`${B}/.tools`, { recursive: true });
cpSync(`${T}/.tools/godot.json`, `${B}/.tools/godot.json`);
writeFileSync(`${B}/.tools/.gdignore`, '');
