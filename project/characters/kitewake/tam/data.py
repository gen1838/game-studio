"""Writes every part, posed and not posed, for build.py (Blender has no Pillow)."""
import numpy as np,pickle,look,toon as T,shape as S,posing as G
P=look.build();o=dict(parts=[],J=S.J,PAR=S.PAR,ORD=G.ORD,poses={},scarf0=S.SCARF0,bell0=S.BELL0,far=None)
for p in P: o['parts'].append({k:p.get(k) for k in('obj','name','V','F','C','A','S','W','UV','NV','nface')})
for n in('stand','hang','afraid'): R,Tr=G.bones(getattr(G,n)());o['poses'][n]=(R,Tr)
pickle.dump(o,open('parts.pkl','wb'));print('tris',T.tris(P))
