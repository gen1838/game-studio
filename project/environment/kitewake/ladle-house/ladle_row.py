# The simpler houses of Ladle for the rows: low, two floors, and a workshop with a wide door below the eave.
# Origin mid-base, door side towards -Y. Bases go 8 m down, for slopes. Tiles as in ../shrug-house/row.py.
import math,numpy as np
from parts import *
from shrug import nm
from stonework import Stone,fields,damp_base,DAMP
OAK='paint:#806349'; OAKL='paint:#97775a'; OAKD='paint:#5e4a3a'; LIP='roof:#c79a8c'; IRONS='paint:#5a5956'; BARS='paint:#807d77'; PANE='paint:#74523f'; DARK='paint:#4a4038'
GRAN=['paint:#9a8f82','paint:#92887d','paint:#a09485','paint:#8c857d']; LEAFS=['paint:#85694f','paint:#7a604a','paint:#62493a']; TILES=['roof:#ffffff','roof:#f7ece6','roof:#fff6ea','roof:#eedcd4']
KIND=dict(ladle_low=dict(w=6.3,d=6.8,h=2.95,s=.65),ladle_tall=dict(w=5.4,d=6.0,h=5.5,s=.65),ladle_shop=dict(w=5.8,d=8.0,h=3.1,s=.62,turn=True))
def small(name,far=False,seed=1):
    import ladle # only here, because ladle reads this file
    k=KIND[name]; h=Stone(seed); h.flat=far; W,D,H,S=k['w']/2,k['d']/2,k['h'],k['s']; A=W+.34; AP=H+.22+S*W; Y0,Y1=-D-.32,D+.32; zt=lambda d:AP-S*d; C_,S_=1/math.hypot(1,S),S/math.hypot(1,S)
    on=lambda g,d,y,q:V(g*(d+q*S_),y,zt(d)+q*C_); sag=lambda y:.10*math.sin(math.pi*min(1,max(0,(y-Y0)/(Y1-Y0)))); F=(V(0,-D,0),V(1,0,0),V(0,-1,0)); R=(V(W,0,0),V(0,1,0),V(1,0,0)); B_=(V(0,D,0),V(-1,0,0),V(0,1,0)); Q=(V(-W,0,0),V(0,-1,0),V(-1,0,0))
    def drop(o):
        for p in o['v']: p[2]-=sag(p[1])*max(0,1-abs(p[0])/A)
        return o
    def bx(pl,u0,u1,n0,n1,z0,z1,c,n): O,U_,N=pl; return nm(h.box(O+U_*u0+N*n0+V(0,0,z0),O+U_*u1+N*n1+V(0,0,z1),c),n)
    def plate(pl,P,n0,n1,c,n):
        O,U_,N=pl; v=[O+U_*a+N*q+V(0,0,b) for q in (n0,n1) for a,b in P]; m=len(P); o=h.solid(v,[tuple(range(m)),tuple(range(m,2*m))[::-1]]+[(i,m+i,m+(i+1)%m,(i+1)%m) for i in range(m)],c); h._volume(o); return nm(o,n)
    # walls: five-cornered, a little lower in the middle than the boards above them
    body=nm(h.prism([(-W,-8.),(W,-8.),(W,zt(W)-.10),(0,AP-.21),(-W,zt(W)-.10)],'y',-D,D,WALL),'wall')
    if far: damp_base(body)
    else: # corner stones painted where they are seen
        T=[(N_,1,-D,1,-8.,min(H,4.9),1,None) for N_ in ((1,0,0),(-1,0,0))]+[((0,-1,0),0,x,s,-8.,min(H,4.9),0,None) for x,s in ((W,-1),(-W,1))]
        fields(body,T,lambda n,z:DAMP if z<0 else 'ffffff'); body['q']=lambda p:abs(abs(p[0])-W)<.002 and abs(p[1]+D)<.002
    # roof
    if far:
        for g in (1,-1): 
            ys=(Y0,0,Y1); v=[on(g,d,y,q) for y in ys for d,q in ((0,.12),(A+.08,.12),(A+.08,-.08),(0,-.10))]
            for i in range(0,12,4): v[i][0]=v[i+3][0]=g*.003
            o=h.solid(v,[(0,1,2,3),(11,10,9,8)]+[(4*i+j,4*i+(j+1)%4,4*i+4+(j+1)%4,4*i+4+j) for i in range(2) for j in range(4)],[OAKL]*2+['roof:#ad9792',OAKL,OAKD,OAKD]*2); h._volume(o); drop(o); o['far_uv']=ladle.FARSPOT
    else:
        n=int(round((Y1-Y0-.06)/(1.0 if k.get('turn') else .90))); pitch=(Y1-Y0-.06)/n; ys=[Y0+.03+pitch*(i+.5) for i in range(n)]; w=pitch*.44; 
        for g in (1,-1):
            rows=3 if g>0 else 2; e=(A+.12-.10)/rows # the back has longer tiles
            v=[on(g,d,y,q) for y in np.linspace(Y0+.05,Y1-.05,3) for d,q in ((0,0),(A,0),(A,-.10),(0,-.10))]
            for i in range(0,12,4): v[i][0]=v[i+3][0]=g*.004
            o=h.solid(v,[(0,1,2,3),(11,10,9,8)]+[(4*i+j,4*i+(j+1)%4,4*i+4+(j+1)%4,4*i+4+j) for i in range(2) for j in range(4)],[OAKL]*2+['paint:#5a3a2c',OAKL,OAKD,OAKD]*2); h._volume(o); nm(drop(o),'boards')
            up=V(g*S_,0,C_); down=V(g*C_,0,-S_)
            for yc in ys:
                base=lambda d:[on(g,d,yc-w,-.03),on(g,d,yc+w,-.03)]; v=base(.10); f=[];c=[]; ink=[0,0]; prev=None; lo=0
                for r in range(rows):
                    a=.10+r*e; t=TILES[int(h.r.choice(4,p=[.5,.2,.18,.12]))]; j=h.u(-.015,.015); m=len(v); v+=[on(g,a,yc-w*.58+j,.10),on(g,a,yc+w*.58+j,.10),on(g,a+e+.04,yc-w*.66+j,.17),on(g,a+e+.04,yc+w*.66+j,.17)]+base(a+e+.03); ink+=[0,0,1,1,0,0]
                    if prev: f+=[(prev,prev+1,m+1,m),(lo,prev,m),(lo+1,m+1,prev+1)]; c+=[LIP]*3
                    else: f+=[(0,m,m+1,1)]; c+=[t]
                    f+=[(m,m+1,m+3,m+2),(lo,m,m+2,m+4),(lo+1,m+5,m+3,m+1),(lo,m+4,m+5,lo+1)]; c+=[t]*3+[DARK]; prev=m+2; lo=m+4
                f+=[(prev,lo,lo+1,prev+1)]; c+=[LIP]
                def nn(p,fn,yc=yc):
                    if abs(fn@down)>.55 or fn@up<-.5: return fn
                    t=(p[1]-yc)/w; return V(0,1,0)*t*1.15+up*max(.25,1.05-abs(t)*.75)
                o=h.solid(v,f,c,nn); o['ink']=ink; h._volume(o); ladle.tiled(h,o,ys,.10,e,rows,0.,AP,C_,S_,int(h.r.integers(10-rows))); nm(drop(o),'tile')
            for y in (Y0-.03,Y1-.04): nm(h.prism([(g*x,z) for x,z in ((.004,AP-.20),(A,zt(A)-.19),(A+.03,zt(A)-.02),(.004,AP+.01))],'y',y,y+.07,OAKL),'verge')
            for d in (.52*W,.95*W): z=zt(d)-.27; nm(h.beam((g*d,-D-.24,z),(g*d,-D+.15,z),.26,.26,OAKL),'purlin')
        m=3; q=(Y1-Y0)/m
        for i in range(m):
            a=np.linspace(0,math.pi,4); P=[(Y0-.03+q*i,.25),(min(Y0+q*(i+1)+.05,Y1+.03),.215)]; v=[V(r*math.cos(t),y,AP+.02+r*math.sin(t)*.95) for y,r in P for t in a]; o=h.solid(v,[(0,1,2,3),(7,6,5,4)]+[(j,4+j,5+j,1+j) for j in range(3)]+[(0,3,7,4)],[LIP,LIP]+[TILES[i%3]]*3+[DARK],lambda p,fn:fn if abs(fn[1])>.6 or fn[2]<-.5 else V(p[0],0,p[2]-AP)); h._volume(o); ladle.tiled_ridge(h,o,Y0+q*i,Y0+q*(i+1),0.); nm(drop(o),'ridge tile')
    # openings
    def window(pl,u,z,w=.9,t=1.05,back=False):
        a,b=u-w/2,u+w/2
        if back and far: return
        bx(pl,a,b,-.1,.024,z,z+t,'paint:#7d6757' if far else PANE,'window'); O,U_,N=pl
        if not far and not back: # three-sided bars
            m=.026; T_=lambda u,z:O+U_*u+V(0,0,z); bar=lambda p,q,e: nm(h.hull([x+y for x in (p,q) for y in (e*m+N*.0,-e*m+N*.0,N*.055)],BARS),'grille')
            for x in (a+w*.33,a+w*.67) if w>.7 else (u,): bar(T_(x,z-.01),T_(x,z+t+.01),U_)
            bar(T_(a-.01,z+t*.5),T_(b+.01,z+t*.5),V(0,0,1))
        if far and k.get('turn') and pl is F: return
        bx(pl,a-.17,b+.17,-.05,.075,z+t+.003,z+t+.24,GRAN[2],'lintel')
        if not far: bx(pl,a-.17,b+.17,-.05,.10,z-.20,z-.004,GRAN[0],'sill')
        if not far and not back:
            bx(pl,a-.24,b+.24,-.12,-.0+.012,z+.04,z+t*.93,GRAN[1],'jamb')
    def door(pl,c,r=.62,zs=1.55):
        A_=lambda R,n,a0=0.:[(c+R*math.cos(t),zs+R*math.sin(t)) for t in np.linspace(a0,math.pi-a0,n)]
        if far: plate(pl,[(c-r-.32,-.1),(c+r+.32,-.1)]+A_(r+.32,4),-.1,.03,GRAN[1],'arch stone'); plate(pl,[(c-r,-.05),(c+r,-.05)]+A_(r,4),-.05,.05,LEAFS[0],'door')
        else:
            plate(pl,[(c-r,-.1),(c+r,-.1)]+A_(r,7),-.1,.02,LEAFS[2],'door')
            for i in range(5): a0,a1=math.pi*i/5+.012,math.pi*(i+1)/5-.012; q=r+.33+(.04 if i==2 else 0); plate(pl,[(c+m*math.cos(t),zs+m*math.sin(t)) for m,t in ((r+.003,a0),(q,a0),(q,a1),(r+.003,a1))],-.1,.06,GRAN[(i*3)%4],'arch stone')
            for s in (-1,1):
                for i in range(2): lo,hi=sorted((c+s*(r+.003),c+s*(r+(.30,.36)[i]))); z=[-.1,.78,zs-.008]; bx(pl,lo,hi,-.1,.06,z[i]+.008,z[i+1],GRAN[(i+(s>0))%4],'arch stone')
            q=r-.05; n=3; w=2*q/n; O,U_,N=pl
            top=lambda x:zs+math.sqrt(max(0,q*q-(x-c)**2)); us=[c-q+w*i for i in range(n+1)]; v=[O+U_*x+N*m+V(0,0,z) for m in (-.05,.04) for x in us for z in (-.05,top(x))]; m=2*(n+1) # one leaf, boards differ in colour
            f=[(2*i,2*i+2,2*i+3,2*i+1) for i in range(n)]+[(m+2*i,m+2*i+1,m+2*i+3,m+2*i+2) for i in range(n)]+[(2*i+1,2*i+3,m+2*i+3,m+2*i+1) for i in range(n)]+[(2*i,m+2*i,m+2*i+2,2*i+2) for i in range(n)]+[(0,1,m+1,m),(2*n,m+2*n,m+2*n+1,2*n+1)]
            o=h.solid(v,f,([LEAFS[i%2] for i in range(n)]*2)+[LEAFS[2]]*(2*n+2)); h._volume(o); nm(o,'door')
            for z in (.38,1.42): bx(pl,c-q+.02,c+q*.45,-.02,.062,z,z+.09,IRONS,'iron')
            bx(pl,c+q-.19,c+q-.11,-.02,.085,.95,1.17,IRONS,'iron')
        bx(pl,c-r-.15,c+r+.15,-.1,.5,-.5,.05,GRAN[1],'step')
    def chimney(x,y,z1,c=.44):
        z0=zt(abs(x))-.6; o=nm(h.hull([(x+a*q,y+b*q,z) for z,q in ((z0,c*1.1),(z1,c*.95)) for a in (-1,1) for b in (-1,1)],WALL if far else 'wall:#ffffff@%.2f'%(z0-.6)),'chimney')
        nm(h.box((x-c-.10,y-c-.10,z1-.01),(x+c+.10,y+c+.10,z1+.24),GRAN[2]),'cap')
        for pl,u in () if far else ((((V(0,y-c*.95,0),V(1,0,0),V(0,-1,0))),x),(((V(x+c*.95,0,0),V(0,1,0),V(1,0,0))),y)): bx(pl,u-.18,u+.18,-.12,.014,z1-.34,z1-.06,DARK,'chimney')
    if name=='ladle_low':
        door(F,-1.15); window(F,1.35,1.15,.9,1.0); window(F,.0,3.35,.6,.65); window(R,.2,1.15,1.05,1.0); window(Q,0,1.15,back=True); chimney(1.0,1.5,AP+1.0); h.mark('ingots',(W+.8,-1.9,0),math.pi/2)
    elif name=='ladle_tall':
        door(F,-.95); window(F,1.35,1.15,.8,.95); window(F,.1,3.75,.95,1.05); window(R,0,3.75,.95,1.05); window(R,.4,1.15,.95,1.0); chimney(-.95,1.2,AP+.95)
    else:
        door(R,-1.7,.80,1.45); window(R,1.5,1.15,1.2,1.0); window(F,0,1.15,.95,1.0); window(F,0,3.25,.6,.6); window(Q,.6,1.15,back=True); chimney(-.9,-1.6,AP+.95,.52); h.mark('crate',(W+.62,3.3,0),math.pi/2)
    if k.get('turn'): # the long side with the door looks to -Y
        T=np.array([[0,1,0],[-1,0,0],[0,0,1.]])
        for o in h.solids:
            o['v0']=o['v']; o['v']=o['v']@T.T; o['turned']=True; q=o['q']; o['q']=(lambda p,q=q:q(T.T@V(*p))) if q else None
            if callable(o['n']): o['n']=lambda p,fn,f=o['n']:T@V(*f(T.T@V(*p),T.T@V(*fn)))
        h.empties=[(n,T@p,y-math.pi/2) for n,p,y in h.empties]
    return h
