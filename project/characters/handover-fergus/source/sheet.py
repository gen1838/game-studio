"""the sheet for the owner: drawing left, model right, same view and light"""
import glob,fergus as F,toon as TN,numpy as np
from fergus import *
from PIL import Image,ImageDraw,ImageFont
ft=ImageFont.truetype(sorted(p for p in glob.glob('/usr/share/fonts/**/*.ttf',recursive=True) if 'Sans' in p and not any(q in p for q in('Bold','Oblique','Mono')))[0],32)
d=Image.open('/home/user/game-studio/project/kitewake/new-designs/fergus-gemini.png').convert('RGB');P0=build();P=G.moved([p for p in P0 if 'stand' in(p.get('only') or ('stand',))],*G.bones(stand()));f=pict(P);M=TN.merge(P);rows=[]
def row(a,b,ta,tb):
    q=Image.new('RGB',(2400,a.height+50),(245,245,243));q.paste(a,(0,50));q.paste(b.convert('RGB'),(1200,50));D=ImageDraw.Draw(q);D.text((16,7),ta,fill=(40,34,30),font=ft);D.text((1216,7),tb,fill=(40,34,30),font=ft);rows.append(q)
for x,y,w,h,ta,tb in((425,205,350,350,'Approved drawing: head','Model, same view and light'),(432,576,864,1152,'Approved drawing: whole figure','Model, same view and light')):
    W,H=1200,round(1200*h/w);row(d.crop((x-w//2,y-h//2,x+w//2,y+h//2)).resize((W,H),3),TN.view(M,YAW,EL,at3(x,y,0),h*MPP,W,H,face=f,persp=40.),ta,tb)
Q=posed(P0,'hang');M=TN.merge(Q);V=np.vstack([p['V'] for p in Q]);c=(V.max(0)+V.min(0))/2
row(*[TN.view(M,a,e,c,s,1200,900,face=f).convert('RGB') for a,e,s in((-35,12,1.55),(180,25,1.55))],'Model hanging from the kite, from the front (there is no drawing of this)','Model as the player follows him')
o=Image.new('RGB',(2400,sum(q.height for q in rows)));y=0
for q in rows: o.paste(q,(0,y));y+=q.height
o.save('fergus-sheet.png');print(o.size)
