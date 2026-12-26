"""Tam's head: face, ears, neck, hair locks, headband. Local space: chin at z=0, moved by HEAD."""
import numpy as np
import os,sys,pickle
sys.path.insert(1,os.path.join(os.path.dirname(os.path.abspath(__file__)),".."))
from shape import *
import crewhair
HW={'Head':1.}
import headform as HF
FORM=HF.Head(**HF.TAM);LASH='#2a1712';EARD='#d99a80'
FW,FZ0,FH=.205,-.012,.205
def face():
    """the measured head (headform.py): skin with lids before an eyeball, lashes, ears. p['B']: how far each point moves when she blinks"""
    h=FORM;V,F=h.build();n=h.nring;m=(len(V)-1)//n;row=np.minimum(np.arange(len(V))//n,m);k0=5      # rings 0-4: neck and the turn under the jaw; 5: the jaw's edge
    c=np.array([0,.004,.125]);E=nrm((V-c)/np.array([.150,.100,.165])**2);N=nrm(E*.72+h.N*.28);u=nrm(V*[1,1,0]);N[row<k0]=nrm(np.where((row[row<k0]==k0-1)[:,None],h.N[row<k0]*.4+[0,-.2,-1.],u[row<k0]));N[row==k0]=nrm(E[row==k0]*.6+h.N[row==k0]*.4)
    A=np.zeros(len(V));A[row<k0-2]=1
    P0=V.copy();r0=h.rL
    for r in range(r0+1,r0+6):          # the picture lies on the face before the eye openings are pushed in
        q=V[r*n:(r+1)*n];f=np.arange(n);f=f[(f<h.nc)|(f>n-h.nc)];P0[r*n+f,1]=h.Y(q[f,0],q[f,2])
    isf=lambda f:len(f)==4 and all(k0<=row[i]<m and V[i][2]<.186 for i in f) and max(abs(np.degrees(np.arctan2(P0[i][0],-P0[i][1]))) for i in f)<63
    ff=[f for f in F if isf(f)];fo=[f for f in F if not isf(f)];W={'Head':np.where(V[:,2]>.03,1,sm((V[:,2]+.05)/.08)),'Neck':np.where(V[:,2]>.03,0,1-sm((V[:,2]+.05)/.08))+1e-6}
    p=part('head','skull',V+HEAD,ff+fo,COL['skin'],W,A,NV=N,UV=[[faceuv(P0[i]) for i in f] for f in ff+fo]);p['nface']=len(ff);p['B']=h.B
    for s in(1,-1):
        v,f,t=HF.ear(h,s);part('head','ear',v+HEAD,f,[EARD if q else COL['skin'] for q in t],HW)
        v,f,b=HF.lash(h,s);part('head','lash',v+HEAD,f,LASH,HW,A=np.zeros(len(v)))['B']=b
def faceuv(p):
    a=np.arctan2(p[0],-p[1]);return (.5+a*.0905/FW,(p[2]-FZ0)/FH)
# ---------------------------------------------------------------- hair
HAIR2='#ab5131';HAIR3='#d87c50';HAIRD='#bd5e39'
import hairform as TR
BANDW=[(0,31),(30,36),(56,45),(80,57),(97,74),(106,93)]                       # where the headband runs, front to behind the ears: th, ph
HAIRX='#a04a2c';HAIRL='#eb9a68';DEEP='#8c3a24'
K=None;MASS=[None]
def egg(d):
    """distance from K's centre to the traced contour"""
    lo,hi=np.full(len(d),.02),np.full(len(d),.30)
    for _ in range(22): m=(lo+hi)/2;f=TR.inside(K.c+d*m[:,None]);lo=np.where(f,m,lo);hi=np.where(f,hi,m)
    return lo
def grow():
    """thin hair on the skull (seen before the band), and where the body of hair begins: just behind the band"""
    global K
    sk=[p for p in parts if p['name']=='skull'][-1]
    K=crewhair.Hair(sk['V']-HEAD,sk['F'],[(0,56),(24,58),(44,66),(60,79),(72,88),(84,89),(98,96),(112,110),(135,120),(180,120)],0.,centre=(0,.012,.128),dark=HAIRD,light=HAIR3,fat=lambda d:np.full(len(d),.013),edge=12)
    q=np.array(BANDW,float);t=np.linspace(0,106,40);p=K.surf(K.dir(t,np.interp(t,q[:,0],q[:,1])));o=np.argsort(p[:,2]);z=np.concatenate([[-.02,.085],p[o,2]]);y=np.concatenate([[.030,.030],np.minimum(p[o,1]+.027,.044)]);TR.CUT[0]=(TR.RE[:,0],TR.RE[:,1])
def hull(th,ph,o=0.):
    """a place on the hair. th: degrees round from the front to her left. ph: degrees down from the crown. o: metres above it"""
    th,ph=np.broadcast_arrays(np.asarray(th,float),np.asarray(ph,float));d=K.dir(th,ph);p=K.surf(d);r=np.linalg.norm(p-K.c,axis=1);p=K.c+d*np.where(np.abs(th)>107,np.maximum(r,egg(d)),r)[:,None];e=nrm(p-np.array([0,.022,.13]));return p+e*np.broadcast_to(np.asarray(o,float),th.shape)[:,None],e
def probe(P,axis,sign,off):
    """moves places along an axis until they lie `off` above the skull"""
    lo,hi=np.zeros(len(P)),np.full(len(P),.22)
    for _ in range(24):
        m=(lo+hi)/2;q=P.copy();q[:,axis]+=sign*m;d=q-K.c;r=np.linalg.norm(d,axis=1);i=r<K.skin(d/np.maximum(r,1e-9)[:,None])+off;lo=np.where(i,m,lo);hi=np.where(i,hi,m)
    return lo
def softn(V):
    """the hair is shaded as one large form, so that light and shade meet in clean shapes"""
    q=(V-[0,.012,.140])/np.array([.125,.135,.150])**2;q[:,2]=np.maximum(q[:,2],-1.);return nrm(q)      # never turned down: the dark lower hair is painted along the locks
def hair():
    """traced from the turnaround: one body behind the band, the fringe as one sweep with its locks, the side hair, and the curls that stand off"""
    import hairtrace as HT
    grow();n0=len(parts);K.scalp(24,5)
    for p in parts[n0:]: p['C']=[DEEP if (q:=p['V'][list(f)].mean(0)-HEAD)[1]<-.070 and q[2]<.216 else COL['hair'] for f in p['F']];p['A']=np.zeros(len(p['V']))
    o=pickle.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'hairmesh.pkl'),'rb'));tone=dict(hair=COL['hair'],dark=HAIRX,line=HAIRX,deep=DEEP,light=HAIRL)
    put=lambda name,V,F,k:part('head',name,V+HEAD,F,[tone[i] for i in k],HW,A=np.zeros(len(V)),NV=softn(V))
    m_=TR.body3(o,HT.RIM);put('mass',*m_);f_=parts[-1];y_=m_[0][:,1]-TR.Y0;w_=np.clip(-y_/.02+.5,0,1)[:,None];f_['NV']=nrm(f_['NV']*(1-w_)+np.array([0,-.55,.83])*w_);MASS[0]=(m_[0],np.array([f for f,k in zip(m_[1],range(len(o['body']['f'])))]))
    def front(p,l):
        x=(p[:,0]-335.9)*TR.S_;z=TR.zz(p[:,1]);P=np.stack([x,np.zeros(len(x)),z],1);y=-probe(P,1,-1,.008);q=TR.fsurf_y(x,z);y=np.where(np.abs(x)<.066,np.minimum(y,q),q);return np.stack([x,y-l-.003,z],1)
    out=lambda P:nrm(P*[1,1,0]-[0,.0,0]+[0,-.02,0])
    for _,l,a,b in o['fringe']: put('lock',*TR.sheet(a,b,front,out,l,.009*np.interp(np.abs((a['p'][:,0]-335.9)*TR.S_),[.060,.088],[1,.25]),a['light']))
    for s,(_,l,a,b) in zip((-1,1),o['temple']):
        def side(p,l):
            y=.018+(741-p[:,0])*TR.S_;z=(140.4-p[:,1])*TR.S_;x=probe(np.stack([0*y,y,z],1),0,1,.008);x=np.maximum(x,TR.fsurf_x(y,z,1. if s<0 else .93));return np.stack([s*(x+l+.004+.008*np.clip((y+.012)/.02,0,1)),y,z],1)
        V,F,k=TR.sheet(a,b,side,lambda P:nrm(P*[1,.6,0]),l,.007,a['light']);put('lock',V,F,k)
    a,b=o['back'];nd=a['nd']
    for s in(-1,1):
        def flank(p,l): y=.018+(741-p[:,0])*TR.S_;z=(140.4-p[:,1])*TR.S_;x,y=TR.backside(y,z,l,1. if s>0 else np.interp(z,[.05,.15],[1,1.75]));return np.stack([s*x,y,z],1)
        V,F,_=TR.sheet(a,b,flank,lambda P:np.tile([s*1.,0,0],(len(P),1)),0.,.009,[0]*99);k=['dark' if i==0 else 'line' if 1<=i<=nd else 'light' if i>nd else 'hair' for i in a['k']];put('lock',V,F,k+['hair' if V[list(f)][:,2].mean()>.11 else 'dark' for f in F[len(k):]])
    for i_,q in enumerate(TR.FLICKS):
        q=np.array(q,float);p=np.stack([TR.fx(q[:,0]),TR.sy(q[:,1]),TR.zz(q[:,2])],1);d=nrm(np.array([0,.02,.15])-p);p[0]+=d[0]*.032;p[1]+=d[1]*.012;v,f=TR.strand(p,q[:,3]*TR.S_,n=11 if i_>1 else 15,m=6,**(dict(flat=.42) if i_>1 else {}));put('tip',v,f,['dark' if q[0,2]>100 else 'hair']*len(f))
    # one lock falls across the band, one stands off over the forehead
    q=np.array([(343,49.5,2.5),(336,48.6,7),(330.4,50.6,6.6),(327.2,54.4,4.6),(326.6,58.6,2.8),(327.8,62,.3)]);P=np.stack([TR.fx(q[:,0]),0*q[:,0],TR.zz(q[:,1])],1);P[:,1]=np.interp(P[:,2],[.225,.235,.25,.262,.275],[-.100,-.093,-.072,-.056,-.040]);P[0,1]+=.022;v,f=TR.strand(P,q[:,2]*TR.S_,flat=.45,out=[0,-1,.5]);put('tip',v,f,['hair']*len(f))
    q=np.array([(-.004,777,64,11),(-.010,784,65,9),(-.018,790,63.8,6.4),(-.026,794.6,60,4.4),(-.032,793.6,53.6,.3)]);v,f=TR.strand(np.stack([q[:,0],TR.sy(q[:,1]),(140.4-q[:,2])*TR.S_],1),q[:,3]*TR.S_);put('tip',v,f,['hair']*len(f))
    for L,R,t in TR.NAPE: V,F,s=TR.lock(L,R,t,'back',-.018,n=4);put('lock',V,F,['dark']*len(F))
FOLD='#d2bf94'
def cloth(name,p,nn,w,t,fold,closed=False,low=.006):
    """a strip of cloth lying on the hair, edges bent down into it. fold(i): width of the painted fold at place i, 0 to 1, and where it lies, -1 to 1"""
    p=np.asarray(p,float);T=np.roll(p,-1,0)-np.roll(p,1,0) if closed else np.gradient(p,axis=0);T=nrm(T);nn=np.asarray(nn,float);nn=nrm(nn-T*(nn*T).sum(1,keepdims=True));b=np.cross(T,nn);w=np.broadcast_to(w,len(p));m=len(p);q=np.array([fold(i) for i in range(m)],float);f0,f1=q[:,1]-q[:,0]*.5,q[:,1]+q[:,0]*.5;o=np.ones(m)
    R=np.stack([p+b*(x*w/2)[:,None]+nn*np.broadcast_to(y,len(p))[:,None] for x,y in((-o*.9,-low*np.clip(np.asarray(w,float)/.016,.1,1)*np.ones(len(p))),(-o,t*.6),(f0,t),(f1,t),(o,t*.6),(o*.9,-low*np.clip(np.asarray(w,float)/.016,.1,1)*np.ones(len(p))))],1);V,F=loft(R,closed=closed);k=6
    C_=[FOLD if len(f)==4 and {v%k for v in f}=={2,3} else COL['band'] for f in F]
    return part('head',name,V,F,C_,HW,A=np.zeros(len(V)),NV=softn(V-HEAD))
def crease(i,n=11,at=0.,lean=.9):
    """long folds that begin and end in a point"""
    u=(i%n)/n;return .02+.50*np.sin(np.pi*u)**1.5,at+lean*(u-.5)*(1 if (i//n)%2 else -1)
def onmass(x,z):
    """how far back the hair reaches at a place of the back view"""
    V,F=MASS[0];A,B,C=(V[F[:,i]] for i in range(3));o=[]
    d=(B[:,0]-A[:,0])*(C[:,2]-A[:,2])-(C[:,0]-A[:,0])*(B[:,2]-A[:,2]);d=np.where(np.abs(d)<1e-12,1e-12,d)
    for a,b in zip(x,z):
        u=((a-A[:,0])*(C[:,2]-A[:,2])-(C[:,0]-A[:,0])*(b-A[:,2]))/d;v=((B[:,0]-A[:,0])*(b-A[:,2])-(a-A[:,0])*(B[:,2]-A[:,2]))/d;k=(u>-1e-6)&(v>-1e-6)&(u+v<1+1e-6);o.append((A[k,1]+u[k]*(B[k,1]-A[k,1])+v[k]*(C[k,1]-A[k,1])).max() if k.any() else np.nan)
    o=np.array(o);k=np.isnan(o);
    if k.any(): g=~k;o[k]=[o[g][np.argmin((x[g]-a)**2+(z[g]-b)**2)] for a,b in zip(x[k],z[k])]
    return o
def band():
    """cream cloth lying on the hair, along the line both views show; behind, a bow: wings, tails and knot traced from the back view"""
    c=TR.BANDC;n=22;u=np.linspace(0,1,len(c));q=np.linspace(0,1,n);h=TR.spline(np.column_stack([c]),n);w=np.interp(q,u,TR.BANDWD)*(1+.05*np.sin(q*17+.6));p=np.vstack([h[::-1]*[-1,1,1],h[1:]]);w=np.concatenate([w[::-1],w[1:]]);d=p-K.c;r=np.linalg.norm(d,axis=1);sk=K.skin(d/r[:,None]);p=K.c+d*(np.maximum(r,sk+.012)/r)[:,None];k=np.arange(len(p));p+=nrm(d)*(.0016*np.sin(k*.9))[:,None]
    e=nrm(d*[1,1,1]);cloth('band',p+HEAD,e,w,.007,crease)
    o=pickle.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'hairmesh.pkl'),'rb'))
    for i,(a,b) in enumerate(o['bow']):
        def back(p,l):
            x=(p[:,0]-335.9)*TR.S_;z=TR.zz(p[:,1]);y=onmass(x,z)+.009*np.exp(-(x/.020)**4-((z-.108)/.020)**4);return np.stack([x,y+l,z],1)
        n_=len(a['p']);V,F,k=TR.sheet(a,b,back,lambda P:np.tile([0,1.,0],(len(P),1)),.006,.007,[i>=5 for i in range(9)]);part('head','bow',V+HEAD,F,[FOLD if q=='line' else '#7a5a3c' if q=='light' else COL['band'] for q in k],HW,A=np.zeros(len(V)),NV=softn(V))
