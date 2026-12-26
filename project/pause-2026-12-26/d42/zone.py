import sys;sys.path[:0]=['/tmp/claude-0/s/599889995537/scratchpad/tam-game','/tmp/claude-0/s/599889995537/scratchpad/bh','/tmp/claude-0/s/599889995537/scratchpad/barnaby'];import numpy as np,bhead as H
P=H.head()
for i,p in enumerate(P):
    if p['name']!='lock': continue
    V=p['V'];a=np.degrees(np.arctan2(V[:,0],-(V[:,1]-.004)));k=(a>98)&(a<135)&(V[:,2]>.10)&(V[:,2]<.25)
    if k.sum()>4: print(i,p.get('drawn'),len(V),'az %.0f..%.0f'%(a.min(),a.max()),'zone',k.sum(),'z %.3f..%.3f'%(V[k,2].min(),V[k,2].max()),'maxaz in zone %.0f'%a[k].max(),'r %.3f..%.3f'%(np.hypot(V[k,0],V[k,1]).min(),np.hypot(V[k,0],V[k,1]).max()))
