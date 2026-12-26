"""Clothes as layers over one shared body surface. Every layer is the same surface at its own distance, a closed body with thickness, and all layers use the same bone weights,
so an outer layer cannot be crossed by an inner one when the body bends. numpy only."""
import numpy as np
import shape as S
from shape import nrm,sm,part
class Torso:
    """rows: z, half width, front, back (metres). u: angle in radians, 0 = front, + = his left. weight(P) -> bone weights"""
    def __init__(s,rows,cy,weight,ex=2.5):
        q=np.array(rows,float);s.cy,s.ex,s.weight=cy,ex,weight;z=np.linspace(q[0,0],q[-1,0],1200);m=np.zeros_like(q);h=np.diff(q[:,0]);d=np.diff(q,axis=0)/h[:,None]
        m[1:-1]=np.where(d[1:]*d[:-1]>0,2*d[1:]*d[:-1]/np.where(d[1:]+d[:-1]==0,1,d[1:]+d[:-1]),0);m[0],m[-1]=d[0],d[-1];i=np.clip(np.searchsorted(q[:,0],z)-1,0,len(h)-1);t=((z-q[i,0])/h[i])[:,None];H=h[i][:,None]
        s.t=(2*t**3-3*t**2+1)*q[i]+(t**3-2*t**2+t)*H*m[i]+(-2*t**3+3*t**2)*q[i+1]+(t**3-t**2)*H*m[i+1];s.t[:,0]=z
    def at(s,u,z):
        u,z=np.broadcast_arrays(np.asarray(u,float),np.asarray(z,float));w,f,b=(np.interp(z,s.t[:,0],s.t[:,k]) for k in(1,2,3));e=2/s.ex;sn,cs=np.sin(u),np.cos(u);p=lambda v:np.sign(v)*np.abs(v)**e
        return np.stack([p(sn)*w,s.cy-np.where(cs>0,f,b)*p(cs),z],-1)
    def normal(s,u,z):
        # from the implicit form: smooth also where the corners of the ring are
        P=s.at(u,z);z=P[...,2];o=[]
        def g(P):
            w,f,b=(np.interp(P[...,2],s.t[:,0],s.t[:,k]) for k in(1,2,3));y=P[...,1]-s.cy;return (np.abs(P[...,0]/w)**s.ex+np.abs(y/np.where(y<0,f,b))**s.ex)**(1/s.ex)
        for k in range(3): d=np.zeros(3);d[k]=.002;o.append(g(P+d)-g(P-d))
        n=np.stack(o,-1);top=P[...,2]>s.t[-1,0]-.003;n[...,2]=np.where(top,np.abs(n[...,2]),n[...,2]);return nrm(n)
    def on(s,u,z,off=0.): return s.at(u,z)+s.normal(u,z)*np.asarray(off,float)[...,None]
    def u_of_x(s,x,z,front=True):
        w=np.interp(z,s.t[:,0],s.t[:,1]);r=np.clip(np.asarray(x,float)/w,-1,1);u=np.arcsin(np.sign(r)*np.abs(r)**(s.ex/2));return u if front else np.pi-u
def cut(uv,F,g):
    """keeps the side g>0 of a mesh in the (u,z) plane; g works on (n,2) points. Points near the line are moved onto it, so no splinters arise"""
    uv=np.array(uv,float);G=g(uv);E={(min(a,b),max(a,b)) for f in F for a,b in zip(f,f[1:]+f[:1])};best={}
    def cross(a,b):
        lo,hi=0.,1.
        for _ in range(26):
            m=(lo+hi)/2
            if (g((uv[a]+(uv[b]-uv[a])*m)[None])[0]>0)==(G[a]>0): lo=m
            else: hi=m
        return (lo+hi)/2
    X={e:cross(*e) for e in E if (G[e[0]]>0)!=(G[e[1]]>0)}
    for (a,b),t in X.items():
        for i,k,o in((a,t,b),(b,1-t,a)):
            if k<.34 and k<best.get(i,(9,))[0]: best[i]=(k,o)
    new=uv.copy()
    for i,(k,o) in best.items(): new[i]=uv[i]+(uv[o]-uv[i])*k;G[i]=0
    uv=new;pts=list(uv);mid={}
    def split(a,b):
        e=(min(a,b),max(a,b))
        if e not in mid:
            lo,hi=0.,1.;p,q=uv[e[0]],uv[e[1]];s0=g(p[None])[0]>0 if G[e[0]]!=0 else None
            for _ in range(26):
                m=(lo+hi)/2
                if (g((p+(q-p)*m)[None])[0]>0)==(G[e[0]]>0): lo=m
                else: hi=m
            mid[e]=len(pts);pts.append(p+(q-p)*(lo+hi)/2)
        return mid[e]
    out=[]
    for f in F:
        if all(G[i]>=0 for i in f) and any(G[i]>0 for i in f): out.append(list(f));continue
        if all(G[i]<=0 for i in f): continue
        r=[]
        for a,b in zip(f,f[1:]+f[:1]):
            if G[a]>=0: r.append(a)
            if G[a]*G[b]<0: r.append(split(a,b))
        if len(r)>2: out.append(r)
    use=sorted({i for f in out for i in f});m={i:k for k,i in enumerate(use)};return np.array(pts)[use],[[m[i] for i in f] for f in out]
def grid(us,zs,closed=False):
    """us: (rows, n) angles for each height, zs: heights"""
    us=np.asarray(us,float);m,n=us.shape;uv=np.stack([us,np.repeat(np.asarray(zs,float)[:,None],n,1)],-1).reshape(-1,2);q=n if closed else n-1
    return uv,[[i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j] for i in range(m-1) for j in range(q)]
def shell(T,name,uv,F,out,inn,col,obj='pilot',colin=None,W=None):
    """closed body with thickness between the distances inn and out (numbers or functions of the points)"""
    P=T.at(uv[:,0],uv[:,1]);N=T.normal(uv[:,0],uv[:,1]);f=lambda q:np.broadcast_to(np.asarray(q(P,uv) if callable(q) else q,float),len(P))[:,None];n=len(P);V=np.concatenate([P+N*f(out),P+N*f(inn)]);d={}
    for q in F:
        for a,b in zip(q,q[1:]+q[:1]): d[(a,b)]=1
    B=[e for e in d if (e[1],e[0]) not in d];G=[tuple(q) for q in F]+[tuple(i+n for i in q[::-1]) for q in F]+[(b,a,a+n,b+n) for a,b in B];c=[col(P[list(q)].mean(0)) if callable(col) else col for q in F]
    w=T.weight(P) if W is None else W(P);w={k:np.concatenate([v,v]) for k,v in w.items()};return part(obj,name,V,G,c+[colin or c[0]]*(len(F)+len(B)),w,S=[e for a,b in B for e in((a,b),(a+n,b+n))])
def plate(T,name,L,R,off,th,cols,bulge=0.,obj='pilot',edge=None,notch=0.,ws=None):
    """a flat piece lying on the body: L and R are rows of (u,z) along its two edges, cols one colour for each lengthwise strip"""
    L,R=np.asarray(L,float),np.asarray(R,float);m,k=len(L),len(cols);t=np.linspace(0,1,k+1) if ws is None else np.append(0,np.cumsum(ws))/np.sum(ws);uv=(L[:,None]*(1-t)[None,:,None]+R[:,None]*t[None,:,None]);uv[-1,:,1]+=notch*(1-np.abs(2*t-1));uv=uv.reshape(-1,2);th=np.repeat(np.broadcast_to(np.asarray(th,float),m),k+1);o=np.broadcast_to(np.asarray(off,float),m)[:,None]+bulge*(1-(2*t-1)**2)[None];o=o.ravel();P=T.at(uv[:,0],uv[:,1]);N=T.normal(uv[:,0],uv[:,1]);n=len(P)
    V=np.concatenate([P+N*(o+th)[:,None],P+N*o[:,None]]);F=[];c=[]
    for i in range(m-1):
        for j in range(k): a=i*(k+1)+j;F.append((a,a+1,a+k+2,a+k+1));c.append(cols[j])
    B=[e for f in F for e in zip(f,f[1:]+f[:1])];s=set(B);B=[e for e in B if (e[1],e[0]) not in s];F=F+[tuple(i+n for i in f[::-1]) for f in F]+[(b,a,a+n,b+n) for a,b in B];w=T.weight(P)
    return part(obj,name,V,F,c+c+[edge or cols[0]]*len(B),{q:np.concatenate([v,v]) for q,v in w.items()},S=[e for a,b in B for e in((a,b),(a+n,b+n))])
def disc(T,name,c,r,off,h,col,k=14,obj='pilot',rows=((0,1.),(.7,1.),(1.,.84)),colors=None,ph=0.,wave=0.):
    """a round flat thing standing on the body at (u,z). The whole of it moves with the body under its middle"""
    p=T.on(c[0],c[1],off);n=T.normal(c[0],c[1]);u=nrm(np.cross([0,0,1.],n));v=np.cross(n,u);t=np.arange(k)*2*np.pi/k+ph;r=r*(1-wave*(np.arange(k)%2));V,F=S.loft(np.array([p+n*q*h+np.outer(np.cos(t)*r*f,u)+np.outer(np.sin(t)*r*f,v) for q,f in rows]));w=T.weight(T.at(c[0],c[1])[None]);return part(obj,name,V,F,colors(len(F),k) if colors else col,{q:np.full(len(V),x[0]) for q,x in w.items()},S=S.rowedges(1,k)+S.rowedges(0,k))
class Drawing:
    """from a point of the approved picture to the place on the body it shows"""
    def __init__(s,T,mid,top,ztop,mpp,turn): s.T,s.mid,s.top,s.ztop,s.k,s.a=T,mid,top,ztop,mpp,np.radians(turn)
    def z(s,y): return s.ztop-(y-s.top)*s.k
    def __call__(s,x,y,off=0.):
        z=s.z(y);u=np.radians(np.linspace(-125,125,5001));P=s.T.on(u,np.full(len(u),z),np.full(len(u),off));N=s.T.normal(u,np.full(len(u),z));see=N[:,0]*np.sin(s.a)-N[:,1]*np.cos(s.a)>0;e=np.abs(P[:,0]*np.cos(s.a)+P[:,1]*np.sin(s.a)-(x-s.mid)*s.k)+(~see)*9;return np.array([u[e.argmin()],z])
    def many(s,pts,off=0.): return np.array([s(x,y,off) for x,y in pts])
