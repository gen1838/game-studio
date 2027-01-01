import sys,fergus as F,toon as TN,numpy as np
from fergus import *
from PIL import Image
ps=sys.argv[1];no=set(sys.argv[2].split(',')) if len(sys.argv)>2 else set();P=build(ps=='rope');P=posed(P,ps) if 'posed' in globals() else G.moved(P,*G.bones(POSES[ps]()));P=[p for p in P if p['name'] not in no and p.get('on') not in no]
M=TN.merge(P);f=pict(P,'sorry' if ps=='sorry' else 'calm');V=np.vstack([p['V'] for p in P if p['name'] in('coat','cloak')]);c=(V.max(0)+V.min(0))/2;sp=float(sys.argv[3]) if len(sys.argv)>3 else 2.0;A=[(20,5),(90,5),(180,25),(-40,30),(0,-60),(180,70)] if ps in('hang',) else [(20,5),(90,5),(180,5),(-60,5),(180,40),(20,-40)]
o=Image.new('RGB',(2400,1500))
for i,(a,e) in enumerate(A): o.paste(TN.view(M,a,e,c,sp,800,750,face=f),(800*(i%3),750*(i//3)))
o.save(f'_p_{ps}.png')
