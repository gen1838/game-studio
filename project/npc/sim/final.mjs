import { many, mean, q, NEW, BASE } from './sim.mjs';
const f=(x,n=0)=>(Number.isFinite(x)?x.toFixed(n):'-').padStart(4), pc=a=>f(100*mean(a));
const N1=300,N2=60;
console.log('== A. one attack from behind,',N1,'runs: player loses / rival loses / clean % / stalls in opening %');
for (const [n,o] of [['designer',{}],['proposed',NEW]]) for (const who of ['clumsy','beginner','expert']) console.log(n.padEnd(9),who.padEnd(9),['none','turn','brake','slip','slipbrake'].map(a=>{const x=many(o,who,{answer:a,between:'wait'},N1,true,16);return a+f(mean(x.map(s=>s.taken)))+'/'+f(mean(x.map(s=>s.dealt)))+'/'+pc(x.map(s=>s.clean))+'/'+pc(x.map(s=>+!!s.stallsInOpen));}).join(' | '));
console.log('== B. whole fights, at most 180 s,',N2,'runs');
let mh=99;
for (const who of ['clumsy','beginner','expert']) for (const between of ['wait','hunt']) for (const answer of ['none','turn','slip']) { const x=many(NEW,who,{answer,between},N2,false,180), g=x.flatMap(s=>s.starts.slice(1).map((t,i)=>t-s.starts[i])); mh=Math.min(mh,...x.map(s=>s.minHit??99));
 console.log(who.padEnd(9),between,answer.padEnd(5),'win',pc(x.map(s=>+s.won)),'lose',pc(x.map(s=>+s.lost)),'median s',f(q(x.map(s=>s.t),.5)),'attacks',f(mean(x.map(s=>s.attacks)),1),'front',f(mean(x.map(s=>s.fronts||0)),1),'gap',f(q(g,.5)),f(q(g,1)),'first warn',f(q(x.map(s=>s.starts[0]??180),1)),'longest quiet',f(Math.max(...x.map(s=>s.quiet))),'lost/att',f(mean(x.flatMap(s=>s.taken1))),'dealt/att',f(mean(x.flatMap(s=>s.dealt1))),'stalls',f(mean(x.map(s=>s.pStall)),1)); }
console.log('earliest hit after a pennant',f(mh,2));
console.log('== C. leave one change out (win % / median s), wait+slip and hunt+slip, beginner | expert; and one attack slip:none damage');
for (const [n,o] of [['all changes',{}],['aim follows a slip',{freeze:0}],['side 60',{side:60}],['climb 30',{climb:30}],['no extra pull',{help:0}],['extra pull 2',{help:2}],['no front attack',{joust:0}],['no jink',{jink:0}],['bank 0.35',{bank:.35}],['slower winding (v-30)/8',{wind0:30,windPer:8}]]) { const c={...NEW,...o}; const L=[];
 for (const who of ['beginner','expert']) { for (const b of ['wait','hunt']) { const x=many(c,who,{answer:'slip',between:b},24,false,180); L.push(b+pc(x.map(s=>+s.won))+'%/'+f(q(x.map(s=>s.t),.5))+'s'); } const d=a=>mean(many(c,who,{answer:a,between:'wait'},150,true,16).map(s=>s.dealt)); L.push('one'+f(d('slip'))+':'+f(d('none'))); }
 console.log(n.padEnd(24),L.join('  ')); }
