"""Barnaby's head as closed bodies in head space (chin z=0): skull with the face picture, ears, hair. head() returns a list of dicts: name, V, F, C, NV, UV, nface"""
import os,pickle,numpy as np,bform as B,bface as FP,headform as HF
from hairform import weld,bow_
nrm=B.nrm;I=np.interp;sm=HF.sm
SKIN='#ecb08c';HAIR='#deab56';DARK='#b57a37';LIGHT='#f3d583';EARD='#c4705a';BACK='#a86e30'
def ellip(V): return nrm((V-[0,.004,.150])/np.array([.150,.125,.185])**2)
def softn(V): q=(V-[0,.010,.170])/np.array([.125,.135,.150])**2;q[:,2]=np.maximum(q[:,2],-1.);return nrm(q)
def skull():
    h=B.FACE;V,F=h.build();k_=sm((V[:,2]-.262)/.02);V=V.copy();V[:,:2]*=(1-.11*k_)[:,None];V[:,2]-=.005*k_;n=h.nring;m=(len(V)-1)//n;row=np.minimum(np.arange(len(V))//n,m);k0=5;E=ellip(V);N=nrm(E*.74+h.N*.26);u=nrm(V*[1,1,0]);N[row<k0]=nrm(np.where((row[row<k0]==k0-1)[:,None],h.N[row<k0]*.4+[0,-.2,-1.],u[row<k0]));N[row==k0]=nrm(E[row==k0]*.6+h.N[row==k0]*.4)
    P0=V.copy();r0=h.rL
    for r in range(r0+1,r0+6): q=V[r*n:(r+1)*n];f=np.arange(n);f=f[(f<h.nc)|(f>n-h.nc)];P0[r*n+f,1]=h.Y(q[f,0],q[f,2])
    ang=np.abs(np.degrees(np.arctan2(P0[:,0],-P0[:,1])));isf=lambda f:len(f)==4 and all(k0<=row[i]<m and V[i][2]<.259 and ang[i]<64 for i in f);ff=[f for f in F if isf(f)];fo=[f for f in F if not isf(f)]
    return dict(name='skull',V=V,F=ff+fo,C=[SKIN]*len(F),NV=N,UV=[[FP.faceuv(P0[i]) for i in f] for f in ff+fo],nface=len(ff),A=(row<k0-2)*1.)
def flat(Q): return Q
RIB=dict(hair=HAIR,dark=DARK,light=LIGHT)
def curve3(p,n):
    p=np.asarray(p,float);q=np.vstack([2*p[0]-p[1],p,2*p[-1]-p[-2]]);o=[]
    for i in range(1,len(q)-2): t=np.linspace(0,1,12,endpoint=False)[:,None];a,b,c,d=q[i-1:i+3];o.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t**2+(3*b-a-3*c+d)*t**3))
    o=np.vstack(o+[p[-1:]]);s=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(o,axis=0),axis=1))]);k=np.linspace(0,1,n);return np.stack([I(k*s[-1],s,o[:,j]) for j in range(p.shape[1])],1)
def seg(p,L):
    a,b=L[:-1],L[1:];d=b-a;t=np.clip(((p[:,None]-a)*d).sum(2)/(d*d).sum(1),0,1);return np.sqrt((((a+t[...,None]*d)-p[:,None])**2).sum(2).min(1))
def traced(q,test,T=.0065,free=.55,off=0.,edge=None):
    """a lock of the drawing: every place on its line of sight, laid on the hair; what stands off the outline leans back"""
    U=14.5;O=[]
    for m,s,t in((q['a'],-1,T),(q['b'],1,.0040)):
        P,ok=B.hit(m['p']*U,test);n=B.outward(P);d=m['d']*U/B.s_;f=np.clip(-(n@B.VIEW),0,1)[:,None]
        # beside the outline: how far
        if edge is not None: P=P+B.VIEW*(free*seg(m['p']*U,edge)/B.s_*(~ok))[:,None]
        elif not ok.all():
            on=np.where(ok)[0];R=B.pic(B.hairat(np.repeat(np.linspace(-np.pi,np.pi,90)[None],24,0).ravel(),np.repeat(np.linspace(.12,.317,24)[:,None],90,1).ravel())[0]);g=np.array([np.sqrt(((R-p*U)**2).sum(1).min()) if not k else 0. for p,k in zip(m['p'],ok)])/B.s_;P=P+B.VIEW*(free*np.maximum(g-.004,0))[:,None]
        if edge is None and (~ok).sum()>2:
            # raised tips: neighbours lean back by the same amount, so a tip cannot fold (depth only, the drawn outline stays)
            e=~ok;dp=P[e]@B.VIEW;g2=((m['p'][e][:,None]-m['p'][e][None])**2).sum(2);w=np.exp(-g2/(2*3.5**2));P[e]+=B.VIEW*((w@dp)/w.sum(1)-dp)[:,None]
        up=nrm(-B.VIEW*.75+n*.6*np.sqrt(f));P=P-B.VIEW*(q['lift']*1e-3+off);O.append(P-s*up*bow_(d,.012,1.)[:,None]*t if s<0 else P-up*bow_(d,.012,1.)[:,None]*t+B.VIEW*np.minimum(d*1.2,.008)[:,None])
    # the underside stays behind the upper side everywhere, seen from the drawing
    pa,pb=q['a']['p'],q['b']['p'];D2=((pb[:,None]-pa[None])**2).sum(2);da=O[0]@B.VIEW;near=np.where(D2<2.6**2,da[None],-9.).max(1);near=np.maximum(near,da[D2.argmin(1)]);inn=q['b']['d']>0;db=O[1]@B.VIEW;O[1]=O[1]+B.VIEW*np.where(inn,np.maximum(near+.0035-db,0),0)[:,None]
    a,b=q['a'],q['b'];V,F,m=weld((O[0],a['f'],a['p'],a['d']),(O[1],b['f'],b['p'],b['d']));base=RIB[q['tone']]
    C=[base if k<0 else (RIB[q['paint'][k]]) for k in a['k']]+[BACK]*(len(F)-m);return V,[tuple(map(int,f)) for f in F],C
def turnout(V,F):
    """faces outward: positive volume"""
    v=sum(np.dot(V[f[0]],np.cross(V[f[i]],V[f[i+1]])) for f in F for i in range(1,len(f)-1));return F if v>0 else [f[::-1] for f in F]
def tuckin(th,z):
    """th in degrees. Near the drawing's own horizon (108 and 288 degrees) and at the crown the unseen hair stays inside the drawn outline"""
    th=np.mod(th,360);m=np.minimum(np.abs(th-108),np.abs(288-th));near=np.where((th>108)&(th<288),1-np.clip((m-16)/30,0,1),1.);return I(z,[.08,.16,.23,.30],[.000,.004,.016,.015])*np.maximum(near,sm((z-.262)/.03))
def lock(path,w,T=.012,n=10,tone='hair',lift=.0,sink=.010,fan=1.):
    """own reading (sides and back): a broad lens on the hair along a line of places (degrees round from the front, height, distance), ending in a point"""
    p=np.asarray(path,float);q=curve3(np.stack([p[:,0]/50,p[:,1]/.10,p[:,2]/.05],1),n)*[50,.10,.05];P,N=B.hairat(np.radians(q[:,0]),q[:,1],0.);P=P+N*(q[:,2]+lift-tuckin(q[:,0],q[:,1]))[:,None];t=nrm(np.gradient(P,axis=0));N=nrm(N-t*(N*t).sum(1,keepdims=True));S=np.cross(t,N);k=np.linspace(0,1,n);ww=I(k,np.linspace(0,1,len(w)),w)/2;R=[]
    for i in range(n-1):
        h=T*min(1,ww[i]/.018);W=ww[i];z=lambda a,b:P[i]+S[i]*W*a+N[i]*b
        R.append([z(-1,-sink*(1-k[i]*.8)),z(-.72,h*.62),z(-.22,h),z(.30,h*.96),z(.76,h*.55),z(1,-sink*(1-k[i]*.8)),z(0,-sink*(1-k[i]*.7)-.001)])
    R=np.array(R);m=7;V=np.vstack([R.reshape(-1,3),P[-1]]);F=[(i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j) for i in range(n-2) for j in range(m)]+[((n-2)*m+j,(n-2)*m+(j+1)%m,(n-1)*m) for j in range(m)]+[tuple(range(m))[::-1]]
    base,dk,lt=RIB[tone],(DARK if tone=='hair' else BACK),(LIGHT if tone=='hair' else HAIR);C=[]
    for f in F[:-1]:
        i,j=f[0]//m,f[0]%m;u=i/(n-1);C.append(BACK if j>=5 else dk if (j==4 and u>.15) or (j==0 and u>.55) else base)
    F=turnout(V,F);G=[]
    if fan:
        for a,u0,u1,wd in((-.42,.16,.50,.15),(-.12,.24,.62,.11),(.16,.18,.40,.09)):
            j=np.linspace(u0,u1,7)*(n-1);c=lambda A:np.stack([I(j,range(n),A[:,e]) for e in range(3)],1);Pj,Nj,Sj=c(P),c(N),c(S);W=I(j,range(n),ww);h=T*np.minimum(1,W/.018)*(1.0 if abs(a)<.3 else .86)+.0016;x=np.sin(np.pi*np.linspace(.02,.98,7))**.8*wd*W;ce=Pj+Nj*h[:,None]+Sj*(a*W)[:,None];G.append((ce+Sj*x[:,None],ce-Sj*x[:,None],Nj))
    lock.glint=G;return V,F,C+[BACK]
def body():
    """the closed mass of hair; before the hair line it runs inside the skull"""
    zs=np.array([.052,.075,.100,.125,.150,.172,.196,.220,.242,.262,.280,.296,.308,.3155]);n=36;t=np.linspace(-np.pi,np.pi,n,endpoint=False);R=[]
    for z in zs:
        P,_=B.hairat(t,np.full(n,z));P=P-_*(tuckin(np.degrees(t),z)+.004)[:,None];a=np.degrees(np.abs(t));lim=I(z,[.05,.150,.168,.196,.225,.238,.246],[116,114,96,76,60,20,-40]);k=np.clip((lim-a)/9+.5,0,1)[:,None]*(z<.245);w=float(I(z,*B.FACE.width));u=np.clip(np.abs(P[:,0])/w,0,1);r=np.hypot(P[:,0],P[:,1]);d=np.stack([np.sin(t),-np.cos(t)],1);ff=float(np.interp(z,*B.FACE.front))-float(np.interp(z,*B.FACE.yc))
        rx,ry=w-.016,.055;q=1/np.sqrt((d[:,0]/rx)**2+(d[:,1]/ry)**2);S=np.stack([d[:,0]*q,d[:,1]*q,np.full(n,z)],1);R.append(P*(1-k)+S*k)
    R=np.array(R);V=np.vstack([R.reshape(-1,3),R[-1].mean(0)+[0,0,.003]]);m=len(R);F=[(r*n+c,r*n+(c+1)%n,(r+1)*n+(c+1)%n,(r+1)*n+c) for r in range(m-1) for c in range(n)]+[((m-1)*n+c,(m-1)*n+(c+1)%n,m*n) for c in range(n)]+[tuple(range(n))[::-1]];F=turnout(V,F);z=np.array([V[list(f)].mean(0) for f in F]);return V,F,[DARK if c[2]<.185 else HAIR for c in z]
def strike(Q,parts):
    """the first place of the hair on the line of sight of every picture place"""
    O=B.ray(Q)-B.VIEW*.6;A,E1,E2=[],[],[]
    for p in parts:
        for f in p['F']:
            for i in range(1,len(f)-1): a,b,c=p['V'][[f[0],f[i],f[i+1]]];A.append(a);E1.append(b-a);E2.append(c-a)
    A,E1,E2=map(np.array,(A,E1,E2));h=np.cross(B.VIEW,E2);d=(E1*h).sum(1);d=np.where(np.abs(d)<1e-14,1e-14,d);o=[]
    for q in O: s=q-A;u=(s*h).sum(1)/d;c=np.cross(s,E1);v=(c@B.VIEW)/d;t=(E2*c).sum(1)/d;k=(u>=0)&(v>=0)&(u+v<=1);o.append(t[k].min() if k.any() else np.nan)
    return O,np.array(o)
def lines(parts):
    """the drawing's inner lines as flat painted strips on the locks. Open on purpose: they get no ink of their own"""
    import btrace as T;V=[];F=[]
    for p,w in T.LINES:
        q=curve3(B.big(np.array(p,float)),max(7,int(len(p)*2.6)));t=nrm(np.gradient(q,axis=0));n=np.stack([-t[:,1],t[:,0]],1);k=np.linspace(0,1,len(q));ww=w*1.63/2*np.interp(k,[0,.15,.5,.85,1],[.15,.8,1.,.8,.1]);X=np.concatenate([q+n*ww[:,None],q-n*ww[:,None]]);O,d=strike(X,parts);m=len(q);a,b=d[:m],d[m:];c=np.fmin(a,b);j=np.arange(m);ok=~np.isnan(c);c=np.interp(j,j[ok],c[ok]);c=np.minimum(c,np.convolve(np.pad(c,1,'edge'),[.25,.5,.25],'valid'));P=O+B.VIEW*np.concatenate([c,c])[:,None]-B.VIEW*.0016;o=len(V);V+=[*P];F+=[(o+i,o+i+1,o+m+i+1,o+m+i) for i in range(m-1)]
    V=np.array(V);G=[]
    for f in F: g=np.cross(V[f[1]]-V[f[0]],V[f[2]]-V[f[0]]);G.append(f if g@B.VIEW<0 else f[::-1])
    return dict(name='lines',V=V,F=G,C=['#5b3618']*len(G),NV=softn(V))
def hair():
    o={q['name']:q for q in pickle.load(open(B.HERE+'/bhair.pkl','rb'))};L=[];put=lambda n,V,F,C:L.append(dict(name=n,V=V,F=turnout(V,F),C=C,NV=softn(V)))
    put('mass',*body());hs=B.inhair;face=lambda P,grow=0.:B.inhead(P,grow+.0025);both=lambda P,grow=0.:B.inhair(P,grow)|B.inhead(P,grow+.012)
    M=lambda t:(t[0]*[-1,1,1],t[1],t[2])
    for n in 'S3 S2 S1 A1 A2 B2 D C E F G H I'.split(): put('lock',*traced(o[n],hs))
    b=traced(o['K'],face,T=.0075,free=0.,off=-.004);put('burn',*b);put('burn',*M(b))
    for n in 'GHI': put('lock',*M(traced(o[n],hs,off=-.003)))
    v,f,c=traced(o['J'],hs);put('lock',v,f,c);put('lock',*M((v,f,c)))
    V,F,C=traced(o['Q'],face,free=2.2,edge=B.EDGE*1.);put('burn',V+B.VIEW*.024,F,C)
    for n in('R1','R2'): put('lock',*traced(o[n],hs,T=.004))
    for n in 'MN': put('lock',*traced(o[n],both,T=.007,free=0.,off=.020))
    front=list(L)
    GV=[];GF=[]
    for p,w,k in BACKS:
        put('lock',*lock(p,w,**k))
        if k.get('tone')=='dark': continue
        for a,b,nn in lock.glint:
            o_=len(GV);m=len(a);GV+=[*a,*b]
            for i in range(m-1): f=(o_+i,o_+i+1,o_+m+i+1,o_+m+i);g=np.cross(GV[f[1]]-GV[f[0]],GV[f[2]]-GV[f[0]]);GF.append(f if g@nn[i]>0 else f[::-1])
    GV=np.array(GV);L.append(dict(name='glint',V=GV,F=GF,C=[LIGHT]*len(GF),NV=softn(GV)))
    L.append(lines(front));return L
BACKS=[]
def _b(p,w,**k): BACKS.append((p,w,k))
# nape: dark ends under everything
for th,e in((120,-7),(134,7),(150,-8),(170,8),(190,-8),(210,8),(226,-7),(240,7)): _b([(th,.150,.0),(th+e*.2,.100,.002),(th+e*.4,.070,.004),(th+e*1.5,.044,.018)],[.050,.052,.036,.0],tone='dark',n=8)
# the long locks from the crown down the back: broad, bent, their ends stand off in turn
for th,e,z,o_ in((128,9,.104,.022),(154,-10,.086,.026),(180,10,.080,.028),(206,-9,.088,.026),(232,9,.106,.022)): _b([(th*.5+90,.298,-.010),(th-e*.5,.262,-.004),(th-e,.205,.000),(th,.150,.003),(th+e*1.3,z,o_)],[.034,.060,.070,.054,.0],n=11)
for th,e,z,o_ in((138,-9,.160,.026),(166,11,.140,.028),(194,-11,.146,.028),(222,10,.162,.026)): _b([(th*.6+72,.311,-.010),(th+e*.4,.290,.000),(th+e*.9,.245,.005),(th,.205,.008),(th-e*1.4,z,o_)],[.030,.054,.062,.046,.0],n=10,lift=.001)
_b([(290,.292,-.012),(276,.283,-.001),(256,.262,.006),(238,.222,.012),(216,.176,.030)],[.030,.056,.066,.050,.0],n=11);_b([(284,.262,-.008),(270,.252,.004),(254,.226,.011),(240,.190,.014),(226,.150,.030)],[.026,.048,.056,.044,.0],n=11)
def ears():
    h=B.FACE;o=[]
    for s in(1,-1): v,f,t=HF.ear(h,s);o.append(dict(name='ear',V=v,F=turnout(v,f),C=[SKIN if i==len(f)-1 or i//14<4 else '#d98f74' if i//14<6 else EARD if i//14<8 else '#a9594a' for i in range(len(f))],NV=None))
    return o
def head(): return [skull(),*ears(),*hair()]

# inner radius of the collar, by degrees from the back, less 5 mm
TUCK=([0,22,37,52,67,82,97,112],[.081,.080,.082,.086,.091,.096,.103,.108])
def add(part,HEAD):
    for p in head():
        n=len(p['V']);V=p['V']
        if p['name']=='skull': z=V[:,2]+HEAD[2];k=sm((1.505-z)/.06);k=np.where((V[:,1]+HEAD[1]<-.088)&(z>1.493),0,k);c=sm((1.462-z)/.05);W={'Head':1-k,'Neck':k*(1-c),'UpperChest':k*c}
        elif p['name'] in('lock','mass','glint') :
            # the ends at the nape lie inside the collar and move with it when he lifts his head; the hair above bends between the two
            G=V+HEAD;y=G[:,1]-.02;back=sm((y+.050)/.03);k=sm((1.635-G[:,2])/.055)*back;q=.13*k*sm((np.abs(G[:,0])-.035)/.05);W={'Head':1-k,'Neck':.6*k,'UpperChest':.4*k-q,'LeftShoulder':q*(G[:,0]>0),'RightShoulder':q*(G[:,0]<=0)}
            if TUCK is not None:
                r=np.hypot(G[:,0],y);lim=I(np.degrees(np.arctan2(np.abs(G[:,0]),y)),*TUCK);u=sm((1.592-G[:,2])/.016)*back*(r>lim);f=1-u*(1-lim/np.maximum(r,1e-6));V=V.copy();V[:,0]*=f;V[:,1]=(.02+y*f)-HEAD[1]
        else: W={'Head':1.}
        q=part('head',p['name'],V+HEAD,p['F'],p['C'],W,A=p.get('A',np.zeros(n)) if p['name']!='ear' else np.zeros(n),NV=p.get('NV'),UV=p.get('UV'))
        if p.get('nface'): q['nface']=p['nface']
