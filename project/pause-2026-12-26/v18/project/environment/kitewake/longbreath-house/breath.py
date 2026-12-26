# The bakery of Long Breath after project/kitewake/new-designs/house-longbreath-gemini.jpg.
# Z up, 0 = ground before the door. The upper floor is the box x -W..0, y 0..L, gable on y=0; the stone floor stands .1 m back under it. Sheds on both long sides.
from pinewood import *
W,L,FL=5.711,7.76,3.04; XR=-2.79; Y0,Y1=-.40,L+1.05; ORIGIN=(-W/2,L/2,0.); O=.10
PROFILE=[(0,8.66),(.35,8.10),(.95,7.22),(1.6,6.35),(2.25,5.54),(3.26,4.45)]
FG=(V(0,0,0),V(1,0,0),V(0,-1,0)); FD=(V(0,0,0),V(0,1,0),V(1,0,0)); FB=(V(0,L,0),V(1,0,0),V(0,1,0)); FL_=(V(-W,0,0),V(0,1,0),V(-1,0,0))
DOOR=(-3.71,.62,1.62); SHOP=(-2.42,-.84,.80,2.12)
def body(h,far=False):
    D=[(-W,2.95),(0,2.95)]+[(x,R.z(abs(x-XR))-.14) for x in (0,XR+2.25,XR+1.6,XR+.95,XR+.35,XR,XR-.35,XR-.95,XR-1.6,XR-2.25,-W)]
    if far: D=[D[i] for i in (0,1,2,5,7,9,12)]
    o=h.prism(D,'y',0,L,'wall:#ffffff@k'); h._volume(o); nm(o,'wall')
    if far: return
    fields(o,1.75,-W+.10)
    zb=lambda *q,**k:h.B(*q,**k); y=(-.05,.06)
    for a,b in ((-W-.02,-5.25),(-4.48,-4.29),(-3.59,-3.40),(-2.09,-1.88),(-1.19,-.99),(-.27,.05)): zb(a,b,*y,3.0,4.60 if a<-5 else 4.66 if b>0 else 4.80,'post')
    zb(-5.38,-.20,-.09,.06,4.77,5.01,'tie'); zb(-5.66,-5.39,-.33,.06,4.47,4.71,'tie'); zb(-3.68,-1.98,-.075,.06,6.75,6.96,'collar'); zb(-2.86,-2.62,*y,6.94,R.z(.0)-.58,'post')
    for a,b in ((-3.27,-3.08),(-2.39,-2.18)): zb(a,b,*y,4.99,6.77,'post')
    for p,q in (((-5.30,4.72),(-4.50,3.05)),((-.24,4.72),(-1.02,3.05)),((-4.30,6.06),(-3.30,5.0)),((-1.30,5.98),(-2.30,5.0)),((-3.30,7.34),(-2.86,6.94)),((-2.18,7.34),(-2.60,6.94))): h.T((p[0],.0,p[1]),(q[0],.0,q[1]),.08,.17,'brace')
    for a,b,l,r in ((-4.16,-3.60,-4.31,-3.57),(-1.69,-1.20,-1.90,-1.17)): framed(h,FG,a,b,3.58,4.38,(l,r,4.41,4.55),(l,r,3.43,3.56),l,r)
    framed(h,FG,-2.86,-2.40,5.62,6.40,(-3.09,-2.37,6.43,6.58),(-3.09,-2.37,5.47,5.61),-3.09,-2.38,cross=False)
    for a,b in ((-.05,.27),(1.29,1.51),(2.35,2.58),(4.68,4.95),(5.91,6.19),(7.36,L+.05)): # the long sides
        zb(-.06,.05,a if a>0 else .062,b if b<L else L-.062,3.0,4.60,'post'); zb(-W-.05,-W+.06,a if a>0 else .062,b if b<L else L-.062,3.0,4.60,'post')
    for x in (0,-W):
        for p,q in (((.28,4.46),(1.30,3.05)),((7.34,4.46),(6.18,3.05))): h.T((x,p[0],p[1]),(x,q[0],q[1]),.08,.17,'brace',up=(0,0,1))
    for pl in (FD,FL_):
        for a,b,l,r in ((1.53,2.08,1.49,2.37),(4.97,5.58,4.93,5.93)): framed(h,pl,a,b,3.56,4.30,(l,r,4.33,4.46),(l,r,3.41,3.54),l+.0,r)
    for a,b in ((-W-.02,-W+.3),(-3.1,-2.85),(-.3,.05)): zb(a,b,L-.06,L+.05,3.0,4.60 if a<-5 or b>0 else 4.8,'post')
    zb(-5.38,-.20,L-.06,L+.09,4.77,5.01,'tie'); framed(h,FB,-3.1,-2.5,5.6,6.3,(-3.3,-2.3,6.33,6.48),(-3.3,-2.3,5.44,5.58),-3.27,-2.33,cross=False)
    for y0,y1 in ((-.10,.22),(L-.22,L+.10)): zb(-W-.10,.10,y0,y1,2.78,3.04,'belt')
    for x0,x1 in ((-.22,.10),(-W-.10,-W+.22)): zb(x0,x1,.221,L-.221,2.78,3.04,'belt')
def ground(h,far=False):
    x0,x1,y0,y1=-W+O,-O,O,L-O
    if far: nm(h.box((x0-.04,y0-.04,-2.),(x1+.04,y1+.04,2.8),'worn:#ffffff@f'),'columns'); return
    X=[-5.10,-4.42,-3.98,-3.50,-3.02,-2.64,-2.24,-1.79,-1.34,-.89,-.50]; Y=[.55,1.08,1.60,2.12,2.55,2.98,3.44,3.90,4.36,4.80,5.24,5.68,6.12,6.56,7.02]
    o=columns(h,x0,x1,y0,y1,-2.,2.80,cuts={0:[0]+[x-x0 for x in X]+[x1-x0],1:[0]+[y-y0 for y in Y]+[y1-y0]}); pl=G_(y0); c,r,zs=DOOR
    a,b,z0,z1=SHOP; hole=plate(h,pl,[(c-r,-.02),(c+r,-.02)]+[(c+r*math.cos(t),zs+r*math.sin(t)) for t in np.linspace(0,math.pi,11)],-.08,.4,'paint:#5c5f64','cut'); win=plate(h,pl,[(a,z0),(b,z0),(b,z1),(a,z1)],-.50,.4,'lamp:#e2a35a','cut'); win['c'][0]='lamp:#fbc97f'
    h.carve(o,[hole,win]); nm(o,'columns'); o['q']=lambda p:p[1]>.4 and p[1]<.62 or p[2]>2.7
    leaf(h,(V(0,y0+.07,0),V(1,0,0),V(0,-1,0)),c,r,zs); nm(h.hull([(x,y,z) for x,y in ((-4.22,.06),(-4.10,-.66),(-2.80,-.74),(-2.74,.06)) for z in (-.3,.08)],'paint:#6d747b'),'step')
    bar(h,pl,-2.58,-.68,-.03,.17,2.12,2.31,OAK,'lintel'); bar(h,pl,-2.54,-.76,-.12,.24,.62,.80,OAK,'lintel')
    p2=(V(0,y0+.20,0),V(1,0,0),V(0,-1,0)); bw=-.025 # window bars, .2 m deep in the wall
    for u in (a+.03,-1.88,-1.36,b-.03): bar(h,p2,u-.019,u+.019,bw,.03,z0-.02,z1+.02,OAK,'bars')
    for z in (z0+.02,1.25,1.69,z1-.02): bar(h,p2,a-.02,b+.02,bw,.024,z-.018,z+.018,OAK,'bars')
    for z in (1.25,1.69): nm(h.box((a-.02,y0+.24,z-.02),(b+.02,y0+.52,z+.02),'lamp:#d09450'),'glow')
    for z in (z0,1.27,1.71): # loaves
        for x,s in ((-2.05,.23),(-1.58,.21),(-1.13,.22)):
            x+=h.u(-.04,.04); T=np.linspace(0,2*math.pi,8)[:-1]; o=h.hull([(x+s*k*math.cos(t),y0+.37+.10*k*math.sin(t),z+q) for k,q in ((.94,.024),(1.,.09),(.80,.17),(.38,.215)) for t in T],'lamp:#e8a466'); o['c']=['lamp:#f8c486' if o['v'][f][:,2].mean()>z+.13 else c_ for f,c_ in zip(o['f'],o['c'])]; o['q']=lambda p:True; nm(o,'bread')
    for x in (-5.36,-4.54,-3.70,-2.84,-1.97,-1.10): nm(h.hull([(x+u,y,z) for u in (-.15,.15) for y,z in ((-.07,2.79),(-.05,2.60),(.15,2.55),(.15,2.79))],OAK),'bracket')['ax']=V(0,1,0)
    for x,y in ((-.24,.14),(-.24,L-.14)): nm(h.hull([(x+u*k,y+w*k,z) for u in (-1,1) for w in (-1,1) for k,z in ((.23,2.79),(.18,2.57))],OAK),'bracket')['ax']=V(0,1,0)
def cover(h):
    R.deck(); R.rows(13); 
    for a,b in ((Y0-.08,6.14),(7.11,Y1+.04)): o=R.pole(a,b,3 if a<0 else 1,((-.19,-.24),(-.13,.12),(-.05,.17),(.05,.17),(.13,.12),(.19,-.24)))
    for g in (1,-1):
        for a,b in ((Y0-.02,Y0+.06),(Y1-.06,Y1+.02)): R.edge(g,a,b)
        o=nm(h.box((min(XR+g*(R.e-.02),XR+g*(R.e+.035)),Y0+.07,R.z(R.e)-.13),(max(XR+g*(R.e-.02),XR+g*(R.e+.035)),Y1-.07,R.z(R.e)+.01),OAKG),'verge'); o['ax']=V(0,1,0)
        for y in (.35,1.65,2.95,4.32,5.75,7.05,8.2): p,q=R.on(g,2.55,y,-.16),R.on(g,3.18,y,-.16); h.T(p,q,.16,.13,'rafter',c=OAKG)
        for d in (.52,.99,1.44,1.87,2.32): # purlins under both overhangs
            for a,b in ((Y0+.07,.08),(L-.08,Y1-.08)): p=R.on(g,d,a,-.19); q=R.on(g,d,b,-.19); h.T(p,q,.17,.17,'purlin',sides=5)
    for a,b in ((Y0+.07,.08),(L-.08,Y1-.08)): h.T((XR,a,R.z(0)-.38),(XR,b,R.z(0)-.38),.22,.18,'purlin')
def chimney(h,far=False):
    x0,x1,y0,y1=-2.94,-2.20,6.18,7.07; o=h.box((x0,y0,7.05),(x1,y1,9.40),'wall:#ffffff@c'); o['z0']=8.40; nm(o,'chimney')
    if not far: level(o,(7.41,8.40))
    o=h.box((x0-.08,y0-.08,9.38),(x1+.08,y1+.08,9.64),'wall:#f4f4f6@c'); o['z0']=9.40; nm(o,'chimney')
    if not far: nm(h.box((x0+.18,y0+.18,9.5),(x1-.18,y1-.18,9.66),'paint:#3a3836'),'chimney'); snow(h,lambda d,y,q:V(d,y,9.642+q),[(x0+.07,(y0+y1)/2,.07,.4),((x0+x1)/2,y0+.03,.28,.07)],.03)
SHEDS=dict(right=(1,.02,2.86,1.36,2.24,.12,6.62,(.20,3.09,6.02),.88,1.06),left=(-1,-W-.02,2.90,-7.62,2.09,.06,4.6,(.17,2.3,4.4),-7.06,-7.24)) # side, wall x and z, eave x and z, y from-to, posts, their inner and outer x
def shed(h,k,far=False):
    g,xa,za,xb,zb,y0,y1,P,p0,p1=SHEDS[k]; l=abs(xb-xa); s=(za-zb)/l; n=math.hypot(1,s); on=lambda d,y,q:V(xa+g*(d+q*s/n),y,za-s*d+q/n); z=lambda x:za-s*abs(x-xa)
    o=h.hull([on(d,y,q) for d in (0.,l-.03) for y in (y0+.05,y1-.05) for q in (-.07,.0 if not far else .08)],DARKW if not far else 'roof:#dcd8d2'); nm(o,'shed'); a,b=sorted((p0,p1)); zt=z(p0)-.07/n-.16
    if far: o['c']=['roof:#dcd8d2' if o['v'][f][:,2].max()-o['v'][f][:,2].min()>.3 and np.ptp(o['v'][f][:,1])>1 else DARKW for f in o['f']]
    else:
        for r in range(3): row(h,on,max(.02,l*r/3-.05),l*(r+1)/3+(.02 if r==2 else 0),y0,y1,3,.41,('ffffff','f4efea','fff6ec'),r)
        for y in (y0-.0,y1-.08): o=h.hull([on(d,yy,q) for d in (.03,l-.0) for yy in (y,y+.08) for q in (-.17,.03)],OAK); o['ax']=V(g/n,0,-s/n); nm(o,'shed')
        h.B(a+.03,b-.03,y0+.10,y1-.10,zt-.02,z(p1)-.075/n,'shed beam')
    for y in P: h.B(a,b,y-.09,y+.09,-2.,zt if not far else z(p1)-.05,'post')
    if far: return
    x=(a+b)/2
    for i,y in enumerate(P):
        for q in (-1,1):
            if (i==0 and q<0) or (i==len(P)-1 and q>0): continue
            h.T((x,y+q*.08,zt-.50),(x,y+q*.58,zt+.02),.09,.11,'brace',up=(1,0,0))
    return on
def house():
    global R
    h=Pine(7); R=Kick(h,XR,PROFILE,Y0,Y1); body(h); ground(h); cover(h); chimney(h); on=shed(h,'right'); shed(h,'left')
    snow(h,lambda d,y,q:on(d,y,q+.075),[(.62,1.45,.22,.34),(.30,4.9,.07,.12),(.62,5.35,.10,.38)]); snow(h,lambda d,y,q:R.on(1,d,y,q+.10),[(3.0,3.05,.05,.12),(3.0,4.0,.05,.20)])
    for x,w in ((-3.9,.24),(-1.45,.24)): snow(h,lambda d,y,q:V(y,d,3.56+q),[(-.085,x,.03,w)],.03)
    for x,w in ((-5.0,.25),(-4.0,.24),(-2.75,.5),(-1.5,.22),(-.62,.3)): snow(h,lambda d,y,q:V(y,d,3.038+q),[(-.075,x,.02,w)],.03)
    for y,w in ((1.80,.26),(5.28,.28)): snow(h,lambda d,y,q:V(d,y,3.54+q),[(.085,y,.03,w)],.03)
    for y,w in ((.8,.4),(3.6,.7),(6.75,.4)): snow(h,lambda d,y,q:V(d,y,3.038+q),[(.075,y,.02,w)],.03)
    light(h)
    for n,p,yaw,*_ in MARKS: h.mark(n,p,math.radians(yaw))
    return h
def house_far():
    global R
    h=Pine(7); h.flat=True; R=Kick(h,XR,PROFILE,Y0,Y1); body(h,True); ground(h,True); chimney(h,True); shed(h,'right',True); shed(h,'left',True); e=R.e+.03
    S=[(e,R.z(e)+.10),(1.6,R.z(1.6)+.10),(0,R.z(0)+.22),(-1.6,R.z(1.6)+.10),(-e,R.z(e)+.10),(-e,R.z(e)-.10),(-1.6,R.z(1.6)-.12),(0,R.z(0)-.12),(1.6,R.z(1.6)-.12),(e,R.z(e)-.10)]; v=[(XR+x,y,z) for y in (Y0,Y1) for x,z in S]; o=h.solid(v,[tuple(range(10)),tuple(range(10,20))[::-1]]+[(j,(j+1)%10,10+(j+1)%10,10+j) for j in range(10)],[OAK]*2+['roof:#dcd8d2']*4+[OAK]+[DARKW]*4+[OAK]); h._volume(o)
    h.B(-W-.10,.10,-.10,L+.10,2.78,3.04,'belt'); h.B(-5.38,-.2,-.09,.06,4.77,5.01,'tie')
    for x0,x1 in ((-W-.03,-5.25),(-.27,.05)): h.B(x0,x1,-.05,.1,3.,4.62,'post')
    for pl,a,b,z0,z1 in ((FG,-4.16,-3.6,3.58,4.38),(FG,-1.69,-1.2,3.58,4.38),(FG,-2.86,-2.4,5.62,6.4),(FD,1.53,2.08,3.56,4.3),(FD,4.97,5.58,3.56,4.3)): bar(h,pl,a,b,-.05,.05,z0,z1,PANE,'pane')
    bar(h,G_(O),*SHOP[:2],-.05,.10,*SHOP[2:],'lamp:#c08d58','pane'); c,r,zs=DOOR; plate(h,G_(O),[(c-r,0),(c+r,0),(c+r,zs),(c,zs+r),(c-r,zs)],-.05,.10,'paint:#8a6f58','door'); light(h); return h
# loose things for props: name, place (house numbers), turn in degrees, size, what
MARKS=[('logs_1',(.55,1.62,0),0,(1.0,2.5,1.25),'firewood under the right shed between the first two posts, cut ends towards +X, highest in the middle'),('logs_2',(.55,4.55,0),0,(1.0,2.6,1.55),'firewood between the second and third post, higher towards the back'),
 ('basket',(.93,-.45,0),0,(.75,.75,.70),'basket with two grips'),('barrel',(1.25,6.75,0),0,(.75,.75,1.05),'barrel with snow on its lid, beside the last post'),('sledge',(3.5,1.6,0),-65,(1.9,.95,.95),'sledge with a box, snow in it'),
 ('stump',(-6.7,.6,0),0,(.65,.65,.45),'chopping block under the left shed'),('crate',(-6.35,1.5,0),0,(.9,1.1,.95),'crate with round lids on it, against the wall'),('smoke',((-2.94-2.2)/2,6.62,9.66),0,(.4,.5,0),'mouth of the chimney')]
BUILD=dict(longbreath_house=(house,house_far,ORIGIN))
try: import breath_row; BUILD.update(breath_row.BUILD)
except ModuleNotFoundError: pass
