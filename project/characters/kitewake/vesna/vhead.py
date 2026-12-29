"""Vesna's head as closed bodies in head space (chin z=0): skull with the face picture, ears, hair, bun, loose strands, bell. head() -> list of dicts: name, V, F, C, NV, UV, nface
Traced on the drawing: front hair line, loose strands, outline of the bun, inner lines, lights. The hair is ONE closed surface: its strands run from the hair line all round the head to the bun.
Own reading (no drawing shows it): hair line behind the ears and at the nape, the strands and the bun from behind."""
import os,numpy as np,vform as B,vface as FP,headform as HF,vbody as VB
nrm=B.nrm;I=np.interp;sm=HF.sm
SKIN='#dba87c';HAIR='#2f2e2e';DARK='#1b1a1c';LIGHT='#5d5d60';MID='#444345';INK='#0b0a0c';EARD='#a9674c';GOLD='#c9a04a';GOLDB='#94702f';GOLDL='#ecd389'
BODY=np.load(os.path.join(B.HERE,'vbody.npy'))
def ellip(V): return nrm((V-[0,.004,.140])/np.array([.120,.110,.170])**2)
def softn(V): return nrm((V-[0,.004,.165])/np.array([.115,.112,.122])**2)
def skull():
    h=B.FACE;V,F=h.build();k_=0*V[:,2];V=V.copy();V[:,:2]*=(1-.11*k_)[:,None];V[:,2]-=.005*k_;n=h.nring;m=(len(V)-1)//n;row=np.minimum(np.arange(len(V))//n,m);k0=5;fr=(V[:,1]<-.03)*np.exp(-(V[:,0]/.024)**2);V+=B.VIEW*(fr*I(row,[3,4,5,6,7,8,9,10,11,12,13],[0,.0060,.0078,.0008,-.0036,-.0036,-.0006,.0036,.0028,.0008,0]))[:,None];E=ellip(V);N=nrm(E*.74+h.N*.26);u=nrm(V*[1,1,0]);N[row<k0]=nrm(np.where((row[row<k0]==k0-1)[:,None],h.N[row<k0]*.4+[0,-.2,-1.],u[row<k0]));N[row==k0]=nrm(E[row==k0]*.6+h.N[row==k0]*.4)
    P0=V.copy();r0=h.rL
    for r in range(r0+1,r0+6): q=V[r*n:(r+1)*n];f=np.arange(n);f=f[(f<h.nc)|(f>n-h.nc)];P0[r*n+f,1]=h.Y(q[f,0],q[f,2])
    ang=np.abs(np.degrees(np.arctan2(P0[:,0],-P0[:,1])));isf=lambda f:len(f)==4 and all(k0<=row[i]<m and V[i][2]<.250 and ang[i]<64 for i in f);ff=[f for f in F if isf(f)];fo=[f for f in F if not isf(f)]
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

# ---------------------------------------------------------------- the combed hair
C0=np.array([VB.CX*.5,.004,.150])
def inbody(P,grow=0.):
    z=P[...,2];w,f,b=(I(z,BODY[:,0],BODY[:,k])+grow for k in(1,2,3));y=P[...,1]-VB.CY;return ((np.abs(P[...,0]-VB.CX)/w)**VB.EX+(np.abs(y)/np.where(y<0,f,b))**VB.EX<1)&(z<BODY[-1,0]+grow)
def radius(D,test):
    lo,hi=np.zeros(len(D))+.02,np.zeros(len(D))+.22
    for _ in range(22): m=(lo+hi)/2;i=test(C0+D*m[:,None]);lo=np.where(i,m,lo);hi=np.where(i,hi,m)
    return lo
def hit(q,test,far=.25,n=700):
    O=B.ray(np.asarray(q,float));t=np.linspace(-far,far,n);m=test(O[:,None]+B.VIEW*t[None,:,None]);k=m.argmax(1);ok=m.any(1);hi=t[k];lo=t[np.maximum(k-1,0)]
    for _ in range(16): c=(lo+hi)/2;i=test(O+B.VIEW*c[:,None]);hi=np.where(i,c,hi);lo=np.where(i,lo,c)
    return O+B.VIEW*hi[:,None],ok
skin=lambda g:(lambda P:B.inhead(P,g))
# the hair line as drawn: her left side, from the point in the middle to the ear; her right side as far as it is seen clearly
NEARL=[(354,472),(372,461),(388,450),(379,467),(404,452),(425,441),(411,458),(440,449),(470,446),(500,449),(537,454),(560,458),(578,465),(556,467),(585,474),(606,487),(628,498),(600,496),(632,510),(645,523),(619,517),(650,535),(658,550),(634,537),(660,562),(668,570),(643,568),(664,590),(672,604),(658,597),(684,630),(697,650),(680,640),(703,668),(709,688),(712,720),(709,755),(701,795),(713,770),(724,748)]
FARL=[(340,466),(322,468),(303,451),(291,463),(274,451),(258,463),(241,454),(222,461),(206,472),(194,487),(183,508)]
def calmer(L,k):
    """the drawn points of the hair line, their teeth made k times as long: without dark ink round them they would read as a saw"""
    L=np.array(L,float);n=len(L);S=np.array([np.average(L[max(0,i-3):i+4],axis=0,weights=np.exp(-((np.arange(max(0,i-3),min(n,i+4))-i)/1.8)**2)) for i in range(n)]);S[[0,-1]]=L[[0,-1]];return S+(L-S)*k
NEARL=calmer(NEARL,.38);FARL=calmer(FARL,.45)
REST=[(89,.129),(96,.134),(104,.133),(110,.124),(114,.110),(118,.094),(123,.079),(131,.068),(142,.061),(154,.057),(167,.055),(180,.058)]      # degrees from the front, height: round the ear and across the nape
def onskin(th,z,g=.0012):
    d=np.stack([np.sin(np.radians(th)),-np.cos(np.radians(th)),0*np.asarray(th,float)],-1);z=np.asarray(z,float);lo,hi=np.zeros(len(d)),np.zeros(len(d))+.2;A=np.stack([0*z,0*z+.004,z],-1)
    for _ in range(22): m=(lo+hi)/2;i=B.inhead(A+d*m[:,None],g);lo=np.where(i,m,lo);hi=np.where(i,hi,m)
    return A+d*lo[:,None]
def hairline():
    n,_=hit(NEARL,skin(.0012));f,_=hit(FARL,skin(.0012));r=onskin(*np.array(REST).T);M=[-1,1,1];last=f[-1];near=n[n[:,2]<last[2]-.004];near=near[near[:,0]>.06] if len(near) else near
    L=[*n,*r,*(r[:-1]*M)[::-1],*(near*M)[::-1],*f[::-1]];o=[]
    for a,b in zip(L,L[1:]+L[:1]):      # no gap longer than 8 mm
        k=max(1,int(np.ceil(np.linalg.norm(b-a)/.008)));o+=[a+(b-a)*i/k for i in range(k)]
    return np.array(o)
ROOT=nrm(np.array([.006,.082,.095]))      # where the strands meet, under the bun
S_=np.array([0,.035,.08,.14,.21,.29,.38,.48,.59,.70,.82,1.])
def strands(P0):
    """rows of places: from every place of the hair line over the head to the bun"""
    n=len(P0);D0=nrm(P0-C0);r0=np.linalg.norm(P0-C0,axis=1);a=np.arctan2(P0[:,0],-(P0[:,1]-.004));side=np.exp(-((np.abs(np.degrees(a))-78)/34)**2);R=[]
    e1=nrm(np.cross(ROOT,[1,0,0]));e2=np.cross(ROOT,e1);ang=np.arctan2(D0@e2,D0@e1);END=nrm(ROOT+.22*(np.cos(ang)[:,None]*e1+np.sin(ang)[:,None]*e2));rb0=radius(D0,inbody)
    # the drawn hair line has teeth that lean back over themselves; behind the line the strands keep their order round the head, so that none folds over the next
    A=np.unwrap(ang);sg=np.sign(A[-1]-A[0]);x=A*sg;x=np.concatenate([x-2*np.pi,x,x+2*np.pi]);x=(np.maximum.accumulate(x)+np.minimum.accumulate(x[::-1])[::-1])/2;gk=np.exp(-np.linspace(-2,2,9)**2);gk/=gk.sum();x=np.convolve(x,gk,'same')[n:2*n]*sg;tl=np.arccos(np.clip(D0@ROOT,-1,1));tl=np.convolve(np.concatenate([tl]*3),gk,'same')[n:2*n]
    ring=lambda t:np.cos(t)[:,None]*ROOT+np.sin(t)[:,None]*(np.cos(x)[:,None]*e1+np.sin(x)[:,None]*e2);D1=ring(tl);END=nrm(ROOT+.22*(np.cos(x)[:,None]*e1+np.sin(x)[:,None]*e2));DT=D0;P1=C0+D1*r0[:,None];a=np.arctan2(P1[:,0],-(P1[:,1]-.004));side=np.exp(-((np.abs(np.degrees(a))-78)/34)**2)
    w=np.arccos(np.clip((D1*END).sum(1),-1,1))[:,None]
    for s in S_:
        h=1-sm(s/.034);D0=nrm(D1+(DT-D1)*h);D=(np.sin((1-s)*w)*D0+np.sin(s*w)*END)/np.sin(w);D=nrm(D-np.array([0,0,1.])*(5.2*s**1.8*(1-s)*.36*side)[:,None]);rb=radius(D,inbody);k=1-sm(s/np.interp(np.abs(np.degrees(a)),[70,115,180],[.24,.40,.46]));R.append((D,np.maximum(rb-(rb0-r0)*k,radius(D,B.inhead)+.0012+.0048*sm(s/.10))))
    return R
def comb():
    P0=hairline();n=len(P0);st=strands(P0);L=np.linalg.norm(np.roll(P0,-1,0)-P0,axis=1);cum=np.concatenate([[0],np.cumsum(L)])[:-1]/L.sum();N=30;u=(cum*N)%1;lens=1-(2*u-1)**2;lk=np.floor(cum*N).astype(int);rows=[]
    for s,(D,r) in zip(S_,st): amp=.0005*sm(s/.12)*(1-.9*sm((s-.45)/.4));rows.append(C0+D*(r+amp*(lens-.75))[:,None])
    R=np.array(rows);inn=C0+(P0-C0)*.93;m=len(R);V=np.vstack([inn,R.reshape(-1,3),R[-1].mean(0)+ROOT*.0,C0+[0,0,.03]]);g=lambda r,c:(r+1)*n+c%n;F=[];C=[]
    for r in range(-1,m-1):
        for c in range(n): F.append((g(r,c),g(r,c+1),g(r+1,c+1),g(r+1,c)));z=(R[max(r,0),c]+R[min(r+1,m-1),(c+3)%n])/2;low=(z[1]-.02)*3.2-(z[2]-.150)*2.1+.030*((lk[c]*7)%5-2)/2>.24;C.append(DARK if r<0 else HAIR)
    t=n*(m+1)
    for c in range(n): F.append((g(m-1,c),g(m-1,c+1),t));C.append(DARK);F.append((g(-1,c+1),g(-1,c),t+1));C.append(DARK)
    comb.R,comb.u,comb.n=R,u,n;return dict(name='mass',V=V,F=turnout(V,F),C=C,NV=softn(V))
# ---------------------------------------------------------------- the bun: its outline as drawn, one body with a rolled-up strand
BOUT=[(485,185),(487,150),(520,108),(565,80),(597,72),(650,48),(690,45),(740,57),(790,90),(820,123),(860,143),(890,185),(898,230),(925,270),(935,310),(930,360),(915,400),(885,432),(858,452),(800,462),(700,450),(600,405),(520,330),(486,250)]
BC=np.array([711.,252.]);BD=.062
def bun():
    O=B.ray(BC[None])[0];CB=O+B.VIEW*((.128-O[1])/B.VIEW[1]);bun.c=CB;q=np.array(BOUT,float)-BC;a=np.unwrap(np.arctan2(q[:,1],q[:,0]));o=np.argsort(a);r=np.hypot(*q.T);n=40;t=np.linspace(-np.pi,np.pi,n,endpoint=False);ra=I(t,np.concatenate([a[o]-2*np.pi,a[o],a[o]+2*np.pi]),np.tile(r[o],3))/B.s_;X=B.ROWU/B.s_;Y=B.ROWV/B.s_
    ps=np.linspace(0,np.pi,20)[1:-1];V=[];K=[]
    kn=nrm(X*.42-Y*.20-B.VIEW*.88)      # the middle of the roll, as drawn
    for p in ps:
        for c in range(n): d=(X*np.cos(t[c])+Y*np.sin(t[c]))*ra[c]*np.sin(p)**.86-B.VIEW*np.cos(p)*BD;V.append(d)
    V=np.array(V);D=nrm(V);f=np.arccos(np.clip(D@kn,-1,1));e1=nrm(np.cross(kn,[0,0,1.]));e2=np.cross(kn,e1);az=np.arctan2(D@e2,D@e1);ph=(f/.62+az/(2*np.pi))%1;K=ph;rim=np.sin(np.repeat(ps,n));V=V+D*((-.0055*np.exp(-((np.minimum(ph,1-ph))/.13)**2)*(1-rim**8*.8))*sm(f/.35))[:,None]
    m=len(ps);g=lambda r,c:r*n+c%n;P=[CB-B.VIEW*BD,CB+B.VIEW*BD];F=[];C=[]
    for r in range(m-1):
        for c in range(n): f_=(g(r,c),g(r,c+1),g(r+1,c+1),g(r+1,c));F.append(f_);w=np.array([K[i] for i in f_]);q_=V[list(f_)].mean(0);C.append(HAIR)
    t0=m*n
    for c in range(n): F.append((g(0,c+1),g(0,c),t0));C.append(HAIR);F.append((g(m-1,c),g(m-1,c+1),t0+1));C.append(HAIR)
    V=np.vstack([V+CB,P]);bun.K=K;return dict(name='bun',V=V,F=turnout(V,F),C=C,NV=nrm(V-CB))
# ---------------------------------------------------------------- loose strands: places and widths as drawn, depth as told
def wisp(p,w,depth,n=None,flat=.55):
    p=np.array(p,float);n=n or len(p)*2-1;q=curve3(p,n);k=np.linspace(0,1,n);O=B.ray(q)
    if callable(depth): P,ok=hit(q,depth);i=np.arange(n);P=O+B.VIEW*I(i,i[ok],((P-O)@B.VIEW)[ok])[:,None]
    else: y=I(k,np.linspace(0,1,len(depth)),depth);P=O+B.VIEW*((y-O[:,1])/B.VIEW[1])[:,None]
    if callable(depth):      # the strand hangs in one smooth line, not in every dent of the cheek
        d=P@B.VIEW;x=np.linspace(-1,1,n);d2=np.polyval(np.polyfit(x,d,3),x);P=P+B.VIEW*(d2-d+min(0,(d-d2).min()))[:,None]
    ww=I(k,np.linspace(0,1,len(w)),w)/B.s_/2;t=nrm(np.gradient(P,axis=0));s=nrm(np.cross(t,B.VIEW));u=np.cross(s,t);R=[]
    for i in range(n-1): a=ww[i];R.append([P[i]+s[i]*a*c+u[i]*a*flat*d for c,d in((1,0),(.45,.9),(-.45,.9),(-1,0),(-.45,-.9),(.45,-.9))])
    V=np.vstack([np.array(R).reshape(-1,3),P[-1]]);m=6;F=[(i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j) for i in range(n-2) for j in range(m)]+[((n-2)*m+j,(n-2)*m+(j+1)%m,(n-1)*m) for j in range(m)]+[tuple(range(m))[::-1]];return dict(name='wisp',V=V,F=turnout(V,F),C=[HAIR]*len(F),NV=None)
WISPS=[([(252,449),(200,440),(150,462),(102,512),(64,580),(50,645),(60,700),(97,748)],[10,26,32,27,21,17,10,0],[-.100,-.103,-.099,-.090,-.080,-.074,-.070,-.068]),
 ([(152,680),(157,735),(163,790),(155,840),(126,895),(114,945),(125,1010),(155,1055),(190,1071)],[18,22,20,22,23,21,15,9,0],[-.046,-.050,-.052,-.052,-.050,-.048,-.046,-.045,-.045]),
 ([(712,690),(712,735),(697,790),(673,840),(661,890),(665,940),(680,990),(705,1055)],[16,24,25,23,19,15,9,0],lambda P:B.inhead(P,.0035)),
 ([(412,441),(440,416),(475,408),(505,430),(530,480),(541,530),(538,570),(526,602)],[14,22,24,25,24,20,13,0],lambda P:B.inhead(P,.0075)),
 ([(474,190),(463,145),(475,100),(505,75),(545,67),(598,78)],[13,13,12,12,11,8],[.095,.100,.105,.110,.115,.120]),
 ([(930,355),(940,400),(930,440),(905,463),(858,467)],[9,12,12,12,10],[.150,.152,.150,.146,.135])]
# ---------------------------------------------------------------- lights and inner lines of the drawing: places, width
SH=[([(273,335),(280,300),(290,280)],10),([(283,330),(298,298),(318,274)],14),([(318,338),(322,305),(330,280)],12),([(340,312),(347,288),(357,268)],7),([(361,328),(378,302),(396,280)],12),([(380,335),(410,300),(468,272)],14),([(440,312),(480,294),(525,281)],12),([(452,322),(475,305),(495,290)],8),([(482,357),(505,325),(540,303)],14),([(503,354),(545,333),(635,323)],16),([(525,316),(560,312),(598,303)],8),([(558,353),(590,343),(628,338)],8),([(602,369),(640,364),(675,354)],9),([(608,376),(650,374),(702,357)],9),([(684,432),(706,418),(732,411)],8),([(698,487),(725,482),(745,473)],5),([(727,488),(745,480),(756,467)],6),([(720,560),(745,555),(776,543)],6),([(163,398),(170,375),(180,362)],7),([(175,410),(180,385),(186,365)],7),([(190,402),(188,385),(184,372)],6),([(213,388),(212,362),(225,342)],12),
 ([(503,155),(515,120),(560,92)],9),([(542,133),(550,110),(565,95)],7),([(573,133),(590,105),(620,82)],12),([(602,138),(620,108),(640,88)],11),([(632,145),(640,118),(655,100)],14),([(646,155),(665,125),(700,104)],11),([(665,148),(690,130),(712,118)],12),([(702,162),(718,140),(742,128)],12),([(712,176),(735,155),(765,144)],8),([(755,180),(770,172),(790,168)],6),([(748,192),(770,182),(795,180)],10),([(775,197),(800,192),(812,205)],14),([(793,220),(805,212),(811,200)],10),([(806,236),(818,215),(825,198)],8)]
LN=[([(354,465),(340,420),(337,370),(352,320),(385,270),(440,225),(520,205),(590,202)],5),([(345,455),(318,425),(303,385),(299,355)],5),([(357,465),(378,422),(410,370),(460,325),(505,300)],5),([(330,455),(285,425),(250,390),(238,345),(240,300)],5),([(290,445),(245,425),(210,395),(201,355),(213,310),(238,287)],4),([(552,297),(600,275),(660,264),(725,267)],5),([(520,426),(580,421),(650,416),(700,392),(735,355),(757,312)],5),([(585,470),(640,477),(690,474),(740,455),(785,415),(800,370),(790,338)],4.5),([(625,498),(670,520),(720,526),(780,510),(822,465),(836,405)],4.5),([(665,570),(710,590),(760,596),(810,580),(842,545)],4.5),([(700,620),(745,640),(800,622),(845,575)],3.5),([(715,675),(760,682),(810,668),(848,622)],3.5),([(360,262),(400,225),(450,200)],3),
 ([(577,84),(561,120),(556,160),(561,184)],5),([(602,90),(586,130),(583,165),(592,190)],6),([(685,232),(700,195),(735,165),(780,150),(835,155)],5),([(835,155),(858,200),(850,250),(815,290),(768,302)],5),([(740,130),(780,121),(818,124)],5),([(880,180),(885,240),(865,300),(815,345)],5),([(832,388),(870,390),(905,365)],5),([(862,426),(890,418),(912,400)],3),([(650,75),(700,62),(750,72)],3)]
def decals(L,parts,col,name,lift,V=None,F=None,taper=(.05,.7,1.,.7,.05)):
    V,F=[],[]
    for p,w in L:
        q=curve3(np.array(p,float),max(6,int(len(p)*2.4)));t=nrm(np.gradient(q,axis=0));n=np.stack([-t[:,1],t[:,0]],1);k=np.linspace(0,1,len(q));ww=w*(.72 if name=='glint' else .62)*I(k,np.linspace(0,1,len(taper)),taper);m=len(q);X=np.concatenate([q+n*ww[:,None],q-n*ww[:,None]]);O,d=strike(X,parts);a,b=d[:m],d[m:];c=np.fmin(a,b);ok=~np.isnan(c)
        if ok.sum()<3: continue
        j=np.arange(m);c=I(j,j[ok],c[ok])
        for _ in range(3): c=np.minimum(c,np.convolve(np.pad(c,1,'edge'),[.25,.5,.25],'valid'))
        dd=np.concatenate([np.where(np.isnan(a),c,np.minimum(a,c+.004)),np.where(np.isnan(b),c,np.minimum(b,c+.004))]);Pp=O+B.VIEW*(dd-lift)[:,None];o=len(V);V+=[*Pp];F+=[(o+i,o+i+1,o+m+i+1,o+m+i) for i in range(m-1) if max(abs(dd[i+1]-dd[i]),abs(dd[m+i+1]-dd[m+i]))<.004+2.6*np.hypot(*(q[i+1]-q[i]))/B.s_ and ok[i] and ok[i+1]]
    V=np.array(V);F=[f if np.cross(V[f[1]]-V[f[0]],V[f[2]]-V[f[0]])@B.VIEW<0 else f[::-1] for f in F];return dict(name=name,V=V,F=F,C=[col]*len(F),NV=softn(V))
def rear(mass):
    """own reading: lights and lines along the strands where the drawing cannot see"""
    R,u,n=comb.R,comb.u,comb.n;V=[];F=[];C=[];rng=np.random.default_rng(4)
    val=[c for c in range(n) if u[(c+1)%n]<u[c]]
    def strip(path,w,col):
        P=curve3(path,9);N=softn(P);t=nrm(np.gradient(P,axis=0));s=np.cross(t,N);k=np.linspace(0,1,9);W=w/2*I(k,[0,.25,.6,1],[.05,.9,.8,.03]);o=len(V);V.extend(P+N*.0013+s*W[:,None]);V.extend(P+N*.0013-s*W[:,None])
        for i in range(8): f=(o+i,o+i+1,o+9+i+1,o+9+i);F.append(f if np.cross(V[f[1]]-V[f[0]],V[f[2]]-V[f[0]])@N[i]>0 else f[::-1]);C.append(col)
    for i,c in enumerate(val):
        p=R[:,(c+1)%n]
        for a,e,w_ in((1+[0,1,0][i%3],[10,8,9,6][i%4],.0021),):
            f=[k for k in range(a,e) if softn(p[k][None])[0]@B.VIEW>-.10]
            if len(f)>3: strip(p[f[0]:f[-1]+1],w_,INK)
        b=val[(i+1)%len(val)];w=(b-c)%n
        for j,(q,l) in enumerate(((.30,1),(.48,1.35),(.66,.9))):
            p=R[:,(c+max(1,int(w*q)))%n];z=p[4]
            if softn(z[None])[0]@B.VIEW>-.05: k0=4.6+.45*((i*5+j*3)%3-1);kk=np.linspace(k0,k0+1.35*l,5);x=np.arange(len(p));strip(np.stack([I(kk,x,p[:,d]) for d in range(3)],1)+softn(z[None])[0]*.0006,.0046,LIGHT)
    return dict(name='glint',V=np.array(V),F=F,C=C,NV=softn(np.array(V)))
def bunrear(b):
    """the seam of the roll and its lights behind"""
    V=[];F=[];C=[];kn=nrm(B.ROWU/B.s_*.42-B.ROWV/B.s_*.20-B.VIEW*.88);e1=nrm(np.cross(kn,[0,0,1.]));e2=np.cross(kn,e1);A=[];T=[]
    for f in b['F']:
        for i in range(1,len(f)-1): A.append((f[0],f[i],f[i+1]))
    A=np.array(A);a,p,q=b['V'][A[:,0]],b['V'][A[:,1]],b['V'][A[:,2]]
    def out(D):
        o=[]
        for d in D: e,g=p-a,q-a;h=np.cross(d,g);k=(e*h).sum(1);k=np.where(abs(k)<1e-14,1e-14,k);s=bun.c-a;u=(s*h).sum(1)/k;c=np.cross(s,e);v=c@d/k;t=(g*c).sum(1)/k;ok=(u>=-1e-6)&(v>=-1e-6)&(u+v<=1+1e-6)&(t>0);o.append(t[ok].max() if ok.any() else .06)
        return bun.c+D*np.array(o)[:,None]
    def strip(f,az,w,col):
        D=nrm(np.cos(f)[:,None]*kn+np.sin(f)[:,None]*(np.cos(az)[:,None]*e1+np.sin(az)[:,None]*e2));P=out(D)+D*.0010;t=nrm(np.gradient(P,axis=0));s=np.cross(t,D);n=len(P);W=w/2*np.sin(np.pi*np.linspace(.04,.96,n))**.6;o=len(V);V.extend(P+s*W[:,None]);V.extend(P-s*W[:,None])
        for i in range(n-1): g=(o+i,o+i+1,o+n+i+1,o+n+i);F.append(g if np.cross(V[g[1]]-V[g[0]],V[g[2]]-V[g[0]])@D[i]>0 else g[::-1]);C.append(col)
    for a0 in np.arange(-np.pi,np.pi,.9):
        for k in(1,2,3,4,5):
            az=np.linspace(a0,a0+.85,8);f=.62*(k-az/(2*np.pi))
            if (f>2.9).any() or (f<.3).any(): continue
            D=nrm(np.cos(f)[:,None]*kn+np.sin(f)[:,None]*(np.cos(az)[:,None]*e1+np.sin(az)[:,None]*e2))
            if (D@B.VIEW).min()>.05: strip(f,az,.0018,INK)
            g=f+.25;az2=az[1:6];D=nrm(np.cos(g)[:,None]*kn+np.sin(g)[:,None]*(np.cos(az)[:,None]*e1+np.sin(az)[:,None]*e2))
            if (D@B.VIEW).min()>.05 and D[3,2]>-.2: strip(I(np.linspace(0,4,8),range(5),g[1:6]),I(np.linspace(0,4,8),range(5),az2),.0050,LIGHT)
    return dict(name='glint',V=np.array(V),F=F,C=C,NV=None) if V else None
def ears():
    h=B.FACE;o=[]
    for s in(1,-1): v,f,t=HF.ear(h,s);r_=np.arange(len(v))//14;v=v.copy();v[:,0]+=s*I(r_,[4,8],[0,.0015]);o.append(dict(name='ear',V=v,F=turnout(v,f),C=[SKIN if i==len(f)-1 or i//14<5 else '#c78a64' if i//14<6 else EARD if i//14<8 else '#8f523c' for i in range(len(f))],NV=None))
    return o
def bell():
    """the brass bell on her left ear, as drawn"""
    O=B.ray(np.array([[735.,890.]]))[0];P=O+B.VIEW*((-.004-O[1])/B.VIEW[1]);R=[];n=14;k=1/B.s_;t=np.linspace(0,2*np.pi,n,endpoint=False);V=[];F=[];C=[]
    prof=[(935,4),(938,15),(950,24),(970,29),(990,33),(997,40),(1008,46),(1016,44),(1014,30)]
    for y,r in prof: V+=[P+np.array([np.cos(a)*r*k,np.sin(a)*r*k,-(y-890)*k]) for a in t]
    m=len(prof);F=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(m-1) for j in range(n)]+[tuple(range(n))[::-1],tuple((m-1)*n+j for j in range(n))];C=[GOLDL if i in(1,2,3) and j in(9,10) else GOLDB if i>=6 or i==4 else GOLD for i in range(m-1) for j in range(n)]+[GOLD,GOLDB];V=np.array(V);o=[dict(name='bell',V=V,F=turnout(V,F),C=C,NV=None)]
    def ring(c,r,th,ax,nn=12):
        v=[];a=nrm(np.array(ax,float));e=nrm(np.cross(a,[0,0,1.]));g=np.cross(a,e)
        for i in range(nn): w=2*np.pi*i/nn;d=e*np.cos(w)+g*np.sin(w);v+=[c+d*r+(d*np.cos(b)+a*np.sin(b))*th for b in np.arange(5)*2*np.pi/5]
        f=[(i*5+j,i*5+(j+1)%5,((i+1)%nn)*5+(j+1)%5,((i+1)%nn)*5+j) for i in range(nn) for j in range(5)];v=np.array(v);return dict(name='bell',V=v,F=turnout(v,f),C=[GOLD]*len(f),NV=None)
    o.append(ring(P+[0,0,-10*k],24*k*.9,5.0*k,(.75,-.55,0)));o.append(ring(P+[0,0,-39*k],8*k,3.4*k,(.4,.9,0),8));c=P+[0,0,-(1022-890)*k];a=np.linspace(0,np.pi,6)[1:-1];v=[c+np.array([np.sin(p)*np.cos(w),np.sin(p)*np.sin(w),np.cos(p)])*13*k for p in a for w in np.arange(8)*np.pi/4]+[c+[0,0,13*k],c-[0,0,13*k]];f=[(i*8+j,i*8+(j+1)%8,(i+1)*8+(j+1)%8,(i+1)*8+j) for i in range(3) for j in range(8)]+[((j+1)%8,j,32) for j in range(8)]+[(24+j,24+(j+1)%8,33) for j in range(8)];v=np.array(v);o.append(dict(name='bell',V=v,F=turnout(v,f),C=[GOLDB]*len(f),NV=None));return o
def nose():
    q=FP.spline(FP.NOSE,3);k=np.linspace(0,1,len(q));w=I(k,[0,.12,.35,.52,.60,.66,.80,.90,1.],[.4,2.2,4.0,3.0,2.2,4.0,6.6,4.0,.5]);L,R=q-np.c_[w/2,0*w],q+np.c_[w/2,0*w];h=B.FACE
    def at(q,y): O=B.ray(q);return O+B.VIEW*((y-O[:,1])/B.VIEW[1])[:,None]
    def on(q):
        P=at(q,np.full(len(q),-.10))
        for _ in range(40): P=at(q,P[:,1]*.5+.5*h.Y(P[:,0],P[:,2]))
        return P[:,1]
    y=np.minimum(on(L),on(R))-.0006;V=np.vstack([at(L,y),at(R,y)]);n=len(q);F=[(i,n+i,n+i+1,i+1) for i in range(n-1)];F=[f if np.cross(V[f[1]]-V[f[0]],V[f[2]]-V[f[0]])@B.VIEW<0 else f[::-1] for f in F];return dict(name='noseline',V=V,F=F,C=['#62302a']*len(F),NV=softn(V))
def head():
    m=comb();b=bun();w=[wisp(*q) for q in WISPS];o=[skull(),*ears(),m,b,*w,*bell()];o.append(decals(SH,[m,b],LIGHT,'glint',.0012));o.append(decals(LN,[m,b],INK,'lines',.0017,taper=(.15,.8,1.,.8,.1)));o.append(rear(m));g=bunrear(b);o.append(nose());return o+([g] if g else [])
