import numpy as np,fergus as B,cross as X
from fergus import G,J
B.FIT={k:v for k,v in B.FIT.items() if k=='rest'};P=B.build(True);uv=B.cloak.made[1];T=X.tris(B.cloak.made[2])
for at in('hang','rope'):
    V=np.load('sim_%s_out.npy'%at);R,Tr=G.bones(B.POSES[at]());p=lambda b,x=None:R[b]@(J[b] if x is None else x)+Tr[b]
    c=p('Chest',np.array([0,-.02,1.12]))
    for s in('Left','Right'):
        L=np.array([p(s+'Hand'),p(s+'LowerArm'),p(s+'UpperArm'),c]);E=np.array([[0,1],[1,2],[2,3]]);h,e=X.hits(L,E,V,T)
        # which triangle
        r=[]
        for q in h: j=np.argmin(np.linalg.norm(V[T].mean(1)-q,axis=1));r.append(uv[T[j]].mean(0).round(2).tolist())
        print(at,s,'axis through cloth',len(h),[('hand-elbow','elbow-shoulder','shoulder-chest')[i] for i in e],h.round(3).tolist(),r,'joint',L[2].round(3))
