// node count.mjs <test> [args]: a check in a private copy (HEAD + f), with what it prints
import { readFileSync, readdirSync, mkdirSync } from 'node:fs';
import * as lib from '/home/user/game-studio/kitewake/tools/lib.mjs';
const S='/tmp/claude-0/s/599889995537/scratchpad/look/soft'; const [test, ...rest] = process.argv.slice(2);
const ws = { base: `${S}/ws2`, own: ['look/kite_ink.gdshader'] }; mkdirSync(ws.base,{recursive:true});
const src = lib.gather(ws);
for (const e of readdirSync(`${S}/f`,{recursive:true,withFileTypes:true})) if (e.isFile()) { const p=`${e.parentPath}/${e.name}`; src.set(p.slice(S.length+3), readFileSync(p)); }
const made = await lib.testProgram(ws, src);
const run = await lib.runGame(ws, made.exe, ['--', `--check=${test}`, ...rest], { window: true, size: '1280x720', timeout: 280000 });
console.log(run.text.split('\n').filter((l)=>/COUNT|FAIL|rror|passed|^     /.test(l)).slice(0,40).join('\n')); console.log('exit', run.code);
