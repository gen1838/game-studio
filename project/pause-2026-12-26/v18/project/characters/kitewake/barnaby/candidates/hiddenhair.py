"""like hidden.py, for the undersides of the hair: corners whose faces stay covered in all poses and half way between them, from 66 directions, half a millimetre a pixel"""
import sys;sys.path.insert(0,'../barnaby');import numpy as np,pickle,barnaby as B,cross as X,toon
from barnaby import S,G
B.THIN=False;NAMES=('lock','mass','burn','neck');P=[p for p in B.build() if p['name'] not in('glint','lines')]
poses={n:G.bones(f()) for n,f in(('stand',B.stand),('hang',B.hang),('lost',B.lost))};poses['rest']=G.bones(({},{},np.zeros(3)));T=[];own=[];o=0;no=0;first={}
for p in P:
    if p['name'] in NAMES: first[id(p)]=no
    p['key']=len(first)
    for j,f in enumerate(p['F']):
        for m in range(1,len(f)-1): T.append((o+f[0],o+f[m],o+f[m+1]));own.append(no+j if p['name'] in NAMES else -1)
    if p['name'] in NAMES: no+=len(p['F'])
    o+=len(p['V'])
T=np.array(T);own=np.array(own);seen=np.zeros(no,bool);D=[np.array([np.sin(a)*np.cos(e),-np.cos(a)*np.cos(e),np.sin(e)]) for e,n in((0,24),(.45,14),(-.45,14),(.95,8),(-.95,4),(1.4,2)) for a in np.linspace(0,2*np.pi,n,endpoint=False)]
for a,b,t in(('rest','stand',0),('stand','hang',0),('stand','hang',.5),('hang','lost',0),('hang','lost',.5),('lost','stand',0),('lost','stand',.5)):
    R,Tr=X.between(poses[a],poses[b],t);Q=G.moved(P,R,Tr);[z.__setitem__('V',z['posed'][a]) for z in Q if z.get('posed') and t==0];V=np.concatenate([p['V'] for p in Q]);c=np.concatenate([p['V'] for p in Q if p['name'] in NAMES[:2]]).mean(0);W=1000;s=W/.52
    for d in D:
        r=B.nrm(np.cross([0,0,1.],d));u=np.cross(d,r);v=V-c;ib=toon.raster(np.stack([v@r*s+W/2,W/2-v@u*s,-(v@d)],1),T,W,W)[0];h=np.unique(own[ib[ib>=0]]);seen[h[h>=0]]=True
out={};tot=0
for i,p in enumerate(P):
    if p['name'] not in NAMES: continue
    h=np.ones(len(p['V']),bool);k=first[id(p)]
    for j,f in enumerate(p['F']):
        if seen[k+j]: h[list(f)]=False
    n=sum(q['name']==p['name'] for q in P[:i])
    if h.any(): out[(p['name'],n)]=np.nonzero(h)[0];tot+=h.sum()
print('parts',len(out),'corners never seen',tot,{k:v for k,v in ((k,len(v)) for k,v in out.items()) if v>25},flush=True)
pickle.dump(out,open('hiddenhair.pkl','wb'))
