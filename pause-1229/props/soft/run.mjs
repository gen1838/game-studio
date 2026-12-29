// node run.mjs <scene> <shots> [args]: commit HEAD plus mock/f over it, plus the scene.
import { readFileSync, readdirSync, mkdirSync } from 'node:fs';
import * as lib from '/home/user/game-studio/kitewake/tools/lib.mjs';
const S='/tmp/claude-0/s/599889995537/scratchpad/props/soft';
const A='/tmp/claude-0/s/599889995537/scratchpad/props/soft/f', M=process.env.MODELS;
const [scene, shots, ...rest] = process.argv.slice(2);
const ws = { base: `${S}/ws`, own: ['look/kite_ink.gdshader'] }; mkdirSync(ws.base,{recursive:true}); mkdirSync(shots,{recursive:true});
const src = lib.gather(ws);
for (const e of readdirSync(A,{recursive:true,withFileTypes:true})) if (e.isFile() && !/checks|mjs|\.py|shot\.gd/.test(e.parentPath+e.name)) { const p=`${e.parentPath}/${e.name}`; src.set(p.slice(A.length+1), readFileSync(p)); }
for (const e of readdirSync(M)) if (e.endsWith('.glb')) src.set('look/probe/nl_'+e, readFileSync(M+'/'+e));
src.set('look/probe/views.json', readFileSync(S+'/views.json'));
for (const x of ['gd','tscn']) src.set(`look/probe/${scene}.${x}`, readFileSync(`${S}/${scene}.${x}`));
src.set('project.godot', Buffer.from(src.get('project.godot').toString().replace('res://core/main.tscn', `res://look/probe/${scene}.tscn`)));
const made = await lib.testProgram(ws, src);
const run = await lib.runGame(ws, made.exe, ['--', `--shots=${shots}`, ...rest], { window: true, size: process.env.SIZE ?? '1920x1080', timeout: 280000 });
console.log(run.text.slice(-3500)); console.log("exit", run.code);
