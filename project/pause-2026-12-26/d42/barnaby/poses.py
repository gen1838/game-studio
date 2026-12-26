import barnaby as B,toon as T,numpy as np,sys
from barnaby import G
from PIL import Image
f=Image.open(B.HERE+'/barnaby_face_calm.png');P=B.build();o=Image.new('RGB',(2400,1500))
for i,(ps,az,el) in enumerate(((B.stand,75,5),(B.stand,180,5),(B.lost,20,5),(B.lost,-60,10),(B.hang,20,5),(B.hang,-20,40),(B.hang,90,5),(B.hang,180,30))):
    R,Tr=G.bones(ps());Q=G.moved(P,R,Tr);[z.__setitem__('V',z['posed'][ps.__name__]) for z in Q if z.get('posed')];c=[p for p in Q if p['name']=='vest'][0]['V'].mean(0);o.paste(T.view(T.merge(Q),az,el,c,.95,600,750,face=f),(600*(i%4),750*(i//4)))
o.save(B.HERE+'/../_bp.png')
