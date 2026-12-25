# python3 pictures.py -> plaster.png (5 x 5 m, tiles; near white, the island's wall colour makes it clay)
# and worn.png (4 x 2 m, own colours): bare patches where the plaster has come off, with a thin broken line at their edge.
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

# ---- worn.png
from worn import WORN,SIZE,field
r=np.random.default_rng(8); w_,h_=1024,512; k=4; q=w_*k/SIZE[0]; im=Image.new('RGB',(w_*k,h_*k),(217,178,143)); d=ImageDraw.Draw(im)
def blot(x,y,a,b,c,n=16):
    t=np.linspace(0,2*math.pi,n+1)[:-1]; e=1+.16*np.sin(2*t+r.uniform(0,6))+.10*np.sin(3*t+r.uniform(0,6))+r.normal(0,.04,n); d.polygon([((x+a*g*math.cos(u))*q,(y+b*g*math.sin(u))*q) for u,g in zip(t,e)],fill=c)
for i in range(46): blot(r.uniform(0,4),r.uniform(0,2),r.uniform(.10,.34),r.uniform(.06,.16),[(227,194,160),(206,166,132),(222,186,151)][i%3])
for x,y in ((3.42+.24,2-(1.26+.30)),(3.42-.12,2-(1.26+.22)),(3.70-.12,2-(.50+.33)),(.40,2-.24),(2.95,2-.22)): blot(x,y,.055,.08,(190,152,121))
for i in range(60): blot(r.uniform(0,4),r.uniform(0,2),r.uniform(.006,.013),r.uniform(.005,.010),(188,148,116),7)
for name,(pl,at,P) in WORN.items():
    hid=lambda p,o:p[0]==o[0] and p[0] in (.06,-.06,.99,4.14,-.1,.84) or p[1]==o[1]==0
    S=[(p,o) for p,o in zip(P,P[1:]+P[:1]) if not hid(p,o)]+([((0,P[0][1]),(0,P[-1][1]))] if name.endswith('gable') else []) # and one on the corner itself
    for a,b in S: # broken line, half of it outside the patch
        a,b=[(u*w_*k,(1-v)*h_*k) for u,v in (field(name,*a),field(name,*b))]
        L=math.dist(a,b); n=max(1,round(L/q/.035))
        for i in range(n):
            if r.random()<.30: continue
            g=lambda t:(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t); w=int(q*r.uniform(.016,.026)); d.line([g(i/n),g((i+1)/n)],fill=(104,62,44),width=w)
im.resize((w_,h_),Image.LANCZOS).quantize(48).save(os.path.join(HERE,'worn.png'),optimize=True)
