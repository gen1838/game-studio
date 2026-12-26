"""Outlines -> rounded closed solids. Needs mathutils (Blender's python): python hairmesh.py  ->  hairmesh.pkl"""
import os,sys,pickle,numpy as np,bpy
from mathutils.geometry import delaunay_2d_cdt as CDT
from mathutils import Vector
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import hairtrace as T
def smooth(P,tol=.10,step=8):
    """a soft closed line through the points, sharp at the marked ones; as few places as the tolerance (pixels) allows"""
    n=len(P);c=[len(p)>2 for p in P];Q=np.array([p[:2] for p in P],float);o=[]
    for i in range(n):
        b,cc=Q[i],Q[(i+1)%n];a=Q[i-1] if not c[i] else 2*b-cc;d=Q[(i+2)%n] if not c[(i+1)%n] else 2*cc-b
        for t in np.arange(step)/step: o.append(.5*(2*b+(cc-a)*t+(2*a-5*b+4*cc-d)*t*t+(3*b-a-3*cc+d)*t**3))
    o=np.array(o);keep=[i*step for i in range(n) if c[i]] or [0,len(o)//2]
    def dp(i,j):
        q=o[np.arange(i,j+1)%len(o)];d=q[-1]-q[0];L=np.hypot(*d)
        h=np.abs((q[:,0]-q[0,0])*d[1]-(q[:,1]-q[0,1])*d[0])/L if L>1e-9 else np.hypot(*(q-q[0]).T);k=int(h.argmax())
        return [i] if h[k]<tol or j-i<2 else dp(i,i+k)+dp(i+k,j)
    r=[]
    for a,b in zip(keep,keep[1:]+[keep[0]+len(o)]): r+=dp(a,b)
    return o[np.array(r)%len(o)]
def loop(m):
    """the edge line of a finished mesh, with the places where paint meets it"""
    e={}
    for t in m['f']:
        for a,b in zip(t,np.roll(t,-1)): e[(a,b)]=1
    n={a:b for a,b in e if (b,a) not in e};s=next(iter(n));o=[s]
    while n[o[-1]]!=s: o.append(n[o[-1]])
    assert len(o)==len(n),(len(o),len(n));q=m['p'][o];return q
def inside(p,P):
    x,y=p[:,0,None],p[:,1,None];a,b=P,np.roll(P,-1,0);c=((a[:,1]>y)!=(b[:,1]>y))&(x<(b[:,0]-a[:,0])*(y-a[:,1])/np.where(b[:,1]==a[:,1],1e-9,b[:,1]-a[:,1])+a[:,0]);return c.sum(1)%2==1
def dist(p,P):
    a,b=P,np.roll(P,-1,0);d=b-a;t=np.clip(((p[:,None]-a)*d).sum(2)/np.maximum((d*d).sum(1),1e-12),0,1);return np.sqrt((((a+t[...,None]*d)-p[:,None])**2).sum(2).min(1))
def mesh(P,grid=4.,rows=(1.1,3.2),paint=()):
    """triangles inside the outline P, with painted outlines cut in. returns points, triangles, index of the paint of every triangle (-1: none), distance to the edge, number of edge points"""
    n=len(P);V=[*P];E=[(i,(i+1)%n) for i in range(n)];X=[]
    for q in paint:
        o=len(V);m=len(q);V+=[*q];E+=[(o+i,o+(i+1)%m) for i in range(m)]
    for r in rows:                      # rows that follow the edge, so that it is round
        a,b=np.roll(P,1,0),np.roll(P,-1,0);d=b-a;d/=np.maximum(np.hypot(*d.T),1e-9)[:,None]
        for s in(1,-1): q=P+np.stack([-d[:,1],d[:,0]],1)*r*s;X.append(q[inside(q,P)&(dist(q,P)>r*.80)])
    lo,hi=P.min(0),P.max(0);gy=np.arange(lo[1],hi[1]+grid,grid*.87);g=np.array([(x+(k%2)*grid/2,y) for k,y in enumerate(gy) for x in np.arange(lo[0],hi[0]+grid,grid)]);X.append(g[inside(g,P)&(dist(g,P)>max(rows)+grid*.45)])
    keep=[];far=np.array(V)
    for q in np.concatenate(X):
        s=min(1.,.0+grid*.32)
        if np.min(((np.array(keep) if keep else far)-q)**2 @ np.ones(2))>s*s and np.min((far-q)**2@np.ones(2))>.36: keep.append(q)
    V+=keep;v,e,f,*_=CDT([Vector(map(float,p)) for p in V],E,[],0,1e-5);v=np.array([list(p) for p in v]);f=np.array([t for t in f if len(t)==3]);c=v[f].mean(1);ok=inside(c,P);f=f[ok];c=c[ok]
    k=np.full(len(f),-1)
    for i,q in enumerate(paint): k[inside(c,q)]=i
    d=dist(v,P);d[d<1e-4]=0;return dict(p=v,f=f,k=k,d=d)
def split(m,P):
    """no edge may run straight from rim to rim on this side too: gets a place in its middle"""
    p=[*m['p']];F=[tuple(int(i) for i in t) for t in m['f']];rim={i for i,d in enumerate(m['d']) if d==0};kk=list(m['k'])
    while True:
        e={}
        for k,t in enumerate(F):
            for i in range(3): e.setdefault(tuple(sorted((t[i],t[(i+1)%3]))),[]).append(k)
        c=next((q for q,k in e.items() if len(k)==2 and q[0] in rim and q[1] in rim),None)
        if c is None: break
        n=len(p);p.append((p[c[0]]+p[c[1]])/2);G=[];K=[]
        for k in e[c]:
            t=F[k];K.append(kk[k]);K.append(kk[k]);i=next(i for i in range(3) if {t[i],t[(i+1)%3]}==set(c));a,b,q=t[i],t[(i+1)%3],t[(i+2)%3];G+=[(a,n,q),(n,b,q)]
        F=[t for k,t in enumerate(F) if k not in e[c]]+G;kk=[q for k,q in enumerate(kk) if k not in e[c]]+K
    p=np.array(p);d=dist(p,P);d[len(m['p']):]=np.maximum(d[len(m['p']):],1e-3);d[:len(m['p'])]=m['d'];return dict(p=p,f=np.array(F),k=np.array(kk),d=d)
if __name__=='__main__':
    o={};mir=lambda q:[(2*1156-x[0]-(1156-335.9),*x[1:]) for x in q]      # back view -> front view
    S=[smooth(mir(q)) for q in [T.BLOW]+T.BDARK+T.BLIGHT];B=smooth(T.BODY,.09)
    m=mesh(B,5.4,(1.1,3.4),S);f=mesh(loop(m),9.,(1.4,),[smooth(T.FLOW)]);o['body']=mesh(loop(f),5.4,(1.1,3.4),S);o['body']['nd']=len(T.BDARK);o['bodyfront']=split(f,B)
    P=smooth(mir(T.BOW),.07);a=mesh(P,3.4,(.9,2.4),[smooth(mir(x)) for x in T.BOWX+T.KNOT]);o['bow']=[(a,split(mesh(loop(a),9.,(1.4,)),P))]
    o['fringe']=[]
    pd=[smooth(q) for q in T.FDARK+T.FLIGHT]
    for i,(k,l,q) in enumerate(T.FRINGE):
        P=smooth(q,.07);use=[j for j,s in enumerate(pd) if inside(s,P).all() and i==max(a for a,(_,_,w) in enumerate(T.FRINGE) if inside(s,smooth(w,.07)).all())];a=mesh(P,3.6,(.9,2.4),[pd[j] for j in use]);a['light']=[j>=len(T.FDARK) for j in use];o['fringe'].append((k,l,a,split(mesh(loop(a),9.,(1.4,)),P)))
    pd=[smooth(q) for q in T.TDARK+T.TLIGHT];o['temple']=[]
    for k,l,q in T.TEMPLE:
        P=smooth(q,.07);use=[j for j,s in enumerate(pd) if inside(s,P).all()];a=mesh(P,3.6,(.9,2.4),[pd[j] for j in use]);a['light']=[j>=len(T.TDARK) for j in use];o['temple'].append((k,l,a,split(mesh(loop(a),9.,(1.4,)),P)))
    S=[smooth(q) for q in [T.SLOW]+T.SDARK+T.SLIGHT];P=smooth(T.BACK,.09);a=mesh(P,5.,(1.1,3.2),S);a['nd']=len(T.SDARK);o['back']=(a,split(mesh(loop(a),11.,(1.4,)),P))
    pickle.dump(o,open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'hairmesh.pkl'),'wb'))
    print('body',len(B),len(o['body']['f']),len(o['bodyfront']['f']),'fringe',[(len(a['f']),len(b['f']),a['light']) for _,_,a,b in o['fringe']],'temple',[(len(a['f']),a['light']) for _,_,a,b in o['temple']],'back',len(o['back'][0]['f']))
