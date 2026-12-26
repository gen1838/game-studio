# where exactly, and how deep, does the sleeve come through the vest
import numpy as np,barnaby as B,cross as X
from barnaby import S,G
poses={n:G.bones(f()) for n,f in(('stand',B.stand),('hang',B.hang),('lost',B.lost))}
P=[p for p in B.build() if p['name'] not in('lock','burn','mass','lines','glint','ear')]
for a,b,t in(('hang','lost',.75),('hang','lost',.875),('lost','stand',.75),('lost','stand',.875),('hang','lost',.625),('hang','lost',1.),('lost','stand',.625)):
    R,Tr=X.between(poses[a],poses[b],t);Q=G.moved(P,R,Tr);v=[p for p in Q if p['name']=='vest']
    for s in('Left','Right'):
        q=[p for p in Q if p['name']=='sleeve'+s][0];pt=[]
        for p in v: pt+=[X.hits(p['V'],X.edges(p['F']),q['V'],X.tris(q['F']))[0],X.hits(q['V'],X.edges(q['F']),p['V'],X.tris(p['F']))[0]]
        pt=np.concatenate(pt)
        if not len(pt): continue
        ok=X.fair(P,Q,{'vest','sleeve'},pt,R,Tr);vis=X.seen(Q,pt);bad=vis&~ok
        if not bad.any(): continue
        d=np.sqrt(((pt[bad][:,None]-q['V'][None])**2).sum(2));i=d.argmin(1);re=X.rest_of(P,Q,'vest',pt[bad])
        # depth: distance of the sleeve corners near the place from the vest's plane
        W=np.concatenate([p['V'][X.tris(p['F'])] for p in v]);cen=W.mean(1);nn=np.cross(W[:,1]-W[:,0],W[:,2]-W[:,0]);nn/=np.linalg.norm(nn,axis=1)[:,None]+1e-12
        print(a,b,t,s,'BAD',int(bad.sum()));continue
        for k,(c,j) in enumerate(zip(pt[bad],i)):
            near=np.linalg.norm(q['V']-c,axis=1)<.03;tj=np.linalg.norm(cen-c,axis=1).argmin();h=(q['V'][near]-c)@nn[tj]
            print('  at',c.round(3),'rest vest',re[k].round(3),'ring',j//18,'corner',j%18,'beyond vest mm',(h*1000).round(1)[:8])
