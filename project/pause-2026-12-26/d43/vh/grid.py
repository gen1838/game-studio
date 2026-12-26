import sys
from PIL import Image,ImageDraw
n,x0,y0,x1,y1,k,st=sys.argv[1],*map(int,sys.argv[2:6]),float(sys.argv[6]),int(sys.argv[7])
g=Image.open(n).convert('RGB').crop((x0,y0,x1,y1)).resize((int((x1-x0)*k),int((y1-y0)*k)),3);d=ImageDraw.Draw(g)
for x in range(x0-x0%st+st,x1,st): d.line([((x-x0)*k,0),((x-x0)*k,g.height)],fill=(255,0,0) if x%(st*5)==0 else (120,200,255));d.text(((x-x0)*k+2,0),str(x),fill=(255,0,0))
for y in range(y0-y0%st+st,y1,st): d.line([(0,(y-y0)*k),(g.width,(y-y0)*k)],fill=(255,0,0) if y%(st*5)==0 else (120,200,255));d.text((0,(y-y0)*k),str(y),fill=(255,0,0))
g.save(sys.argv[8])
