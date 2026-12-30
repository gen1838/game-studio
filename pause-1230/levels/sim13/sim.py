import math
DT=0.05; R=99.0
def wrap(a): return (a+180)%360-180
def yaw(a,b): return math.degrees(math.atan2(b[0]-a[0],-(b[1]-a[1])))
class Pat:
    def __init__(s,path,at,heading,looks='around',turned=0.0,rate=28.0,speed=26.0,lamp=15.0):
        s.path=path; s.p=list(at); s.h=heading; s.t=turned; s.side=1; s.looks=looks; s.rate=rate; s.v=speed; s.lamp=lamp; s.lit=False; s.sees=0; s.tick=0
        s.n=0; v=lambda i:(path[i][0]-at[0])*math.sin(math.radians(heading))-(path[i][1]-at[1])*math.cos(math.radians(heading))
        c=[i for i in range(len(path)) if v(i)>0]
        if c: s.n=min(c,key=lambda i:math.dist(path[i],at))
    def step(s,you,clouds):
        off0=0
        if s.looks=='around': want=s.t+90
        else: want=s.side*45
        off=wrap(want-s.t)
        if s.lit: off=0
        s.t=wrap(s.t+max(-1,min(1,off))*min(abs(off),s.lamp*DT))
        if abs(off)<1 and not s.lit: s.side=-s.side
        s.lit=you is not None and s.sees_at(you,clouds)
        s.sees=max(0,min(1,s.sees+(DT/2 if s.lit else -DT/3)))
        to=s.path[s.n]; d=math.dist(to,s.p); 
        fwd=(to[0]-s.p[0])*math.sin(math.radians(s.h))-(to[1]-s.p[1])*math.cos(math.radians(s.h))
        if d<40 or d<120 and fwd<0: s.n=(s.n+1)%len(s.path)
        e=wrap(yaw(s.p,s.path[s.n])-s.h); s.h=wrap(s.h+max(-s.rate*DT,min(s.rate*DT,e*DT*2.5)))
        s.p[0]+=math.sin(math.radians(s.h))*s.v*DT; s.p[1]-=math.cos(math.radians(s.h))*s.v*DT
    def sees_at(s,you,clouds):
        d=math.dist(you,s.p)
        if d>250 or abs(wrap(yaw(s.p,you)-(s.h+s.t)))>20: return False
        for c in clouds:
            # segment to circle
            ax,az=s.p; bx,bz=you; L=max(d,1e-6); u=max(0,min(1,((c[0]-ax)*(bx-ax)+(c[1]-az)*(bz-az))/L/L))
            if math.dist((ax+(bx-ax)*u,az+(bz-az)*u),c)<R: return False
        return True
    def copy(s):
        import copy; return copy.deepcopy(s)
def cross(p,a,b,clouds,v=34.0,lead=2.5):
    """player leaves point in a at once; returns max sees"""
    p=p.copy(); L=math.dist(a,b); t=0; m=0
    while t*v<L:
        f=t*v/L; you=(a[0]+(b[0]-a[0])*f,a[1]+(b[1]-a[1])*f); p.step(you,clouds); m=max(m,p.sees); t+=DT
        if m>=1: return 1.0
    return m
def profile(p,a,b,clouds,secs=96,every=0.5):
    out=[]; k=int(every/DT); p=p.copy()
    for i in range(int(secs/DT)):
        if i%k==0: out.append(cross(p,a,b,clouds))
        p.step(None,clouds)
    return out
def show(o): return ''.join('#' if x>=1 else '+' if x>=.5 else '.' for x in o)
