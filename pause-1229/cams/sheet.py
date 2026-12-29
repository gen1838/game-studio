import sys
from PIL import Image
t=sys.argv[1]; n=sys.argv[2:]; r=(len(n)+1)//2
w=Image.new('RGB',(1600,450*r))
for i,x in enumerate(n): w.paste(Image.open(f'{t}_{x}.png').convert('RGB').resize((800,450)),(i%2*800,i//2*450))
w.save(f'{t}_all.png')
