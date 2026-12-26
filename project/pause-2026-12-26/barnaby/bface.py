"""Barnaby's face pictures, 1024 px. Projected: tones from the approved calm drawing; nose, stubble and fine lines from the large drawing (same head, same angle); the afraid face whole from the large drawing.
Traced from the calm drawing: brows, lids, eyes, mouth, creases, hatching. Everything is painted in the drawing's own place and then laid on the head."""
import os,sys,numpy as np,btrace as T,bform as B
from PIL import Image,ImageDraw,ImageFilter
D=os.environ.get('DESIGNS','/home/user/game-studio/project/kitewake/new-designs/');N=1024;I=np.interp
FW,FA,FZ0,FH=.262,.115,-.012,.274
W_,H_=1800,1980;SKIN=(236,176,140)
def faceuv(p): return (.5+np.arctan2(p[0],-p[1])*FA/FW,(p[2]-FZ0)/FH)
def spline(p,n=14):
    p=np.asarray(p,float);q=np.vstack([2*p[0]-p[1],p,2*p[-1]-p[-2]]);o=[]
    for i in range(1,len(q)-2): t=np.linspace(0,1,n,endpoint=False)[:,None];a,b,c,d=q[i-1:i+3];o.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t**2+(3*b-a-3*c+d)*t**3))
    return np.vstack(o+[p[-1:]])
L=lambda p:np.asarray(p,float)*[940/1500,1050/1675]+[320,880]      # places read off the enlarged piece
def poly(shape,pts,blur=0,scale=2):
    m=Image.new('L',(W_*scale,H_*scale),0);ImageDraw.Draw(m).polygon([tuple(p*scale) for p in np.asarray(pts)],fill=255);m=m.resize((W_,H_),Image.BOX);return np.asarray(m.filter(ImageFilter.GaussianBlur(blur)) if blur else m,float)/255
def outline(p):
    n=len(p);o=[]
    k=[i for i in range(n) if len(p[i])>2] or [0];P=[q[:2] for q in p]
    for a,b in zip(k,k[1:]+[k[0]+n]): s=[P[i%n] for i in range(a,b+1)];o.append(spline(s,8)[:-1] if len(s)>2 else np.array(s[:1],float))
    return B.big(np.vstack(o))
def lay(im,m,col): m=m[...,None];return im*(1-m)+np.asarray(col,float)*m
def ribbon(pts,w):
    q=spline(pts);k=np.linspace(0,1,len(q));ww=I(k,np.linspace(0,1,len(w)),w);t=np.gradient(q,axis=0);t/=np.maximum(np.linalg.norm(t,axis=1,keepdims=True),1e-9);n=np.stack([-t[:,1],t[:,0]],1);return np.vstack([q+n*ww[:,None]/2,(q-n*ww[:,None]/2)[::-1]])
class Pen:
    """collects strokes of one colour, drawn at three times the size"""
    def __init__(s): s.m=Image.new('L',(W_*2,H_*2),0);s.d=ImageDraw.Draw(s.m)
    def st(s,p,w,a=1.): s.d.polygon([tuple(q*2) for q in ribbon(L(p),np.asarray(w)*1.)],fill=int(255*a));return s
    def on(s,im,col,blur=.6): m=s.m.resize((W_,H_),Image.BOX);return lay(im,np.asarray(m.filter(ImageFilter.GaussianBlur(blur)),float)/255,col)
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
_c=None
def sources():
    global _c
    if _c is None:
        small=Image.open(D+'barnaby-gemini.png').convert('RGB').crop((340,40,540,260));big=Image.open(D+'barnaby-lost-gemini.jpg').convert('RGB');s=B._s;M=np.linalg.inv(np.array([[s[0],-s[1],s[2]],[s[1],s[0],s[3]],[0,0,1]]));w=np.asarray(big.transform((W_,H_),Image.AFFINE,tuple(M[:2].ravel()),Image.BICUBIC),float)
        hair=np.zeros((H_,W_),bool)
        for q in T.LOCKS+[T.BURN,T.NAPE]+T.FORE: hair|=grow(poly(0,outline(q[3])),9)
        edge=np.vstack([spline(np.vstack([[(350,840)],B.EDGE,[(850,1925),(905,1912),(960,1888),(1015,1850),(1070,1800),(1110,1745),(1150,1690),(1240,1560),(1300,1300),(1250,900),(1130,730),(900,660),(650,700),(420,720)]])[:,:]*1.)]);face=shrink(poly(0,edge)>.5,9);_c=dict(small=small,big=w,hair=hair,face=face)
    return _c
BROWR=[(390,62),(350,98),(300,125),(240,146),(170,158),(110,174),(75,208),(50,262),(42,350)],[(42,350),(68,304),(110,270),(180,256),(260,241),(330,216),(388,182),(415,142),(410,95),(390,62)]
BROWL=[(672,35),(700,57),(760,81),(840,95),(930,98),(1020,91),(1100,90),(1160,111),(1210,151),(1250,197),(1282,247)],[(1282,247),(1230,223),(1180,196),(1100,185),(1030,192),(940,200),(850,196),(770,176),(710,141),(680,95),(672,35)]
def calm():
    c=sources();s=c['small'];a=np.asarray(s.filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MedianFilter(5)),float);up=lambda q,r=9:np.stack([np.asarray(Image.fromarray(q[...,k].astype(np.uint8)).resize((W_,H_),Image.BICUBIC).filter(ImageFilter.GaussianBlur(r)),float) for k in range(3)],-1)
    lines=~(c['hair']|~c['face'])
    # everything that is drawn anew is taken out of the tones first
    out=np.zeros((H_,W_),bool)
    for u,l in(BROWR,BROWL): out|=grow(poly(0,L(np.vstack([u,l]))),9)
    for e in([(140,500),(140,430),(180,360),(260,320),(340,322),(410,365),(445,440),(450,520),(425,590),(350,605),(230,600),(170,550)],[(815,420),(830,330),(900,270),(1000,262),(1080,275),(1160,330),(1200,430),(1185,490),(1110,545),(1000,565),(880,565),(830,480)],[(300,1040),(540,1025),(820,975),(1090,900),(1150,920),(1150,1000),(1100,1090),(1000,1200),(850,1265),(680,1280),(470,1265),(390,1190)],[(1280,560),(1310,540),(1345,600),(1350,700),(1310,730),(1270,700)],[(480,790),(640,770),(800,780),(790,850),(600,930),(500,890)]): out|=poly(0,L(e))>.5
    for x,y,r in((1050,840,38),): out|=poly(0,ell((x,y),r,70))>.5
    k=lines&~out;base=up(a,8);im=fill(base,shrink(k,5));sk=np.array([238,178,143.])
    im=blur(im,7)
    # lines of the large drawing: how much darker a place is than its surroundings
    g=c['big'];gi=Image.fromarray(np.clip(g,0,255).astype(np.uint8));bg=np.asarray(gi.resize((W_//4,H_//4),Image.BOX).filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(3)).resize((W_,H_),Image.BICUBIC),float);ra=np.clip((g+4)/(bg+4),0,1)
    def take(im,pts,k=1.,soft=9,cut=.94):
        m=poly(0,pts,soft)*(~c['hair'])*c['face'];r=np.clip(ra/cut,0,1)**k;return im*(1-m[...,None]*(1-r))
    im=take(im,[(395,1560),(460,1660),(520,1740),(620,1800),(760,1820),(900,1800),(1000,1740),(1080,1640),(1130,1520),(1200,1560),(1100,1800),(950,1930),(700,1950),(500,1860),(380,1640)],.60)     # stubble
    # nose: shade, light and line of the large drawing in the calm face's own red
    nb=[(622,1140),(640,1180),(628,1240),(612,1290),(590,1330),(572,1368),(576,1405),(600,1430),(650,1462),(690,1476),(740,1465),(790,1430),(812,1395),(818,1350),(806,1310),(780,1292),(740,1280),(690,1230),(660,1180)]
    m=poly(0,nb,5);und=poly(0,spline([(590,1405),(640,1432),(690,1425),(740,1405),(790,1398),(795,1420),(745,1455),(690,1474),(645,1458),(600,1428)]),4);im=lay(im,und*.45,(196,108,84));im=lay(im,poly(0,ell((690,1452),62,16,-.1),9)*.25,(188,98,78));hl=np.clip((g.min(-1)-bg.min(-1)*0-150)/60,0,1);im=take(im,[(560,1120),(655,1100),(668,1200),(650,1290),(618,1360),(640,1420),(700,1420),(780,1380),(790,1290),(835,1300),(835,1400),(790,1450),(690,1492),(600,1470),(550,1400),(560,1320),(600,1240),(605,1180)],1.15,4,.90)
    im=lay(im,poly(0,ell((640,1378),20,9,-.35),4)*.55,(250,206,172))
    # around the eyes
    sh=(206,136,108);P=lambda p,b:poly(0,L(p),b)
    im=lay(im,P([(712,330),(735,265),(790,228),(870,218),(840,262),(815,310),(790,350),(740,352)],8)*.75,(202,128,102));im=lay(im,P([(800,300),(850,262),(910,246),(980,252),(1060,272),(960,262),(870,285),(825,330)],6)*.5,sh);im=lay(im,P([(410,240),(440,280),(480,340),(505,400),(500,440),(450,400),(400,340),(330,300),(240,310),(300,285),(380,285)],9)*.6,(214,142,114))
    pen=Pen();pen.st([(812,302),(850,268),(905,250),(960,250),(1005,258)],[2,6,7,5,1]).st([(238,308),(285,293),(335,292),(388,312)],[1,4,4,1],.7)
    pen.st([(412,248),(452,300),(490,362),(515,425),(505,470)],[1,4,6,8,3],.95);im=pen.on(im,(120,62,44))
    def eye(im,white,up_,lo_,ic,ir,pc,pr,h,und):
        w=poly(0,L(spline(white+white[:1])),.8);e=np.ones((H_,W_,3))*np.array([250,248,244.]);e=lay(e,P(up_+[(x,y+27) for x,y in lo_],4),(212,204,204));R=940/1500
        q=L(ic);e=lay(e,poly(0,ell(q,ir[0]*R,ir[1]*R),.8),(24,52,32));gx,gy=np.meshgrid(np.arange(W_),np.arange(H_));v=(gy-q[1])/(ir[1]*R);t=np.clip((v+1)/2,0,1)[...,None];col=np.array([58,112,70.])*(1-t)+np.array([146,200,136.])*t;m=poly(0,ell(q,ir[0]*R*.86,ir[1]*R*.87),1.2)[...,None];e=e*(1-m)+col*m
        u=(gx-q[0])/(ir[0]*R);ring=np.exp(-(((np.hypot(u,v)-.62)/.13)**2))[...,None]*m*.22;e=e*(1-ring)+np.array([44,96,58.])*ring;e=lay(e,poly(0,ell(L(pc),pr[0]*R,pr[1]*R),1.2),(14,24,18));e=lay(e,poly(0,ell(L((ic[0]+ir[0]*.28,ic[1]+ir[1]*.52)),ir[0]*R*.26,ir[1]*R*.16),2.5)*.6,(186,226,170));e=lay(e,P(up_+[(x,y+15) for x,y in lo_],2)*.35,(60,70,70));e=lay(e,poly(0,ell(L(h),h[2]*R,h[2]*R*1.02) if 0 else ell(L(h[:2]),h[2]*R,h[2]*R*1.05),.7),(255,255,255))
        im=im*(1-w[...,None])+e*w[...,None];im=lay(im,P(spline(up_)[:].tolist()+spline(lo_).tolist(),.7),(34,20,18));pn=Pen();pn.st(und,[1,6,7,1],.9);return pn.on(im,(92,50,38))
    im=eye(im,[(168,488),(178,430),(208,388),(250,362),(300,354),(348,360),(388,385),(418,428),(434,480),(430,530),(406,564),(360,578),(290,578),(235,565),(192,530)],[(160,498),(148,470),(150,430),(176,383),(216,349),(266,332),(320,331),(370,349),(406,385),(426,432)],[(424,430),(410,414),(384,386),(345,364),(300,359),(250,367),(212,392),(184,432),(172,498)],(345,482),(65,84),(348,476),(34,41),(322,438,24),[(240,580),(290,578),(345,580),(400,572)])
    im=eye(im,[(838,410),(852,365),(885,333),(930,309),(985,301),(1040,306),(1092,329),(1138,370),(1166,425),(1163,470),(1130,505),(1070,530),(1000,540),(925,538),(870,505),(842,455)],[(830,412),(830,390),(838,348),(872,305),(930,283),(1000,277),(1062,285),(1117,311),(1162,356),(1186,420),(1181,448)],[(1181,448),(1160,416),(1134,372),(1090,333),(1040,311),(985,305),(930,313),(882,338),(852,372),(840,410)],(1008,440),(71,91),(1006,426),(38,46),(984,405,27),[(878,544),(950,545),(1020,538),(1092,524)])
    # brows
    for u,l,d in((*BROWR,1),(*BROWL,-1)):
        p=np.vstack([spline(u),spline(l)[1:]]);im=lay(im,poly(0,L(p),.7),(203,152,66));o=np.array(l,float);im=lay(im,poly(0,L(np.vstack([spline(l),(spline(l)-[0,34])[::-1]])),3)*poly(0,L(p),.7)*.55,(168,112,44));pn=Pen()
        for q in(u,l): pn.st(q,[5,9,9,9,8,5])
        m_=(spline(u)[::-1][:: max(1,len(spline(u))//12)],);im=pn.on(im,(66,36,22));pn=Pen();U=spline(u);V=spline(l)[::-1];n=12
        for i in range(n):
            t=(i+.6)/n;a=U[int(t*(len(U)-1))];b=V[int(t*(len(V)-1))];
            if i<4 or i==9: pn.st([a*.72+b*.28+[d*-8,0],a*.5+b*.5,a*.25+b*.75+[d*10,0]],[1,3.4,1],.75)
        im=pn.on(im,(146,96,40))
    # mouth
    top=[(320,1055),(420,1053),(540,1045),(680,1025),(820,995),(950,965),(1040,940),(1092,922)];rt=[(1092,922),(1122,940),(1130,985),(1110,1050),(1060,1120),(990,1180),(900,1225),(800,1250),(680,1258),(560,1255),(480,1243),(430,1208),(382,1148),(320,1055)]
    mo=np.vstack([spline(top),spline(rt)[1:]]);im=lay(im,poly(0,L(mo),.7),(247,244,238));M=poly(0,L(mo),.7)
    im=lay(im,P([(1040,935),(1130,920),(1130,1000),(1095,1050),(1070,1000)],8)*M*.45,(188,176,168));im=lay(im,P([(420,1200),(560,1235),(800,1228),(960,1170),(1060,1080),(1100,1060),(1000,1200),(800,1270),(500,1270)],7)*M*.5,(214,206,200));im=lay(im,P([(320,1050),(372,1056),(392,1110),(420,1170),(436,1215),(380,1160)],1.2)*M,(58,32,28))
    pn=Pen();pn.st(top,[8,10,9,9,10,11,12,13]).st(rt,[13,14,13,12,11,10,10,11,11,11,12,13,14,9]);pn.st([(838,1116),(895,1115),(950,1100),(1000,1106),(1058,1076),(1112,1045)],[1,4,5,6,7,8],.9).st([(1028,1088),(1022,1068),(1014,1046)],[6,4,1],.9).st([(410,1158),(455,1151),(506,1161)],[8,5,1],.9);im=pn.on(im,(52,28,24))
    # creases and the shade under the lip
    im=lay(im,P([(1040,836),(1110,846),(1170,888),(1200,945),(1185,975),(1150,910),(1090,868)],6)*.55,(206,122,94));im=lay(im,poly(0,ell(L((672,1372)),98,17,-.02),6)*.75,(200,124,98))
    pn=Pen();pn.st([(1036,838),(1105,848),(1160,886),(1192,942)],[1,7,9,2],.95).st([(282,968),(246,1012),(230,1082)],[1,5,1],.8).st([(545,1362),(610,1354),(700,1356),(800,1360)],[1,5,6,1],.85);pn.st([(584,48),(600,108),(628,160)],[2,6,1],.8).st([(612,52),(624,112),(662,186)],[1,6,1],.8).st([(432,42),(442,74),(432,108)],[1,5,1],.6).st([(1278,128),(1305,160),(1326,212)],[1,7,1],.7);im=pn.on(im,(140,76,54))
    # forehead creases as in the calm drawing
    F=lambda p:(np.asarray(p,float)-[320,880])/[940/1500,1050/1675];pn=Pen();pn.st(F([(762,808),(730,838),(702,868)]),[1,4,1],.5).st(F([(548,848),(580,866),(602,884)]),[1,4,1],.5);im=pn.on(im,(170,100,74))
    pn=Pen()
    for p,q in(((1215,600),(1130,665)),((1180,600),(1090,670)),((1130,600),(1040,675)),((1085,605),(1005,670)),((1040,615),(985,670)),((780,595),(835,625)),((820,595),(880,650)),((870,610),(905,650)),((920,620),(960,680)),((600,590),(530,660)),((628,595),(560,680)),((662,610),(610,675)),((575,620),(500,690)),((250,655),(140,740)),((215,665),(120,735)),((285,680),(205,770)),((300,700),(245,745)),((345,668),(315,700))): p,q=np.array(p,float),np.array(q,float);pn.st([p,(p+q)/2+[2,3],q],[1.5,5.5,1.5],.8)
    im=pn.on(im,(186,92,68),1.)
    for x,y,r in((605,480,6),(715,468,6),(755,512,8),(1330,410,8),(1258,470,6),(676,540,5),(560,520,5),(1180,560,5),(236,628,5),(150,620,5),(1110,700,5)): im=lay(im,poly(0,ell(L((x,y)),r*.9,r*.8),1.4)*.7,(196,112,84))
    for x,y,h,w in((1141,1320,78,14),(1048,868,72,13)): im=drop(im,x,y,h,w)
    return im
def drop(im,x,y,h,w):
    p=np.vstack([spline([(x-2,y-h),(x+w*.35,y-h*.5),(x+w,y-w*.6),(x,y+w*.7),(x-w,y-w*.6),(x-w*.35,y-h*.5),(x-2,y-h)])]);im=lay(im,poly(0,p+[1.5,4],3)*.5,(178,104,84));im=lay(im,poly(0,p,1.),(232,230,232));im=lay(im,poly(0,(p-[x,y])*[.45,.55]+[x-w*.15,y-h*.06],2),(255,255,255));q=ribbon([(x-w,y-w*.9),(x-w*.72,y+w*.25),(x,y+w*.75),(x+w*.72,y+w*.25),(x+w,y-w*.9)],[1,3,4,3,1]);return lay(im,poly(0,q,.8),(128,98,96))
def lost():
    c=sources();im=c['big'].copy();ok=c['face']&~c['hair'];return fill(im,ok)
def points():
    """the place on the head of every pixel of the face picture"""
    M=N;z=FZ0+(1-(np.arange(M)+.5)/M)*FH;s=((np.arange(M)+.5)/M-.5)*FW;Z=np.clip(z,.0004,.261);o=np.zeros((M,M,3));h=B.FACE
    for r in range(M):
        w=float(I(Z[r],*h.width));x=np.linspace(0,w*.9999,500);y=h.Y(x,np.full(500,Z[r]));a=np.maximum.accumulate(np.arctan2(x,-y))*FA;X=np.interp(np.abs(s),a,x);o[r]=np.stack([np.sign(s)*X,np.interp(X,x,y),np.full(M,Z[r])],1)
    return o
def sample(im,q):
    x,y=np.clip(q[...,0],0,W_-1.01),np.clip(q[...,1],0,H_-1.01);i,j=x.astype(int),y.astype(int);u,v=(x-i)[...,None],(y-j)[...,None];return (im[j,i]*(1-u)+im[j,i+1]*u)*(1-v)+(im[j+1,i]*(1-u)+im[j+1,i+1]*u)*v
def bake(im,pale=False):
    """drawing -> head. Beyond the far cheek the drawing shows nothing: there the near side is mirrored"""
    c=sources();P=points();n=B.FACE.normal(P[...,0].ravel(),P[...,2].ravel()).reshape(P.shape);f=-(n@B.VIEW);ok=(c['face']&~c['hair']).astype(float);full=fill(im,shrink(ok>.5,3));q=B.pic(P);a=sample(full,q);b=sample(full,B.pic(P*[-1,1,1]));w=np.clip((f-.07)/.10,0,1)*np.where(P[...,0]<0,1,1);w=np.where(P[...,0]>-.03,1,w)[...,None];w=w*w*(3-2*w);o=a*w+b*(1-w)
    # towards the edge of the picture and under the chin it becomes the plain skin colour
    a=np.abs(np.degrees(((np.arange(N)+.5)/N-.5)*FW/FA));z=FZ0+(1-(np.arange(N)+.5)/N)*FH;e=np.maximum(np.clip((a-50)/12,0,1)[None,:],np.clip((.003-z)/.005,0,1)[:,None])[...,None];lo=blur(np.clip(o,0,255),46);k=np.clip((a-26)/28,0,1)[None,:,None];k=k*k*(3-2*k);z_=np.clip((z-.13)/.03,0,1)[:,None,None] if pale else 0;o=o+(np.array(SKIN)-lo)*k*z_;return o*(1-e)+np.array(SKIN)*e,full
def main(kinds=('calm','lost')):
    for k in kinds:
        im=calm() if k=='calm' else lost();Image.fromarray(np.clip(im,0,255).astype(np.uint8)).save(B.HERE+'/_paint_%s.png'%k);o,_=bake(im,k=='lost');o=Image.fromarray(np.clip(o,0,255).astype(np.uint8));o.save(B.HERE+'/barnaby_face_%s.png'%k);print(k,o.size)
if __name__=='__main__': main(sys.argv[1:] or ('calm','lost'))
