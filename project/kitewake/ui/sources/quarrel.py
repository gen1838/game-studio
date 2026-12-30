"""Short crossbow bolts, five hands: upper row there, lower row spent (only a thin trace). Cut like a woodcut: gaps part the pieces."""
from PIL import Image, ImageDraw, ImageFilter; import numpy as np, sys
W,H,Q=64,104,6; R=np.random.default_rng(9)
im=Image.new('RGBA',(5*W*Q,2*H*Q)); d=ImageDraw.Draw(im)
def poly(cx,cy,l,pts,col,wob=.5):
    out=[]
    for a,b in pts:
        a+=R.uniform(-wob,wob); b+=R.uniform(-wob,wob); out.append(((cx+a-b*l)*Q,(cy+b)*Q))
    d.polygon(out,fill=col)
for i in range(5):
    x=i*W+32; l=.17+R.uniform(-.025,.025)
    y=52
    w=3.7
    poly(x,y,l,[(-w,-25),(w,-25),(w,47),(-w,47)],(240,228,200,255),.3)
    poly(x,y,l,[(1.2,-25),(w,-25),(w,47),(1.2,47)],(200,178,138,255),.2)                       # the side away from the light
    poly(x,y,l,[(0,-49),(7.4,-33),(5.2,-27.5),(-5.2,-27.5),(-7.4,-33)],(226,234,242,255),.3)
    poly(x,y,l,[(0,-49),(7.4,-33),(5.2,-27.5),(0.4,-27.5)],(150,168,192,255),.2)
    for m in (-1,1): poly(x,y,l,[(m*5.6,5),(m*11.2,13),(m*11.2,31),(m*5.6,34)],(222,96,44,255) if m<0 else (176,68,30,255),.4)   # orange vanes, Tam's colour
    y+=H; g=(128,146,174,255)
    poly(x,y,l,[(-2,-40),(2,-40),(2.4,0),(2,40),(-2,40),(-2.4,0)],g,.7)
im=im.resize((5*W,2*H),Image.LANCZOS); a=np.asarray(im).astype(float)
n=np.asarray(Image.fromarray(R.integers(0,255,(2*H,5*W)).astype('uint8')).filter(ImageFilter.GaussianBlur(1.3))).astype(float); n=(n-n.mean())/n.std()
a[...,:3]=np.clip(a[...,:3]+n[...,None]*4,0,255); a[...,3]*=np.clip(1.25-np.maximum(n-1.6,0)*.9,0,1)   # dry spots
Image.fromarray(a.round().astype('uint8'),'RGBA').save(sys.argv[1]); b=Image.open(sys.argv[1])
V=Image.new('RGB',(1100,330),(33,53,84)); V.paste(b,(10,10),b)
for i in range(12):
    s=b.crop((i*3%5*W,0 if i<8 else H,i*3%5*W+W,(0 if i<8 else H)+H)).resize((41,66),Image.LANCZOS); V.paste(s,(400+i*24,60),s)
    s=s.resize((27,44),Image.LANCZOS); V.paste(s,(400+i*16,200),s)
V.save('out/see_quarrel.png')
