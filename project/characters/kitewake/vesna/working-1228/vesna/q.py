"""quick look: q.py body|legs → _q.png : drawing, model from the drawing's side, front, back"""
import sys,time,vesna as B,toon as TN,numpy as np
from vesna import G
from PIL import Image
D=Image.open('/home/user/game-studio/project/kitewake/new-designs/vesna-gemini.png').convert('RGB')
def go(kind='body',poses=('stand',),name='_q.png'):
    P=[p for p in B.build() if p['obj']!='head' or p['name']=='skull'];R,T=G.bones(B.stand());Q=G.moved(P,R,T);M=TN.merge(Q);M2=TN.merge([p for p in Q if p['obj']!='pot'])
    z,h=(1.22,.56) if kind=='body' else (.89,1.12) if kind=='all' else (.72,.80);k=h/B.MPP;y=249.2+(1.447-z)/B.MPP;c=(440-k/2,y-k/2,440+k/2,y+k/2);n=700
    o=[D.crop(tuple(int(v) for v in c)).resize((n,n),3)];o+=[TN.view(m,az,el,np.array([0,0,z]),h,n,n,persp=8.,ss=1,line=1.6) for m,az,el in((M,23,0),(M2,0,2),(M2,180,4))]
    im=Image.new('RGB',(n*4,n));[im.paste(q,(n*i,0)) for i,q in enumerate(o)];im.save(name);print('tris',TN.tris([p for p in B.S.parts if p['obj']!='pot']),TN.tris([p for p in B.S.parts if p['obj']=='pot']))
if __name__=='__main__': t=time.time();go(*(sys.argv[1:2]));print('%.0f s'%(time.time()-t))
