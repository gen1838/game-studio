# python3 pictures.py -> thatch.png (4 x 4 m) and plaster.png (5 x 5 m). Both tile, are near white, and are tinted by the island colours.
import os, math, numpy as np; from PIL import Image, ImageDraw
HERE=os.path.dirname(os.path.abspath(__file__)); N=1024; Q=2; M=N*Q
def tiled(draw,pts,**k):
    for ox in (-M,0,M):
        for oy in (-M,0,M): draw([(x+ox,y+oy) for x,y in pts],**k)
def noise(r,cells,seed_oct=4):
    out=np.zeros((N,N)); amp=1.
    for o in range(seed_oct):
        c=cells*2**o; g=r.uniform(-1,1,(c,c)); t=np.arange(N)*c/N; i=t.astype(int); f=t-i; f=f*f*(3-2*f); j=(i+1)%c
        a=g[np.ix_(i,i)]*(1-f)[None]+g[np.ix_(i,j)]*f[None]; b=g[np.ix_(j,i)]*(1-f)[None]+g[np.ix_(j,j)]*f[None]; out+=amp*(a*(1-f)[:,None]+b*f[:,None]); amp*=.5
    return out
def thatch():
    r=np.random.default_rng(5); im=Image.new('RGB',(M,M),(243,240,232)); d=ImageDraw.Draw(im); pm=M/4.
    def stroke(x,y,l,w,c,lean):
        dx,dy=math.sin(lean),math.cos(lean); b=r.uniform(-.12,.12)*l; mx,my=x+dx*l*.5+dy*b,y+dy*l*.5; P=[(x-w*.35,y),(mx-w*.5,my),(x+dx*l,y+dy*l),(mx+w*.5,my),(x+w*.35,y)]; tiled(d.polygon,[(a*pm,q*pm) for a,q in P],fill=c)
    DARK=(196,177,146); MID=(219,205,178); LIGHT=(255,255,255)
    for i in range(1500): stroke(r.uniform(0,4),r.uniform(0,4),r.uniform(.16,.36),r.uniform(.022,.04),LIGHT if i%2 else MID,r.normal(0,.10))
    for row in range(5): # the ends of each layer of straw, in loose groups
        y0=.8*row+.1
        for g in range(7):
            c=r.uniform(0,4)
            for i in range(int(r.integers(7,16))): x=c+r.normal(0,.21); stroke(x,y0+.07*math.sin(x*math.pi)+r.normal(0,.05),r.uniform(.12,.30),r.uniform(.02,.036),DARK,r.normal(0,.13))
    for i in range(150): stroke(r.uniform(0,4),r.uniform(0,4),r.uniform(.12,.26),r.uniform(.02,.03),DARK,r.normal(0,.14))
    im.resize((N,N),Image.LANCZOS).quantize(48).save(os.path.join(HERE,'thatch.png'),optimize=True)
def plaster():
    r=np.random.default_rng(12); a=np.ones((N,N,3))*255.
    def patch(cells,limit,c): n=noise(r,cells); m=np.clip((n-np.quantile(n,1-limit))/.035,0,1)[...,None]; a[:]=a*(1-m)+np.array(c)*m
    patch(3,.20,(250,248,242)); patch(4,.10,(244,239,229)); patch(5,.09,(245,246,246)); patch(9,.03,(236,229,216))
    im=Image.fromarray(np.uint8(a)).resize((M,M),Image.LANCZOS); d=ImageDraw.Draw(im); pm=M/5.
    for i in range(9): # rain stains
        x,y=r.uniform(0,5,2); l=r.uniform(.35,.95); w=r.uniform(.03,.075); tiled(d.polygon,[(p*pm,q*pm) for p,q in ((x-w,y),(x-w*.8,y+l*.6),(x-w*.1,y+l),(x+w*.5,y+l*.7),(x+w,y+.03))],fill=(240,234,222))
    def crack(x,y,a0,n,w):
        P=[(x,y)]
        for i in range(n): a0+=r.normal(0,.55); s=r.uniform(.07,.16); x+=s*math.sin(a0); y+=s*math.cos(a0); a0*=.8; P.append((x,y)); (n>4 and i in (2,4)) and crack(x,y,a0+r.choice((-1,1))*1.1,3,w*.7)
        Lp=[(p+w*(1-i/len(P))*.5,q) for i,(p,q) in enumerate(P)]; Rp=[(p-w*(1-i/len(P))*.5,q) for i,(p,q) in enumerate(P)]; tiled(d.polygon,[(p*pm,q*pm) for p,q in Lp+Rp[::-1]],fill=(176,164,149))
    for x,y in ((.7,.6),(3.2,1.5),(1.9,3.1),(4.3,3.6)): crack(x,y,r.uniform(-.5,.5),7,.042)
    im.resize((N,N),Image.LANCZOS).quantize(64).save(os.path.join(HERE,'plaster.png'),optimize=True)
thatch(); plaster()
