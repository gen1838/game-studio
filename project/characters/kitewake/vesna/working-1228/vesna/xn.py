import vesna as B,cross as X,numpy as np
from vesna import S,G
P=B.build();import re,inspect
def n(a,b,k=None):
    src=inspect.getsource(B.hang).replace("'Neck':rx(-20),'Head':rx(-24)","'Neck':rx(%d),'Head':rx(%d)"%(a,b));d={};exec(src,B.__dict__,d);R,T=G.bones(d['hang']());Q=G.moved(P,R,T);c=0
    for a_ in Q:
        if a_['name']not in('skull','neck'): continue
        for b_ in Q:
            if b_['name']!='inner' and b_['name']!='collar': continue
            c+=len(X.hits(a_['V'],X.edges(a_['F']),b_['V'],X.tris(b_['F']))[0])+len(X.hits(b_['V'],X.edges(b_['F']),a_['V'],X.tris(a_['F']))[0])
    return c
for a,b in((-20,-24),(-23,-21)): print(a,b,n(a,b))
