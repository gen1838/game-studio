# Timber houses on one picture: timber.png for stones, boards and grain, shingle.png for the roof. Used by goat.py and goat_row.py.
import math,numpy as np
from parts import *
STONE_='wall:#ffffff@s'; BOARD='wall:#ffffff@b'; OAK='wall:#ffffff@t'; DARKW='paint:#54402f'; IRONS='paint:#5b5c59'; PANE='paint:#565350'
def nm(o,n): o['name']=n; return o
def tone(c,m): # a colour string made darker, its tag kept
    a,t=(c.split('@')+[''])[:2]; k,x=a.split(':#'); q=[int(x[i:i+2],16) for i in (0,2,4)]; m=np.broadcast_to(m,3); return k+':#'+''.join('%02x'%min(255,round(u*w)) for u,w in zip(q,m))+('@'+t if t else '')
class Wood(House):
    """tags: @s stones (from the ground of the wall o['z0']), @b lying boards, @v<n> standing boards that begin at n, @t timber, grain along o['ax']"""
    flat=False
    def uv(s,c,p,fn,o):
        if o.get('turned'): p,fn=V(-p[1],p[0],p[2]),V(-fn[1],fn[0],fn[2]) # turned a quarter after it was built
        if c[:4]=='roof': return o['uv'](p,fn) if 'uv' in o and not s.flat else (2.4/8,1-.35/5)
        if c[:4]!='wall': return (0,0)
        t=c.split('@')[1] if '@' in c else 't'
        if s.flat: return dict(s=(.32,.095),b=(.10,.402),v=(.10,.402)).get(t[0],(.62,.905))
        a=p[1] if abs(fn[0])>=abs(fn[1]) else p[0]+1.3; z=p[2]-o.get('z0',0.)
        if t[0]=='s': return (a/4,min(.998,max(.004,z))/4)
        if t[0]=='b': return (a/4,(1+min(1.745,max(.004,z-1.)))/4)
        if t[0]=='v': return (p[2]/4,(1+min(1.745,max(.004,a-float(t[1:]))))/4)
        if t[0]=='d': return (p[0]*.6/4,(1+min(1.745,max(.004,(p[1]-float(t[1:]))*.556)))/4) # deck: the same boards, wider
        ax=o.get('ax',V(0,1,0)); w=o.get('v0',o['v']); k=o.setdefault('strip',int(s.r.integers(5))); u=o.setdefault('along',s.u(0,4))
        if abs(fn@ax)>.8: b=np.cross(ax,V(0,0,1) if abs(ax[2])<.9 else V(1,0,0)); b/=np.linalg.norm(b); t=p@b; d=np.cross(ax,b); return ((u+(p@d-(w@d).min())*.3)/4,(2.775+.25*k+(t-(w@b).min())*.5)/4) # end of a timber
        b=np.cross(fn,ax); b/=np.linalg.norm(b); T=w@b; lo,hi=T.min(),T.max(); k=(k+int(abs(b[2])>.5))%5; return ((p@ax+u)/4,(2.762+.25*k+(p@b-lo)/max(.226,hi-lo)*.226)/4)
    def T(s,p,q,w,d,name,up=(0,0,1),c=OAK,sides=4,taper=1.): # w across, d along `up`
        o=s.beam(p,q,w,d,c,up,sides,taper); a=V(*q)-V(*p); o['ax']=a/np.linalg.norm(a); return nm(o,name)
    def B(s,x0,x1,y0,y1,z0,z1,name,c=OAK,ax=None): # a box, grain along its longest side
        o=s.box((x0,y0,z0),(x1,y1,z1),c); e=np.abs([x1-x0,y1-y0,z1-z0]); o['ax']=np.eye(3)[int(np.argmax(e)) if ax is None else ax]; return nm(o,name)
def shade(h,m):
    """the front gable lies in deeper shade in the picture than in the game"""
    for o in h.solids:
        for i,(f,c) in enumerate(zip(o['f'],o['c'])):
            q=o['v'][f]; n=sum(np.cross(q[k],q[(k+1)%len(f)]) for k in range(len(f)))
            if n[1]<-.75*np.linalg.norm(n) and c[:4]=='wall': o['c'][i]=tone(c,m[c[-1:]=='t'])
class Roof:
    """a shingle roof on two slopes. ap: height of the boards at the ridge; s: slope; e: level distance from ridge to eave; ends: level distance of the lower ends"""
    def __init__(R,h,xr,ap,s,e,y0,y1,ends,sag=.12,rise=0.): R.h,R.xr,R.ap,R.s,R.e,R.y0,R.y1,R.ends=h,xr,ap,s,e,y0,y1,ends; R.c=1/math.hypot(1,s); R.n=s*R.c; R.sag_=sag; R.rise=rise
    def z(R,d): return R.ap-R.s*d
    def on(R,g,d,y,q): return V(R.xr+g*(d+q*R.n),y,R.z(d)+q*R.c)
    def sag(R,y): t=min(1,max(0,(y-R.y0)/(R.y1-R.y0))); return R.sag_*math.sin(math.pi*t)-R.rise*t
    def drop(R,o):
        for p in o['v']: p[2]-=R.sag(p[1])*max(0,1-abs(p[0]-R.xr)/R.e)
        return o
    def boards(R,c=DARKW,th=.07,parts=4):
        for g in (1,-1):
            ys=np.linspace(R.y0+.05,R.y1-.05,parts+1); v=[R.on(g,d,y,q) for y in ys for d,q in ((0,-.02),(R.e-.05,-.02),(R.e-.05,-.02-th),(0,-.02-th))]
            for i in range(0,len(v),4): v[i][0]=v[i+3][0]=R.xr+g*.004
            n=len(v); o=R.h.solid(v,[(0,1,2,3),(n-1,n-2,n-3,n-4)]+[(4*i+j,4*i+(j+1)%4,4*i+4+(j+1)%4,4*i+4+j) for i in range(parts) for j in range(4)],c); R.h._volume(o); nm(R.drop(o),'boards')
    def shingles(R,w=(.32,.50),th=.05,long=.14,sides=(1,-1),tones=('ffffff',)):
        h=R.h
        for g in sides:
            top=.10
            for r,end in enumerate(R.ends):
                W=[]; 
                while sum(W)<R.y1-R.y0-w[0]*.6: W.append(h.u(*w))
                W=np.array(W)*(R.y1-R.y0)/sum(W); y=R.y0; up=R.ends[r-1] if r else .0
                for i,b in enumerate(W):
                    last=r==len(R.ends)-1; e=end+(h.u(-.02,.02) if last else h.u(-.05,.03)+(long*h.u(.7,1.) if h.u(0,1)<long*1.6 else 0)); t=h.u(-.006,.006); a0,a1=y+.001,y+b-.001; k=h.u(-.012,.012)
                    v=[R.on(g,d,yy,q) for d,q0 in ((top,.0),(e,.074+t+max(0,e-end)*.26)) for yy in (a0,a1) for q in (q0,q0+th*(.8 if d==top else 1.))]; v[4]=v[4]+V(g*k,0,0); v[5]=v[5]+V(g*k,0,0)
                    o=h.solid(v,[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)],'roof:#'+tones[int(h.r.integers(len(tones)))]); h._volume(o); m=int(h.r.integers(8)); j=int(h.r.integers(5))
                    U=[((m+(.985 if q>=2 and q%4>=2 else .015))/8,1-(j+(.012 if q<4 else .985))/5) for q in range(8)]
                    o['uv']=lambda p,fn,o=o,U=U:U[int(((o.get('v0',o['v'])-p)**2).sum(1).argmin())]; o['q']=lambda p:True; nm(R.drop(o),'shingle'); y+=b
                top=end-.15
    def pole(R,y0,y1,parts=5,P=((-.17,-.14),(-.19,.02),(-.10,.17),(.09,.175),(.18,.03),(.165,-.14),(0,.0)),k=1.):
        v=[(R.xr+x*k*(1+.05*math.sin(3*y+i)),y,R.ap+z*k-R.sag(y)) for y in np.linspace(y0,y1,parts+1) for i,(x,z) in enumerate(P)]; m=len(P); n=len(v)
        o=R.h.solid(v,[tuple(range(m)),tuple(range(n-m,n))[::-1]]+[(m*i+j,m*i+(j+1)%m,m*i+m+(j+1)%m,m*i+m+j) for i in range(parts) for j in range(m)],OAK); R.h._volume(o); o['ax']=V(0,1,0); return nm(o,'pole')
def framed(h,pl,a,b,z0,z1,lint,sill,jl,jr,cross=True,deep=.0,far=False):
    """window with a frame of four timbers on the wall. pl: (point of the wall, along, outwards); lint and sill: (from, to, below, above); jl, jr: outer sides of the posts"""
    O,U_,N=pl
    def b_(u0,u1,n0,n1,z0,z1,name,c=OAK,ax=None): A=O+U_*u0+N*n0; B=O+U_*u1+N*n1; o=h.B(*sorted((A[0],B[0])),*sorted((A[1],B[1])),z0,z1,name,c); return o
    b_(a-.02,b+.02,-.05,.012,z0-.02,z1+.02,'pane',PANE)
    if far: b_(lint[0]+.05,lint[1]-.05,-.05,.05,*lint[2:],'frame'); return
    b_(jl,a,-.05,.07,sill[3]-.004,lint[2]+.004,'frame'); b_(b,jr,-.05,.07,sill[3]-.004,lint[2]+.004,'frame'); b_(*lint[:2],-.05,.11,*lint[2:],'frame'); b_(*sill[:2],-.05,.12,*sill[2:],'frame')
    if cross: m,z=(a+b)/2,(z0+z1)/2; b_(m-.02,m+.02,-.03,.04,z0-.05,z1+.05,'bars'); b_(a-.03,b+.03,-.03,.036,z-.02,z+.02,'bars')
def far_tones(h):
    """plain faces of the far version take the mean tone of their picture, joints included"""
    for o in h.solids: o['c']=[tone(c,dict(b=.945,v=.945,s=.915).get(c.split('@')[1][0],1.)) if '@' in c else c for c in o['c']]
