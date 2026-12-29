"""python3 check_free.py <triangles.bin> : does new rock keep the Gorge's free space and its walls?
triangles.bin: little-endian float32, x y z of each corner, world metres, triangles one after another (like
grey-rock.bin). Only triangles within x -300..-20, y 60..275, z -190..60 matter; leave ropes and people out.
1. TOO FAR IN: points of the rock more than 1 m inside the free space. Must be 0.
2. WALL MISSING: places where the grey wall stood and no new rock is within 3 m. In "bay" and "last bend" must be 0."""
import os,sys,numpy as np
here=os.path.dirname(os.path.abspath(__file__)); d=np.load(here+'/free-space.npz'); g=d['free'].astype('f4'); lo=d['lo']; C=float(d['c']); n=np.array(g.shape)
def points(T,step=1.2):
    out=[]
    for a,b,c in T:
        k=int(max(np.linalg.norm(b-a),np.linalg.norm(c-a),np.linalg.norm(c-b))/step)+1
        u,v=np.meshgrid(np.arange(k+1)/k,np.arange(k+1)/k); m=u+v<=1.0001; u,v=u[m][:,None],v[m][:,None]; out.append(a+(b-a)*u+(c-a)*v)
    return np.concatenate(out)
def depth(P):
    q=(P-lo)/C; i=np.floor(q).astype(int); ok=((i>=0)&(i<n-1)).all(1); r=np.full(len(P),-9.); i=i[ok]; t=q[ok]-i; s=0
    for a in (0,1):
        for b in (0,1):
            for c in (0,1): s=s+g[i[:,0]+a,i[:,1]+b,i[:,2]+c]*(t[:,0] if a else 1-t[:,0])*(t[:,1] if b else 1-t[:,1])*(t[:,2] if c else 1-t[:,2])
    r[ok]=s; return r
T=np.fromfile(sys.argv[1],'<f4').reshape(-1,3,3); hi=lo+C*n; T=T[((T.max(1)>lo)&(T.min(1)<hi)).all(1)]
P=points(T); D=depth(P); bad=P[D>1.0]
print(len(T),'triangles in the box'); print('1. TOO FAR IN:',len(bad),'points' if len(bad) else 'points, good')
seen=set()
for p in bad[np.argsort(-D[D>1.0])]:
    key=tuple((p//10).astype(int))
    if key not in seen: seen.add(key); print('   near',p.round(1),'%.1f m in'%depth(p[None])[0])
    if len(seen)>=25: break
G=points(np.fromfile(here+'/grey-rock.bin','<f4').reshape(-1,3,3),2.0); G=G[np.abs(depth(G))<2.0] # only what faces the free space
cell=3.0; have=set(map(tuple,np.unique(np.floor(P/cell).astype(int),axis=0)))
K=np.floor(G/cell).astype(int); near=np.zeros(len(G),bool)
for a in (-1,0,1):
    for b in (-1,0,1):
        for c in (-1,0,1): near|=np.fromiter((tuple(k) in have for k in K+[a,b,c]),bool,len(K))
away=G[~near]
places={'bay':lambda p:(p[:,2]<-119)&(p[:,0]>-145),'last bend':lambda p:(p[:,2]<-98)&(p[:,0]<=-90)&(p[:,2]>=-119),'elsewhere':lambda p:np.ones(len(p),bool)}
print('2. WALL MISSING:'); rest=away
for name,at in places.items():
    m=at(rest); here_=rest[m]; rest=rest[~m]; print('   %-10s %d points%s'%(name,len(here_),(', around '+str(here_.mean(0).round())) if len(here_) else ', good'))
