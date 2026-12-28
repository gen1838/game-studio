import vesna as B,toon as TN,numpy as np
from vesna import G
from PIL import Image
from collections import Counter
D=Image.open('/home/user/game-studio/project/kitewake/new-designs/vesna-gemini.png').convert('RGB')
P=[p for p in B.build()];c=Counter()
for p in P: c[p['name'].replace('Left','').replace('Right','')]+=TN.tris([p])
print(c.most_common());P=[p for p in P if p['obj']!='head']
R,T=G.bones(B.stand());M=TN.merge(G.moved(P,R,T));o=Image.new('RGB',(2400,1000));a=np.radians(23)
for i,(cx,cy) in enumerate(((540,400),(322,390))):
    h=.40;k=h/B.MPP;w=k*.6;o.paste(D.crop((int(cx-w/2),int(cy-k/2),int(cx+w/2),int(cy+k/2))).resize((600,1000),3),(1200*i,0));l=(cx-440)*B.MPP;o.paste(TN.view(M,23,0,np.array([l*np.cos(a),l*np.sin(a),1.447-(cy-249.2)*B.MPP]),h,600,1000,persp=8.,ss=2,line=2.4),(1200*i+600,0))
o.save('_qz.png')
