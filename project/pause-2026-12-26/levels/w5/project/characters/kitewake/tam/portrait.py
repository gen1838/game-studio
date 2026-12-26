"""The two talking portraits, 640 x 800, transparent, drawn from the model. python3 portrait.py <folder>"""
import sys,numpy as np,look,toon as T,posing as G,shape as S
from PIL import Image
P=look.build();out=sys.argv[1] if len(sys.argv)>1 else '.'
for name,pose,face,az in(('tam','stand','calm',16),('tam-afraid','afraid','afraid',14)):
    R,Tr=G.bones(getattr(G,pose)());M=[p for p in G.moved(P,R,Tr) if p['obj']!='scarf'];h=G.skin(dict(V=(S.HEAD if hasattr(S,'HEAD') else np.array([0,-.006,1.385]))[None],W={'Head':np.ones(1)}),R,Tr)[0]
    im=T.view(T.merge(M),az,1,np.array([h[0],h[1],h[2]-.045]),.80,640,800,face=Image.open(f'face-{face}-big.png'),line=3.2,shadow=False,alpha=True)
    im.save(f'{out}/{name}.png',optimize=True);print(name,im.size,im.mode,im.getchannel('A').getextrema())
