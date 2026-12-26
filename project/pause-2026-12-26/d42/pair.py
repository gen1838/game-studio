from PIL import Image
import numpy as np
D='/tmp/claude-0/s/599889995537/scratchpad/d42/'
a=Image.open(D+'before.png');b=Image.open(D+'after.png');d=np.abs(np.asarray(a,int)-np.asarray(b,int)).max(2)>24
print('differing pixels: drawing view, 90, 115, 135, 155, -135',[int(d[700*(i//3):700*(i//3)+700,700*(i%3):700*(i%3)+700].sum()) for i in range(6)])
o=Image.new('RGB',(2100,1400))
for i,(x,y) in enumerate(((700,0),(1400,0),(0,700))): o.paste(a.crop((x,y,x+700,y+700)),(700*i,0));o.paste(b.crop((x,y,x+700,y+700)),(700*i,700))
o.save(D+'../_z.png')
