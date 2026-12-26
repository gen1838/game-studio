"""Barnaby's head: measures, the camera of the drawings, and the way from a place in the picture to the place on his head. Metres, chin at z=0, front -Y."""
import os,numpy as np,headform as HF,btrace as T
HERE=os.path.dirname(os.path.abspath(__file__))
I=np.interp;nrm=HF.__dict__.get('nrm') or (lambda v:np.asarray(v,float)/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9))
CAM=(876.,1890.,np.radians(18.4),np.radians(-2.4),np.radians(-4.1),5018.)      # measured by fit.py from pairs of eyes, brows, nostrils, ears: middle, turn, roll, pitch, picture units per metre
u0,v0,a_,r_,p_,s_=CAM;ca,sa=np.cos(a_),np.sin(a_)
# head -> picture: rows of an orthographic camera
_h=np.array([ca,sa,0]);_d=np.array([-sa,ca,0]);_z=np.array([0,0,np.cos(p_)])-_d*np.sin(p_)
ROWU=s_*(_h*np.cos(r_)+_z*np.sin(r_));ROWV=-s_*(_z*np.cos(r_)-_h*np.sin(r_));VIEW=np.cross(ROWU,ROWV);VIEW/=np.linalg.norm(VIEW);VIEW=VIEW if VIEW[1]>0 else -VIEW     # into the picture
def pic(X): X=np.asarray(X,float);return np.stack([u0+X@ROWU,v0+X@ROWV],-1)
def ray(q): q=np.asarray(q,float)-[u0,v0];return q@np.linalg.pinv(np.stack([ROWU,ROWV])).T      # a point of the line of sight
_a=np.array([p for p,_ in T.SAME],float);_b=np.array([q for _,q in T.SAME],float);_A=np.zeros((2*len(_a),4));_A[::2]=np.c_[_a[:,0],-_a[:,1],np.ones(len(_a)),0*_a[:,0]];_A[1::2]=np.c_[_a[:,1],_a[:,0],0*_a[:,0],np.ones(len(_a))];_s=np.linalg.lstsq(_A,_b.ravel(),rcond=None)[0]
def big(q): q=np.asarray(q,float)[...,:2];return np.stack([_s[0]*q[...,0]-_s[1]*q[...,1]+_s[2],_s[1]*q[...,0]+_s[0]*q[...,1]+_s[3]],-1)      # large picture -> calm picture
MISS=np.abs(big(_a)-_b)
# ------------------------------------------------ head form: Tam's grid with his measures
B=dict(HF.TAM);ZT=[-.10,-.03,0,.012,.0245,.0325,.0397,.0440,.0480,.058,.0665,.082,.095,.107,.1192,.131,.142,.178,.246,.30];ZB=[-.10,-.03,0,.014,.034,.048,.060,.070,.080,.095,.106,.124,.136,.150,.167,.182,.198,.238,.294,.35]
zm=lambda z:I(z,ZT,ZB);xm=lambda x:I(x,[0,.0255,.067,.081],[0,.0262,.0685,.0932])
B['cols']=list(xm(np.array(B['cols'])))
for k in('yc','front','back','ex','nose','nosew'): B[k]=(list(zm(np.array(B[k][0]))),list(B[k][1]))
B['width']=([0,.0006,.003,.006,.011,.018,.027,.038,.050,.064,.080,.100,.125,.150,.175,.20,.225,.25,.270,.285,.294],[.0225,.0265,.0325,.0372,.0445,.060,.0690,.0765,.0825,.0875,.0915,.0950,.0975,.0985,.0990,.0990,.0975,.092,.078,.056,.032])
B['back']=(B['back'][0],[v*1.20 for v in B['back'][1]]);B['ex']=([0,.012,.030,.07,.12,.3],[3.2,3.0,2.8,2.55,2.3,2.2])
B['front']=(B['front'][0],[v*k for v,k in zip(B['front'][1],np.linspace(.965,1.,len(B['front'][1])))])
B['nose']=([.082,.088,.093,.098,.104,.110,.116,.124,.134,.146,.158,.172],[.001,.0075,.0150,.0205,.0245,.0258,.0245,.0195,.0145,.0095,.0040,0]);B['nosew']=([.082,.093,.102,.112,.124,.140,.17],[.021,.0225,.0230,.0215,.0170,.0145,.0140]);B['nosep']=1.05
B['bumps']=[(.044,.150,.026,.024,-.0035),(.029,.150,.012,.022,-.0050),(.042,.192,.030,.012,.0030),(.055,.112,.018,.016,.0022),(0,.068,.022,.010,.0040),(0,.052,.020,.007,.0030),(0,.010,.030,.012,.0030),(0,.034,.022,.007,-.0015)]
x=xm(np.array(HF.TAM['up'][0]));B['up']=(list(x),[.166,.1605,.1500,.1585,.1645,.1672,.1665,.1620,.1500,.156,.160]);B['low']=(list(x),[.139,.141,.1475,.1420,.1395,.1385,.1392,.1425,.1488,.144,.141])
B['corner']=(.0262,.0685);B['eye']=(list(xm(np.array(HF.TAM['eye'][0]))),HF.TAM['eye'][1]);B['brow']=(list(xm(np.array(HF.TAM['brow'][0]))),[.184,.186,.194,.1965,.193,.187,.182])
B['zlow']=list(zm(np.array(B['zlow'])));B['zhigh']=[.215,.236,.2575,.271,.284];B['top']=.296
B['lashx']=list(xm(np.array(B['lashx'])));B['lashw']=[v*.80 for v in B['lashw']]
B['jawz']=(list(xm(np.array(HF.TAM['jawz'][0]))),[0,0,.0002,.0008,.0022,.0065,.0140,.0225,.0310,.0385,.0480,.0590,.0680]);B['smile']=.004
B['neck']=[(-.115,.070),(-.080,.088),(-.035,.089),(.002,.079)]
B['earc']=(.0975,.014,.122);B['earw']=.021;B['earh']=.0365;B['eara']=.62
_c=HF.Head.build
class Form(HF.Head):
    def build(s):       # the fixed heights of Tam's jaw and eye rows, moved to his
        import inspect,re
        src=inspect.getsource(HF.Head.build).replace('.0905','.1330').replace('x/.024','x/.036').replace('x/.034','x/.052');src='\n'.join(l[4:] for l in src.split('\n'));d=dict(HF.__dict__);exec(src,d);return d['build'](s)
# the far outline of the face, traced in the calm picture (outside of the line), and the chin
EDGE=np.array([(338,930),(333,1010),(333,1090),(340,1170),(348,1270),(356,1370),(372,1470),(392,1560),(415,1640),(447,1715),(490,1785),(540,1845),(600,1895),(665,1920),(740,1928)])
_f=os.path.join(HERE,'width.npy')
if os.path.exists(_f): B['width']=tuple(map(list,np.load(_f)))
B['back']=(B['back'][0],[v*float(I(z,[.10,.20,.27],[1.,.95,.84])) for z,v in zip(*B['back'])])
_w=np.array(B['width']);B['width']=(list(_w[0]),list(_w[1]*I(_w[0],[.235,.27],[1,.86])))      # the crown stays well under the hair
FACE=Form(**B)
def outline(F):
    """how far the head's far outline lies beside the traced one, picture units, for every height"""
    z=np.linspace(.0008,.262,260);x=np.linspace(0,1,120)[None]*I(z,*F.width)[:,None];Z=np.repeat(z[:,None],120,1);y=F.sec(Z,np.linspace(0,1,120)[None]+0*Z);q=pic(np.stack([-x,y,Z],-1));q=np.concatenate([q,pic(np.stack([-x,F.sec(Z,np.linspace(0,1,120)[None]+0*Z,True),Z],-1))],1);q2=pic(np.stack([x[:,:60],y[:,:60],Z[:,:60]],-1));A=np.concatenate([q,q2],1).reshape(-1,2);v=np.arange(925,1900,8.);o=[]
    for t in v: k=np.abs(A[:,1]-t)<6;o.append(A[k,0].min() if k.any() else np.nan)
    return v,np.array(o)-np.interp(v,EDGE[:,1],EDGE[:,0]),(v0-v)/s_/np.cos(p_)
def fitwidth(n=14):
    global FACE
    w=np.array(B['width'],float);w=np.stack([zz:=np.r_[w[0,:9],np.linspace(.055,.262,20),w[0,-3:]],np.interp(zz,*w)])
    for i in range(n):
        B['width']=tuple(map(list,w));F=Form(**B);v,d,z=outline(F);ok=~np.isnan(d);o=np.argsort(z[ok]);c=np.interp(w[0],z[ok][o]-.0,d[ok][o]);c=np.convolve(np.pad(c,1,'edge'),[.25,.5,.25],'valid');w[1]+=.55*c/s_*(w[0]<.255)*(w[0]>.0065)
        w[1]=np.maximum(w[1],.018)
    np.save(_f,w);FACE=F;return d
def inhead(P,grow=.0):
    """inside the head without its neck, grown by some millimetres; below the jaw the cheek goes straight on, for tufts that hang free"""
    x,y,z=P[...,0],P[...,1],np.maximum(P[...,2],.036);w=I(z,*FACE.width)+grow;u=np.abs(x)/w;f=FACE.sec(z,u)-grow;b=FACE.sec(z,u,True)+grow;return (u<1)&(y>f)&(y<b)&(P[...,2]<.30)
# ------------------------------------------------ the body of the hair without its loose ends: height, half width, front, back
BODY=np.array([(.060,.070,.02,.088),(.090,.090,.05,.112),(.120,.104,.08,.128),(.150,.112,.097,.137),(.180,.1165,.108,.142),(.210,.1175,.115,.143),(.235,.1155,.118,.140),(.258,.109,.116,.132),(.278,.098,.107,.119),(.295,.081,.091,.100),(.307,.061,.069,.076),(.315,.038,.044,.047),(.3185,.015,.018,.019)]);CY=.006;EX=2.15
def section(z): z=np.clip(z,BODY[0,0],BODY[-1,0]);return [I(z,BODY[:,0],BODY[:,k]) for k in(1,2,3)]
def inhair(P,grow=0.):
    x,y,z=P[...,0],P[...,1]-CY,P[...,2];w,f,b=section(z);return ((np.abs(x)/(w+grow))**EX+(np.abs(y)/(np.where(y<0,f,b)+grow))**EX<1)&(z<BODY[-1,0]+grow)
def hairat(th,z,o=0.):
    """place on the hair's body: th round from the front to his left (radians), height, distance above it; and the direction outward"""
    th,z=np.broadcast_arrays(np.asarray(th,float),np.asarray(z,float));w,f,b=section(z);s,c=np.sin(th),np.cos(th);r=1/((np.abs(s)/w)**EX+(np.abs(c)/np.where(c>0,f,b))**EX)**(1/EX);P=np.stack([s*r,CY-c*r,z],-1);n=outward(P);return P+n*np.asarray(o)[...,None] if np.ndim(o) else P+n*o,n
def outward(P): q=(P-[0,CY,.170])/np.array([.117,.128,.150])**2;return nrm(q)
def hit(q,test,far=.30,n=500):
    """from picture places (calm picture's units) to the first place on a form along the line of sight. Beside the form: the place where the line passes it closest"""
    O=ray(q);t=np.linspace(-far,far,n);P=O[:,None]+VIEW*t[None,:,None];m=test(P);ok=m.any(1);k=m.argmax(1);lo=t[np.maximum(k-1,0)];hi=t[k]
    for _ in range(18): c=(lo+hi)/2;i=test(O+VIEW*c[:,None]);hi=np.where(i,c,hi);lo=np.where(i,lo,c)
    if not ok.all():
        b=np.nonzero(~ok)[0];g0,g1=np.zeros(len(b)),np.full(len(b),.12);d=np.zeros(len(b))
        for _ in range(16):
            g=(g0+g1)/2;m=np.stack([test(O[j][None]+VIEW*t[:,None],grow=gg) for j,gg in zip(b,g)]);a=m.any(1);d=np.where(a,(m*t).sum(1)/np.maximum(m.sum(1),1),d);g1=np.where(a,g,g1);g0=np.where(a,g0,g)
        hi[b]=d
    return O+VIEW*hi[:,None],ok
if __name__=='__main__':
    d=fitwidth();print('far outline beside the traced one, mm: largest %.1f, mean %.1f'%(np.nanmax(abs(d))/s_*1e3,np.nanmean(abs(d))/s_*1e3));print(np.round(d[::8]/s_*1e3,1));print(np.round(np.array(B['width'])*1e3,1))
    print('both pictures agree to',MISS.max(),MISS.mean());V,F=FACE.build();q=pic(V);front=V[:,2]>-.002
    out=np.array([(345,920),(340,1020),(342,1090),(350,1180),(358,1290),(370,1400),(390,1500),(412,1590),(440,1670),(475,1745),(520,1815),(570,1865),(625,1900),(690,1915),(750,1918),(830,1916),(900,1900),(960,1870),(1010,1840)])
    n=FACE.nring;R=q[:-1].reshape(-1,n,2)[4:]
    from PIL import Image,ImageDraw
    im=Image.open('../_bh1.png').convert('RGB');d=ImageDraw.Draw(im)
    for r in R: d.line([tuple(p) for p in r[:FACE.nc]]+[],fill=(0,0,255));d.line([tuple(p) for p in np.vstack([r[:1],r[::-1][:FACE.nc-1]])],fill=(0,0,255))
    for c in list(range(FACE.nc))+list(range(n-FACE.nc+1,n)): d.line([tuple(p) for p in R[:,c]],fill=(0,120,255))
    th=np.linspace(0,2*np.pi,90)
    for z in BODY[2:,0]: d.line([tuple(p) for p in pic(hairat(th,np.full(90,z))[0])],fill=(255,0,0))
    im.save('fit.png')
