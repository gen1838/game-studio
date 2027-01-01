import sys;sys.path.insert(0,'/tmp/claude-0/s/599889995537/scratchpad/fergus');import numpy as np,fergus as B,cross as X
from fergus import G
P=B.build(True);Q=B.posed(P,sys.argv[1]);M=X.layers(Q);N=list(M)
for i,g in enumerate(N):
    for h in N[:i]:
        if {g,h} in X.SEWN: continue
        for p in M[g]:
            for q in M[h]:
                pt=np.concatenate([X.hits(p['V'],X.edges(p['F']),q['V'],X.tris(q['F']))[0],X.hits(q['V'],X.edges(q['F']),p['V'],X.tris(p['F']))[0]])
                if len(pt):
                    v=pt[X.seen(Q,pt,500)]
                    if len(v): print(p['key'],q['key'],len(v),v.round(3)[::max(1,len(v)//6)].tolist())
