// node count.mjs <test> [args]: a check in a private copy (HEAD + f), with what it prints
import { readFileSync, readdirSync, mkdirSync } from 'node:fs';
import * as lib from '/home/user/game-studio/kitewake/tools/lib.mjs';
const S='/tmp/claude-0/s/599889995537/scratchpad/look/soft'; let [test, ...rest] = process.argv.slice(2);
const K='/tmp/claude-0/s/599889995537/scratchpad/look/set/kitewake'; const ws = { base: `${S}/ws3`, own: ['look/kite_ink.gdshader'] }; mkdirSync(ws.base,{recursive:true});
const src = lib.gather(ws);
const there = new Set();
for (const e of readdirSync(K,{recursive:true,withFileTypes:true})) if (e.isFile()) { const p=`${e.parentPath}/${e.name}`; const r=p.slice(K.length+1); there.add(r); if (src.has(r) || /^(look|sky|props|core|tests)\//.test(r)) src.set(r, readFileSync(p)); }
for (const r of [...src.keys()]) if (!there.has(r)) src.delete(r);
for (const e of readdirSync(`${S}/t`)) src.set(`tests/${e}`, readFileSync(`${S}/t/${e}`));
test = test.split(',').flatMap((one)=>one.includes(':')?[one]:[...String(src.get(`tests/${one}`)).matchAll(/^func (test_\w+)/gm)].map((m)=>`${one}:${m[1]}`)).join(',');
if (process.env.MUT) { const f='sky/shaders/sea.gdshader'; const t=String(src.get(f)); const n=t.replace(/\th\.a \*= mix\(mix\(0\.62.*\n/, '\tif (shape_k.y <= 0.0) { h.a *= mix(0.62, 1.0, smoothstep(1500.0, 7000.0, length(wp - CAMERA_POSITION_WORLD))); }\n'); if (n===t) throw 'no change'; src.set(f, Buffer.from(n)); console.log('fault put back'); }
const made = await lib.testProgram(ws, src);
const run = await lib.runGame(ws, made.exe, ['--', `--check=${test}`, ...rest], { window: true, size: process.env.SIZE ?? '960x540', timeout: 1500000 });
console.log(run.text.split('\n').filter((l)=>/COUNT|SAY|FAIL|TIME|ERROR|passed|^     /.test(l)).slice(0,260).join('\n')); console.log('exit', run.code);
