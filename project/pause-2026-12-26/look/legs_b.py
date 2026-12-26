import json,struct
import numpy as np
b=open('/tmp/claude-0/s/599889995537/scratchpad/look/barn/look/models/barnaby_pilot.glb','rb').read(); n=struct.unpack('<I',b[12:16])[0]; g=json.loads(b[20:20+n]); o=20+n+8
node=[x for x in g['nodes'] if x.get('name')=='pilot'][0]; m=g['meshes'][node['mesh']]
def acc(i):
    a=g['accessors'][i]; v=g['bufferViews'][a['bufferView']]; k={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]; t={5126:'f',5123:'H',5121:'B',5125:'I'}[a['componentType']]; z=struct.calcsize(t)*k; s=v.get('byteStride',z); st=o+v.get('byteOffset',0)+a.get('byteOffset',0)
    return np.array([struct.unpack_from('<%d%s'%(k,t),b,st+i*s) for i in range(a['count'])])
P=[];C=[];T=[];k=0
for p in m['primitives']:
    A=p['attributes']; q=acc(A['POSITION']); P.append(q); c=acc(A['COLOR_0']).astype(float) if 'COLOR_0' in A else np.ones((len(q),4)); C.append(c[:,:3]/(1 if c.max()<=1 else (65535 if c.max()>255 else 255))); T.append(acc(p['indices']).reshape(-1,3)+k); k+=len(q); 
P=np.concatenate(P);C=np.concatenate(C);T=np.concatenate(T)
from PIL import Image,ImageDraw
im=Image.new('RGB',(1500,1100),'white'); d=ImageDraw.Draw(im)
for i,s in enumerate((1,-1)):
    f=lambda p:(40+(0.15-p[2])*1250, 280+i*540-p[1]*1250)
    S=[t for t in T if (P[t][:,0]*s>0.02).all() and P[t][:,2].max()<0.15]
    S.sort(key=lambda t:P[t][:,0].mean()*s)
    for t in S: 
        c=(np.clip(C[t].mean(0),0,1)**(1/2.2)*255).astype(int); d.polygon([f(P[j]) for j in t],fill=tuple(c),outline=(90,90,90))
    for z in np.arange(0.1,-1.0,-0.1): d.line([f((0,.35,z)),f((0,-.2,z))],fill='red' if abs(z)<.01 or abs(z+.5)<.01 else (200,200,255)); d.text(f((0,.35,z)),f'{z:.1f}',fill='black')
    for y in (-.2,-.1,0,.1,.2): d.line([f((0,y,.1)),f((0,y,-.95))],fill=(200,200,255)); d.text((2,f((0,y,0))[1]),f'{y}',fill='black')
im.save('/tmp/claude-0/s/599889995537/scratchpad/look/probeshots/legs_b.png')
