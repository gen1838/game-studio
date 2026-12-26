# python3 pictures.py -> plaster.png (5 x 5 m, tiles; near white, the island's wall colour makes it clay)
# The bare patches are in ../harbour-house/worn.png, made by worn_picture.py there.
import os, math, numpy as np; from PIL import Image, ImageDraw
HERE=os.path.dirname(os.path.abspath(__file__)); N=1024; M=N*2; pm=M/5.
def noise(r,cells,oct_=4):
    out=np.zeros((N,N)); amp=1.
    for o in range(oct_):
        c=cells*2**o; g=r.uniform(-1,1,(c,c)); t=np.arange(N)*c/N; i=t.astype(int); f=t-i; f=f*f*(3-2*f); j=(i+1)%c
        a=g[np.ix_(i,i)]*(1-f)[None]+g[np.ix_(i,j)]*f[None]; b=g[np.ix_(j,i)]*(1-f)[None]+g[np.ix_(j,j)]*f[None]; out+=amp*(a*(1-f)[:,None]+b*f[:,None]); amp*=.5
    return out
r=np.random.default_rng(31); a=np.ones((N,N,3))*np.array((241,232,228.))
def patch(cells,limit,c): n=noise(r,cells); m=np.clip((n-np.quantile(n,1-limit))/.05,0,1)[...,None]; a[:]=a*(1-m)+np.array(c)*m
patch(3,.30,(247,242,240)); patch(4,.24,(255,255,250)); patch(4,.17,(232,212,204)); patch(6,.08,(222,190,178)); patch(9,.03,(255,255,240))
im=Image.fromarray(np.uint8(a)).resize((M,M),Image.LANCZOS); d=ImageDraw.Draw(im)
def tiled(P,c):
    for ox in (-M,0,M):
        for oy in (0,): d.polygon([(x*pm+ox,y*pm+oy) for x,y in P],fill=c)
def crack(x,y,a0,n,w):
    P=[(x,y)]
    for i in range(n): a0+=r.normal(0,.6); s=r.uniform(.06,.15); x+=s*math.sin(a0); y+=s*math.cos(a0); a0*=.8; P.append((x,y)); (n>4 and i==6) and crack(x,y,a0+r.choice((-1,1))*1.1,3,w*.7)
    k=len(P); tiled([(p+w*(1-i/k)*.5,q) for i,(p,q) in enumerate(P)]+[(p-w*(1-i/k)*.5,q) for i,(p,q) in enumerate(P)][::-1],(150,112,98))
for x,y in ((.7,.5),(2.2,3.3),(3.7,1.2),(4.4,2.6)): crack(x,y,r.uniform(-.6,.6),13,.03)
# the foot of the wall: the lowest 5 m x .8 m are damp, and splashed with clay
def foot(z0,var,c):
    k=np.arange(256); g=np.zeros(256)
    for n,q in ((5,1.),(11,.6),(26,.35),(60,.15)): u=r.uniform(-1,1,n); x=k*n/256; i=x.astype(int); f=x-i; f=f*f*(3-2*f); g+=q*(u[i]*(1-f)+u[(i+1)%n]*f)
    e=np.r_[z0+var*g,z0+var*g[0]]; d.polygon([(0,M)]+[(i/256*M,M-q*pm) for i,q in enumerate(e)]+[(M,M)],fill=c)
foot(.42,.16,(224,204,195)); foot(.24,.10,(205,176,163)); foot(.07,.045,(180,142,126))
for i in range(50): # splashes
    x,z,q=r.uniform(0,5),abs(r.normal(.12,.30)),r.uniform(.012,.035); P=[(x+q*math.cos(t)*r.uniform(.7,1.2),5-z+q*1.3*math.sin(t)*r.uniform(.7,1.2)) for t in np.linspace(0,2*math.pi,8)[:-1]]; tiled(P,(196,150,132) if i%3 else (228,190,168))
im.resize((N,N),Image.LANCZOS).quantize(64).save(os.path.join(HERE,'plaster.png'),optimize=True)
