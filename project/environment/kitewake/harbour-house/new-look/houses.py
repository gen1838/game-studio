# Doorstep's village houses in the new look: same place, size, door, marks and far outline as ../village.py, with rounded shapes.
import math, numpy as np
from soft import *
from village import KIND, planes
CRACKS=True # two fine ones a house; False leaves them out
T=.80 # thatch, measured straight down
def bend(k,seed): # walls lean and swell by 8 cm at most; nothing moves at the top, where the roof sits
    W,D,H=k['w']/2,k['d']/2,k['h']
    def f(p):
        z=min(max(p[2],0),H); q=1-z/H; o=.06*q*q+.02*math.sin(math.pi*z/H); m=min(1,q*3); return V(p[0]+p[0]/W*(o+m*.035*math.sin(.95*p[1]+1.25*z+seed)),p[1]+p[1]/D*(o+m*.035*math.sin(.9*p[0]+1.1*z+2+seed)),p[2])
    return f
def window(h,pl,u,z,w,t,shut): # opening of 15 cm, frame and pane inside it
    a,b=u-w/2,u+w/2; O,U,N=pl; at=lambda x,n,y:O+U*x+N*n+V(0,0,y)
    ring=lambda e,n:[at(a+e,n,z+e),at(b-e,n,z+e),at(b-e,n,z+t-e),at(a+e,n,z+t-e)]
    h.grid([ring(-.01,-.05),ring(.075,-.05),ring(.10,-.075),ring(.10,-.14)],FRAME,False,True); h.box(pl,a+.09,b-.09,-.2,-.13,z+.09,z+t-.09,GLASS,0)
    if shut:
        m=(a+b)/2; h.box(pl,m-.04,m+.04,-.14,-.06,z+.09,z+t-.09,FRAME,0)
        for x in (a-shut-.03,b+.03): 
            for i in (0,1): h.box(pl,x+shut/2*i+.004*i,x+shut/2*(i+1)-.004*(1-i),-.03,.085+.012*i,z-.04,z+t+.03,BLUE,.028)
    h.over.append((pl,a-.2,b+.2,.13,z+t+.03,z+t+.27)); h.box(pl,a-.2,b+.2,-.05,.15,z+t+.03,z+t+.27,WOOD,.045,.012); h.box(pl,a-.14,b+.14,-.05,.17,z-.20,z-.01,STONE,.045,.01)
def door(h,pl,u):
    for i in range(3): h.box(pl,u-.75+.5*i,u-.75+.5*(i+1)-.012,-.17,-.075+.012*(i%2),-.12,2.5,BLUE2,.03)
    for s in (-1,1):
        z=-.1
        for hh,w in ((1.35,.34),(1.17,.46)): a,b=sorted((u+s*.725,u+s*(.73+w))); h.box(pl,a,b,-.12,.10,z,z+hh-.015,STONE,.05,.018); z+=hh
    h.over.append((pl,u-1.14,u+1.14,.16,2.47,2.79)); h.box(pl,u-1.14,u+1.14,-.12,.18,2.47,2.79,WOOD,.05,.012); h.box(pl,u-.95,u+.95,-.1,.62,-.35,0,STONE,.06)
def straw(h,cx,top,A,T,y0,y1,inner=(.45,0,-.45),far=False,xs=(.22,.6,1.7),low=1.7):
    """thick straw over a ridge at x = cx: a rounded section, drawn in at both gables. top(a): height at a metres from the ridge"""
    L=(y1-y0)/2; ym=(y0+y1)/2
    def side(g,y,e): # half a section from the ridge to under the eave. e: 0 inside, 1 at the gable's edge
        up=-.20*e; q=.12*e; t=top(A)
        if far: return [(cx+g*a,z) for a,z in ((.42,top(.42)+up),(A-.30,top(A-.30)+up),(A-q,t-.18+up*.4),(A-.10-q,t-.62+q*.6))]
        w=.03*math.sin(1.5*y+g)+.015*math.sin(3.7*y+2*g); lo=.05*math.sin(2.1*y+1.3*g)
        P=[(xs[0],top(xs[0])+up)]+[(a,top(a)+up+(.02 if i==0 else w*.8)) for i,a in enumerate(xs[1:])]+[(A-.42,top(A-.42)+up+w),(A-.12-q,t+.05+up*.8+w),(A-q,t-.16+up*.4+w*.5),(A+.01-q,t-.40+lo),(A-.13-q,t-.61+q*.6+lo),(A-.36,top(A-.36)-T+q)]
        return [(cx+g*a,z) for a,z in P]
    st=[(y0,1),(y0+.18,0),(y1-.18,0),(y1,1)] if far else [(y0,1),(y0+.05,.42),(y0+.20,0)]+[(ym-L*i,0) for i in inner]+[(y1-.20,0),(y1-.05,.42),(y1,1)]; rings=[]
    for y,e in st:
        u=[(cx,top(0)-T+.12*e)] if far else [(cx+low,top(low)-T+.12*e),(cx,top(0)-T+.12*e),(cx-low,top(low)-T+.12*e)]
        rings.append([V(x,y+(0 if far else .035*math.sin(2.3*x+y))*(e>0),z) for x,z in [(cx,top(0)-.20*e)]+side(1,y,e)+u+side(-1,y,e)[::-1]])
    h.grid(rings,lambda q:ENDS if q.normal.z<-.2 or abs(q.normal.y)>.8 else STRAW)
def roof(h,k,far=False):
    W,D,H=k['w']/2,k['d']/2,k['h']; A=W+.52; S=k['rise']/(W+.1); Z=H+k['rise']+.30; top=lambda a:Z-S*(math.sqrt(a*a+.09)-.3)
    straw(h,0,top,A,T,-D-.48,D+.48,far=far); return top,A,S
def rope(h,top,A,y):
    for g in (-1,1):
        Y=lambda a:y+.12*g*a/A; h.tube([V(g*a,Y(a),z) for a,z in ((0,top(0)+.05),(.8,top(.8)+.06),(A-.42,top(A-.42)+.07),(A-.08,top(A)+.06),(A+.07,top(A)-.22),(A+.07,top(A)-.72))],.055,ROPE)
        c=V(g*(A+.07),Y(A),top(A)-.90); h.grid([[c+V(r*math.cos(t),r*math.sin(t),z) for t in np.arange(5)*math.pi*.4] for r,z in ((.07,.26),(.18,.10),(.19,-.08),(.10,-.22))],GREY)
def chimney(h,x,y,z0,z1,k):
    sq=lambda q,z:[V(x+a*q*k,y+b*q*k,z) for a,b in ((-1,-.86),(-.86,-1),(.86,-1),(1,-.86),(1,.86),(.86,1),(-.86,1),(-1,.86))]
    h.grid([sq(1.12,z0),sq(.99,z1-.46)],WALL,False); h.grid([sq(1.0,z1-.48),sq(1.16,z1-.44),sq(1.16,z1-.28),sq(1.04,z1-.22)],STONE,False); h.grid([sq(1.0,z1-.24),sq(.86,z1),sq(.62,z1),sq(.58,z1-.05)],WALL,False); h.grid([sq(.58,z1-.05),sq(.56,z1-.30)],HOLE)
SPEC=dict( # openings (wall, middle, sill, width, height, shutter), chimney, ropes, corner stones, worn places, cracks
 house_small=dict(win=[('f',1.42,1.25,1.15,1.35,.55),('f',0,5.15,.8,.95,0),('r',0,2.2,.95,1.4,.5),('l',.4,2.2,.95,1.4,0),('b',0,2.2,.95,1.4,0)],chim=(1.25,1.4,1.2,.85,.42),ropes=(-1.5,1.5),st=((-1,-1,.75,.5,3.3,3.75),(-1,-1,.45,.7,2.85,3.28),(1,-1,.7,.5,.35,.8)),
  worn=[('f',-1.7,4.3,.75,.4,.6),('f',2.2,3.6,.55,.35,.5),('r',1.9,1.2,.7,.45,.6),('l',-1.6,3.5,.8,.5,.6)],cracks=[('f',.75,3.0,1),('r',-1.9,4.4,-1)]),
 house_tall=dict(win=[('f',1.42,1.2,.85,1.2,0),('f',-1.25,4.6,.95,1.4,.5),('f',1.30,4.6,.95,1.4,.5),('r',0,4.6,.95,1.4,.5),('l',0,4.6,.95,1.4,0)],chim=(0,1.5,2.4,None,.5),ropes=(-1.7,.2),st=((-1,-1,.75,.5,3.3,3.75),(1,-1,.45,.65,6.4,6.85)),
  worn=[('f',1.5,3.6,.8,.38,.6),('l',-1.5,2.2,.8,.6,.6)],cracks=[('f',.35,3.9,1),('r',-1.6,7.2,-1)]),
 house_stilts=dict(win=[('f',1.35,1.3,1.1,1.35,.52),('r',0,2.3,.95,1.4,0),('l',0,2.3,.95,1.4,0)],chim=(-1.2,1.2,1.2,.8,.42),ropes=(-1.3,1.3),st=((1,-1,.7,.5,.5,.95),(-1,-1,.5,.65,3.6,4.0)),
  worn=[('f',.9,4.7,.8,.4,.6),('r',1.6,4.0,.7,.5,.6),('l',-1.6,1.4,.7,.5,.6)],cracks=[('f',-2.2,5.2,1),('r',-1.6,1.9,-1)]))
def crack(u,z,g): return [(u,z,.003),(u+.10*g,z-.22,.011),(u+.02*g,z-.40,.013),(u+.13*g,z-.62,.010),(u+.08*g,z-.80,.002)]
def deck(h,far=False):
    if far: h.block((-4.75,-5.45,-.98),(4.75,3.05,-.52),WOOD,0)
    else:
        h.block((-4.70,-5.40,-.98),(4.70,3.0,-.60),WOOD2,.05)
        for i in range(10): h.block((-4.75+.95*i+.008,-5.45,-.66),(-4.75+.95*(i+1)-.008,3.05,-.52+.008*(i%2)),WOOD,.03,open=lambda p:p[2]<-.655)
    r=0 if far else .035
    for s in (-1,1):
        h.beam((s*3.6,-4.8,-.9),(s*2.52,4.0,-10.),.42,.42,WOOD2,r*1.5,(1,0,0))
        for z0,z1,y in ((-.55,.62,-5.27),(-.55,.62,2.79)): h.block((s*4.55-.09,y-.09,z0),(s*4.55+.09,y+.09,z1),WOOD2,r*.7)
        h.block((s*4.55-.08,-5.45,.50),(s*4.55+.08,2.95,.68),WOOD,r)
        if not far: h.block((s*3.6-.17,-5.3,-1.3),(s*3.6+.17,3.0,-.97),WOOD2,r)
    for x0,x1 in ((-4.46,-2.5),(0,4.46)): h.block((x0,-5.35,.50),(x1,-5.19,.68),WOOD,r)
    if not far: [h.block((x-.09,-5.36,-.55),(x+.09,-5.18,.52),WOOD2,r*.7) for x in (-2.58,.08)]
    h.block((-2.1,-3.62,-.54),(-.4,-2.8,-.12),STONE,r*1.5)
def poly(k,lift=.1): W,H=k['w']/2,k['h']; return [(-W,-k['deep']),(W,-k['deep']),(W,H+lift),(0,H+k['rise']-.42+lift),(-W,H+lift)]
def house(name,seed=1):
    k=KIND[name]; q=SPEC[name]; W,D,H=k['w']/2,k['d']/2,k['h']; h=Soft(seed,bend(k,seed)); P=planes(k); win=q['win']; k0=len(h.f)
    holes=[(P[s],u-w/2,u+w/2,z,z+t,.15) for s,u,z,w,t,_ in win]+[(P['f'],-1.26-.73,-1.26+.73,-.12,2.48,.18)]
    h.walls(poly(k),-D,D,holes,(0,.75,H*.33,H*.63)); tree=h.tree(k0)
    for s,u,z,a,b,m in q['worn']: h.worn(P[s],tree,[(u,z,a,b,m)])
    if name=='house_tall':
        h.bare(P['f'],tree,-2.35,6.9,((-.42,-.02,.40,.21),(.02,.0,.34,.19),(-.22,-.24,.42,.20),(-.12,.21,.30,.16))); h.bare(P['r'],tree,1.9,1.7,((-.40,.0,.36,.20),(.0,-.02,.42,.22),(-.18,-.23,.38,.19)))
    for s,u,z,g in q['cracks']*CRACKS: h.worn(P[s],tree,(),[crack(u,z,g)])
    [window(h,P[s],*w) for s,*w in win]; door(h,P['f'],-1.26)
    if name!='house_stilts': h.block((-W-.16,-D-.16,-k['deep']),(W+.16,D+.16,-.05),STONE,.07,True,lambda p:p[2]<-1)
    else: deck(h)
    if name=='house_tall': h.mark('boiler',(-4.3,.6,.3)); h.mark('pipe',(-4.3,.6,3.6))
    top,A,S=roof(h,k); [rope(h,top,A,y) for y in q['ropes']]; x,y,z0,z1,c=q['chim']; chimney(h,x,y,H+z0,14.9 if z1 is None else H+k['rise']+z1,c)
    for sx,sy,a,b,z0,z1 in q['st']: # stones around a corner of the house
        j=lambda:h.u(-.015,.015); X,Y=sx*(W+.045),sy*(D+.045); h.hull([V(X-sx*q[0],Y-sy*q[1],z+j()) for z in (z0,z1) for q in ((0,0),(a,0),(a,.2),(0,.2))],STONE,.04,open=lambda p:abs(p[1]-Y)>.19); h.hull([V(X-sx*q[0],Y-sy*q[1],z+j()) for z in (z0+.01,z1-.01) for q in ((0,.1),(0,b),(.2,b),(.2,.1))],STONE,.04,open=lambda p:abs(p[0]-X)>.19)
    under=lambda a:H+k['rise']+.30+.3*S-S*math.sqrt(a*a+.09)-T
    for s in (-1,1): h.beam((0,-D-.17,under(0)+.3*S-.07),(s*(W+.12),-D-.17,under(W+.12)-.07),.26,.14,WOOD2)
    h.beam((0,-D+.1,under(0)-.02),(0,-D-.56,under(0)-.02),.26,.28,WOOD2,.05,(0,0,1)); return h
def far(name,seed=1): # what the near model shows at the distance of the change: thick round straw, shutters that stand out, frames, timbers, ropes
    k=KIND[name]; q=SPEC[name]; W,D,H=k['w']/2,k['d']/2,k['h']; h=Soft(seed,bend(k,seed)); P=planes(k)
    def quad(pl,u0,u1,n,z0,z1,c,box=False):
        at=h.onwall(pl,tree); at=(lambda f:lambda u,m,z:f(u,z,m))(at); bm=bmesh.new(); F=[at(u0,n,z0),at(u1,n,z0),at(u1,n,z1),at(u0,n,z1)]; B=[at(u0,0,z0),at(u1,0,z0),at(u1,0,z1),at(u0,0,z1)]; f=[bm.verts.new(p) for p in F]; bm.faces.new(f)
        if box: b=[bm.verts.new(p) for p in B]; [bm.faces.new((f[i],b[i],b[(i+1)%4],f[(i+1)%4])) for i in ((2,) if box=='top' else (1,2,3))]
        h.add(bm,c,False)
    bm=bmesh.new()
    rings=[[(-W,-D),(W,-D),(W,D),(-W,D)]]; zs=(-k['deep'],0,.75,H+.1) if k['deep']>1 else (-k['deep'],.75,H+.1); R=[[bm.verts.new((x,y,z)) for x,y in rings[0]] for z in zs]
    for a,b in zip(R,R[1:]): [bm.faces.new((a[i],a[(i+1)%4],b[(i+1)%4],b[i])) for i in range(4)]
    for i,j,y in ((0,1,-D),(2,3,D)): t=bm.verts.new((0,y,H+k['rise']-.32)); bm.faces.new((R[-1][i],R[-1][j],t))
    h.add(bm,WALL,True,lambda p:h.foot(p[2])); tree=h.tree(0)
    if name!='house_stilts': h.grid([[V(a*(W+.16),b*(D+.16),z) for a,b in ((-1,-1),(1,-1),(1,1),(-1,1))] for z in (-k['deep'],-.05)],STONE,False,True)
    else: deck(h,True)
    for sx,sy,a,b,z0,z1 in q['st']: X,Y=sx*W,sy*D; quad(P['f'],*sorted((X,X-sx*a)),.045,z0,z1,STONE); e='r' if sx>0 else 'l'; u=Y*sx; quad(P[e],*sorted((u,u+sx*b)),.045,z0,z1,STONE)
    if name=='house_tall': quad(P['f'],-2.75,-2.02,.03,6.68,7.24,('#d3cdc2',8))
    for s,u,z,w,t,sh in q['win']:
        p=P[s]; a,b=u-w/2,u+w/2; quad(p,a,b,.02,z,z+t,FRAME); quad(p,a+.10,b-.10,.035,z+.1,z+t-.1,GLASS)
        if sh: quad(p,a-sh-.03,a-.03,.09,z-.04,z+t+.03,BLUE,True); quad(p,b+.03,b+sh+.03,.09,z-.04,z+t+.03,BLUE,True)
        quad(p,a-.2,b+.2,.15,z+t+.03,z+t+.27,WOOD,'top'); quad(p,a-.14,b+.14,.17,z-.2,z-.01,STONE,'top')
    p=P['f']; quad(p,-2.32,-.20,.06,-.1,2.47,STONE); quad(p,-1.99,-.53,.075,-.1,2.47,BLUE2); quad(p,-2.4,-.12,.18,2.47,2.79,WOOD,'top')
    top,A,S=roof(h,k,True)
    for y in q['ropes']:
        for g in (-1,1):
            e=y+.12*g; bm=bmesh.new(); bm.faces.new([bm.verts.new(v) for v in ((g*.42,y-.05,top(.42)+.07),(g*.42,y+.05,top(.42)+.07),(g*(A-.28),e+.05,top(A-.28)+.07),(g*(A-.28),e-.05,top(A-.28)+.07))]); h.add(bm,ROPE,False)
            h.hull([V(g*(A+.07),e,top(A)-.64)]+[V(g*(A+.07)+.2*math.cos(t),e+.2*math.sin(t),top(A)-1.05) for t in (0,2.1,4.2)],GREY,0,bent=False,open=lambda p,z=top(A)-1.04:p[2]<z)
    x,y,z0,z1,c=q['chim']; z1=14.9 if z1 is None else H+k['rise']+z1; h.grid([[V(x+a*c*m,y+b*c*m,z) for a,b in ((-1,-1),(1,-1),(1,1),(-1,1))] for m,z in ((1.05,H+z0),(1.05,z1))],WALL,False,False); bm=bmesh.new(); bm.faces.new([bm.verts.new((x+a*c*1.05,y+b*c*1.05,z1)) for a,b in ((-1,-1),(1,-1),(1,1),(-1,1))]); h.add(bm,STONE,False)
    return h
