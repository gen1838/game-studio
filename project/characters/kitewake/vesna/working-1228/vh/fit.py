"""the camera of Vesna's drawings. Places in the head piece of the large picture (1150 x 1300, from (380,100)); head: mm, chin z=0, front -y"""
import numpy as np
S0=3.316      # picture units per mm, for a height of 1.74 m
# name: (her right, her left), prior half x, y, z, and how free
pairs=dict(eyein=((317,762),(465,757),27,-98,116),eyeout=((160,722),(652,712),76,-70,126),browin=((314,688),(427,684),19,-106,139),browout=((157,655),(643,642),80,-70,147),mouth=((340,1000),(471,1000),20,-103,43),jaw=((250,1012),(610,1010),55,-60,38))
mids=dict(chin=((405,1140),-88,0),vee=((353,472),-93,203),nose=((333,888),-125,76),lip=((393,985),-108,46))
P=pairs;names=list(pairs);mn=list(mids)
def proj(q,X):
    u0,v0,a,r,p,s=q;X=np.asarray(X,float);xa=X[...,0]*np.cos(a)+X[...,1]*np.sin(a);d=-X[...,0]*np.sin(a)+X[...,1]*np.cos(a);z=X[...,2]*np.cos(p)-d*np.sin(p);return np.stack([u0+s*(xa*np.cos(r)+z*np.sin(r)),v0-s*(z*np.cos(r)-xa*np.sin(r))],-1)
def res(v):
    q=v[:6];o=[q[3]/.12,q[4]/.10,(q[2]-.35)/.2,(q[5]-S0)/.005]
    for i,n in enumerate(names):
        a,b,x,y,z=pairs[n];X=np.array([x,y,z])+v[6+3*i:9+3*i];k=20 if n=='jaw' else 4;o+=list((proj(q,X*[-1,1,1])-a)/k)+list((proj(q,X)-b)/k)+list(v[6+3*i:9+3*i]/[8,8,9])
    k=6+3*len(names)
    for i,n in enumerate(mn): a,y,z=mids[n];o+=list((proj(q,[0,y+v[k+2*i],z+v[k+1+2*i]])-a)/8)+[v[k+2*i]/7,v[k+1+2*i]/6]
    # the ear he shows: free depth
    X=np.array([84.,10,118])+v[-3:];o+=list((proj(q,X)-[765,790])/8)+list(v[-3:]/[8,8,8]);return np.array(o)
v=np.zeros(6+3*len(names)+2*len(mn)+3);v[:6]=[520,1140,.35,0,0,S0]
for it in range(80):
    r=res(v);J=np.stack([(res(v+e)-r)/1e-4 for e in np.eye(len(v))*1e-4],1);v-=np.linalg.lstsq(np.vstack([J,1e-3*np.eye(len(v))]),np.concatenate([r,0*v]),rcond=None)[0]
q=v[:6];print('u0 %.1f v0 %.1f yaw %.2f roll %.2f pitch %.2f px/mm %.3f'%(q[0],q[1],*np.degrees(q[2:5]),q[5]),'cost %.1f'%(res(v)**2).sum())
for i,n in enumerate(names): a,b,x,y,z=pairs[n];X=np.array([x,y,z])+v[6+3*i:9+3*i];print(n,X.round(1),'miss',(proj(q,X*[-1,1,1])-a).round(1),(proj(q,X)-b).round(1))
k=6+3*len(names)
for i,n in enumerate(mn): a,y,z=mids[n];print(n,round(y+v[k+2*i],1),round(z+v[k+1+2*i],1),(proj(q,[0,y+v[k+2*i],z+v[k+1+2*i]])-a).round(1))
print('ear',(np.array([84.,10,118])+v[-3:]).round(1));np.save('cam.npy',q)
