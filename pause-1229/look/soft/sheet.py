import sys
from PIL import Image
out,cols,*fs=sys.argv[1:]; cols=int(cols)
ims=[Image.open(f).convert('RGB').resize((800,450)) for f in fs]
o=Image.new('RGB',(800*cols,450*((len(ims)+cols-1)//cols)))
for i,m in enumerate(ims): o.paste(m,(800*(i%cols),450*(i//cols)))
o.save(out)
