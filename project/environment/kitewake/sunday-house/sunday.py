# The dyers' house of Sunday after project/kitewake/new-designs/house-sunday-gemini.jpg.
# Z up, near front corner at (0,0,0), gable with the blue door on y=0 (house runs to x=-W), long wall on x=0 (runs to y=L).
import sys,os,math,numpy as np
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[os.path.join(HERE,'..','harbour-house'),os.path.join(HERE,'..','shrug-house')]
import parts; from parts import *
from shrug import bx,plate,nm,clean
from stonework import *
from sunday_row import KIND,small
parts.PICTURES=HERE; parts.FILES={'wall':'stone.png','roof':'slate.png','worn':parts.FILES['worn']}
W,L=5.376,13.067; XR=-W/2; ORIGIN=(XR,L/2,0.); Y0,Y1=-.075,13.205; AP,S=5.80,.924; EAVE=2.955; C_,S_=1/math.hypot(1,S),S/math.hypot(1,S); DEEP=.25
zt=lambda d:AP-S*d
GABLE='dfdce0' # the gable with the blue door lies in deep shade in the picture, deeper than the game's own shade
tint=lambda a,b:''.join('%02x'%round(int(a[i:i+2],16)*int(b[i:i+2],16)/255) for i in (0,2,4))
def drop(o,k=.08):
    for p in o['v']: p[2]-=k*math.sin(math.pi*min(1,max(0,(p[1]-Y0)/(Y1-Y0))))*max(0,1-abs(p[0]-XR)/3.)
    return o
def on(g,d,y,h): return V(XR+g*(d+h*S_),y,zt(d)+h*C_)
G_=(V(0,0,0),V(1,0,0),V(0,-1,0)); R_=(V(0,0,0),V(0,1,0),V(1,0,0)); B_=(V(0,L,0),V(1,0,0),V(0,1,0)); L_=(V(-W,0,0),V(0,1,0),V(-1,0,0))
ROWS=[.03,.24,.46,.68,.89,1.10,1.31,1.56,1.80,2.05,2.33,2.62,EAVE] # lower edges of the slate rows, measured as distance from the ridge
CH=(-2.77,-1.80,7.89,8.93) # chimney shaft
def roof(h):
    for g in (1,-1):
        st=np.linspace(Y0+.03,Y1-.03,5); v=[on(g,d,y,q) for y in st for d,q in ((0.,-.035),(EAVE-.05,-.035),(EAVE-.05,-.10),(0.,-.10))]
        for i in range(0,len(v),4): v[i][0]=v[i+3][0]=XR+g*.004
        o=h.solid(v,[(0,1,2,3),tuple(range(16,20))[::-1]]+[(4*i+j,4*i+(j+1)%4,4*i+4+(j+1)%4,4*i+4+j) for i in range(4) for j in range(4)],[OAKD]*2+[UNDER,OAKD,OAKD,OAKD]*4); h._volume(o); nm(drop(o),'boards')
        for r,(a,b) in enumerate(zip(ROWS,ROWS[1:])):
            y=Y0-.045; first=True
            while y<Y1+.03:
                w=h.u(.42,.78); w=w*h.u(.5,1.) if first else w; e=y+w; e=Y1+.045 if Y1+.045-e<.30 else e; first=False
                x=XR+g*(a+b)/2
                if not (CH[0]+.03<XR+g*a<CH[1]-.03 and CH[0]+.03<XR+g*b<CH[1]-.05 and CH[2]+.02<y and e<CH[3]-.02): drop(slate(h,on,g,a-(.03 if r else 0),b,y+.006,e-.006,colour(h),xr=XR))
                y=e
        for y in (Y0+.01,Y1-.07): nm(h.prism([(XR+g*x,z) for x,z in ((.004,AP-.27),(2.83,zt(2.83)-.25),(2.87,zt(2.87)-.03),(.004,AP-.03))],'y',y,y+.06,OAK),'verge')
        nm(h.box((XR+g*(EAVE-.13),Y0+.08,zt(EAVE)-.09),(XR+g*(EAVE-.055),Y1-.08,zt(EAVE)+.03),OAK),'eave board')
    n=24; q=(Y1-Y0-.06)/n
    for i in range(n): # ridge slates: bent, each over the next
        y=Y0+.105+q*i; e=y+q+(.05 if i<n-1 else 0)
        if y>CH[2]-.02 and e<CH[3]+.02: continue
        P=[(k*s*C_,AP+z-k*S_*.98) for s,k,z in ((-1,.33,.075),(0,0.,.085),(1,.33,.075))]; low=[(k*s*C_,AP+z-k*S_*.98) for s,k,z in ((1,.33,.03),(0,0.,.03),(-1,.33,.03))]
        poly=P+low; v=[(XR+x,y,z+.028) for x,z in poly]+[(XR+x,e,z) for x,z in poly]; o=h.solid(v,[(0,1,4,5),(1,2,3,4),(6,11,10,7),(7,10,9,8)]+[(k,6+k,6+(k+1)%6,(k+1)%6) for k in range(6)],colour(h)); h._volume(o); o['uv']=lambda p,fn:roof_uv(p,XR,C_,1 if p[0]>=XR else -1); nm(drop(o),'ridge slate')
    for ya,yb,s in ((-.115,.25,7),(L-.10,Y1-.08,5)):
        for g,d in ((1,0.),(1,1.27),(1,2.44),(-1,1.09),(-1,2.44)): z=zt(d)-.10*1.36-.13-(.06 if d==0 else 0); o=h.beam((XR+g*d,ya,z),(XR+g*d,yb,z),.22,.22,OAK,sides=s); o['c'][:2]=[OAKL]*2; nm(o,'purlin')
def lintel(h,pl,a,b,z0,z1):
    k=h.u(-.012,.012); o=plate(h,pl,[(a,z0+k),(b,z0-k),(b+.01,z1-k),(a-.01,z1+k)],-.10,.045,'worn:#ffffff' if pl[2][1]>=0 else 'worn:#eff0ee','lintel'); O,U_,N=pl; x,y=BEAMS[int(h.r.integers(3))] # grain painted in worn.png
    o['field']=lambda p,fn:((x+min(BW-.02,max(.02,(V(*p)-O)@U_-a+.03))*SCALE)/4,(y+min(BH-.02,max(.02,p[2]-z0+.02))*SCALE)/4)
def opening(h,pl,a,b,z0,z1,cuts): O,U_,N=pl; cuts.append(h.box(O+U_*a-N*DEEP+V(0,0,z0),O+U_*b+N*.3+V(0,0,z1),WALL))
def window(h,pl,a,b,z0,z1,cuts,lint,sill=None,grid=(2,2)):
    opening(h,pl,a,b,z0,z1,cuts); w=.075; n=-DEEP; nx,nz=grid
    bx(h,pl,a-.03,b+.03,n-.05,n+.055,z0-.03,z1+.03,OAKL,'window'); bx(h,pl,a+w,b-w,n,n+.063,z0+w,z1-w,PANE,'window')
    for i in range(1,nx): u=a+(b-a)*i/nx; bx(h,pl,u-.032,u+.032,n+.02,n+.080,z0+.04,z1-.04,OAKL,'window')
    for i in range(1,nz): u=z0+(z1-z0)*i/nz; bx(h,pl,a+.04,b-.04,n+.02,n+.075,u-.032,u+.032,OAKL,'window')
    lintel(h,pl,*lint)
    if sill: a,b,z,t=sill; k=h.u(-.01,.01); plate(h,pl,[(a,z+k),(b,z-k),(b,t),(a,t)],-.10,.10,STEPS,'sill')
def door(h,pl,a,b,z0,z1,cuts,lint,cols,side,which):
    """planks behind a deep opening, painted frame, ring handle. side: +1 handle on the far side along the wall"""
    opening(h,pl,a,b,z0-.02,z1,cuts); n=-DEEP; c0,c1,c2=cols; f=.075
    for u0,u1 in ((a-.02,a+f),(b-f,b+.02)): bx(h,pl,u0,u1,n-.05,n+.09,z0-.04,z1+.02,c2,'door')
    bx(h,pl,a-.02,b+.02,n-.05,n+.085,z1-f,z1+.02,c2,'door'); w=b-a-2*f; O,U_,N=pl; x,y=DOORS[which]
    o=bx(h,pl,a+f+.002,b-f-.002,n-.05,n+.035,z0-.03,z1-f+.01,'worn:#ffffff','door') # boards, grain and worn paint are painted
    o['field']=lambda p,fn:((x+min(.985,max(.015,((V(*p)-O)@U_-a-f)/w))*1.20*SCALE)/4,(y+min(2.18,max(.01,p[2]-z0))*SCALE)/4)
    u=b-f-.13 if side>0 else a+f+.13; z=z0+1.02; bx(h,pl,u-.035,u+.035,n+.02,n+.075,z,z+.16,IRONS,'iron'); O,U_,N=pl
    o=h.tube([O+U_*(u+.05*math.sin(t))+N*(n+.085)+V(0,0,z-.02-.075*math.cos(t)) for t in np.linspace(0,2*math.pi,7)],.018,IRONS,3); nm(o,'iron'); lintel(h,pl,*lint)
def house():
    h=Stone(12); roof(h); cuts=[]
    body=nm(h.prism([(-W,-2.),(0,-2.),(0,zt(W/2)-.10),(XR,AP-.10),(-W,zt(W/2)-.10)],'y',0,L,WALL),'wall'); body['q']=lambda p:p[2]>zt(abs(p[0]-XR))-.3
    window(h,G_,-4.24,-3.43,1.74,2.585,cuts,(-4.39,-3.24,2.59,2.79)); window(h,G_,-2.86,-2.30,3.70,4.35,cuts,(-3.04,-2.14,4.355,4.52),(-3.06,-2.16,3.56,3.69),(1,1))
    window(h,R_,1.26,2.33,1.285,2.315,cuts,(1.06,2.52,2.32,2.545),(1.20,2.46,1.145,1.275)); window(h,R_,10.92,12.0,1.325,2.32,cuts,(10.77,12.12,2.325,2.555),(10.90,12.15,1.19,1.315))
    door(h,G_,-2.31,-.98,.12,2.36,cuts,(-2.50,-.76,2.365,2.62),BLUE,-1,0); door(h,R_,5.03,6.45,.12,2.335,cuts,(4.77,6.67,2.34,2.57),YELLOW,1,1); door(h,R_,8.76,10.19,.12,2.335,cuts,(8.50,10.43,2.34,2.57),PINK,1,2)
    # sides that the picture does not show
    window(h,L_,3.1,4.1,1.3,2.3,cuts,(2.92,4.28,2.305,2.53),(3.02,4.18,1.16,1.29)); window(h,L_,8.6,9.6,1.3,2.3,cuts,(8.42,9.78,2.305,2.53),(8.52,9.68,1.16,1.29)); window(h,B_,-2.97,-2.41,3.70,4.35,cuts,(-3.15,-2.23,4.355,4.52),(-3.17,-2.21,3.56,3.69),(1,1))
    h.carve(body,cuts); nm(body,'wall'); clean(body)
    for P in ([(-2.2,.2),(-2.16,-.36),(-.80,-.50),(-.84,.2)],): nm(h.hull([(x,y,z) for x,y in P for z in (-.3,.12)],STEPS),'step')
    for a,b in ((4.98,6.42),(8.70,10.12)): nm(h.hull([(x,y+h.u(-.02,.02),z) for x,y in ((-.2,a),(.50,a-.10),(.47,b+.06),(-.2,b)) for z in (-.3,.12)],STEPS),'step')
    # larger stones at the corners and beside the openings
    X,Y=(1,0,0),(0,1,0); nX,nY=(-1,0,0),(0,-1,0); R=[]
    for x,N,s in ((0.,X,-1),(-W,nX,1)):
        for y,M,t in ((0.,nY,1),(L,Y,-1)): R+=[(M,0,x,s,-2.,2.80,0,None),(N,1,y,t,-2.,2.80,1,None)]
    def sides(N,ax,a,b,z0,z1): # the wall beside an opening, and the inner side of the opening
        for e,s in ((a,-1),(b,1)):
            if e is not None: M=[0,0,0]; M[ax]=-s; q=-s*e; R.extend([(N,ax,e,s,z0,z1,0,None),(tuple(M),1-ax,0.,1 if ax==0 else -1,z0,z1,1,q)])
    sides(nY,0,-2.31,None,.10,2.36); sides(X,1,5.03,6.45,.10,2.335); sides(X,1,8.76,10.19,.10,2.335); sides(X,1,1.26,2.33,1.285,2.315); sides(nY,0,-4.24,-3.43,1.74,2.585)
    fields(body,R,lambda n,z:tint(GABLE if n[1]<-.9 else 'ffffff',DAMP if z<0 else 'ffffff')); q0=body['q']; body['q']=lambda p:q0(p) or min(abs(p[0]),abs(p[0]+W))<.002 and min(abs(p[1]),abs(p[1]-L))<.002 # no line on the corners: the stones go round
    chimney(h); pipes(h); marks(h); return h
def chimney(h):
    x0,x1,y0,y1=CH; xm,ym=(x0+x1)/2,(y0+y1)/2; k=.02; o=nm(h.box((x0,y0,4.75),(x1,y1,6.37),'wall:#ffffff@3.3'),'chimney'); o['c']=['wall:#%s@3.3'%GABLE if o['v'][q].mean(0)[1]<y0+.01 else c for q,c in zip(o['f'],o['c'])]
    nm(h.hull([(x0-.0,y0-.05,z) for z in (4.9,)]+[(x1+a,y,z) for a,z in ((.09,4.80),(.09,zt(x1+.09-XR)+.13),(-.05,zt(x1-XR)+.27)) for y in (y0-.05,y1+.05)]+[(x1-.12,y,4.8) for y in (y0-.05,y1+.05)],FOOT),'flashing')
    nm(h.box((x0-.075,y0-.075,6.36),(x1+.075,y1+.075,6.50),STONES[2]),'cap'); nm(h.box((x0-.01,y0-.01,6.495),(x1+.01,y1+.01,6.68),STONES[0]),'cap')
    R=[(.215,6.66),(.185,6.98),(.21,7.0),(.21,7.07),(.14,7.07),(.13,6.90)]; m=8; c=(xm+.05,ym-.12); v=[(c[0]+r*math.cos(t),c[1]+r*math.sin(t),z) for r,z in R for t in np.arange(m)*2*math.pi/m]; n=len(R)
    o=h.solid(v,[tuple(range(m))[::-1],tuple(range((n-1)*m,n*m))]+[(i*m+j,i*m+(j+1)%m,i*m+m+(j+1)%m,i*m+m+j) for i in range(n-1) for j in range(m)],[POT,IRONS]+[POT]*((n-2)*m)+[IRONS]*m,lambda p,fn:fn if abs(fn[2])>.6 else V(p[0]-c[0],p[1]-c[1],0)*(1 if fn@V(p[0]-c[0],p[1]-c[1],0)>0 else -1)); nm(o,'pot')
def bend(P,r,n=2):
    out=[V(*P[0])]
    for a,b,c in zip(P,P[1:],P[2:]):
        a,b,c=V(*a),V(*b),V(*c); u=(a-b)/np.linalg.norm(a-b); w=(c-b)/np.linalg.norm(c-b)
        for t in np.linspace(0,1,n+1): out.append(b+u*r*(1-t)**2+w*r*t**2)
    return out+[V(*P[-1])]
def pipes(h):
    for x,ya,yb in ((.36,-.28,13.33),(-W-.36,-.12,13.1)):
        nm(h.tube([(x,ya,3.02),(x,yb,3.02)],.078,GUTTER,7),'gutter')
        for y in ((.95,1.95,3.6,5.2,6.9,8.6,10.2,11.8) if x>0 else (3.,6.,9.)): ring(h,(x,y,3.02),(0,1,0),.083,.05)
    # brown pipe from the gutter, in front of the white one
    x=.215; nm(h.tube(bend([(.33,.44,2.98),(x,.43,2.68),(x,.26,2.52),(x,.245,.93),(x,.49,.55),(x,.49,.18)],.10),.062,BROWN,6),'down pipe'); nm(h.tube([(x,.49,.20),(x,.49,-.15)],.055,LIME,6),'down pipe')
    for z,y in ((2.40,.26),(1.04,.247),(.46,.49)): ring(h,(x,y,z),(0,0,1),.080)
    # white limed pipe: out of the ground at the gable, round the corner, up and into the wall
    q=.092; nm(h.tube(bend([(-.47,-q,-.15),(-.47,-q,.76),(-.32,-q,.66),(-.22,-q,.56),(q,-q,.57),(q,2.95,.735),(q,2.95,1.13),(-.10,2.95,1.13)],.085),.055,LIME,6),'white pipe')
    ring(h,(-.47,-q,.30),(0,0,1),.072)
    for y in (.10,1.30,2.34): ring(h,(q,y,.57+(y+q)/(2.95+q)*.165),(0,1,.055),.072)
    ring(h,(q,2.95,.88),(0,0,1),.072); ring(h,(.012,2.95,1.13),(1,0,0),.088,.05,8,LIME) # the end goes into the wall through a collar
MARKS=[ # name, place, turn (degrees), size (along, out from the wall, up), what is drawn there
 ('bench',(-3.65,-.36,0),0,(2.0,.5,.55),'plain bench of thick boards'),
 ('step_box',(.86,.95,0),90,(1.2,.95,.50),'wooden box with two steps; the lower one .26 high, away from the wall'),
 ('tub_1',(.68,3.45,0),90,(.95,.95,.56),'half barrel with two iron bands, weeds inside'),
 ('tub_2',(4.6,-1.0,0),0,(.95,.95,.51),'the same, further from the house'),
 ('bed',(4.57,2.2,0),90,(3.0,2.0,.30),'the one tidy vegetable bed, boards and posts: cabbages, leaf plants, four canes with tomatoes 1.1 high'),
 ('poles_1',(-1.94,-2.34,0),-8,(3.75,.9,2.2),'drying frame: two posts with cross arms and struts, two long poles'),
 ('poles_2',(3.55,8.1,0),-16,(2.2,.5,2.4),'drying frame: two posts, one pole, one strut'),
 ('fence_1',(-5.65,-.97,0),90,(1.6,.15,.85),'two posts, one rail'),
 ('fence_2',(.32,13.4,0),-41,(1.6,.15,.70),'two posts, two rails'),
 ('boards',(0,10.95,0),90,(.6,.40,.95),'three boards leaning on the wall below the far window'),
 ('smoke',((CH[0]+CH[1])/2+.05,(CH[2]+CH[3])/2-.12,7.07),0,(.28,.28,0),'mouth of the chimney pot')]
def marks(h):
    for n,p,t,_,_ in MARKS: h.mark(n,p,math.radians(t))
def house_far():
    h=Stone(3); h.flat=True; ys=(Y0-.04,L/2,Y1+.04); h.prism([(-W,-2.),(0,-2.),(0,zt(W/2)),(XR,AP-.15),(-W,zt(W/2))],'y',0,L,WALL_FAR); w=h.solids[-1]; w['c']=['wall:#'+GABLE if w['v'][q][:,1].max()<.01 else c for q,c in zip(w['f'],w['c'])]; damp_base(w)
    v=[(XR+x,y,zt(abs(x))+q-(.08*(1-abs(x)/3) if y==ys[1] else 0)) for y in ys for x,q in ((EAVE,.09),(0,.12),(-EAVE,.09),(-EAVE,-.10),(0,-.1),(EAVE,-.10))]; F=[(0,1,2,3,4,5),tuple(range(12,18))[::-1]]+[(6*i+j,6*i+(j+1)%6,6*i+6+(j+1)%6,6*i+6+j) for i in range(2) for j in range(6)]; o=h.solid(v,F,[OAK]*2+['roof:#dfe0dc','roof:#dfe0dc',OAK,OAKD,OAKD,OAK]*2); h._volume(o)
    x0,x1,y0,y1=CH; h.box((x0,y0,4.7),(x1,y1,6.4),WALL_FAR); h.box((x0-.07,y0-.07,6.36),(x1+.07,y1+.07,6.67),STONES[2]); h.prism([((x0+x1)/2+.05+.2*math.cos(t),(y0+y1)/2-.12+.2*math.sin(t)) for t in np.arange(6)*math.pi/3],'z',6.6,7.07,POT)
    for pl,a,b,z0,z1,c in ((G_,-2.31,-.98,-.1,2.36,BLUE[0]),(R_,5.03,6.45,-.1,2.335,YELLOW[0]),(R_,8.76,10.19,-.1,2.335,PINK[0]),(G_,-4.24,-3.43,1.74,2.585,PANE),(G_,-2.86,-2.30,3.7,4.35,PANE),(R_,1.26,2.33,1.285,2.315,PANE),(R_,10.92,12.,1.325,2.32,PANE),(L_,3.1,4.1,1.3,2.3,PANE),(L_,8.6,9.6,1.3,2.3,PANE),(B_,-2.97,-2.41,3.7,4.35,PANE)): bx(h,pl,a,b,-.1,.02,z0,z1,c); bx(h,pl,a-.17,b+.2,-.1,.05,z1,z1+.22,OAKL)
    for x in (.36,-W-.36): h.box((x-.075,Y0-.1,2.95),(x+.075,Y1+.1,3.09),GUTTER)
    for lo,hi in (((.15,.19,0.),(.27,.31,2.9)),): h.box(lo,hi,BROWN)
    h.box((.04,-.14,.52),(.15,3.0,.70),LIME); h.box((-.53,-.15,0),(-.41,-.04,.75),LIME); h.box((-.5,-.15,.52),(.15,-.04,.63),LIME); h.box((.04,2.89,.6),(.15,3.0,1.18),LIME)
    h.box((-2.2,-.45,-.3),(-.82,.1,.12),STEPS); h.box((-.1,4.9,-.3),(.5,6.45,.12),STEPS); h.box((-.1,8.62,-.3),(.5,10.15,.12),STEPS); return h
J=lambda a,*b:{tuple(sorted((a,q))) for q in b}
JOINED=(J('boards','verge','eave board','purlin','wall','chimney','flashing','ridge slate')|J('ridge slate','slate','ridge slate','chimney','verge')|J('slate','chimney','flashing','verge')|J('chimney','flashing','cap','wall')|J('flashing','wall')|J('cap','cap','pot')|J('purlin','wall','verge')
 |J('window','window','wall','lintel','sill')|J('door','door','wall','lintel','step','iron')|J('iron','iron')|J('lintel','wall','iron')|J('sill','wall')|J('step','wall')|J('clip','wall','gutter','down pipe','white pipe')|J('gutter','down pipe')|J('down pipe','down pipe')|J('white pipe','wall')|J('verge','wall'))
BUILD=dict(sunday_house=(house,house_far,ORIGIN)); BUILD.update({k:(lambda k=k,i=i:small(k,False,30+i),lambda k=k:small(k,True),(0,0,0)) for i,k in enumerate(KIND)})
