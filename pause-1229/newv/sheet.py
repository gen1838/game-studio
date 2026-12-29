import sys; from PIL import Image,ImageDraw,ImageFont
out,*rows=sys.argv[1:]; F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',22); W=1500; I=[]
for r in rows:
    p,t=r.split('=',1); i=Image.open(p).convert('RGB'); I.append((i.resize((W,round(i.height*W/i.width))),t))
o=Image.new('RGB',(W,sum(i.height+40 for i,_ in I)),'white'); y=0
for i,t in I: ImageDraw.Draw(o).text((8,y+7),t,fill='black',font=F); o.paste(i,(0,y+40)); y+=i.height+40
o.save(out)
