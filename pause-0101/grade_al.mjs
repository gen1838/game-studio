import fs from 'fs';const K='/home/user/game-studio/knowledge/';const J=p=>JSON.parse(fs.readFileSync(K+p));
const A='animation/study/audition/',c=J(A+'fixtures/clips.json'),r=J(A+'fixtures/riding.json'),l=J(A+'locomotion.json'),e=J(A+'effects.json');
for(const g in l.play_rate)for(const m in r.mounts){const k=c.clips[g];const need=r.gait_speed_m_per_s[g]/(k.stride_m*r.mounts[m].model_scale/(k.frames/30));console.log(g,m,need.toFixed(4),l.play_rate[g][m])}
for(const m of['cob','fell_pony']){let best=0;const R=l.play_rate.gallop[m];const t=[];for(let i=0;i<40;i++)for(const f of c.clips.gallop.hoof_events)t.push((i*14+f)/30/R);
for(const s of t)best=Math.max(best,t.filter(x=>x>=s&&x<s+e.hoof_dust.life_s).length);console.log(m,'peak puffs',best,'particles',best*8*e.hoof_dust.particles+20)}
console.log('pool',e.pool,'jump',l.jump,'1.5x',9/45,33/45);
const L='localization/study/audition/',p=J(L+'plural_rules.json'),q=J(L+'fixtures/plural_rules.json'),s=J(L+'fixtures/strings.json'),f=J(L+'fixtures/fonts.json').heading_font.packed;
const form=(R,la,n)=>R.rules[la].find(([,x])=>x==='always'||eval(x.replace(/\band\b/g,'&&').replace(/\bor\b/g,'||').replace(/\bnot\b/g,'!')))[0];
for(const n of[1,2,3,4,22,24,102,0,5,6,12,13,14,21,48,112])process.stdout.write(n+':'+form(p,'pl',n)+' ');console.log();
let bad=0;const pr=new Intl.PluralRules('pl');for(let n=0;n<2000;n++){if(form(p,'pl',n)!==pr.select(n))bad++;for(const la of['en','de','tr','ja'])if(form(p,la,n)!==form(q,la,n))bad++}console.log('bad',bad);
for(const la in f){const miss=new Set();for(const k in s)if(k.startsWith('heading.')){const u=s[k][la].toLocaleUpperCase(la);if(la=='tr')console.log(u);for(const ch of u)if(ch!=' '&&!f[la].includes(ch))miss.add(ch)}console.log(la,'missing',[...miss])}
for(const v of J(L+'fixtures/saves.json'))console.log(v.lang,Number(v.coins.replace(/\D/g,'')),parseFloat(v.coins.replaceAll(',','')));
