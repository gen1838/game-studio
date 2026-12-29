"""Vesna's face pictures, 1024 px. Projected: the caught face, whole, from vesna-caught-gemini.jpg.
Traced from vesna-gemini.png (its face is only 110 pixels wide): brows, lashes, eyes, nose, mouth, creases of the calm face, on the skin tones of that picture."""
import os,sys,numpy as np,vform as B
from PIL import Image,ImageDraw,ImageFilter
N=1024;I=np.interp;FW,FA,FZ0,FH=.262,.115,-.012,.274
K=2;W_,H_=1150*K,1300*K;SKIN=(219,168,124)
def faceuv(p): return (.5+np.arctan2(p[0],-p[1])*FA/FW,(p[2]-FZ0)/FH)
def spline(p,n=14):
    p=np.asarray(p,float);q=np.vstack([2*p[0]-p[1],p,2*p[-1]-p[-2]]);o=[]
    for i in range(1,len(q)-2): t=np.linspace(0,1,n,endpoint=False)[:,None];a,b,c,d=q[i-1:i+3];o.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t**2+(3*b-a-3*c+d)*t**3))
    return np.vstack(o+[p[-1:]])
L=lambda p:np.asarray(p,float)*[940/1500,1050/1675]+[320,880]      # places read off the enlarged piece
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
# the part of the large picture that is taken: the features with the skin round them, without the hair's shadows, the light rim at the far cheek and the jaw's shade
TAKE=[(161,646),(159,690),(161,722),(182,762),(194,800),(206,860),(228,920),(262,980),(306,1030),(352,1075),(396,1112),(430,1108),(500,1066),(556,1020),(596,975),(622,925),(648,850),(662,780),(664,700),(652,640),(620,606),(560,604),(400,600),(250,604),(180,618)]
NOSE=[(356,814),(352,828),(348,843),(342,858),(337,874),(335,886),(337,897),(344,909),(352,920),(364,935)]      # the drawn line of the nose: not in the picture but a fine ribbon before the nose (vhead.nose), so that it is a line from every side
def caught():
    im=np.asarray(Image.open('caught_head.png').convert('RGB').resize((W_,H_),Image.LANCZOS),float);t=poly(0,L(TAKE))>.5;far=~grow(t,30*K);blush=np.ones((H_,W_,3))*np.array(SKIN,float);im=np.where(far[...,None],blush,im);o=fill(im,(t&~grow(im.sum(2)<400,5*K))|far);o=np.where(t[...,None],im,o);m=poly(0,ribbon(np.array(NOSE,float)*K,np.full(4,15.*K)))>.5;return np.where(m[...,None],fill(o,~m),o)
def calm():
    im=np.ones((H_,W_,3))*np.array(SKIN,float);R=lambda c,rx,ry,rot=0.:ell(np.array(c)*K,rx*K,ry*K,rot)
    # soft tones: cheeks, eye sockets, side of the nose
    im=lay(im,poly(0,R((255,825),62,38),22*K)*.45,(208,142,108));im=lay(im,poly(0,R((560,850),95,42),26*K)*.45,(208,142,108))
    im=lay(im,P([(212,700),(240,694),(285,700),(318,697),(337,722),(350,752),(330,742),(312,728),(280,708),(245,703)],3)*.8,(198,138,100));im=lay(im,P([(430,703),(470,690),(515,680),(560,680),(500,692),(470,712),(452,728),(438,722)],4)*.75,(198,138,100))
    im=lay(im,P([(350,880),(356,900),(372,915),(395,918),(405,908),(400,925),(372,934),(352,918),(338,896)],2.5)*.35,(196,132,98))
    pen=Pen();pen.st([(213,701),(240,698),(270,703),(293,714),(309,728)],[1,2.6,3.4,3,1],.9).st([(462,721),(483,699),(508,688),(540,683),(570,686)],[1,3.2,3.4,2.6,1],.9).st([(318,697),(335,721),(348,750)],[3,2.4,.8],.8);im=pen.on(im,(124,72,48))
    def eye(im,white,lash,ic,ir,pc,pr,h,hr,low,flick):
        w=P(S(white),.5);e=np.ones((H_,W_,3))*np.array([246,243,240.]);top=max(p[1] for p in white)*0+min(p[1] for p in white);gx,gy=np.meshgrid(np.arange(W_)/K,np.arange(H_)/K)
        e=lay(e,np.clip((top+22-gy)/8,0,1),(208,200,200));u,v=(gx-ic[0])/ir[0],(gy-ic[1])/ir[1];rr=np.hypot(u,v);e=lay(e,np.clip((1-rr)*ir[0]/1.0,0,1),(24,20,22));t=np.clip((v+.55)/1.35,0,1);col=np.array([44,40,43.])*(1-t[...,None])+np.array([122,108,106.])*t[...,None];m=np.clip((.86-rr)*ir[0]/1.6,0,1)[...,None];e=e*(1-m)+col*m
        e=lay(e,poly(0,R(pc,*pr),1*K),(18,15,17));e=lay(e,poly(0,R((ic[0]+2,ic[1]+ir[1]*.58),ir[0]*.42,ir[1]*.14),2.5*K)*.55,(168,150,146));e=lay(e,poly(0,R(h,hr,hr),.6),(255,255,255));im=im*(1-w[...,None])+e*w[...,None]
        for q in lash: im=lay(im,P(np.vstack([S(z) if len(z)>2 else np.array(z,float) for z in q]),.4),(24,18,19))
        pn=Pen()
        for q,wd in low: pn.st(q,wd,.85)
        im=pn.on(im,(70,42,34));pn=Pen()
        for q,wd in flick: pn.st(q,wd)
        return pn.on(im,(24,18,19))
    im=eye(im,[(205,740),(222,729),(255,725),(285,731),(304,746),(315,762),(317,770),(307,779),(294,786),(265,790),(236,787),(219,776),(209,760),(205,740)],
        [([(163,723),(182,721),(203,714),(228,711),(256,712),(281,718),(299,730),(311,746),(320,767)],[(320,767),(306,753),(293,742),(274,733),(250,729),(226,732),(209,739),(205,750),(212,766)],[(212,766),(199,754),(188,741),(175,730),(163,723)])],(274,757),(34,35),(277,751),(13,14.5),(257,746),8,[([(222,780),(243,789),(268,792),(292,787)],[1,2.4,2.6,1])],[([(212,718),(204,712),(199,706)],[4,2.4,.6]),([(196,735),(186,724),(181,716)],[4,2,.6])])
    im=eye(im,[(476,756),(487,739),(508,723),(545,713),(588,713),(610,720),(613,736),(603,757),(586,775),(552,781),(502,781),(486,778),(479,766),(476,756)],
        [([(465,758),(477,738),(493,722),(515,710),(541,703),(571,700),(600,702),(620,706),(652,710)],[(652,710),(638,722),(628,731),(618,746),(606,764)],[(606,764),(611,748),(613,734),(607,725),(588,717),(560,715),(532,717),(507,726),(486,740),(465,758)])],(556,743),(39.5,40),(558,735),(16,18),(534,736),9.5,[([(500,783),(540,784),(575,781),(597,771)],[1,2.4,2.6,1.4])],[([(612,707),(624,702),(633,696)],[5,3,.6]),([(598,773),(608,770),(616,772)],[2,1.6,.5]),([(475,745),(468,748),(462,747)],[3,1.8,.5])])
    for u,l in(([(157,657),(178,648),(205,644),(236,646),(266,654),(290,666),(306,680),(318,695)],[(318,695),(300,692),(272,681),(240,669),(210,660),(180,657),(157,657)]),([(426,691),(425,680),(436,667),(458,656),(492,643),(530,633),(562,629),(592,629),(621,634),(646,643)],[(646,643),(612,642),(582,643),(550,650),(510,665),(470,678),(438,690),(426,691)])):
        im=lay(im,P(np.vstack([S(u),S(l)]),.5),(33,29,30))
    im=lay(im,poly(0,R((393,915),6,3.4,.2),1.2*K)*.85,(120,62,46))
    im=lay(im,P(np.vstack([S([(343,999),(360,986),(377,980),(392,984),(411,979),(437,987),(471,1001)]),S([(471,1001),(440,1000),(400,999),(343,999)])]),1)*.85,(198,118,96));im=lay(im,P(np.vstack([S([(350,1000),(400,1000),(465,1001)]),S([(465,1001),(435,1014),(402,1020),(374,1014),(350,1000)])]),1.2)*.85,(211,134,108));im=lay(im,poly(0,R((402,1010),20,3),2*K)*.4,(232,170,144))
    im=lay(im,poly(0,R((399,1039),26,5.5),1.6*K)*.75,(150,92,68));pn=Pen();pn.st([(341,1000),(368,999),(392,1001),(412,998),(440,999),(473,1002)],[2,4,4.4,4,3.6,1.6]);return pn.on(im,(92,44,38))
def points():
    M=N;z=FZ0+(1-(np.arange(M)+.5)/M)*FH;s=((np.arange(M)+.5)/M-.5)*FW;Z=np.clip(z,.0004,.255);o=np.zeros((M,M,3));h=B.FACE
    for r in range(M):
        w=float(I(Z[r],*h.width));x=np.linspace(0,w*.9999,500);y=h.Y(x,np.full(500,Z[r]));a=np.maximum.accumulate(np.arctan2(x,-y))*FA;X=np.interp(np.abs(s),a,x);o[r]=np.stack([np.sign(s)*X,np.interp(X,x,y),np.full(M,Z[r])],1)
    return o
def bake(im):
    """drawing -> head. Beyond the far cheek the drawing shows nothing: there the near side is mirrored"""
    Q=points();n=B.FACE.normal(Q[...,0].ravel(),Q[...,2].ravel()).reshape(Q.shape);f=-(n@B.VIEW);a=sample(im,B.pic(Q)*K);b=sample(im,B.pic(Q*[-1,1,1])*K);w=np.clip((f-.05)/.09,0,1);w=np.where(Q[...,0]>-.03,1,w)[...,None];w=w*w*(3-2*w);o=a*w+b*(1-w)
    a=np.abs(np.degrees(((np.arange(N)+.5)/N-.5)*FW/FA));z=FZ0+(1-(np.arange(N)+.5)/N)*FH;e=np.maximum(np.clip((a-56)/7,0,1)[None,:],np.maximum(np.clip((.003-z)/.005,0,1),np.clip((z-.20)/.02,0,1))[:,None])[...,None];return o*(1-e)+np.array(SKIN)*e
def main():
    for k,f in(('calm',calm),('caught',caught)): im=np.clip(f(),0,255);Image.fromarray(im.astype(np.uint8)).save('_paint_%s.png'%k);Image.fromarray(np.clip(bake(im),0,255).astype(np.uint8)).save(B.HERE+'/vesna_face_%s.png'%k)
if __name__=='__main__': main()
