"""Tam's head: face, ears, neck, hair locks, headband. Local space: chin at z=0, moved by HEAD."""
import numpy as np
from shape import *
HW={'Head':1.}
def jaw(x): return np.interp(np.abs(x),[0,.009,.020,.038,.054,.066],[0,.002,.0075,.020,.034,.048])
def face():
    deg=[0,5,11,19,29,41,55,71,89,110,135,160,180];th=np.radians(np.array(deg[:-1]+[360-d for d in deg[:0:-1]][:]));th=np.radians(np.array([d for d in deg]+[-d for d in deg[-2:0:-1]],float));n=len(th)
    #      z     w     front  back
    rows=[(.266,.024,.028,.030),(.255,.050,.057,.062),(.232,.073,.086,.088),(.205,.0845,.1000,.101),(.178,.0880,.1070,.106),(.155,.0872,.1090,.105),(.136,.0852,.1085,.101),(.121,.0835,.1060,.096),(.106,.0820,.1040,.090),(.092,.0805,.1040,.083),(.080,.0792,.1050,.077),(.070,.0778,.1055,.072),(.062,.0755,.1050,.068),(.055,.0730,.1045,.065)]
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
    top=len(V);V=np.vstack([V,[0,.002,.2705]]);F=F[:-2]+[(top,(j+1)%n,j) for j in range(n)]+[tuple((m-1)*n+j for j in range(n))]
    # normals of an egg, so that the shade edge stays clean
    c=np.array([0,.004,.125]);N=(V-c)/np.array([.150,.100,.165])**2;N=nrm(N);nk=V[:,2]<.004-.0;u=nrm(V*[1,1,0]);low=sm((.02-V[:,2])/.03);N=nrm(N*(1-low[:,None])+u*low[:,None]);under=np.zeros(len(V),bool);under[(m-5)*n:(m-3)*n]=True;N[under]=nrm(N[under]*.4+np.array([0,-.2,-1.]))
    A=np.ones(len(V));A[(np.abs(V[:,0])<.03)&(V[:,1]<-.08)&(V[:,2]>.02)]=0
    isf=lambda f:all(V[i][2]>-.001 and V[i][2]<.215 and i<(m-5)*n for i in f) and max(abs(np.degrees(np.arctan2(V[i][0],-V[i][1]))) for i in f)<63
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
    c=np.array([s*.0815,.014,.103]);f=nrm(np.array([s*.80,-.60,0]));b=nrm(np.array([s*.35,.93,0]));o=nrm(np.cross(Z,b)*1.);o=o if o[0]*s>0 else -o
    out=[(-.10,-1.0),(.35,-.95),(.75,-.45),(.95,.15),(.95,.65),(.55,1.0),(.0,1.0),(-.40,.70),(-.50,.10),(-.45,-.55)];P=np.array(out)*[.016,.027]
    R=[]
    for k,h in((.80,-.022),(1.,.004),(1.02,.010),(.80,.012),(.55,.005),(.30,.004)): R.append([c+b*x*k+Z*z*k+o*(h+.006*(x/.018)) for x,z in P])
    V,F=loft(np.array(R));part('head','ear',V+HEAD,F,COL['skin'],HW,S=rowedges(3,10))
# ---------------------------------------------------------------- hair
HC=np.array([0,.004,.158]);HR=np.array([.099,.112,.114])
CC=np.array([0,.022,.155])          # the cloud of hair, measured in the turnaround
def hull(th,ph,o=0.):
    """a place on the cloud. th: degrees round from the front to her left. ph: degrees down from the crown. o: metres above it"""
    t,p=np.radians(th),np.radians(ph);d=np.stack([np.sin(t)*np.sin(p),-np.cos(t)*np.sin(p),np.cos(p)],-1);r=np.stack([np.full(d.shape[:-1],.150),np.where(d[...,1]<0,.142,.156),np.where(d[...,2]>0,.146,.158)],-1);n=nrm(d/r);return CC+d*r+n*np.asarray(o)[...,None],n
def backy(x,z,o=0.):
    """the cloud's back surface at (x, z above the chin)"""
    dz=np.asarray(z)-CC[2];return CC[1]+.156*np.sqrt(np.clip(1-(np.asarray(x)/.150)**2-(dz/np.where(dz>0,.146,.158))**2,.02,1))+o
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
    V,F=loft(R);part('head','lock',V+HEAD,F,COL['hair'],HW)
def cap():
    """the mass of hair under the locks: a cloud, widest at the ears, deep at the back"""
    n=24;R=[];t=np.arange(n)*360/n
    for p in(8,24,40,55,70,84,98,112,126,141,157):
        pt,_=hull(t,np.full(n,float(p)),-.021);f=np.cos(np.radians(t));low=sm((p-48)/26);pt[:,1]+=sm(f/.45)*low*.060-sm((p-104)/20)*sm(-f/.5)*.008;pt[:,0]*=1-.30*sm((.040-pt[:,1])/.060)*low;R.append(pt)
    V,F=loft(R);part('head','cap',V+HEAD,F,COL['hair'],HW)
def hair():
    """18 big locks, after the turnaround. Fringe parted a little to her left"""
    cap();L=lock
    L([(16,38,-.034),(0,58,-.002),(-7,80,-.002)],.054,150,.056,-.9)
    L([(0,40,-.034),(-26,58,-.010),(-44,82,-.013)],.084,110,.054,.4)
    L([(-34,44,-.034),(-63,74,-.013),(-76,103,-.017)],.080,115,.052,.4,sway=4)
    L([(18,40,-.034),(36,58,-.011),(52,80,-.013)],.074,130,.056,-.35)
    L([(38,46,-.034),(65,76,-.013),(77,104,-.017)],.078,115,.052,-.4,sway=-4)
    # sides behind the band: tips flick out at every height
    for x in(-1,1):
        L([(x*128,18,-.024),(x*108,38,-.014),(x*101,60,-.020)],.092,165,.056,x*-.3,sway=-x*5,wave=.005)
        L([(x*128,48,-.026),(x*113,72,-.010),(x*101,90,-.012)],.104,165,.062,x*-.22,sway=x*5,wave=.005,fork=(x*4,24,150,x*-.25))
        L([(x*120,90,-.030),(x*109,113,-.006),(x*102,129,-.004)],.094,150,.066,x*-.2,sway=-x*4)
        # back, over the band
        L([(x*160,12,-.022),(x*145,44,-.017),(x*131,74,-.012)],.118,135,.078,x*-.45,sway=x*6,wave=.004)
        # back, under the band: down to the scarf
        L([(x*160,96,-.034),(x*158,120,-.032),(x*157,146,-.036)],.118,70,.050,x*-.45,sway=x*4)
    L([(180,8,-.020),(184,42,-.016),(179,77,-.010)],.132,60,.050,.6,sway=-5,K0=9,K1=6)
    # crown: one large flick and a smaller one the other way
    L([(118,30,-.026),(160,22,-.014),(212,20,-.014)],.050,165,.070,.06);L([(-120,34,-.028),(-152,28,-.016),(-196,27,-.014)],.044,160,.062,-.06)
def band():
    """cream cloth: over the crown, down behind the ears, tied in a bow at the middle of the back"""
    c=np.array([(0,34,-.006),(34,40,-.005),(58,53,-.006),(77,70,-.009),(90,88,-.011),(100,104,-.024),(118,108,-.024),(136,97,-.012),(158,98,-.004),(180,104,.000)]);n=23;u=np.linspace(0,1,len(c));q=np.linspace(0,1,n)
    h=np.stack([np.interp(q,u,c[:,k]) for k in range(3)],1)
    for _ in range(2): h[1:-1]=.5*h[1:-1]+.25*(h[2:]+h[:-2])
    h=np.vstack([h,(h[-2:0:-1])*[-1,1,1]]);p,N=hull(h[:,0],h[:,1],h[:,2]);a=np.abs(h[:,0]);w=np.interp(a,[0,60,110,135,152,168,180],[.044,.043,.036,.052,.044,.024,.018])
    ribbon('band',p+HEAD,N,w,.011,COL['band'],HW,'head',closed=True,sharp=False)
    k,nn=hull(180.,104.,.010);R=[ring(k+HEAD+X*x,Y,Z,r*.8,r*.8,r*1.1,r*1.1,8,2.3) for x,r in((-.017,.008),(-.012,.0145),(0,.017),(.012,.0145),(.017,.008))];V,F=loft(R);part('head','knot',V,F,COL['band'],HW)
    for s in(-1,1):   # two short tails, pointed like leaves
        t=np.linspace(0,1,8);x=s*(.008+.042*t**.85);z=k[2]-.008-.086*t;y=backy(x,z,-.008-.012*t);y=np.maximum(y,np.interp(t,[0,1],[k[1]-.004,.072]));q=np.stack([x,y,z],1)+HEAD;ribbon('end',q,[(s*.12,1,.0)]*8,np.interp(t,[0,.2,.5,.75,.92,1],[.014,.026,.038,.034,.016,.004]),.011,COL['band'],HW,'head')
