import { many, mean, q, NEW, PEOPLE } from './design/duel/sim.mjs';
const V={...NEW,speedDmg:.7,speedMax:1.5,dmg:7,rHull:150};
for (const drop of [0]) for (const w of ['beginner','expert']) { const x=many(V,w,{answer:'slip',between:'hunt'},16,false,240); console.log(w,'won',mean(x.map(s=>+s.won)),'median',q(x.map(s=>s.t),.5),'stalls a minute',(mean(x.map(s=>s.pStalls/s.t*60))).toFixed(1)); }
