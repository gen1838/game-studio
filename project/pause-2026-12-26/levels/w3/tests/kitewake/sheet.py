# sheet.py out.png cols width a.png b.png ... : several pictures on one sheet, to look through quickly
import sys
from PIL import Image, ImageDraw
import os
out,cols,w=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]);fs=sys.argv[4:]
ims=[Image.open(f).convert('RGB') for f in fs]
h=max(int(i.height*w/i.width) for i in ims);rows=-(-len(ims)//cols)
s=Image.new('RGB',(cols*w,rows*(h+14)),'white');d=ImageDraw.Draw(s)
for n,(f,i) in enumerate(zip(fs,ims)):
    x,y=n%cols*w,n//cols*(h+14);s.paste(i.resize((w,int(i.height*w/i.width)),Image.LANCZOS),(x,y+14));d.text((x+3,y+1),os.path.basename(f),fill='black')
s.save(out)
