# The simpler houses of Sunday for the rows: low, two floors, and long with two doors below the eave.
# Origin mid-base, door side towards -Y. Bases go 8 m down, for slopes.
import math,numpy as np
from parts import *
from shrug import bx,plate,nm
from stonework import *
KIND=dict(sunday_low=dict(w=5.2,d=7.0,h=2.75),sunday_tall=dict(w=5.0,d=6.0,h=5.2),sunday_long=dict(w=5.0,d=9.0,h=2.70,turn=True))
def small(name,far=False,seed=1):
    k=KIND[name]; h=Stone(seed); h.flat=far; W,D,H,S=k['w']/2,k['d']/2,k['h'],.924; A=W+.27; AP=H+.13+S*W; Y0,Y1=-D-.10,D+.10; zt=lambda d:AP-S*d; C_,S_=1/math.hypot(1,S),S/math.hypot(1,S)
    on=lambda g,d,y,q:V(g*(d+q*S_),y,zt(d)+q*C_); F=(V(0,-D,0),V(1,0,0),V(0,-1,0)); R=(V(W,0,0),V(0,1,0),V(1,0,0)); B_=(V(0,D,0),V(-1,0,0),V(0,1,0)); Q=(V(-W,0,0),V(0,-1,0),V(-1,0,0))
    def drop(o):
        for p in o['v']: p[2]-=.07*math.sin(math.pi*min(1,max(0,(p[1]-Y0)/(Y1-Y0))))*max(0,1-abs(p[0])/A)
        return o
    body=nm(h.prism([(-W,-8.),(W,-8.),(W,zt(W)-.09),(0,AP-.26),(-W,zt(W)-.09)],'y',-D,D,WALL_FAR if far else WALL),'wall')
    if far: damp_base(body)
    if not far: # large stones painted at the corners that are seen
        X,Y=(1,0,0),(0,1,0); nX,nY=(-1,0,0),(0,-1,0); T=[(N_,1,-D,1,-8.,min(H,4.9),1,None) for N_ in (X,nX)]+[(nY,0,x,s,-8.,min(H,4.9),0,None) for x,s in ((W,-1),(-W,1))]
        fields(body,T,lambda n,z:DAMP if z<0 else 'ffffff'); body['q']=lambda p:abs(abs(p[0])-W)<.002 and abs(p[1]+D)<.002
    for g in (1,-1):
        ys=(Y0,0,Y1); t=.10 if far else -.035; v=[on(g,d,y,q) for y in ys for d,q in ((0,t),(A-(0 if far else .05),t),(A-(0 if far else .05),-.10),(0,-.10))]
        for i in range(0,12,4): v[i][0]=v[i+3][0]=g*.004
        o=h.solid(v,[(0,1,2,3),(11,10,9,8)]+[(4*i+j,4*i+(j+1)%4,4*i+4+(j+1)%4,4*i+4+j) for i in range(2) for j in range(4)],[OAK]*2+['roof:#dcddda' if far else UNDER,OAK,OAKD,OAKD]*2); h._volume(o); nm(drop(o),'boards')
        if far: continue
        rows=5; E=[.06+(A-.06)*(i/rows)**.93 for i in range(rows+1)]; n=max(5,round((Y1-Y0)/(1.32 if 'turn' in k else 1.06)))
        for r,(a,b) in enumerate(zip(E,E[1:])):
            cut=[Y0-.03]+[Y0+(Y1-Y0)*(i+(.5 if r%2 else 0)+h.u(-.14,.14))/n for i in range(0 if r%2 else 1,n)]+[Y1+.03]
            for y,e in zip(cut,cut[1:]): drop(slate(h,on,g,a-(.03 if r else 0),b,y+.009,e-.009,colour(h),t=.10,j=.025,c_=C_))
        for y in (Y0+.02,Y1-.08): nm(h.prism([(g*x,z) for x,z in ((.004,AP-.27),(A-.12,zt(A-.12)-.25),(A-.08,zt(A-.08)-.03),(.004,AP-.03))],'y',y,y+.06,OAK),'verge')
        nm(h.beam((g*.93*W,Y0+.0,zt(.93*W)-.27),(g*.93*W,-D+.1,zt(.93*W)-.27),.22,.22,OAKL),'purlin')
    if not far:
        m=5; q=(Y1-Y0+.06)/m
        for i in range(m):
            y=Y0-.03+q*i; e=y+q+(.05 if i<m-1 else 0); poly=[(x,AP+z) for x,z in ((-.27,-.155),(0,.10),(.27,-.155),(.24,-.175),(-.24,-.175))]; v=[(x,y,z+.03) for x,z in poly]+[(x,e,z) for x,z in poly]; o=h.solid(v,[tuple(range(5)),tuple(range(5,10))[::-1]]+[(j,5+j,5+(j+1)%5,(j+1)%5) for j in range(5)],SLATES[i%4]); h._volume(o); o['uv']=lambda p,fn:roof_uv(p,0,C_,1 if p[0]>=0 else -1); nm(drop(o),'ridge slate')
    def window(pl,u,z,w=.9,t=1.0,back=False):
        a,b=u-w/2,u+w/2
        if back and far: return
        bx(h,pl,a,b,-.1,.02,z,z+t,PANE,'window')
        if not far:
            m=u; bx(h,pl,m-.035,m+.035,-.05,.045,z+.01,z+t-.01,OAKL,'window'); m=z+t*.52; w>.6 and bx(h,pl,a+.01,b-.01,-.05,.04,m-.035,m+.035,OAKL,'window')
        if not back and not (far and 'turn' in k and pl is F): bx(h,pl,a-.17,b+.17,-.05,.06,z+t+.003,z+t+.21,OAKL,'lintel')
        far or bx(h,pl,a-.06,b+.06,-.05,.12,z-.14,z-.004,STEPS,'sill')
    def door(pl,c,cols,w=1.15,z1=2.2):
        a,b=c-w/2,c+w/2; bx(h,pl,a,b,-.1,.02,-.1,z1,cols[0] if far else cols[2],'door')
        if not far:
            f=.07; boards(h,pl,a+f,b-f,-.05,.045,-.05,z1-f,cols,4)
            bx(h,pl,b-f-.17,b-f-.09,+.03,.09,1.0,1.20,IRONS,'iron')
        bx(h,pl,a-.17,b+.17,-.05,.075,z1+.003,z1+.24,OAKL,'lintel'); bx(h,pl,a-.10,b+.10,-.1,.5,-.5,.10,STEPS,'step')
    def chimney(x,y,z1,c=.42):
        z0=zt(abs(x)+c)-.35; nm(h.box((x-c,y-c,z0),(x+c,y+c,z1),WALL_FAR if far else 'wall:#ffffff@%.2f'%z0),'chimney'); nm(h.box((x-c-.08,y-c-.08,z1-.02),(x+c+.08,y+c+.08,z1+.16),STONES[2]),'cap')
        far or nm(h.prism([(x+.17*math.cos(t),y+.17*math.sin(t)) for t in np.arange(5)*2*math.pi/5],'z',z1+.1,z1+.55,POT),'pot')
    if name=='sunday_low':
        door(F,-.95,YELLOW); window(F,1.25,1.15,.9,.95); window(F,0,3.35,.5,.6); window(R,-.6,1.15,1.0,1.0); window(Q,0,1.15,back=True); window(B_,.3,1.15,back=True); chimney(.55,1.7,AP+.75); h.mark('bench',(1.25,-D-.36,0),0)
    elif name=='sunday_tall':
        door(F,-.85,BLUE); window(F,1.15,1.15,.8,.95); window(F,-.05,3.75,.9,1.0); window(R,0,3.65,.95,1.0); window(R,0,1.15,.95,1.0); window(Q,0,3.65,back=True); window(B_,0,3.65,back=True); chimney(-.55,1.2,AP+.75)
    else:
        door(R,-2.6,PINK); door(R,1.5,BLUE); window(R,-.6,1.15,1.0,1.0); window(R,3.5,1.15,.8,.95); window(F,0,1.15,.95,1.0); window(Q,.6,1.15,back=True); chimney(.5,-2.2,AP+.75); h.mark('tub',(W+.62,-.6,0),math.pi/2)
    if k.get('turn'): # the long side with the doors looks to -Y
        T=np.array([[0,1,0],[-1,0,0],[0,0,1.]])
        for o in h.solids: o['v']=o['v']@T.T; o['turned']=True; q=o['q']; o['q']=(lambda p,q=q:q(T.T@V(*p))) if q else None
        h.empties=[(n,T@p,y-math.pi/2) for n,p,y in h.empties]
    return h
