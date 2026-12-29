import numpy as np,sys
from PIL import Image
W,H=480,270
for p in sys.argv[1:]:
    a=np.memmap(p,dtype=np.uint8,mode='r'); n=len(a)//(W*H*3); a=a[:n*W*H*3].reshape(n,H,W,3)
    G=np.array([x.astype(np.int16).sum(2)//3 for x in a]); d=np.abs(np.diff(G,axis=0)).reshape(n-1,27,10,48,10).mean((2,4))
    ui=np.zeros((27,48),bool); ui[:9,:18]=1; ui[:6,19:29]=1; ui[17:,:18]=1; ui[14:23,17:31]=1; d[:,ui]=0
    r=[]
    for i in range(2,n-4):
        o=np.maximum.reduce([d[i-2],d[i-1],d[i+1],d[i+2]]); k=(d[i]>2.2*o+7)
        if k.sum()>=2: ys,xs=np.where(k); r.append((i+1,int(k.sum()),round(float(d[i][k].max()),1),int(xs.mean()*10),int(ys.mean()*10)))
    f=np.array([((np.abs(G[i]-G[i-1])>36)&(np.abs(G[i]-G[i+1])>36)&(np.abs(G[i-1]-G[i+1])<12))[:, :].sum() for i in range(1,n-1)])
    print(p.split('/')[-2],n,'flicker px per frame mean',round(f.mean(),1),'parts',[round(float(x.mean()),0) for x in np.array_split(f,10)]); print(' pops outside the plates:',len(r),r)
