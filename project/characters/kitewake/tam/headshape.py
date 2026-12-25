"""Tam's head: face, ears, neck, hair locks, headband. Local space: chin at z=0, moved by HEAD."""
import numpy as np
from shape import *
HW={'Head':1.}
def jaw(x): return np.interp(np.abs(x),[0,.012,.024,.042,.058,.068],[0,.002,.010,.027,.046,.060])
def face():
    deg=[0,5,11,19,29,41,55,71,89,110,135,160,180];th=np.radians(np.array(deg[:-1]+[360-d for d in deg[:0:-1]][:]));th=np.radians(np.array([d for d in deg]+[-d for d in deg[-2:0:-1]],float));n=len(th)
    #      z     w     front  back
    rows=[(.266,.024,.028,.030),(.255,.050,.057,.062),(.232,.073,.082,.088),(.205,.0845,.0945,.101),(.178,.0885,.1000,.106),(.155,.0880,.1015,.105),(.136,.0862,.1010,.101),(.121,.0845,.0990,.096),(.106,.0828,.0980,.090),(.092,.0810,.0985,.083),(.080,.0790,.1000,.077),(.070,.0765,.1010,.072),(.062,.0735,.1010,.068),(.055,.0705,.1010,.065)]
    def rg(z,w,f,b,ex=2.25):
        s,c=np.sin(th),np.cos(th);e=2/ex;x=np.sign(s)*np.abs(s)**e*w;y=-np.sign(c)*np.abs(c)**e*np.where(c>0,f,b);return np.stack([x,y,np.full(n,z)],1)
    R=[rg(*r) for r in rows]
    base=rg(.055,.0705,.1010,.065);jr=rg(0,.0665,.0965,.058,2.1);jr[:,2]=np.where(np.cos(th)>-.05,jaw(jr[:,0]),.052)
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
    for k,h in((.80,-.012),(1.,.004),(1.02,.010),(.80,.012),(.55,.005),(.30,.004)): R.append([c+b*x*k+Z*z*k+o*(h+.006*(x/.018)) for x,z in P])
    V,F=loft(np.array(R));part('head','ear',V+HEAD,F,COL['skin'],HW,S=rowedges(3,10))
# ---------------------------------------------------------------- hair
HC=np.array([0,.004,.158]);HR=np.array([.099,.112,.114])
def hull(th,ph,o=0.):
    """th: degrees round from the front to her left. ph: degrees down from the crown. o: metres above the skull"""
    t,p=np.radians(th),np.radians(ph);d=np.stack([np.sin(t)*np.sin(p),-np.cos(t)*np.sin(p),np.cos(p)],-1);n=nrm(d/HR);return HC+d*HR+n*np.asarray(o)[...,None],n
def rot(v,ax,a):
    c,s=np.cos(a),np.sin(a);return v*c+np.cross(ax,v)*s+ax*(ax@v)*(1-c)
def lock(a,b,w,lift=(.006,.030,.034),hook=90,hl=.055,sway=0.,sw=1.,side=0.,t=.46,k=5,kh=6,col='hair',full=(.60,1.0,1.0),tw=0.,taper=(.80,.46,.24)):
    """a,b: (th,ph) on the skull. Runs along the skull from a to b, then a hook of length hl turns outwards by `hook` degrees; side: the hook leans sideways"""
    s=np.linspace(0,1,k);th=a[0]+(b[0]-a[0])*s+sway*np.sin(2*np.pi*sw*s);ph=a[1]+(b[1]-a[1])*s
    p,n=hull(th,ph,np.interp(s,[0,.5,1],lift));p=list(p);t0=nrm(p[-1]-p[-2]);n0=nrm(n[-1]-t0*(n[-1]@t0));ax=np.cross(t0,n0);d=t0
    if tw: g=np.radians(90*abs(tw));ax=nrm(ax*np.cos(g)+n0*np.sin(g)*np.sign(tw))
    d=nrm(d+ax*side*.35);N_=[*n];n1=n0
    for i in range(kh): f=(i+.5)/kh;d=nrm(rot(t0,ax,np.radians(hook)*f**1.5)+ax*side*f);p.append(p[-1]+d*hl/kh);n1=rot(n0,ax,np.radians(hook)*f**1.25);N_.append(n1)
    p=np.array(p);N_=np.array(N_);p[1:-1]=.6*p[1:-1]+.2*(p[2:]+p[:-2]);K=len(p);tn=nrm(np.gradient(p,axis=0));N_=nrm(N_-tn*(N_*tn).sum(1,keepdims=True));sd=np.cross(tn,N_)
    q=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))]);q/=q[-1];W_=w*np.interp(q,[0,.18,.40,.55,.70,.85,1],[full[0],full[1],full[2],*taper,.02]);sec=[(-1,-.15),(-.66,.60),(0,1.),(.66,.60),(1,-.15),(0,-.8)];R=[]
    for i in range(K): R.append([p[i]+sd[i]*x*W_[i]/2+N_[i]*y*W_[i]*t/2 for x,y in sec])
    V,F=loft(R);part('head','lock',V+HEAD,F,COL[col],HW,S=[(i*6+j,(i+1)*6+j) for i in range(1,K-1) for j in(0,4)])  # drawn edges, left and right
def cap():
    n=20;R=[];c=np.array([0,.028,.163]);r=np.array([.112,.108,.128])
    for p in(8,25,42,58,74,90,106,122,138,150):
        q=np.radians(p);t=np.linspace(0,2*np.pi,n,endpoint=False);d=np.stack([np.sin(t)*np.sin(q),-np.cos(t)*np.sin(q),np.full(n,np.cos(q))],1);pt=c+d*r;fr=sm(-d[:,1]/.5)*sm((p-62)/22);pt[:,1]+=fr*.030;pt[:,0]*=1-.10*fr;R.append(pt)
    V,F=loft(R);part('head','cap',V+HEAD,F,COL['hair'],HW)
def hair():
    cap();L=lock
    # fringe, parted a little to her left; the forehead stays free
    L((10,38),(-7,74),.036,(.006,.032,.022),95,.062,-10,.9,-.9)
    L((3,40),(-30,70),.050,(.006,.036,.030),120,.066,-8,.9,.5)
    L((-20,44),(-50,82),.052,(.006,.038,.036),140,.074,-9,.9,.5)
    L((-44,50),(-68,108),.048,(.006,.036,.034),155,.078,11,.9,.4)
    L((13,38),(20,58),.030,(.006,.030,.026),70,.040,6,.9,.9)
    L((15,40),(40,60),.044,(.006,.036,.034),130,.070,7,.9,-.6)
    L((34,46),(64,78),.042,(.006,.032,.032),140,.070,8,.9,-.4)
    # behind the band: three rows of thick waves, every tip a comma that turns left and right in turn.
    # tw grows towards the back, so that the curl shows from behind as well as in the outline from the front
    big=(.82,.52,.27)
    def row(ths,a0,b0,w,lift,hook,hl,sway,out):
        for i,th in enumerate(ths):
            g=1 if i%2 else -1;bk=sm((abs(((th+180)%360)-180)-70)/70);e=(i*37%11-5)/5
            L((th,a0+3*e),(th+g*5,b0+6*e),w*(1+.07*e),(lift[0],lift[1]+out*g,lift[2]+out*g),hook+10*e,hl*(1+.12*e),g*sway,1.,0,k=6,kh=6,tw=g*(.30+.50*bk),taper=big)
    row((100,122,144,166,189,212,235,258),94,134,.060,(.010,.026,.028),150,.070,7,.004)
    row((90,114,138,163,190,217,243,268),58,100,.073,(.016,.038,.040),165,.088,9,.005)
    row((74,101,127,153,180,207,233,259,286),16,64,.080,(.020,.052,.052),165,.096,11,.006)
    # two loose curls on top
    L((-130,12),(-46,24),.036,(.020,.040,.044),165,.058,0,1.,-.7,k=4);L((60,26),(58,46),.044,(.022,.046,.048),160,.066,0,1.,-.5,k=4)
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
