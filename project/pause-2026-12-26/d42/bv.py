"""quick look at Barnaby's head: from the drawing, and from behind on the left. python3 bv.py out.png"""
import sys;W='/tmp/claude-0/s/599889995537/scratchpad/';sys.path[:0]=[W+'tam-game',W+'bh'];import numpy as np,bform as B,bhead as H,toon as T
from PIL import Image
def render(parts,R,c,span,w,h,face):
    P=[]
    for p in parts:
        q=dict(p);q['V']=(p['V']-c)@R.T;q['NV']=None if p.get('NV') is None else p['NV']@R.T;q.setdefault('A',np.zeros(len(p['V'])));q.setdefault('S',[]);q.setdefault('UV',None);q['obj']='head';P.append(q)
    return T.view(T.merge(P),0,0,np.zeros(3),span,w,h,face=face)
def Rz(a): a=np.radians(a);c,s=np.cos(a),np.sin(a);return np.array([[c,-s,0],[s,c,0],[0,0,1.]])
P=H.head();f=Image.open(W+'bh/barnaby_face_calm.png');o=Image.new('RGB',(2100,1400));c=np.array([0,0,.17])
CAM=np.stack([B.ROWU/B.s_,B.VIEW,-B.ROWV/B.s_])
o.paste(render(P,CAM,c,.40,700,700,f),(0,0))
for i,a in enumerate((90,115,135,155,-135)): i+=1;o.paste(render(P,Rz(-a),c,.40,700,700,f),(700*(i%3),700*(i//3)))
o.save(sys.argv[1]);print(sum(len(q)-2 for p in P for q in p['F']))
