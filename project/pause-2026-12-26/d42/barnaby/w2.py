import numpy as np,barnaby as B
P=B.build();c=[p for p in P if p['name']=='collar'][0];print(c.keys());V=c['V']
bk=(np.abs(V[:,0])<.05)&(V[:,1]>0);print('collar back',np.unique(V[bk].round(3)[:,1:],axis=0).tolist())
print({k:v[bk].round(2).tolist()[:6] for k,v in c['W'].items()} if 'W' in c else '')
for i,p in enumerate(P):
    if p['name'] in('lock','mass','burn') and (p['V'][:,2]<1.60).any():
        v=p['V'];v=v[v[:,2]<1.62];print(i,p['name'],'z',v[:,2].min().round(3),'y',v[:,1].min().round(3),v[:,1].max().round(3),'x',v[:,0].min().round(3),v[:,0].max().round(3))
