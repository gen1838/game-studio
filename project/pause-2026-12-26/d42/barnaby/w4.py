import numpy as np,barnaby as B,cross as X
from barnaby import S,G
P=B.build();c=[p for p in P if p['name']=='collar'][0]
R,T=G.bones(B.lost());Q=G.moved(P,R,T);ci=[i for i,p in enumerate(P) if p['name']=='collar'][0]
pt=X.hits(Q[111]['V'],X.edges(Q[111]['F']),Q[ci]['V'],X.tris(Q[ci]['F']))[0]
i=np.unique(((pt[:,None]-Q[ci]['V'][None])**2).sum(2).argmin(1));j=np.unique(((pt[:,None]-Q[111]['V'][None])**2).sum(2).argmin(1))
print('collar rest',c['V'][i].round(3).tolist());print({k:v[i].round(2).tolist() for k,v in c['W'].items() if v[i].max()>.02});print('collar moved',Q[ci]['V'][i].round(3).tolist())
print('hair rest',P[111]['V'][j].round(3).tolist());print('moved',Q[111]['V'][j].round(3).tolist())
