// node run.mjs <scene> <shots> [args]: commit HEAD plus mock/f over it, plus the scene.
import { readFileSync, readdirSync, mkdirSync } from 'node:fs';
import * as lib from '/home/user/game-studio/kitewake/tools/lib.mjs';
const S='/tmp/claude-0/s/599889995537/scratchpad/env_newlook/soft';
const [scene, shots, ...rest] = process.argv.slice(2);
const ws = { base: `${S}/ws`, own: ['look/kite_ink.gdshader'] }; mkdirSync(ws.base,{recursive:true}); mkdirSync(shots,{recursive:true});
const src = lib.gather(ws);
for (const e of readdirSync(`${S}/f`,{recursive:true,withFileTypes:true})) if (e.isFile()) { const p=`${e.parentPath}/${e.name}`; src.set(p.slice(S.length+3), readFileSync(p)); }
for (const x of ['gd','tscn']) src.set(`look/probe/${scene}.${x}`, readFileSync(`${S}/${scene}.${x}`));
src.set('project.godot', Buffer.from(src.get('project.godot').toString().replace('res://core/main.tscn', `res://look/probe/${scene}.tscn`)));
const made = await lib.testProgram(ws, src);
const run = await lib.runGame(ws, made.exe, ['--', `--shots=${shots}`, ...rest], { window: true, size: process.env.SIZE ?? '1920x1080', timeout: 900000 });
console.log(run.text.split('\n').filter((l)=>/rror|ERROR|expected|unction|MAP|SUN|GROUND|SAY|at:|:[0-9]+ - /.test(l)).slice(0,30).join('\n').slice(0,5000)); console.log('exit', run.code);
