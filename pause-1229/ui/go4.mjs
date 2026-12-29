// node go.mjs <size> <args...>
import { execSync } from 'node:child_process';
import { readFileSync, writeFileSync, mkdirSync, copyFileSync, readdirSync } from 'node:fs';
const U='/tmp/claude-0/s/599889995537/scratchpad/ui', K='/home/user/game-studio/kitewake';
mkdirSync(U+'/kitewake/.tools',{recursive:true});
execSync(`cd ${U}/kitewake && find . -mindepth 1 -maxdepth 1 ! -name .tools -exec rm -rf {} + ; git -C /home/user/game-studio archive 56a30ef kitewake | tar x -C ${U}`);
if(process.env.OVER) execSync(`cp -r ${process.env.OVER}/. ${U}/kitewake/`);
copyFileSync(K+'/.tools/godot.json',U+'/kitewake/.tools/godot.json');
copyFileSync(U+'/'+(process.env.SHOW??'show.gd'),U+'/kitewake/tests/show.gd');
const p=U+'/kitewake/project.godot'; writeFileSync(p,readFileSync(p,'utf8').replace('[debug]','Show="*res://tests/show.gd"\n\n[debug]'));
const old=console.error,ol=console.log; globalThis.said=''; console.error=(...a)=>{said+=a.join(' ');old(...a)}; console.log=(...a)=>{said+=a.join(' ');ol(...a)};
const { testProgram, runGame, workspace } = await import(U+'/kitewake/tools/lib.mjs');
const [size,...rest]=process.argv.slice(2);
const out=`${U}/shots/${size}`; mkdirSync(out,{recursive:true});
const { exe, id } = await testProgram(workspace());
const t=Date.now(); if(/Parse error/i.test(globalThis.said)) {console.log('PARSE ERROR'); process.exit(1);}
const r=await runGame(workspace(),exe,['--',`--show=${out}`,...rest],{window:!process.env.NOWIN,size,timeout:+(process.env.LONG??110000)});
console.log(r.errors.slice(0,25).join('\n')); writeFileSync(U+'/last.txt',r.text); console.log(r.text.split('\n').filter(l=>/SNAP|DONE|SEE/.test(l)).join('\n')); console.log(id,r.code,(Date.now()-t)/1000);
