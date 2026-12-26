# The harbour house on Doorstep, from new-designs/house-final-gemini.png. Sizes were read off the picture with its own camera
# (picture_camera.py). While building, the near corner is 0,0,0, the door gable lies at y = 0 and the long sunny side at x = 0.
import math, numpy as np
from parts import *
W,L=5.66,11.6; XR=-W/2; E,HH=6.9,9.7; SX=1.06
def smooth(x,a,b): t=min(1,max(0,(x-a)/(b-a))); return t*t*(3-2*t)
def top(a): return 10.32-SX*(math.sqrt(a*a+.0625)-.25)
def slope(a): return SX*a/math.sqrt(a*a+.0625)
PL=dict(g=(V(0,0,0),V(1,0,0),V(0,-1,0)),s=(V(0,0,0),V(0,1,0),V(1,0,0)),l=(V(-W,0,0),V(0,1,0),V(-1,0,0)),b=(V(0,L,0),V(1,0,0),V(0,1,0)),r=(V(0,.12,0),V(1,0,0),V(0,-1,0)),m=(V(1.2,0,0),V(0,1,0),V(1,0,0)),o=(V(-7.98,0,0),V(0,1,0),V(-1,0,0)),e=(V(0,5.9,0),V(1,0,0),V(0,1,0)))
def at(pl,u,n,z): O,U_,N=PL[pl]; return O+U_*u+N*n+V(0,0,z)
def lbox(h,pl,u0,u1,n0,n1,z0,z1,c,quiet=None): return h.box(at(pl,u0,n0,z0),at(pl,u1,n1,z1),c,quiet)
def cutter(h,pl,u0,u1,z0,z1,depth,back,arch=0):
    n=10 if arch else 0; uc,hw=(u0+u1)/2,(u1-u0)/2; P=[(u0,z0),(u1,z0)]+[(uc+hw*math.cos(t),z1-arch+arch*math.sin(t)) for t in np.linspace(0,math.pi,n+1)] if arch else [(u0,z0),(u1,z0),(u1,z1),(u0,z1)]
    O,U_,N=PL[pl]; m=len(P); v=[at(pl,a,-depth,b) for a,b in P]+[at(pl,a,.3,b) for a,b in P]; f=[list(range(m)),list(range(m,2*m))]+[(i,(i+1)%m,m+(i+1)%m,m+i) for i in range(m)]; o=h.solid(v,f,[back,WALL]+[WALL]*m); h._volume(o)
    # each side face must point outwards too
    c0=np.mean(v,0)
    for i,q in enumerate(o['f']):
        p=o['v'][q]; k=np.cross(p[1]-p[0],p[2]-p[0]); o['f'][i]=q if k@(p.mean(0)-c0)>0 else q[::-1]
    return o
def shutter(h,pl,u0,u1,z0,z1,side):
    n=1 if pl=='l' else 3; w=(u1-u0)/n
    for i in range(n): lbox(h,pl,u0+w*i+.004,u0+w*(i+1)-.004,.02,.085+.012*(i==1),z0+.02*(i==1),z1-.015*(i%2),TRIM)
    for z in (z0+.17,z1-.27): lbox(h,pl,u0+.04,u1-.04,.06,.135,z,z+.13,TRIM)
    a,b=(u0+.10,u1-.10) if side<0 else (u1-.10,u0+.10); h.beam(at(pl,a,.095,z0+.31),at(pl,b,.095,z1-.28),.11,.07,TRIM,up=PL[pl][2])
def window(h,cuts,pl,u0,u1,z0,z1,cols,rows,shut=None,frame=None,trim=True):
    cuts.append(cutter(h,pl,u0,u1,z0,z1,.17,GLASS)); a,b=frame or (u0,u1); f=.09; q=(-.15,-.03)
    for x in (a,b-f): lbox(h,pl,x,x+f,*q,z0,z1,TRIM)
    for z in (z0,z1-f): lbox(h,pl,a+f,b-f,q[0],q[1]-.012,z,z+f,TRIM)
    for i in range(1,cols): x=a+(b-a)*i/cols; lbox(h,pl,x-.045,x+.045,q[0],q[1]-.006,z0+f,z1-f,TRIM)
    for i in range(1,rows): z=z0+(z1-z0)*i/rows; lbox(h,pl,a+f,b-f,q[0],q[1]-.024,z-.032,z+.032,TRIM)
    if not trim: return
    g=.12 if not shut else .28
    lbox(h,pl,u0-g,u1+g+.02,-.1,.085,z1-.01,z1+.22,WOOD); h.slab(*PL[pl],u0-g,u1+g,z0-.20,z0+.02,.11,STONE,.03,.012,.2)
    if shut: shutter(h,pl,u0-shut-.01,u0-.01,z0-.03,z1+.02,-1); shutter(h,pl,u1+.01,u1+shut+.01,z0-.03,z1+.02,1)
def hinge(h,pl,u,z,l,n): lbox(h,pl,u,u+l,n,n+.045,z-.05,z+.05,IRON)
def under_roof(p,fn,xr=XR,s=SX):
    if abs(fn[1])>.75 and not .3<p[1]<L-.3: return fn*.85+V(0,0,.25)
    a=p[0]-xr; g=1 if a>0 else -1; a=abs(a); k=V(g*math.sin(math.atan(s)),0,math.cos(math.atan(s)))
    if fn[2]<-.25 and p[2]<top(a)-.30: return -k
    n=V(0,0,1)*(1-smooth(a,.0,.8))+k*smooth(a,.0,.8); t=smooth(a,3.2,3.52); n=n*(1-t)+V(g,0,.05)*t; e=smooth(-p[1],.1,.45)-smooth(p[1]-L,.0,.3); return n*(1-abs(e)*.6)-V(0,e*.75,0)
def teeth(h,y0,y1,step,f,deep=(.10,.20)):
    n=int((y1-y0)/step); n+=n%2; out=[]; big=0
    for i in range(n+1):
        t=i/n; y=y0+(y1-y0)*t+(h.u(-.25,.25)*step if 0<i<n else 0); d=h.u(*deep) if i%2 else -h.u(.0,.05)
        if i%2 and h.u(0,1)<.22: d*=1.45
        out.append(f(y,d))
    return out
def main_roof(h,far=False):
    N=5 if far else 9; A=(.62,1.28,1.92,2.52,2.98); rows=[]
    def ends(a): return -.36-.26*min(1,a/2.6), L+.22+.16*min(1,a/2.6)
    def row(g,a,lift,tip,n=N):
        y0,y1=ends(a); R=[]; k=V(g*math.sin(math.atan(slope(a))),0,math.cos(math.atan(slope(a))))
        for i in range(n+1): e=i in (0,n); y=y0+(y1-y0)*i/n if far else (y0,y0+.28,y1-.28,y1)[(0,1,-2,-1).index(i-n-1 if i>n-2 else i)] if i<2 or i>n-2 else y0+.28+(y1-y0-.56)*(i-1)/(n-2); w=.045*math.sin(y*1.3+a*2+g)+.03*math.sin(y*2.7+a*4)-.13*e; R.append(V(XR+g*a,y+(h.u(-.07,.07) if e else 0),top(a)+w*(not far))+k*(tip if e else lift))
        return R
    def side(g):
        S=[]
        for i,a in enumerate(A if not far else (1.6,)):
            if far: S.append(row(g,a,0,0)); continue
            # one course: a ragged lip that hangs over the next one; ink only where a cluster of straw ends is drawn
            d=V(g,0,-slope(a))/math.hypot(1,slope(a)); k=V(g*slope(a),0,1)/math.hypot(1,slope(a)); lo=row(g,a-.03,-.015,.0); y0,y1=ends(a)
            pt=lambda y_,out,l:V(XR+g*a,y_,top(a)+.045*math.sin(y_*1.3+a*2+g)+.03*math.sin(y_*2.7+a*4))+k*l+d*out; up=[(*pt(y0-h.u(-.03,.05),.05,-.05),0),(*pt(y1+h.u(-.03,.05),.05,-.05),0)]
            for j,y_ in enumerate(np.linspace(y0+.35,y1-.35,9)): up.append((*pt(y_+h.u(-.2,.2),h.u(.06,.13) if j%2 else .02,.045),0))
            up.sort(key=lambda p:p[1]); S.append(up); S.append([(*p,0) for p in lo])
        S.append(row(g,3.30,.0,.02)); S.append(row(g,3.50,-.17,-.12,N if far else 24))
        y0,y1=ends(3); 
        S.append([V(XR+g*3.46,y0,6.40),V(XR+g*3.46,y1,6.40)] if far else teeth(h,y0,y1,.155,lambda y,d:V(XR+g*(3.44-d*.25),y,6.46-d+.03*math.sin(y*1.7))))
        return S
    lf,rt=side(-1),side(1); ridge=row(1,0,.02,.03); rows=lf[::-1]+[ridge]+rt
    y0,y1=-.2,L+.2; u=lambda a,g,z,n:[V(XR+g*a,yy,z) for yy in np.linspace(y0,y1,n)]
    if far: und=[u(3.0,1,6.70,3),u(0,1,9.52,2),u(3.0,-1,6.70,3)]
    else: # locks hang from the lower edge of both ends
        und=[]
        for q in list(np.linspace(3.1,.2,12))+list(-np.linspace(.2,3.1,12)):
            g=1 if q>0 else -1; i=int(round((3.1-abs(q))/.2636)); t=(.17 if i%2 else -.02)*h.u(.7,1.25); a=abs(q)+t*.75; z=9.50-abs(q)*.945-t*.85; m=9.52-abs(q)*.945; und.append([V(XR+g*a,-.42+h.u(-.04,.04),z),V(XR+q,.1,m),V(XR+q,L-.1,m),V(XR+g*a,L+.36+h.u(-.04,.04),z)])
    band={} if far else {**{len(lf)-2-i*2-1:ROOF for i in range(0)},**{len(lf)+1+2*i:ROOF for i in range(5)},**{len(lf)-2-2*i:ROOF for i in range(5)}}
    o=h.thatch(rows,und,under_roof,ROOF,None if far else (lambda p:True),band); o['xr']=XR
def rope_over(h,yr,ye,far=False,left=None):
    r=.045
    for g,y1 in ((1,ye),(-1,ye+.35 if left is None else left)):
        P=[]
        for a in (0,.72,1.85,2.98,3.50): 
            k=slope(a); n=V(g*k,0,1)/math.sqrt(1+k*k); z=top(a) if a<3.4 else top(3.5)-.17; P.append(V(XR+g*a,yr+(y1-yr)*a/3.5,z)+n*(.045+.03*(a in (.72,1.25))))
        P+=[V(XR+g*3.60,y1,6.52),V(XR+g*3.58,y1,6.34)]; h.tube(P,r,ROPE,4); c=V(XR+g*3.58,y1,6.06); h.blob(c,(.19,.21,.29),WEIGHT,6,2,.22); h.blob(c+V(0,0,.27),(.075,.075,.06),ROPE,5,1)
        # second strand from the ridge to the knot
        if g>0: h.tube([V(XR+g*a,yr+.30*(1-a/.75)+(y1-yr)*a/3.5,top(a)+.075) for a in (0,.38,.74)],r*.85,ROPE,4)
def rope_along(h,g,a,y0,y1,n):
    P=[V(XR+g*a,y,top(a)+.10+.02*math.sin(y*2)) for y in np.linspace(y0,y1,n)]
    if y0<-.3: P[0]=V(XR+g*(a+.10),y0-.02,top(a)-.22)
    h.tube(P,.042,ROPE,4)
def hero():
    h=House(3); cuts=[]
    body=h.prism([(-W,-2),(0,-2),(0,E),(XR,HH),(-W,E)],'y',0,L,WALL); body['q']=lambda p:(p[0]<-W+.02 or p[0]>-.02 or p[2]>E) and (p[1]<.02 or p[1]>L-.02)
    # openings of the two sides in the picture
    window(h,cuts,'g',-4.30,-3.12,4.30,5.66,2,3,.64,(-4.08,-3.12)); window(h,cuts,'g',-1.52,-.92,4.84,5.62,1,2,None,(-1.40,-.92))
    window(h,cuts,'s',1.86,3.16,4.30,5.70,2,3,.76,(1.86,2.98)); window(h,cuts,'s',8.56,9.28,4.90,5.72,1,2,None,(8.56,9.14))
    cuts.append(cutter(h,'s',5.10,6.46,3.30,5.70,.20,DOOR)); lbox(h,'s',4.88,7.02,-.1,.09,5.70,5.93,WOOD)
    for i in range(4): w=1.30/4; lbox(h,'s',5.12+w*i,5.12+w*(i+1)-.008,-.18,-.09+.012*(i%2),3.37,5.69,TRIM)
    hinge(h,'s',5.14,5.32,.62,-.09); hinge(h,'s',5.14,3.80,.62,-.09); h.blob(at('s',6.28,-.04,4.55),(.05,.05,.15),IRON,5,1)
    # arched door in the gable
    dc,hw,dt=-3.49,.72,2.51; cuts.append(cutter(h,'g',dc-hw,dc+hw,-.02,dt,.22,DOOR,hw))
    for i in range(4):
        a,b=dc-hw+.02+.35*i,dc-hw+.02+.35*(i+1)-.008; arc=lambda u:dt-hw+math.sqrt(max(0,(hw-.015)**2-(u-dc)**2)); pr=[(a,0.),(b,0.)]+[(u,max(arc(u),.1)) for u in np.linspace(b,a,4)]
        h.hull([at('g',u,n,z) for n in (-.20,-.10+.012*(i%2)) for u,z in pr],TRIM)
    hinge(h,'g',dc-hw+.05,.52,.80,-.10); hinge(h,'g',dc-hw+.05,1.80,.80,-.10); h.blob(at('g',dc+.50,-.05,1.12),(.05,.05,.17),IRON,5,1)
    h.carve(body,cuts)
    zs=dt-hw; n=7
    for i in range(n):
        a0,a1=math.pi*i/n+.012,math.pi*(i+1)/n-.012; ro=hw+h.u(.38,.46); ri=hw-.03; mid=(a0+a1)/2; h.hull([at('g',dc+r*math.cos(t),o,zs+r*math.sin(t)) for o in (.075,-.08) for r,t in ((ri,a0),(ri,mid),(ri,a1),(ro-.03,a0+.03),(ro+.02,mid),(ro-.03,a1-.03))],STONE,lambda p:p[1]>.02,stone_n([(0,-1,0)],at('g',dc+(ri+ro)/2*math.cos(mid),0,zs+(ri+ro)/2*math.sin(mid))))
    for g in (-1,1):
        z=0.
        for hh in (.62,.56,.58): w=h.u(.34,.52); u=dc+g*hw; h.slab(*PL['g'],min(u-g*.03,u+g*w),max(u-g*.03,u+g*w),z+.01,z+hh-.01,.075,STONE,.06,.015,.08); z+=hh
    # the little roof for the bell, two brackets on the wall
    P=[];yo=-.98; zt,zb=8.02,7.30
    f=lambda x,t,l:V(x,-.02+(yo+.02)*t,zt+(zb-zt)*t+l); x0,x1=-3.30,-1.96; xs=lambda t,n:np.linspace(x0-.10*t,x1+.05*t,n)
    rows=[[f(x,0,.04) for x in xs(0,4)],[f(x,.5,.05) for x in xs(.5,4)],[f(x,.93,.03) for x in xs(.93,6)],teeth(h,x0-.12,x1+.06,.17,lambda x,d:V(x,yo-.02,zb-.10-d*.75),(.08,.17))]; k=V(0,-math.sin(math.atan(.75)),math.cos(math.atan(.75)))
    h.thatch(rows,[[f(x,.9,-.20) for x in xs(.9,3)],[f(x,0,-.24) for x in xs(0,3)]],lambda p,fn,k=k:fn if abs(fn[0])>.7 else (-k if fn[2]<-.3 else k),ROOF,lambda p:True)['uv']=lambda p,fn:(p[0]/4+.3,(p[1]*.8+p[2]*.6)/4)
    for x in (-3.12,-2.14):
        h.beam((x,-.07,6.62),(x,-.07,7.90),.14,.16); h.beam((x,-.12,6.86),(x,-.78,7.22),.10,.11); h.beam((x,-.02,7.72),(x,-.88,7.12),.12,.12)
    h.beam((-3.24,-.56,7.24),(-2.02,-.56,7.24),.12,.13)
    # timber under the thatch at both ends
    for yb,g in ((-.02,-1),(L+.02,1)):
        for sd in (-1,1):
            for off,wd in ((.00,.17),(.19,.15)): h.beam((XR+sd*.10,yb+g*(.17-off*.3),9.42-off*1.3),(XR+sd*(3.12-off*.3),yb+g*(.17-off*.3),6.60-off*1.0+.10),wd,.26 if off==0 else .16,WOODL if off==0 else WOOD,up=(0,1,0))
            for i,a in enumerate((.56,1.06,1.56,2.06,2.56)):
                z=9.52-SX*a*.94-.30; h.beam((XR+sd*a,yb-g*.12,z),(XR+sd*a,yb+g*(.50+.04*(i%2)),z),.23,.23,WOODL,sides=5 if g<0 else 4)
        h.beam((XR,yb-g*.1,9.20),(XR,yb+g*.62,9.20),.28,.30,WOODL,up=(0,0,1))
    main_roof(h)
    for yr,ye,lf in ((2.05,.48,1.80),(4.2,2.97,5.28),(8.65,7.46,7.50),(10.5,9.43,10.62)): rope_over(h,yr,ye,left=lf)
    h.tube([V(XR-3.05,-.32,top(3.05)+.05),V(XR-3.52,-.34,top(3.5)-.10),V(XR-3.60,-.34,6.34)],.045,ROPE,4); h.blob((XR-3.58,-.34,6.06),(.19,.21,.29),WEIGHT,6,2,.22)
    h.tube([V(XR+a,6.2-a*.35,top(a)+.075) for a in (-.75,-.38,0,.38,.74,1.15)],.042,ROPE,4)
    rope_along(h,1,.74,-.52,L+.45,9); rope_along(h,-1,.74,-.52,L+.45,7); rope_along(h,1,2.86,-.58,5.0,5); rope_along(h,1,2.86,6.6,L+.5,5); rope_along(h,-1,2.86,-.58,L+.5,6)
    for a,pts in ((.74,((2.05,.48),(4.2,2.97),(8.65,7.46),(10.5,9.43))),(2.86,((2.05,.48),(4.2,2.97),(8.65,7.46),(10.5,9.43)))):
        for yr,ye in pts: h.blob((XR+a,yr+(ye-yr)*a/3.5,top(a)+.11),(.12,.13,.10),ROPE,5,1)
    # chimney
    cx,y0,y1=XR,.42,1.50; R=[]; m=8
    for z,k,c_ in ((8.9,1.16,.10),(10.78,.98,.10),(11.02,.92,.12),(11.13,.66,.12)):
        a,b=.46*k,.56*k; q=min(a,b)*.24; R.append([V(cx+sx,(y0+y1)/2+sy,z+(0 if z<11 else .02*math.sin(sx*9))) for sx,sy in ((-a+q,-b),(a-q,-b),(a,-b+q),(a,b-q),(a-q,b),(-a+q,b),(-a,b-q),(-a,-b+q))])
    v=[p for r in R for p in r]; f=[[i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j] for i in range(3) for j in range(m)]+[list(range(m))[::-1],[3*m+j for j in range(m)]]; o=h.solid(v,f,WALL); h._volume(o)
    yc=(y0+y1)/2; F=(V(cx,yc-.545,0),V(1,0,0),V(0,-1,0)); S_=(V(cx+.45,yc,0),V(0,1,0),V(1,0,0))
    for pl,u0,u1,z0,z1 in ((F,-.34,.02,10.50,10.76),(S_,-.42,-.08,10.38,10.62),(S_,.04,.38,10.62,10.86)): h.slab(*pl,u0,u1,z0,z1,.02,STONE,.09,.02,.12)
    # bare corner stones and loose ones, where the picture has them
    C=(0,0,0); 
    for a,b,z0,z1 in ((.40,.45,3.98,4.40),(.80,.66,3.49,3.95),(.40,.42,1.32,1.60),(.52,.46,.94,1.28),(.42,.40,.30,.66)) : h.corner(C,(-1,0,0),(0,1,0),a,b,z0,z1)
    CL=(-W,0,0)
    for a,b,z0,z1 in ((.62,.45,5.92,6.32),(.48,.40,3.17,3.46),(.66,.5,2.80,3.14),(.50,.4,.14,.52),(.60,.5,-.25,.12)): h.corner(CL,(1,0,0),(0,1,0),a,b,z0,z1)
    for u0,u1,z0,z1 in ((-5.18,-4.66,3.14,3.37),(-4.92,-4.40,6.68,6.90),(-5.10,-4.68,6.26,6.45),(-4.52,-4.12,6.34,6.50),(-3.42,-2.90,8.40,8.70),(-4.98,-4.72,2.76,2.88)): h.slab(*PL['g'],u0,u1,z0,z1,.03)
    for u0,u1,z0,z1 in ((1.22,1.76,2.86,3.08),(6.96,7.28,4.88,5.22),(7.24,7.62,3.62,3.84),(.90,1.30,2.62,2.80)): h.slab(*PL['s'],u0,u1,z0,z1,.03)
    CF=(0,L,0)
    for a,b,z0,z1 in ((.45,.5,3.6,3.95),(.6,.45,5.2,5.55)): h.corner(CF,(0,-1,0),(-1,0,0),a,b,z0,z1)
    stairs(h); balcony(h); side_room(h); back(h); lantern(h)
    marks(h); return h
def ox(y): return 1.62-.42*min(1,max(0,(y-.12)/4.93))
def stairs(h):
    n=13; y0,y1=-.62,5.08; zt=3.34; run=(y1-y0)/n; rise=zt/n; P=[(y0,-2.)]
    for i in range(n): P+=[(y0+run*i,rise*(i+1)-(0 if i else .0)),(y0+run*(i+1),rise*(i+1))]
    P=[(y0,-2.)]+P[1:]+[(6.6,zt),(6.6,-2.)]; o=h.prism(P,'x',-.12,1.,STEP); o['v'][:,0]=[(-.12 if p[1]>.0 else .03) if p[0]<.5 else ox(p[1])-.20 for p in o['v']]
    # the thick low wall beside the steps goes on as the wall below the balcony
    th=.40; prof=[(.12,-2.),(5.05,-2.),(9.45,-2.),(9.45,3.28),(5.72,3.28),(5.72,4.12),(5.60,4.24),(5.05,4.24),(4.55,4.02),(3.4,3.16),(2.2,2.42),(.95,1.52),(.66,1.42),(.12,1.40)]
    o=h.prism(prof,'x',0.,th,WALL); o['v'][:,0]=[ox(p[1])-(th if p[0]<.1 else 0) for p in o['v']]
    bm=bmesh.new(); w=[bm.verts.new(p) for p in o['v']]; [bm.faces.new([w[i] for i in f]) for f in o['f']]; kink=[q for q in bm.verts if abs(q.co.y-5.05)<.001]; [bmesh.ops.connect_verts(bm,verts=[q for q in kink if (q.co.x>ox(5.05)-.1)==s_]) for s_ in (True,False)]; bm.normal_update(); topz=lambda p:np.interp(p[1],[.12,.66,.95,2.2,3.4,4.55,5.05,5.60,5.72],[1.40,1.42,1.52,2.42,3.16,4.02,4.24,4.24,4.12])
    ed=[e for e in bm.edges if all(q.co.y<5.71 and q.co.z>1. and abs(q.co.z-topz(q.co))<.01 for q in e.verts) and abs(e.verts[0].co.y-e.verts[1].co.y)>.05]+[e for e in bm.edges if all(abs(q.co.y-.12)<.01 and abs(q.co.z-1.40)<.01 for q in e.verts)]
    bmesh.ops.bevel(bm,geom=ed,offset=.10,segments=2,profile=.5,affect='EDGES'); bm.verts.index_update(); o['v']=np.array([q.co[:] for q in bm.verts]); o['f']=[[q.index for q in f.verts] for f in bm.faces]; o['c']=[WALL]*len(o['f']); bm.free(); h._volume(o)
    o['q']=lambda p:p[2]>1.3 and p[1]>.5 or p[1]>9.4
    def quietcap(p): return False
    for y,l in ((1.12,.62),(2.75,.66),(4.02,.44)): # coping stones, almost flush
        P=[]
        for yy,k in ((y,0),(y+.08,1),(y+l-.08,1),(y+l,0)):
            z=topz((0,yy)); x=ox(yy); P+=[(x+.025,yy,z-(.36 if k else .27)),(x+.025,yy,z-.07),(x-.07,yy,z+.02),(x-th+.05,yy,z+.02),(x-th-.02,yy,z-.05),(x-th-.02,yy,z-.25)]
        h.hull(P,STONE,None,lambda p,fn:V(.35,-.35,.87) if fn[2]>.35 else fn)
    h.box((-.12,5.0,-2.),(1.0,9.40,3.36),STEP,None)
    # stones in that wall
    f=lambda y:(V(ox(y)-.0,0,0),V(0,1,0),V(1,0,0))
    for u0,u1,z0,z1 in ((5.15,5.92,1.36,1.70),(5.66,6.34,1.14,1.38),(8.10,8.78,1.40,1.70),(6.75,7.25,.55,.80)): h.slab(*PL['m'],u0,u1,z0,z1,.03)
    for a,b,z0,z1 in ((.92,.4,1.00,1.50),(.52,.4,1.54,1.80),(.50,.4,.35,.72)): h.corner((1.2,9.45,0),(0,-1,0),(-1,0,0),a,b,z0,z1)
    q=lambda y,z:V(ox(y),y,z)
    for y0,y1_,z0,z1 in ((.50,1.02,.30,.66),(1.05,1.5,.0,.30),(.42,.82,-.25,.10)): h.hull([q(y,z)+V(o_,0,0) for o_ in (.03,-.1) for y,z in ((y0+.07,z0),(y1_-.09,z0),(y1_,z0+.08),(y1_-.02,z1-.06),(y1_-.12,z1),(y0+.05,z1-.02),(y0,z1-.1),(y0,z0+.07))],STONE)
def balcony(h):
    x0,x1,y0,y1=1.16,2.52,5.0,9.12; z=3.20
    w=(x1-x0)/4
    for i in range(4): h.box((x0+w*i+.004,y0-.04*(i%2),z-.02*(i%2)-.02),(x0+w*(i+1)-.004,y1+.05*(i%2),z-.12),WOODL)
    h.box((x1-.10,y0-.02,z-.36),(x1+.06,y1+.03,z-.13),WOOD); h.box((x0,y0+.02,z-.34),(x1-.11,y0+.18,z-.14),WOOD); h.box((x0,y1-.16,z-.34),(x1-.11,y1,z-.14),WOOD)
    for y in (5.62,7.30,8.86): h.beam((1.10,y,2.06),(2.42,y,2.92),.17,.17,WOOD,up=(0,1,0)); h.beam((1.12,y+.001,2.94),(2.40,y+.001,2.94),.15,.14,WOOD)
    ps=[(x1-.06,y0+.06),(x1-.06,y1-.06)]
    for x,y in ps: h.box((x-.075,y-.075,z-.02),(x+.075,y+.075,z+1.30),WOOD)
    h.box((x0+.06,y0-.01,z),(x0+.18,y0+.11,z+1.10),WOOD)
    h.box((x1-.12,y0-.12,z+1.06),(x1+.0,y1+.12,z+1.19),WOODL); h.box((x0-.05,y0+.0,z+1.05),(x1-.13,y0+.12,z+1.18),WOODL); h.box((x0-.05,y1-.12,z+1.05),(x1-.13,y1-.0,z+1.18),WOODL)
    h.beam((x0+.18,y0+.05,z+.08),(x1-.14,y0+.05,z+1.03),.10,.07,WOOD,up=(0,1,0)); h.beam((x0+.18,y0+.055,z+1.03),(x1-.14,y0+.055,z+.08),.10,.05,WOOD,up=(0,1,0))
    # the beam that carries the hoist
    y=8.72; h.box((.96,y-.10,3.30),(1.16,y+.10,6.02),WOOD); h.beam((1.10,y,5.80),(2.86,y,5.94),.19,.20,WOODL); h.beam((1.10,y,4.72),(2.40,y,5.86),.14,.15,WOOD,up=(0,1,0)); h.box((2.52,y-.13,5.76),(2.74,y+.13,6.04),IRON)
def side_room(h):
    x0,x1,y0,y1=-7.98,-W+.1,.12,5.9; z=lambda x:2.95+(x+7.98)*.65; body=h.prism([(x0,-2),(x1,-2),(x1,z(x1)+.25),(x0,z(x0)+.22)],'y',y0,y1,WALL); cuts=[]; body['q']=lambda p:p[0]<x0+.02
    window(h,cuts,'r',-6.86,-6.30,1.66,2.38,1,2,None,(-6.74,-6.30)); window(h,cuts,'o',3.30,3.94,1.25,2.08,1,2,None,(3.42,3.94)); window(h,cuts,'e',-6.78,-6.22,1.50,2.16,1,2,None,(-6.78,-6.34),False); h.carve(body,cuts)
    n=V(-.65,0,1)/math.hypot(.65,1); s_=V(-1,0,-.65)/math.hypot(.65,1); t0=V(-W+.02,0,4.93); N_=6
    def row(t,l,tip,m=N_,k=0): 
        ya,yb=y0-.42-.10*t/3.6,y1+.4; return [t0+s_*t+V(0,ya+(yb-ya)*i/m,.03*math.sin(i*1.9+t*3))+n*(tip if i in (0,m) else l) for i in range(m+1)]
    rows=[row(0,0,0),row(.70,.03,.07),row(.76,0,.0),row(1.5,.03,.09),row(1.55,0,.02),row(2.1,.03,.05),row(2.9,.03,.08),row(2.95,0,.01),row(3.50,-.02,0),row(3.66,-.17,-.12,14),teeth(h,y0-.52,y1+.4,.235,lambda y,d:(t0+s_*3.62)*V(1,0,1)+V(.02,y,-.33-d))]
    und=[[(t0+s_*3.3-n*.46)*V(1,0,1)+V(0,y,0) for y in (y0-.3,3,y1+.2)],[(t0-n*.5)*V(1,0,1)+V(0,y,0) for y in (y0-.3,3,y1+.2)]]
    h.thatch(rows,und,lambda p,fn:fn if abs(fn[1])>.75 else (-n if fn[2]<-.25 else n*(1-smooth(-p[0],8.45,8.75))+V(-1,0,.1)*smooth(-p[0],8.45,8.75)),ROOF,lambda p:True)
    # ropes and stones hold this roof too
    q=lambda t,y,l=.10:t0+s_*t+n*l+V(0,y,0)
    for y in (1.75,4.75):
        h.tube([q(.02,y-.1),q(1.4,y-.05),q(2.8,y),q(3.48,y,.04),(t0+s_*3.70)*V(1,0,1)+V(-.03,y,-.12),(t0+s_*3.68)*V(1,0,1)+V(-.03,y,-.42)],.042,ROPE,4); c=(t0+s_*3.68)*V(1,0,1)+V(-.03,y,-.66); h.blob(c,(.16,.18,.25),WEIGHT,6,2,.22)
        for t in (1.1,2.6): h.blob(q(t,y-.03,.11),(.11,.12,.09),ROPE,5,1)
    for t in (1.1,2.6): h.tube([q(t+.08,y0-.50,-.18),q(t,y0-.34,.08),q(t,3,.115),q(t,y1+.22,.08),q(t+.08,y1+.42,-.18)],.042,ROPE,4)
    for y in (.75,2.45,4.0,5.45): h.beam((x0+.1,y,2.78),(x0-.36,y,2.56),.16,.16,WOODL)
    for x in (-6.02,-6.82,-7.62): zz=4.18+(x+W)*.65; h.beam((x,y1-.1,zz),(x,y1+.32,zz),.20,.20,WOODL)
    h.beam((-W-.02,y1+.10,4.30),(-8.40,y1+.10,2.53),.13,.20,WOOD,up=(0,1,0))
    for a,b,z0,z1 in ((.42,.40,1.02,1.36),(.34,.52,.66,.98),(.60,.66,-.1,.62)): h.corner((x0,y1,0),(1,0,0),(0,-1,0),a,b,z0,z1)
    for u0,u1,z0,z1 in ((1.05,1.45,.75,1.02),(4.45,4.85,.42,.66)): h.slab(*PL['o'],u0,u1,z0,z1)
    for yb in (y0-.12,): 
        h.beam((-W-.02,yb,4.33),(-8.42,yb,2.55),.15,.20,WOODL,up=(0,1,0)); h.beam((-W-.02,yb+.05,4.16),(-8.30,yb+.05,2.46),.12,.12,WOOD,up=(0,1,0))
        for x in (-6.02,-6.82,-7.62): zz=4.20+(x+W)*.65-.02; h.beam((x,yb+.25,zz),(x,yb-.32,zz),.20,.20,WOODL,sides=5)
    for a,b,z0,z1 in ((.42,.4,1.62,1.92),(.55,.45,1.26,1.58),(.40,.4,.62,.92),(.5,.4,-.05,.30)): h.corner((x0,y0,0),(1,0,0),(0,1,0),a,b,z0,z1)
    for u0,u1,z0,z1 in ((-6.9,-6.45,.52,.80),(-6.18,-5.72,.62,.86)): h.slab(*PL['r'],u0,u1,z0,z1,.03)
def back(h): # from house-back-gemini.png; that view was measured with the same camera, turned half round
    b=h.solids[0]; cuts=[]
    window(h,cuts,'b',-3.36,-2.74,7.17,7.98,1,2,None,(-3.36,-2.88)); window(h,cuts,'b',-1.96,-1.37,4.97,5.74,1,2,None,(-1.96,-1.50))
    # both windows sit higher than drawn, so that the second one clears the roof of the side room
    window(h,cuts,'l',8.60,9.84,5.10,6.04,2,2,.72,(8.76,9.84)); window(h,cuts,'l',2.94,4.18,5.10,6.04,2,2,.70,(3.10,4.18))
    u0,u1=-4.22,-3.20; cuts.append(cutter(h,'b',u0,u1,.02,2.50,.24,DOOR)); lbox(h,'b',u0-.24,u1+.44,-.1,.09,2.50,2.76,WOOD)
    for i in range(4): w=(u1-.10-u0)/4; lbox(h,'b',u0+w*i+.004,u0+w*(i+1)-.004,-.22,-.12+.012*(i%2),.03,2.49,TRIM)
    for z in (.52,2.02): hinge(h,'b',u1-.80,z,.66,-.12)
    h.blob(at('b',u0+.14,-.06,1.12),(.05,.05,.17),IRON,5,1); h.carve(b,cuts)
    for s,u in ((-1,u0),(1,u1)):
        z=.0
        for hh,w in ((.66,.42),(.58,.30),(.54,.40),(.68,.30)): h.slab(*PL['b'],min(u-s*.02,u+s*w),max(u-s*.02,u+s*w),z+.01,z+hh-.01,.05,STONE,.06,.015,.08); z+=hh
    h.box((u0-.12,L-.05,-.5),(u1+.12,L+.52,.02),STEP); h.box((u0-.28,L-.05,-.5),(u1+.28,L+.95,-.10),STEP)
    C=(-W,L,0)
    for a,b_,z0,z1 in ((.46,.42,4.90,5.30),(.24,.40,3.77,4.10),(.44,.56,3.28,3.73),(.30,.48,1.93,2.26),(.28,.36,1.60,1.89),(.50,.62,1.22,1.57),(.30,.40,.84,1.19),(.48,.56,-.1,.80)): h.corner(C,(1,0,0),(0,-1,0),a,b_,z0,z1)
    for u0,u1,z0,z1 in ((-4.98,-4.55,4.32,4.55),(-1.05,-.62,6.56,6.80),(-1.10,-.74,3.36,3.56),(-1.30,-.90,3.10,3.28)): h.slab(*PL['b'],u0,u1,z0,z1)
    for u0,u1,z0,z1 in ((10.35,10.85,3.02,3.26),(9.75,10.20,3.26,3.48),(9.72,10.35,1.60,1.92)): h.slab(*PL['l'],u0,u1,z0,z1)
def lantern(h):
    y,z=4.52,5.22; h.box((-.02,y-.09,z+.02),(.05,y+.09,z+.44),IRON); h.beam((.02,y,z+.36),(.30,y,z+.44),.06,.06,IRON); c=V(.27,y,z)
    h.hull([c+V(a*x,a*y_,zz) for a,zz in ((.13,.24),(.05,.40)) for x in (-1,1) for y_ in (-1,1)],IRON); h.hull([c+V(a*x,a*y_,zz) for a,zz in ((.105,.24),(.075,-.08)) for x in (-1,1) for y_ in (-1,1)],'paint:#b9b7a6'); h.hull([c+V(a*x,a*y_,zz) for a,zz in ((.095,-.08),(.06,-.15)) for x in (-1,1) for y_ in (-1,1)],IRON)
def doorstep(h):
    h.hull([V(-3.49+a*x,-.02-b*y,z) for a,b,z in ((.92,.62,-.3),(.90,.60,.07),(.84,.55,.10)) for x,y in ((-1,0),(1,0),(1,.75),(.7,1),(-.75,1),(-1,.7))],STEP)
def marks(h):
    doorstep(h)
    M=h.mark; M('boiler',(-.95,-.75,0)); M('boiler_pipe',(-.95,-.75,0)); M('winch',(1.85,7.75,3.18)); M('winch_drum',(1.85,7.75,3.73)); M('winch_crank',(2.2325,7.75,3.8325)); M('woodpile',(-W,9.80,0),-math.pi/2); M('rope_coil',(-W,7.55,0),-math.pi/2); M('barrel',(-6.21,6.29,0)); M('hoist_rope',(2.63,8.72,5.76)); M('bell',(-2.45,-.56,7.12)); M('bell_clapper',(-2.45,-.56,6.88)); M('lantern_light',(.27,4.52,5.30)); M('weather_vane',(XR,11.0,10.34)); M('weather_vane_arrow',(XR,11.0,11.61),math.radians(129)); M('house_fence',ORIGIN)
    for i in range(5): M('beehive_%d'%(i+1),(ox(1.75+i*1.42)+.62,1.75+i*1.42,0),math.pi/2)
def far():
    h=House(4); o=h.prism([(-W,-2),(0,-2),(0,E),(XR,HH),(-W,E)],'y',0,L,WALL); main_roof(h,True); lbox(h,'g',-4.94,-2.48,-.1,.10,4.28,5.68,TRIM); lbox(h,'g',-4.08,-3.12,-.1,.13,4.36,5.60,GLASS); lbox(h,'g',-1.46,-.92,-.1,.06,4.84,5.62,GLASS); lbox(h,'g',-4.45,-2.95,-.1,.12,5.70,5.90,WOOD)
    lbox(h,'s',1.1,3.92,-.1,.10,4.28,5.70,TRIM); lbox(h,'s',1.9,3.0,-.1,.13,4.36,5.62,GLASS); lbox(h,'s',5.1,6.46,-.1,.06,3.34,5.70,TRIM); lbox(h,'s',8.6,9.2,-.1,.06,4.9,5.72,GLASS); lbox(h,'s',1.6,3.35,-.1,.12,5.72,5.93,WOOD); lbox(h,'s',4.88,7.02,-.1,.10,5.71,5.93,WOOD)
    dc,hw=-3.49,.72; 
    for r,c,o_ in ((1.14,STONE,.05),(.72,TRIM,.09)): h.hull([at('g',dc+r*math.cos(t),n,1.79+r*math.sin(t)) for n in (o_,-.1) for t in np.linspace(0,math.pi,6)]+[at('g',dc+g*r,n,-.2) for g in (-1,1) for n in (o_,-.1)],c)
    h.hull([V(XR+x*k,.96+y*k*1.2,z) for x in (-.45,.45) for y in (-.45,.45) for k,z in ((1.05,8.9),(.9,11.2))],WALL)
    # stairs as a ramp, the low wall, the storeroom under the balcony
    h.hull([(x,y,z) for x in (-.1,1.0) for y,z in ((-.6,-2),(-.6,.2),(5.0,3.3),(5.0,-2))],STEP); q=[(.12,-2),(9.45,-2),(9.45,3.28),(5.6,3.28),(5.6,4.24),(5.05,4.24),(.7,1.16),(.12,1.12)]; o=h.prism(q,'x',0,.36,WALL); o['v'][:,0]=[ox(p[1])-(.36 if p[0]<.1 else 0) for p in o['v']]; h.box((-.1,4.9,-2),(1.0,9.4,3.3),STEP)
    h.box((1.16,5.0,2.86),(2.56,9.12,3.2),WOOD); h.box((2.40,4.9,4.24),(2.54,9.2,4.40),WOOD); h.box((1.2,5.0,4.24),(2.38,5.12,4.40),WOOD)
    for y in (5.06,9.0): h.box((2.38,y,3.2),(2.52,y+.12,4.45),WOOD)
    h.beam((1.1,7.3,2.0),(2.4,7.3,2.95),.3,.3,WOOD,up=(0,1,0)); h.box((.96,8.62,3.3),(1.16,8.82,6.02),WOOD); h.beam((1.1,8.72,5.85),(2.86,8.72,5.94),.22,.22,WOOD)
    z=lambda x:2.95+(x+7.98)*.65; h.prism([(-7.98,-2),(-W+.1,-2),(-W+.1,z(-W+.1)+.25),(-7.98,z(-7.98)+.22)],'y',.12,5.9,WALL); h.prism([(-W+.05,4.95),(-8.76,2.93),(-8.74,2.44),(-W+.05,4.42)],'y',-.4,6.3,ROOF); lbox(h,'b',-4.22,-3.2,-.1,.06,0,2.5,TRIM); lbox(h,'l',7.88,10.56,-.1,.08,5.08,6.06,TRIM); lbox(h,'l',2.24,4.88,-.1,.08,5.08,6.06,TRIM); lbox(h,'r',-6.86,-6.30,-.1,.05,1.66,2.38,GLASS)
    h.hull([V(x,y,z) for x in (-3.55,-1.85) for y,z in ((.02,8.02),(-1.12,7.2),(-1.1,6.98),(.02,7.76))],ROOF)
    for yb,g in ((-.02,-1),): 
        for sd in (-1,1): h.beam((XR,yb+g*.17,9.30),(XR+sd*3.08,yb+g*.17,6.55),.3,.34,WOOD,up=(0,1,0))
    for y0_,y1 in ((2.05,.48),(4.2,2.97),(8.65,7.46),(10.5,9.43)): h.hull([V(XR+3.55+x,y1+y,6.1+z) for x,y,z in ((.2,0,0),(-.2,0,0),(0,.2,0),(0,-.2,0),(0,0,.35),(0,0,-.28))],WEIGHT)
    return h
ORIGIN=(XR,L/2,0.)
