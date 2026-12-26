# ground, paving, rock edge, grass (executed inside build.py)
GC=np.array([-.55,-.75]); RXg,RYg=6.75,pick(4.95,4.95,4.95)
def rad(a): return 1+.075*np.sin(a*3+1.1)+.045*np.sin(a*5+.3)+.03*np.sin(a*9+2)
def inside(x,y): dx=(x-GC[0])/RXg;dy=(y-GC[1])/RYg; return np.sqrt(dx*dx+dy*dy)/rad(np.arctan2(dy,dx))
def gz_(x,y):
    q=inside(x,y); return .05*fbm(P3(x*.6,y*.6),2,61)-pick(.42,.30,.26)*sst(q,.80,1.03)-.03-.10*np.clip((-y-4)/2,0,1)-.55*np.clip((q-.94)/.07,0,1.5)**1.5
def path(x,y): # 1 on paving
    d1=np.maximum(np.abs(x-.35)-2.75,np.abs(y+4.05)-.62); cx=-1.35+.35*np.sin((y+4)*1.2); d2=np.maximum(np.abs(x-cx)-.85,np.maximum(y+3.6,-6.2-y)); d3=np.maximum(np.abs(x+1.7)-.95,np.abs(y+3.3)-.6)
    return np.maximum(np.minimum(np.minimum(d1,d2),d3),(inside(x,y)-.86)*6)+.12*vn(P3(x*2,y*2),66)
nr_,na=pick(60,80,90),pick(200,240,280); q,a=np.meshgrid(np.linspace(.02,1.02,nr_),np.linspace(0,2*np.pi,na,endpoint=False),indexing='ij'); rr=rad(a)*q
x=GC[0]+RXg*rr*np.cos(a); y=GC[1]+RYg*rr*np.sin(a); z=gz_(x,y); I=np.arange(nr_*na).reshape(nr_,na); I2=np.roll(I,-1,1)
B.add('ground',np.stack([x,y,z],-1),np.stack([I[:-1],I[1:],I2[1:],I2[:-1]],-1).reshape(-1,4),None,np.stack([0*x+.5,q,np.exp(-np.clip(path(x,y),0,9)/.22)],-1).reshape(-1,3),'land')
# flagstones: relaxed cells, shrunk, corners cut
sp=pick(.72,.56,.48); g=np.stack(np.meshgrid(np.arange(-3.6,3.9,sp),np.arange(-6.2,-2.3,sp*.86),indexing='ij'),-1); g[:,::2,0]+=sp/2; g=g.reshape(-1,2)+U(-.24,.24,(g.shape[0]*g.shape[1],2))*sp
for i in range(len(g)):
    c=g[i]
    if path(c[0:1],c[1:2])[0]>0 or inside(*c)>.97: continue
    near=g[np.argsort(((g-c)**2).sum(1))[1:12]]; poly=[c+np.array(o)*sp for o in ((-1,-1),(1,-1),(1,1),(-1,1))]
    jt=pick(.035,.024,.02)
    for o in near:
        n=(o-c);L=np.linalg.norm(n);n=n/L; lim=n@c+L/2-jt; out=[]
        for k in range(len(poly)):
            p,r=poly[k],poly[(k+1)%len(poly)]; a_,b_=p@n-lim,r@n-lim
            if a_<=0: out.append(p)
            if a_*b_<0: out.append(p+(r-p)*(a_/(a_-b_)))
        poly=out
        if len(poly)<3: break
    if len(poly)<3: continue
    P=np.array(poly)
    for _ in range(pick(3,1,2)): 
        Q=np.roll(P,-1,0); w=pick(.25,.13,.18); P=np.stack([P*(1-w)+Q*w,P*w+Q*(1-w)],1).reshape(-1,2)
    n=len(P); cc=P.mean(0); tilt=U(-.035,.035,2)*pick(1,1,.8); base=float(gz_(cc[0:1],cc[1:2])[0])+pick(.085,.055,.045)+U(-.012,.012); b=pick(.05,.018,.02)
    rings=[]; 
    for ins,dz in ((0,-.16),(0,-b),(b*.35,-b*.3),(b*1.1,0),):
        d=norm(P-cc); pp=P-d*ins; rings.append(np.c_[pp,base+dz+(pp-cc)@tilt])
    for f in (.6,.25): pp=cc+(P-cc)*f; rings.append(np.c_[pp,base+(pp-cc)@tilt+pick(.008,.004,.004)+.008*vn(P3(pp[:,0]*6,pp[:,1]*6),67)])
    V=np.concatenate(rings+[np.array([[cc[0],cc[1],base+.006]])]); f4=[];f3=[]
    J=np.arange(len(rings)*n).reshape(-1,n); J2=np.roll(J,-1,1); f4=np.stack([J[:-1],J2[:-1],J2[1:],J[1:]],-1).reshape(-1,4); m=len(rings)-1; f3=np.stack([J[m],J2[m],np.full(n,len(V)-1)],-1)
    ed=np.concatenate([np.full(n,e) for e in (.2,.8,1,.35,0,0)]+[[0]]); B.add('paving',V,[f4,f3],np.c_[V[:,:2],V[:,2]+i*3.],np.stack([np.full(len(V),U(0,1)),ed,0*ed],1),'land')
# rock edge: big fractured blocks, ledge over ledge
def chunk(sz,c,az,k,m,cuts,cd,nz):
    def fn(p):
        p=p.copy(); w=p+np.asarray(c)*1.0; zz=w[:,2]
        led=pick(.05,.07,.09)*np.round(3.0*vn(P3(zz*1.9,.3*w[:,0],.3*w[:,1]),81))/2.0; r=norm(np.c_[p[:,:2],0*zz]); p+=r*led[:,None]
        if LK=='C': p+=r*(.10*fbm(np.c_[w[:,0]*1.6,w[:,1]*1.6,zz*4.5],4,83))[:,None]+.02*fbm(w*7,3,84)[:,None]
        elif LK=='B': p+=.02*vn(w*3,85)[:,None]
        return p
    rbox(B,'rock',sz,c,rotz(az)@rotx(U(-.10,.10))@roty(U(-.10,.10)),pick(.17,.05,.08),k,m,cuts,cd,nz,1.2,grp='land',fn=fn)
for lay,(zt,hh,ins,n,s) in enumerate(((-.10,1.0,.93,pick(17,24,24),1.95),(-.75,1.15,.83,pick(13,19,20),2.1),(-1.6,1.25,.64,pick(10,14,15),2.2),(-2.45,1.25,.42,pick(7,9,9),2.1),(-3.2,1.2,.20,4,1.8))):
    for i in range(n):
        a=2*np.pi*(i+U(-.25,.25))/n+lay*.4; e=ins*U(.93,1.05)*rad(a); x=GC[0]+RXg*e*math.cos(a);y=GC[1]+RYg*e*math.sin(a)
        if y>2.5 and lay>1: continue
        h=hh*U(.7,1.45); w=s*U(.6,1.25); d=s*U(.7,1.0); az=math.atan2(RYg*math.sin(a),RXg*math.cos(a))+math.pi/2+U(-.25,.25)
        chunk((w,d,h),(x,y,zt-h/2-U(0,.30)-(.10 if lay==0 else 0)),az,pick(3,2,3),pick((4,3,3),(5,4,4),(16,10,12)),pick(9,16,12),pick(.22,.26,.20),pick(.09,.03,.05))
for i in range(pick(11,18,24)): # loose stones along the edge
    a=U(-2.9,.1); e=U(.86,.96)*rad(a); x=GC[0]+RXg*e*math.cos(a);y=GC[1]+RYg*e*math.sin(a)
    if path(np.array([x]),np.array([y]))[0]<.15: continue
    s=U(.18,.5); rbox(B,'rock',(s*1.3,s,s*.8),(x,y,float(gz_(np.array([x]),np.array([y]))[0])+s*.18),rrand(1.0),s*pick(.3,.08,.12),KB,(3,3,3),pick(4,12,9),pick(.12,.25,.2),.02,3,grp='land')
# grass
def house_d(x,y): 
    d=np.maximum(np.abs(x-.15)-3.4,np.abs(y)-2.5); d=np.minimum(d,np.maximum(np.abs(x+4.3)-1.2,np.abs(y)-1.85)); return np.minimum(d,np.maximum(np.abs(x-1.6)-2.3,np.abs(y+3.0)-.75))
nG=pick(9000,30000,70000); a=U(0,2*np.pi,nG*2); e=np.sqrt(U(0,1,nG*2))*1.0; x=GC[0]+RXg*e*rad(a)*np.cos(a); y=GC[1]+RYg*e*rad(a)*np.sin(a); 
pt=path(x,y); hd=house_d(x,y); lush=fbm(P3(x*.9,y*.9),3,62); keep=(pt>U(-.12,.10,len(x)))&(hd>-.02)&(y<2.9)&(lush+U(-.5,.7,len(x))+.8*sst(inside(x,y),.80,.90)>-.35); x,y,pt,hd,lush=[t[keep][:nG] for t in (x,y,pt,hd,lush)]; n=len(x); q=inside(x,y)
out=norm(np.stack([(x-GC[0])/RXg,(y-GC[1])/RYg,0*x],-1)); D=np.array([.16,-.03,1.])+U(-.42,.42,(n,3))*[1,1,.2]+out*(sst(q,.86,1.0)*1.2)[:,None]
tall=1+.7*np.exp(-np.clip(hd,0,9)/.22)+.5*np.clip(lush,0,1)+.35*sst(q,.85,1)-.45*np.exp(-np.clip(pt,0,9)/.12)
ang=U(0,6.28,n); ribbons(B,'grass',np.stack([x,y,gz_(x,y)-.02],-1),D,np.stack([np.cos(ang),np.sin(ang),0*ang+.1],-1),pick(.24,.17,.15)*tall*U(.6,1.3,n),pick(.070,.022,.010)*U(.7,1.3,n),pick(.022,.004,0),pick(3,2,2),pick(3,2,2),pick(.35,.3,.35),np.clip(lush*1.4+U(-.25,.25,n),-1,1),pick(.12,.1,.08),grp='land')
# turf roof grass and flowers
nT=pick(1500,8000,17000); x=U(LX0-.42,X0+.0,nT); y=U(LY0-.33,LY1+.25,nT); n=nT; ang=U(0,6.28,n); ek=np.minimum(np.minimum(x-(LX0-.42),y-(LY0-.33)),.3)
D=np.array([.12,-.05,1.])+U(-.4,.4,(n,3))*[1,1,.2]+np.stack([-np.exp(-(x-LX0+.42)/.09)*1.6,-np.exp(-(y-LY0+.33)/.09)*1.6,0*x],-1)
tz=turfz(x,y)-TT*.75*(1-sst(np.minimum(x-(LX0-.42),y-(LY0-.33)),0,pick(.26,.16,.14)))**1.6
ribbons(B,'grass',np.stack([x,y,tz-.02],-1),D,np.stack([np.cos(ang),np.sin(ang),0*ang+.1],-1),pick(.24,.18,.17)*U(.6,1.4,n),pick(.070,.022,.010)*U(.7,1.3,n),pick(.022,.004,0),pick(3,2,2),pick(3,2,2),pick(.4,.35,.4),np.clip(fbm(P3(x,y),2,63)*1.4-.15+U(-.25,.25,n),-1,1),pick(.12,.1,.08))
def daisies(P,n,grp):
    for p in P:
        h=U(.12,.24); s=pick(.05,.03,.024)*U(.8,1.2); c=np.array(p)+[0,0,h]; k=pick(6,7,9); a=np.linspace(0,2*np.pi,k,endpoint=False)+U(0,1); t=np.array([U(-.4,.4),U(-.6,.1),1]); 
        ribbons(B,'petal',np.repeat(c[None],k,0),np.stack([np.cos(a),np.sin(a),.25+0*a],-1),np.repeat(t[None],k,0),s,s*.75,0,2,2,0,np.full(k,U(-1,1)),.5,grp=grp); ribbons(B,'leaf',np.array(p)[None],np.array([[0,0,1.]]),np.array([[1.,0,0]]),h,pick(.014,.007,.005),0,2,2,grp=grp)
        rbox(B,'yolk',(s*.6,s*.6,s*.35),c+[0,0,.004],None,s*.17,2,grp=grp)
fx=U(LX0-.3,X0-.1,40);fy=U(LY0-.3,LY1,40); daisies(np.stack([fx,fy,turfz(fx,fy)-.03],-1),40,'house')
a=U(-3.3,.3,150); e=U(.55,.93,150); fx=GC[0]+RXg*e*rad(a)*np.cos(a); fy=GC[1]+RYg*e*rad(a)*np.sin(a); ok=(path(fx,fy)>.1)&(house_d(fx,fy)>.1)&(vn(P3(fx*.8,fy*.8),64)>-.05); fx,fy=fx[ok],fy[ok]; daisies(np.stack([fx,fy,gz_(fx,fy)-.03],-1),0,'land')
for (x,y,n,h,r) in ((-2.62,-3.35,60,.5,.6),(-5.75,-2.2,70,.5,.7),(3.95,-4.05,70,.55,.7),(4.9,-3.3,50,.45,.6),(-3.2,-4.7,55,.42,.7),(3.7,.9,50,.5,.5),(-6.1,-1.0,60,.5,.7),(1.95,-5.0,45,.4,.6)): lavender((x,y,float(gz_(np.array([x]),np.array([y]))[0])-.02),n,h,r,'land')
