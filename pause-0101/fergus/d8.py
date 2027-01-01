import numpy as np,fergus as B,cross as X,sys
B.FIT={k:v for k,v in B.FIT.items() if k=='rest'}
for at in('hang','rope'):
    P=B.build(True);Q=B.posed(P,at);ck=next(q for q in Q if q['name']=='cloak');n=len(ck['V'])//2;uv=B.cloak.made[1];O=B.cloak.made[0]['V'][:n]
    E=X.edges(B.cloak.made[2]);L=np.linalg.norm(ck['V'][E[:,0]]-ck['V'][E[:,1]],axis=1)/np.linalg.norm(O[E[:,0]]-O[E[:,1]],axis=1);i=np.argsort(-L)[:12];print(at,'stretch',np.percentile(L,[1,50,95,99,100]).round(2),[(uv[E[j,0]].round(2).tolist(),L[j].round(2)) for j in i[:8]])
    for q in Q:
        if not q['name'].startswith('sleeve'): continue
        for nm,V,F in(('outer',ck['V'][:n],B.cloak.made[2]),('inner',ck['V'][n:],B.cloak.made[2])):
            p1,_=X.hits(q['V'],X.edges(q['F']),V,X.tris(F));p2,e2=X.hits(V,E,q['V'],X.tris(q['F']))
            print(at,q['name'],nm,len(p1),len(p2),'cloth edges at uv',uv[E[e2,0]].round(2).tolist()[:14] if len(p2) else '',(p1.min(0).round(2),p1.max(0).round(2)) if len(p1) else '')
