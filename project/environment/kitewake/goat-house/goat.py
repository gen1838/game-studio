# The house on stilts of Mind the Goat after project/kitewake/new-designs/house-mindthegoat-gemini.jpg.
# Z up, 0 = top of the deck. Near corner of the stone foot at (0,0,0), gable on y=0 (house to x=-W), door side x=0 (to y=L), deck beyond it to x=D.
import os,math,numpy as np
import parts; from parts import *
from wood import *
W,L,H=3.868,5.637,1.0; XR=-W/2; R_,S=4.484,.907; E=W/2+.385; Y0,Y1=-.23,L+.31; D=2.16; P,L2=-.62,4.85; G0=-2.85; FOOT=G0-2.; ORIGIN=(-1.0,L/2,G0)
parts.PICTURES=os.path.dirname(os.path.abspath(__file__)); parts.FILES={'wall':'timber.png','roof':'shingle.png'}
GABLE=((.845,.90,.91),(.775,.82,.82)) # deeper shade on the front gable, as drawn
XA,XB,YA,YB=-3.63,-.04,.05,5.44 # board walls
FG=(V(0,YA,0),V(1,0,0),V(0,-1,0)); FD=(V(XB,0,0),V(0,1,0),V(1,0,0)); FB=(V(0,YB,0),V(1,0,0),V(0,1,0)); FL=(V(XA,0,0),V(0,1,0),V(-1,0,0))
ENDS=(.69,1.24,1.79,E); DOOR=(1.17,2.31)
def walls(h,far=False):
    a,b=DOOR[0]-.10,DOOR[1]+.10; o=h.prism([(-W,0),(0,0),(0,a),(-.25,a),(-.25,b),(0,b),(0,L),(-W,L)],'z',-.04,H,STONE_) if not far else h.box((-W,0,-.04),(0,L,H),STONE_); nm(o,'stones')
    o=h.box((XA,YA,H-.05),(XB,YB,2.62),BOARD); nm(o,'wall')
    zr=lambda x:R_-S*abs(x-XR)-.16
    for y,g in ((YA+.0,0),(YB-.12,1)): # upper gable, standing boards in three fields, because the picture is 1.75 m wide
        X=[XA,-2.75,XR,-1.10,XB]; v=[]; 
        for q in (y,y+.12): v+=[(x,q,2.60) for x in X]+[(x,q,zr(x)-R.sag(q)*max(0,1-abs(x-XR)/E)) for x in X]
        f=[(i,i+1,6+i,5+i) for i in range(4)]; n=10; tags=['@v%.3f'%(max(X[i],-9)+1.3-(0,.88-0,.0,.75)[i]) for i in range(4)]
        fs=f+[tuple(k+n for k in q[::-1]) for q in f]+[(i+1,i,i+n,i+1+n) for i in range(4)]+[(5+i,6+i,6+i+n,5+i+n) for i in range(4)]+[(0,5,5+n,n),(9,4,4+n,9+n)]
        o=h.solid(v,fs,['wall:#ffffff'+t for t in tags]*2+[OAK]*10); h._volume(o); nm(o,'gable')
def frame(h):
    for x0,x1 in ((-3.70,-3.35),(-.26,.02)):
        for y0,y1 in ((-.02,.28),(5.16,5.50)): h.B(x0,x1,y0,y1,H-.04,2.56,'post')
    for y,q in ((-.02,-1),(5.50,1)): h.B(-3.71,.07,*sorted((y+q*.10,y-q*.18)),2.53,2.74,'tie')
    for (u0,u1),y in (((-3.36,-2.72),.045),((-.25,-.76),.045),((-3.36,-2.72),5.445),((-.25,-.76),5.445)): h.T((u0-.1*np.sign(u1-u0),y,1.90),(u1+.1*np.sign(u1-u0),y,2.64),.09,.15,'brace')
    for x in (-.065,-3.62):
        for u0,u1 in ((.27,.76),(5.17,4.68)): s_=np.sign(u1-u0); h.T((x,u0-.1*s_,1.86),(x,u1+.12*s_,2.55),.09,.15,'brace',up=(0,0,1))
    framed(h,FG,-2.07,-1.43,1.34,2.00,(-2.38,-1.10,2.04,2.20),(-2.38,-1.10,1.17,1.31),-2.31,-1.19)
    framed(h,FG,-1.86,-1.55,3.15,3.54,(-2.05,-1.31,3.545,3.68),(-2.07,-1.30,3.01,3.145),-2.00,-1.39,cross=False)
    framed(h,FD,3.56,4.18,1.34,1.99,(3.21,4.52,2.01,2.17),(3.22,4.53,1.14,1.31),3.32,4.44)
    framed(h,FB,-2.3,-1.6,1.40,2.0,(-2.6,-1.3,2.04,2.20),(-2.6,-1.3,1.22,1.36),-2.5,-1.4); framed(h,FL,2.4,3.1,1.40,2.0,(2.1,3.4,2.04,2.20),(2.1,3.4,1.22,1.36),2.2,3.3)
def door(h,far=False):
    a,b=DOOR; o=h.box((-.14,a-.01,.0),(-.02 if far else -.03,b+.01,2.03),'wall:#d6cabf@v%.3f'%(a-.03)); nm(o,'door')
    h.B(-.10,.06,a-.20,a,-.01,2.04,'frame'); h.B(-.10,.06,b,b+.21,-.01,2.04,'frame'); h.B(-.10,.11,.88,2.66,2.02,2.21,'frame',tone(OAK,.84))
    if far: return
    for z in (.36,1.61): nm(h.hull([(x,y,z+q) for x in (-.05,.005) for y,q in ((a+.02,-.065),(a+.02,.065),(a+.84,.06),(a+.84,-.06),(a+.875,0))],IRONS),'iron')
    y=b-.17; nm(h.hull([(x,y+u,.93+q) for x in (-.05,.0) for u,q in ((0,.25),(.07,.1),(.06,-.16),(-.06,-.16),(-.07,.1))],IRONS),'iron'); h.tube([(.03,y+.085*math.sin(t),.93-.125*math.cos(t)) for t in np.linspace(0,2*math.pi,9)],.017,IRONS,3); nm(h.solids[-1],'iron')
def roof(h):
    global R
    R=Roof(h,XR,R_,S,E,Y0,Y1,ENDS,.12,.0)
def cover(h):
    R.boards(); R.shingles(tones=('ffffff','f6f0ea','fff4e8')); o=R.pole(Y0-.06,Y1+.01); o['v']+=V(.10,0,.12)
    for g in (1,-1):
        for y0,y1 in ((Y0-.02,Y0+.06),(Y1-.06,Y1+.02)): # board under the edge, follows the slope
            v=[R.on(g,d,y,q) for y in (y0,y1) for d,q in ((.03,-.01),(E-.02,-.01),(E-.04,-.17),(.03,-.17))]
            for i in (0,3,4,7): v[i][0]=XR+g*.004
            o=h.solid(v,[(0,1,2,3),(7,6,5,4)]+[(j,4+j,4+(j+1)%4,(j+1)%4) for j in range(4)],OAK); h._volume(o); o['ax']=V(g*R.c,0,-R.n); nm(R.drop(o),'verge')
        for y in (.59,1.71,2.81,4.05,5.24): h.T((XR+g*(E-.62),y,R.z(E-.62)-.13),(XR+g*(E-.05),y,R.z(E-.05)-.13),.17,.13,'rafter',c=tone(OAK,.85))
    for g,Q in ((-1,(.24,.64,1.05,1.47,1.84)),(1,(.55,1.0,1.44))): # round purlins under both overhangs
        for d in Q:
            for ya,yb in ((-.17,.12),(YB-.05,Y1-.07)): p=R.on(g,d,ya,-.19); q=R.on(g,d,yb,-.19); p[2]-=R.sag(ya)*(1-d/E); q[2]-=R.sag(yb)*(1-d/E); h.T(p,q,.15,.15,'purlin',sides=7)
Q_=[(2.02,-.48),(-.01,.10),(-3.54,.10),(2.0,4.43),(-.24,4.80),(-3.54,5.36)] # stilts
def deck(h):
    y=P
    for a,b in ((P,P+3.15),(P+3.15,L2)): nm(h.box((.003,a,-.065),(D+.06,b,0),'wall:#ffffff@d%.2f'%a),'plank')
    h.B(-3.93,.0,-.20,.02,-.25,-.045,'beam'); h.B(-3.93,.0,L-.24,L-.02,-.25,-.045,'beam'); h.B(-.20,.02,.02,L-.24,-.27,-.045,'beam'); h.B(-W,-W+.22,.02,L-.24,-.27,-.045,'beam') # under the house
    h.B(-.24,D,P+.04,P+.24,-.27,-.068,'beam'); h.B(D-.20,D+.0,P+.24,L2-.24,-.27,-.068,'beam',tone(OAK,.80)); h.B(.02,D,L2-.24,L2-.04,-.27,-.068,'beam') # under the deck
    nm(h.box((-W+.2,.0,-.20),(-.18,L-.2,-.041),tone(BOARD,.6)),'floor')
def stilts(h):
    for i,(x,y) in enumerate(Q_): h.T((x,y,FOOT),(x,y,-.25),.33 if i in(0,3) else .32,.33,'stilt',up=(0,1,0))
    J_=((2,(1,0,0),.95,1.0),(1,(-1,0,0),.95,1.0),(0,(0,1,0),.80,.95),(3,(0,-1,0),.95,1.0),(4,(1,0,0),.95,.8),(4,(-1,0,0),.95,.8),(1,(0,1,0),.9,.9),(3,(-1,0,0),.95,.9))
    for i,d,z,r in J_: x,y=Q_[i]; d=V(*d); h.T(V(x,y,-z)+d*.10,V(x,y,-.20)+d*(r+.0),.13,.17,'strut')
def rails(h):
    h.B(D-.26,D-.02,P+.04,P+.27,-.02,1.0,'rail post'); h.B(D-.26,D-.02,1.08,1.28,-.02,1.03,'rail post'); h.B(D-.24,D-.04,4.42,4.63,-.02,1.03,'rail post'); h.B(.62,.76,P+.06,P+.20,-.02,.84,'rail post')
    h.B(.54,D-.24,P+.07,P+.19,.80,.91,'rail'); h.B(D-.20,D-.08,1.28,4.44,.80,.92,'rail'); h.B(.03,D-.22,4.47,4.58,.80,.90,'rail')
    A0,A1=V(D+.17,-.25,.22),V(3.60,-.65,G0); B0=A0+V(0,.88,0); B1=A1+V(0,.84,0) # ladder
    for a,b in ((A0,A1),(B0,B1)): d=(b-a)/np.linalg.norm(b-a); h.T(a-d*.05,b+d*.35,.12,.10,'ladder',up=(1,0,.5))
    for i in range(8): t=.115+i*.107; h.T(A0+(A1-A0)*t+V(0,.03,0),B0+(B1-B0)*t-V(0,.03,0),.06,.055,'rung',up=(1,0,.5))
def house():
    h=Wood(5); roof(h); walls(h); frame(h); door(h); cover(h); deck(h); stilts(h); rails(h); shade(h,GABLE)
    for n,p,yaw,*_ in MARKS: h.mark(n,p,math.radians(yaw))
    return h
def house_far():
    h=Wood(5); h.flat=True; roof(h); walls(h,True); door(h,True)
    v=[(XR+x,y,R.z(abs(x))+q-R.sag(y)*(1-abs(x)/E)) for y in (Y0,L/2,Y1) for x,q in ((E+.05,.09),(0,.16),(-E-.05,.09),(-E-.05,-.08),(0,-.10),(E+.05,-.08))]
    o=h.solid(v,[tuple(range(6)),tuple(range(12,18))[::-1]]+[(6*i+j,6*i+(j+1)%6,6*i+6+(j+1)%6,6*i+6+j) for i in range(2) for j in range(6)],[OAK]*2+['roof:#e8e4de','roof:#e8e4de',OAK,DARKW,DARKW,OAK]*2); h._volume(o)
    o=R.pole(Y0-.06,Y1,1,((-.17,-.14),(-.12,.17),(.12,.17),(.17,-.14))); o['v']+=V(.10,0,.12)
    for x0,x1 in ((-3.70,-3.35),(-.26,.02)): h.B(x0,x1,-.02,.28,H,2.56,'post')
    h.B(-.26,.02,5.16,5.5,H,2.56,'post'); h.B(-3.71,.07,-.12,.1,2.53,2.74,'tie')
    for pl,a,b,z0,z1 in ((FG,-2.07,-1.43,1.34,2.0),(FG,-1.86,-1.55,3.15,3.54),(FD,3.56,4.18,1.34,1.99),(FB,-2.3,-1.6,1.4,2.),(FL,2.4,3.1,1.4,2.)): framed(h,pl,a,b,z0,z1,(a-.25,b+.25,z1+.03,z1+.19),None,0,0,far=True)
    h.B(-3.93,0,-.2,L-.02,-.25,-.045,'floor',DARKW); h.B(0,D+.05,P,L2,-.27,0,'plank')
    for x,y in Q_: h.T((x,y,FOOT),(x,y,-.25),.33,.33,'stilt',up=(0,1,0))
    h.B(D-.2,D-.08,1.1,4.6,.8,1.0,'rail'); h.B(.36,D-.08,P+.07,P+.2,.8,.95,'rail')
    h.T((D+.17,.1,.22),(3.62,-.23,G0-.2),.8,.06,'ladder',up=(1,0,.5)); shade(h,GABLE); far_tones(h); return h
# loose things for props: name, place (house numbers), turn in degrees, size, what
MARKS=[('winch',(1.18,3.72,.0),0,(1.2,1.9,1.0),'hand winch: two A-frames on a sledge, drum along y, crank at the far end'),
 ('fleeces_front',(D+.02,2.0,-1.15),0,(.1,3.6,1.2),'line between the stilts at (2.02,-.48) and (2.0,4.43), tied round both 1.0 below the deck; five fleeces'),
 ('fleeces_side',(1.0,-.2,-1.2),0,(1.7,.1,1.1),'line between the stilts at (-.01,.10) and (2.02,-.48), one fleece'),
 ('fleeces_back',(.95,4.62,-1.0),0,(1.8,.1,.9),'line between the stilts at (-.24,4.80) and (2.0,4.43), one fleece'),
 ('basket_1',(2.70,3.05,G0),0,(.95,.95,.75),'tub with two grips, full of wool'),('basket_2',(3.05,4.55,G0),0,(.80,.80,.75),'basket full of wool'),
 ('bridge',(5.6,-1.2,G0),0,(3.4,1.5,1.1),'first two posts of the rope bridge')]
J=lambda a,*b:{tuple(sorted((a,q))) for q in b}
J_=J('gable','post')|J('beam','frame')|J('beam','stones','landing','step')|J('landing','step','frame','door','stones','beam')|J('step','step')|J('tie','wall','frame','gable','tie')|J('stones','strut','stilt')|J('gable','pole')
JOINED=(J_|J('wall','iron','stones','post','tie','brace','gable','frame','pane','bars','door','boards','rafter','purlin','verge')|J('stones','post','door','frame','floor','beam','plank','brace')|J('post','tie','brace','rafter','frame','boards')|J('gable','brace','rafter')|J('tie','brace','gable','boards','verge','purlin','rafter','shingle','post')
 |J('frame','frame','pane','bars','iron','door','gable','brace','plank')|J('pane','bars','gable')|J('bars','bars')|J('door','iron','plank','beam','floor')|J('iron','iron')|J('boards','shingle','pole','verge','rafter','purlin','gable','boards')|J('verge','verge','pole','shingle','purlin')|J('pole','shingle','gable')
 |J('beam','beam','floor','stilt','strut','plank','ladder')|J('floor','stilt','strut')|J('stilt','strut')|J('strut','strut')|J('rail post','plank','rail')|J('ladder','rung','beam','plank')|J('purlin','gable','rafter')|J('rail','stones','rail'))
from goat_row import KIND,small
BUILD=dict(goat_house=(house,house_far,ORIGIN)); BUILD.update({k:(lambda k=k,i=i:small(k,False,60+i),lambda k=k,i=i:small(k,True,60+i),(0,0,0)) for i,k in enumerate(KIND)})
