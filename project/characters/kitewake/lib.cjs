// Cut-cloth and wood-block drawing kit. Only plain paths and clip paths, so Godot can import the SVGs.
const INK='#1c2433', PAPER='#f4e7cc', WHITE='#fdf9ef';
let seed=7; const rnd=()=>(seed=(seed*16807)%2147483647)/2147483647; const j=a=>(rnd()-.5)*2*a;
const reseed=s=>{seed=s};
let pre='x', n=0; const setPrefix=p=>{pre=p;n=0;reseed(p.split('').reduce((a,c)=>a*31+c.charCodeAt(0)|0,7)&0xffff||7)};
const f=v=>+v.toFixed(1);
// points: [x,y] smooth, [x,y,1] corner. Curves become short straight knife cuts.
function cut(pts,closed=true,step){
  const N=pts.length,out=[];
  const xs=pts.map(p=>p[0]),ys=pts.map(p=>p[1]);
  const size=Math.hypot(Math.max(...xs)-Math.min(...xs),Math.max(...ys)-Math.min(...ys));
  step=step||Math.max(5,Math.min(20,size/18));
  const g=i=>closed?pts[(i+N)%N]:pts[Math.max(0,Math.min(N-1,i))];
  for(let i=0;i<(closed?N:N-1);i++){
    const a=g(i-1),b=g(i),c=g(i+1),d=g(i+2),t=1/6;
    const bc=[b[0]+(b[2]?0:(c[0]-a[0])*t), b[1]+(b[2]?0:(c[1]-a[1])*t)];
    const cc=[c[0]-(c[2]?0:(d[0]-b[0])*t), c[1]-(c[2]?0:(d[1]-b[1])*t)];
    const straight=b[2]&&c[2];
    const k=straight?1:Math.max(1,Math.round(Math.hypot(c[0]-b[0],c[1]-b[1])/step));
    for(let s=0;s<k;s++){const u=s/k,v=1-u;
      const x=v*v*v*b[0]+3*v*v*u*bc[0]+3*v*u*u*cc[0]+u*u*u*c[0], y=v*v*v*b[1]+3*v*v*u*bc[1]+3*v*u*u*cc[1]+u*u*u*c[1];
      const q=s?Math.min(.9,step*.05):0; out.push([x+j(q),y+j(q)]);}
  }
  if(!closed)out.push([...pts[N-1]]);
  return out;
}
const D=(p,z=true)=>'M'+p.map(q=>f(q[0])+' '+f(q[1])).join('L')+(z?'Z':'');
const path=(d,fill)=>`<path d="${d}" fill="${fill}"/>`;
// flat piece
const F=(pts,fill,step)=>path(D(cut(pts,true,step)),fill);
// inked piece: key block printed first, colour block laid slightly off register
function B(pts,fill,w=6,dx=-1.6,dy=-1.8){const p=cut(pts);
  return `<path d="${D(p)}" fill="${INK}" stroke="${INK}" stroke-width="${w*2}" stroke-linejoin="round"/>`+
   path(D(p.map(q=>[q[0]+dx,q[1]+dy])),fill)}
// carved line with a taper: 'both','end','start','none'
function L(pts,w=6,col=INK,taper='both'){const c=cut(pts,false,7),N=c.length,l=[],r=[];
  for(let i=0;i<N;i++){const a=c[Math.max(0,i-1)],b=c[Math.min(N-1,i+1)];const h=Math.hypot(b[0]-a[0],b[1]-a[1])||1;
    const nx=-(b[1]-a[1])/h,ny=(b[0]-a[0])/h,u=i/(N-1||1);
    const k=taper=='both'?Math.pow(Math.sin(Math.PI*(.06+.88*u)),.7):taper=='end'?Math.pow(1-u*.93,.8):taper=='start'?Math.pow(.07+u*.93,.8):1;
    const W=w/2*k; l.push([c[i][0]+nx*W,c[i][1]+ny*W]); r.unshift([c[i][0]-nx*W,c[i][1]-ny*W]);}
  return path(D(l.concat(r)),col)}
function clip(pts,inner){const id=`${pre}${n++}`;return `<clipPath id="${id}"><path d="${D(cut(pts))}"/></clipPath><g clip-path="url(#${id})">${inner}</g>`}
// inked piece with things printed on it
const BC=(pts,fill,inner,w)=>{const s=seed;const a=B(pts,fill,w);seed=s;return a+`<g transform="translate(-1.6 -1.8)">${clip(pts,inner)}</g>`};
// parallel gouge marks from point a to b, each stroke along vector v
function hatch(a,b,v,k,w,col,taper='end'){let o='';for(let i=0;i<k;i++){const u=(i+.5)/k,x=a[0]+(b[0]-a[0])*u,y=a[1]+(b[1]-a[1])*u,m=.7+rnd()*.5;
  o+=L([[x,y],[x+v[0]*m*.5+j(2),y+v[1]*m*.5+j(2)],[x+v[0]*m,y+v[1]*m]],w*(.8+rnd()*.4),col,taper)}return o}
function stitch(pts,col=PAPER,w=4,len=13,gap=10){const c=cut(pts,false,3);let o='',d=0,s=null;
  for(let i=1;i<c.length;i++){const h=Math.hypot(c[i][0]-c[i-1][0],c[i][1]-c[i-1][1]);d+=h;
    if(!s&&d>gap){s=c[i];d=0}else if(s&&d>len){o+=L([s,c[i]],w,col,'none');s=null;d=0}}return o}
const T=(inner,x=0,y=0,r=0,s=1,sy=s)=>`<g transform="translate(${x} ${y}) rotate(${r}) scale(${s} ${sy})">${inner}</g>`;
const ell=(cx,cy,rx,ry=rx,k=10,rot=0)=>Array.from({length:k},(_,i)=>{const a=i/k*2*Math.PI+rot;return[cx+Math.cos(a)*rx,cy+Math.sin(a)*ry]});
const O=(cx,cy,r,fill,ry)=>F(ell(cx,cy,r,ry||r),fill,Math.max(2,r/4));
function eye(cx,cy,w,h,o={}){const {look=[0,0],r=h*.42,lid=0,skin='#000',tilt=0,flip=1,line=8,col=INK,bag=0,white=WHITE}=o;
  const top=[[-w/2,2,1],[-w*.2,-h*.5],[w*.18,-h*.5],[w/2,0,1]], bot=[[w*.2,h*.42],[-w*.2,h*.45]];
  let s=F([...top,...bot],white,4);
  s+=clip([...top,...bot],O(look[0],look[1],r,col)+(col!=INK?O(look[0],look[1],r*.55,INK):'')+O(look[0]-r*.35,look[1]-r*.4,r*.24,WHITE)
     +(lid?F([[-w,-h,1],[w,-h,1],[w,-h*.5+h*lid,1],[-w,-h*.5+h*lid,1]],skin):''));
  if(lid){s+=L([[-w/2-3,2],[-w*.2,-h*.5+h*lid],[w*.18,-h*.5+h*lid],[w/2+5,0]],line)+L([[-w*.42,-h*.38],[-w*.1,-h*.62],[w*.25,-h*.6],[w*.46,-h*.3]],line*.5)}
  else s+=L([[-w/2-4,4],[-w*.2,-h*.52],[w*.18,-h*.52],[w/2+7,-1]],line);
  s+=L([[-w*.25,h*.47],[w*.05,h*.5],[w*.36,h*.32]],line*.45);
  if(bag)s+=L([[-w*.35,h*.75],[0,h*.95],[w*.4,h*.68]],line*.5);
  return T(s,cx,cy,tilt,flip,1)}
// tapered finger from knuckle to tip
function finger(x1,y1,x2,y2,w,fill,bend=0,iw=4){const h=Math.hypot(x2-x1,y2-y1)||1,ux=(x2-x1)/h,uy=(y2-y1)/h,nx=-uy,ny=ux,m=[(x1+x2)/2+nx*bend,(y1+y2)/2+ny*bend],a=w/2,b=w*.42;
  return B([[x1+nx*a,y1+ny*a],[m[0]+nx*a,m[1]+ny*a],[x2+nx*b,y2+ny*b],[x2+ux*b*1.1,y2+uy*b*1.1],[x2-nx*b,y2-ny*b],[m[0]-nx*a,m[1]-ny*a],[x1-nx*a,y1-ny*a]],fill,iw)}
// little brass bell every pilot carries
const bell=(x,y,s=1,col='#dfa03a',r=0)=>T(B(ell(0,-34,9,9,8),col,4)+B([[-16,-26],[16,-26],[21,4],[32,20,1],[-32,20,1],[-21,4]],col,5)+L([[-24,9],[0,13],[24,9]],4)+L([[-9,-18],[-13,2]],5,PAPER)+O(0,26,8,INK),x,y,r,s);
// hand-cut lettering
const G={0:[[1,0,2.1,0,3.1,1.2,3.1,4.8,2.1,6,1,6,0,4.8,0,1.2,1,0]],2:[[0,1.2,1,0,2,0,3,1,3,2.2,0,6,3.1,6]],X:[[0,0,3,6],[3,0,0,6]],Z:[[0,0,3,0,0,6,3,6]],A:[[0,6,0,2,1.5,0,3,2,3,6],[0,3.8,3,3.8]],B:[[0,0,2.3,0,3,.8,3,2.1,2.2,2.9,0,2.9],[2.2,2.9,3.1,3.8,3.1,5.2,2.3,6,0,6,0,0]],C:[[3,1.1,2,0,1,0,0,1.2,0,4.8,1,6,2,6,3,4.9]],D:[[0,0,1.9,0,3,1.3,3,4.7,1.9,6,0,6,0,0]],E:[[2.7,0,0,0,0,6,2.7,6],[0,3,2.2,3]],F:[[2.7,0,0,0,0,6],[0,3,2.2,3]],G:[[3,1.1,2,0,1,0,0,1.2,0,4.8,1,6,2,6,3,4.9,3,3.3,1.8,3.3]],H:[[0,0,0,6],[3,0,3,6],[0,3,3,3]],I:[[0,0,0,6]],J:[[2.5,0,2.5,4.8,1.6,6,.8,6,0,4.8]],K:[[0,0,0,6],[2.9,0,0,3.4],[1,2.6,3,6]],L:[[0,0,0,6,2.6,6]],M:[[0,6,0,0,1.9,3.2,3.8,0,3.8,6]],N:[[0,6,0,0,3,6,3,0]],O:[[1,0,2.1,0,3.1,1.2,3.1,4.8,2.1,6,1,6,0,4.8,0,1.2,1,0]],P:[[0,6,0,0,2.2,0,3,.9,3,2.5,2.2,3.4,0,3.4]],R:[[0,6,0,0,2.2,0,3,.9,3,2.3,2.2,3.2,0,3.2],[1.5,3.2,3,6]],S:[[2.9,1,2,0,.9,0,0,.9,0,2,.8,2.8,2.1,3.2,3,4,3,5.1,2.1,6,.9,6,0,5]],T:[[0,0,3.2,0],[1.6,0,1.6,6]],U:[[0,0,0,4.8,1,6,2.1,6,3.1,4.8,3.1,0]],V:[[0,0,1.6,6,3.2,0]],W:[[0,0,1,6,2.2,1.8,3.4,6,4.4,0]],Y:[[0,0,1.6,3,3.2,0],[1.6,3,1.6,6]]};
function words(t,h,col,o={}){const {bold=.24,anchor='middle',gap=.32}=o,u=h/6;let x=0,s='';
  for(const c of t){if(c==' '){x+=2.2;continue}const g=G[c];let w=0;for(const l of g){let d='';for(let i=0;i<l.length;i+=2){w=Math.max(w,l[i]);d+=(i?'L':'M')+f((x+l[i])*u+j(h*.012))+' '+f(l[i+1]*u+j(h*.012))}s+=`<path d="${d}"/>`}x+=w+bold*6*(1+gap)}
  const W=(x-bold*6*(1+gap))*u; return {w:W,s:`<g transform="translate(${anchor=='middle'?f(-W/2):0} 0)" fill="none" stroke="${col}" stroke-width="${f(h*bold)}" stroke-linejoin="bevel" stroke-linecap="square">${s}</g>`}}
// curly or tufted outline round an ellipse
const curls=(cx,cy,rx,ry,k,amp,a0=0,a1=360)=>{const o=[];for(let i=0;i<=k*2;i++){const a=(a0+(a1-a0)*i/(k*2))*Math.PI/180,e=i%2?1+amp:1;o.push(i%2?[cx+Math.cos(a)*rx*e,cy+Math.sin(a)*ry*e]:[cx+Math.cos(a)*rx*e,cy+Math.sin(a)*ry*e,1])}return o};
module.exports={INK,PAPER,WHITE,cut,D,path,F,B,BC,L,clip,hatch,stitch,T,ell,O,eye,finger,bell,words,curls,rnd,j,setPrefix,reseed,f};
