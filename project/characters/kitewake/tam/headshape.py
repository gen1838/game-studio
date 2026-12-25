"""Tam's head: face, ears, neck, hair locks, headband. Local space: chin at z=0, moved by HEAD."""
import numpy as np
import os,sys
sys.path.insert(1,os.path.join(os.path.dirname(os.path.abspath(__file__)),".."))
from shape import *
import crewhair
HW={'Head':1.}
def jaw(x): return np.interp(np.abs(x),[0,.008,.020,.038,.054,.066],[0,.0025,.0085,.0185,.030,.043])
def face():
    deg=[0,5,11,19,29,41,55,71,89,110,135,160,180];th=np.radians(np.array(deg[:-1]+[360-d for d in deg[:0:-1]][:]));th=np.radians(np.array([d for d in deg]+[-d for d in deg[-2:0:-1]],float));n=len(th)
    #      z     w     front  back
    rows=[(.246,.024,.020,.030),(.238,.048,.040,.058),(.222,.070,.068,.082),(.201,.0835,.0945,.098),(.178,.0880,.1070,.106),(.155,.0872,.1090,.105),(.136,.0852,.1085,.101),(.121,.0835,.1060,.096),(.106,.0820,.1040,.090),(.092,.0805,.1040,.083),(.080,.0792,.1050,.077),(.070,.0778,.1055,.072),(.062,.0755,.1050,.068),(.055,.0730,.1045,.065)]
    def rg(z,w,f,b,ex=2.25):
        s,c=np.sin(th),np.cos(th);e=2/ex;x=np.sign(s)*np.abs(s)**e*w;y=-np.sign(c)*np.abs(c)**e*np.where(c>0,f,b);return np.stack([x,y,np.full(n,z)],1)
    R=[rg(*r) for r in rows]
    base=rg(.055,.0730,.1045,.065);jr=rg(0,.0655,.0985,.058,2.05);jr[:,2]=np.where(np.cos(th)>-.05,jaw(jr[:,0]),.052)
    for t in(.24,.48,.70,.88,1.): q=base*(1-t)+jr*t;q[:,1]+=0;R.append(q)
    # under the jaw to the neck
    nk=rg(0,.0445,.040,.050,2);nk[:,2]=np.where(np.cos(th)>0,.004+.028*(1-np.cos(th)),.032);R.append(jr*.45+nk*.55+np.array([0,0,-.001]));R.append(nk)
    for z,r in((-.03,.0445),(-.075,.047),(-.10,.049)): q=rg(z,r,r*.92,r*1.05,2);q[:,1]+=.006;R.append(q)
    R=np.array(R);V=R.reshape(-1,3).copy();x,y,z=V.T;fr=y<-.03
    g=lambda cx,cz,sx,sz:np.exp(-((x-cx)/sx)**2-((z-cz)/sz)**2)*fr
    egg=V.copy()
    y-=.0130*g(0,.066,.0080,.0090)+.0050*g(0,.084,.0075,.014)                      # nose
    y+=.0042*(g(.041,.106,.020,.017)+g(-.041,.106,.020,.017))                       # eye hollows
    y-=.0016*(g(.045,.074,.02,.014)+g(-.045,.074,.02,.014))+.0016*g(0,.047,.016,.006) # cheeks, lips
    y+=.0022*g(0,.031,.02,.006);y-=.0018*g(0,.012,.014,.009)
    V=np.stack([x,y,z],1);V,F=loft(V.reshape(R.shape));m=len(R)
    top=len(V);V=np.vstack([V,[0,.002,.249]]);F=F[:-2]+[(top,(j+1)%n,j) for j in range(n)]+[tuple((m-1)*n+j for j in range(n))]
    # normals of an egg, so that the shade edge stays clean
    c=np.array([0,.004,.125]);N=(V-c)/np.array([.150,.100,.165])**2;N=nrm(N);nk=V[:,2]<.004-.0;u=nrm(V*[1,1,0]);low=sm((.02-V[:,2])/.03);N=nrm(N*(1-low[:,None])+u*low[:,None]);under=np.zeros(len(V),bool);under[(m-5)*n:(m-3)*n]=True;N[under]=nrm(N[under]*.4+np.array([0,-.2,-1.]))
    A=np.ones(len(V));A[(np.abs(V[:,0])<.03)&(V[:,1]<-.08)&(V[:,2]>.02)]=0
    isf=lambda f:all(V[i][2]>-.001 and V[i][2]<.215 and i<(m-5)*n for i in f) and max(abs(np.degrees(np.arctan2(V[i][0],-V[i][1]))) for i in f)<63
    U0=V.copy();V[:,2]=np.where(V[:,2]<.100,.100-(.100-V[:,2])*np.where(V[:,2]>-.002,.93,1.),V[:,2]);V[:,2]=np.minimum(V[:,2],np.where(U0[:,2]<-.002,.004,9.))
    ff=[f for f in F if isf(f)];fo=[f for f in F if not isf(f)]
    # the picture ends here: no line on this border
    A[list({i for f in ff for i in f}&{i for f in fo for i in f})]=0
    uv=lambda i:faceuv(U0[i]);v=V+HEAD
    def sub(fs): ids=sorted({i for f in fs for i in f});mp={i:k for k,i in enumerate(ids)};return ids,[tuple(mp[i] for i in f) for f in fs]
    # one closed part, two materials: kept as one so that no line is drawn between them
    p=part('head','skull',v,ff+fo,COL['skin'],{'Head':np.where(V[:,2]>.03,1,sm((V[:,2]+.05)/.08)),'Neck':np.where(V[:,2]>.03,0,1-sm((V[:,2]+.05)/.08))+1e-6},A,NV=N,UV=[[uv(i) for i in f] for f in ff+fo]);p['nface']=len(ff)
    for s in(1,-1): ear(s)
FW,FZ0,FH=.205,-.012,.205
def faceuv(p):
    a=np.arctan2(p[0],-(p[1]-.0));return (.5+a*.0905/FW,(p[2]-FZ0)/FH)
def ear(s):
    c=np.array([s*.0770,.018,.100]);f=nrm(np.array([s*.80,-.60,0]));b=nrm(np.array([s*.35,.93,0]));o=nrm(np.cross(Z,b)*1.);o=o if o[0]*s>0 else -o
    out=[(-.10,-1.0),(.35,-.95),(.75,-.45),(.95,.15),(.95,.65),(.55,1.0),(.0,1.0),(-.40,.70),(-.50,.10),(-.45,-.55)];P=np.array(out)*[.015,.025]
    R=[]
    for k,h in((.80,-.022),(1.,.004),(1.02,.010),(.80,.012),(.55,.005),(.30,.004)): R.append([c+b*x*k+Z*z*k+o*(h+.006*(x/.018)) for x,z in P])
    V,F=loft(np.array(R));part('head','ear',V+HEAD,F,COL['skin'],HW,S=rowedges(3,10))
# ---------------------------------------------------------------- hair
HAIR2='#ab5131';HAIR3='#d87c50';HAIRD='#bd5e39'
CC=np.array([0,.022,.126]);RX,RF,RB,RT,RL=.146,.146,.150,.147,.142          # the cloud of hair, measured in the turnaround: an egg, widest at the ears
BANDW=[(0,33),(30,38),(54,50),(72,66),(86,84),(98,99)]                       # where the headband runs, front to behind the ears: th, ph
K=None
def egg(d):
    """distance from K's centre to the cloud"""
    lo,hi=np.full(len(d),.02),np.full(len(d),.30)
    for _ in range(22):
        m=(lo+hi)/2;q=K.c+d*m[:,None]-CC;f=(q[:,0]/RX)**2+(q[:,1]/np.where(q[:,1]<0,RF,RB))**2+(q[:,2]/np.where(q[:,2]>0,RT,RL))**2;lo=np.where(f<1,m,lo);hi=np.where(f<1,hi,m)
    return lo
def full(d):
    """0 before and under the headband, 1 behind it: there the hair swells out"""
    return np.maximum(sm((.825*d[:,1]+.565*d[:,2]-.024-.10)/.20),sm((np.abs(np.degrees(np.arctan2(d[:,0],-d[:,1])))-99)/13))
def grow():
    """the scalp hair on the finished skull, filled up to the cloud"""
    global K
    sk=[p for p in parts if p['name']=='skull'][-1]
    K=crewhair.Hair(sk['V']-HEAD,sk['F'],[(0,54),(24,56),(44,62),(60,74),(72,84),(84,86),(98,100),(112,124),(135,140),(180,146)],0.,centre=(0,.012,.128),dark=HAIRD,light=HAIR3,fat=lambda d:.016+(np.maximum(egg(d)-K.skin(d)-.004,.014)-.016)*full(d),edge=9)
def hull(th,ph,o=0.):
    """a place on the hair. th: degrees round from the front to her left. ph: degrees down from the crown. o: metres above it"""
    th,ph=np.broadcast_arrays(np.asarray(th,float),np.asarray(ph,float));d=K.dir(th,ph);p=K.surf(d);n=nrm((p-CC)/np.stack([np.full(len(p),RX),np.where(p[:,1]<CC[1],RF,RB),np.where(p[:,2]>CC[2],RT,RL)],1)**2);return p+n*np.broadcast_to(np.asarray(o,float),th.shape)[:,None],n
def tone(F,m,dark):
    """second tone on the under side of a lock, a light one on its bend"""
    c=[];k=max(max(f) for f in F)//m
    for f in F: q={i%m for i in f};u=np.mean([i//m for i in f])/k;c.append(COL['hair'] if len(f)!=4 else HAIR2 if len(q&set(dark))==2 and u>.2 else HAIR3 if 1 in q and (0 in q or 2 in q) and .22<u<.5 else COL['hair'])
    return c
def rot(v,ax,a):
    c,s=np.cos(a),np.sin(a);return v*c+np.cross(ax,v)*s+ax*(ax@v)*(1-c)
def lock(c,w,hook=120,hl=.07,tw=.3,t=.52,K0=8,K1=8,root=.55,sway=0.,wave=.0,fork=None):
    """one big soft lock. c: places (th, ph, metres above the skull) it runs through; then a tip of length hl that turns by `hook` degrees.
    tw 0: the tip turns away from the head, 1 or -1: it turns sideways along the head, like a comma"""
    c=np.array(c,float);u=np.linspace(0,1,len(c));s=np.linspace(0,1,K0);q=np.stack([np.polyval(np.polyfit(u,c[:,k],min(2,len(c)-1)),s) for k in range(3)],1);q[:,0]+=sway*np.sin(2*np.pi*s)*np.minimum(1,s*3);q[:,2]+=wave*np.sin(2*np.pi*s-.6)*s;p,n=hull(q[:,0],q[:,1],q[:,2])
    if fork: m=min(4,K0-1);f=[(q[m-3,0],q[m-3,1],q[m-3,2]-.012),(q[m,0]+fork[0]*.5,q[m,1]+fork[1]*.4,q[m,2]+.002),(q[m,0]+fork[0],q[m,1]+fork[1],q[m,2]+.004)];lock(f,w*.72,fork[2],hl,-tw if len(fork)<4 else fork[3],t,5,5)   # the same lock, second tip
    p=list(p);N_=list(n);t0=nrm(p[-1]-p[-2]);n0=nrm(n[-1]-t0*(n[-1]@t0));ax=np.cross(t0,n0);g=np.radians(90*abs(tw));ax=nrm(ax*np.cos(g)+n0*np.sin(g)*np.sign(tw or 1))
    for i in range(K1): f=(i+.5)/K1;h=np.radians(hook)*f**1.35;p.append(p[-1]+nrm(rot(t0,ax,h))*hl/K1);N_.append(rot(n0,ax,h))
    p=np.array(p);N_=np.array(N_)
    for _ in range(2): p[1:-1]=.5*p[1:-1]+.25*(p[2:]+p[:-2])
    tn=nrm(np.gradient(p,axis=0));N_=nrm(N_-tn*(N_*tn).sum(1,keepdims=True));sd=np.cross(tn,N_);q=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))]);q/=q[-1]
    W_=w*np.interp(q,[0,.15,.38,.55,.70,.84,.94,1],[root,.86,1.,.90,.66,.36,.14,.03]);an=np.linspace(0,2*np.pi,6,endpoint=False)+np.pi/2
    R=[p[i]+np.outer(np.cos(an),sd[i])*W_[i]/2+np.outer(np.sin(an)*np.where(np.sin(an)>0,1.,.75),N_[i])*W_[i]*t/2 for i in range(len(p))]
    V,F=loft(R);part('head','lock',V+HEAD,F,tone(F,6,(3,4,5) if hook*tw>=0 else (4,5,0)),HW,A=np.zeros(len(V)))   # no inner lines in the hair
def tip(th,ph,go,L=.066,w=.034,hook=140,lean=20,tw=0.,o=-.004,col=None):
    """a small curl on the outline. go: direction along the head, 0 down, 90 to her left. lean: degrees it stands off. hook: how far it bends away"""
    c,n=hull(np.array([float(th)]),np.array([float(ph)]),np.array([o]));c,n=c[0],n[0];r=np.radians(th);side=nrm(np.array([np.cos(r),np.sin(r),0]));side=nrm(side-n*(side@n));down=np.cross(n,side);down=-down if down[2]>0 and ph>20 else down;g,l=np.radians([go,lean])
    t=down*np.cos(g)+side*np.sin(g);ax=nrm(np.cross(t,n));t0=t*np.cos(l)+n*np.sin(l);n0=n*np.cos(l)-t*np.sin(l);k=np.radians(90*tw);bend=nrm(ax*np.cos(k)+n0*np.sin(k));m=7;p=[c-t0*.034-n*.006,c];N_=[n0,n0]
    for i in range(m-1): h=np.radians(hook)*((i+.5)/(m-1))**2.0;p.append(p[-1]+nrm(rot(t0,bend,h))*L/(m-1));N_.append(rot(n0,bend,h))
    p=np.array(p);N_=np.array(N_);tn=nrm(np.gradient(p,axis=0));N_=nrm(N_-tn*(N_*tn).sum(1,keepdims=True));sd=np.cross(tn,N_);W_=w*np.array([.9,1.,1.,.90,.72,.48,.24,.03]);an=np.linspace(0,2*np.pi,5,endpoint=False)+np.pi/2
    V,F=loft([p[i]+np.outer(np.cos(an),sd[i])*W_[i]/2+np.outer(np.sin(an),N_[i])*W_[i]*.36 for i in range(len(p))]);part('head','tip',V+HEAD,F,col or COL['hair'],HW,A=np.zeros(len(V)))
def hair():
    """after the turnaround: fringe parted a little to her left, soft curls over the temples, ears free, curl ends all round. No lock crosses the band except one curl on top"""
    grow();K.scalp(28,8);L=lock
    L([(4,40,-.016),(-3,56,.010),(-13,73,.012)],.058,140,.052,-.9,t=.40);L([(-8,41,-.016),(-28,57,.008),(-37,77,.008)],.066,100,.044,.6,t=.40);L([(-30,47,-.016),(-52,64,.006),(-61,87,.006)],.066,125,.050,.35,t=.40)
    L([(12,41,-.016),(27,54,.008),(37,68,.008)],.058,130,.044,-.6,t=.40);L([(32,47,-.016),(53,64,.006),(61,86,.006)],.064,125,.050,-.35,t=.40);L([(8,41,-.018),(12,52,.004),(17,61,.006)],.040,125,.028,-.9,K0=6,K1=5,t=.40)
    for x in(-1,1): L([(x*62,70,-.014),(x*72,88,.002),(x*75,102,.002)],.034,130,.036,x*-.35,K0=6,K1=5,t=.40)
    # behind the band: flat broad locks from the crown down to the bow
    A=K.lock
    U=[.45,.72,.92,1,1,.90,.62,.16];A([(180,18),(180,56),(181,95)],.118,.010,.004,k=9,prof=U,shine=None)
    for x,j in((-1,0),(1,4)):
        for P,w,li,c in(([(154,20),(140,52),(146,91+j)],.088,.005,-.014),([(120,26),(114,56),(121,90-j)],.080,.008,.016),([(88,30),(92,52),(106,80)],.066,.000,-.010),([(134,62),(127,86),(137,109+j)],.052,.014,.018)): A([(x*a,b) for a,b in P],w,.010,li,curl=x*c,k=8,prof=[.5,.8,.98,1,.86,.55,.08],shine=None)
    for t,ph,ln,w in((180,108,36,.060),(156,107,30,.056),(204,107,30,.056)): A([(t,ph),(t+(3 if t<180 else -3),ph+ln*.5),(t-(5 if t<180 else -5),ph+ln)],w,.008,.012,curl=.014*(1 if t>180 else -1),k=7,col=HAIRD)
    # crown: one large flick to her right, a smaller one to her left, one over the band
    L([(118,30,-.012),(160,20,-.004),(214,18,.004)],.044,165,.082,.06,t=.42);L([(-120,34,-.012),(-152,26,-.004),(-200,24,.003)],.040,160,.066,-.06,t=.42);A([(60,14),(22,16),(6,28),(-6,41)],.026,.018,.018,curl=.016,k=8)
    for x,k in((-1,0),(1,1)):
        # the outline seen from the front and from behind: th, ph, direction, length, width, hook, lean
        for th,ph,go,l,w,h,e in((114,22,0,.074,.038,140,12),(106,44,30,.078,.044,112,6),(112,60,24,.068,.040,130,8),(110,76,34,.082,.046,100,5),(116,92,22,.066,.040,130,9),(116,106,28,.078,.044,110,7),(118,119,22,.060,.038,120,14)): tip(x*(th+3*k),ph+6*k,x*go,l*(1-.08*k),w,h-12*k,e,x*-.25)
        for th,ph,go,l,w,h,e in((148,40,10,.066,.044,80,4),(142,78,16,.066,.046,88,4),(140,124,-6,.058,.042,95,6),(166,138,8,.046,.038,75,6)): tip(x*(th-5*k),ph+4*k,x*go,l,w,h,e,0,-.001,HAIRD if ph>100 else None)
def band():
    """cream cloth lying on the hair: over the crown, down behind the ears, under the side hair, a small bow low at the back"""
    c=np.array([(a,p,o) for (a,p),o in zip(BANDW,(.006,.006,.006,.006,.003,-.014))]+[(108,100,-.055),(124,96,-.030),(148,94,.012),(166,97,.014),(180,99,.014)],float);n=26;u=np.linspace(0,1,len(c));q=np.linspace(0,1,n);h=np.stack([np.interp(q,u,c[:,k]) for k in range(3)],1);h[1:-1]=.5*h[1:-1]+.25*(h[2:]+h[:-2])
    h=np.vstack([h,(h[-2:0:-1])*[-1,1,1]]);p,N=hull(*h.T);a=np.abs(h[:,0]);w=np.interp(a,[0,40,80,110,135,152,170,180],[.034,.033,.027,.020,.030,.032,.020,.014])
    ribbon('band',p+HEAD,N,w,.008,COL['band'],HW,'head',closed=True,sharp=False)
    k=hull([180.],[99.],[.019])[0][0];R=[ring(k+HEAD+X*x,Y,Z,r*.8,r*.8,r*1.1,r*1.1,8,2.3) for x,r in((-.014,.006),(-.010,.0120),(0,.0145),(.010,.0120),(.014,.006))];V,F=loft(R);part('head','knot',V,F,COL['band'],HW)
    for s in(-1,1):   # two tails, pointed like leaves: they hang from the knot and rest on the hair
        v=np.linspace(0,1,8);r=hull(180-s*(2+13*v**.85),101+32*v,np.full(8,.009))[0];x=r[:,0];z=k[2]-.008-.080*v;y=.0*(k[1]-.004)+1.*np.interp(-z,-r[:,2],r[:,1]);y[0]=k[1]-.004;q=np.stack([x,y,z],1);q[1:-1]=.5*q[1:-1]+.25*(q[2:]+q[:-2])
        ribbon('end',q+HEAD,[(-s*.12*0+x_*1.5,1,-.15) for x_ in x],np.interp(v,[0,.2,.5,.75,.92,1],[.011,.022,.033,.029,.014,.003]),.007,COL['band'],HW,'head')
