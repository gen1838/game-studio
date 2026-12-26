import sys;sys.path[:0]=['../tam-game','.']
import vhead as H,numpy as np
H.comb();P=H.comb.R;a=P[:-1];b=np.roll(P,-1,1)[:-1];c=np.roll(P,-1,1)[1:];d=P[1:];S=H.softn(((a+b+c+d)/4).reshape(-1,3)).reshape(a.shape)
q=(H.nrm(np.cross(b-a,d-a))*S).sum(-1);q2=(H.nrm(np.cross(b-c,d-c))*S).sum(-1);q2*=np.sign(np.median(q2))
print('folded per row',((q<0)|(q2<0)).sum(1),'steep',((q<.45)|(q2<.45)).sum(1))
