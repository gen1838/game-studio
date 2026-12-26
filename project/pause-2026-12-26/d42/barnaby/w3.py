import numpy as np,barnaby as B
P=B.build();V=[p for p in P if p['name']=='collar'][0]['V'];a=np.degrees(np.arctan2(np.abs(V[:,0]),V[:,1]-.02));r=np.hypot(V[:,0],V[:,1]-.02)
for lo in range(0,150,15):
    m=(a>=lo)&(a<lo+15)&(V[:,2]>1.50)
    if m.any(): print('from the back',lo,'inner',r[m].min().round(3),'top z',V[m][:,2].max().round(3),'outer near top',r[m&(V[:,2]>V[m][:,2].max()-.02)].max().round(3))
