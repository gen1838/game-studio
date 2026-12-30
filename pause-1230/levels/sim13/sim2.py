import math,random
# one gap: banks end at z=0 and z=W, player crosses at x=0 from z=0 at v; patrol shuttles or loops
def clear(p,q,W,R):
    # both ends in gap or beside banks: cloud = ellipsoid-like discs radius R centred (0,-R),(0,W+R)
    n=int(math.dist(p,q)//10)+1
    for i in range(1,n):
        x=p[0]+(q[0]-p[0])*i/n; z=p[1]+(q[1]-p[1])*i/n
        if math.hypot(x,z+R)<R*.93 or math.hypot(x,z-W-R)<R*.93: return False
    return True
class Pat:
    def __init__(s,path,looks,seed,turnrate=35):
        s.path=path;s.looks=looks;s.r=random.Random(seed);s.tr=turnrate
        s.i=1;s.p=list(path[0]);s.h=math.atan2(path[1][0]-path[0][0],path[1][1]-path[0][1]);s.t=0;s.side=1;s.sees=0;s.lit=False
        for _ in range(int(s.r.uniform(20,60)*20)): s.step(None,None,.05)
    def step(s,pl,cl,dt):
        q=s.path[s.i]
        if math.dist(q,s.p)<40: s.i=(s.i+1)%len(s.path); q=s.path[s.i]
        w=math.atan2(q[0]-s.p[0],q[1]-s.p[1]); d=(w-s.h+math.pi)%(2*math.pi)-math.pi
        s.h+=max(-1,min(1,d/ math.radians(max(s.tr*dt,.001))))*math.radians(s.tr*dt)
        s.p[0]+=math.sin(s.h)*26*dt;s.p[1]+=math.cos(s.h)*26*dt
        want=s.t+90 if s.looks=='around' else s.side*45
        off=(want-s.t+180)%360-180
        if s.lit:
            aa=(math.degrees(math.atan2(s.pl[0]-s.p[0],s.pl[1]-s.p[1])-s.h)-s.t+180)%360-180; off=aa
        s.t+=max(-1,min(1,off/(15*dt) if off else 0))*min(abs(off),15*dt); s.t=(s.t+180)%360-180
        if abs(off)<1 and not s.lit: s.side=-s.side
        s.pl=pl
        if pl:
            dx,dz=pl[0]-s.p[0],pl[1]-s.p[1];D=math.hypot(dx,dz)
            a=(math.degrees(math.atan2(dx,dz)-s.h)-s.t+180)%360-180
            s.lit=D<250 and abs(a)<20 and cl(s.p,pl)
            s.sees=max(0,min(1,s.sees+(dt/2 if s.lit else -dt/3)))
def danger(s,W):
    # what a waiting player judges: is a point on the way within the lamp +25 deg
    for f in(.2,.5,.8):
        dx,dz=-s.p[0],W*f-s.p[1]
        a=(math.degrees(math.atan2(dx,dz)-s.h)-s.t+180)%360-180
        if math.hypot(dx,dz)<270 and abs(a)<50: return True
    return False
def run(paths,looks,W,R,wait,seed,v=32):
    P=[Pat(p,looks,seed*7+i) for i,p in enumerate(paths)]
    z=0.;t=0;m=0;cl=lambda a,b:clear(a,b,W,R)
    waited=0
    while wait and any(danger(s,W) for s in P) and waited<60:
        for s in P: s.step(None,None,.05)
        waited+=.05
    while z<W:
        z+=v*.05
        for s in P: s.step((0,z),cl,.05)
        m=max(m,max(s.sees for s in P))
    return m,waited
if __name__=='__main__':
    N=300
    for W in(140,160,180):
        R=(300-W)/2
        mid=W/2
        opts={'square around':([[(210,mid-70),(210,mid+70),(50,mid+70),(50,mid-70)]],'around'),
          'shuttle 150':([[(-150,mid),(150,mid)]],'ahead'),'shuttle 220':([[(-220,mid),(220,mid)]],'ahead'),
          'side shuttle 60-300':([[(60,mid),(300,mid)]],'ahead'),
          'far square around':([[(260,mid-70),(260,mid+70),(120,mid+70),(120,mid-70)]],'around')}
        for k,(p,l) in opts.items():
            r=[run(p,l,W,R,False,s)[0] for s in range(N)]; q=[run(p,l,W,R,True,s) for s in range(N)]
            print(W,k,'rush: caught %.2f noticed %.2f'%(sum(x>=1 for x in r)/N,sum(x>=.5 for x in r)/N),'waits: caught %.2f median wait %.0f p90 %.0f'%(sum(x[0]>=1 for x in q)/N,sorted(x[1] for x in q)[N//2],sorted(x[1] for x in q)[int(N*.9)]))
