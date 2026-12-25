"""Tam's head: face, ears, neck, hair locks, headband. Local space: chin at z=0, moved by HEAD."""
import numpy as np
from shape import *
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
HC=np.array([0,.004,.158]);HR=np.array([.099,.112,.114])
CC=np.array([0,.022,.126])          # the cloud of hair, measured in the turnaround: an egg, widest at the ears
RX,RF,RB,RT,RL=.141,.146,.148,.147,.112
def hull(th,ph,o=0.):
    """a place on the cloud. th: degrees round from the front to her left. ph: degrees down from the crown. o: metres above it"""
    t,p=np.radians(th),np.radians(ph);d=np.stack([np.sin(t)*np.sin(p),-np.cos(t)*np.sin(p),np.cos(p)],-1);r=np.stack([np.full(d.shape[:-1],RX),np.where(d[...,1]<0,RF,RB),np.where(d[...,2]>0,RT,RL)],-1);n=nrm(d/r);return CC+d*r+n*np.asarray(o)[...,None],n
def backy(x,z,o=0.):
    """the cloud's back surface at (x, z above the chin)"""
    dz=np.asarray(z)-CC[2];return CC[1]+RB*np.sqrt(np.clip(1-(np.asarray(x)/RX)**2-(dz/np.where(dz>0,RT,RL))**2,.02,1))+o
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
    V,F=loft(R);part('head','lock',V+HEAD,F,COL['hair'],HW,A=np.zeros(len(V)))   # no inner lines in the hair
HAIR2='#ab5131'
BANDW=[(0,31),(34,37),(58,50),(77,67),(90,86),(100,102)]      # where the headband runs, front to behind the ears
# big masses behind the band, each like a roof tile: th, ph, turn of its length, half length, half width (radians)
MASS=[(-125,24,30,.55,.36),(60,14,-50,.50,.34),(175,34,10,.55,.40),(118,44,-15,.50,.34),(-104,52,15,.46,.32),(-146,62,12,.46,.34),(150,66,-14,.46,.34),(182,76,-6,.42,.32),(100,76,-10,.44,.30),(-118,84,8,.42,.30),(124,96,-12,.42,.30),(-98,106,10,.42,.28),(-152,108,12,.42,.32),(102,116,-8,.42,.28),(154,116,-10,.42,.32),(-126,126,8,.40,.30),(180,128,4,.40,.30),(130,134,-8,.36,.28)]
def lump(d):
    """how far the masses rise above the cloud, for directions d"""
    o=np.zeros(d.shape[0])
    for th,ph,turn,L,W in MASS:
        t,p,g=np.radians([th,ph,turn]);c=np.array([np.sin(t)*np.sin(p),-np.cos(t)*np.sin(p),np.cos(p)]);down=np.array([np.sin(t)*np.cos(p),-np.cos(t)*np.cos(p),-np.sin(p)]);side=np.array([np.cos(t),np.sin(t),0])
        q=d-c;u=(q@(down*np.cos(g)+side*np.sin(g)))/L;v=(q@(side*np.cos(g)-down*np.sin(g)))/W;o=np.maximum(o,(.75+.45*u)*np.sqrt(np.clip(1-u*u-v*v,0,1)))
    return o*.026
def cap():
    """one body of hair with big masses, behind the band; under it in front"""
    n=36;R=[];t=np.arange(n)*360/n;a=np.where(t>180,360-t,t);b=np.interp(a,*np.array(BANDW).T)
    for p in(6,16,27,38,49,60,71,82,93,104,115,126,137,148,158):
        r=np.radians(p);T_=np.radians(t);d=np.stack([np.sin(T_)*np.sin(r),-np.cos(T_)*np.sin(r),np.full(n,np.cos(r))],1);behind=np.where(a>102,1.,sm((b-p-3)/9));o=-.022+behind*(.012+lump(d));pt,_=hull(t,np.full(n,float(p)),o);f=np.cos(T_);low=sm((p-46)/22)*(1-behind);pt[:,1]+=sm((f-.22)/.40)*low*.062;pt[:,0]*=1-.18*sm((.030-pt[:,1])/.060)*low;R.append(pt)
    V,F=loft(R)
    # the second tone, as drawn: under the masses and at the nape
    C=[];d_=nrm((V-CC)/[RX,RB,RL]);l=lump(nrm(V-CC))/.026
    for f in F:
        c=V[list(f)].mean(0);C.append(HAIR2 if len(f)==4 and c[1]>.0 and (c[2]<.050+.030*l[list(f)].mean()) else COL['hair'])
    part('head','cap',V+HEAD,F,C,HW,A=np.zeros(len(V)))
def tip(th,ph,go,L=.066,w=.034,hook=140,lean=20,tw=0.,o=-.004):
    """a small curl on the outline. go: direction along the head, 0 down, 90 to her left. lean: degrees it stands off. hook: how far it bends away"""
    c,n=hull(np.array([float(th)]),np.array([float(ph)]),np.array([o]));c,n=c[0],n[0];r=np.radians(th);side=nrm(np.array([np.cos(r),np.sin(r),0]));side=nrm(side-n*(side@n));down=np.cross(n,side);down=-down if down[2]>0 and ph>20 else down;g,l=np.radians([go,lean])
    t=down*np.cos(g)+side*np.sin(g);ax=nrm(np.cross(t,n));t0=t*np.cos(l)+n*np.sin(l);n0=n*np.cos(l)-t*np.sin(l);k=np.radians(90*tw);bend=nrm(ax*np.cos(k)+n0*np.sin(k));m=7;p=[c-t0*.034-n*.006,c];N_=[n0,n0]
    for i in range(m-1): h=np.radians(hook)*((i+.5)/(m-1))**2.0;p.append(p[-1]+nrm(rot(t0,bend,h))*L/(m-1));N_.append(rot(n0,bend,h))
    p=np.array(p);N_=np.array(N_);tn=nrm(np.gradient(p,axis=0));N_=nrm(N_-tn*(N_*tn).sum(1,keepdims=True));sd=np.cross(tn,N_);W_=w*np.array([.9,1.,1.,.90,.72,.48,.24,.03]);an=np.linspace(0,2*np.pi,5,endpoint=False)+np.pi/2
    V,F=loft([p[i]+np.outer(np.cos(an),sd[i])*W_[i]/2+np.outer(np.sin(an),N_[i])*W_[i]*.36 for i in range(len(p))]);part('head','tip',V+HEAD,F,COL['hair'],HW,A=np.zeros(len(V)))
def hair():
    """after the turnaround: big masses, a fringe parted a little to her left, side curls over cheeks and ears, small curl tips all round"""
    cap();L=lock
    L([(4,30,-.024),(-3,54,.003),(-12,73,.000)],.066,135,.056,-.9)
    L([(-8,34,-.024),(-30,54,.001),(-37,75,.000)],.074,95,.042,.6)
    L([(-32,42,-.022),(-58,66,.002),(-66,93,.002)],.080,120,.052,.35)
    L([(12,34,-.024),(29,52,.001),(40,68,.001)],.066,130,.048,-.6)
    L([(36,44,-.022),(60,66,.002),(67,93,.002)],.078,120,.052,-.35)
    L([(8,34,-.026),(12,50,-.004),(17,60,-.001)],.050,120,.030,-.9,K0=6,K1=5)
    for x in(-1,1):
        L([(x*72,60,-.026),(x*64,92,-.020),(x*60,118,-.020)],.064,130,.050,x*-.35)
        L([(x*88,92,-.026),(x*82,116,-.008),(x*78,134,-.004)],.060,140,.052,x*-.3,K0=7,K1=6)
    # crown: one large flick, a smaller one the other way, one over the band
    L([(118,30,-.026),(160,20,-.012),(214,18,-.003)],.050,165,.082,.06);L([(-120,34,-.026),(-152,26,-.012),(-200,24,-.003)],.044,160,.066,-.06)
    for x,k in((-1,0),(1,1)):
        # the outline seen from the front and from behind: th, ph, direction, length, width, hook, lean
        for th,ph,go,l,w,h,e in((112,22,-20,.074,.038,150,14),(100,42,6,.078,.044,125,8),(104,62,-6,.066,.040,150,10),(97,76,8,.082,.046,110,6),(106,92,-10,.064,.040,150,12),(99,106,6,.076,.044,120,8),(110,122,-8,.060,.038,150,10)): tip(x*(th+3*k),ph+6*k,x*go,l*(1-.08*k),w,h-12*k,e)
        # the outline seen from the side; from behind they lie flat
        for th,ph,go,l,w,h,e in((152,36,10,.070,.046,75,2),(168,62,-14,.076,.050,70,0),(142,76,16,.070,.048,85,2),(140,114,-6,.062,.044,95,4),(164,132,8,.050,.042,70,4)): tip(x*(th-6*k),ph+8*k,x*go,l,w,h,e,0,-.001)
def band():
    """cream cloth lying in the hair: over the crown, down behind the ears, a small bow low at the back"""
    c=np.array([(a,p,o) for (a,p),o in zip(BANDW,(-.008,-.007,-.005,-.004,-.006,-.016))]+[(118,106,-.024),(138,99,-.004),(156,102,.009),(180,111,.008)],float);n=23;u=np.linspace(0,1,len(c));q=np.linspace(0,1,n)
    h=np.stack([np.interp(q,u,c[:,k]) for k in range(3)],1)
    for _ in range(2): h[1:-1]=.5*h[1:-1]+.25*(h[2:]+h[:-2])
    h=np.vstack([h,(h[-2:0:-1])*[-1,1,1]]);p,N=hull(h[:,0],h[:,1],h[:,2]);a=np.abs(h[:,0]);w=np.interp(a,[0,60,110,135,152,168,180],[.025,.024,.018,.030,.030,.020,.014])
    ribbon('band',p+HEAD,N,w,.009,COL['band'],HW,'head',closed=True,sharp=False)
    k,nn=hull(180.,111.,.015);R=[ring(k+HEAD+X*x,Y,Z,r*.8,r*.8,r*1.1,r*1.1,8,2.3) for x,r in((-.013,.006),(-.009,.0115),(0,.0135),(.009,.0115),(.013,.006))];V,F=loft(R);part('head','knot',V,F,COL['band'],HW)
    for s in(-1,1):   # two short tails, pointed like leaves
        t=np.linspace(0,1,8);x=s*(.006+.032*t**.85);z=k[2]-.006-.058*t;y=np.interp(t,[0,1],[k[1]-.002,k[1]-.052]);q=np.stack([x,y,z],1)+HEAD;ribbon('end',q,[(s*.12,1,.0)]*8,np.interp(t,[0,.2,.5,.75,.92,1],[.011,.020,.029,.025,.012,.004]),.010,COL['band'],HW,'head')
