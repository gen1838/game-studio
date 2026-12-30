import sys,glob
from PIL import Image,ImageDraw
fs=sorted(glob.glob(sys.argv[1])); w=640;h=360;c=3
im=Image.new('RGB',(w*c,h*((len(fs)+c-1)//c)))
for i,f in enumerate(fs):
    a=Image.open(f).convert('RGB').resize((w,h)); ImageDraw.Draw(a).text((8,8),f.split('/')[-1],fill=(200,0,0)); im.paste(a,(w*(i%c),h*(i//c)))
im.save(sys.argv[2],quality=88)
