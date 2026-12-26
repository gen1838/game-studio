import numpy as np
# places in the calm picture, 9 px per picture px, crop from (340,40). pairs (his right, his left): x half, y, z free with priors
pairs=dict(eyein=((592,1190),(838,1175),23,-88,150),eyeout=((415,1165),(1060,1160),68,-68,150),pupil=((538,1178),(950,1155),46,-85,151),browin=((572,925),(745,912),16,-100,194),browout=((345,1085),(1112,1025),80,-62,180),wing=((590,1390),(812,1372),23,-104,104),eartop=((322,1165),(1400,1100),107,12,162),earlow=((335,1385),(1368,1445),103,8,108),jaw=((530,1810),(1000,1850),45,-70,14))
mids=dict(chin=((745,1916),-88,0),vee=((652,735),-92,236),lip=((740,1735),-93,36))
P=[];W=[]
for n,(a,b,x,y,z) in pairs.items(): P+=[(a,(-x,y,z)),(b,(x,y,z))]
def proj(q,X):
    u0,v0,a,r,p,s=q;X=np.asarray(X,float);xa=X[...,0]*np.cos(a)+X[...,1]*np.sin(a);d=-X[...,0]*np.sin(a)+X[...,1]*np.cos(a);z=X[...,2]*np.cos(p)-d*np.sin(p);return np.stack([u0+s*(xa*np.cos(r)+z*np.sin(r)),v0-s*(z*np.cos(r)-xa*np.sin(r))],-1)
names=list(pairs);mn=list(mids)
def res(v):
    q=v[:6];o=[(q[3])/.15,(q[4])/.12,(q[2]-.3)/.15,(q[5]-5.015)/.03]
    for i,n in enumerate(names):
        a,b,x,y,z=pairs[n];X=np.array([x,y,z])+v[6+3*i:9+3*i];o+=list((proj(q,X*[-1,1,1])-a)/6)+list((proj(q,X)-b)/6)+list(v[6+3*i:9+3*i]/[9,10,9])
    k=6+3*len(names)
    for i,n in enumerate(mn):
        a,y,z=mids[n];o+=list((proj(q,[0,y+v[k+2*i],z+v[k+1+2*i]])-a)/12)+[v[k+2*i]/8,v[k+1+2*i]/6]
    return np.array(o)
v=np.zeros(6+3*len(names)+2*len(mn));v[:6]=[900,1915,.3,-.05,0,5.015]
for it in range(60):
    r=res(v);J=np.stack([(res(v+e)-r)/1e-4 for e in np.eye(len(v))*1e-4],1);v-=np.linalg.lstsq(np.vstack([J,1e-3*np.eye(len(v))]),np.concatenate([r,0*v]),rcond=None)[0]
q=v[:6];print('u0 %.0f v0 %.0f yaw %.1f roll %.1f pitch %.1f px/mm %.3f'%(q[0],q[1],*np.degrees(q[2:5]),q[5]),'cost',(res(v)**2).sum())
for i,n in enumerate(names): a,b,x,y,z=pairs[n];X=np.array([x,y,z])+v[6+3*i:9+3*i];print(n,X.round(1),'miss',(proj(q,X*[-1,1,1])-a).round(1),(proj(q,X)-b).round(1))
k=6+3*len(names)
for i,n in enumerate(mn): a,y,z=mids[n];print(n,round(y+v[k+2*i],1),round(z+v[k+1+2*i],1))
np.save('cam.npy',q)
