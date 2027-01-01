import {readFileSync} from 'node:fs';
import {createSim} from '/home/user/game-studio/game/src/world/sim.js';
import {launchClean,state,untilPhase,untilTick} from '/home/user/game-studio/tests/lib.mjs';
const rules=JSON.parse(readFileSync('/home/user/game-studio/game/rules/DASH_RULES.json'));
for(const late of [0,1,3,6,10]){const log=[];const s=createSim(rules,e=>log.push(e));s.start();
 while(s.player.grounded)s.step({move:1,dashPressed:false});while(s.player.airTicks<late)s.step({move:1,dashPressed:false});
 s.step({move:1,dashPressed:true});for(let i=0;i<200&&s.phase==='playing';i++){s.step({move:0,dashPressed:false})}
 console.log('late',late,'->',log.at(-1).type==='fell'?'FELL':s.phase, log.filter(e=>e.type==='dash_ended').map(e=>e.reason).join());}
const g=await launchClean(`/home/user/game-studio/builds/${process.argv[2]}/index.html`);
await g.ctx.addInitScript(()=>{globalThis.pad={connected:true,axes:[0,0],buttons:Array.from({length:17},()=>({pressed:false}))};navigator.getGamepads=()=>[globalThis.pad]});
const p=await g.open();const btn=(i,v)=>p.evaluate(([i,v])=>{pad.buttons[i].pressed=v},[i,v]);
await btn(0,true);await untilPhase(p,'playing');await untilTick(p,20);
await p.evaluate(()=>window.dispatchEvent(new Event('blur')));await p.waitForTimeout(200);
console.log('pad A held through focus loss, phase should be paused:',(await state(p)).phase);await g.close();
