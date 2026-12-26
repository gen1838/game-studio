import json,struct,sys
import numpy as np
sys.argv=[0,'barn/look/models/barnaby_pilot.glb']
src=open('skin.py').read().split("for nd in")[0]; exec(src)
for nd in j['nodes']:
    if nd['name'] not in('pilot','head'): continue
    for p in j['meshes'][nd['mesh']]['primitives']:
        P=acc(p['attributes']['POSITION']);C=acc(p['attributes']['COLOR_0']);I=acc(p['indices']).astype(int).reshape(-1,3)
        _,w=np.unique(P.round(5),axis=0,return_inverse=True); w=w.ravel(); par=np.arange(w.max()+1)
        def f(a):
            while par[a]!=a: par[a]=par[par[a]]; a=par[a]
            return a
        for t in w[I]:
            a,b,c=map(f,t); par[b]=a; par[f(c)]=a
        r=np.array([f(t[0]) for t in w[I]]); u,k,n=np.unique(r,return_inverse=True,return_counts=True)
        print(nd['name'],p['material'],'tris',len(I),'parts',len(u))
        rows=[]
        for q in range(len(u)):
            X=P[I[k==q]].reshape(-1,3); rows.append((n[q],(X.max(0)-X.min(0)).max(),X.mean(0).round(2).tolist(),(C[I[k==q]].reshape(-1,C.shape[1]).mean(0)).round(2).tolist()))
        rows.sort(key=lambda r:-r[0])
        for r_ in rows[:14]: print('  ',r_[0],round(r_[1],3),r_[2],r_[3])
        for lim in(.03,.05,.08,.12,.2): print('   smaller than',lim,sum(r_[0] for r_ in rows if r_[1]<lim))
