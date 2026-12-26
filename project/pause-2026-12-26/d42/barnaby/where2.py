import numpy as np,barnaby as B,cross as X
from barnaby import S,G
poses={n:G.bones(f()) for n,f in(('hang',B.hang),('lost',B.lost))}
P=[p for p in B.build() if p['name'] in('vest','sleeveLeft')];r0=[p for p in P if p['name']=='vest'][0]
R,Tr=X.between(poses['hang'],poses['lost'],.75);Q=G.moved(P,R,Tr);v=[p for p in Q if p['name']=='vest'][0];q=[p for p in Q if p['name']=='sleeveLeft'][0]
for nm,A,C in(('vest edge in sleeve face',v,q),('sleeve edge in vest face',q,v)):
    E=X.edges(A['F']);T=X.tris(C['F'])
    for tt in T:
        pt,i=X.hits(A['V'],E,C['V'],tt[None])
        for c,k in zip(pt,i):
            if abs(c-[.233,-.176,1.188]).max()<.03:
                f=lambda p,ix:[(int(j//18),int(j%18)) for j in ix] if p is q else [tuple((r0['V'][j]*1000).round().astype(int)) for j in ix]
                print(nm,c.round(3),'edge',f(A,E[k]),'face',f(C,tt),'edge length mm',round(1000*np.linalg.norm(A['V'][E[k][0]]-A['V'][E[k][1]])))
j=[6*0+x for x in ()]
for ring in range(7):
    print('ring',ring,'corners 10-14',(q['V'][ring*18+10:ring*18+15]*1000).round().astype(int).tolist())
