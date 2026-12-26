"""which corners of the skull can never be seen: every face round them stays covered in all poses, half way between them, and from 74 directions"""
import sys;sys.path.insert(0,'../barnaby');import numpy as np,barnaby as B,cross as X,toon
from barnaby import S,G
B.THIN=False;P=[p for p in B.build() if p['name'] not in('glint','lines')];k=[i for i,p in enumerate(P) if p['name']=='skull'][0];sk=P[k];tri=[(j,(f[0],f[i],f[i+1])) for j,f in enumerate(sk['F']) for i in range(1,len(f)-1)];seen=np.zeros(len(sk['F']),bool)
poses={n:G.bones(f()) for n,f in(('stand',B.stand),('hang',B.hang),('lost',B.lost))};poses['rest']=G.bones(({},{},np.zeros(3)))
D=[np.array([np.sin(a)*np.cos(e),-np.cos(a)*np.cos(e),np.sin(e)]) for e,n in((0,24),(.5,18),(1.,12),(-.6,18),(1.55,2)) for a in np.linspace(0,2*np.pi,n,endpoint=False)]
for a,b,t in(('rest','stand',0),('stand','hang',0),('stand','hang',.5),('hang','lost',0),('hang','lost',.5),('lost','stand',0),('lost','stand',.5)):
    R,Tr=X.between(poses[a],poses[b],t);Q=G.moved(P,R,Tr);V=[];T=[];o=0;own=[]
    for i,p in enumerate(Q):
        q=np.array([(f[0],f[m],f[m+1]) for f in p['F'] for m in range(1,len(f)-1)]);V.append(p['V']);T.append(q+o);own+= [j for j,_ in tri] if i==k else [-1]*len(q);o+=len(p['V'])
    V=np.concatenate(V);T=np.concatenate(T);own=np.array(own);c=Q[k]['V'].mean(0);W=900;s=W/.52
    for d in D:
        r=B.nrm(np.cross([0,0,1.],d));u=np.cross(d,r);v=V-c;ib=toon.raster(np.stack([v@r*s+W/2,W/2-v@u*s,-(v@d)],1),T,W,W)[0];h=np.unique(own[ib[ib>=0]]);seen[h[h>=0]]=True
hid=np.ones(len(sk['V']),bool)
for f,s in zip(sk['F'],seen):
    if s: hid[list(f)]=False
for f in sk['F'][:sk['nface']]: hid[list(f)]=False
print('skull faces',len(seen),'seen',seen.sum(),'corners never seen',hid.sum(),'of',len(hid));np.save('hidden.npy',np.nonzero(hid)[0])
