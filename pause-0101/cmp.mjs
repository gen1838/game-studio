import { many, mean, q, NEW } from './design/duel/sim.mjs';
const V={...NEW,speedDmg:.7,speedMax:1.5,dmg:7,rHull:150};
for (const w of ['clumsy','beginner','expert']) for (const [n,p] of [['wait noslip',{answer:'none',between:'wait'}],['wait',{answer:'slip',between:'wait'}],['climb',{answer:'slip',between:'wait',climb:4,dive:35}],['chase',{answer:'slip',between:'hunt'}]]) {
 const x=many(V,w,p,24,false,240);
 console.log(w.padEnd(9),n.padEnd(12),'won',(100*mean(x.map(s=>+s.won))).toFixed(0),'fell',(100*mean(x.map(s=>+s.lost))).toFixed(0),'t',q(x.map(s=>s.t),.5).toFixed(0),'att',mean(x.map(s=>s.attacks)).toFixed(1),'fronts',mean(x.map(s=>s.fronts||0)).toFixed(1),'first',q(x.map(s=>s.starts[0]??999),.5).toFixed(0),'lost',mean(x.flatMap(s=>s.taken1)).toFixed(0),'dealt',mean(x.flatMap(s=>s.dealt1)).toFixed(0),'stalls',mean(x.map(s=>s.pStalls)).toFixed(1),'rstalls',mean(x.map(s=>s.eStalls)).toFixed(1), Object.entries(x.reduce((a,s)=>{for(const k in s.stateTime)a[k]=(a[k]||0)+s.stateTime[k]/24;return a},{})).map(([k,v])=>k+' '+v.toFixed(0)).join(' '));
}
