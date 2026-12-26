import json,struct,sys
import numpy as np
b=open(sys.argv[1],'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); B=b[28+n:]
T={5126:'<f4',5123:'<u2',5121:'u1',5125:'<u4'}; W={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def acc(i):
    a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; w=W[a['type']]; d=np.dtype(T[a['componentType']]); st=v.get('byteStride') or w*d.itemsize; o=v.get('byteOffset',0)+a.get('byteOffset',0)
    r=np.stack([np.frombuffer(B,d,w,o+k*st) for k in range(a['count'])]).astype(float)
    return r/{'<u2':65535,'u1':255}.get(T[a['componentType']],1) if a.get('normalized') else r
for nd in j['nodes']:
    if nd['name'] in('pilot','far_pilot'):
        for p in j['meshes'][nd['mesh']]['primitives']:
            P=acc(p['attributes']['POSITION'])+np.array(nd.get('translation',[0,0,0]));C=acc(p['attributes']['COLOR_0'])[:,:3];I=acc(p['indices']).astype(int).reshape(-1,3)
            c=C[I].mean(1); s=np.where(c<=.0031308,c*12.92,1.055*np.clip(c,1e-9,1)**(1/2.4)-.055)*255
            m=P[I].mean(1); skin=(s[:,0]>215)&(s[:,1]>140)&(s[:,1]<200)&(s[:,2]<170)
            print(nd['name'],'bounds',P.min(0).round(2),P.max(0).round(2),'skin',skin.sum())
            H,e=np.histogram(m[skin][:,2],bins=16); print(list(zip(e.round(2),H)))
            q=skin&(m[:,2]<0.35)&(abs(m[:,0])<.25); print('lower middle',q.sum()); 
            if q.any(): print(P[I[q]].reshape(-1,3).min(0).round(3),P[I[q]].reshape(-1,3).max(0).round(3), s[q].mean(0).round())
        # rays from the feet's end forward, tilted a little: first front-facing hit whose colour is skin
        if nd['name']=='pilot':
            V=P[I]; N=np.cross(V[:,1]-V[:,0],V[:,2]-V[:,0])
            pal=np.where(C<=.0031308,C*12.92,1.055*np.clip(C,1e-9,1)**(1/2.4)-.055)*255
            for tilt in (0,.1,.2,.3,.4):
                d=np.array([0,-tilt,1.]); d/=np.linalg.norm(d); front=np.where(N@d<0)[0]; A=V[front]; hits=[]
                e1=A[:,1]-A[:,0]; e2=A[:,2]-A[:,0]; h=np.cross(d,e2); a=(e1*h).sum(1)
                for x in np.arange(-.1,.1,.008):
                    for y in np.arange(-.2,.25,.008):
                        o0=np.array([x,y,0.0])-d*2; s0=o0-A[:,0]; u=(s0*h).sum(1)/a; q=np.cross(s0,e1); v=(q@d)/a; t=(e2*q).sum(1)/a
                        ok=(u>=0)&(v>=0)&(u+v<=1)&(t>0)
                        if ok.any():
                            k=np.where(ok)[0][t[ok].argmin()]; c=s[front[k]]; at=o0+d*t[k]
                            if c[0]>215 and 145<c[1]<190 and 105<c[2]<170: hits.append((x,y,at))
                print('tilt',tilt,'see skin',len(hits), [ (round(h[0],3),round(h[1],3),h[2].round(2).tolist()) for h in hits[:4]])
