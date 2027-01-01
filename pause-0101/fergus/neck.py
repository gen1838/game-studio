import fergus as F,toon as TN,numpy as np
from fergus import *
from PIL import Image
P=build();P=G.moved(P,*G.bones(stand()));M=TN.merge(P);f=pict(P);c=next(p for p in P if p['name']=='collar')['V'].mean(0)-[0,.03,.03]
o=Image.new('RGB',(2400,1600))
c[2]+=.06
for i,(a,e) in enumerate(((23,5),(0,12),(60,10))): o.paste(TN.view(M,a,e,c,.50,800,800,face=f),(800*(i%3),800*(i//3)))
Q=posed(build(),'hang');M=TN.merge(Q);c=next(p for p in Q if p['name']=='hood')['V'].mean(0);print('tris',TN.tris(P))
for i,(a,e,s) in enumerate(((20,5,.8),(180,25,1.9),(70,15,1.3))): o.paste(TN.view(M,a,e,c+[0,(0,.5,.2)[i],-.1],s,800,800,face=f),(800*i,800))
o.save('_neck.png')
