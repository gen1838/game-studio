"""Fergus's face pictures, 1024 px. Traced from fergus-gemini.png (its face is only 150 pixels wide): every line and tone of the calm face.
Projected from fergus-sorry-gemini.jpg: the sorry face, except what hangs before it (spectacles, locks, pencil, beard): there the skin is filled in and the lines behind the glass are traced."""
import os,sys,numpy as np,fform as B
from PIL import Image,ImageDraw,ImageFilter
N=1024;I=np.interp;FW,FA,FZ0,FH=.262,.115,-.012,.292
K=1.5;W_,H_=int(1500*K),int(1800*K);SKIN=(228,186,150);SHADE=(190,138,112);LINE=(84,50,34);INK=(46,30,24);GREY=(150,146,138)
def faceuv(p): return (.5+np.arctan2(p[0],-p[1])*FA/FW,(p[2]-FZ0)/FH)
def spline(p,n=14):
    p=np.asarray(p,float);q=np.vstack([2*p[0]-p[1],p,2*p[-1]-p[-2]]);o=[]
    for i in range(1,len(q)-2): t=np.linspace(0,1,n,endpoint=False)[:,None];a,b,c,d=q[i-1:i+3];o.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t**2+(3*b-a-3*c+d)*t**3))
    return np.vstack(o+[p[-1:]])
def poly(shape,pts,blur=0,scale=2):
    m=Image.new('L',(W_*scale,H_*scale),0);ImageDraw.Draw(m).polygon([tuple(p*scale) for p in np.asarray(pts)],fill=255);m=m.resize((W_,H_),Image.BOX);return np.asarray(m.filter(ImageFilter.GaussianBlur(blur)) if blur else m,float)/255
def lay(im,m,col): m=m[...,None];return im*(1-m)+np.asarray(col,float)*m
def ribbon(pts,w):
    q=spline(pts);k=np.linspace(0,1,len(q));ww=I(k,np.linspace(0,1,len(w)),w);t=np.gradient(q,axis=0);t/=np.maximum(np.linalg.norm(t,axis=1,keepdims=True),1e-9);n=np.stack([-t[:,1],t[:,0]],1);return np.vstack([q+n*ww[:,None]/2,(q-n*ww[:,None]/2)[::-1]])
def ell(c,rx,ry,rot=0,n=70): t=np.linspace(0,2*np.pi,n);x,y=rx*np.cos(t),ry*np.sin(t);c_,s_=np.cos(rot),np.sin(rot);return np.stack([c[0]+x*c_-y*s_,c[1]+x*s_+y*c_],1)
def fill(im,ok):
    """grows the known colours into the places that are not known, coarse to fine"""
    lv=[];a=im*ok[...,None];w=ok.astype(float)
    while min(w.shape)>3:
        lv.append((a,w));h,k=(w.shape[0]//2)*2,(w.shape[1]//2)*2;f=lambda q:(q[:h:2,:k:2]+q[1:h:2,:k:2]+q[:h:2,1:k:2]+q[1:h:2,1:k:2])/4;a,w=f(a),f(w)
    o=a/np.maximum(w,1e-6)[...,None];o[w<1e-6]=a.sum((0,1))/max(w.sum(),1e-6)
    for a,w in lv[::-1]:
        u=np.stack([np.asarray(Image.fromarray(o[...,c].astype(np.float32)).resize((w.shape[1],w.shape[0]),Image.BILINEAR)) for c in range(3)],-1);c=np.clip(w,0,1)[...,None];o=a+u*(1-c)
    return o
def blur(a,r): return np.stack([np.asarray(Image.fromarray(a[...,c].astype(np.float32)).filter(ImageFilter.GaussianBlur(r)) if 0 else Image.fromarray(np.clip(a[...,c],0,255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(r)),float) for c in range(3)],-1)
def grow(m,r): return np.asarray(Image.fromarray((m*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(r)),float)/255>.08
def shrink(m,r): return ~grow(~m,r)
def sample(im,q):
    x,y=np.clip(q[...,0],0,W_-1.01),np.clip(q[...,1],0,H_-1.01);i,j=x.astype(int),y.astype(int);u,v=(x-i)[...,None],(y-j)[...,None];return (im[j,i]*(1-u)+im[j,i+1]*u)*(1-v)+(im[j+1,i]*(1-u)+im[j+1,i+1]*u)*v
L=lambda p:np.asarray([q[:2] for q in p],float)*K
class Pen:
    def __init__(s): s.m=Image.new('L',(W_*2,H_*2),0);s.d=ImageDraw.Draw(s.m)
    def st(s,p,w,a=1.): s.d.polygon([tuple(q*2) for q in ribbon(L(p),np.asarray(w)*float(K))],fill=int(255*a));return s
    def on(s,im,col,blur=.5): m=s.m.resize((W_,H_),Image.BOX);return lay(im,np.asarray(m.filter(ImageFilter.GaussianBlur(blur)),float)/255,col)
P=lambda p,b=.6:poly(0,L(p),b*K)
S=lambda p,n=10:spline(p,n)
def strokes(im,ls,col,blur=.6):
    pn=Pen()
    for p,w in ls: pn.st(p,w)
    return pn.on(im,col,blur)
# ---- the calm face, read off the enlarged drawing
FORE=[([(367,466),(395,463),(420,458),(440,450)],[1,3,2.6,.8]),([(466,477),(490,471),(510,463)],[1,2.6,.8]),([(312,496),(340,498),(370,501),(400,499),(425,495),(448,482)],[1,3,3.4,3.4,3,.8]),([(258,547),(285,541),(310,539),(350,546),(395,552),(425,541),(445,528)],[.8,2.6,3.6,3.6,3.6,3,.8]),([(450,540),(480,520),(520,500),(555,491)],[.8,3.4,3.4,.8]),([(590,492),(620,496),(645,508),(665,525)],[1,3,2.6,.8])]
BRIDGE=[([(347,588),(352,610),(357,648)],[1,4,3]),([(403,607),(406,625),(415,642),(432,658),(445,668)],[1,4.6,4.6,3.6,1]),([(452,553),(430,575),(420,600),(424,622),(440,640),(455,648)],[.8,3,3.6,4,4,2])]
LIDS=[([(500,678),(512,660),(530,645),(560,633),(600,632),(640,640),(664,654)],[1,4,4.6,4.4,4.2,3.4,1]),([(252,678),(275,662),(300,658),(330,662),(350,672),(370,688),(383,703),(383,718),(374,735),(362,745)],[1,3,3.4,3.6,4,5,5,4.4,3.4,1]),([(604,722),(630,717),(650,705),(664,688)],[.8,3,3,1]),([(674,688),(668,712),(655,734)],[1,3,1]),
 ([(664,652),(702,641),(744,628)],[.8,2.6,.6]),([(676,676),(706,668),(732,655)],[.8,2.4,.6]),([(690,702),(720,704),(748,720)],[.8,2.2,.6]),([(496,730),(520,750),(548,764),(576,768)],[1,3,3,1]),([(524,736),(550,750),(578,754)],[.8,2.2,.8]),([(270,742),(296,758),(322,762),(346,750)],[1,2.8,2.8,1])]
FOLD=[([(515,860),(545,869),(580,883),(620,892),(645,905),(657,925),(661,945),(655,965),(645,982)],[.8,2.4,5,6,6.6,6.4,6,4,.8]),([(343,888),(337,920),(332,950),(330,972)],[1,4,4,1]),([(664,812),(676,830)],[1,2.4,1]),([(674,803),(687,819)],[1,2.4,1]),([(703,935),(704,890),(714,850),(735,806),(757,768)],[.8,3,3.4,3,.8]),
 ([(368,871),(376,858),(388,853),(399,860),(396,871),(384,869)],[1,3,3,3,2.6,1]),([(362,843),(382,834),(400,840),(414,824)],[1,3,3,.8])]
NOSE=[([(352,896),(362,914),(382,925),(406,925),(426,914),(450,899),(482,887)],[2,6,6,6,5.4,5,1.4]),([(446,846),(458,833),(474,828),(490,838),(502,855),(506,873),(500,889)],[.8,4,5,5,5.4,4.6,1])]
MOUTH=[([(366,975),(385,985),(410,989),(440,989),(480,984),(520,976),(555,966),(590,950),(612,933)],[2,6.4,5.4,4.2,4.2,4.4,5.4,6.4,6.4]),([(602,926),(612,930),(624,937)],[2,9,3]),([(355,958),(355,973),(361,990)],[2,6,1])]
STUB=[(382,945,376,958),(400,948,396,966),(414,950,413,970),(430,948,432,964),(446,936,447,960),(462,930,470,956),(482,924,492,946),(506,918,531,950),(526,912,557,940),(553,906,587,926),(572,898,594,906),(470,946,474,960),(494,936,508,956),(538,926,556,944),(422,962,421,974),(388,962,384,972)]
BROWF=([(206,644),(212,622),(225,608),(245,602),(270,608),(300,620),(325,629),(342,641),(354,660),(368,688)],[(368,688),(347,668),(330,656),(300,646),(270,635),(248,630),(232,636),(215,646),(206,644)]);BROWN=([(444,628),(470,617),(500,601),(540,582),(580,561),(605,551),(628,556),(660,571),(690,588),(704,600)],[(704,600),(680,597),(655,590),(630,588),(600,594),(570,606),(530,625),(495,641),(470,648),(455,642),(444,628)])
def brows(im,pairs):
    for u,l in pairs:
        im=lay(im,P(np.vstack([S(u),S(l)]),.5),GREY);n=len(u);w=[2]+[5]*(n-2)+[2];im=strokes(im,[(u,w),(l,[2]+[4.6]*(len(l)-2)+[2])],INK);pn=Pen();a,b=S(u,12),S(l,12)[::-1];t=np.linspace(0,1,40);a=np.stack([I(t*(len(a)-1),range(len(a)),a[:,k]) for k in(0,1)],1);b=np.stack([I(t*(len(b)-1),range(len(b)),b[:,k]) for k in(0,1)],1)
        for i,j,f in((4,14,.35),(9,20,.65),(16,27,.4),(22,33,.62),(28,37,.45)): k=np.arange(i,j,3);pn.st((a[k]*(1-f)+b[k]*f),[.6]+[2.]*(len(k)-2)+[.6])
        im=pn.on(im,(96,92,86))
    return im
def eye(im,white,lash,ic,ir,pc,pr,h,hr):
    R=lambda c,rx,ry:ell(np.array(c)*K,rx*K,ry*K,0.);w=P(white,.5);e=np.ones((H_,W_,3))*np.array([244,240,232.]);gx,gy=np.meshgrid(np.arange(W_)/K,np.arange(H_)/K);top=min(p[1] for p in white);e=lay(e,np.clip((top+16-gy)/7,0,1),(206,196,188))
    u,v=(gx-ic[0])/ir[0],(gy-ic[1])/ir[1];rr=np.hypot(u,v);e=lay(e,np.clip((1-rr)*ir[0]/1.,0,1),(26,22,20));t=np.clip((v+.5)/1.3,0,1)[...,None];col=np.array([58,54,52.])*(1-t)+np.array([128,122,116.])*t;mk=np.clip((.86-rr)*ir[0]/1.,0,1)[...,None];e=e*(1-mk)+col*mk
    e=lay(e,poly(0,R(pc,*pr),1*K),(18,15,14));e=lay(e,poly(0,R(h,hr,hr),.6),(255,255,255));im=im*(1-w[...,None])+e*w[...,None];return lay(im,P(lash,.5),(30,20,17))
def calm():
    im=np.ones((H_,W_,3))*np.array(SKIN,float);R=lambda c,rx,ry:ell(np.array(c)*K,rx*K,ry*K,0.)
    im=lay(im,poly(0,R((640,850),70,50),26*K)*.35,(222,160,124));im=lay(im,poly(0,R((395,870),42,52),18*K)*.40,(218,150,116))
    # shades as drawn: under the hood, eye sockets, under the nose, cheek hollow, under the lip
    im=lay(im,P(S([(215,300),(560,300),(735,420),(745,600),(720,600),(690,540),(655,490),(600,440),(585,470),(566,455),(545,424),(500,403),(440,396),(380,399),(332,412),(308,442),(296,520),(288,500),(262,440),(240,500),(222,600),(200,500)]),2.5)*.62,SHADE)
    for q,k in(([(447,650),(500,648),(530,636),(512,658),(500,682),(488,694),(470,716),(460,728),(450,705),(446,678)],.95),([(218,650),(250,634),(300,650),(345,668),(372,694),(352,676),(325,661),(298,657),(272,662),(250,678),(238,672)],.75),([(365,926),(405,928),(430,914),(455,900),(500,890),(484,914),(462,934),(450,952),(425,956),(400,952),(384,936)],.95),([(703,935),(702,890),(712,846),(735,804),(757,768),(761,788),(740,818),(722,852),(713,900),(712,935)],.95),([(415,1027),(470,1025),(538,1020),(530,1033),(510,1043),(490,1049),(470,1046),(450,1049),(430,1041)],1.)): im=lay(im,P(S(q),1.2)*k,SHADE)
    im=strokes(im,[([(a,b),((a+c)/2+1,(b+d)/2),(c,d)],[1.,3.4,.8]) for a,b,c,d in STUB],(150,126,102),.8);im=strokes(im,FORE,(150,98,70));im=strokes(im,BRIDGE+LIDS+FOLD,(112,68,46));im=strokes(im,[([(413,1027),(470,1026),(538,1020)],[1,3,1])],(120,74,54))
    im=eye(im,[(266,701),(285,692),(310,687),(335,687),(352,693),(362,705),(365,718),(358,730),(345,737),(325,735),(300,723),(280,712)],[(260,698),(274,686),(300,678),(325,676),(348,680),(364,691),(374,707),(370,722),(364,708),(352,695),(335,689),(310,689),(286,694),(268,704)],(336,706),(23,27),(341,703),(11,15),(330,699),6)
    im=eye(im,[(526,691),(540,675),(560,664),(590,661),(625,663),(645,670),(658,682),(652,695),(635,705),(605,712),(575,706),(550,699)],[(512,684),(530,668),(550,656),(580,651),(620,653),(650,661),(670,675),(655,676),(640,671),(620,667),(590,666),(562,669),(543,679),(530,694),(524,692),(528,680)],(605,684),(26,28),(611,680),(12,16),(596,673),7)
    im=strokes(im,[([(268,704),(300,724),(325,737),(346,739),(360,730)],[1,2,2.4,2.4,1]),([(530,694),(560,703),(605,714),(637,707),(656,692)],[1,2,2.6,2.6,1])],(120,78,58));im=brows(im,(BROWF,BROWN));return strokes(im,NOSE+MOUTH,INK)
# ---- the sorry face: what hangs before the skin in the large drawing
def ring(c,rx,ry): return ell(np.array(c,float)*K,rx*K,ry*K)
def before():
    m=np.zeros((H_,W_));add=lambda q:np.maximum(m,q)
    for q in(ring((298,798),83,87),ring((540,775),90,87)): m=add(poly(0,q))
    for q in([(362,760),(380,738),(420,732),(470,752),(470,800),(446,796),(440,770),(400,752),(372,775)],[(600,740),(646,738),(846,604),(878,628),(652,782),(610,786)],      # bridge, arm
      [(190,230),(330,230),(352,330),(318,352),(290,420),(292,500),(312,588),(290,588),(262,520),(246,440),(230,470),(224,560),(212,600),(190,640)],[(330,230),(470,230),(530,320),(480,346),(420,392),(380,392),(340,372),(318,352)],[(500,322),(560,330),(596,390),(598,470),(576,532),(545,566),(552,530),(566,470),(560,400)],      # hair
      [(640,470),(690,475),(850,560),(900,620),(870,650),(720,560)],[(680,390),(770,450),(800,600),(840,650),(800,820),(812,1000),(1000,1000),(1000,300),(680,300)],      # pencil, side hair
      [(290,930),(340,985),(364,1040),(400,1090),(424,1096),(444,1060),(455,1046),(500,1046),(520,1080),(555,1100),(600,1075),(650,1040),(690,975),(740,925),(770,850),(782,760),(840,760),(840,1300),(290,1300)]): m=add(P(q))      # beard
    return m>.5
def sorry():
    im=np.asarray(Image.open(os.path.join(B.HERE,'sorry_head.png')).convert('RGB').resize((W_,H_),Image.LANCZOS),float);gap=grow(before(),5*K);gx,gy=np.meshgrid(np.arange(W_)/K,np.arange(H_)/K);edge=np.interp(gy,B.EDGE[:,1],B.EDGE[:,0]);out=(gx<edge+9)|(gy<330)|(gy>1100)
    ok=~(gap|out);skin=np.ones_like(im)*np.array(SKIN,float);lum=im.mean(2);clean=ok&(lum>150)&(im[...,0]>200);f=fill(np.where(clean[...,None],im,0),clean);f=blur(f,14*K);w=np.asarray(Image.fromarray((ok*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(3*K)),float)/255;w=np.clip((w-.5)*2,0,1)[...,None];im=f*(1-w)+im*w
    im=strokes(im,[([(496,752),(520,762),(548,770),(580,776)],[1,2.6,2.6,1]),([(505,730),(540,745),(575,752)],[1,2.4,1]),([(262,770),(290,784),(322,786),(350,772)],[1,2.6,2.6,1])],(112,68,46));return im
def points():
    M=N;z=FZ0+(1-(np.arange(M)+.5)/M)*FH;s=((np.arange(M)+.5)/M-.5)*FW;Z=np.clip(z,.0004,.272);o=np.zeros((M,M,3));h=B.FACE
    for r in range(M):
        w=float(I(Z[r],*h.width));x=np.linspace(0,w*.9999,500);y=h.Y(x,np.full(500,Z[r]));a=np.maximum.accumulate(np.arctan2(x,-y))*FA;X=np.interp(np.abs(s),a,x);o[r]=np.stack([np.sign(s)*X,np.interp(X,x,y),np.full(M,Z[r])],1)
    return o
def bake(im):
    """drawing -> head. Beyond the far cheek the drawing shows nothing: there the near side is mirrored"""
    Q=points();n=B.FACE.normal(Q[...,0].ravel(),Q[...,2].ravel()).reshape(Q.shape);f=-(n@B.VIEW);a=sample(im,B.pic(Q)*K);b=sample(im,B.pic(Q*[-1,1,1])*K);w=np.clip((f-.05)/.09,0,1);w=np.where(Q[...,0]>-.03,1,w)[...,None];w=w*w*(3-2*w);o=a*w+b*(1-w)
    a=np.abs(np.degrees(((np.arange(N)+.5)/N-.5)*FW/FA));z=FZ0+(1-(np.arange(N)+.5)/N)*FH;e=np.maximum(np.clip((a-56)/7,0,1)[None,:],np.maximum(np.clip((.003-z)/.005,0,1),np.clip((z-.232)/.02,0,1))[:,None])[...,None];return o*(1-e)+np.array(SKIN)*e
def main():
    for n,f in(('calm',calm),('sorry',sorry)):
        im=f();Image.fromarray(np.clip(im,0,255).astype(np.uint8)).resize((1500,1800),Image.LANCZOS).save('_paint_%s.png'%n);o=bake(im);Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save('fergus_face_%s.png'%n)
if __name__=='__main__': main()
