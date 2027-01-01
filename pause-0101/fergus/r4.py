import fergus as F,toon as TN,sys
from fergus import *
P=G.moved(build(),*G.bones(stand()));f=pict(P);M=TN.merge(P);c=next(p for p in P if p['name']=='collar')['V'].mean(0)-[0,.03,-.02]
o=Image.new('RGB',(2400,700)) if 0 else __import__('PIL.Image',fromlist=['x']).new('RGB',(2100,700))
for i,(a,e) in enumerate(((23,5),(0,12),(-25,15))): o.paste(TN.view(M,a,e,c,.40,700,700,face=f),(700*i,0))
o.save(sys.argv[1])
