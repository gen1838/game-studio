import sys;sys.path[:0]=['/tmp/claude-0/s/599889995537/scratchpad/tam-game'];import vesna as B,numpy as np,toon as T
from vesna import G
from PIL import Image
P=[p for p in B.build() if p['name'].startswith(('boot','sole','shine','pull','buckle','leg','coat')) or 'buckle' in p['name']];R,Tr=G.bones(B.stand());Q=G.moved(P,R,Tr);o=Image.new('RGB',(2000,700))
for i,a in enumerate((23,90,180,-60)):
    r=np.radians(a);M=np.array([[np.cos(r),np.sin(r),0],[-np.sin(r),np.cos(r),0],[0,0,1.]]);L=[]
    for p in Q:
        q=dict(p);q['V']=(p['V']-[0,0,.2])@M.T;q['NV']=None if p.get('NV') is None else p['NV']@M.T;L.append(q)
    o.paste(T.view(T.merge(L),0,0,np.zeros(3),.5*700/500,500,700,face=Image.open('vesna_face_calm.png')),(500*i,0))
o.save('../_z.png')
