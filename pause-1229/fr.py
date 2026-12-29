import numpy as np,sys
from PIL import Image
W,H=480,270; a=np.memmap(sys.argv[1],dtype=np.uint8,mode='r'); a=a[:len(a)//(W*H*3)*W*H*3].reshape(-1,H,W,3)
fs=[int(x) for x in sys.argv[4:]]; c=int(sys.argv[3]); o=Image.new('RGB',(W*c,H*((len(fs)+c-1)//c)))
for i,f in enumerate(fs): o.paste(Image.fromarray(np.array(a[f])),((i%c)*W,(i//c)*H))
o.save(sys.argv[2])
