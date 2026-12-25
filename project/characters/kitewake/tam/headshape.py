"""Tam's head: face, ears, neck, hair locks, headband. Local space: chin at z=0, moved by HEAD."""
import numpy as np
from shape import *
HW={'Head':1.}
def jaw(x): return np.interp(np.abs(x),[0,.008,.019,.036,.052,.064],[0,.0025,.0115,.028,.046,.060])
def face():
    deg=[0,5,11,19,29,41,55,71,89,110,135,160,180];th=np.radians(np.array(deg[:-1]+[360-d for d in deg[:0:-1]][:]));th=np.radians(np.array([d for d in deg]+[-d for d in deg[-2:0:-1]],float));n=len(th)
    #      z     w     front  back
    rows=[(.266,.024,.028,.030),(.255,.050,.057,.062),(.232,.073,.082,.088),(.205,.0845,.0945,.101),(.178,.0885,.1000,.106),(.155,.0880,.1015,.105),(.136,.0862,.1010,.101),(.121,.0845,.0990,.096),(.106,.0828,.0980,.090),(.092,.0810,.0985,.083),(.080,.0790,.1000,.077),(.070,.0765,.1010,.072),(.062,.0722,.1010,.068),(.055,.0690,.1010,.065)]
    def rg(z,w,f,b,ex=2.25):
        s,c=np.sin(th),np.cos(th);e=2/ex;x=np.sign(s)*np.abs(s)**e*w;y=-np.sign(c)*np.abs(c)**e*np.where(c>0,f,b);return np.stack([x,y,np.full(n,z)],1)
    R=[rg(*r) for r in rows]
    base=rg(.055,.0690,.1010,.065);jr=rg(0,.0620,.0950,.058,2.0);jr[:,2]=np.where(np.cos(th)>-.05,jaw(jr[:,0]),.052)
    for t in(.24,.48,.70,.88,1.): q=base*(1-t)+jr*t;q[:,1]+=0;R.append(q)
    # under the jaw to the neck
    nk=rg(0,.0445,.040,.050,2);nk[:,2]=np.where(np.cos(th)>0,.004+.028*(1-np.cos(th)),.032);R.append(jr*.45+nk*.55+np.array([0,0,-.001]));R.append(nk)
    for z,r in((-.03,.0445),(-.075,.047),(-.10,.049)): q=rg(z,r,r*.92,r*1.05,2);q[:,1]+=.006;R.append(q)
    R=np.array(R);V=R.reshape(-1,3).copy();x,y,z=V.T;fr=y<-.03
    g=lambda cx,cz,sx,sz:np.exp(-((x-cx)/sx)**2-((z-cz)/sz)**2)*fr
    egg=V.copy()
    y-=.0135*g(0,.066,.0085,.0095)+.0050*g(0,.084,.0075,.014)                      # nose
    y+=.0042*(g(.041,.106,.020,.017)+g(-.041,.106,.020,.017))                       # eye hollows
    y-=.0016*(g(.045,.074,.02,.014)+g(-.045,.074,.02,.014))+.0016*g(0,.047,.016,.006) # cheeks, lips
    y+=.0022*g(0,.031,.02,.006);y-=.0018*g(0,.012,.014,.009)
    V=np.stack([x,y,z],1);V,F=loft(V.reshape(R.shape));m=len(R)
    top=len(V);V=np.vstack([V,[0,.002,.2705]]);F=F[:-2]+[(top,(j+1)%n,j) for j in range(n)]+[tuple((m-1)*n+j for j in range(n))]
    # normals of an egg, so that the shade edge stays clean
    c=np.array([0,.004,.125]);N=(V-c)/np.array([.150,.100,.165])**2;N=nrm(N);nk=V[:,2]<.004-.0;u=nrm(V*[1,1,0]);low=sm((.02-V[:,2])/.03);N=nrm(N*(1-low[:,None])+u*low[:,None]);under=np.zeros(len(V),bool);under[(m-5)*n:(m-3)*n]=True;N[under]=nrm(N[under]*.4+np.array([0,-.2,-1.]))
    A=np.ones(len(V));A[(np.abs(V[:,0])<.03)&(V[:,1]<-.08)&(V[:,2]>.02)]=0
    isf=lambda f:all(V[i][2]>-.001 and V[i][2]<.215 and i<(m-5)*n for i in f) and np.mean([abs(np.degrees(np.arctan2(V[i][0],-V[i][1]))) for i in f])<92
    ff=[f for f in F if isf(f)];fo=[f for f in F if not isf(f)]
    # the picture ends here: no line on this border
    A[list({i for f in ff for i in f}&{i for f in fo for i in f})]=0
    uv=lambda i:faceuv(V[i]);v=V+HEAD
    def sub(fs): ids=sorted({i for f in fs for i in f});mp={i:k for k,i in enumerate(ids)};return ids,[tuple(mp[i] for i in f) for f in fs]
    # one closed part, two materials: kept as one so that no line is drawn between them
    p=part('head','skull',v,ff+fo,COL['skin'],{'Head':np.where(V[:,2]>.03,1,sm((V[:,2]+.05)/.08)),'Neck':np.where(V[:,2]>.03,0,1-sm((V[:,2]+.05)/.08))+1e-6},A,NV=N,UV=[[uv(i) for i in f] for f in ff+fo]);p['nface']=len(ff)
    for s in(1,-1): ear(s)
FW,FZ0,FH=.205,-.012,.205
def faceuv(p):
    a=np.arctan2(p[0],-(p[1]-.0));return (.5+a*.0905/FW,(p[2]-FZ0)/FH)
def ear(s):
    c=np.array([s*.0835,.010,.106]);f=nrm(np.array([s*.80,-.60,0]));b=nrm(np.array([s*.35,.93,0]));o=nrm(np.cross(Z,b)*1.);o=o if o[0]*s>0 else -o
    out=[(-.10,-1.0),(.35,-.95),(.75,-.45),(.95,.15),(.95,.65),(.55,1.0),(.0,1.0),(-.40,.70),(-.50,.10),(-.45,-.55)];P=np.array(out)*[.018,.030]
    R=[]
    for k,h in((.80,-.022),(1.,.004),(1.02,.010),(.80,.012),(.55,.005),(.30,.004)): R.append([c+b*x*k+Z*z*k+o*(h+.006*(x/.018)) for x,z in P])
    V,F=loft(np.array(R));part('head','ear',V+HEAD,F,COL['skin'],HW,S=rowedges(3,10))
# ---------------------------------------------------------------- hair
HC=np.array([0,.004,.158]);HR=np.array([.099,.112,.114])
def hull(th,ph,o=0.):
    """th: degrees round from the front to her left. ph: degrees down from the crown. o: metres above the skull"""
    t,p=np.radians(th),np.radians(ph);d=np.stack([np.sin(t)*np.sin(p),-np.cos(t)*np.sin(p),np.cos(p)],-1);n=nrm(d/HR);return HC+d*HR+n*np.asarray(o)[...,None],n
def rot(v,ax,a):
    c,s=np.cos(a),np.sin(a);return v*c+np.cross(ax,v)*s+ax*(ax@v)*(1-c)
def lock(c,w,hook=120,hl=.07,tw=.3,t=.52,K0=9,K1=7,root=.55,sway=0.,wave=.0,fork=None):
    """one big soft lock. c: places (th, ph, metres above the skull) it runs through; then a tip of length hl that turns by `hook` degrees.
    tw 0: the tip turns away from the head, 1 or -1: it turns sideways along the head, like a comma"""
    c=np.array(c,float);u=np.linspace(0,1,len(c));s=np.linspace(0,1,K0);q=np.stack([np.polyval(np.polyfit(u,c[:,k],min(2,len(c)-1)),s) for k in range(3)],1);q[:,0]+=sway*np.sin(2*np.pi*s)*np.minimum(1,s*3);q[:,2]+=wave*np.sin(2*np.pi*s-.6)*s;p,n=hull(q[:,0],q[:,1],q[:,2])
    if fork: m=5;f=[(q[m-3,0],q[m-3,1],q[m-3,2]-.012),(q[m,0]+fork[0]*.5,q[m,1],q[m,2]-.002),(q[m,0]+fork[0],q[m,1]+fork[1],q[m,2])];lock(f,w*.62,fork[2],hl*.8,-tw if len(fork)<4 else fork[3],t,6,6)   # the same lock, second tip
    p=list(p);N_=list(n);t0=nrm(p[-1]-p[-2]);n0=nrm(n[-1]-t0*(n[-1]@t0));ax=np.cross(t0,n0);g=np.radians(90*abs(tw));ax=nrm(ax*np.cos(g)+n0*np.sin(g)*np.sign(tw or 1))
    for i in range(K1): f=(i+.5)/K1;h=np.radians(hook)*f**1.35;p.append(p[-1]+nrm(rot(t0,ax,h))*hl/K1);N_.append(rot(n0,ax,h))
    p=np.array(p);N_=np.array(N_)
    for _ in range(2): p[1:-1]=.5*p[1:-1]+.25*(p[2:]+p[:-2])
    tn=nrm(np.gradient(p,axis=0));N_=nrm(N_-tn*(N_*tn).sum(1,keepdims=True));sd=np.cross(tn,N_);q=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))]);q/=q[-1]
    W_=w*np.interp(q,[0,.15,.38,.55,.70,.84,.94,1],[root,.86,1.,.90,.66,.36,.14,.03]);an=np.linspace(0,2*np.pi,7,endpoint=False)+np.pi/2
    R=[p[i]+np.outer(np.cos(an),sd[i])*W_[i]/2+np.outer(np.sin(an)*np.where(np.sin(an)>0,1.,.75),N_[i])*W_[i]*t/2 for i in range(len(p))]
    V,F=loft(R);part('head','lock',V+HEAD,F,COL['hair'],HW)
def cap():
    """the mass of hair under the locks: widest behind the ears"""
    n=24;R=[];c=np.array([0,.030,.160]);r=np.array([.119,.112,.130])
    for p in(8,24,40,55,70,84,98,112,126,140,152):
        q=np.radians(p);t=np.linspace(0,2*np.pi,n,endpoint=False);d=np.stack([np.sin(t)*np.sin(q),-np.cos(t)*np.sin(q),np.full(n,np.cos(q))],1);pt=c+d*r;low=sm((p-50)/28);pt[:,1]+=sm(-d[:,1]/.5)*low*.034;pt[:,0]*=1-.30*sm((.040-pt[:,1])/.055)*low;R.append(pt)
    V,F=loft(R);part('head','cap',V+HEAD,F,COL['hair'],HW)
def hair():
    """18 big locks. Fringe parted a little to her left"""
    cap();L=lock
    L([(9,45,-.006),(-9,62,.030),(-9,84,.018)],.046,95,.036,-.9)
    L([(0,46,-.006),(-30,61,.036),(-58,84,.034)],.062,130,.062,.35)
    L([(-34,50,-.004),(-62,66,.042),(-80,94,.042)],.074,140,.074,.3)
    L([(12,45,-.006),(23,57,.024),(29,72,.014)],.034,70,.030,.8)
    L([(16,46,-.006),(38,58,.034),(58,68,.034)],.054,135,.056,-.3)
    # sides: the width of the picture is here, tips flick out at three heights
    L([(-60,22,.018),(-78,42,.046),(-88,62,.044)],.078,165,.092,.12,sway=6,wave=.008)
    L([(-80,50,.014),(-92,76,.044),(-92,98,.044)],.084,160,.092,.10,sway=-6,wave=.009,fork=(14,16,120,.5))
    L([(-94,80,.012),(-100,106,.038),(-97,128,.032)],.074,150,.080,.15,sway=6,wave=.008)
    L([(66,24,.018),(88,42,.046),(98,60,.044)],.078,165,.092,-.12,sway=-6,wave=.008)
    L([(92,48,.014),(104,76,.044),(106,98,.044)],.084,160,.092,-.10,sway=6,wave=.009,fork=(10,16,120,-.5))
    L([(108,80,.012),(114,106,.038),(113,128,.032)],.074,150,.080,-.15,sway=-6,wave=.008)
    # back: simple on purpose until the turnaround comes
    L([(172,8,.018),(140,42,.046),(130,78,.048)],.104,140,.094,-.45,sway=9,wave=.008)
    L([(180,8,.022),(186,46,.056),(176,90,.056)],.112,145,.096,.55,sway=-9,wave=.008)
    L([(-172,8,.018),(-140,40,.046),(-128,70,.048)],.104,140,.094,.45,sway=-9,wave=.008)
    L([(152,68,.010),(152,100,.036),(150,124,.032)],.094,145,.080,.60,sway=8,wave=.007,fork=(16,8,120,-.6))
    L([(-152,68,.010),(-152,100,.036),(-150,124,.032)],.094,145,.080,-.60,sway=-8,wave=.007)
    # crown
    L([(-150,16,.014),(-70,12,.034),(-34,24,.036)],.044,150,.066,-.25);L([(130,18,.014),(74,16,.034),(42,30,.036)],.046,150,.066,.25)
def band():
    """cream cloth: over the crown, behind the ears, tied low at the back"""
    F0,_=hull(0.,38.,.0);B0,_=hull(180.,128.,.0);c=(F0+B0)/2;e=nrm(B0-F0);n=36;m=[];N=[]
    for a in np.linspace(0,2*np.pi,n,endpoint=False):
        d=-e*np.cos(a)+X*np.sin(a);back=sm((-np.cos(a)+.25)/.9);off=.022+.014*back;r=HR+off;q=(c-HC)/r;g=d/r;A_,B_,C_=g@g,2*q@g,q@q-1;s=(-B_+np.sqrt(B_*B_-4*A_*C_))/(2*A_);p=c+d*s;m.append(p);N.append(nrm((p-HC)/r**2))
    a=np.linspace(0,2*np.pi,n,endpoint=False);w=.036-.006*(1-np.cos(a))/2;V_=np.array(m);p=ribbon('band',V_+HEAD,N,w,.011,COL['band'],HW,'head',closed=True,sharp=False)
    # knot and two ends
    k=V_[n//2]+N[n//2]*.012;R=[ring(k+X*x,Y,Z,r*.8,r*.8,r,r,8,2.2) for x,r in((-.020,.008),(-.013,.017),(0,.0195),(.013,.017),(.020,.008))];V,F=loft(R);part('head','knot',V+HEAD,F,COL['band'],HW)
    for s in(-1,1):
        t=np.linspace(0,1,6);q=k+np.outer(t*s*.060,X)+np.outer(.012+.035*t,Y)+np.outer(-.050*t-.030*t*t+(.010 if s>0 else 0)*t,Z);ribbon('end',q+HEAD,[(s*.25,1,.25)]*6,np.interp(t,[0,.3,1],[.018,.032,.040]),.011,COL['band'],HW,'head')
