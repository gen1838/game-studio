"""Tam's face pictures, 1024 px. Projected from the large approved picture: irises. Its colours and line widths: skin, blush, brows, lids, nose, mouth.
Traced from the calm approved drawings: brows, lid opening, nose, mouth. Millimetres on the head seen from the front: x to her left, z up from the chin."""
import sys,os,numpy as np
from PIL import Image,ImageDraw,ImageFilter
from headform import Head,TAM,I
D=os.environ.get('DESIGNS','/home/user/game-studio/project/kitewake/new-designs/')
K=14;X0,Z0,WX,WZ=-92,-14,184,224;N=1024
SK=(253,216,189);BLUSH=(248,182,152);SHADE=(234,176,152);INK=(48,26,22);LINE=(134,78,58);BROW=(158,80,46);BROWL=(98,46,28);FRECK=(222,142,110)
h=Head(**TAM)
def P(p): p=np.asarray(p,float);return [(float((x-X0)*K),float((Z0+WZ-z)*K)) for x,z in p]
def spline(p,n=20):
    p=np.asarray(p,float);q=np.vstack([2*p[0]-p[1],p,2*p[-1]-p[-2]]);o=[]
    for i in range(1,len(q)-2):
        t=np.linspace(0,1,n,endpoint=False)[:,None];a,b,c,d=q[i-1:i+3];o.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t**2+(3*b-a-3*c+d)*t**3))
    return np.vstack(o+[p[-1:]])
def stroke(d,p,w,col):
    q=spline(p);k=np.linspace(0,1,len(q));ww=np.interp(k,np.linspace(0,1,len(w)),w);t=np.gradient(q,axis=0);t/=np.maximum(np.linalg.norm(t,axis=1,keepdims=True),1e-9);n=np.stack([-t[:,1],t[:,0]],1)
    d.polygon(P(np.vstack([q+n*ww[:,None]/2,(q-n*ww[:,None]/2)[::-1]])),fill=col)
def soft(im,poly,col,a,blur):
    m=Image.new('L',im.size,0);ImageDraw.Draw(m).polygon(P(poly),fill=int(255*a));im.paste(col,mask=m.filter(ImageFilter.GaussianBlur(blur*K)))
def ell(cx,cz,rx,rz,n=80): t=np.linspace(0,2*np.pi,n);return np.stack([cx+rx*np.cos(t),cz+rz*np.sin(t)],1)
def lids():
    x=np.linspace(h.corner[0],h.corner[1],60);return x*1000,I(x,*h.up)*1000,I(x,*h.low)*1000
SRC=(783.5,798,32.5,38.5)      # her right iris in the large picture: centre and half axes, outline included
LIDX,LIDY=np.array([(228,455),(240,410),(290,345),(350,305),(430,283),(520,275),(600,290),(660,330),(700,380),(718,428)]).T/4+np.array([[650],[680]])      # the edge of the upper lid there
LIDM=np.array([(70,425),(130,310),(215,235),(290,262),(360,222),(440,200),(520,198),(610,212),(672,254),(706,292),(700,330),(690,352),(660,322),(600,284),(520,268),(430,277),(350,300),(290,340),(245,398),(230,450),(240,520),(262,575),(240,565),(185,500),(155,465),(95,440)])/4+[650,680]      # lid and lashes
def sample(big,sx,sy):
    i,j=np.floor(sx).astype(int),np.floor(sy).astype(int);fx,fy=(sx-i)[...,None],(sy-j)[...,None];return big[j,i]*(1-fx)*(1-fy)+big[j,i+1]*fx*(1-fy)+big[j+1,i]*(1-fx)*fy+big[j+1,i+1]*fx*fy
def eyes(im,big,s,kind='calm'):
    """opening as in the calm drawing; iris, upper lid and lashes projected from the large picture"""
    x,U,L=lids();sx_=x*s;op=np.vstack([np.stack([sx_,U+1.2],1),np.stack([sx_,L+.9+np.interp(x,[25,28,38],[3.5,3,0])],1)[::-1]]);mask=Image.new('L',im.size,0);ImageDraw.Draw(mask).polygon(P(op),fill=255);mask=mask.filter(ImageFilter.GaussianBlur(.28*K))
    if kind=='blink':      # closed: skin where the eye was; her lid comes down with the shape key, its edge and lashes are painted at the bottom
        d=ImageDraw.Draw(im);k=np.linspace(27,67,9);b=np.interp(k,x,L)+1.2;stroke(d,[(s*a,c) for a,c in zip(k,b)],[.5,1.6,2.4,2.7,2.9,3.1,3.2,2.8,1.4],INK)
        for a,e in(((66,b[-1]+.2),(72.5,97.2)),((62.5,b[-2]-.4),(67.6,92.6)),((58,b[-3]-.6),(61.4,89.6))): stroke(d,[(s*a[0],a[1]),(s*(a[0]+e[0])/2,(a[1]+e[1])/2-.7),(s*e[0],e[1])],[2.2,1.2,.1],INK)
        stroke(d,[(s*31,126.6),(s*39,129.6),(s*48,130.2),(s*57,128)],[.1,.7,.6,.1],(206,142,114));return
    soft(im,ell(s*45,96,24,8),SHADE,.22,2.2)
    gx,gy=np.meshgrid(np.arange(im.size[0])/K+X0,Z0+WZ-np.arange(im.size[1])/K);ax=gx*s;Ux=np.interp(ax,x,U);E=np.ones((*gx.shape,3))*np.array([250,247,243.])
    dep=np.interp(ax,[25,32,44,58,67],[2.5,4.2,4.8,5.8,7]);sh=np.clip((gy-(Ux-dep))/.5+.5,0,1)[...,None];E*=1-sh*(1-np.array([.80,.765,.80]))
    cx,cz,rx,rz=(s*43.0+.9,107.2,13.3,16.8) if kind!='afraid' else (s*43.0+.6,106.4,10.6,12.6);u,v=(gx-cx)/rx,(gy-cz)/rz;r=np.hypot(u,v);box=r<1.03;a,b,qx,qz=SRC;c=sample(big,a+u[box]*qx,b-v[box]*qz);vv=v[box]
    t=np.interp(vv,[-1,-.25,.25,.75],[1.04,.93,.70,.52])[:,None];hl=np.clip(1.25-np.hypot((u[box]+.45)/.17,(vv-.40)/.155),0,.25)[:,None]*4;c=c*t*(1-hl)+np.array([255,255,252.])*hl
    warm=np.exp(-((u[box]/.62)**2+((vv+.52)/.26)**2))[:,None];c=c*(1-.38*warm)+np.array([158,208,128.])*.38*warm;rim=np.clip((r[box]-.86)/.1,0,1)[:,None]*np.interp(vv,[-1,0],[.34,.12])[:,None];c=c*(1-rim)+np.array([74,110,66.])*rim
    al=np.clip((1.0-r[box])/.05,0,1)[:,None];E[box]=E[box]*(1-al)+np.clip(c,0,255)*al;s2=np.clip((gy-(Ux-5.0))/1.2+.5,0,1)[...,None]*(r<1)[...,None]*(1-.0);E*=1-s2*(1-np.array([.50,.58,.54]))
    mask=Image.fromarray((np.asarray(mask)*np.clip((ax-27.2)/1.6,0,1)).astype(np.uint8));im.paste(Image.fromarray(np.clip(E,0,255).astype(np.uint8)),mask=mask)
    # upper lid with lashes, projected: the same place along the lid, the same distance from its edge
    q=(ax>14)&(ax<84)&(gy>92)&(gy<134);e_=67-ax[q];px=707+np.where(e_<0,e_*1.6,e_)*2.95;Uc=np.interp(np.clip(ax[q],25.5,67),x,U);py=np.interp(px,LIDX,LIDY)-(lambda h:np.where(h<0,h*1.5,np.where(h>5,5+(h-5)*1.75,h)))(gy[q]-Uc)*np.interp(ax[q],[25,46],[6.,2.2]);m=Image.new('L',(int(LIDM[:,0].max())*4+80,int(LIDM[:,1].max())*4+80),0);ImageDraw.Draw(m).polygon([tuple(p) for p in LIDM*4],fill=255);m=np.asarray(m)
    ix,iy=np.clip((px*4).astype(int),0,m.shape[1]-1),np.clip((py*4).astype(int),0,m.shape[0]-1);c=sample(big,px,py);lum=c@[.3,.59,.11];al=np.clip((128-lum)/62,0,1)*(m[iy,ix]>0);A=np.asarray(im).astype(float).copy();A[q]=A[q]*(1-al[:,None])+np.minimum(c*.72,np.array(INK))*al[:,None];im.paste(Image.fromarray(A.astype(np.uint8)))
    d=ImageDraw.Draw(im);stroke(d,[(s*36,117.2),(s*31,114.2),(s*27.8,110),(s*25.6,105.6)],[2.2,2.0,1.4,.2],(46,25,20))
    # below: only a short faint line at the outer corner
    d=ImageDraw.Draw(im);stroke(d,[(s*52,91.6),(s*59,93.6),(s*64.5,97.6)],[.1,.75,.35],LINE)
    soft(im,[(s*25,121),(s*29,127),(s*36,130.6),(s*46,131.6),(s*40,128.4),(s*32,123.6),(s*27,117)],SHADE,.6,.7);d=ImageDraw.Draw(im);stroke(d,[(s*26.8,125.4),(s*35.9,130.6),(s*46,131.8),(s*57,128.8)],[.15,.95,.8,.1],LINE)
def brow(im,s,up,lo):
    """thinner than its outline, the inner end tapers and carries single hairs"""
    u,l=np.array(up,float),np.array(lo,float);m=(u+l)/2;u=m+(u-m)*.86;l=m+(l-m)*.86;u[0]=m[0]+(u[0]-m[0])*.42;l[0]=m[0]+(l[0]-m[0])*.42;a,b=spline(u),spline(l);d=ImageDraw.Draw(im);d.polygon(P(np.vstack([a,b[::-1]])*[s,1]),fill=BROW)
    stroke(d,l*[s,1.],[.4,1.0,1.1,1.0,.8,.3],BROWL);stroke(d,u*[s,1.],[.3,.7,.8,.8,.7,.3],BROWL);e=u[1]-u[0];e/=np.hypot(*e);n=np.array([-e[1],e[0]])
    for t,h,r in((.02,-.2,5.),(.16,1.6,5.6),(.34,2.6,5.2),(.10,-1.7,4.4)): p=m[0]+(m[1]-m[0])*t*2+n*h*.5;stroke(d,np.array([p+e*3.4,p,p-e*r*.55+n*(.9 if h>-1 else -.1)])*[s,1],[1.5,1.1,.1],BROW)
    c=spline(m)[10:78:12]*[s,1];stroke(d,c,[.1,.7,.6,.1],(126,62,36))
def fringe_shadow(im):
    import hairtrace as HT
    m=Image.new('L',im.size,0);d=ImageDraw.Draw(m)
    for k,(_,_,q) in enumerate(HT.FRINGE):
        o=np.array([((p[0]-335.9)*2.896,(141.8-p[1])*2.896) for p in q])
        for dx,dz in((1.2,-2.0),(2.2,-4.2),(-1.4,-2.6)): d.polygon(P(o+[dx,dz]),fill=215)
    m=np.asarray(m.filter(ImageFilter.GaussianBlur(.8*K))).astype(float);m=m*np.clip((66-np.abs(np.arange(im.size[0])/K+X0))/10,0,1)[None];im.paste(SHADE,mask=Image.fromarray(m.astype(np.uint8)))
def freckles(im):
    """a loose scatter: denser on nose and upper cheeks, single ones further out"""
    m=Image.new('L',im.size,0);d=ImageDraw.Draw(m);rng=np.random.default_rng(23);n=0
    while n<62:
        x=rng.normal(0,30);z=rng.normal(77.5-.0022*x*x*.6,7.2)
        if abs(x)>64 or z>90 or z<58 or (abs(x)<9 and z<67) or (abs(x)>24 and z>88): continue
        r=rng.uniform(.30,.85)*(1 if abs(x)<45 else .8);d.polygon(P(ell(x,z,r*rng.uniform(1,1.25),r*.9,14)),fill=int(rng.uniform(70,185)));n+=1
    im.paste(FRECK,mask=m.filter(ImageFilter.GaussianBlur(.18*K)))
C1=(np.array([[.9377817524,-.3465255175,-.0220329424],[-.0126031551,-.0973823562,.9951672408]]),2943.533300407412,(819.9104023152619,1133.3742782090508))      # the camera of the large picture, measured
def mouth_afraid(im,big):
    """the drawn open mouth, projected from the large picture"""
    a=np.asarray(im).astype(float).copy();gx=np.arange(im.size[0])/K+X0;gz=Z0+WZ-np.arange(im.size[1])/K;jx=np.where((gx>-36)&(gx<24))[0];jz=np.where((gz>10)&(gz<50))[0];x=gx[jx]/1000-.004;q=np.zeros((len(jz),len(jx),2));c,s,t=C1
    for i,j in enumerate(jz): z=gz[j]/1000;y=h.Y(x,np.full(len(x),z));W=np.stack([x,y,np.full(len(x),z)],1);q[i]=np.stack([W@c[0]*s+t[0],-(W@c[1])*s+t[1]],1)
    B=1.0863;pg=[((X-1200)*B+483.3,Y*B+452.7) for X,Y in((1543,474),(1590,478),(1640,477),(1642,515),(1636,552),(1614,582),(1555,582),(1500,540),(1502,518),(1522,498))];m=Image.new('L',(1728,2304),0);ImageDraw.Draw(m).polygon(pg,fill=255);m=np.asarray(m.filter(ImageFilter.GaussianBlur(4))).astype(float)
    col=sample(big,q[...,0],q[...,1]);al=sample(m[...,None],q[...,0],q[...,1])/255;sk=np.array([254,217,190.]);lum=np.abs(col-sk).max(-1,keepdims=True);al=al*np.clip((lum-10)/22,0,1);R=np.ix_(jz,jx);a[R]=a[R]*(1-al)+col*al;return Image.fromarray(np.clip(a,0,255).astype(np.uint8))
def mouth_grin(im):
    """own reading: no grin is drawn. Same line, teeth and colours as the open mouth of the large picture"""
    up=spline([(-25,45),(-13,41.6),(1,40.6),(15,42.4),(28.6,48)]);lo=spline([(28.6,48),(23,35),(10,27.4),(-4,26.6),(-17,33),(-25,45)]);p=np.vstack([up,lo[1:]]);d=ImageDraw.Draw(im);d.polygon(P(p),fill=(112,56,50))
    m=Image.new('L',im.size,0);ImageDraw.Draw(m).polygon(P(p),fill=255);t=Image.new('RGB',im.size,(112,56,50));e=ImageDraw.Draw(t);e.polygon(P(ell(3,27,15,7.4)),fill=(196,104,88));e.polygon(P(np.vstack([up+[0,3],spline([(28.6,43.4),(15,37.0),(1,35.0),(-13,36.6),(-25,41)])])),fill=(252,248,240));im.paste(t,mask=m)
    d=ImageDraw.Draw(im);stroke(d,[(-26.6,47),(-25,45),(-13,41.6),(1,40.6),(15,42.4),(28.6,48),(30,50)],[.3,1.5,1.2,1.1,1.2,1.7,.3],(92,46,36));stroke(d,[(28.6,48),(23,35),(10,27.4),(-4,26.6),(-17,33),(-25,45)],[1.1,1.0,1.2,1.2,1.0,1.1],(92,46,36));stroke(d,[(-3,22.4),(3,21.8),(9,22.6)],[.1,.8,.1],(176,112,90));return im
def paint(kind='calm'):
    big=np.asarray(Image.open(D+'tam-afraid-gemini.jpg').convert('RGB')).astype(float);im=Image.new('RGB',(WX*K,WZ*K),SK)
    for s in(-1,1): soft(im,ell(s*43,74,24,9),BLUSH,.60,6);soft(im,ell(s*47,74,14,5.5),(243,166,134),.24,4.5);soft(im,ell(s*50,44,9,13),SHADE,.16,6)
    soft(im,ell(0,76,16,5),BLUSH,.50,4);soft(im,[(-3,82),(-7,72),(-14,62),(-9,58),(-4,62),(-2,72)],SHADE,.50,2.2);soft(im,ell(1.5,57.4,8,2.4),SHADE,.45,1.4);freckles(im);fringe_shadow(im)
    # nose: a short bridge line, the tip's shadow, one nostril
    soft(im,spline([(-2.4,61.8),(-1.6,59.6),(3.5,58.6),(7,60.6),(3,62.0),(0,62.0)]),SHADE,.95,.35);d=ImageDraw.Draw(im)
    stroke(d,[(-1.0,79),(-1.8,74),(-4.0,68),(-4.4,64.8),(-2.8,62.0),(0,60.8)],[.1,.4,.95,1.35,1.2,.2],LINE);stroke(d,[(4.4,61.8),(6.4,63.0),(8.0,62.2)],[.2,.95,.2],LINE)
    for s in(-1,1): eyes(im,big,s,kind)
    if kind=='afraid':      # traced from the large picture, laid on the head at the picture's own angle
        brow(im,-1,[(18.5,147.6),(30,146),(44,145),(57,142),(69,134.6)],[(20.5,141.6),(31,139),(46,138),(59,135.6),(69,133.8)]);brow(im,1,[(17.5,147.6),(29,146),(43,145.6),(62,142.4),(76,136.6)],[(20,140.6),(30,138.4),(43,137.6),(58,137),(76,135.8)])
        for s in(-1,1): d=ImageDraw.Draw(im);stroke(d,[(s*13.5,138),(s*15.4,133),(s*14.6,128)],[.1,.8,.1],LINE)
        return mouth_afraid(im,big)
    up=2.2 if kind=='grin' else 0;lift=lambda p:[(x,z+up) for x,z in p]
    brow(im,1,lift([(19.0,135.4),(28,140.2),(36,142.8),(45,144.0),(58,143.0),(70.5,137.6)]),lift([(18.4,129.4),(28,132.9),(36,135.6),(45,137.6),(58,139.8),(70.5,137.0)]));brow(im,-1,lift([(20.4,134.4),(29,138.2),(37,140.8),(53,143.8),(65,143.4),(73,139.6)]),lift([(21.6,128.6),(29,131.2),(37,133.8),(53,137.8),(65,139.9),(73,139.0)]))
    if kind=='grin': return mouth_grin(im)
    # mouth: two strokes that fade in the middle, the stronger one on her left
    m=Image.new('L',im.size,0);stroke(ImageDraw.Draw(m),[(-20,41.6),(-8,39.2),(4,38.9),(18,41.2)],[.2,.8,.8,.2],110);im.paste((170,104,82),mask=m.filter(ImageFilter.GaussianBlur(.2*K)));d=ImageDraw.Draw(im)
    stroke(d,[(-22.8,42.8),(-17,40.8),(-10,39.5),(-3,38.9)],[.3,1.25,.9,.1],LINE);stroke(d,[(3,38.9),(12,39.7),(20,41.8),(25.4,44.3),(26.8,46.2)],[.1,.8,1.25,1.45,.3],LINE)
    soft(im,ell(.6,27.0,9,2.6),SHADE,.8,1.0);d=ImageDraw.Draw(im);stroke(d,[(-4.6,28.8),(.6,28.3),(5.8,28.9)],[.1,.7,.1],(176,112,90));return im
FW,FZ0,FH=.205,-.012,.205
def bake(im):
    """from the front view to the picture that is wrapped round the head"""
    M=N*2;c=np.asarray(im.filter(ImageFilter.GaussianBlur(.6))).astype(float);z=(FZ0+(1-(np.arange(M)+.5)/M)*FH);s=((np.arange(M)+.5)/M-.5)*FW;o=np.zeros((M,M,3));zz=np.clip(z,.0004,None)
    for r in range(M):
        w=float(I(zz[r],*h.width));x=np.linspace(0,w*.9999,400);a=np.arctan2(x,-h.Y(x,np.full(400,zz[r])))*.0905;X=np.sign(s)*np.interp(np.abs(s),np.maximum.accumulate(a),x)*1000
        fx=np.clip((X-X0)*K,0,im.size[0]-2);fy=min(max((Z0+WZ-z[r]*1000)*K,0),im.size[1]-2);i=fx.astype(int);j=int(fy);u=(fx-i)[:,None];v=fy-j;o[r]=(c[j,i]*(1-u)+c[j,i+1]*u)*(1-v)+(c[j+1,i]*(1-u)+c[j+1,i+1]*u)*v
    return Image.fromarray(np.clip(o,0,255).astype(np.uint8)).resize((N,N),Image.LANCZOS)
if __name__=='__main__':
    for k in('calm','grin','afraid','blink'):
        im=paint(k);im.resize((WX*7,WZ*7)).crop((60,350,1230,1480)).save('_f7_%s.png'%k);bake(im).save('tam_face_%s.png'%k)
