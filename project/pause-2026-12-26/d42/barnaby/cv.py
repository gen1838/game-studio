import numpy as np,barnaby as B,bform as F,sys
from PIL import Image,ImageDraw
P=B.build();H=np.array([0,-.020,1.501]);im=Image.open('../_bh1.png').convert('RGB');print(im.size)
c=[p for p in P if p['name']=='collar'][0];k=9;q=F.pic(c['V']-H).reshape(-1,k,2);d=ImageDraw.Draw(im)
for j,col in((2,'#00f'),(4,'#f0f'),(3,'#0a0')): d.line([tuple(x) for x in q[:,j]],fill=col,width=6)
for i in(0,-1): d.line([tuple(x) for x in q[i]],fill='#f80',width=5)
im=im.crop((0,1100,im.width,im.height))
for x in range(0,im.width,100): d2=ImageDraw.Draw(im);d2.line([(x,0),(x,12)],fill='#f00');d2.text((x,12),str(x),fill='#f00')
for y in range(0,im.height,100): d2.line([(0,y),(12,y)],fill='#f00');d2.text((14,y-5),str(y+1100),fill='#f00')
im.save('../_c.png')
V=c['V'].reshape(-1,k,3)
print('fold',V[:len(V)//2+1,2].round(3).tolist());print('edge',V[:len(V)//2+1,4].round(3).tolist())
s=[p for p in P if p['name']=='skull'][0]['V']
for z in(1.46,1.48,1.50,1.52,1.54,1.56):
    m=np.abs(s[:,2]-z)<.012;v=s[m]
    if m.any(): print('neck z',z,'half width',np.abs(v[:,0]).max().round(3),'y',v[:,1].min().round(3),v[:,1].max().round(3))
