import sys,numpy as np,shape as S,headshape as H,toon as T
def build():
    S.parts.clear();S.jacket();S.sleeves();S.legs();S.boots();S.hands();S.wrap();S.tail();S.bell();S.harness();S.satchel();H.face();H.hair();H.band();return S.parts
if __name__=='__main__':
    P=build();print('tris',T.tris(P),{o:T.tris([p for p in P if p['obj']==o]) for o in('pilot','head','scarf','bell')},'locks',sum(p['name']=='lock' for p in P))
    for p in P:
        d=[(f[i],f[(i+1)%len(f)]) for f in p['F'] for i in range(len(f))];s=set(d)
        if len(s)!=len(d) or any((b,a) not in s for a,b in d): print('open part',p['name'])
