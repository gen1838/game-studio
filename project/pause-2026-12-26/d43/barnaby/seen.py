import sys,barnaby as B,toon as T,numpy as np
from barnaby import G
from PIL import Image
f=Image.open(B.HERE+'/barnaby_face_calm.png');P=B.build();n=T.tris(P);o=Image.new('RGB',(2400,1200));R,Tr=G.bones(B.stand());M=T.merge(G.moved(P,R,Tr));print('tris',n)
from collections import Counter
c=Counter()
for p in P: c[p['name']]+=T.tris([p])
print(c.most_common(14))
for p in P:
    d=[(q[i],q[(i+1)%len(q)]) for q in p['F'] for i in range(len(q))];s=set(d);bad=[k for k in d if (k[1],k[0]) not in s];w=sum(p['W'].values())
    if bad or not np.isfinite(p['V']).all() or np.abs(w-1).max()>1e-6: print('open or bad',p['name'],len(bad))
im=Image.open('/home/user/game-studio/project/kitewake/new-designs/barnaby-gemini.png').convert('RGB').crop((270,190,610,615)).resize((960,1200),3);o.paste(im,(0,0));L=[24,-24]
if len(sys.argv)>1: L=[int(a) for a in sys.argv[1].split(',')]
for i,az in enumerate(L): o.paste(T.view(M,az,3,np.array([0,0,1.23]),.764,720,1200,face=f),(960+720*i,0))
o.save(B.HERE+'/../_b.png')
