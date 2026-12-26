from PIL import Image,ImageDraw
import numpy as np,glob,os
D='/tmp/claude-0/s/599889995537/scratchpad/d42/'
R=[]
for f in sorted(glob.glob(D+'shots-before/*.png')):
    n=os.path.basename(f)[:-4];a=np.asarray(Image.open(f).convert('RGB'),int);b=np.asarray(Image.open(D+'shots-after/'+n+'.png').convert('RGB'),int);d=np.abs(a-b).max(2);bg=a[2,2];fig=(np.abs(a-bg).max(2)>12).sum();k=d>16;y,x=np.nonzero(k);R.append((n,int(k.sum()),round(100*k.sum()/max(fig,1),2),(int(x.min()),int(y.min()),int(x.max()),int(y.max())) if len(x) else None));print(*R[-1])
