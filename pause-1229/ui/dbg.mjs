const { testProgram, runGame, workspace } = await import('/tmp/claude-0/s/599889995537/scratchpad/ui/runs/dbg/kitewake/tools/lib.mjs');
const { readFileSync, readdirSync } = await import('node:fs');
const T='/tmp/claude-0/s/599889995537/scratchpad/ui/runs/dbg/kitewake/tests/';
const ws=workspace(); const { exe }=await testProgram(ws);
const names=readdirSync(T).filter(f=>/^test_ui_.*gd$/.test(f)).sort().flatMap(f=>[...readFileSync(T+f,'utf8').matchAll(/^func (test_\w+)\(/gm)].map(m=>f+':'+m[1])).filter(n=>!n.includes('test_drawn_'));
const stay='test_ui_sheet.gd:test_a_letter_stays'; const upto=names.indexOf(stay);
for (const from of [upto, upto-1, upto-4, upto-12, upto-20, upto-30, 0]) {
  const list=names.slice(from, upto+1); const r=await runGame(ws,exe,['--',`--check=${list.join(',')}`],{home:'/tmp/claude-0/s/599889995537/scratchpad/ui/runs/dbg/home'+from,size:'640x360',fps:15,timeout:300000});
  console.log('LIST from',names[from],list.length, (r.text.match(/CHECKS.*/)||[''])[0]);
  console.log(r.text.split('\n').filter(l=>/DBG|^FAIL/.test(l)).slice(0,6).join('\n').slice(0,1500));
}
console.log('done');
