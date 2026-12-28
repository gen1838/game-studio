# Doorstep's village houses in the new look: same place, size, door, marks and far outline as ../village.py, with rounded shapes.
import math, numpy as np
from soft import *
from village import KIND, planes
T=.80 # thatch, measured straight down
def bend(k,seed): # walls lean and swell by 8 cm at most; nothing moves at the top, where the roof sits
    W,D,H=k['w']/2,k['d']/2,k['h']
    def f(p):
        z=min(max(p[2],0),H); q=1-z/H; o=.06*q*q+.02*math.sin(math.pi*z/H); m=min(1,q*3); return V(p[0]+p[0]/W*(o+m*.035*math.sin(.95*p[1]+1.25*z+seed)),p[1]+p[1]/D*(o+m*.035*math.sin(.9*p[0]+1.1*z+2+seed)),p[2])
    return f
def window(h,pl,u,z,w,t,shut): # opening of 15 cm, frame and pane inside it
    a,b=u-w/2,u+w/2; O,U,N=pl; at=lambda x,n,y:O+U*x+N*n+V(0,0,y)
    ring=lambda e,n:[at(a+e,n,z+e),at(b-e,n,z+e),at(b-e,n,z+t-e),at(a+e,n,z+t-e)]
    h.grid([ring(-.01,-.05),ring(.075,-.05),ring(.10,-.075),ring(.10,-.14)],BLUE,False,True); h.box(pl,a+.09,b-.09,-.2,-.13,z+.09,z+t-.09,GLASS,0)
    if shut:
        m=(a+b)/2; h.box(pl,m-.04,m+.04,-.14,-.06,z+.09,z+t-.09,BLUE,0)
        for x in (a-shut-.03,b+.03): 
            for i in (0,1): h.box(pl,x+shut/2*i+.004*i,x+shut/2*(i+1)-.004*(1-i),-.03,.085+.012*i,z-.04,z+t+.03,BLUE,.028)
    h.over.append((pl,a-.2,b+.2,.13,z+t+.03,z+t+.27)); h.box(pl,a-.2,b+.2,-.05,.15,z+t+.03,z+t+.27,WOOD,.045,.012); h.box(pl,a-.14,b+.14,-.05,.17,z-.20,z-.01,STONE,.045,.01)
def door(h,pl,u):
    for i in range(3): h.box(pl,u-.75+.5*i,u-.75+.5*(i+1)-.012,-.17,-.075+.012*(i%2),-.12,2.5,BLUE2,.03)
    for s in (-1,1):
        z=-.1
        for hh,w in ((1.35,.34),(1.17,.46)): a,b=sorted((u+s*.725,u+s*(.73+w))); h.box(pl,a,b,-.12,.10,z,z+hh-.015,STONE,.05,.018); z+=hh
    h.over.append((pl,u-1.14,u+1.14,.16,2.47,2.79)); h.box(pl,u-1.14,u+1.14,-.12,.18,2.47,2.79,WOOD,.05,.012); h.box(pl,u-.95,u+.95,-.1,.62,-.35,0,STONE,.06)
def roof(h,k):
    W,D,H=k['w']/2,k['d']/2,k['h']; A=W+.52; S=k['rise']/(W+.1); Z=H+k['rise']+.30; top=lambda a:Z-S*(math.sqrt(a*a+.09)-.3); L=D+.48
    def side(g,y,e): # half a section from the ridge to under the eave. e: 0 inside, 1 at the gable's edge
        w=.03*math.sin(1.5*y+g)+.015*math.sin(3.7*y+2*g); lo=.05*math.sin(2.1*y+1.3*g); up=-.20*e; q=.12*e; t=top(A)
        P=[(.22,top(.22)+up),(.6,top(.6)+up+.02),(1.7,top(1.7)+up+w*.8),(A-.42,top(A-.42)+up+w),(A-.12-q,t+.05+up*.8+w),(A-q,t-.16+up*.4+w*.5),(A+.01-q,t-.40+lo),(A-.13-q,t-.61+q*.6+lo),(A-.36,top(A-.36)-T+q)]
        return [(g*a,z) for a,z in P]
    rings=[]
    for y,e in ((-L,1),(-L+.05,.42),(-L+.20,0),(-D*.45,0),(0,0),(D*.45,0),(L-.20,0),(L-.05,.42),(L,1)):
        R=[(0,Z-.20*e)]+side(1,y,e)+[(1.7,top(1.7)-T+.12*e),(0,Z-T+.12*e),(-1.7,top(1.7)-T+.12*e)]+side(-1,y,e)[::-1]
        rings.append([V(a,y+(.035*math.sin(2.3*a+y) if abs(y)>D else 0),z) for a,z in R])
    h.grid(rings,lambda q:ENDS if q.normal.z<-.2 or abs(q.normal.y)>.8 else STRAW); return top,A,S
def rope(h,top,A,y):
    for g in (-1,1):
        Y=lambda a:y+.12*g*a/A; h.tube([V(g*a,Y(a),z) for a,z in ((0,top(0)+.05),(.8,top(.8)+.06),(A-.42,top(A-.42)+.07),(A-.08,top(A)+.06),(A+.07,top(A)-.22),(A+.07,top(A)-.72))],.055,ROPE)
        c=V(g*(A+.07),Y(A),top(A)-.90); h.grid([[c+V(r*math.cos(t),r*math.sin(t),z) for t in np.arange(5)*math.pi*.4] for r,z in ((.07,.26),(.18,.10),(.19,-.08),(.10,-.22))],GREY)
def chimney(h,x,y,z0,z1,k):
    sq=lambda q,z:[V(x+a*q*k,y+b*q*k,z) for a,b in ((-1,-.86),(-.86,-1),(.86,-1),(1,-.86),(1,.86),(.86,1),(-.86,1),(-1,.86))]
    h.grid([sq(1.12,z0),sq(.99,z1-.46)],WALL,False); h.grid([sq(1.0,z1-.48),sq(1.16,z1-.44),sq(1.16,z1-.28),sq(1.04,z1-.22)],STONE,False); h.grid([sq(1.0,z1-.24),sq(.93,z1-.06),sq(.84,z1),sq(.62,z1),sq(.58,z1-.05)],WALL,False); h.grid([sq(.58,z1-.05),sq(.56,z1-.30)],HOLE)
def house(name,seed=1):
    k=KIND[name]; W,D,H=k['w']/2,k['d']/2,k['h']; h=Soft(seed,bend(k,seed)); P=planes(k); inner=H+k['rise']-.42; win=[]
    if name=='house_tall':
        win=[('f',1.42,1.2,.85,1.2,0),('f',-1.25,4.6,.95,1.4,.5),('f',1.30,4.6,.95,1.4,.5),('r',0,4.6,.95,1.4,.5),('l',0,4.6,.95,1.4,0)]; chim=(0,1.5,H+2.4,14.9,.5); ropes=(-1.7,.2); st=((-1,-1,.75,.5,3.3,3.75),(1,-1,.45,.65,6.4,6.85)); h.mark('boiler',(-4.3,.6,.3)); h.mark('pipe',(-4.3,.6,3.6))
    holes=[(P[s],u-w/2,u+w/2,z,z+t,.15) for s,u,z,w,t,_ in win]+[(P['f'],-1.26-.73,-1.26+.73,-.12,2.48,.18)]
    h.walls([(-W,-k['deep']),(W,-k['deep']),(W,H+.1),(0,inner+.1),(-W,H+.1)],-D,D,holes,(0,.75,2.7,5.2)); [window(h,P[s],*q) for s,*q in win]; door(h,P['f'],-1.26)
    if name!='house_stilts': h.block((-W-.16,-D-.16,-k['deep']),(W+.16,D+.16,-.05),STONE,.07,True,lambda p:p[2]<-1)
    top,A,S=roof(h,k); [rope(h,top,A,y) for y in ropes]; chimney(h,*chim)
    for sx,sy,a,b,z0,z1 in st: # stones around a corner of the house
        j=lambda:h.u(-.015,.015); X,Y=sx*(W+.045),sy*(D+.045); h.hull([V(X-sx*q[0],Y-sy*q[1],z+j()) for z in (z0,z1) for q in ((0,0),(a,0),(a,.2),(0,.2))],STONE,.04,open=lambda p:abs(p[1]-Y)>.19); h.hull([V(X-sx*q[0],Y-sy*q[1],z+j()) for z in (z0+.01,z1-.01) for q in ((0,.1),(0,b),(.2,b),(.2,.1))],STONE,.04,open=lambda p:abs(p[0]-X)>.19)
    under=lambda a:H+k['rise']+.30+.3*S-S*math.sqrt(a*a+.09)-T
    for s in (-1,1): h.beam((0,-D-.17,under(0)+.3*S-.07),(s*(W+.12),-D-.17,under(W+.12)-.07),.26,.14,WOOD2)
    h.beam((0,-D+.1,under(0)-.02),(0,-D-.56,under(0)-.02),.26,.28,WOOD2,.05,(0,0,1)); return h
