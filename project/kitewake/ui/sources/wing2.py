"""Tam's wing for the damage sign, cut like the bolts. 340 x 110 a row: 0 frame, 1 to 5 one bay of cloth each, 6 to 10 what a lost bay leaves."""
from PIL import Image, ImageDraw; import numpy as np, sys
W,H,Q=340,110,6; R=np.random.default_rng(4)
C=(240,228,200,255); S=(212,194,158,255); O=(222,96,44,255); T=(190,160,116,255)
im=Image.new('RGBA',(W*Q,11*H*Q)); d=ImageDraw.Draw(im)
def curve(p,n=60):   # smooth line through points
    p=np.array(p,float); t=np.arange(len(p)); m=np.gradient(p,axis=0); out=[]
    for u in np.linspace(0,len(p)-1,n*(len(p)-1)+1):
        i=min(int(u),len(p)-2); s=u-i; out.append((2*s**3-3*s*s+1)*p[i]+(s**3-2*s*s+s)*m[i]+(-2*s**3+3*s*s)*p[i+1]+(s**3-s*s)*m[i+1])
    return np.array(out)
spar=curve([(8,58),(48,28),(100,14),(170,32),(240,14),(292,28),(332,58)]); at=lambda x:spar[np.argmin(abs(spar[:,0]-x))]
tops=[8,62,128,212,278,332]; foot=[(8,60),(40,88),(132,98),(208,98),(300,88),(332,60)]
def poly(r,pts,c): d.polygon([(x*Q,(y+r*H)*Q) for x,y in pts],fill=c)
def rod(r,a,b,w,c=T):
    a,b=np.array(a,float),np.array(b,float); n=(b-a)/np.hypot(*(b-a)); n=np.array([-n[1],n[0]])*w/2; poly(r,[a+n,b+n*.7,b-n*.7,a-n],c)
def scallop(a,b,up): return [((1-t)*a[0]+t*b[0],(1-t)*a[1]+t*b[1]-up*4*t*(1-t)) for t in np.linspace(0,1,30)]
for i in range(5):
    x0,x1=tops[i],tops[i+1]; top=[(p[0],p[1]+3) for p in spar if x0<=p[0]<=x1]; a,b=foot[i],foot[i+1]
    if i in(0,4): bottom=scallop(a,b,-1 if 0 else 6)
    else: bottom=scallop(a,b,15 if i==2 else 13)
    poly(i+1,top+bottom[::-1],C)
    mid=len(top)//2                                                                 # half of the bay lies in shade
    poly(i+1,top[mid:]+bottom[:14:-1],S)
    if i in(0,4):                                                                    # Tam's orange tips
        k=[p for p in top if (p[0]<34 if i==0 else p[0]>306)]; q=[p for p in bottom if (p[0]<26 if i==0 else p[0]>314)]
        poly(i+1,k+q[::-1],O)
    # a lost bay: a torn edge along the spar and a rag on the inner rib
    n=9; tear=[]
    for j in range(n+1):
        p=top[int(j*(len(top)-1)/n)]; tear.append((p[0],p[1]+(R.uniform(9,15) if j%2 else R.uniform(2,5))))
    poly(i+6,top+tear[::-1],C)
    e=at(x1 if i<2 else x0); s=-1 if i<2 else 1; f=foot[i+1 if i<2 else i]; m=lambda t:((1-t)*e[0]+t*f[0],(1-t)*e[1]+t*f[1])
    poly(i+6,[m(.05),(m(.2)[0]+s*13,m(.2)[1]),(m(.38)[0]+s*8,m(.38)[1]),(m(.5)[0]+s*15,m(.55)[1]),(m(.66)[0]+s*5,m(.66)[1]),m(.86)],S)
for x,f in list(zip(tops,foot))[1:5]: rod(0,at(x),(f[0],f[1]+3),4.6)
for w,c in ((7.5,T),):
    n=np.gradient(spar,axis=0); n/=np.hypot(n[:,0],n[:,1])[:,None]; n=np.c_[-n[:,1],n[:,0]]*w/2; poly(0,np.r_[spar+n,(spar-n)[::-1]],c)
im=im.resize((W,11*H),Image.LANCZOS); im.save(sys.argv[1])
r=lambda k:im.crop((0,k*H,W,k*H+H)); V=Image.new('RGB',(1060,330),(33,53,84))
for x,lost in ((0,()),(350,(3,)),(700,(0,3,4))):
    for k in list(range(1,6))+[0]:
        k=k+5 if k and k-1 in lost else k; V.paste(r(k),(x,10),r(k))
V.paste(V.crop((0,0,1060,120)).resize((636,72),Image.LANCZOS),(0,170)); V.save('out/see_wing.png')
