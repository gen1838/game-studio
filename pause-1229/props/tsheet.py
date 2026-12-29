import json,numpy as np
from PIL import Image
P='/home/user/game-studio/project/props/kitewake/new-look/textures/'
f=json.load(open(P+'textures.json'))
col=dict(plaster='#f1e4c8',straw='#d9b25e',tiles='#c4764f',painted_wood='#6fb0c4',bare_wood='#9a6f4a',rock='#cda877')
o=Image.new('RGB',(1880,1260),'#26282b')
for i,n in enumerate(f):
    a=np.asarray(Image.open(P+n+'.png'),float)/255
    c=np.array([int(col[n][k:k+2],16)/255 for k in(1,3,5)])
    lin=lambda x:x**2.2
    t=np.clip(lin(a)/lin(np.array(f[n]['mean']))*lin(c),0,1)**(1/2.2)
    t=np.tile(t,(2,2,1)); im=Image.fromarray((t*255).astype(np.uint8)).resize((610,610),Image.LANCZOS)
    o.paste(im,(10+(i%3)*625,10+(i//3)*625))
o.save('/home/user/game-studio/project/props/kitewake/new-look/textures-sheet.png')
