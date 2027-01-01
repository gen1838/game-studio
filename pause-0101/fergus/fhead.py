"""Fergus's head as closed bodies in head space (chin z=0): skull with the face picture, ears, beard, hair, loose locks, spectacles, pencil, plait, hood. head() -> list of dicts: name, V, F, C, NV, UV, nface
Traced on the drawings: edges of the beard, hair line, loose locks, spectacles, pencil, plait, opening of the hood. Places that are drawn on both sides of the face give their depth by themselves: he is taken as even (pair()).
Own reading (no drawing shows it): his right side behind the hood's edge, everything from behind."""
import os,numpy as np,fform as B,fface as FP,headform as HF
nrm=B.nrm;I=np.interp;sm=HF.sm
SKIN='#e4ba96';HAIR='#9a9591';DARK='#6b6663';LIGHT='#c6c1bb';BEARD='#aea9a2';BEARDD='#86817c';BEARDL='#cbc6bf';INK='#3a332e';EARD='#b67e62';BRASS='#a98a4c';BRASSD='#7a6234';RED='#a8413f';REDD='#7d2f31';WOOD='#ddb781';GREEN='#75784f';GREEND='#54583a';GREENL='#8f9165';INSIDE='#343829';TIE='#5d3b2a'
def ellip(V): return nrm((V-[0,.004,.140])/np.array([.120,.110,.170])**2)
def softn(V): return nrm((V-[0,.010,.160])/np.array([.120,.118,.135])**2)
def skull():
    h=B.FACE;V,F=h.build();k_=0*V[:,2];V=V.copy();V[:,:2]*=(1-.11*k_)[:,None];V[:,2]-=.005*k_;n=h.nring;m=(len(V)-1)//n;row=np.minimum(np.arange(len(V))//n,m);k0=5;E=ellip(V);N=nrm(E*.74+h.N*.26);u=nrm(V*[1,1,0]);N[row<k0]=nrm(np.where((row[row<k0]==k0-1)[:,None],h.N[row<k0]*.4+[0,-.2,-1.],u[row<k0]));N[row==k0]=nrm(E[row==k0]*.6+h.N[row==k0]*.4)
    P0=V.copy();r0=h.rL
    for r in range(r0+1,r0+6): q=V[r*n:(r+1)*n];f=np.arange(n);f=f[(f<h.nc)|(f>n-h.nc)];P0[r*n+f,1]=h.Y(q[f,0],q[f,2])
    ang=np.abs(np.degrees(np.arctan2(P0[:,0],-P0[:,1])));isf=lambda f:len(f)==4 and all(k0<=row[i]<m and V[i][2]<.268 and ang[i]<64 for i in f);ff=[f for f in F if isf(f)];fo=[f for f in F if not isf(f)]
    return dict(name='skull',V=V,F=ff+fo,C=[SKIN]*len(F),NV=N,UV=[[FP.faceuv(P0[i]) for i in f] for f in ff+fo],nface=len(ff),A=(row<k0-2)*1.)
def curve3(p,n):
    p=np.asarray(p,float);q=np.vstack([2*p[0]-p[1],p,2*p[-1]-p[-2]]);o=[]
    for i in range(1,len(q)-2): t=np.linspace(0,1,12,endpoint=False)[:,None];a,b,c,d=q[i-1:i+3];o.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t**2+(3*b-a-3*c+d)*t**3))
    o=np.vstack(o+[p[-1:]]);s=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(o,axis=0),axis=1))]);k=np.linspace(0,1,n);return np.stack([I(k*s[-1],s,o[:,j]) for j in range(p.shape[1])],1)
def turnout(V,F):
    """faces outward: positive volume"""
    v=sum(np.dot(V[f[0]],np.cross(V[f[i]],V[f[i+1]])) for f in F for i in range(1,len(f)-1));return F if v>0 else [f[::-1] for f in F]
def strike(Q,parts):
    """the first place of the hair on the line of sight of every picture place"""
    O=B.ray(Q)-B.VIEW*.6;A,E1,E2=[],[],[]
    for p in parts:
        for f in p['F']:
            for i in range(1,len(f)-1): a,b,c=p['V'][[f[0],f[i],f[i+1]]];A.append(a);E1.append(b-a);E2.append(c-a)
    A,E1,E2=map(np.array,(A,E1,E2));h=np.cross(B.VIEW,E2);d=(E1*h).sum(1);d=np.where(np.abs(d)<1e-14,1e-14,d);o=[]
    for q in O: s=q-A;u=(s*h).sum(1)/d;c=np.cross(s,E1);v=(c@B.VIEW)/d;t=(E2*c).sum(1)/d;k=(u>=0)&(v>=0)&(u+v<=1);o.append(t[k].min() if k.any() else np.nan)
    return O,np.array(o)

def onskin(th,z,g=.0012):
    d=np.stack([np.sin(np.radians(th)),-np.cos(np.radians(th)),0*np.asarray(th,float)],-1);z=np.asarray(z,float);lo,hi=np.zeros(len(d)),np.zeros(len(d))+.2;A=np.stack([0*z,0*z+.004,z],-1)
    for _ in range(22): m=(lo+hi)/2;i=B.inhead(A+d*m[:,None],g);lo=np.where(i,m,lo);hi=np.where(i,hi,m)
    return A+d*lo[:,None]
def decals(L,parts,col,name,lift,V=None,F=None,taper=(.05,.7,1.,.7,.05)):
    V,F=[],[]
    for p,w in L:
        q=curve3(np.array(p,float),max(6,int(len(p)*2.4)));t=nrm(np.gradient(q,axis=0));n=np.stack([-t[:,1],t[:,0]],1);k=np.linspace(0,1,len(q));ww=w*(.72 if name=='glint' else .62)*I(k,np.linspace(0,1,len(taper)),taper);m=len(q);X=np.concatenate([q+n*ww[:,None],q-n*ww[:,None]]);O,d=strike(X,parts);a,b=d[:m],d[m:];c=np.fmin(a,b);ok=~np.isnan(c)
        if ok.sum()<3: continue
        j=np.arange(m);c=I(j,j[ok],c[ok])
        for _ in range(3): c=np.minimum(c,np.convolve(np.pad(c,1,'edge'),[.25,.5,.25],'valid'))
        dd=np.concatenate([np.where(np.isnan(a),c,np.minimum(a,c+.004)),np.where(np.isnan(b),c,np.minimum(b,c+.004))]);Pp=O+B.VIEW*(dd-lift)[:,None];o=len(V);V+=[*Pp];F+=[(o+i,o+i+1,o+m+i+1,o+m+i) for i in range(m-1) if max(abs(dd[i+1]-dd[i]),abs(dd[m+i+1]-dd[m+i]))<.004+2.6*np.hypot(*(q[i+1]-q[i]))/B.s_ and ok[i] and ok[i+1]]
    V=np.array(V);F=[f if np.cross(V[f[1]]-V[f[0]],V[f[2]]-V[f[0]])@B.VIEW<0 else f[::-1] for f in F];return dict(name=name,V=V,F=F,C=[col]*len(F),NV=softn(V))
def hit(q,test,far=.25,n=700):
    """where the line of sight of a picture place first meets a body"""
    O=B.ray(np.asarray(q,float));t=np.linspace(-far,far,n);m=test(O[:,None]+B.VIEW*t[None,:,None]);k=m.argmax(1);ok=m.any(1);hi=t[k];lo=t[np.maximum(k-1,0)]
    for _ in range(16): c=(lo+hi)/2;i=test(O+B.VIEW*c[:,None]);hi=np.where(i,c,hi);lo=np.where(i,lo,c)
    return O+B.VIEW*hi[:,None],ok
def at(q,y):
    """the place on the line of sight with this depth y"""
    O=B.ray(np.atleast_2d(np.asarray(q,float)));return O+B.VIEW*((np.asarray(y,float)-O[:,1])/B.VIEW[1])[:,None]
UX=B.ROWU[0],B.ROWV[0]
def pair(near,far,n=60):
    """two drawn lines, the same edge on his left and on his right: every place of the near one with its partner gives the place in space (x, y, z)"""
    a,b=curve3(np.array(near,float),n),curve3(np.array(far,float),400);d=np.array(UX)/np.hypot(*UX);m=np.array([-d[1],d[0]]);A=np.stack([B.ROWU[1:],B.ROWV[1:]]);o=[]
    for i,p in enumerate(a):
        h=(b-p)@m;w=np.abs(h)+.12*np.abs(np.linspace(0,1,400)-i/(n-1))*100;j=w.argmin();q=b[j];x=((p-q)@d)/np.hypot(*UX)/2;c=(p+q)/2-[B.u0,B.v0];y,z=np.linalg.solve(A,c);o.append([x,y,z])
    return np.array(o)
def tube(P,r,k=6,up=None,name='x',C='#ffffff',closed=False,flat=1.):
    P=np.asarray(P,float);n=len(P);r=np.broadcast_to(r,n);T=nrm(np.roll(P,-1,0)-np.roll(P,1,0)) if closed else nrm(np.gradient(P,axis=0));u=np.array(up if up is not None else [0,0,1.]);u=np.broadcast_to(u,P.shape);u=nrm(u-T*(u*T).sum(1,keepdims=True));w=np.cross(T,u);a=np.arange(k)*2*np.pi/k
    V=np.concatenate([P[i]+r[i]*(np.cos(a)[:,None]*u[i]*flat+np.sin(a)[:,None]*w[i]) for i in range(n)]);F=[(i*k+j,i*k+(j+1)%k,((i+1)%n)*k+(j+1)%k,((i+1)%n)*k+j) for i in range(n if closed else n-1) for j in range(k)]
    if not closed: F+=[tuple(range(k))[::-1],tuple((n-1)*k+j for j in range(k))]
    return dict(name=name,V=V,F=turnout(V,F),C=[C]*len(F),NV=None)
def ears():
    h=B.FACE;o=[]
    for s in(1,-1): v,f,t=HF.ear(h,s);r_=np.arange(len(v))//14;v=v.copy();v[:,0]+=s*I(r_,[4,8],[0,.0120]);o.append(dict(name='ear',V=v,F=turnout(v,f),C=[SKIN if i==len(f)-1 or i//14<5 else '#cf9f7e' if i//14<6 else EARD if i//14<8 else '#94604a' for i in range(len(f))],NV=None))
    return o
# ---------------------------------------------------------------- the beard: one shell from ear to ear, in tufts
BU=[(772,640),(770,700),(765,760),(757,810),(742,860),(728,900),(706,945),(688,985),(660,1020),(632,1050),(600,1075),(560,1095),(530,1100),(505,1075),(488,1054),(470,1050),(450,1054),(436,1080),(420,1100)]
BL=[(806,690),(808,760),(812,830),(816,900),(810,960),(796,1010),(770,1050),(735,1085),(700,1120),(655,1160),(610,1195),(560,1222),(510,1240),(462,1256)]
def beard():
    c=np.array([0,.004,0]);jaw=lambda z:np.maximum(z,.010)
    def shell(P): Q=P.copy();z=P[...,2];Q[...,2]=jaw(z);k=1+np.clip(-z,0,.06)*3.2;Q[...,:2]=(P[...,:2]-c[:2])*k[...,None]+c[:2];return B.inhead(Q,.0085)&(z>-.06)
    U,_=hit(BU,lambda P:B.inhead(P,.001));D,ok=hit(BL,shell);D=D[ok];an=lambda P:np.degrees(np.arctan2(P[:,0],-(P[:,1]-.004)))
    n=36;t=np.linspace(0,1,n+1);ua,uz=an(U),U[:,2];da,dz=an(D),D[:,2];i=np.argsort(ua);j=np.argsort(da);top=ua.max()+4;A=np.linspace(0,top,n+1);zu=I(A,ua[i],uz[i]);zl=I(A,da[j],dz[j]);zl=zl-.021*np.exp(-(A/17)**2)+.005*np.exp(-((A-48)/16)**2);zl=np.minimum(zl,zu-.012);beard.t=(A,zu,zl)
    te=np.where(np.arange(n+1)%2==0,1.,-1.);zu=zu+te*.0024*sm((A-6)/8);zl=zl-te*.0034*(1-.4*(A>70))*np.random.default_rng(8).uniform(.25,2.,n+1);rows=[]
    def rad(a,z,g):
        d=np.stack([np.sin(np.radians(a)),-np.cos(np.radians(a)),0*a],-1);P=onskin(a,jaw(z),0.);r=np.hypot(P[:,0],P[:,1]-.004)+g;r=r/(1+np.clip(-z,0,.06)*3.2);Q=c+d*r[:,None];Q[:,2]=z;return Q
    for f,g in((0,.0006),(.10,.0042),(.28,.0074),(.55,.0092),(.80,.0088),(1.,.0030)): rows.append(rad(A,zu*(1-f)+zl*f+(-te*.0024*sm((A-6)/8)*(0 if f==0 else 1) if f<.3 else 0),g+te*.0009*(0<f<1)))
    for f,g in((.86,-.004),(.62,-.013)): z=zu*(1-f)+zl*f;rows.append(rad(A,z,g))
    R=np.array(rows);Rf=np.concatenate([(R*[-1,1,1])[:,:0:-1],R],1);m,k=Rf.shape[:2];V=Rf.reshape(-1,3);F=[(r*k+q,r*k+q+1,((r+1)%m)*k+q+1,((r+1)%m)*k+q) for r in range(m) for q in range(k-1)]+[tuple(r*k for r in range(m)),tuple(r*k+k-1 for r in range(m))[::-1]];C=[]
    for r in range(m):
        for q in range(k-1): C.append(BEARDD if r>=4 else BEARD)
    F=turnout(V,F);o=[dict(name='beard',V=V,F=F,C=C+[BEARDD]*2,NV=nrm(softn(V)*.6+nrm((V-c)*[1,1,.0])*.4+[0,0,.0]))]
    # strokes along the hair, light and dark; open, without ink of their own
    G=[];GF=[];GC=[];rng=np.random.default_rng(3)
    for s in(1,-1):
        for q in range(1 if s>0 else 2,n,1):
            a,b=[(.10,.62),(.30,.92),(.18,.80),(.42,.97)][q%4];w,col=((.0030,BEARDL),(.0011,INK),(.0036,BEARDL),(.0010,INK))[(q*3+(s<0))%4];x=np.linspace(a,b,5);l=R[:6,q]*[s,1,1];kk=[0,.10,.28,.55,.80,1.];P=np.stack([I(x,kk,l[:,d]) for d in range(3)],1);N=nrm((P-c)*[1,1,.35]);P=P+N*.0011;T=nrm(np.gradient(P,axis=0));S_=np.cross(T,N);W=w/2*I(np.linspace(0,1,5),[0,.3,.7,1],[.1,1,.8,.05]);o_=len(G);G+=[*(P+S_*W[:,None]),*(P-S_*W[:,None])]
            for i_ in range(4): f=(o_+i_,o_+i_+1,o_+6+i_,o_+5+i_);g=np.cross(G[f[1]]-G[f[0]],G[f[2]]-G[f[0]]);GF.append(f if g@N[i_]>0 else f[::-1]);GC.append(col)
    G=np.array(G);o.append(dict(name='glint',V=G,F=GF,C=GC,NV=softn(G)));return o
# ---------------------------------------------------------------- hair: a cap close to the head, its front edge as drawn; behind it lies in the hood
HN=[(395,384),(412,376),(430,352),(455,340),(500,336),(545,344),(590,360),(640,392),(688,430),(712,470),(735,520),(752,570),(764,620),(772,660)]
HF_=[(395,384),(370,380),(340,372),(318,366),(300,376),(280,400),(255,430),(238,480),(226,540),(216,600)]
def cap():
    a,_=hit(HN,lambda P:B.inhead(P,.001));b,ok=hit(HF_,lambda P:B.inhead(P,.001));b=b[ok];z0=a[-1,2];th=np.linspace(np.degrees(np.arctan2(a[-1,0],-(a[-1,1]-.004)))+6,180,9);r=onskin(th,I(th,[80,110,180],[z0,.085,.045]));L=np.concatenate([a,r,(r[:-1]*[-1,1,1])[::-1],(a[a[:,2]<b[-1,2]-.006]*[-1,1,1])[::-1],b[:0:-1]]);P=[]
    for p,q in zip(L,np.roll(L,-1,0)): k=max(1,int(np.ceil(np.linalg.norm(q-p)/.016)));P+=[p+(q-p)*i/k for i in range(k)]
    P=np.array(P);n=len(P);C0=np.array([0,.004,.150]);D=nrm(P-C0);top=nrm(np.array([0,.30,.95]));w=np.arccos(np.clip(D@top,-1,1))[:,None];rows=[C0+(P-C0)*.95]
    for s in(0,.06,.16,.32,.52,.74,.92):
        d=nrm((np.sin((1-s)*w)*D+np.sin(s*w)*top)/np.sin(w));lo,hi=np.zeros(n)+.02,np.zeros(n)+.2
        for _ in range(18): m=(lo+hi)/2;i=B.inhead(C0+d*m[:,None],.0);lo=np.where(i,m,lo);hi=np.where(i,hi,m)
        rows.append(C0+d*(lo+.0010+.0085*sm(s/.16)*(1-.85*sm((s-.16)/.2))*(1+.25*np.sin(np.arange(n)*1.9))[:,None][:,0])[:,None])
    R=np.array(rows);m=len(R);V=np.vstack([R.reshape(-1,3),R[-1].mean(0),C0]);F=[(r_*n+c,r_*n+(c+1)%n,(r_+1)*n+(c+1)%n,(r_+1)*n+c) for r_ in range(m-1) for c in range(n)];C=[DARK if (c*5)%7<2 or r_==0 else '#8d8982' for r_ in range(m-1) for c in range(n)]
    for c in range(n): F+=[((m-1)*n+c,(m-1)*n+(c+1)%n,m*n),((c+1)%n,c,m*n+1)];C+=['#8d8982',DARK]
    return dict(name='mass',V=V,F=turnout(V,F),C=C,NV=softn(V))
def wisp(p,w,depth,col=HAIR,n=None,flat=.45):
    p=np.array(p,float);n=n or len(p)*2;q=curve3(p,n);k=np.linspace(0,1,n);P=at(q,I(k,np.linspace(0,1,len(depth)),depth));ww=I(k,np.linspace(0,1,len(w)),w)/B.s_/2;t=nrm(np.gradient(P,axis=0));s=nrm(np.cross(t,B.VIEW));u=np.cross(s,t);R=[[P[i]+s[i]*ww[i]*c+u[i]*ww[i]*flat*d for c,d in((1,0),(.45,.9),(-.45,.9),(-1,0),(-.45,-.9),(.45,-.9))] for i in range(n-1)]
    V=np.vstack([np.array(R).reshape(-1,3),P[-1]]);m=6;F=[(i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j) for i in range(n-2) for j in range(m)]+[((n-2)*m+j,(n-2)*m+(j+1)%m,(n-1)*m) for j in range(m)]+[tuple(range(m))[::-1]];cc=[];o=[]
    return dict(name='wisp',V=V,F=turnout(V,F),C=[col]*len(F),NV=None)
WISPS=[([(330,350),(285,368),(240,400),(200,440),(160,475),(115,497),(75,500),(45,494)],[16,34,44,42,30,20,11,0],[-.098,-.104,-.106,-.108,-.110,-.112,-.113,-.114],HAIR),
 ([(280,384),(235,430),(200,480),(178,530),(166,580),(170,620),(180,652)],[14,30,34,32,26,16,0],[-.094,-.095,-.092,-.088,-.084,-.080,-.078],'#938f88'),
 ([(262,400),(238,470),(224,540),(214,600),(206,640)],[10,20,20,15,0],[-.080,-.073,-.066,-.060,-.054],DARK),
 ([(352,352),(318,358),(290,385),(276,430),(276,480),(284,530),(294,576)],[10,24,27,24,19,12,0],[-.112,-.117,-.121,-.123,-.123,-.122,-.121],LIGHT),
 ([(500,346),(540,352),(566,385),(580,430),(580,475),(570,515),(553,545)],[8,22,25,25,21,12,0],[-.100,-.107,-.109,-.111,-.112,-.112,-.111],LIGHT)]
# ---------------------------------------------------------------- spectacles
def glasses():
    n,f=np.array([(536.,779.)]),np.array([(292.,790.)]);e=[]
    for y in np.linspace(-.150,-.090,121): a,b=at(n,y)[0],at(f,y)[0];e.append((abs(a[0]+b[0]),y,a,b))
    m=min(e,key=lambda q:q[0]);glasses.fit=m;c=(m[2]+m[3]*[-1,1,1])/2;o=[];ax=nrm(np.array([.10,-1.,-.10]));u=nrm(np.cross(ax,[0,0,1.]));w=np.cross(ax,u);t=np.arange(20)*2*np.pi/20;r=.0216
    for s in(1,-1):
        M=np.array([s,1,1.]);R=(c+r*(np.cos(t)[:,None]*u+np.sin(t)[:,None]*w))*M;o.append(tube(R,.0022,4,ax*M,'rim',BRASS,True))
        # the glass: only its light, as drawn; the face behind it stays clear
        G=[];F=[]
        for a,b,h in():
            d=np.array([.62,.78]);k=np.array([-d[1],d[0]]);p0=k*(a*r*1.0);l=np.sqrt(max((.86*r)**2-(a*r)**2,1e-9))*b*1.5;X=[p0-d*l-k*h/2,p0+d*l-k*h/2,p0+d*l+k*h/2,p0-d*l+k*h/2];i=len(G);G+=[(c+ax*.0006+q[0]*u+q[1]*w)*M for q in X];q=(i,i+1,i+2,i+3);g=np.cross(G[i+1]-G[i],G[i+2]-G[i]);F.append(q if g@(ax*M)>0 else q[::-1])
        e=np.radians(np.linspace(28,112,5));e=e if (u[0]>0) else np.pi-e;k=np.array([.55,.80,.86,.80,.55])
        for v,g_ in zip(e,(.0,.16,.22,.16,.0)):
            for q in(.90,.90-g_): G.append((c+ax*.0006+r*q*(np.cos(v)*u+np.sin(v)*w*(1 if w[2]>0 else -1)))*M)
        for i in range(4): q=(2*i,2*i+1,2*i+3,2*i+2);g=np.cross(G[q[1]]-G[q[0]],G[q[2]]-G[q[0]])+np.cross(G[q[2]]-G[q[0]],G[q[3]]-G[q[0]]);F.append(q if g@(ax*M)>0 else q[::-1])
        o.append(dict(name='glint',V=np.array(G),F=F,C=['#f7e6d4']*len(F),NV=np.tile(ax*M,(len(G),1))))
    inn=c-u*r*np.sign(u[0]);z=c[2];e_=np.array([c[0]-r,c[1],z+.006]);t=np.linspace(-1,1,9);o.append(tube(np.stack([t*e_[0],e_[1]-.0045*(1-t**2),e_[2]+.0075*(1-t**2)],1),.0020,4,[0,-1,0],'rim',BRASS))
    ear=np.array([.0925,.004,.137]);h=np.array([c[0]+r,c[1]+.001,z+.004])
    for s in(1,-1):
        k=np.array([[0,0,0],[.006,.004,0],[.0,0,0]]);q=np.array([h,h+[.0065,.003,-.001],h+[.0105,.010,.001],h*.45+ear*.55+[.010,.0,.0],ear,ear+[.000,.016,-.006]]);o.append(tube(q*[s,1,1],[.0021,.0026,.0022,.0017,.0017,.0014],4,None,'rim',BRASS))
    return o
def pencil():
    a,b=at([(690,484)],-.080)[0],at([(1068,698)],-.004)[0];pencil.p=(a,b);d=nrm(b-a);L=np.linalg.norm(b-a);r=.0052;o=[]
    P=lambda *s:np.array([a+d*q for q in s]);cone=tube(P(0,.018,.034),[.0006,.0022,r],6,None,'pencil',WOOD);n=len(cone['F'])-2;cone['C']=[('#3b2422' if i<6 else WOOD) for i in range(n)]+['#3b2422',WOOD];o.append(cone);s=tube(P(.0335,L-.012),r,6,None,'pencil',RED);s['C']=[RED,REDD,RED,RED,REDD,RED,REDD,REDD];o.append(s);o.append(tube(P(L-.013,L),r*1.04,6,None,'pencil','#c98a5c'));return o
# ---------------------------------------------------------------- the plait, lobe by lobe as drawn: middle, half width, depth
PL=[(890,690),(925,760),(940,830),(938,900),(930,970),(915,1040),(900,1110),(885,1180),(873,1250),(862,1320),(850,1390),(838,1460),(822,1540)]
PW=[70,110,160,182,186,180,168,152,138,124,112,98,60]
PY=[.040,.032,.034,.024,.008,-.010,-.026,-.042,-.058,-.072,-.084,-.094,-.102]
def plait():
    q=curve3(np.array(PL,float),60);k=np.linspace(0,1,60);P=at(q,I(k,np.linspace(0,1,len(PY)),PY));w=I(k,np.linspace(0,1,len(PW)),PW)/B.s_;T=nrm(np.gradient(P,axis=0));S=nrm(np.cross(T,B.VIEW));U=np.cross(S,T);U=U if (U@B.VIEW).mean()<0 else -U;o=[];plait.P=P
    o.append(tube(P[[*range(0,56,4),59]],np.append(w[:56:4]*.30,w[59]*.46),6,None,'braid',DARK));G=[];GF=[];GC=[]
    m=17;step=52/m
    for i in range(m):      # strands cross from the outside to the middle, left and right in turn
        s=1 if i%2 else -1;c=3+i*step;f=lambda x:np.stack([I(np.clip(x,0,59),range(60),A) for A in P.T],1);g=lambda A,x:nrm(np.stack([I(np.clip(x,0,59),range(60),a) for a in A.T],1));L=np.linspace(0,1,5);x=c+(L-.42)*step*3.0;ww=I(x,range(60),w);off=s*(.62-.95*L**1.4);C=f(x)+g(S,x)*(off*ww*.52)[:,None]+g(U,x)*((.16+.34*np.sin(np.pi*np.clip(L*1.0,0,1)))*ww*.55)[:,None]
        r=ww*np.array([.10,.30,.33,.26,.05]);b=tube(C,r,6,g(U,x),'braid',HAIR,flat=.78);b['C']=[HAIR if (j%6) in(0,5) else '#aeaaa5' if (j%6)==(1 if s>0 else 4) else DARK if (j%6) in(2,3) else HAIR for j in range(24)]+[DARK,DARK];o.append(b)
        t=nrm(np.gradient(C,axis=0));N=g(U,x);h=np.cross(t,N)
        for off2,wd,col in((-.25,.30,LIGHT),(.30,.09,INK)):
            c2=C[1:5]+N[1:5]*(r[1:5]*.80)[:,None]+h[1:5]*(r[1:5]*off2)[:,None];W=(r[1:5]*wd)*np.array([.2,1,1,.1]);i0=len(G);G+=[*(c2+h[1:5]*W[:,None]),*(c2-h[1:5]*W[:,None])]
            for j in range(3): q_=(i0+j,i0+j+1,i0+5+j,i0+4+j);v=np.cross(G[q_[1]]-G[q_[0]],G[q_[2]]-G[q_[0]]);GF.append(q_ if v@N[j+1]>0 else q_[::-1]);GC.append(col)
    e=P[-1];d=T[-1];r=w[-1]*.5
    for j in range(4): a=e+d*(.0022+.0046*j);o.append(tube(np.array([a-d*.0021,a,a+d*.0021]),[r*1.0,r*1.18,r*1.0],8,U[-1],'tie',TIE))
    e=e+d*.020;Q=at([(812,1625),(806,1680),(800,1740),(797,1800),(803,1862)],[-.106,-.110,-.112,-.113,-.113]);Q=np.vstack([e[None]-d*.004,Q]);t=tube(curve3(Q,9),np.array([44,62,84,92,90,78,56,28,3])/2/B.s_*1.25,6,U[-1],'braid','#aeaaa5',flat=.62);o.append(t);plait.tail=Q
    for a_,col in((-.45,INK),(.05,INK),(.5,LIGHT)):      # the tuft: three strokes, so that it reads as hair
        p=curve3(Q,9)[[2,4,7]];h=nrm(np.cross(nrm(np.gradient(p,axis=0)),U[-1]));R_=np.array([84,90,28])/2/B.s_*1.25;N=U[-1];i0=len(G);z_=p+h*(R_*a_*.9)[:,None]+N*(R_*.62+.0012)[:,None];W=h*(np.array([.0004,.0011,.0003])*(1 if col==INK else 2.2))[:,None];G+=[*(z_+W),*(z_-W)]
        for j in range(2): q_=(i0+j,i0+j+1,i0+4+j,i0+3+j);v=np.cross(G[q_[1]]-G[q_[0]],G[q_[2]]-G[q_[0]]);GF.append(q_ if v@N>0 else q_[::-1]);GC.append(col)
    G=np.array(G);o.append(dict(name='glint',V=G,F=GF,C=GC,NV=None));return o
# ---------------------------------------------------------------- the hood
HO_N=[(395,272),(430,281),(500,315),(570,352),(640,390),(700,425),(755,464),(800,505),(850,560),(900,612),(940,668),(972,722),(1012,795),(1055,865),(1083,920),(1085,960),(1068,1010),(1030,1060),(985,1110),(900,1190),(820,1260),(720,1322),(650,1370),(605,1418)]
# the edge of the opening in space, from pair(HO_N,HO_F) and evened out: from the top to the clasp, his left half
HE=np.array([(0,-.112,.268),(.022,-.119,.266),(.044,-.121,.260),(.061,-.117,.249),(.073,-.107,.236),(.084,-.092,.221),(.095,-.075,.206),(.105,-.060,.190),(.114,-.047,.171),(.123,-.036,.152),(.132,-.027,.133),(.140,-.021,.112),(.148,-.016,.091),(.155,-.011,.071),(.160,-.005,.050),(.158,.001,.030),(.146,.005,.008),(.124,.007,-.010),(.101,.008,-.026),(.077,.007,-.042),(.056,.003,-.056),(.036,-.006,-.068),(.018,-.022,-.080),(.004,-.040,-.090)])
HP=np.array([(0,-.112,.268),(0,-.075,.290),(0,-.02,.303),(0,.045,.311),(0,.095,.302),(0,.138,.272),(0,.163,.222),(0,.173,.165),(0,.173,.110),(0,.168,.062),(0,.162,.028),(0,.160,.006)])
HE[17:,0]+=.010;HE[17:,1]-=np.linspace(.012,.0,7);HE[:,:2]+=np.array([.005,.024])*np.interp(np.arange(24),[3,8,14,17],[0,1,1,0])[:,None]
HNK=np.array([(.004,-.040,-.090),(.062,-.018,-.082),(.098,.010,-.070),(.114,.048,-.056),(.112,.095,-.036),(.085,.132,-.012),(.045,.153,.002),(0,.160,.006)])
def along(P,t):
    q=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))];q/=q[-1];Q=curve3(P,len(P)*8);w=np.r_[0,np.cumsum(np.linalg.norm(np.diff(Q,axis=0),axis=1))];w/=w[-1];return np.stack([I(t,w,Q[:,k]) for k in range(3)],-1)
def hoodat(s,t):
    """his left half of the hood. s: 0 the top .. 1 the clasp, t: 0 the edge of the opening .. 1 the middle of the back"""
    s,t=np.broadcast_arrays(np.asarray(s,float),np.asarray(t,float));E,P=along(HE,s),along(HP,s);L=np.linalg.norm(P-E,axis=-1)[...,None];up=np.clip(1-s*2.6,0,1)[...,None];m0=nrm(np.array([.02,1,-.05])+up*np.array([.75,-.35,.72]))*L*(1.05-.25*up);m1=np.array([-1.,0,0])*L*(.98-.0*up);q=t[...,None];H=lambda E,P,m0,m1:(2*q**3-3*q**2+1)*E+(q**3-2*q**2+q)*m0+(3*q**2-2*q**3)*P+(q**3-q**2)*m1
    X=H(E,P,m0,m1);E1,P1=along(HE,np.ones_like(s)),along(HP,np.ones_like(s));L1=np.linalg.norm(P1-E1,axis=-1)[...,None];X1=H(E1,P1,np.array([.10,1,-.05])/np.linalg.norm([.10,1,-.05])*L1*1.05,np.array([-1.,0,0])*L1*1.2);X=X+(sm((s-.42)/.58)[...,None])*(along(HNK,t)-X1)
    return X
def hoodfold(s,t):
    """the long folds that run from the crown down to the shoulder, as drawn beside the pencil and behind the ear"""
    f=lambda c,w,a:a*np.exp(-((t-c)/w)**2);k=sm((s-.12)/.2)*sm((1.02-s)/.16);return k*(f(.34+.10*s,.055,.0060)-f(.45+.10*s,.05,.0050)+f(.60+.06*s,.06,.0070)-f(.74+.03*s,.05,.0050)+f(.88,.06,.0045))
def hood():
    S=np.r_[0,.04,.09,.14,.19,.245,.30,.355,.41,.465,.52,.575,.63,.685,.74,.79,.84,.88,.92,.96,1.];T_=np.r_[0,.055,.13,.21,.29,.37,.45,.53,.61,.69,.77,.85,.92,1.];s,t=np.meshgrid(S,T_,indexing='ij');X=hoodat(s,t);e=1e-3;n_=np.cross(hoodat(np.clip(s+e,0,1),t)-hoodat(np.clip(s-e,0,1),t),hoodat(s,np.clip(t+e,0,1))-hoodat(s,np.clip(t-e,0,1)));n_[0]=[0,-.35,.94];n_[0]=nrm(np.stack([0*T_,np.gradient(X[0,:,2])*-1,np.gradient(X[0,:,1])],1));n_[:,-1,0]=0;n_=nrm(n_);n_=np.where((n_[4:5,3:4]@np.array([1.,0,0]))[...,None]<0,-n_,n_);n_[0]*=np.sign(n_[0,:,2:3]+1e-9)
    X=X+n_*hoodfold(s,t)[...,None]+np.array([1.,0,.75])*(.015*np.exp(-((s-.22)/.17)**2)*np.sin(np.pi*np.clip(t*1.05,0,1))**.8)[...,None]*(s>0)[...,None];m,k=s.shape;Rm=np.array([-1.,1,1]);A=np.concatenate([X[::-1]*Rm,X[1:]],0);Nn=np.concatenate([n_[::-1]*Rm,n_[1:]],0);M=len(A);sg=np.r_[-S[::-1],S[1:]]
    A_=A.reshape(-1,3);N_=Nn.reshape(-1,3);g=np.full(len(A_),.0065);V=np.vstack([A_,A_-N_*g[:,None]]);o=len(A_);F=[(i*k+j,(i+1)*k+j,(i+1)*k+j+1,i*k+j+1) for i in range(M-1) for j in range(k-1)]
    c=np.cross(V[F[5][1]]-V[F[5][0]],V[F[5][2]]-V[F[5][0]])@N_[F[5][0]];F=F if c>0 else [f[::-1] for f in F];d={e_ for f in F for e_ in zip(f,f[1:]+f[:1])}
    # the two halves meet at the back: sewn together there
    w=list(range(len(V)))
    for i in range(M):
        for q in(0,o): a,b=i*k+k-1+q,(M-1-i)*k+k-1+q;w[a]=w[b]=min(a,b)
    fx=lambda f:tuple(dict.fromkeys(w[i] for i in f));G=[fx(f) for f in F];col=[GREENL if (i%(k-1))==0 else GREEN for i in range(len(G))];d={e_ for f in G for e_ in zip(f,f[1:]+f[:1])};B_=[e_ for e_ in d if (e_[1],e_[0]) not in d];mp=lambda i:w[i+o];H=[tuple(w[i+o] if i<o else i for i in f)[::-1] for f in F];H=[fx(tuple(j+o for j in f))[::-1] for f in F]
    Fa=G+H+[(b,a,w[a+o],w[b+o]) for a,b in B_];C=col+[INSIDE]*len(H)+[GREENL]*len(B_);use=sorted({i for f in Fa for i in f});r={i:q for q,i in enumerate(use)};sg_=np.tile(np.repeat(sg,k),2)[use];tt=np.tile(np.tile(T_,M),2)[use]
    hood.q=(np.stack([sg_,tt],1),[tuple(r[i] for i in f) for f in G]);return dict(name='hood',V=V[use],F=[tuple(r[i] for i in f) for f in Fa if len(set(f))>2],C=[c for f,c in zip(Fa,C) if len(set(f))>2],NV=None,st=hood.q[0])
def head(hooded=True):
    o=[skull(),*ears(),cap(),*[wisp(*q) for q in WISPS],*beard(),*glasses(),*pencil(),*plait()]
    if hooded: o.append(hood())
    return o
