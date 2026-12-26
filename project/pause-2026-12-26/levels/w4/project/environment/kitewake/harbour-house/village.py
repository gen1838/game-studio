# The village houses of Doorstep from the parts of the harbour house: wide, narrow and tall, and on stilts.
# Same place, size and door as the stand-ins in kitewake/sky (pieces.json, kit.gd). Origin mid-base, front towards -Y.
import math, numpy as np
from parts import *
from hero import smooth
KIND=dict(house_small=dict(w=6.7,d=6.3,h=5.6,rise=3.35,deep=8.),house_tall=dict(w=6.7,d=6.3,h=8.4,rise=3.75,deep=8.),house_stilts=dict(w=6.3,d=5.7,h=6.,rise=2.95,deep=.8))
def planes(k): W,D=k['w']/2,k['d']/2; return dict(f=(V(0,-D,0),V(1,0,0),V(0,-1,0)),b=(V(0,D,0),V(-1,0,0),V(0,1,0)),r=(V(W,0,0),V(0,1,0),V(1,0,0)),l=(V(-W,0,0),V(0,-1,0),V(-1,0,0)))
def bx(h,pl,u0,u1,n0,n1,z0,z1,c): O,U_,N=pl; return h.box(O+U_*u0+N*n0+V(0,0,z0),O+U_*u1+N*n1+V(0,0,z1),c)
def window(h,pl,u,z,w=.95,t=1.4,shut=.5,far=False):
    a,b=u-w/2,u+w/2
    if far: 
        shut and bx(h,pl,a-shut,b+shut,-.1,.05,z,z+t,TRIM); bx(h,pl,a,b,-.1,.09,z+.05,z+t-.05,GLASS); return
    bx(h,pl,a,b,-.1,.03,z,z+t,TRIM); m=(a+b)/2
    for x0,x1 in (((a+.10,m-.04),(m+.04,b-.10)) if shut else ((a+.10,b-.10),)): bx(h,pl,x0,x1,-.05,.05,z+.10,z+t-.10,GLASS)
    if shut: bx(h,pl,a-shut-.02,a-.02,-.03,.10,z-.03,z+t+.02,TRIM); bx(h,pl,b+.02,b+shut+.02,-.03,.10,z-.03,z+t+.02,TRIM)
    bx(h,pl,a-.2,b+.2,-.05,.12,z+t+.03,z+t+.24,WOOD); bx(h,pl,a-.13,b+.13,-.05,.14,z-.20,z-.04,STONE)
def door(h,pl,u,far=False):
    if far: bx(h,pl,u-.95,u+.95,-.1,.06,-.2,2.75,STONE); bx(h,pl,u-.7,u+.7,-.1,.10,-.1,2.5,DOOR); return
    for i in range(3): bx(h,pl,u-.72+.48*i,u-.725+.48*(i+1),-.1,.04+.012*(i%2),-.1,2.46,TRIM)
    O,U_,N=pl
    for s in (-1,1):
        z=-.1
        for hh,w in ((1.35,.34),(1.17,.46)): a,b=sorted((u+s*.73,u+s*(.73+w))); j=lambda:h.u(-.025,.025); h.hull([O+U_*(q+j())+N*n+V(0,0,w_+j()) for q in (a,b) for w_ in (z,z+hh-.02) for n in (-.06,.10)],STONE); z+=hh
    bx(h,pl,u-1.12,u+1.12,-.06,.15,2.48,2.76,WOOD); bx(h,pl,u-.95,u+.95,-.1,.62,-.35,-.0,STEP)
def roof(h,k,far=False):
    W,D,H=k['w']/2,k['d']/2,k['h']; A=W+.52; S=k['rise']/(W+.1); Z=H+k['rise']+.30; top=lambda a:Z-S*(math.sqrt(a*a+.09)-.3); y0,y1=-D-.48,D+.48; n=1 if far else 6; kx,kz=S/math.hypot(1,S),1/math.hypot(1,S)
    def nor(p,fn):
        if far: return fn
        if abs(fn[1])>.7: return fn*.85+V(0,0,.25)
        g=1 if p[0]>0 else -1; a=abs(p[0]); q=V(g*kx,0,kz)
        if fn[2]<-.25 and p[2]<top(a)-.3: return -q
        t=smooth(a,0,.7); m=V(0,0,1)*(1-t)+q*t; t=smooth(a,A-.32,A); m=m*(1-t)+V(g,0,.05)*t; e=smooth(abs(p[1]),D+.05,D+.5)*(1 if p[1]>0 else -1); return m*(1-abs(e)*.6)+V(0,e*.75,0)
    def row(g,a,l,m=n):
        R=[]
        for i in range(m+1): e=i in (0,m); y=y0+(y1-y0)*i/m; w=0 if far else .05*math.sin(y*1.6+a*3+g)-.12*e; R.append(V(g*(a+(h.u(-.02,.08) if e and not far else 0)),y+(h.u(-.08,.08) if e and not far else 0),top(a)+w+l))
        return R
    def eave(g):
        if far: return [V(g*(A-.03),y,top(A)-.42) for y in (y0,y1)]
        m=14 if k['deep']<1 else 18; return [V(g*(A-.05-.05*(i%2)),y0+(y1-y0)*i/m+(h.u(-.06,.06) if 0<i<m else 0),top(A)-.34-(h.u(.13,.30) if i%2 else -h.u(0,.05))) for i in range(m+1)]
    side=lambda g:[row(g,A,0)] if far else [row(g,1.15,.02,4),row(g,2.35,.02),row(g,A-.28,.0),row(g,A,-.10,10)]
    lf,rt=side(-1)+[eave(-1)],side(1)+[eave(1)]; rows=lf[::-1]+[row(1,0,.03,1 if far else 4)]+rt; und=[]; q0=W-.1; m=lambda a:top(a)-.62
    for a in ([q0,0,-q0] if far else list(np.linspace(q0,.0,6))+list(-np.linspace(.0,q0,6))[1:]):
        g=1 if a>=0 else -1; j=0 if far else (.20 if len(und)%2 else -.03); e=lambda y:V(a+g*j*.6,y,m(abs(a))-j*.8); und.append([e(y0+.05),V(a,0,m(abs(a))),e(y1-.05)] if not far else [e(y0),e(y1)])
    h.thatch(rows,und,nor,ROOF,None if far else (lambda p:True)); return top,A,S
def rope(h,top,A,S,y):
    for g in (-1,1):
        P=[V(g*a,y+.12*g*a/A,top(a)+.055*math.hypot(1,S)) for a in (0,.7)]+[V(g*(A-.12),y+.12*g,top(A-.12)+.06),V(g*(A+.10),y+.12*g,top(A)-.22),V(g*(A+.07),y+.12*g,top(A)-.62)]; h.tube(P,.055,ROPE,3)
        c=V(g*(A+.07),y+.12*g,top(A)-.86); h.hull([c+V(0,0,.30),c-V(0,0,.24)]+[c+V(.19*math.cos(t),.19*math.sin(t),-.05) for t in np.arange(5)*2*math.pi/5],WEIGHT,None,lambda p,fn,c=c:p-c)
def chimney(h,x,y,z0,z1,far=False,k=.42):
    if far: h.box((x-k,y-k,z0),(x+k,y+k,z1),WALL); return
    P=[]; 
    for z,s in ((z0,1.12),(z1-.22,.96),(z1,.72)): P+=[(x+s*k*a,y+s*k*b,z) for a in (-1,1) for b in (-1,1)]
    h.hull(P,WALL); h.box((x-k*1.12,y-k*1.12,z1-.46),(x+k*1.12,y+k*1.12,z1-.24),STONE)
def house(name,far=False,seed=1):
    k=KIND[name]; h=House(seed); W,D,H=k['w']/2,k['d']/2,k['h']; P=planes(k); inner=H+k['rise']-.42; body=h.prism([(-W,-k['deep']),(W,-k['deep']),(W,H-.2),(0,inner),(-W,H-.2)],'y',-D,D,WALL); body['q']=lambda p:p[2]>H-.3
    if name!='house_stilts': h.box((-W-.16,-D-.16,-k['deep']),(W+.16,D+.16,-.05),STONE)
    top,A,S=roof(h,k,far); door(h,P['f'],-1.26,far)
    if name=='house_small':
        window(h,P['f'],1.42,1.25,1.15,1.35,.55,far); window(h,P['f'],0,5.15,.8,.95,0,far); window(h,P['r'],0,2.2,.95,1.4,.5,far); window(h,P['l'],.4,2.2,.95,1.4,0,far); window(h,P['b'],0,2.2,.95,1.4,0,far); chimney(h,1.25,1.4,H+1.2,H+k['rise']+.85,far); ropes=(-1.5,1.5)
        st=((-1,-1,.75,.5,3.3,3.75),(-1,-1,.45,.7,2.85,3.28),(1,-1,.7,.5,.35,.8))
    elif name=='house_tall':
        window(h,P['f'],1.42,1.2,.85,1.2,0,far); window(h,P['f'],-1.25,4.6,.95,1.4,.5,far); window(h,P['f'],1.30,4.6,.95,1.4,.5,far); window(h,P['r'],0,4.6,.95,1.4,.5,far); window(h,P['l'],0,4.6,.95,1.4,0,far); chimney(h,0,1.5,H+2.4,14.9,far,.5); ropes=(-1.7,.2)
        st=((-1,-1,.75,.5,3.3,3.75),(1,-1,.45,.65,6.4,6.85))
        h.mark('boiler',(-4.3,.6,.3)); h.mark('pipe',(-4.3,.6,3.6))
    else:
        window(h,P['f'],1.35,1.3,1.1,1.35,.52,far); window(h,P['r'],0,2.3,.95,1.4,0,far); window(h,P['l'],0,2.3,.95,1.4,0,far); chimney(h,-1.2,1.2,H+1.2,H+k['rise']+.8,far); ropes=(-1.3,1.3); st=((1,-1,.7,.5,.5,.95),(-1,-1,.5,.65,3.6,4.0))
        h.box((-4.75,-5.45,-.98),(4.75,3.05,-.52),WOODL)
        for s in (-1,1):
            h.beam((s*3.6,-4.8,-.9),(s*2.52,4.0,-10.),.42,.42,WOOD); h.box((s*3.6-.17,3.0,-1.3),(s*3.6+.17,-5.3,-.99),WOOD)
            if far: continue
            h.box((s*4.55-.09,-5.36,-.55),(s*4.55+.09,-5.18,.62),WOOD); h.box((s*4.55-.09,2.7,-.55),(s*4.55+.09,2.88,.62),WOOD); h.box((s*4.55-.08,-5.45,.50),(s*4.55+.08,2.95,.68),WOODL)
        for x0,x1 in (() if far else ((-4.46,-2.5),(-.0,4.46))): h.box((x0,-5.35,.50),(x1,-5.19,.68),WOODL)
        if not far: [h.box((x-.09,-5.36,-.55),(x+.09,-5.18,.52),WOOD) for x in (-2.58,.08)]
        h.box((-2.1,-3.62,-.54),(-.4,-2.8,-.12),STEP)
    if not far:
        for y in ropes: rope(h,top,A,S,y)
        for sx,sy,a,b,z0,z1 in st: h.corner((sx*W,sy*D,0),(-sx,0,0),(0,-sy,0),a,b,z0,z1)
        for s in (-1,1): h.beam((0,-D-.17,inner+.02),(s*(W+.12),-D-.17,H-.38),.14,.22,WOODL,up=(0,1,0))
        h.beam((0,-D+.1,inner-.02),(0,-D-.62,inner-.02),.24,.26,WOODL)
    return h
