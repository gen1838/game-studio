import sys;sys.path.insert(1,'../barnaby');sys.path.insert(1,'../tam')
import numpy as np,bhead as H,bview as V
from PIL import Image
f=Image.open('barnaby_face_calm.png');P=H.head();o=Image.new('RGB',(2400,1500))
for i,a in enumerate((90,125,180)): o.paste(V.render(P,V.Rz(-a),np.array([0,.02,.19]),.30,800,750,f),(800*i,0))
a=Image.open('v_before.png').convert('RGB').crop((900,0,1800,990)).resize((682,750));b=Image.open('v.png').convert('RGB').crop((900,0,1800,990)).resize((682,750));d=np.abs(np.asarray(a).astype(int)-np.asarray(b)).max(2)>24;c=np.asarray(b).copy();c[d]=[255,0,0]
o.paste(V.render(P,V.Rz(90),np.array([0,.02,.19]),.30,800,750,f),(0,750));o.paste(V.render(P,V.Rz(125),np.array([0,.02,.19]),.30,800,750,f),(800,750));o.paste(Image.fromarray(c),(1600,750));o.save('z.png')
