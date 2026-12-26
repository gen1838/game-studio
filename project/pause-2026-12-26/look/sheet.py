import sys
from PIL import Image,ImageDraw
d=sys.argv[1]; n=['behind','front','hands','side','below','open','deck_front','deck_side','deck_back']
o=Image.new('RGB',(1920,1080))
for i,x in enumerate(n): o.paste(Image.open(f'{d}/{x}.png').convert('RGB').resize((640,360),Image.LANCZOS),(i%3*640,i//3*360))
o.save(sys.argv[2])
