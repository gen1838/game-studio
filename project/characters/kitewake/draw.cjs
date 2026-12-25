// node draw.cjs [outDir]   writes one SVG per person, and cast.svg
const fs=require('fs'),path=require('path');const K=require('./lib.cjs');const {F,B,L,T,hatch,j,rnd,INK,PAPER,WHITE,O,setPrefix,curls,BC,clip,words}=K;
const P={...require('./people-a.cjs'),...require('./people-b.cjs')};
const out=process.argv[2]||__dirname;
const BG={tam:['#9fd0d2','#c3e2dd'],maud:['#c9b48f','#ddcba8'],barnaby:['#7db4c4','#a2cbd3'],vesna:['#e9c79a','#f3dcb8'],fergus:['#cfd6cf','#e2e6dc'],ilka:['#e3a55a','#efc07c'],pasco:['#e8b7a0','#f1cdb8'],jory:['#8fc0b0','#b0d5c5']};
const wind=(c,w,h,k,y0=30,y1=h)=>{let o='';for(let i=0;i<k;i++){const y=y0+(y1-y0)*(i+.5)/k+j(12);let x=-60+rnd()*160;while(x<w){const l=140+rnd()*300;o+=L([[x,y],[x+l*.35,y-9+j(8)],[x+l*.7,y+7+j(8)],[x+l,y+j(6)]],7+rnd()*6,c);x+=l+30+rnd()*120}}return o};
const cloud=(x,y,s,c=WHITE,sh='#c5d3d3')=>T(F([[-190,40],[-150,-6],[-96,-14],[-70,-62],[-10,-78],[44,-52],[70,-16],[120,-24],[170,4],[200,40]],c)+hatch([-150,34],[170,34],[34,-12],8,8,sh),x,y,0,s);
function person(id,mood){setPrefix(id);const r=P[id](mood);return typeof r=='string'?r:(r.under||'')+r.body+(r.front||'')}
const extra={
 barnaby:()=>T(BC([[-190,-60],[-214,0],[-170,40],[-120,34],[-96,84],[-30,92],[10,60],[40,120],[110,110],[160,-80]],WHITE,hatch([-180,20],[80,90],[30,-46],8,9,'#bccdd2'),5),760,60),
 vesna:()=>'',
 fergus:()=>cloud(110,300,1.1,WHITE,'#b9c4c0')+cloud(700,520,1.2,WHITE,'#b9c4c0')+cloud(520,60,.7,WHITE,'#b9c4c0'),
 tam:()=>cloud(120,150,.8,WHITE,'#a9cbcb'), jory:()=>'', maud:()=>'',
 ilka:()=>[150,205,262,320].map((r,i)=>{const o=[];for(let a=-70;a<=110;a+=18)o.push([626+Math.cos(a*Math.PI/180)*r*.95,540+Math.sin(a*Math.PI/180)*r]);return L(o,11-i*1.5,PAPER)}).join(''),
 pasco:()=>L([[690,470],[740,430],[770,360],[730,310],[700,350],[740,390],[800,370]],6,INK,'end')
};
const MOOD={tam:'afraid',maud:'thaw',barnaby:'lost',vesna:'caught',fergus:'sorry',ilka:'awake',pasco:'honest',jory:'hurt'};
function portrait(id,mood){const fig=person(id,mood);const[a,b]=BG[id];setPrefix(id+'b');
 const bg=`<rect width="800" height="1000" fill="${a}"/>`+wind(b,800,1000,15)+(extra[id]?extra[id]():'');
 return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 1000" width="800" height="1000"><g id="air">${bg}</g><g id="${id}">${fig}</g></svg>`}
module.exports={MOOD,person,portrait,extra,BG,P,wind,cloud};
if(require.main===module){fs.mkdirSync(out,{recursive:true});
 for(const id of Object.keys(BG))fs.writeFileSync(path.join(out,id+'.svg'),portrait(id)),fs.writeFileSync(path.join(out,`${id}-${MOOD[id]}.svg`),portrait(id,1));
 if(fs.existsSync(path.join(__dirname,'cast.cjs')))fs.writeFileSync(path.join(out,'cast.svg'),require('./cast.cjs')());}
