"""Barnaby's traced outlines -> flat triangle nets, with the painted shapes cut in. Needs mathutils (Blender's python)  ->  bhair.pkl
Unit: 14.5 picture units (2.9 mm), so that the tolerances of hairmesh.py hold."""
import os,sys,pickle,types,numpy as np
sys.modules.setdefault('hairtrace',types.ModuleType('hairtrace'))
import hairmesh as M,btrace as T,bform as B
U=14.5
def conv(q): return [(*(B.big(p[:2])/U),*p[2:]) for p in q]
def piece(q,grid=5.2,rows=(.9,2.6),back=10.):
    n,tone,lift,out,dark,light=q;P=M.smooth(conv(out),.10);S=[M.smooth(conv(s),.12) for s in dark+light];S=[s for s in S if M.inside(s,P).mean()>.6];S=[cut(s,P) for s in S];k=['dark' if i<len(dark) else 'light' for i in range(len(S))];a=M.mesh(P,grid,rows,S);b=M.split(M.mesh(M.loop(a),back,(1.4,)),P);return dict(name=n,tone=tone,lift=lift,a=a,b=b,paint=k)
def cut(s,P):
    """a painted shape stays a little inside its lock"""
    c=P.mean(0);o=[]
    for p in s:
        for _ in range(40):
            if M.inside(p[None],P)[0] and M.dist(p[None],P)[0]>.32: break
            q,r=P,np.roll(P,-1,0);d=r-q;t=np.clip(((p-q)*d).sum(1)/np.maximum((d*d).sum(1),1e-9),0,1);f=q+d*t[:,None];i=((f-p)**2).sum(1).argmin();n=np.array([-d[i][1],d[i][0]])/max(np.hypot(*d[i]),1e-9);n=n if M.inside((f[i]+n*.1)[None],P)[0] else -n;p=f[i]+n*.40
        o.append(p)
    return np.array(o)
if __name__=='__main__':
    o=[piece(q) for q in T.LOCKS+[T.NAPE]]+[piece(T.BURN,4.6,(.8,2.2))]+[piece(q,4.,(.8,2.)) for q in T.FORE+T.ROOTS+[T.FARBURN]];pickle.dump(o,open(os.path.join(B.HERE,'bhair.pkl'),'wb'));print([(q['name'],len(q['a']['f']),len(q['b']['f'])) for q in o],sum(len(q['a']['f'])+len(q['b']['f']) for q in o))
