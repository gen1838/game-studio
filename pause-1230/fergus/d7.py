import numpy as np,fergus as B,toon as T
from collections import Counter
P=B.build(True);Q=B.posed(P,'rope') 
M=T.merge(Q);V,F=M['V'],M['T'];own=np.array([i for i,p in enumerate(Q) for f in p['F'] for _ in range(len(f)-2)])
q=np.stack([V[:,0]*-800+500,(1.5-V[:,2])*800,-V[:,1]],1);ib=T.raster(q,F,1000,1000)[0]
c=Counter()
for y in range(150,560):
    for x in range(250,780):
        i=ib[y,x]
        if i>=0: c[own[i]]+=1
for i,n in c.most_common(60): print(Q[i]['key'],n,Q[i].get('on'),Q[i]['V'].mean(0).round(2),B.build.__name__ and P[Q[i]['src']]['V'].mean(0).round(2))
