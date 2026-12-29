import vesna as B,cross as X,numpy as np
from vesna import S,G
P=B.build();st=[p for p in P if p['name'] in X.PINNED];sl=[p for p in P if p['name'].startswith('sleeve')]
def run(Q,tag):
    st=[p for p in Q if p['name'] in X.PINNED];sl=[p for p in Q if p['name'].startswith('sleeve')]
    for i,a in enumerate(st):
        for b in sl:
            h=np.concatenate([X.hits(a['V'],X.edges(a['F']),b['V'],X.tris(b['F']))[0],X.hits(b['V'],X.edges(b['F']),a['V'],X.tris(a['F']))[0]])
            if len(h): print(tag,a['name'],b['name'],len(h),h.min(0).round(4),h.max(0).round(4))
run(P,'rest')
for n in('stand','hang','caught'): R,T=G.bones(getattr(B,n)());run(G.moved(P,R,T),n)
