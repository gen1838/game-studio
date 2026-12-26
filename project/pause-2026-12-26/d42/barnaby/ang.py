import barnaby as B,numpy as np,cross as X
from barnaby import G
ps={'rest':G.bones(({},{},np.zeros(3))),'stand':G.bones(B.stand()),'lost':G.bones(B.lost()),'hang':G.bones(B.hang())}
for a,b in(('rest','stand'),('stand','hang'),('hang','lost'),('lost','stand')):
    for t in(0,.25,.5,.75):
        R,T=X.between(ps[a],ps[b],t);o=[]
        for s in('Left','Right'): p=[R[s+k]@B.J[s+k]+T[s+k] for k in('UpperArm','LowerArm','Hand')];u,v=B.nrm(p[1]-p[0]),B.nrm(p[2]-p[1]);o+=[int(np.degrees(np.arccos(u@v))),u.round(2)]
        print(a,b,t,*o)
