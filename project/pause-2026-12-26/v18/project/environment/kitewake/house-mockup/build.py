# Harbour keeper's house. usage: python build.py A|B|C   -> house-<look>.blend
import sys,os,time; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy, numpy as np, math
from kit import *
import mats
LK=sys.argv[1]; HERE=os.path.dirname(os.path.abspath(__file__)); t0=time.time()
def pick(a,b,c): return {'A':a,'B':b,'C':c}[LK]
bpy.ops.wm.read_factory_settings(use_empty=True)
B=Bag()
# ---------- measures
X0,X1=-3.1,3.42; HD=pick(2.35,2.35,2.35); WT=pick(4.80,4.85,4.80); SL=pick(1.46,1.32,1.26); TH=pick(.47,.36,.31)   # wall ends, half depth, wall top, roof slope, thatch thickness
OH=pick(.50,.42,.36); GOH=pick(.45,.38,.30); FL=2.35
FAT=pick(1.42,1.0,1.0); KB=pick(3,1,2); CUT=pick(3,9,6); CD=pick(.10,.24,.16); BEV=pick(.075,.018,.028); SNZ=pick(.012,.012,.012)
batH=pick(.24,.13,.12)
def batter(z): return batH*np.clip(1-np.asarray(z)/3.4,0,1.3)**1.7
TV=TH*math.sqrt(1+SL*SL)*.86
RX=pick((-3.12,-2.0,-1.05,-.12,.85,1.70,2.80),(-3.15,-2.4,-1.65,-.9,-.12,.62,1.55,2.35,3.2),(-3.15,-2.4,-1.65,-.9,-.12,.62,1.55,2.35,3.25))
WR=pick((-3.12,-.12,1.70),(-3.15,-.12,1.55),(-3.15,-.12,1.55))
RT=pick((.62,1.55),(.55,1.25,1.95),(.5,1.1,1.7,2.25)); RR=pick(.05,.03,.024)
YE=HD+OH; XA,XB=X0-GOH,X1+GOH
H0=WT+SL*HD
def under(x,y,raw=False):
    x=np.asarray(x,float);y=np.asarray(y,float)
    sag=pick(.34,.26,.20)*(1-np.clip(((x-.2)/3.3)**2,0,1.3))-pick(.10,.05,.03)*np.sin(x*1.9+.6)
    a=np.sqrt(y*y+pick(.12,.05,.03)); t=np.clip(a/YE,0,1.1)
    z=H0-sag-SL*a+pick(.26,.10,.05)*np.sin(np.clip(t,0,1)*np.pi)+pick(.42,.22,.12)*sst(t,.72,1.08)**1.3*1.0
    hip=H0-1.55-.15+(X1-x)*pick(1.25,1.1,1.0)+pick(.1,.06,.04)*np.cos(y*2)
    k=pick(.35,.22,.16); h=np.clip(.5+.5*(hip-z)/k,0,1); z=hip*(1-h)+z*h-k*h*(1-h)
    fr=(y<0)*sst(-y,.9,HD*1.02)
    for (cx,w,am) in EYE: z=z+fr*am*np.exp(-np.abs((x-cx)/w)**pick(2.4,2.6,2.8))
    return z
EYE=((2.80,.74,pick(.66,.52,.40)),(-1.72,.70,pick(.42,.30,.20)),(.36,.62,pick(.36,.24,.16)))
def roofT(x,y):
    z=under(x,y)+TV; a=np.abs(y)
    dn=0
    for xx in RX: dn=dn+np.exp(-((x-xx-.05*np.sin(a*3+xx))/pick(.13,.07,.05))**2)*sst(a,.25,.6)
    for yy in RT: dn=dn+.8*np.exp(-((a-yy)/pick(.10,.05,.04))**2)*(x<2.75)
    return z-pick(.13,.055,.035)*np.minimum(dn,1.2)+pick(.05,.045,.05)*vn(P3(x*1.1,y*1.1),5)
def roofN(x,y):
    e=.03; gx=(roofT(x+e,y)-roofT(x-e,y))/(2*e); gy=(roofT(x,y+e)-roofT(x,y-e))/(2*e); return norm(np.stack([-gx,-gy,np.ones_like(gx)],-1)),gx,gy
# ---------- walls
stw=pick((.62,.40,.13,.05,.5),(.46,.29,.045,.035,.9),(.36,.20,.034,.02,.55))
def cover_main(p,S,Z,near):
    n=fbm(p*pick(.75,.9,.9),3,41); n2=fbm(p*3.1,2,44)
    cx=np.minimum(np.minimum(np.abs(p[...,0]-X0),np.abs(p[...,0]-X1))+np.abs(np.abs(p[...,1])-HD),2)
    m=n*1.0+n2*.28+pick(.52,.42,.50)-.75*np.exp(-Z/pick(.45,.5,.45))-.45*np.exp(-cx/.35)-.30*np.exp(-np.clip(near,0,9)/.16)
    return sst(m,pick(.0,-.02,-.12),pick(.16,.20,.30))
DOOR=dict(x=-1.72,y=-HD,w=pick(1.12,1.02,1.0),z0=.12,z1=pick(2.18,2.15,2.12),arch=pick(.36,.30,.24),depth=.34)
UDOOR=dict(x=2.80,y=-HD,w=pick(.96,.88,.86),z0=FL+.02,z1=FL+pick(1.86,1.84,1.84),arch=pick(.24,.2,.14),depth=.32)
W1=dict(x=-1.72,y=-HD,w=pick(.80,.72,.72),z0=3.02,z1=4.02,arch=.06,depth=.3); W2=dict(x=.36,y=-HD,w=pick(.76,.70,.70),z0=3.02,z1=4.0,arch=.06,depth=.3)
G1=dict(x=X1,y=1.28,w=.72,z0=2.95,z1=3.95,arch=.06,depth=.3); G2=dict(x=X1,y=1.1,w=.62,z0=1.0,z1=1.72,arch=.05,depth=.3); G3=dict(x=X1,y=0.05,w=pick(.92,.84,.84),z0=4.85,z1=5.98,arch=.12,depth=.3)
bd=[(X0,-HD),(X1,-HD),(X1,HD),(X0,HD)]
def top(x,y): return np.where(np.abs(y)>HD-.02,WT+.25,under(np.clip(x,X0,X1-.02),y)+.12)
wall(B,'wall',bd,pick(.30,.16,.14),True,top,-.25,pick(.045,.035,.03),[DOOR,UDOOR,W1,W2,G1,G2,G3],stw,cover_main,pick(.085,.075,.055),pick(.95,.9,.74),batter,pick(5,8,13),plh=pick(.62,.7,.8),rough=pick(.004,.006,.006))
Rf=np.eye(3); Rg=np.array([[0,-1,0],[1,0,0],[0,0,1.]])
def wp(o,u,out,z):
    if o.get('side')=='g' or abs(o['x']-X1)<.01 and 'side' not in o: return np.array([X1+out+batter(z),o['y']+u,z]),Rg
    return np.array([o['x']+u,-HD-out-batter(z),z]),Rf
def stone(size,loc,R=np.eye(3),jit=.03,mat='stone',m=(1,1,1),cov=0.,grp='house',**k):
    rbox(B,mat,size,loc,R@rrand(jit),k.pop('bev',BEV*min(1,min(size)/.2+.2)),KB,m,k.pop('cuts',CUT),k.pop('cd',CD),k.pop('nz',SNZ),k.pop('nf',4),cov=cov,grp=grp,**k)
def quoins(cx,cy,z0,z1,su,sv,skip=.18):
    z=z0;i=0
    while z<z1:
        h=U(.26,.44)*pick(1.15,1,.85); l=pick(.62,.52,.48)*U(.8,1.15); s=pick(.36,.30,.27)*U(.85,1.1)
        a,b=(l,s) if i%2 else (s,l); o=pick(.05,.035,.022)+batter(z+h/2)
        if cx>0 and cy<0 and FL-.4<z<FL+2.1: a=min(a,.17)
        if U(0,1)>skip+ (.35 if z>2.2 else 0): stone((a,b,h*.95),(cx+su*(o-a/2+pick(.03,.02,.01)),cy+sv*(o-b/2+pick(.03,.02,.01)),z+h/2),jit=.02,cov=U(0,.5))
        z+=h;i+=1
quoins(X1,-HD,-.1,4.4,1,-1,.05); quoins(X0,-HD,-.1,4.3,-1,-1); quoins(X1,HD,-.1,4.4,1,1)
def dress(o,kind):
    w=o['w'];ar=o.get('arch',0); z=o['z0']; zs=o['z1']-ar
    for sg in (-1,1):
        z=o['z0'];i=int(U(0,2))
        while z<zs-.05:
            h=min(U(.24,.40)*pick(1.1,1,.85),zs-z+.04); l=(pick(.36,.30,.27) if i%2 else pick(.22,.19,.16))*U(.9,1.15)
            p,R=wp(o,sg*(w/2+l/2-pick(.03,.02,.015)),pick(.055,.04,.028)-.13,z+h/2); stone((l,.30,h*.95),p,R,.02,cov=U(.0,.55)); z+=h;i+=1
    if kind=='arch':
        n=pick(7,9,11); Rr=(w*w/4+ar*ar)/(2*ar); th=math.asin(min(1,w/2/Rr)); hh=pick(.32,.27,.24)
        for i in range(n):
            a=-th*1.05+(i+.5)*2*th*1.05/n; r=Rr+hh/2-.02; key=(i==n//2)
            p,R=wp(o,r*math.sin(a),pick(.085,.085,.06)-.13+(.02 if key else 0),o['z1']-Rr+r*math.cos(a)); ww=2*th*1.05*r/n*.95
            stone((ww,.30,hh*(1.18 if key else U(.92,1.08))),p,R@roty(a),.015,cov=U(0,.3))
    else:
        p,R=wp(o,0,-.10+pick(.05,.03,.02),o['z1']+pick(.11,.09,.08)); L=w+pick(.52,.42,.40)
        rbox(B,'wood',(L,.26,pick(.24,.18,.16)),p,R@rrand(.02),pick(.05,.02,.02),KB,(8,1,1),0,0,.012,3)
    if kind!='arch' or 0:
        p,R=wp(o,0,pick(.10,.07,.05)-.17,o['z0']-.05); stone((w+pick(.34,.26,.22),.38,pick(.15,.11,.10)),p,R,.012,cov=.3)
def planks(o,cx,w,z0,z1,out,n,mat,R,ang=0,hinge=None,arch=0,th=.05,batt=2,iron=True,brace=False):
    """plank panel centred at u=cx; ang swings around hinge side (-1 left,+1 right)"""
    pw=w/n
    base,_=wp(o,0,0,0); base=base*np.array([1,1,0]); 
    def tr(u,ou,z):
        if hinge: hu=cx+hinge*w/2; du=u-hu; u2=hu+du*math.cos(ang); ou2=out+abs(du)*math.sin(ang)+ou*math.cos(ang)
        else: u2=u;ou2=out+ou
        return wp(o,u2,ou2,z)[0]
    Ra=R@rotz((ang*hinge) if hinge else 0)
    tone=U(0,1)
    for i in range(n):
        u=cx-w/2+pw*(i+.5); zt=z1-arch*((u-cx)/(w/2))**2; L=zt-z0+U(-.012,.012); q=pw*pick(.93,.94,.95)
        rbox(B,mat,(L,q,th),tr(u,0,z0+L/2),Ra@np.array([[0,1,0],[0,0,1],[1,0,0.]])@rotz(U(-.006,.006)*pick(2,1.4,1)),pick(.022,.007,.006),pick(3,1,1),(max(2,int(L/.15)),1,1),0,0,.004,6,rnd=(tone+U(-.12,.12))%1)
    for zz in ([z0+(z1-z0)*.16,z0+(z1-z0)*.80-arch*.4] if batt==2 else [z0+.25,(z0+z1)/2,z1-arch-.12]):
        rbox(B,mat,(w*.94,pick(.13,.10,.09),pick(.05,.035,.03)),tr(cx,th/2+.012,zz),Ra@rotx(math.pi/2),pick(.02,.006,.006),pick(3,1,1),(4,1,1),0,0,.003,6,rnd=(tone+.2)%1)
        if iron and hinge:
            rbox(B,'iron',(w*.62,pick(.055,.04,.035),.014),tr(cx+hinge*w*.2,th/2+pick(.045,.036,.032),zz),Ra@rotx(math.pi/2),.006,1,(3,1,1),0,0,.002,6)
            for q in (.42,.15,-.05): rbox(B,'iron',(.028,.028,.02),tr(cx+hinge*w*q,th/2+.05,zz),Ra,.012,2)
    if brace:
        a=math.atan2((z1-z0)*.62,w*.8); c=tr(cx,th/2+.012,z0+(z1-z0)*.48); rbox(B,mat,(math.hypot((z1-z0)*.58,w*.8),pick(.12,.09,.08),pick(.045,.03,.028)),c,Ra@roty(-a*(hinge or 1))@rotx(math.pi/2),pick(.02,.006,.006),pick(3,1,1),(4,1,1),0,0,.003,6,rnd=(tone+.25)%1)
def window(o,shut=(1,1),a=(.2,.3),mun=(1,2),pane='glass'):
    w=o['w'];z0,z1=o['z0'],o['z1'];d=-.2; R=wp(o,0,0,0)[1]; fw=pick(.075,.05,.045)
    zc=(z0+z1)/2; Hh=z1-z0
    for u in (-w/2+fw/2,w/2-fw/2): rbox(B,'white',(Hh,fw,fw),wp(o,u,d,zc)[0],R@roty(math.pi/2),pick(.02,.008,.006),2,(4,1,1),nz=.003)
    for z in (z0+fw/2,z1-fw/2): rbox(B,'white',(w,fw,fw),wp(o,0,d,z)[0],R,pick(.02,.008,.006),2,(4,1,1),nz=.003)
    for i in range(1,mun[0]+1): rbox(B,'white',(Hh,fw*.6,fw*.6),wp(o,-w/2+w*i/(mun[0]+1),d,zc)[0],R@roty(math.pi/2),.01,1,(3,1,1))
    for i in range(1,mun[1]+1): rbox(B,'white',(w,fw*.6,fw*.6),wp(o,0,d,z0+Hh*i/(mun[1]+1))[0],R,.01,1,(3,1,1))
    rbox(B,pane,(w,.02,Hh),wp(o,0,d-.03,zc)[0],R,.004,1)
    sw=w*pick(.56,.53,.52)
    for sg,on,an in ((-1,shut[0],a[0]),(1,shut[1],a[1])):
        if on:
            planks(o,sg*(w/2+sw/2+.02),sw,z0-.03,z1+.02,pick(.12,.09,.07),3,'blue',R,an,hinge=-sg,brace=False)
dress(DOOR,'arch'); dress(UDOOR,'arch')
for w_ in (W1,W2,G1,G2,G3): dress(w_,'lintel')
window(W1,a=(.16,.42)); window(W2,a=(.35,.12)); window(G1,a=(.5,.15)); window(G2,shut=(0,0),mun=(1,1)); window(G3,a=(.9,.35),mun=(0,0),pane='dark')
for o in (DOOR,UDOOR):
    R=wp(o,0,0,0)[1]; w=o['w']; rbox(B,'dark',(w*1.1,.04,o['z1']-o['z0']+.1),wp(o,0,-.33,(o['z0']+o['z1'])/2)[0],R,.004,1)
    planks(o,0,w*.97,o['z0']+.03,o['z1']-.02,-.2,5,'blue',R,0.0,hinge=-1,arch=o['arch'],th=.06,batt=2 if o is UDOOR else 3)
    c=wp(o,w*.33,-.125,o['z0']+(o['z1']-o['z0'])*.47)[0]; a=np.linspace(0,2*np.pi,22); r=pick(.075,.06,.055)
    rope(B,P3(c[0]+r*np.cos(a),c[1]+.0*a-.012,c[2]-r+r*np.sin(a)),pick(.017,.011,.010),'iron',ds=.012,c=8,strands=0)
    rbox(B,'iron',(.07,.03,.09),c+np.array([0,.01,.0]),R,.015,2)
# ---------- roof
def roundrect(u,v,xa,xb,ye,r):
    cx,cy=(xa+xb)/2,0; h=np.array([(xb-xa)/2,ye]); p=np.stack([u*h[0],v*h[1]],-1); inn=np.clip(p,-(h-r),h-r); d=p-inn
    mx=np.abs(d).max(-1,keepdims=True); l=np.linalg.norm(d,axis=-1,keepdims=True); both=(np.abs(d)>1e-9).all(-1,keepdims=True)
    d=np.where(both,d*mx/np.maximum(l,1e-9),d); q=inn+d; return q[...,0]+cx,q[...,1]+cy
nu,nv=pick((150,150),(200,180),(220,200)); u,v=np.meshgrid(np.linspace(-1,1,nu),np.sin(np.linspace(-1,1,nv)*np.pi/2*.0+np.linspace(-1,1,nv)*1.0) / np.sin(1),indexing='ij')
gx,gy=roundrect(u,v,XA,XB,YE,pick(.35,.22,.16)); gz=roofT(gx,gy); V=np.stack([gx,gy,gz],-1); I=np.arange(nu*nv).reshape(nu,nv)
ln=lambda a:np.stack([a[...,0],a[...,1],a[...,2]],-1)
def tone(x,y): # weathering of the straw, -1 grey old .. 1 fresh
    return np.clip(.55*fbm(P3(x*.55,y*.55,3),3,71)*1.8+.25*vn(P3(x*2.5,y*2.5),72)+.15,-1,1)
B.add('thatchbase',V,np.stack([I[:-1,:-1],I[1:,:-1],I[1:,1:],I[:-1,1:]],-1).reshape(-1,4),None,np.stack([0*gx,0*gx,tone(gx,gy)],-1).reshape(-1,3))
rim=np.concatenate([I[:,0],I[-1,1:],I[::-1,-1][1:],I[0,::-1][1:-1]]); rv=V.reshape(-1,3)[rim]
c2=np.roll(rv,-1,0)-np.roll(rv,1,0); on=norm(np.stack([c2[:,1],-c2[:,0],0*c2[:,0]],-1)); on=norm(on+np.roll(on,1,0)+np.roll(on,-1,0))
rg=[]; nph=7
for k in range(nph+1):
    ph=k/nph*np.pi; o=TV*.20*np.sin(ph)-(.10*k/nph); rg.append(rv+on*o[None] if np.ndim(o) else rv+on*o-np.array([0,0,1])*TV*.5*(1-np.cos(ph)))
rg.append(rg[-1]-on*pick(.75,.62,.55)+np.array([0,0,.35])*0); 
for q in rg[-1:]: q[:,2]=np.maximum(under(q[:,0],q[:,1])-.03,rg[-2][:,2]-.4)
RG=np.stack(rg); m=len(rim); J=np.arange(len(rg)*m).reshape(len(rg),m); J2=np.roll(J,-1,1)
B.add('thatchbase',RG.reshape(-1,3),np.stack([J[:-1],J[1:],J2[1:],J2[:-1]],-1).reshape(-1,4),None,np.stack([0*RG[...,0],0*RG[...,0]+.6,np.broadcast_to(tone(rv[:,0],rv[:,1]),RG.shape[:2])],-1).reshape(-1,3))
def straw(x,y,L,W,H,tilt,segs,prof,taper,az,lift=0,belly=0,droop=0,tn=None,mat='thatch'):
    N,_,_=roofN(x,y); e_=.12; gx=(under(x+e_,y)-under(x-e_,y))/(2*e_); gy=(under(x,y+e_)-under(x,y-e_))/(2*e_); d2=np.stack([-gx,-gy],-1); D=np.concatenate([d2,-(gx**2+gy**2)[:,None]],-1); 
    fl=np.abs(y)<.12; D[fl]=np.stack([0*y[fl],np.sign(y[fl]+1e-6),-1.0+0*y[fl]],-1)
    D=norm(D); D=D-N*(D*N).sum(1,keepdims=True); D=norm(D); X=np.cross(N,D)
    a=az[:,None] if np.ndim(az) else az; D=norm(D+X*a+N*(tilt if np.ndim(tilt)==0 else tilt[:,None])); P=np.stack([x,y,roofT(x,y)],-1)+N*(lift if np.ndim(lift)==0 else lift[:,None])
    ribbons(B,mat,P,D,N,L,W,H,segs,prof,droop,tone(x,y) if tn is None else tn,taper,belly=belly,blunt=LK=='A')
# rows of bundles, from eave to ridge; spacing by look
W_=pick(.150,.050,.0125); L_=pick(.74,.46,.42); rowd=pick(.40,.120,.052); fillx=pick(1.55,1.45,.80)
ty=np.arange(YE*math.sqrt(1+SL*SL)+.0,0.02,-rowd)/math.sqrt(1+SL*SL)
for sgn in (-1,1):
    if sgn>0 and LK!='A': rows=ty[::2]
    else: rows=ty
    xs=[];ys=[]
    for i,yy in enumerate(rows):
        n=int((XB-XA)/W_*fillx*(1 if sgn<0 else .5)); x=XA+.02+(XB-XA-.04)*(np.arange(n)+.5*(i%2)+U(-.35,.35,n))/n; y=yy+U(-.5,.5,n)*rowd*pick(.10,.55,1.2)
        ok=(y<YE-.03); xs.append(np.clip(x,XA+.03,XB-.03)[ok]); ys.append(sgn*np.clip(y,.03,None)[ok])
    x=np.concatenate(xs);y=np.concatenate(ys); n=len(x)
    keep=np.abs(y)-0.0<YE-L_*pick(.80,.55,.45)/math.sqrt(1+SL*SL); x=x[keep];y=y[keep];n=len(x)
    cx=(XA+XB)/2; inn=(np.abs(x-cx)<(XB-XA)/2-.03); x=x[inn];y=y[inn];n=len(x)
    st=tone(x,y)
    straw(x,y,L_*U(*pick((.93,1.07),(.85,1.15),(.8,1.2)),n)*(1+pick(.10,.05,0)*np.cos(x*2*np.pi/pick(.74,.55,1))),W_*U(.8,1.25,n),pick(.075,.012,0)*U(.8,1.2,n),U(*pick((.12,.15),(.07,.12),(.015,.10)),n),pick(3,3,2),pick(5,3,2),pick(.86,.45,.6),RNG.normal(0,pick(.030,.050,.09),n),lift=-pick(.03,.012,.006)*np.ones(n),belly=pick(.03,.02,.01),droop=pick(.05,.04,.04),tn=st)
# cut straw ends around the rim
per=np.linalg.norm(np.roll(rv,-1,0)-rv,axis=1); cl=np.r_[0,np.cumsum(per)]; mainz=np.abs(on[:,1])>.6
for row,(q0,q1) in enumerate(pick(((.62,.70),(.32,.40),(.02,.08)),((.70,.85),(.5,.68),(.28,.48),(.12,.28),(.0,.12)),((.75,.9),(.55,.75),(.35,.55),(.18,.35),(.05,.2),(.0,.08)))):
    nE=int(cl[-1]/W_*pick(1.5,1.7,1.3)); s=np.clip((np.arange(nE)+.5*(row%2)+U(-.4,.4,nE))/nE*cl[-1],0,cl[-1]-1e-3); ii=np.searchsorted(cl,s,side='right')-1; ii%=m
    f=((s-cl[ii])/per[ii])[:,None]; p=rv[ii]*(1-f)+rv[(ii+1)%m]*f; o=norm(on[ii]*(1-f)+on[(ii+1)%m]*f); q=U(q0,q1,nE); ph=q*np.pi
    base=p+o*(TV*.20*np.sin(ph)-.10*q-pick(.05,.02,.012))[:,None]-np.array([0,0,1.])*(TV*.5*(1-np.cos(ph)))[:,None]
    D=o*U(*pick((.34,.42),(.22,.40),(.15,.40)),nE)[:,None]+np.array([0,0,-1.])+U(-1,1,(nE,3))*pick(.03,.07,.10)
    Ls=(TV*(.5+.5*np.cos(ph))+pick(.12,.08,.07))*U(*pick((.95,1.05),(.88,1.1),(.85,1.12)),nE); Ls=np.maximum(Ls,pick(.26,.12,.09))
    ribbons(B,'thatch',base,D,o,Ls,W_*U(.85,1.25,nE),pick(.085,.014,0),pick(4,3,2),pick(5,3,2),pick(.05,.05,.03),tone(p[:,0],p[:,1])-.25*q,pick(.88,.5,.6),blunt=LK=='A')
# ridge: a thick saddle with scalloped skirt and hazel pegs
xr=np.linspace(XA+.02,X1-pick(.95,1.1,1.15),pick(60,90,110)); rz=roofT(xr,0*xr)+pick(.09,.05,.035)
sk=pick(.62,.52,.46)
for sg in (-1,1):
    for rr in range(pick(3,5,7)):
        n=int((xr[-1]-xr[0])/W_*fillx*pick(1.0,1.2,1.5)); x=U(xr[0],xr[-1],n); d0=rr/pick(3,5,7)*sk*.75; yy=sg*(.02+d0/math.sqrt(1+SL*SL)); N,_,_=roofN(x,yy+0*x)
        Ls=sk*(1-rr/pick(3,5,7)*.75)*(0.86+.16*np.cos(x*2*np.pi/pick(.62,.46,.40)))
        sv=roofT; straw(x,yy+0*x,Ls*U(.93,1.05,n),W_*U(.8,1.3,n),pick(.08,.014,0),.03,3,pick(5,3,2),.55,RNG.normal(0,.05,n),lift=pick(.10,.055,.04)*np.ones(n),belly=.05,droop=0,tn=np.full(n,pick(.75,.6,.45))+U(-.2,.2,n))
rope(B,P3(xr,0*xr,rz+pick(.06,.03,.03)),pick(.125,.075,.06),'thatch',ds=.05,c=14,strands=5,tw=pick(6,10,14))
for sg in (-1,1):
    for dd in pick((.40,),(.16,.40),(.14,.36)):
        yy=sg*dd/math.sqrt(1+SL*SL); N,_,_=roofN(xr,yy+0*xr); rope(B,np.stack([xr,yy+0*xr,roofT(xr,yy+0*xr)],-1)+N*pick(.19,.085,.06),pick(.026,.014,.011),'wood',ds=.06,c=8,strands=0)
    if LK!='A' or 1:
        zz=np.arange(xr[0]+.2,xr[-1]-.2,pick(.62,.46,.40)/1.0)
        for i,x in enumerate(zz):
            a,b=pick((.05,.40),(.16,.40),(.14,.36)); p2=[]
            for (xx,dd) in ((x,a),(x+pick(.31,.23,.2),b),(x+pick(.62,.46,.40),a)):
                yy=sg*dd/math.sqrt(1+SL*SL); N,_,_=roofN(np.array([xx]),np.array([yy])); p2.append(np.array([xx,yy,roofT(xx,yy)])+N[0]*pick(.20,.095,.068))
            rope(B,np.array(p2),pick(.024,.012,.010),'wood',ds=.05,c=7,strands=0)
# ropes and weights
def weight(p,s):
    sz=(s*U(1.0,1.35),s*U(.85,1.1),s*U(.95,1.25)); c=p-np.array([0,0,sz[2]*.5]); 
    rbox(B,'stone',sz,c,rotz(U(0,3)),min(sz)*pick(.46,.36,.42),pick(5,3,4),(2,2,2),pick(3,10,11),pick(.08,.22,.24),.015,4)
    for a in (U(0,1.5),): 
        for da in (0,math.pi/2):
            th=np.linspace(0,2*np.pi,30); r=np.array([sz[0],sz[1]]).mean()*.5+RR*.4; rope(B,np.stack([c[0]+np.cos(a+da)*r*np.cos(th),c[1]+np.sin(a+da)*r*np.cos(th),c[2]+(sz[2]*.5+RR*.5)*np.sin(th)],-1),RR*.85)
OFFR=pick(.125,.036,.018)+RR*.55
for i,x0 in enumerate(RX):
    y=np.linspace(-YE-.02,YE+.02,160); x=x0+.05*np.sin(np.abs(y)*3+x0); yc=np.clip(y,-YE+.02,YE-.02); N,_,_=roofN(x,yc)
    sad=np.exp(-(np.abs(y)*math.sqrt(1+SL*SL)/ (sk*.95))**6)*pick(.12,.055,.04)*(x<XB-1.2)
    p=np.stack([x,yc,roofT(x,yc)],-1)+N*(OFFR+sad)[:,None]
    hang=U(*pick((.55,.8),(.5,.8),(.5,.75))); e=p[0].copy(); lip=np.array([[e[0]+.01,e[1]-pick(.17,.12,.10),e[2]-pick(.16,.12,.10)],[e[0],e[1]-pick(.20,.14,.11),e[2]-TV*.55],[e[0]+U(-.03,.03),e[1]-pick(.17,.11,.09),e[2]-TV*.6-hang]])
    hang*=1.0
    if x0 not in WR: lip=np.array([lip[0],lip[1],[e[0],-HD-batter(4.)-.08,e[2]-TV*.62]])
    P=np.concatenate([lip[::-1],p]); k=np.ones(3)/3; P=resamp(P,.06); 
    for _ in range(3): P[1:-1]=(P[:-2]+2*P[1:-1]+P[2:])/4
    rope(B,P,RR)
    if x0 in WR: weight(P[0]+np.array([0,0,.03]),pick(.34,.26,.23)*U(.9,1.1))
for yy in RT:
    x=np.linspace(XA+.02,min(XB-.02,X1-.15 if yy<1 else XB-.02),150); y=-yy+.02*np.sin(x*2.2); N,_,_=roofN(x,y); rope(B,np.stack([x,y,roofT(x,y)],-1)+N*(OFFR+RR*1.2)[...,None] if np.ndim(OFFR) else np.stack([x,y,roofT(x,y)],-1)+N*(OFFR+RR*1.2),RR*.9)
# rafter tails and gable purlins
for x in np.arange(X0+.35,X1,pick(.78,.6,.6)): 
    zt=float(under(x,-YE+.12)); beam(B,(x,-HD+.1,zt+SL*.45*.8-.10),(x,-YE+.14,zt-.10),pick(.13,.085,.075))
for y,ex in ((-1.75,.0),(-.9,0),(.9,0),(1.75,0)):
    zt=float(under(X1,y)); beam(B,(X1-.2,y,zt-.10),(XB-.08,y,zt-.12),pick(.17,.12,.11))
# chimney
def chim(cx,cy,z0,z1,w,d):
    z=z0;i=0
    while z<z1:
        h=U(.19,.27)*pick(1.3,1,.85); k=1-.10*(z-z0)/(z1-z0); a,b=w*k,d*k
        n=2 if i%2 else 3 if LK!='A' else 2; f=np.sort(np.r_[0,.5+U(-.12,.12) if n==2 else [.33+U(-.06,.06),.67+U(-.06,.06)],1])
        for j in range(n):
            l=a*(f[j+1]-f[j]); x=cx-a/2+a*(f[j]+f[j+1])/2
            for sy,dd in ((-1,b*.5),(1,b*.5)): stone((l*.97,dd,h*.95),(x,cy+sy*b*.25,z+h/2),rotz(0),.02,cov=U(.2,.9))
        z+=h;i+=1
    stone((w*1.12,d*1.14,pick(.17,.10,.09)),(cx,cy,z+.05),np.eye(3),.02,m=(3,3,1))
    for sx in (-1,1):
        for sy in (-1,1): stone((.16,.16,.22),(cx+sx*w*.3,cy+sy*d*.28,z+.2),np.eye(3),.05)
    stone((w*1.05,d*1.05,pick(.13,.08,.07)),(cx+.02,cy,z+.35),np.eye(3),.04,m=(3,3,1))
chim(X0+.66,.12,H0-.9,H0+pick(1.55,1.4,1.35),pick(1.0,.86,.82),pick(.92,.78,.74))
# ---------- stairs, landing, arch
SX0,SX1=-.62,1.93; NS=10; YO=-HD-pick(1.30,1.22,1.2); LX=X1+.42; rise=FL/NS; tread=(SX1-SX0)/(NS-1)
def stz(x): return np.where(x<SX0,.02,np.minimum(FL,rise*(np.floor((x-SX0)/tread)+1)))-.07
NI=dict(x=2.62,y=YO,w=pick(1.05,1.0,.98),z0=-.05,z1=1.62,arch=.42,depth=.75)
def cover_st(p,S,Z,near): 
    n=fbm(p*1.0+9,3,51); return sst(n*1.1+.30-.6*np.exp(-Z/.4)-.4*np.exp(-near/.2)+.2*fbm(p*3,2,52),pick(0,-.05,-.12),pick(.16,.2,.30))
wall(B,'wall',[(SX0-.02,-HD+.1),(SX0-.02,YO),(LX,YO),(LX,-HD+.1)],pick(.16,.08,.07),False,lambda x,y:stz(x),-.25,pick(.045,.035,.03),[NI],stw,cover_st,pick(.08,.07,.05),pick(.95,.9,.74),lambda z:batter(z)*.5,pick(15,18,23),rough=pick(.004,.006,.006))
rbox(B,'dark',(1.3,.05,1.9),(2.62,YO+.8,.8),None,.01,1)
Rr=(NI['w']**2/4+.42**2)/(2*.42); th=math.asin(min(1,NI['w']/2/Rr))
for i in range(pick(7,9,11)):
    n=pick(7,9,11); a=-th*1.08+(i+.5)*2*th*1.08/n; r=Rr+pick(.14,.12,.11); stone((2*th*1.08*r/n*.95,.32,pick(.32,.27,.24)*U(.95,1.08)*(1.15 if i==n//2 else 1)),(2.62+r*math.sin(a),YO-pick(.03,.01,.0)+.11,NI['z1']-Rr+r*math.cos(a)),roty(a),.015,cov=U(0,.3))
for sg in (-1,1):
    z=-.05
    while z<1.1: h=U(.26,.4); l=U(.2,.36); stone((l,.32,h*.95),(2.62+sg*(NI['w']/2+l/2-.03),YO+.09-batter(z)*.5,z+h/2),jit=.02,cov=U(0,.4)); z+=h
z=-.05;i=0
while z<FL-.25: # corner of the landing
    h=U(.26,.40); a,b=(.52,.3) if i%2 else (.3,.52); o=batter(z)*.5+pick(.045,.03,.02); stone((a,b,h*.95),(LX+o-a/2+.02,YO-o+b/2-.02,z+h/2),jit=.02,cov=U(0,.4)); z+=h;i+=1
for i in range(NS):
    z=rise*(i+1); x0=SX0+tread*i; 
    if i==NS-1: break
    stone((tread+pick(.10,.07,.06),HD*0+abs(YO+HD)+pick(.18,.13,.11),pick(.17,.13,.12)),(x0+tread/2-.01,(YO-HD)/2-pick(.07,.05,.045),z-pick(.085,.065,.06)),np.eye(3),.012,m=(2,5,1),cuts=pick(0,8,6),cd=pick(.05,.07,.05),nz=.012,nf=3)
stone((.8,1.5,.16),(SX0-.22,YO+.62,.02),np.eye(3),.03,m=(3,4,1))
xs=np.linspace(SX1,LX+.02,pick(3,4,4))
for i in range(len(xs)-1):
    for j in range(2): yy0=YO-.08+j*(abs(YO+HD)+.1)/2; stone((xs[i+1]-xs[i]-.015,(abs(YO+HD)+.1)/2-.015,pick(.17,.13,.12)),((xs[i]+xs[i+1])/2,yy0+(abs(YO+HD)+.1)/4,FL-pick(.085,.065,.06)),np.eye(3),.008,m=(3,3,1),cuts=6,cd=.05)
stone((1.35,.62,.16),(-1.72,-HD-.36-batter(0),.06),np.eye(3),.015,m=(4,2,1)); stone((1.7,.7,.14),(-1.72,-HD-.9-batter(0),-.03),np.eye(3),.02,m=(4,2,1))
# rope rail on the outer edge
PW=pick(.13,.085,.08); rp=[]
for i,x in enumerate((SX0+.15,SX0+.95,SX0+1.72,)):
    zb=float(stz(x))+.05; tx=U(-.03,.03); beam(B,(x,YO+.02,zb-.1),(x+tx,YO+U(-.03,.0),zb+.95),PW,bev=PW*.25); rp.append((x+tx,YO-.01,zb+.84))
# ---------- balcony
BX=X1+pick(1.75,1.7,1.65); BY0,BY1=YO+.0,.75; 
for x in np.linspace(X1+.30,BX-.10,3): beam(B,(x,BY0+.02,FL-.20),(x,BY1,FL-.20),pick(.15,.11,.10))
for y in (BY0+.18,-1.55,.55): beam(B,(X1-.1,y,FL-.34),(BX+.12,y,FL-.36),pick(.20,.15,.14))
for y in (-1.55,.55): beam(B,(X1+batter(.9)+.02,y,.95),(BX-.12,y,FL-.42),pick(.17,.12,.11)); beam(B,(X1+.10,y,.7),(X1+.10,y,FL-.4),pick(.15,.11,.10))
beam(B,(BX-.12,BY0+.18,-.1),(BX-.12,BY0+.18,FL-.3),pick(.22,.16,.15)); stone((.42,.42,.3),(BX-.12,BY0+.18,-.02))
beam(B,(BX-.12,BY0+.18,1.35),(BX-.12,BY0+1.05,FL-.40),pick(.14,.10,.09)); beam(B,(BX-.12,BY0+.18,1.35),(BX-.95,BY0+.18,FL-.40),pick(.14,.10,.09))
y=BY0-.06; 
while y<BY1:
    w=U(.15,.21)*pick(1.45,1,.95); x0=LX+.03 if y<-HD-.05 else X1+.05; rbox(B,'plank',(BX+U(.02,.12)-x0,w*.96,pick(.085,.055,.05)),((x0+BX+.08)/2,y+w/2,FL-.075+U(-.008,.008)),rotz(U(-.012,.012)),pick(.025,.008,.007),pick(3,1,2),(6,1,1),0,0,.006,4); y+=w
posts=[(LX+.12,BY0+.02),(BX-.02,BY0+.02),(BX-.02,-2.2),(BX-.02,-.62),(BX-.02,BY1-.06),(X1+.18,BY1-.06)]; tp=[]
for i,(x,y) in enumerate(posts): h=1.0 if i not in (3,) else 1.0; t=(x+U(-.02,.02),y+U(-.02,.02),FL+h); beam(B,(x,y,FL-.12),t,pick(.14,.09,.085),bev=pick(.04,.02,.015)); tp.append(np.array(t))
for a,b in ((0,1),(1,2),(2,3),(4,5)):
    for q in (.92,.5): p=tp[a].copy();r=tp[b].copy(); p[2]=FL+q;r[2]=FL+q+U(-.02,.02); beam(B,p,r,pick(.11,.07,.065),pick(.08,.05,.045),ext=.06)
for (y,z) in ((-1.25,3.6),(-1.0,5.05),(.95,4.6)):
    for a in (.75,-.75): rbox(B,'iron',(pick(.46,.38,.36),pick(.06,.04,.036),.03),(X1+pick(.075,.06,.05)+batter(z),y,z),Rg@roty(a)@rotx(math.pi/2),.012,2,(4,1,1),nz=.004)
# ---------- hoist
HZ=float(under(X1+.2,0))-pick(.62,.55,.52); HYY=.05; HE=X1+pick(2.35,2.4,2.35)
beam(B,(X1-.4,HYY,HZ-.02),(HE,HYY,HZ+.03),pick(.24,.17,.16),bend=.004); beam(B,(X1+.05,HYY-.62,HZ-1.55),(X1+1.45,HYY-.02,HZ-.05),pick(.15,.10,.095))
beam(B,(X1+.05,HYY+.62,HZ-1.55),(X1+1.45,HYY+.02,HZ-.05),pick(.15,.10,.095))
def pulley(c,r,t):
    a=np.linspace(0,2*np.pi,32); R=rotx(math.pi/2)
    for (rr,ww) in ((r*.72,t),(r,t*.3),):
        n=28; th=np.linspace(0,2*np.pi,n,endpoint=False); prof=[(0,-ww/2),(rr*.94,-ww/2),(rr,-ww*.35),(rr,ww*.35),(rr*.94,ww/2),(0,ww/2)]
        for off in ((0,) if ww==t else (-t*.42,t*.42)):
            v=np.array([[c[0]+q[0]*math.cos(b),c[1]+q[1]+off,c[2]+q[0]*math.sin(b)] for q in prof for b in th]); J=np.arange(len(v)).reshape(len(prof),n); J2=np.roll(J,-1,1)
            B.add('wood',v,np.stack([J[:-1],J[1:],J2[1:],J2[:-1]],-1).reshape(-1,4)[:,::-1],v-np.array(c),(U(0,1),.2,0))
    rbox(B,'iron',(.05,t*1.9,.05),c,None,.02,2)
    for s in (-1,1): rbox(B,'iron',(r*2.3,.018,.06),np.array(c)+np.array([0,s*t*.9,r*.45]),roty(math.pi/2),.007,1)
pr=pick(.19,.14,.13); pc=(HE-.16,HYY,HZ-.32); pulley(pc,pr,pick(.12,.085,.08)); pc2=(X1+.62,HYY,HZ-.28); pulley(pc2,pr*.8,pick(.11,.08,.075))
crz=1.72; ropr=pick(.03,.018,.016)
rope(B,[(pc[0]+pr*.75,HYY,pc[2]),(pc[0]+pr*.76,HYY,crz+1.0)],ropr); 
a=np.linspace(0,np.pi,14); rope(B,P3(pc[0]+pr*.75*np.cos(a),HYY+0*a,pc[2]+pr*.75*np.sin(a)),ropr)
rope(B,[(pc[0]-pr*.75,HYY,pc[2]),(pc2[0]+.02,HYY,pc2[2]+pr*.62)],ropr)
WC=np.array([X1+.72,HYY-.28,FL+.62]); rope(B,[(pc2[0]-pr*.6,HYY,pc2[2]),(WC[0]-.02,HYY-.05,WC[2]+.12)],ropr)
# windlass: drum on two A-frames with spokes
for s in (-1,1):
    y=HYY+s*.42; beam(B,(WC[0]-.32,y,FL-.02),(WC[0]+.03,y,WC[2]+.14),pick(.12,.085,.08)); beam(B,(WC[0]+.32,y,FL-.02),(WC[0]-.03,y,WC[2]+.14),pick(.12,.085,.08))
beam(B,(WC[0],HYY-.62,WC[2]),(WC[0],HYY+.55,WC[2]),pick(.17,.13,.12),bev=pick(.08,.06,.055),k=4)
for i in range(9): th=np.linspace(0,2*np.pi,20); r=pick(.125,.095,.09); rope(B,np.stack([WC[0]+r*np.cos(th),HYY-.16+i*ropr*1.9+ropr*1.9*th/6.28,WC[2]+r*np.sin(th)],-1),ropr)
for i in range(4): a=i*math.pi/2+.4; d=np.array([math.cos(a),0,math.sin(a)]); c=WC+np.array([0,-.34,0]); beam(B,c,c+d*.44,pick(.06,.04,.036),k=2)
# hanging cargo: crate in a rope sling
def crate(c,s,ang,mat='plank',R=None):
    R=rotz(ang) if R is None else R; n=4; g='house'
    for sy in (-1,1):
        for i in range(n): rbox(B,mat,(s,.03,s/n*.92),np.array(c)+R@np.array([0,sy*s/2,-s/2+s/n*(i+.5)]),R,pick(.012,.005,.004),1,(3,1,1),nz=.003)
        for i in range(n): rbox(B,mat,(.03,s,s/n*.92),np.array(c)+R@np.array([sy*s/2,0,-s/2+s/n*(i+.5)]),R,pick(.012,.005,.004),1,(1,3,1),nz=.003)
        for sx in (-1,1):
            e=pick(.10,.07,.06); rbox(B,'wood',(e,.03,s*1.0),np.array(c)+R@np.array([sx*(s/2-e/2),sy*(s/2+.028),0]),R,.008,1); rbox(B,'wood',(.03,e,s*1.0),np.array(c)+R@np.array([sy*(s/2+.028),sx*(s/2-e/2),0]),R,.008,1)
    for i in range(n): rbox(B,mat,(s*1.04,s/n*.93,.03),np.array(c)+R@np.array([0,-s/2+s/n*(i+.5),s/2+.01]),R,pick(.012,.005,.004),1,(3,1,1),nz=.003)
cs=pick(.62,.56,.54); cc=np.array([pc[0]+pr*.76,HYY,crz]); Rc=rotz(.5)@rotx(.05)@roty(-.06); crate(cc,cs,0,R=Rc); hk=cc+np.array([0,0,cs/2+.55])
for sx in (-1,1):
    for sy in (-1,1): 
        k1=cc+Rc@np.array([sx*(cs/2+.03),sy*(cs/2+.03),cs/2+.02])*1.0; k2=cc+Rc@np.array([sx*(cs/2+.045),sy*(cs/2+.045),-cs/2-.02]); k3=cc+Rc@np.array([sx*.02,sy*.02,-cs/2-.04]); rope(B,[hk,k1,k2,k3],ropr*.8)
rope(B,[hk+np.array([0,0,.35]),hk-np.array([0,0,.05])],ropr*1.7,'iron',strands=0)
# ---------- bell under its own roof, on the landing's outer corner
bx0,bx1=SX1-.08,SX1+pick(1.02,.92,.90); by=YO+.02; bz=FL+pick(2.22,2.12,2.10); PWb=pick(.17,.12,.115)
for x in (bx0,bx1): beam(B,(x,by,FL-.1),(x+U(-.015,.015),by,bz),PWb,bev=PWb*.2)
beam(B,(bx0-.10,by,bz-.05),(bx1+.10,by,bz-.03),PWb*1.1)
for x,s in ((bx0,1),(bx1,-1)): beam(B,(x,by,bz-.48),(x+s*.30,by,bz-.10),PWb*.6)
bc=((bx0+bx1)/2,by,bz-pick(.16,.13,.13)); br=pick(.345,.275,.26)
pr_=[(0,.0),(.22,-.0),(.42,-.03),(.50,-.12),(.54,-.32),(.58,-.60),(.66,-.90),(.80,-1.16),(.98,-1.34),(1.0,-1.42),(.93,-1.45),(.84,-1.36),(.62,-1.0),(.45,-.3),(0,-.2)]
P=resamp(np.array([(a,0,b) for a,b in pr_])*br,br*.06); n=40; th=np.linspace(0,2*np.pi,n,endpoint=False); v=np.array([[bc[0]+q[0]*math.cos(b),bc[1]+q[0]*math.sin(b),bc[2]+q[2]] for q in P for b in th]); J=np.arange(len(v)).reshape(len(P),n); J2=np.roll(J,-1,1)
B.add('brass',v,np.stack([J[:-1],J[1:],J2[1:],J2[:-1]],-1).reshape(-1,4),v-np.array(bc),np.stack([.5+0*v[:,0],np.repeat(np.exp(-((np.arange(len(P))/len(P)-.45)/.04)**2),n),0*v[:,0]],-1))
rbox(B,'iron',(.05,.05,.16),np.array(bc)+np.array([0,0,.03]),None,.02,2); rope(B,[np.array(bc)-np.array([0,0,.3]),np.array(bc)-np.array([0,0,br*1.62])],.014,'iron',strands=0); rbox(B,'iron',(.07,.07,.08),np.array(bc)-np.array([0,0,br*1.60]),None,.034,3)
rope(B,[np.array(bc)-np.array([0,0,br*1.65]),np.array(bc)-np.array([-.01,.0,br*1.65+.75])],pick(.018,.011,.010))
rl=bx1-bx0+.5; rh=pick(.52,.42,.40); rw=pick(.52,.42,.40); xm=(bx0+bx1)/2
for x in (bx0,bx1):
    for s in (-1,1): beam(B,(x,by+s*rw*.95,bz+.02),(x,by,bz+rh),PWb*.62)
nr=pick(4,6,7)
for s in (-1,1):
    ang=math.atan2(rh,rw)
    for i in range(nr):
        t=(i+.5)/nr; yb=s*rw*(1.12-t*1.08); zb_=bz+.07+rh*(-.10+t*1.08); x=xm-rl/2; 
        while x<xm+rl/2-.03:
            w=min(U(.10,.17)*pick(1.6,1.05,.95),xm+rl/2-x); rbox(B,'shingle',(w*.96,math.hypot(rh,rw)/nr*1.75,pick(.045,.024,.02)),(x+w/2,by+yb,zb_),rotx(-s*ang*1.0+s*pick(.10,.07,.06))@rotz(U(-.03,.03)),pick(.018,.006,.005),pick(3,1,1),(1,3,1),nz=.004,nf=6); x+=w
beam(B,(xm-rl/2-.03,by,bz+rh+pick(.12,.09,.085)),(xm+rl/2+.03,by,bz+rh+pick(.12,.09,.085)),pick(.13,.085,.08))
rp.append((bx0,by-PWb*.3,FL+.9)); P=[]
for a,b in zip(rp[:-1],rp[1:]):
    a=np.array(a);b=np.array(b); t=np.linspace(0,1,14)[:,None]; q=a*(1-t)+b*t; q[:,2]-=(.10*4*t*(1-t))[:,0]; q[:,1]-=.05; P.append(q)
rope(B,np.concatenate(P),pick(.034,.021,.019))
# ---------- lean-to with turf roof and beehives
LX0=-5.35; LY0,LY1=-1.75,1.7; Lz1,Lz0=3.05,2.05
def ltop(x,y): return Lz0+(np.clip(x,LX0-.6,X0)-LX0)/(X0-LX0)*(Lz1-Lz0)-pick(.10,.06,.04)*np.sin((np.clip(x,LX0,X0)-LX0)/(X0-LX0)*np.pi)
LW=dict(x=-4.55,y=LY0,w=.52,z0=1.05,z1=1.62,arch=.05,depth=.3)
def lwp(u,out,z): return np.array([LW['x']+u,LY0-out-batter(z)*.7,z])
wall(B,'wall',[(X0+.2,LY1),(LX0,LY1),(LX0,LY0),(X0+.2,LY0)],pick(.28,.16,.14),False,ltop,-.25,pick(.045,.035,.03),[LW],stw,cover_st,pick(.085,.075,.055),pick(.95,.9,.55),lambda z:batter(z)*.7,pick(25,28,33),rough=pick(.004,.006,.006))
for sg in (-1,1):
    for z,l in ((1.18,.3),(1.47,.22)): stone((l,.3,.27),lwp(sg*(.26+l/2-.02),-.10,z),jit=.02,cov=.3)
rbox(B,'wood',(.95,.24,pick(.2,.15,.14)),lwp(0,-.08,1.70),None,pick(.04,.015,.015),KB,(5,1,1),nz=.01); stone((.8,.32,.11),lwp(0,-.08,1.0),jit=.01); rbox(B,'dark',(.6,.02,.6),lwp(0,-.24,1.34),None,.004,1)
for u in (-.13,0,.13): rbox(B,'iron',(.022,.022,.62),lwp(u,-.16,1.34),None,.008,1)
z=-.05;i=0
while z<1.85: h=U(.26,.4); a,b=(.5,.3) if i%2 else (.3,.5); o=batter(z)*.7+pick(.05,.035,.02); (U(0,1)>.2) and stone((a,b,h*.95),(LX0-o+a/2-.02,LY0-o+b/2-.02,z+h/2),jit=.02,cov=U(0,.4)); z+=h;i+=1
# turf slab
nx,ny=46,60; u,v=np.meshgrid(np.linspace(LX0-.42,X0+.05,nx),np.linspace(LY0-.34,LY1+.3,ny),indexing='ij'); TT=pick(.30,.20,.17)
def turfz(x,y): return Lz0+(x-LX0)/(X0-LX0)*(Lz1-Lz0)-.08*np.sin(np.clip((x-LX0)/(X0-LX0),0,1)*np.pi)+TT+.05*vn(P3(x*1.6,y*1.6),91)
ed=np.minimum.reduce([(u-u.min()),(v-v.min()),(v.max()-v)]); zt=turfz(u,v)-TT*.75*(1-sst(ed,0,pick(.26,.16,.14)))**1.6
I=np.arange(nx*ny).reshape(nx,ny); B.add('ground',np.stack([u,v,zt],-1),np.stack([I[:-1,:-1],I[1:,:-1],I[1:,1:],I[:-1,1:]],-1).reshape(-1,4),None,(.5,0,0))
def lrz(x): return Lz0+(x-LX0)/(X0-LX0)*(Lz1-Lz0)
beam(B,(LX0-.42,LY0-.32,lrz(LX0-.42)+.02),(X0+.1,LY0-.32,lrz(X0+.1)+.02),pick(.19,.13,.12)); beam(B,(LX0-.44,LY0-.42,lrz(LX0-.42)+.0),(LX0-.44,LY1+.4,lrz(LX0-.42)+.0),pick(.21,.15,.14))
for y in np.linspace(LY0+.1,LY1-.1,5): beam(B,(LX0-.36,y,lrz(LX0-.36)-.09),(X0,y,lrz(X0)-.09),pick(.14,.1,.09))
# hives
hc=[(-5.02,.0),(-4.32,.06),(-3.62,-.04)]; hy=LY0-pick(.72,.66,.66)
beam(B,(-5.5,hy-.17,.30),(-3.12,hy-.17,.32),pick(.13,.09,.085)); beam(B,(-5.5,hy+.17,.31),(-3.12,hy+.17,.30),pick(.13,.09,.085))
for x in (-5.25,-4.3,-3.4): stone((.30,.55,.34),(x,hy,.10),jit=.06)
for i,(x,dy) in enumerate(hc):
    w=pick(.50,.43,.42)*(1+.04*i%2); d=pick(.48,.42,.41); z=.37; R=rotz([.05,-.06,.03][i]); c=np.array([x,hy+dy,0]); tl=[2,3,2][i]; hh=pick(.27,.23,.22); tone_=[.15,.5,.8][i]
    rbox(B,'blue',(w*1.12,d*1.18,.05),c+[0,-.03,z+.02],R,.012,2,(2,2,1),rnd=tone_)
    for k in range(tl):
        zc=z+.05+hh*(k+.5); s=1-.02*k; jj=R@rotz(U(-.03,.03))
        for q in range(2): rbox(B,'hive',(w*s,d*s,hh/2*.95),c+[U(-.006,.006),0,zc+(q-.5)*hh/2],jj,pick(.035,.012,.010),pick(3,2,2),(3,3,1),0,0,.004,5,rnd=(tone_+U(-.05,.05))%1)
        rbox(B,'hive',(w*.34,.03,.045),c+jj@np.array([0,-d*s/2-.012,.0])+[0,0,zc+.02],jj,.012,2,rnd=tone_)
    zt=z+.05+hh*tl; rbox(B,'white',(w*.42,.02,.035),c+R@np.array([0,-d/2-.008,0])+[0,0,z+.085],R,.006,1); rbox(B,'dark',(w*.36,.02,.022),c+R@np.array([0,-d/2-.014,0])+[0,0,z+.08],R,.004,1)
    an=pick(.42,.34,.33)
    for s in (-1,1): rbox(B,'hiveroof',(w*.66,d*1.22,pick(.05,.03,.026)),c+R@np.array([s*w*.27,0,0])+[0,0,zt+.085],R@roty(s*an),pick(.018,.008,.007),2,(3,3,1),0,0,.005,5,rnd=tone_)
    rbox(B,'hive',(w*.9,d*.94,.11),c+[0,0,zt+.035],R,.01,1,rnd=tone_)
    beam(B,c+R@np.array([0,-d*.6,0])+[0,0,zt+.085+w*.13],c+R@np.array([0,d*.6,0])+[0,0,zt+.085+w*.13],pick(.06,.035,.03))
    if i!=1: stone((.18,.16,.10),c+[.04,.02,zt+.19+w*.10],jit=.2,bev=.04)
# ---------- props
def barrel(c,r,h,lean=0):
    n=14; g='house'
    for i in range(n):
        a=2*np.pi*i/n; W=2*np.pi*r/n
        def fn(p,W=W): 
            p=p.copy(); t=p[:,0]/(h/2); k=1-.16*t*t; p[:,1]*=k; p[:,2]+=r*k-r*.0; return p
        R=np.stack([[0,0,1.],[-math.sin(a),math.cos(a),0],[math.cos(a),math.sin(a),0]],1); 
        if np.linalg.det(R)<0: R[:,1]*=-1
        rbox(B,'plank',(h,W*1.0,.03),np.array(c)+[0,0,h/2],R,.008,1,(6,1,1),nz=.002,fn=fn)
    for t in (-.72,-.36,.36,.72):
        th=np.linspace(0,2*np.pi,28); k=1-.16*t*t; rr=r*k+.018
        for q in (-.013,0,.013): rope(B,P3(c[0]+rr*np.cos(th),c[1]+rr*np.sin(th),c[2]+h/2+t*h/2+q),.011,'iron',ds=.05,c=6,strands=0)
    n=20; th=np.linspace(0,2*np.pi,n,endpoint=False); v=np.r_[P3(c[0]+r*.82*np.cos(th),c[1]+r*.82*np.sin(th),c[2]+h*.95),[[c[0],c[1],c[2]+h*.95]]]; B.add('wood',v,np.array([[i,(i+1)%n,n] for i in range(n)]),None,(.3,.2,0))
barrel((-.80,-HD-.42,.0),pick(.31,.27,.26),pick(.80,.76,.74))
for r_ in range(4): # firewood in the arch
    for i in range(5-r_//2):
        p=np.array([2.62-.36+i*.17+(r_%2)*.08,YO+.42+U(-.05,.05),.08+r_*.155]); n=9; rr=U(.065,.085); L=.5
        rbox(B,'log',(L,rr*2,rr*2),p,rotz(math.pi/2+U(-.05,.05)),rr*.9,3,(2,1,1),2,.1,.008,6)
crate((1.35,YO-.42,.30),pick(.52,.48,.46),.25); crate((.78,YO-.50,.22),.36,-.2)
for i in range(4): th=np.linspace(0,2*np.pi,40); r=.24-.012*i; rope(B,P3(.05+r*np.cos(th),YO-.62+r*np.sin(th),.05+i*pick(.055,.045,.04)),pick(.032,.024,.022))
# bench with a pot of lavender beside the door, broom against the wall
rbox(B,'plank',(.9,.30,pick(.07,.05,.045)),(-2.88,-HD-.40,.47),rotz(.03),pick(.02,.01,.008),2,(5,1,1),nz=.006)
for x in (-3.2,-2.56): stone((.2,.28,.42),(x,-HD-.40,.22),jit=.03)
beam(B,(-1.0,-HD-.36,.08),(-1.03,-HD-.13,1.45),.035); n=60; ribbons(B,'thatch',np.array([-1.0,-HD-.33,.38])+U(-.02,.02,(n,3)),np.array([0,-.12,-1.])+U(-.16,.16,(n,3)),np.array([[0,-1,0.]]).repeat(n,0),.36,pick(.03,.018,.01),0,2,2)
def pot(c,r,h):
    P=resamp(np.array([(0,0,0),(r*.7,0,0),(r,0,h*.8),(r*1.12,0,h*.82),(r*1.12,0,h),(r*.95,0,h),(r*.9,0,h*.86),(0,0,h*.86)]),.02); n=24; th=np.linspace(0,2*np.pi,n,endpoint=False); v=np.array([[c[0]+q[0]*math.cos(b),c[1]+q[0]*math.sin(b),c[2]+q[2]] for q in P for b in th]); J=np.arange(len(v)).reshape(len(P),n); J2=np.roll(J,-1,1); B.add('clay',v,np.stack([J[:-1],J2[:-1],J2[1:],J[1:]],-1).reshape(-1,4),v-np.array(c),(U(0,1),.1,0))
def lavender(c,n,h,r,grp='house'):
    n=int(n*pick(.6,1,1.3)); a=U(0,6.28,n); d=np.sqrt(U(0,1,n)); P=np.stack([c[0]+r*.45*d*np.cos(a),c[1]+r*.45*d*np.sin(a),c[2]+0*a],-1); D=np.stack([d*np.cos(a)*.55,d*np.sin(a)*.55,1+0*a],-1)+U(-.1,.1,(n,3)); L=h*U(.7,1.1,n); D=norm(D)
    ribbons(B,'leaf',P,D,np.stack([np.cos(a),np.sin(a),.2+0*a],-1),L*.9,pick(.022,.012,.008),0,2,2,.05,grp=grp); ribbons(B,'flower',P+D*(L*.72)[:,None]-[0,0,.03*h],D,np.stack([np.sin(a),np.cos(a),.2+0*a],-1),h*.34,pick(.05,.03,.024),pick(.025,.014,.01),3,3,0,U(-1,1,n),.3,grp=grp)
pot((-3.12,-HD-.42,.50),.12,.2); lavender((-3.12,-HD-.42,.66),46,.32,.22); pot((.95,-HD-.02,3.02-.02),.0001,.0001)
# climbing rose left of the door, up to the window sill
def climber(stems,nl):
    pts=[]; 
    for st in stems:
        P=resamp(np.array([(x,-HD-batter(z)-.07,z) for x,z in st]),.06); P[:,0]+=.05*vn(P*3,95); rope(B,P,pick(.028,.016,.014),'wood',ds=.05,c=7,strands=0); t=np.linspace(0,1,len(P)); pts.append(np.c_[P,.35+.65*np.sin(np.clip(t*1.1,0,1)*np.pi)])
    Q=np.concatenate(pts); i=RNG.integers(0,len(Q),nl); w=Q[i,3]*pick(.17,.16,.15); p=Q[i,:3]+np.stack([RNG.normal(0,1,nl)*w,-np.abs(RNG.normal(0,1,nl))*pick(.05,.05,.045),RNG.normal(0,1,nl)*w],-1); ok=(p[:,2]>.12)&~((np.abs(p[:,0]+1.72)<.5)&(p[:,2]<2.12))&~((np.abs(p[:,0]+1.72)<.42)&(p[:,2]>3.0)); p=p[ok]; n=len(p)
    D=np.stack([U(-1,1,n),U(-.55,.0,n),U(-1,.35,n)],-1); ribbons(B,'ivy',p,D,np.array([[0,-1,.45]])+U(-.35,.35,(n,3)),pick(.17,.085,.062)*U(.7,1.25,n),pick(.115,.055,.040)*U(.8,1.2,n),pick(.02,.006,.004),3,3,.18,U(-1,1,n),.12)
    for k in RNG.integers(0,n,pick(20,30,38)): sz=pick(.105,.065,.052)*U(.8,1.2); rbox(B,'rose',(sz,sz*.8,sz),p[k]+[0,-.05,0],rrand(1.),sz*.45,3,(1,1,1),pick(4,6,7),.25,.01,20)
climber([[(-2.58,.0),(-2.66,.8),(-2.50,1.6),(-2.62,2.35),(-2.2,2.75),(-1.6,2.78),(-1.0,2.62)],[(-2.62,.0),(-2.78,1.1),(-2.86,2.1),(-2.95,3.0),(-2.9,3.6)],[(-2.5,1.6),(-2.42,2.2),(-2.35,2.5)]],pick(620,2300,4600))
# ---------- wonk: gentle crookedness shared by every part of the house
K=pick(1.75,1.45,.7)
def warp(v):
    v=v.copy(); z=v[:,2]; k=sst(z,0,2.5); x0=v[:,0].copy();y0=v[:,1].copy(); up=np.clip(z,0,12)
    v[:,0]+=K*k*(.028*np.sin(z*.62+.4)+.014*(z-2)*.5+.02*np.sin(y0*1.1+z*.4)); v[:,1]+=K*k*(.022*np.sin(z*.8+1.0)-.010*(z-2)*.4+.022*np.sin(x0*.9+.5))
    v[:,2]+=K*k*(.030*np.sin(x0*.95+.7)+.018*np.sin(y0*1.3))
    if LK=='A': s=1+.035*sst(z,2.2,7); v[:,0]=v[:,0]*s; v[:,1]=v[:,1]*s
    return v
exec(open(os.path.join(HERE,'land.py')).read())
M=mats.make(LK)
tot=B.build(M,warp,lambda m: not (LK=='B' and m in ('stone','rock')))
print('TRIANGLES',LK,tot)
open(os.path.join(HERE,'tris-%s.txt'%LK),'w').write(str(tot))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE,'house-%s.blend'%LK),compress=True); print('built in %.1fs'%(time.time()-t0))
