"""Painted cloth: outline with sagging edges, folds from the corners, soft warm light and cool shadow, hems, stitches."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
ST=Image.open('/home/user/game-studio/project/art/kitewake/painted-look/kitewake/look/soft/strokes.png').convert('RGBA')
def rgb(h): h=h.lstrip('#'); return np.array([int(h[i:i+2],16) for i in (0,2,4)],float)/255
def noise(w,h,cell,seed,oct=3):
    r=np.random.default_rng(seed); out=np.zeros((h,w)); a=1; t=0
    for o in range(oct):
        c=max(4,cell/2**o); g=r.random((int(h/c)+3,int(w/c)+3)).astype(np.float32)
        im=Image.fromarray(g,mode='F').resize((int((g.shape[1])*c),int((g.shape[0])*c)),Image.BICUBIC)
        out+=a*np.asarray(im)[:h,:w]; t+=a; a*=.5
    return out/t*2-1
def edge(a,b,sag,n=60):
    a,b=np.array(a,float),np.array(b,float); d=b-a; nrm=np.array([-d[1],d[0]]); nrm/=max(1e-6,np.hypot(*nrm))
    c=(a+b)/2+nrm*sag*2; t=np.linspace(0,1,n,endpoint=False)[:,None]
    return (1-t)**2*a+2*t*(1-t)*c+t*t*b
def outline(cs,sags): return np.concatenate([edge(cs[i],cs[(i+1)%len(cs)],sags[i]) for i in range(len(cs))])
def inset(p,d):
    q=np.roll(p,-3,0)-np.roll(p,3,0); n=np.stack([-q[:,1],q[:,0]],1); n/=np.maximum(1e-6,np.hypot(n[:,0],n[:,1]))[:,None]
    return p+n*d      # clockwise on screen: inside is to the right of travel
def mask(p,w,h,s=3):
    m=Image.new('L',(w*s,h*s)); ImageDraw.Draw(m).polygon([tuple(x*s) for x in p],fill=255); return np.asarray(m.resize((w,h),Image.LANCZOS),float)/255
def dashes(d,p,s,on,off,width,fill,skip=0):
    q=np.concatenate([p,p[:1]]); L=0; seg=np.hypot(*(q[1:]-q[:-1]).T); cum=np.concatenate([[0],np.cumsum(seg)])
    def at(l): i=min(len(seg)-1,np.searchsorted(cum,l,side='right')-1); f=(l-cum[i])/max(1e-6,seg[i]); return q[i]+(q[i+1]-q[i])*f
    l=0
    while l+on<cum[-1]:
        d.line([tuple(at(l)*s),tuple(at(l+on)*s)],fill=fill,width=int(width*s)); l+=on+off
def cloth(w,h,cs,sags,base='#f4ead6',shade='#b7bdd2',tips=None,tip='#ee8236',folds=1.0,seed=1,hem=13,stitch='#c79a63',seams=(),patches=(),pull=None,light=(.45,-.62,.64),out='x.png',warm='#fff6df',calm=None,shadow=True,grommets=True):
    P=outline(cs,sags); M=mask(P,w,h); Y,X=np.mgrid[0:h,0:w].astype(float)
    H=noise(w,h,max(w,h)/2.2,seed,2)*26*folds
    warp=noise(w,h,140,seed+5,2)
    for i,c in enumerate(cs):
        k=(pull[i] if pull else 1.0)
        dx,dy=X-c[0],Y-c[1]; r=np.hypot(dx,dy)+1; a=np.arctan2(dy,dx); R=min(w,h)*.55
        n=11+2*((seed+i)%3)
        H+=folds*k*13*np.cos(n*a+seed*1.7+i*2.1+warp*1.1)*np.exp(-r/R)*np.minimum(1,r/60)
    H=H.astype(float)
    if calm:
        x0,y0,x1,y1,soft,keep=calm
        qx=np.maximum(np.maximum(x0-X,X-x1),0); qy=np.maximum(np.maximum(y0-Y,Y-y1),0); dd=np.clip(np.hypot(qx,qy)/soft,0,1); dd=dd*dd*(3-2*dd)
        CK=keep+(1-keep)*dd
    else: CK=1.0
    gy,gx=np.gradient(H); nz=1/np.sqrt(1+(gx*1.5)**2+(gy*1.5)**2); lx,ly,lz=light
    l=(-gx*1.5*lx-gy*1.5*ly+lz)*nz; l=(l-.64)*1.15
    # soft painted steps rather than a smooth ramp
    t=np.clip(.86+l*1.7*CK,0,1.25); q=np.round(t*7)/7; t=t*.62+q*.38
    col=np.ones((h,w,3))*rgb(base)
    if tips:
        for i,rad in tips:
            c=cs[i]; r=np.hypot(X-c[0],Y-c[1])+noise(w,h,90,seed+9,1)*4
            a=np.clip((rad-r)/2,0,1)[...,None]; col=col*(1-a)+rgb(tip)*a
    under=[]
    img=Image.fromarray((np.clip(col,0,1)*255).astype('uint8')); s=2
    big=img.resize((w*s,h*s)); d=ImageDraw.Draw(big,'RGBA')
    for pt,c in patches:
        d.polygon([tuple(np.array(p)*s) for p in pt],fill=c); dashes(d,inset(outline(pt,[0]*len(pt)),6),s,9,6,2,(150,112,70,190))
    for a,b,sg in seams:
        e=np.concatenate([edge(a,b,sg),[b]]); d.line([tuple(x*s) for x in e],fill=(120,100,90,70),width=2*s)
        for o in (-5,5):
            e2=e+np.array([0,o]) if abs(b[0]-a[0])>abs(b[1]-a[1]) else e+np.array([o,0])
            l0=0; dd=e2
            for i in range(0,len(dd)-3,4): d.line([tuple(dd[i]*s),tuple(dd[i+2]*s)],fill=(168,128,84,150),width=int(1.6*s))
    if hem:
        hp=inset(P,hem); d.line([tuple(x*s) for x in hp]+[tuple(hp[0]*s)],fill=(120,96,80,60),width=2*s)
        st=rgb(stitch)*255; dashes(d,inset(P,hem-5),s,11,7,2.2,(int(st[0]),int(st[1]),int(st[2]),230))
    if tips:
        for i,rad in tips:
            c=cs[i]; an=np.linspace(0,2*np.pi,240)[:,None]; arc=np.array(c)+np.concatenate([np.cos(an),np.sin(an)],1)*(rad-9); dashes(d,arc,s,10,7,2.2,(255,232,196,210))
    col=np.asarray(big.resize((w,h),Image.LANCZOS),float)/255
    # brush: strokes of the world's own texture, and a little weave
    b=ST.resize((512,512)); tile=np.asarray(b.convert('L'),float)/255; tile=np.tile(tile,(h//512+1,w//512+1))[:h,:w]; tile=(tile-tile.mean())/max(1e-3,tile.std())
    grain=1+.018*tile+.010*np.random.default_rng(seed).standard_normal((h,w))
    sh=rgb(shade); k=np.clip(t,0,1)[...,None]
    c=col*(sh*.92+ (1-sh*.92)*k); hi=np.clip(t-1,0,.25)[...,None]*1.6; c=c*(1-hi)+rgb(warm)*hi
    c*=grain[...,None]
    # thickness of the edge: lit above, dark below
    e=mask(inset(P,2.5),w,h); rim=np.clip(M-e,0,1)[...,None]; up=(np.gradient(M)[0]>0)[...,None]
    c=c*(1-rim*.6)+rim*.6*np.where(up,rgb('#fffaf0'),rgb('#8f8074'))
    A=Image.fromarray((np.dstack([np.clip(c,0,1),M])*255).astype('uint8'),'RGBA')
    d=ImageDraw.Draw(A)
    if grommets:
        for i,cc in enumerate(cs):
            ctr=np.mean(cs,0); v=ctr-np.array(cc); v/=np.hypot(*v); p=np.array(cc)+v*24
            G=Image.new('RGBA',(120,120)); g=ImageDraw.Draw(G); g.ellipse((12,12,108,108),fill=(150,104,48,255)); g.ellipse((14,8,104,98),fill=(226,178,96,255)); g.ellipse((36,32,84,80),fill=(86,66,54,255)); G=G.resize((24,24),Image.LANCZOS); A.alpha_composite(G,(int(p[0]-12),int(p[1]-12)))
    if shadow:
        pad=0; S=Image.new('RGBA',(w,h),(38,58,92,0)); S.putalpha(Image.fromarray((M*82).astype('uint8')).transform((w,h),Image.AFFINE,(1,0,8,0,1,-16)).filter(ImageFilter.GaussianBlur(15))); S.alpha_composite(A); A=S
    A.save(out); return P
if __name__=='__main__':
    cloth(900,1080,[(60,40),(850,74),(760,1000),(96,1040)],[14,34,18,30],tips=[(0,150),(1,190),(2,120)],folds=1,seed=3,seams=[((66,360),(820,390),-10)],patches=[([(600,820),(690,808),(702,900),(612,908)],(226,206,170,255))],out='parts/a_sail.png')
