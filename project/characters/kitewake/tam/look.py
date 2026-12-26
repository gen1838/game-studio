import sys,numpy as np,shape as S,headshape as H,toon as T
from PIL import Image
def build():
    S.parts.clear();S.jacket();S.sleeves();S.legs();S.boots();S.hands();S.wrap();S.tail();S.bell();S.harness();S.satchel();H.face();H.hair();H.band();return S.parts
if __name__=='__main__':
    P=build();print('tris',T.tris(P),{o:T.tris([p for p in P if p['obj']==o]) for o in('pilot','head','scarf','bell')},'locks',sum(p['name']=='lock' for p in P))
    for p in P:
        e=T.edgemap(p['F']);bad=[k for k,v in e.items() if len(v)!=2]
        d=[(f[i],f[(i+1)%len(f)]) for f in p['F'] for i in range(len(f))];sd=set(d);bad+=[k for k in d if (k[1],k[0]) not in sd]
        if bad: print('open',p['name'],len(bad))
    Q=[p for p in P if p['obj']!='scarf'];M=T.merge(Q);c=np.array([0,0,.86]);ims=[T.view(M,a,3,c,1.9,460,860) for a in(0,38,180)]
    o=Image.new('RGB',(1380,860));[o.paste(i,(k*460,0)) for k,i in enumerate(ims)];o.save('_rest.png')
