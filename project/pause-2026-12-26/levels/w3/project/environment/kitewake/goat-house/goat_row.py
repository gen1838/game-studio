# The simpler houses of Mind the Goat for the rows, all on stilts: low, two floors, and a wool store with a wide door below the eave.
# Origin mid-base on the ground, door side towards -Y. Stilts go 8 m down, for slopes. Parts and pictures from wood.py and pictures.py.
import math,numpy as np
from parts import *
from wood import *
KIND=dict(goat_low=dict(w=4.4,d=5.0,f=1.3,h=(1.5,),s=.86),goat_tall=dict(w=4.2,d=4.6,f=1.1,h=(1.45,1.7),s=.90),goat_store=dict(w=4.6,d=6.2,f=1.3,h=(1.6,),s=.80,turn=True))
SHADE=((.93,.95,.95),(.93,.95,.95))
def small(name,far=False,seed=1):
    k=KIND[name]; h=Wood(seed); h.flat=far; W,D,F,S=k['w']/2,k['d']/2,k['f'],k['s']; t=k.get('turn'); E=W+.36; w,d=W-.05,D-.05; zs=[F+.95]
    for q in k['h']: zs.append(zs[-1]+q)
    top=zs[-1]; ap=top+.10+S*W; R=Roof(h,0.,ap,S,E,-D-.26,D+.26,[E*q for q in (.36,.68,1.)],.10)
    FR=(V(0,-d,0),V(1,0,0),V(0,-1,0)); SI=(V(w,0,0),V(0,1,0),V(1,0,0)); BK=(V(0,d,0),V(1,0,0),V(0,1,0)); LE=(V(-w,0,0),V(0,1,0),V(-1,0,0))
    o=nm(h.box((-W,-D,F),(W,D,F+.95),STONE_),'stones'); o['z0']=F-.02
    for z0,z1 in zip(zs,zs[1:]): o=nm(h.box((-w,-d,z0-.02),(w,d,z1),BOARD),'wall'); o['z0']=z0-1.0
    zr=lambda x:ap-S*abs(x)-.12 # gables
    for y,q in ((-d,1),(d,-1)):
        X=(-w,-.9,.0,.9,w) if not far else (-w,0,w); m=len(X); v=[(x,yy,z) for yy in (y,y+q*.12) for z in (0,1) for x in X]; v=[(x,yy,top-.02 if z==0 else zr(x)-R.sag(yy)*(1-abs(x)/E)) for x,yy,z in v]; n=2*m
        f=[(i,i+1,m+1+i,m+i) for i in range(m-1)]; fs=f+[tuple(a+n for a in p[::-1]) for p in f]+[(i+1,i,i+n,i+1+n) for i in range(m-1)]+[(m+i,m+1+i,m+1+i+n,m+i+n) for i in range(m-1)]+[(0,m,m+n,n),(2*m-1,m-1,m-1+n,2*m-1+n)]
        o=h.solid(v,fs,['wall:#ffffff@v%.3f'%(X[i]+1.3-.02) for i in range(m-1)]*2+[OAK]*(2*m)); h._volume(o); nm(o,'gable')
    # roof
    if far:
        v=[(x,y,R.z(abs(x))+q-R.sag(y)*(1-abs(x)/E)) for y in (R.y0,0,R.y1) for x,q in ((E+.03,.09),(0,.20),(-E-.03,.09),(-E-.03,-.08),(0,-.08),(E+.03,-.08))]
        o=h.solid(v,[tuple(range(6)),tuple(range(12,18))[::-1]]+[(6*i+j,6*i+(j+1)%6,6*i+6+(j+1)%6,6*i+6+j) for i in range(2) for j in range(6)],[OAK]*2+['roof:#e8e4de','roof:#e8e4de',OAK,DARKW,DARKW,OAK]*2); h._volume(o)
    else:
        R.boards(parts=2,th=.09); R.shingles(w=(.62,1.0),long=.10,tones=('ffffff','f6f0ea')); R.pole(R.y0-.05,R.y1+.05,2,((-.15,-.12),(-.10,.15),(.10,.15),(.15,-.12)))
        for g in (1,-1):
            for y0,y1 in ((R.y0-.02,R.y0+.06),(R.y1-.06,R.y1+.02)):
                v=[R.on(g,q,y,b) for y in (y0,y1) for q,b in ((.03,-.01),(E-.02,-.01),(E-.04,-.17),(.03,-.17))]
                for i in (0,3,4,7): v[i][0]=g*.004
                o=h.solid(v,[(0,1,2,3),(7,6,5,4)]+[(j,4+j,4+(j+1)%4,(j+1)%4) for j in range(4)],OAK); h._volume(o); o['ax']=V(g*R.c,0,-R.n); nm(R.drop(o),'verge')
    # frame
    for x in (-W,W-.26) if not far else ():
        for y in ((-D-.02,-D+.24),(D-.24,D+.02)): h.B(x-.02*(x<0),x+.26+.02*(x>0),*y,F+.90,top-.02,'post')
    for q in (-1,1): h.B(-W-.08,W+.08,*sorted((q*(D+.08),q*(D-.14))),top-.06,top+.12,'tie')
    if len(zs)>2: h.B(-w-.03,w+.03,-d-.03,d+.03,zs[1]-.08,zs[1]+.08,'tie',BOARD)['z0']=zs[1]-1.12
    # openings
    def win(pl,u,z,a=.62,b=.66,plain=False):
        if plain and far: return
        l,r=u-a/2,u+a/2
        if plain or far: O,U_,N=pl; b_=lambda u0,u1,n1,z0,z1,n,c:(lambda A,B:h.B(*sorted((A[0],B[0])),*sorted((A[1],B[1])),z0,z1,n,c))(O+U_*u0-N*.05,O+U_*u1+N*n1); b_(l,r,.012 if not far else .05,z,z+b,'pane',PANE); far or b_(l-.18,r+.18,.09,z+b,z+b+.15,'frame',OAK)
        else: framed(h,pl,l,r,z,z+b,(l-.24,r+.24,z+b+.03,z+b+.18),(l-.24,r+.24,z-.16,z-.03),l-.17,r+.17,cross=False)
    def door(pl,u,a,z1):
        O,U_,N=pl; b_=lambda u0,u1,n0,n1,z0,z1,n,c=OAK:(lambda A,B:h.B(*sorted((A[0],B[0])),*sorted((A[1],B[1])),z0,z1,n,c))(O+U_*u0+N*n0,O+U_*u1+N*n1); l,r=u-a/2,u+a/2
        b_(l,r,-.06,.075,F-.02,z1,'door','wall:#e2dbd6@v%.2f'%(l+(0 if pl is SI else 1.3)-.02)); b_(l-.2,r+.2,-.05,.15,z1,z1+.18,'frame')
        if far: return
        b_(l-.17,l,-.05,.12,F-.02,z1,'frame'); b_(r,r+.17,-.05,.12,F-.02,z1,'frame')
        for z in (F+.4,z1-.4): b_(l+.03,l+a*.75,.06,.095,z-.05,z+.05,'iron',IRONS)
    pl,u=(SI,-1.2) if t else (FR,-.75); a,z1=(1.7,F+2.15) if t else (.95,F+1.98); door(pl,u,a,z1)
    if t: win(SI,1.6,F+1.30); win(FR,.0,F+1.3); win(BK,0,F+1.3,plain=True); win(LE,-1.2,F+1.3,plain=True); win(LE,1.4,F+1.3,plain=True)
    else: win(FR,1.0,F+1.25); win(SI,.2,F+1.25); win(BK,.6,F+1.25,plain=True); win(LE,0,F+1.25,plain=True)
    if len(zs)>2: win(FR,0.,zs[1]+.55); win(SI,.2,zs[1]+.55); win(LE,0,zs[1]+.55,plain=True); win(BK,-.4,zs[1]+.55,plain=True)
    elif not far: win(FR,0,top+.42,a=.34,b=.40,plain=True)
    # floor on stilts, landing and steps before the door
    h.B(-W-.10,W+.10,-D-.10,D+.10,F-.24,F+.01,'beam'); G=(-W+.12,W-.12); Y=(-D+.12,D-.12) if not t else (-D+.12,0,D-.12)
    for x in G:
        for y in Y: h.T((x,y,-8.),(x,y,F-.20),.32,.32,'stilt',up=(0,1,0))
    if not far:
        for x,y,dx,dy in ((G[0],Y[0],1,0),(G[1],Y[0],-1,0),(G[1],Y[0],0,1),(G[1],Y[-1],0,-1)): e=V(dx,dy,0); h.T(V(x,y,F-.95)+e*.08,V(x,y,F-.16)+e*.9,.12,.15,'strut')
    O,U_,N=pl; q=.10+(D-d if not t else W-w); l=u-max(a/2+.15,.6); r=u+max(a/2+.15,.6); A=O+U_*l+N*(q-.05); B=O+U_*r+N*(q+.75); h.B(*sorted((A[0],B[0])),*sorted((A[1],B[1])),F-.16,F-.015,'landing') if not far else 0
    if not far:
        for s in (l+.12,r-.12): h.T(O+U_*s+N*(q+.70)+V(0,0,F-.06),O+U_*s+N*(q+1.55)+V(0,0,-.45),.09,.20,'step',up=N)
        for i in range(4): z=F-.27-i*.30; x=q+.70+(F-.06-z)/(F+.39)*.85; h.T(O+U_*(l+.10)+N*x+V(0,0,z),O+U_*(r-.10)+N*x+V(0,0,z),.24,.05,'step')
    if far: far_tones(h)
    if t:
        T=np.array([[0,1,0],[-1,0,0],[0,0,1.]])
        for o in h.solids:
            o['v0']=o['v']; o['v']=o['v']@T.T; o['turned']=True; z=o['q']; o['q']=(lambda p,z=z:z(T.T@V(*p))) if z else None
            if callable(o['n']): o['n']=lambda p,fn,f=o['n']:T@V(*f(T.T@V(*p),T.T@V(*fn)))
    h.empties=[]; return h
