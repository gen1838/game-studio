"""Vesna, after project/kitewake/new-designs/vesna-gemini.png (clothes, stance) and vesna-caught-gemini.jpg (brooch, wings, sharp details).
Uses Tam's helpers (../tam) with her own measures, taken from the drawing: 1 pixel of the calm picture = 1.70 mm.
python3 vesna.py parts | look"""
import os,sys,pickle,numpy as np
HERE=os.path.dirname(os.path.abspath(__file__))
sys.path.insert(1,os.path.join(HERE,'base'))
import shape as S
from shape import nrm,sm,ring,loft,part,ribbon,rowedges,X,Y,Z
C=S.COL;C.update(skin='#dba87c',coat='#365a60',coatB='#2f4f55',lining='#2a474d',gold='#cfae6f',goldL='#dcc084',goldB='#a98a52',trouser='#31323e',fold='#24242e',boot='#382d2a',bootB='#302624',sole='#241c1a',glove='#f0eff0',gloveB='#d9d7dc',pot='#bb3a30',potB='#a93229',potD='#7d2722',knob='#3d3532',white='#e3dfe2',ink='#1d2a2e')
I=np.interp
TJ={k:v.copy() for k,v in S.J.items()}
N={'Hips':(0,0,.935),'Spine':(0,.008,1.045),'Chest':(0,.012,1.150),'UpperChest':(0,.012,1.255),'Neck':(0,.012,1.385),'Head':(0,.006,1.452)}
for s,x in(('Left',1),('Right',-1)):
    a=np.array([x*.150,.012,1.346]);o=lambda n,f:(TJ[s+n]-TJ[s+f]);el=a+o('LowerArm','UpperArm')*1.20;ha=el+o('Hand','LowerArm')*1.10
    N.update({s+'Shoulder':(x*.035,.012,1.375),s+'UpperArm':a,s+'LowerArm':el,s+'Hand':ha});N.update({s+k:ha+o(k,'Hand')*1.10 for k in('Fingers1','Fingers2','Thumb1','Thumb2')})
    N.update({s+'UpperLeg':(x*.086,.002,.880),s+'LowerLeg':(x*.094,-.006,.495),s+'Foot':(x*.104,.014,.110),s+'Toes':(x*.128,-.104,.036)})
for k in('Satchel','Bell'): S.PAR.pop(k,None);S.J.pop(k,None)
S.J.update({k:np.array(v,float) for k,v in N.items()});J=S.J;S.HEAD[:]=(0,.003,1.447);HEAD=S.HEAD
S.TORSO.update(zs=[1.000,1.105,1.210],soft=[.05,.05,.05])
import posing as G,clothes as K
from posing import rx,ry,rz,limb,hand,curl
def grab(fn,*a):
    """runs one of Tam's part makers with his joints and hands back the new parts"""
    n=len(S.parts);keep={k:v.copy() for k,v in J.items()}
    for k in J: J[k][:]=TJ[k]
    fn(*a)
    for k in J: J[k][:]=keep[k]
    return S.parts[n:]
# ---------------------------------------------------------------- the coat: one surface from the collar to the hem
#      z   half width, front, back. Outline read off the drawing
BODY=[(.374,.268,.168,.246),(.480,.248,.156,.214),(.640,.220,.143,.183),(.800,.189,.132,.160),(.920,.164,.123,.143),(.990,.150,.114,.126),(1.050,.132,.101,.106),(1.108,.121,.098,.092),(1.165,.126,.111,.094),(1.232,.143,.127,.102),(1.300,.157,.117,.107),(1.332,.1715,.103,.104),(1.356,.1670,.083,.097),(1.374,.1510,.0705,.090),(1.389,.1265,.0620,.082),(1.403,.0960,.0560,.075),(1.418,.057,.0500,.060)]
NK=lambda z:.5*sm((z-1.385)/.05)
def weight(P):
    """the one rule by which every layer of the coat follows the bones"""
    x,z=np.abs(P[:,0]),P[:,2];W=S.torsow(P);sh=.45*sm((x-.07)/.09)*sm((z-1.23)/.12);W={k:v*(1-sh) for k,v in W.items()};W['LeftShoulder']=sh*(P[:,0]>0);W['RightShoulder']=sh*(P[:,0]<0);n=NK(z)*(1-sm((x-.09)/.05));W={k:v*(1-n) for k,v in W.items()};W['Neck']=n;return W
T=K.Torso(BODY,.004,weight);MPP=.0017;YAW=23.
class Draw(K.Drawing):
    """her weight rests on one leg: the middle of the body wanders to the left of the drawing below the chest"""
    def __call__(s,x,y,off=0.): s.mid=float(I(y,[290,430,560,900],[440,423,423,440]));return super().__call__(x,y,off)
PIC=Draw(T,440,249.2,1.447,MPP,YAW)
OUT=.003;IN=-.0015;OPEN=1.050;SLIT=.80
EDGE=lambda z:I(z,[.374,.95,1.050,1.139,1.24,1.345],[.176,.088,.080,.081,.099,.104])     # x of the gold edge: skirt and bib in one line, as drawn
def au(u): return np.abs((np.asarray(u,float)+np.pi)%(2*np.pi)-np.pi)
def lobes(u): a=au(u);return np.exp(-((a-1.02)/.17)**2)+np.exp(-((a-1.80)/.20)**2)+.9*np.exp(-((a-2.52)/.19)**2)     # where the long folds of the skirt stand out
def ripple(u,z): return .027*sm((.93-np.asarray(z,float))/.56)*lobes(u)
def hem(u,z):
    """the hem swings: lowest at the front corners, as drawn, up at the sides, with a dip under every long fold"""
    d=I(au(u),[.55,.75,1.0,1.35,1.65,2.1,2.7,3.14],[-.027,-.024,-.010,.020,.033,.022,.008,.008])-.013*lobes(u);return np.asarray(z,float)+d*sm((.66-np.asarray(z,float))/.286)
def seam(V,F):
    """in front the cloth of the coat draws back under the foot of the collar, so the collar stands free on it, with its wings whole"""
    t=np.array(NECK);w,f=I(V[:,2],t[:,0],t[:,1]),I(V[:,2],t[:,0],t[:,2]);x=np.abs(V[:,0]);y=.010-f*(1-np.minimum(x/w,.97)**2.1)**(1/2.1)+.0045
    d=np.where(V[:,1]<0,np.maximum(0,y-V[:,1])*sm((V[:,2]-1.350)/.016)*(1-sm((x-.054)/.022)),0);n=len(V)//2;off=V[n:]-V[:n];y0=V[:n,1].copy();V[:n,1]+=d[:n]
    # there the lining is the same cloth once more, moved straight inwards as a whole: two equal sheets apart cannot cross
    k=(sm((V[:n,2]-1.285)/.03)*sm((.012-y0)/.02))[:,None];V[n:]=V[:n]+off*(1-k)+np.array([0,1.,0])*k*(.011-.007*np.maximum(sm((V[:n,2:]-1.385)/.02),(1-sm((x[:n,None]-.050)/.02))*sm((V[:n,2:]-1.36)/.01)))
def coat():
    n=44;zs=[.374,.42,.49,.57,.65,.73,.80,.87,.94,1.0,OPEN,1.085,1.12,1.16,1.20,1.24,1.28,1.32,1.35,1.374,1.39,1.402,1.411,1.4175];t=np.linspace(0,2*np.pi,n,endpoint=False)
    uv,F=K.grid(np.repeat(t[None],len(zs),0),zs,True)
    def front(q): P=T.at(q[:,0],q[:,1]);return np.where(P[:,1]<.004,np.maximum(np.abs(P[:,0])-EDGE(q[:,1]),q[:,1]-OPEN+1e-9),.05)
    # the slit behind: below its top the middle column is there twice, and the two halves part a little
    h=n//2;top_=zs.index(SLIT);uv=list(map(list,uv));dup={}
    for i in range(top_):
        d=.030*(SLIT-zs[i])/(SLIT-.374);dup[i*n+h]=len(uv);uv.append([np.pi+d,zs[i]]);uv[i*n+h]=[np.pi-d,zs[i]]
    F=[[dup.get(v,v) if (f[0]%n)==h else v for v in f] for f in F]
    uv,F=K.cut(np.array(uv),F,front);uv,F=K.cut(uv,F,lambda q:I(np.abs((q[:,0]+np.pi)%(2*np.pi)-np.pi),[.13,.24,.55,.75],[1.3785,1.3930,1.3930,1.45])-q[:,1])
    uv=np.array(uv,float);F=[g for f in F for g in ([(f[0],f[i],f[i+1]) for i in range(1,len(f)-1)] if min(uv[v,1] for v in f)>1.27 else [f])]      # round the collar cloth and lining are folded along the same lines
    k=ripple(uv[:,0],uv[:,1]);uv[:,1]=hem(uv[:,0],uv[:,1]);p=K.shell(T,'coat',uv,F,np.append(OUT+k,[])[:len(uv)],IN+k,C['coat'],colin=C['lining']);seam(p['V'],[tuple(f) for f in F]);p['C'][:]=[C['coat'] if len({v<len(uv) for v in f})==2 and p['V'][list(f)][:,2].min()>1.36 else c for f,c in zip(p['F'],p['C'])];coat.made=(p,uv,[tuple(f) for f in F])
def usharp(x,z): return float(T.u_of_x(x,z))
def trims():
    w=.0098;zs=[.375,.50,.65,.80,.95,OPEN,1.095,1.139,1.19,1.24,1.27,1.295,1.315,1.332,1.345]
    for s in(1,-1):
        L=[(usharp(s*EDGE(z),z),z) for z in zs];R=[(usharp(s*(EDGE(z)-(w if z>OPEN else -w)*0+w*(1 if z<=OPEN else 1)),z),z) for z in zs]
        L,R=[[(u,float(hem(u,z))) if z<.7 else (u,z) for u,z in q] for q in(L,R)]
        L[-1]=(L[-1][0],1.3505);R[-1]=(usharp(s*(EDGE(1.345)+w),1.345),1.353)
        K.plate(T,'trim',L if s>0 else R,R if s>0 else L,OUT,.0022,[C['gold']])
        # from the corner up to the point under the collar
        a=[(EDGE(1.345)+w-.0005,1.3485),(.078,1.3565),(.050,1.3645),(.024,1.372),(0,1.3785)];f=lambda d:[(usharp(s*x,z+d),z+d) for x,z in a];U,D_=f(.0045),f(-.0050);K.plate(T,'trim',U if s>0 else D_,D_ if s>0 else U,OUT+.0002,.0022,[C['gold']])
    # lower edge of the closed front (behind the pot in the drawing)
    x=np.linspace(-.080,.080,7);K.plate(T,'trim',[(usharp(a,OPEN+.0005),OPEN+.0005) for a in x],[(usharp(a,OPEN+.010),OPEN+.010) for a in x],OUT+.0001,.0021,[C['gold']])
def button(c,r,T_=None,obj='pilot'):
    K.disc(T_ or T,'button',c,r,OUT,.0085*r/.0095,C['goldL'],12,rows=((0,1.),(.40,.97),(.80,.70),(1.,.30)),obj=obj)['S'].clear()
def front():
    for y,xl,xr in((319.5,377,462),(364.5,365,444.5),(411,368,437.5),(456,372,435.5)):
        for x,d in((xl,1),(xr,-1)):
            c=PIC(x,y);z=c[1];q=float(T.at(*c)[0]);q=(abs(q)+abs(float(T.at(*PIC(xl if d<0 else xr,y))[0])))/2*(-d);c=np.array([usharp(q,z),z]);button(c,.0092)
            a,b=q+d*.0085,q+d*.0205;K.plate(T,'hole',[(usharp(a,z+.0011),z+.0011),(usharp(b,z+.0008),z+.0008)][::1],[(usharp(a,z-.0011),z-.0011),(usharp(b,z-.0008),z-.0008)],OUT,.0019,[C['ink']])['A'][:]=0
def earclip(P):
    P=np.asarray(P,float);n=len(P);A=0.5*np.sum(P[:,0]*np.roll(P[:,1],-1)-P[:,1]*np.roll(P[:,0],-1));ix=list(range(n)) if A>0 else list(range(n))[::-1];F=[];cr=lambda a,b,c:(b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
    while len(ix)>3:
        best=None
        for k in range(len(ix)):
            i,j,l=ix[k-1],ix[k],ix[(k+1)%len(ix)];a,b,c=P[i],P[j],P[l];q=cr(a,b,c)
            if q<=1e-12: continue
            R=[P[m] for m in ix if m not in(i,j,l)]
            if any(cr(a,b,p)>=0 and cr(b,c,p)>=0 and cr(c,a,p)>=0 for p in R): continue
            e=[np.hypot(*(b-a)),np.hypot(*(c-b)),np.hypot(*(a-c))];g=q/max(e)**2
            if best is None or g>best[0]: best=(g,k,(i,j,l))
        if best is None: k=1;best=(0,k,(ix[0],ix[1],ix[2]))
        F.append(best[2]);ix.pop(best[1])
    return F+[tuple(ix)]
def badge(T_,name,uz,off,h,col,W=None):
    """a flat traced shape standing on the body; uz: its corners as (u,z)"""
    uz=np.asarray(uz,float);n=len(uz);P=T_.at(uz[:,0],uz[:,1]);Nn=T_.normal(uz[:,0],uz[:,1]);c=uz.mean(0);F=earclip(np.stack([uz[:,0]*.1,uz[:,1]],1));V=np.concatenate([P+Nn*(off+h),P+Nn*off]);G_=[tuple(f) for f in F]
    a=np.sum((uz[:,0])*np.roll(uz[:,1],-1)-uz[:,1]*np.roll(uz[:,0],-1));o=range(n) if a>0 else range(n)[::-1];o=list(o);sd=[(o[i-1]+n,o[i]+n,o[i],o[i-1]) for i in range(n)];w=T_.weight(T_.at(c[0],c[1])[None]);F2=G_+[tuple(i+n for i in f[::-1]) for f in G_]+sd
    return part('pilot',name,V,F2,[col]*len(F2),{k:np.full(2*n,v[0]) for k,v in w.items()},S=[(o[i-1],o[i]) for i in range(n)])
EMB=pickle.load(open(HERE+'/emblems.pkl','rb'))
def brooch(): badge(T,'goat',PIC.many(EMB['goat']),OUT+.0018,.0035,C['goldL'])
# ---------------------------------------------------------------- standing collar
NECK=[(1.340,.073,.0760,.077),(1.375,.0630,.0730,.070),(1.400,.0565,.0655,.064),(1.433,.0525,.0575,.0605),(1.475,.0520,.0550,.0595)]
def nweight(P):
    z=P[:,2];n=I(z,[1.37,1.43],[.5,.92]);w=weight(np.stack([P[:,0],P[:,1],np.minimum(z,1.40)],1));w={k:v*(1-n)/np.maximum(1-w['Neck'],1e-9) for k,v in w.items() if k!='Neck'};w['Neck']=n;return w
NT=K.Torso(NECK,.010,nweight,ex=2.1);NPIC=K.Drawing(NT,440,249.2,1.447,MPP,YAW)
TOPC=lambda u:I(np.abs(u),[.2,.9,1.6,2.4,3.15],[1.4320,1.4430,1.4520,1.4570,1.4585])     # upper edge
GAP=lambda z:I(z,[1.36,1.378,1.400,1.4320,1.47],[.0005,.0010,.0055,.0115,.016])            # half the opening in front
def collar():
    def rows(gap,top,zb,m=25,k=5):
        us=[];q=np.linspace(0,1,k)
        for f in q:
            r=[]
            for i in range(m):
                t=i/(m-1);u0=0.;r.append(t)
            us.append(r)
        uv=np.zeros((k*m,2))
        for j,f in enumerate(q):
            for i in range(m):
                t=i/(m-1);u=.25+(2*np.pi-.5)*t;ua=u if u<np.pi else u-2*np.pi;z=zb+(top(ua)-zb)*f;g=gap(z);ue=float(NT.u_of_x(g,z));a=ue+(2*np.pi-2*ue)*t;ua=a if a<np.pi else a-2*np.pi;uv[j*m+i]=(a,zb+(top(ua)-zb)*f)
        F=[[j*m+i,j*m+i+1,(j+1)*m+i+1,(j+1)*m+i] for j in range(k-1) for i in range(m-1)];return uv,F
    uv,F=rows(GAP,TOPC,1.352);K.shell(NT,'collar',uv,F,.0045,.0005,C['coat'],colin=C['lining'])
    uv,F=rows(lambda z:GAP(z)*.45,lambda u:TOPC(u)+I(abs(u),[0,.5,1.5],[-.0045,.0008,.0012]),1.352,21,4);K.shell(NT,'inner',uv,F,-.0010,-.0040,C['white'])
    # gold edge: up the opening and round the top
    for s in(1,-1):
        zs=[1.3745,1.388,1.403,1.418,1.4320];L=[(float(NT.u_of_x(GAP(z)-.0002,z))*s,z) for z in zs];R=[(float(NT.u_of_x(GAP(z)+.0078,z))*s,z+(.0002 if z<1.43 else .0018)) for z in zs]
        K.plate(NT,'trim',L if s>0 else R,R if s>0 else L,.0045,.0020,[C['gold']])
    a=np.concatenate([np.linspace(.27,3.0,12),[np.pi]]);a=np.concatenate([a,2*np.pi-a[-2::-1]]);g=lambda d:[(u,TOPC(u if u<np.pi else u-2*np.pi)+d) for u in a];K.plate(NT,'trim',g(.0012),g(-.0068),.0046,.0020,[C['gold']])
    w=NPIC.many(EMB['wingL']);c=w.mean(0);w=c+(w-c)*[.94,.94]+[.06,.004];badge(NT,'wing',w,.0062,.0028,C['goldL']);badge(NT,'wing',w*[-1,1],.0062,.0028,C['goldL'])
def neck():
    t=np.linspace(0,2*np.pi,20,endpoint=False);R=[ring((0,.010,z),X,Y,w,w,f,b,20,2) for z,w,f,b in((1.36,.050,.047,.052),(1.40,.046,.044,.050),(1.425,.0405,.039,.045),(1.445,.0370,.035,.041))];V,F=loft(R);k=sm((V[:,2]-1.36)/.05);part('pilot','neck',V,F,[C['lining'] if V[list(f),2].max()<1.361 else C['skin'] for f in F],{'UpperChest':.5*(1-k),'Neck':.5+.5*k})
def straps():
    """shoulder straps along the ridge, gold on both long edges and round the outer end, a button near the collar"""
    zz=np.array([1.4085,1.4025,1.396,1.390,1.384,1.3775,1.3705]);hw=np.array([.0165,.0185,.0200,.0210,.0218,.0220,.0215])
    def at(z,y):
        f,b=I(z,T.t[:,0],T.t[:,2]),I(z,T.t[:,0],T.t[:,3]);r=(T.cy-y)/(f if y<T.cy else b);return np.arccos(np.clip(np.sign(r)*abs(r)**(T.ex/2),-1,1))
    for s in(1,-1):
        A=[(at(z,-.004-h)*s,z) for z,h in zip(zz,hw)];B=[(at(z,-.004+h)*s,z) for z,h in zip(zz,hw)]
        K.plate(T,'strap',A if s>0 else B,B if s>0 else A,OUT,.0030,[C['gold'],C['coat'],C['coat'],C['gold']],ws=(1,3.2,3.2,1));button(np.array([at(1.3975,-.004)*s,1.3975]),.0100);S.parts[-1]['V']+=T.normal(at(1.3975,-.004)*s,1.3975)*.003
def pockets():
    for s in(1,-1):
        L=[(478,538),(495,543),(512,551)];R=[(480,556),(498,567),(519,579)];l,r=PIC.many(L),PIC.many(R);l,r=l*[s,1],r*[s,1];K.plate(T,'flap',l if s<0 else r,r if s<0 else l,OUT,.0030,[C['coat'],C['coat']])
# ---------------------------------------------------------------- folds: painted, in a second tone, as open sheets on the cloth
FOLD,DEEP,LITE='#28434a','#20363c','#456d73'
def clip(P,tri):
    """the part of the polygon P (any shape) inside a convex face with its corners against the clock"""
    for a,b in zip(tri,np.roll(tri,-1,0)):
        if len(P)<3: return P
        e=b-a;d=(P[:,1]-a[1])*e[0]-(P[:,0]-a[0])*e[1];o=[]
        for i in range(len(P)):
            j=(i+1)%len(P)
            if d[i]>=0: o.append(P[i])
            if (d[i]>0)!=(d[j]>0) and d[i]!=d[j]: o.append(P[i]+(P[j]-P[i])*d[i]/(d[i]-d[j]))
        P=np.array(o) if o else np.zeros((0,2))
    return P
def paint(name,poly,V,q,F,Wt,col,scale=1.,lift=.0007):
    """a painted place: the polygon is cut out of the cloth itself, face by face, so it lies on it everywhere. q: the cloth's corners in the plane of the polygon"""
    k=np.array([1.,scale]);poly=np.asarray(poly,float)*k;q=q*k;tr=[f for f in F];lo,hi=poly.min(0),poly.max(0);N_=np.zeros_like(V)
    for f in tr: m=np.cross(V[f[1]]-V[f[0]],V[f[2]]-V[f[0]]);N_[list(f)]+=m
    N_=nrm(N_+1e-15);key={};PV=[];PN=[];PW=[];G_=[]
    for f in tr:
        t=q[list(f)]
        if (t.max(0)<lo).any() or (t.min(0)>hi).any(): continue
        ar=.5*np.sum(t[:,0]*np.roll(t[:,1],-1)-t[:,1]*np.roll(t[:,0],-1));g=list(f)
        if abs(ar)<1e-9: continue
        if ar<0: t=t[::-1];g=g[::-1]
        c=clip(poly,t)
        if len(c)<3: continue
        ix=[]
        for p in c:
            for i in range(1,len(g)-1):
                A,B_,C_=t[0],t[i],t[i+1];D=(B_[0]-A[0])*(C_[1]-A[1])-(B_[1]-A[1])*(C_[0]-A[0])
                if abs(D)<1e-12: continue
                v=((B_[0]-A[0])*(p[1]-A[1])-(B_[1]-A[1])*(p[0]-A[0]))/D;u=((p[0]-A[0])*(C_[1]-A[1])-(p[1]-A[1])*(C_[0]-A[0]))/D;w=np.array([1-u-v,u,v])
                if w.min()>-1e-3 or i==len(g)-2: break
            w=np.clip(w,0,1);w/=w.sum();j=[g[0],g[i],g[i+1]];P=w@V[j];h=tuple(np.round(P/2e-5).astype(int))
            if h not in key: key[h]=len(PV);PV.append(P);PN.append(w@N_[j]);PW.append({m:float(w@x[j]) for m,x in Wt.items()})
            h=key[h]
            if h not in ix: ix.append(h)
        # corners on a straight line carry nothing
        ch=True
        while ch and len(ix)>3:
            ch=False
            for i in range(len(ix)):
                a,b,c_=PV[ix[i-1]],PV[ix[i]],PV[ix[(i+1)%len(ix)]]
                if np.linalg.norm(np.cross(b-a,c_-a))<2e-3*np.linalg.norm(c_-a)*.05: pass
            break
        if len(ix)<3: continue
        n_=nrm(np.mean([PN[i] for i in ix],0));e1=nrm(np.cross(n_,[.3,.2,.9]));e2=np.cross(n_,e1);pl=np.array([[PV[i]@e1,PV[i]@e2] for i in ix]);a2=np.sum(pl[:,0]*np.roll(pl[:,1],-1)-pl[:,1]*np.roll(pl[:,0],-1))
        if a2<0: ix=ix[::-1];pl=pl[::-1]
        if abs(a2)<4e-7: continue
        for tr_ in earclip(pl):
            G_.append(tuple(ix[i] for i in tr_))
    if not G_: print('nothing painted',name,poly[0]);return
    PV,PN=np.array(PV),nrm(np.array(PN));p=part('pilot',name,PV+PN*lift,G_,col,{m:np.array([w.get(m,0) for w in PW]) for m in Wt},A=np.zeros(len(PV)),NV=nrm(PN*.7+Z*.9));p['F']=G_;return p      # turned upwards, so that the painted tone does not darken once more on the side away from the light
def frompic(L,R): return np.vstack([PIC.many(L),PIC.many(R)[::-1]])
def oncoat(name,poly,col,lift=.0007):
    p,uv,F=coat.made;n=len(uv);u=(uv[:,0]+np.pi)%(2*np.pi)-np.pi;poly=np.asarray(poly,float)
    if np.abs(poly[:,0]).max()>2.4: u=np.where(u*np.sign(poly[:,0].mean())<-.5,u+2*np.pi*np.sign(poly[:,0].mean()),u)      # behind: count on past the middle of the back
    q=np.stack([u,uv[:,1]],1);F=[f for f in F if np.ptp(q[list(f),0])<1.5];return paint(name,poly,p['V'][:n],q,[tuple(f) for f in F],{k:v[:n] for k,v in p['W'].items()},col,7.,lift)
def coatfolds():
    # traced: the shade under the chest, the side below the arm, the folds at the armpit, the long shade of the skirt
    oncoat('shade',frompic([(341,381),(356,385),(370,386),(395,384),(420,388),(440,391),(460,391),(474,388),(484,380)],[(344,400),(355,414),(368,418),(395,414),(420,421),(440,427),(455,428),(464,429),(471,430)]),FOLD)
    oncoat('shade',frompic([(484,380),(477,400),(471,430),(469,445),(474,454),(466,466),(458,476)],[(505,392),(499,408),(492,428),(489,444),(489,454),(486,464),(478,472)]),FOLD)
    for L,R in(([(493,328),(491,350),(492,372)],[(493,328),(497,350),(503,376)]),([(484,353),(487,366),(488,382)],[(484,353),(493,366),(500,380)])): oncoat('fold',frompic(L,R),FOLD)
    oncoat('fold',frompic([(494,376),(499,381),(505,386)],[(494,376),(498,383),(505,389)]),DEEP,.0012)
    oncoat('fold',frompic([(352,322),(349,333),(345,345)],[(352,322),(351,333),(347,346)]),DEEP)
    L,R=PIC.many([(498,552),(508,580),(519,610),(530,650),(540,690),(548,730),(553,780),(557,820),(561,905)]),PIC.many([(516,556),(533,590),(545,620),(555,650),(563,690),(571,740),(576,790),(581,830),(586,905)])
    R[:,0]=np.minimum(R[:,0],L[:,0]+I(R[:,1],[.37,.60,.80,.95],[.27,.22,.15,.08]));oncoat('shade',np.vstack([L,R[::-1]]),FOLD)      # its left edge is traced; the drawing sees its far edge only at the outline, so its width is my own reading: one side of the fold
    oncoat('light',np.vstack([PIC.many([(319,590),(305,655),(296,740),(288,848)]),PIC.many([(326,590),(312,655),(303,740),(294,852)])[::-1]]),LITE)
    # behind and at her right side the drawing shows nothing: my own reading, after the folds in front
    for x in(1,-1):
        f=lambda q,c=FOLD:oncoat('fold',np.array(q,float)*[x,1],c)
        f([(1.72,1.150),(2.05,1.128),(2.45,1.118),(2.08,1.114),(1.74,1.126)]);f([(1.70,1.098),(2.0,1.090),(2.28,1.092),(2.0,1.078),(1.70,1.078)]);f([(1.98,1.285),(2.22,1.235),(2.52,1.205),(2.24,1.215),(2.02,1.245)])
        f([(2.10,.985),(2.19,.80),(2.24,.60),(2.27,.37),(2.02,.37),(2.06,.60),(2.08,.80)]);f([(2.86,.74),(2.92,.55),(2.96,.37),(2.78,.37),(2.83,.55)])
    oncoat('fold',[(1.62,.88),(1.68,.72),(1.72,.55),(1.75,.36),(1.60,.36),(1.61,.55),(1.61,.72)],FOLD)
    f=lambda q:oncoat('fold',np.array(q,float)*[-1,1],FOLD);f([(1.36,.93),(1.42,.75),(1.45,.55),(1.47,.38),(1.27,.38),(1.32,.55),(1.35,.75)])
    oncoat('seamline',[(np.pi-.006,1.345),(np.pi+.006,1.345),(np.pi+.008,1.10),(np.pi+.006,.80),(np.pi-.006,.80),(np.pi-.008,1.10)],C['ink'])
# ---------------------------------------------------------------- folds of the sleeves
# the outline of her sleeves in the drawing, ring for ring of the model's sleeve: outside, inside
OUTL={'Left':([(533,291),(545,294),(550,303),(554,318),(558,340),(561,360),(563,377),(568,396),(572,414),(576,434),(578,452),(579,468),(570,486),(555,494),(540,500),(522,507)],[(506,385),(506,386),(508,390),(509,395),(511,401),(514,408),(516,416),(518,424),(520,432),(520,440),(521,443),(522,444),(518,450),(513,455),(505,459),(494,462)]),
 'Right':([(344,291),(338,296),(334,306),(332,322),(329,342),(323,360),(320,380),(316,400),(311,418),(303,430),(299,442),(296,455),(294,460),(292,466),(290,474),(287,482)],[(352,370),(352,372),(352,376),(352,382),(352,390),(352,400),(352,410),(352,421),(352,432),(350,444),(348,452),(346,460),(338,480),(336,488),(333,496),(329,504)])}
def sleevefolds(s,p):
    n=18;Rb,Tb=G.bones(stand());V=p['V'];Q=G.moved([p],Rb,Tb)[0]['V'];a=np.radians(YAW);q=np.stack([440+Q@np.array([np.cos(a),np.sin(a),0])/MPP,249.2+(1.447-Q[:,2])/MPP],1).reshape(-1,n,2);t=np.gradient(q.mean(1),axis=0);D=np.full(q.shape,-1e4)
    for k,(o,i) in enumerate(zip(*OUTL[s])):
        r_=k+2;m=np.array([-t[r_,1],t[r_,0]]);d=(q[r_]-q[r_].mean(0))@m;A,B_=q[r_][d.argmax()],q[r_][d.argmin()]
        if s=='Left': A,B_=(A,B_) if A[0]>B_[0] else (B_,A)
        else: A,B_=(A,B_) if A[0]<B_[0] else (B_,A)
        e=A-B_;g=q[r_]-B_;f=g@e/(e@e);h=(g[:,1]*e[0]-g[:,0]*e[1])/(e@e);E=np.array(o,float)-i;D[r_]=np.array(i,float)+f[:,None]*E+h[:,None]*np.array([-E[1],E[0]])
    D=D.reshape(-1,2);cam=np.array([np.sin(a),-np.cos(a),0]);al=[f for f in p['F'] if len(f)==4 and 2<=min(f)//n<17];fr=[f for f in al if np.cross(Q[f[2]]-Q[f[0]],Q[f[3]]-Q[f[1]])@cam>0]
    lm=dict(Left=([(579,468),(519,446),(497,461),(525,507),(572,414),(520,432),(566,488)],[(582,476),(529,453),(490,470),(516,516),(573,428),(519,440),(562,504)]),Right=([(296,456),(345,445),(311,418),(300,432),(345,425)],[(292,456),(353,466),(303,419),(298,442),(357,430)]))[s];lm=[np.array(v,float) for v in lm];Af=np.linalg.lstsq(np.c_[lm[0],np.ones(len(lm[0]))],lm[1],rcond=None)[0]
    def lo(name,L,R,col,r0=9,lift=.0007): paint(name,np.c_[np.array(list(L)+list(R)[::-1],float),np.ones(len(L)+len(R))]@Af,V,q.reshape(-1,2),[f for f in fr if r0<=min(f)//n<17],p['W'],col,1.,lift)
    def tr(name,L,R,col,r0=2,r1=17,lift=.0007): paint(name,np.array(list(L)+list(R)[::-1],float),V,D,[f for f in fr if r0<=min(f)//n<r1],p['W'],col,1.,lift)
    if s=='Left':
        tr('shade',[(545,290),(544,304),(545,320),(547,338),(548,348),(558,360)],[(556,290),(560,320),(566,345),(566,362)],FOLD,2,8)
        tr('fold',[(535,339),(546,347)],[(535,339),(543,351),(557,362),(558,357)],FOLD,2,9);tr('fold',[(540,360),(548,361),(554,365)],[(541,364),(547,369),(553,371)],FOLD,4,10)
        tr('shade',[(559,361),(552,382),(558,395),(561,410),(563,425)],[(572,361),(575,395),(585,425)],FOLD,5,11);lo('shade',[(561,412),(563,425),(569,440),(572,450),(568,460),(568,470),(555,478),(540,485),(520,492)],[(600,412),(600,440),(600,500),(560,520),(520,520)],FOLD)
        tr('shade',[(498,368),(504,392),(508,405),(514,424),(517,434)],[(514,350),(512,372),(515,390),(520,402),(524,414),(521,431)],FOLD,2,10);tr('fold',[(538,387),(530,406),(524,414)],[(538,387),(534,408),(527,421),(521,431)],FOLD,6,11)
        lo('fold',[(553,415),(543,422),(534,429)],[(554,420),(546,426),(536,430)],FOLD,8)
        lo('fold',[(526,442),(535,437),(545,435.5),(555,441),(567,450)],[(526,443.5),(540,445.5),(555,449),(567,450.5)],DEEP);lo('fold',[(522,453),(530,451),(546,458)],[(522,455),(532,455),(546,459)],FOLD);lo('fold',[(553,452),(560,453),(569,460)],[(557,456),(564,460),(569,464)],FOLD)
        tr('light',[(530,301),(520,316),(513,334)],[(526,300),(515,316),(511,332)],LITE,2,8)
    else:
        tr('shade',[(337,342),(332,355),(335,366),(338,382)],[(346,336),(352,360),(352,382)],FOLD,2,10);tr('fold',[(330,392),(332,405),(337,420),(341,432)],[(331,390),(343,408),(352,420),(352,434)],FOLD,5,11)
        tr('fold',[(322,407),(318,419)],[(322,407),(331,419)],FOLD,6,11);lo('fold',[(309,436),(318,429.5),(325,430),(332,435),(343,443)],[(309,437.5),(318,434),(325,435),(334,441),(343,444)],DEEP);lo('fold',[(318,440),(330,441),(343,446)],[(318,440),(328,447),(343,452)],FOLD)
    # behind, where the drawing shows nothing: the same kind of folds, in the plane of angle and ring. 0 = outside, 90 = front, 180 = inside, 270 = behind
    W_=np.stack([np.tile(np.arange(n)*20.,V.shape[0]//n),np.repeat(np.arange(V.shape[0]//n)*20.,n)],1);bk=[f for f in al if np.ptp([v%n for v in f])<3 and min(v%n for v in f)>8]
    def be(L,col=FOLD): paint('fold',np.array(L,float)*[1,20],V,W_,bk,p['W'],col)
    be([(205,11.2),(235,11.0),(265,10.5),(292,9.7),(268,11.0),(238,11.7)]);be([(200,9.6),(225,9.2),(252,7.4),(232,9.6),(208,10.3)]);be([(212,13.2),(240,13.6),(268,13.9),(240,14.3),(210,14.4)]);be([(255,3.3),(268,4.4),(272,6.0),(262,4.9)])
# ---------------------------------------------------------------- arms
def arm(s):
    a,b,c=J[s+'UpperArm'],J[s+'LowerArm'],J[s+'Hand'];return a,b,c,np.linalg.norm(b-a),np.linalg.norm(c-b),nrm(b-a),nrm(c-b)
def frame_at(s,q):
    x=1 if s=='Left' else -1;a,b,c,L1,L2,d1,d2=arm(s);k=sm((q-L1+.04)/.08);p=a+d1*min(q,L1)+d2*max(q-L1,0);d=nrm(d1*(1-k)+d2*k);out=nrm(np.cross(d,Y)*x*-1);out=out if out[2]>0 else -out;fr=np.cross(d,out);fr=fr if fr[1]<0 else -fr;return p,d,out,fr
HOLE=(.008,.060,1.292,.076)     # arm hole: middle y, half depth, middle z, half height
def arms():
    n=18;t=np.arange(n)*2*np.pi/n;Rb,Tb=G.bones(stand())
    for s,x in(('Left',1),('Right',-1)):
        a,b,c,L1,L2,d1,d2=arm(s);E=L1+L2
        def tube(name,rows,col,sharp=(),cap=(1,1)):
            R=[]
            for q,r,k in rows: p,d,o,f=frame_at(s,q);R.append(p+np.outer(np.cos(t)*r*k,o)+np.outer(np.sin(t)*r,f))
            V,F=loft(np.array(R),cap=cap);return part('pilot',name+s,V,F,col,{s+'LowerArm':1.},S=[e for i in sharp for e in rowedges(i,n)])
        # the sleeve is sewn into the arm hole of the coat: its first rings move with the coat, from there on it follows the arm
        up=(1+np.cos(t))/2
        def edge(sc,off):
            y=HOLE[0]-HOLE[1]*sc*np.sin(t);z=HOLE[2]+HOLE[3]*sc*np.cos(t);f=I(z,T.t[:,0],T.t[:,2]);q=I(z,T.t[:,0],T.t[:,3]);r=(T.cy-y)/np.where(y<T.cy,f,q);u=x*np.arccos(np.clip(np.sign(r)*np.abs(r)**(T.ex/2),-1,1));return T.on(u,z,np.broadcast_to(off,n)),weight(T.at(u,z)),T.normal(u,z)
        def bone(q): k=sm((q-L1+.055)/.11);return {s+'UpperArm':np.full(n,1-k),s+'LowerArm':np.full(n,k)}
        def cross_(q,r,k=1.): p,d,o,f=frame_at(s,q);return p+np.outer(np.cos(t)*r*k,o)+np.outer(np.sin(t)*r,f)
        def mix(w,g): return {**{m:v*(1-g) for m,v in w.items()},s+'UpperArm':w.get(s+'UpperArm',0)+g*np.ones(n)}
        R=[];Wt=[]
        for sc,off,k in((1.06,-.0050,0),(.985,-.0010,0),(.93,.0030+.0055*up,.05),(.88,.0050+.0085*up,.12)): P,w,_=edge(sc,off);R.append(P);Wt.append(mix(w,k))
        # from there the cloth runs in one curve into the arm. The curve is drawn on the standing figure, where the shoulder is seen, and taken back to the resting one
        go=lambda P,w:sum(np.broadcast_to(v,n)[:,None]*(P@Rb[m].T+Tb[m]) for m,v in w.items())
        q1=.150;Wa=bone(q1);P0,P1=go(R[-1],Wt[-1]),go(cross_(q1,.0478),Wa);d0=nrm(P0-go(R[-3],Wt[-3]));d1_=Rb[s+'UpperArm']@d1;ln=np.linalg.norm(P1-P0,axis=1)[:,None];d0=nrm(nrm(d0+[x*.35,0,-.35])*.62+d1_*.55);m0=d0*ln*(.25+.75*up)[:,None];m1=d1_[None]*ln*.9
        for h_ in(.16,.34,.54,.77):
            P=(2*h_**3-3*h_**2+1)*P0+(h_**3-2*h_**2+h_)*m0+(3*h_**2-2*h_**3)*P1+(h_**3-h_**2)*m1;g_=.12+.88*sm(h_/.62);w=mix(edge(.88,0)[1],g_);t_=sum(w.values());w={m:v/t_ for m,v in w.items()};M=sum(np.broadcast_to(v,n)[:,None,None]*Rb[m][None] for m,v in w.items());T_=sum(np.broadcast_to(v,n)[:,None]*Tb[m][None] for m,v in w.items());R.append(np.linalg.solve(M,(P-T_)[...,None])[...,0]);Wt.append(w)
        for q,rr,k in [(q1,.0478,1),(.180,.0478,1),(.205,.0470,1),(.235,.0485,1),(.258,.0470,1),(L1,.0500,1),(.305,.0480,1),(.330,.0490,1),(.375,.0470,1),(.420,.0450,1),(E-.092,.0440,1)]:
            p=frame_at(s,q)[0];g=.0065*np.exp(-((q-L1)/.045)**2);bump=.0095*np.exp(-((q-.290)/.022)**2)*np.maximum(np.cos(t-np.radians(318)),0)**2+.0045*np.exp(-((q-.178)/.016)**2)*np.maximum(np.cos(t-np.radians(345)),0)+(.0050*np.exp(-((q-.235)/.012)**2)+.0045*np.exp(-((q-.330)/.014)**2)-.0040*np.exp(-((q-.262)/.010)**2))*np.maximum(np.cos(t-np.radians(150)),0);R.append(p+(cross_(q,rr,k)-p)*(1+g/.05*np.sin(2*t+q*95)*.5+bump/.05)[:,None]);Wt.append(mix(bone(q),0) if q>.1 else bone(q))
        V,F=loft(np.array(R));names={m for w in Wt for m in w};part('pilot','sleeve'+s,V,F,C['coat'],{m:np.concatenate([np.broadcast_to(w.get(m,0.),n) for w in Wt]) for m in names})
        sleevefolds(s,S.parts[-1])
        P,w,nn=edge(1.0,.0045-.0035*up**6);sd=nrm(np.cross(np.roll(P,-1,0)-np.roll(P,1,0),nn))*.0008;part('pilot','seam',np.concatenate([P+sd,P-sd])+np.tile(nn,(2,1))*.0009,[(i,(i+1)%n,n+(i+1)%n,n+i)[::1 if s=='Left' else -1] for i in range(n)],DEEP,{m:np.tile(np.broadcast_to(v,n),2) for m,v in w.items()},A=np.zeros(2*n),NV=np.tile(nn,(2,1)))      # one thin line, no ink of its own
        tube('cuff',[(E-.105,.0405,1),(E-.104,.0465,1),(E-.060,.0475,1),(E-.0150,.0490,1),(E-.0148,.0435,1),(E-.050,.0400,1)],C['coat'],sharp=(1,3,4))
        W=lambda V:{s+'LowerArm':np.ones(len(V))}
        p,d,o,f=frame_at(s,E-.100);r=.0474;q=p+np.outer(np.cos(t)*r,o)+np.outer(np.sin(t)*r,f);ribbon('cuffband',q,q-p,.0085,.0022,C['gold'],W,closed=True)
        for q_ in(-.044,.0) : pass
        for ang,al in((-62,E-.036),(-62,E-.068)):
            p,d,o,f=frame_at(s,al);g=np.radians(ang);nn=nrm(-o*np.cos(g)*1.+f*np.sin(-g)*0+f*np.sin(np.radians(62)));m=p+nn*.0470;u=nrm(np.cross(nn,d));R=[ring(m+nn*h,u,d,r_,r_,r_,r_,10,2) for h,r_ in((-.004,.0062),(.0030,.0064),(.0055,.0042))];V,F=loft(R);part('pilot','cuffbutton',V,F,C['gold'],W(V),S=rowedges(1,10))
        # the glove's own puffed cuff
        tube('glovecuff',[(E-.045,.0260,1),(E-.030,.0325,1),(E-.018,.0350,.95),(E-.006,.0345,.93),(E+.0,.0305,.90),(E+.006,.0340,.86),(E+.018,.0320,.80),(E+.026,.0270,.72)],C['glove'])
def hands():
    for p in grab(S.hands):
        s='Left' if any(k.startswith('Left') for k in p['W']) else 'Right';p['V']=J[s+'Hand']+(p['V']-TJ[s+'Hand'])*1.10;p['C']=[C['glove']]*len(p['F'])
# ---------------------------------------------------------------- legs
def legs():
    n=18;rows=[(1.090,-.050,.108,.078,.072),(1.030,-.050,.118,.084,.084),(.965,-.050,.131,.090,.103),(.905,-.040,.142,.092,.111),(.862,-.018,.147,.091,.108),(.832,.005,.147,.088,.101),(.78,.013,.146,.083,.092),(.70,.024,.146,.076,.082),(.62,.031,.147,.069,.073),(.560,.035,.1485,.064,.067),(.520,.036,.1505,.063,.063),(.492,.038,.1500,.061,.062),(.468,.036,.1515,.0615,.064),(.446,.041,.1480,.058,.061),(.424,.046,.142,.053,.056),(.400,.050,.138,.048,.050)]
    for s,x in(('Left',1),('Right',-1)):
        R=[]
        for i,(z,a,b,f,bk) in enumerate(rows): h=(b-a)/2;R.append(ring((x*(a+b)/2,.002,z),X,Y,h,h,f,bk,n,2.5 if z>.84 else 2.15))
        V,F=loft(R);z=V[:,2];k=sm((.495+.05-z)/.10);h=sm((z-.79)/.10);cl=[C['trouser']]*len(F)
        def crease(pts,w):
            P=[];Q=[]
            for a_,z_ in pts:
                q=[I(z_,[u[0] for u in rows][::-1],[u[k_] for u in rows][::-1]) for k_ in(1,2,3,4)];c=np.array([x*(q[0]+q[1])/2,.002,z_]);hh=(q[1]-q[0])/2;a_=np.radians(a_)*x;e=2/(2.5 if z_>.84 else 2.15);v=np.array([np.sign(np.sin(a_))*abs(np.sin(a_))**e*hh,-np.sign(np.cos(a_))*abs(np.cos(a_))**e*(q[2] if np.cos(a_)>0 else q[3]),0]);P.append(c+v);Q.append(v/[hh*hh,q[2]**2,1])
            P,Q=np.array(P),nrm(Q);z0=P[:,2];kk=sm((.495+.05-z0)/.10);h_=sm((z0-.79)/.10);W_={'Hips':np.repeat(h_,4),s+'UpperLeg':np.repeat((1-h_)*(1-kk),4),s+'LowerLeg':np.repeat((1-h_)*kk,4)};ribbon('crease',P+Q*.0006,Q,w,.0009,'#17171f',lambda V:W_)['A'][:]=0
        TP=np.array([.0004,.0024,.0024,.0004])
        for pts in(([(62,.852),(38,.838),(12,.824),(-18,.812)],[(58,.815),(32,.806),(4,.800),(-24,.798)],[(48,.76),(46,.66),(44,.57),(46,.47)]) if x<0 else ([(-30,.806),(-4,.814),(22,.826),(46,.842)],[(-30,.785),(-6,.778),(16,.766),(34,.752)])): crease(pts,TP)
        crease([(-46,.474),(-18,.462),(12,.458),(42,.466)],TP)
        part('pilot','leg'+s,V,F,cl,{'Hips':h,s+'UpperLeg':(1-h)*(1-k),s+'LowerLeg':(1-h)*k})
def fly():
    def y(x,z): a,b,f=(I(z,[.862,.905,.965,1.03],q) for q in([-.018,-.040,-.050,-.050],[.147,.142,.131,.118],[.091,.092,.090,.084]));h=(b-a)/2;return .002-f*(1-min(abs((x-(a+b)/2)/h),1)**2.5)**.4
    for pts in([(-.016,1.03),(-.016,.98),(-.016,.930),(-.010,.912),(.001,.900)],[(.001,1.03),(.001,.96),(.001,.900),(.002,.872)]):
        P=np.array([[x,y(abs(x),z)-.0004,z] for x,z in pts]);ribbon('fly',P,[(0,-1,0)]*len(P),.0022,.0008,'#17171f',{'Hips':1.})['A'][:]=0
def boots():
    n=18
    for s,x in(('Left',1),('Right',-1)):
        a=J[s+'Foot'];fd=nrm(np.array([x*.20,-1,0]));sd=np.array([-fd[1],fd[0],0]);kn=J[s+'LowerLeg']
        #  forward, height, tilt, half width, front, back
        q=[(0,.418,0,.0500,.0530,.0560),(0,.431,0,.0535,.0570,.0600),(0,.4312,0,.0580,.0615,.0640),(0,.390,0,.0590,.0620,.0665),(0,.330,0,.0565,.0580,.0655),(0,.265,0,.0505,.0515,.0580),(0,.205,0,.0435,.0450,.0490),(0,.172,3,.0405,.0425,.0445),(.001,.158,4,.0425,.0455,.0470),(.002,.140,8,.0405,.0450,.0455),(.006,.118,20,.0415,.0480,.0500),(.018,.094,42,.0405,.0490,.0880),(.046,.070,66,.0410,.0415,.0700),(.080,.054,78,.0430,.0350,.0430),(.114,.044,84,.0435,.0280,.0330),(.144,.037,88,.0400,.0220,.0270),(.168,.032,92,.0310,.0160,.0210),(.183,.0285,95,.0150,.0085,.0150)]
        R=[]
        for f,h,t,w,fr,bk in q:
            t=np.radians(t);d=fd*np.cos(t)+Z*np.sin(t);k=np.clip((h-.110)/(.495-.110),0,1);f=f*.91;c=np.array([a[0]+(kn[0]-a[0])*k,a[1]+(kn[1]-a[1])*k,0])+fd*f+Z*h;R.append(ring(c,sd,-d,w,w,fr,bk,n,2.2))
        R=np.array(R);R[...,2]=np.maximum(R[...,2],.0125);V,F=loft(R);g=(V-np.array([a[0],a[1],0]))@fd;k=sm((.140-V[:,2]+.02)/.05)*sm((g+.2)/.1);toe=sm((g-.100)/.05)*(V[:,2]<.12);W={s+'LowerLeg':1-k,s+'Foot':k*(1-toe),s+'Toes':k*toe};part('pilot','boot'+s,V,F,C['boot'],W,S=rowedges(1,n)+rowedges(2,n));BV=V;BT=np.array([(q_[0],q_[i],q_[i+1]) for q_ in F for i in range(1,len(q_)-1)])
        O=np.array([a[0],a[1],0]);n2=22;t=np.linspace(0,2*np.pi,n2,endpoint=False);out=[]
        for u in t: c,sn=-np.cos(u),np.sin(u);ex=np.interp(c,[-.2,.3],[.82,1.]);L=.119 if c>0 else .108;w=.0385+.0065*np.clip(c,0,1)-.0105*np.exp(-((c+.15)/.3)**2);out.append(O+fd*(.058+L*np.sign(c)*abs(c)**ex)+sd*(w*np.sign(sn)*abs(sn)**ex))
        out=np.array(out);g=(out-O)@fd;heel=sm((.022-g)/.010);hc=sm((.030-g)/.060)[:,None];lo=out+Z*(.015*(1-heel)*sm((.075-g)/.05))[:,None]*1.;V,F=loft([lo,out+Z*(.0115+.022*hc),out-(out-out.mean(0))*.06+Z*(.0145+.026*hc)]);g=(V-O)@fd;toe=sm((g-.100)/.05);part('pilot','sole'+s,V,F,C['sole'],{s+'Foot':1-toe,s+'Toes':toe},S=rowedges(0,n2)+rowedges(1,n2))
        def ray(o,d):
            """the outermost place where the ray leaves the boot, and the way outwards there"""
            A,B_,C_=BV[BT[:,0]],BV[BT[:,1]],BV[BT[:,2]];e1,e2=B_-A,C_-A;h=np.cross(d,e2);q_=(e1*h).sum(1);q_=np.where(np.abs(q_)<1e-14,1e-14,q_);w_=o-A;u=(w_*h).sum(1)/q_;g_=np.cross(w_,e1);v=(g_@d)/q_;k_=(e2*g_).sum(1)/q_;ok=(u>=-1e-6)&(v>=-1e-6)&(u+v<=1+1e-6)&(k_>0);j=np.where(ok,k_,-1).argmax();m_=nrm(np.cross(e1[j],e2[j]));return o+d*k_[j],m_*np.sign(m_@d)
        def light(pts,w,col='#6d5b4f',foot=False,lift=.0009):
            """a light or a dark fold as the drawing has it. On the leg: degrees from the front towards the outside, height; on the foot: forward, to the outside"""
            L=[]
            for p_,q_ in pts:
                if foot: L.append(ray(np.array([a[0],a[1],.030])+fd*p_+sd*x*q_,Z))
                else: k_=np.clip((q_-.110)/.385,0,1);L.append(ray(np.array([a[0]+(kn[0]-a[0])*k_,a[1]+(kn[1]-a[1])*k_,q_]),fd*np.cos(np.radians(p_))+sd*x*np.sin(np.radians(p_))))
            P=np.array([l[0]+l[1]*lift for l in L]);N_=np.array([l[1] for l in L]);t_=nrm(np.gradient(P,axis=0));e_=np.cross(N_,t_);w=np.array(w)[:,None]/2;n_=len(P);V=np.vstack([P+e_*w,P-e_*w]);F=[(i,n_+i,n_+i+1,i+1) for i in range(n_-1)];kk=sm((.140-V[:,2]+.02)/.05);part('pilot','shine',V,F,col,{s+'LowerLeg':1-kk,s+'Foot':kk},A=np.zeros(len(V)),NV=np.vstack([N_,N_]))
        g0=-14 if x<0 else -2
        light([(g0,.402),(g0,.372),(g0+1,.335),(g0+2,.295),(g0+3,.255)],[.004,.0085,.0095,.007,.001]);light([(g0+4,.225),(g0-9,.206),(g0+6,.192),(g0-8,.174),(g0+2,.160)],[.001,.0045,.005,.0045,.001]);light([(g0+30,.200),(g0+14,.182),(g0+26,.166)],[.001,.003,.001],'#2a201d')
        light([(.106,-.026),(.122,-.024),(.137,-.017),(.147,-.005)],[.001,.008,.0085,.001],foot=True);light([(.092,-.030),(.100,-.010),(.099,.012),(.090,.030)],[.001,.0026,.0026,.001],'#2a201d',foot=True)
        # strap over the instep, buckle outside
        m=16;c=O+fd*.010+Z*.108;T_=np.radians(24);d=fd*np.cos(T_)+Z*np.sin(T_);p=np.array([ray(c,nrm(q_-c))[0]+nrm(q_-c)*.0006 for q_ in ring(c,sd,-d,.04,.04,.05,.05,m,2.)]);ribbon('bootstrap',p,p-c,.017,.0030,C['bootB'],{s+'Foot':1.},closed=True);o=sd*x;i=(p@o).argmax();S.buckle(p[i]+o*.0035,o,Z,.020,.025,{s+'Foot':1.},col='goldB',t=.005)
        # small pull strap with buckle at the top, inside
        o=-sd*x;c=np.array([kn[0]+(a[0]-kn[0])*.2,kn[1]+(a[1]-kn[1])*.2,0]);ribbon('pull',[c+o*(r_)+Z*z for z,r_ in((.424,.0585),(.395,.0592),(.366,.0580))],[o]*3,.014,.0035,C['bootB'],{s+'LowerLeg':1.});S.buckle(c+o*.0625+Z*.413,o,Z,.014,.012,{s+'LowerLeg':1.},col='goldB',t=.003)
# ---------------------------------------------------------------- soup pot
POT=np.array([-.012,-.262,.970])     # middle of its bottom when she stands
HL=(np.array([.158,.050,.040]),np.array([-.158,.050,.040]))     # her wrists, from there
def pot():
    """made where she holds it, then hung on her left hand"""
    n=28;n0=len(S.parts);O=POT;W={'LeftHand':1.};up=lambda pr:loft([ring(O+Z*z,X,Y,r,r,r,r,n,2) for r,z in pr])
    V,F=up([(.074,-.004),(.092,0),(.1005,.014),(.1025,.045),(.1035,.112)]);part('pot','potbody',V,F,C['pot'],W)
    V,F=up([(.1035,.1085),(.1105,.110),(.1125,.116),(.1105,.122),(.1040,.1245),(.0960,.1290),(.0700,.1390),(.0400,.1460),(.0140,.1490)]);part('pot','lid',V,F,C['pot'],W,S=rowedges(4,n))
    V,F=up([(.0700,.1375),(.0715,.1405),(.0690,.1405),(.0680,.1385)]);part('pot','lidline',V,F[:-2]+F[-2:],C['potB'],W,A=np.zeros(len(V)))
    V,F=loft([ring(O+Z*z,X,Y,r,r,r,r,14,2) for r,z in((.011,.147),(.010,.158),(.0215,.166),(.0225,.171),(.0190,.176),(.0100,.1775))]);part('pot','knob',V,F,C['knob'],W)
    e=np.array([np.cos(np.radians(HA)),np.sin(np.radians(HA)),0]);g=np.array([-e[1],e[0],0])
    for x in(1,-1):
        a=np.linspace(-1,1,9)*np.pi/2;c=O+Z*.098+e*x*.096;P=[c+e*x*(.036*np.cos(u)**.7 if np.cos(u)>1e-6 else 0)+g*.040*np.sin(u) for u in a];R=[]
        for i,p in enumerate(P): q=nrm(P[min(i+1,8)]-P[max(i-1,0)]);v=np.cross(q,Z);R.append(ring(p,v,Z,.0082,.0082,.0068,.0068,8,2))
        V,F=loft(R);part('pot','handle',V,F,C['pot'],W)
    # the light on the enamel, as drawn: a tall one on the side of the lamp
    for a0,w,col in((-38,8,'#d9705f'),(-22,2.0,'#d05a4b')):
        R=[]
        for r,z in((.1036,.022),(.1040,.070),(.1043,.102)): R.append([O+Z*z+np.array([np.sin(b),-np.cos(b),0])*rr for b,rr in((np.radians(a0-w),r),(np.radians(a0+w),r),(np.radians(a0+w),r-.003),(np.radians(a0-w),r-.003))])
        V,F=loft(R);part('pot','shine',V,F,col,W,A=np.zeros(len(V)))
    Rb,Tb=G.bones(stand())
    for p in S.parts[n0:]: p['V']=(p['V']-Tb['LeftHand'])@Rb['LeftHand']
HA=14.     # how far the handles are turned
def head():
    import vhead as VH
    SK=VH.SKIN
    for p in VH.head():
        V=p['V']+HEAD;n=len(V);W={'Head':1.}
        if p['name']=='skull': z=V[:,2];k=sm((np.where(V[:,1]>0,1.475,1.452)-z)/.05);k=np.where((V[:,1]<-.055)&(z>1.440),0,k);c=sm((1.405-z)/.04);W={'Head':1-k,'Neck':k*(1-.5*c),'UpperChest':k*.5*c}
        q=part('head',p['name'],V,p['F'],p['C'],W,A=p.get('A',np.zeros(n)) if p['name']!='ear' else np.zeros(n),NV=p.get('NV'),UV=p.get('UV'),S=p.get('S'))
        if p.get('nface'): q['nface']=p['nface']
def thinlining():
    """the lining between the waist and the collar is never seen: fewer triangles there, the body stays closed"""
    import thin
    p=coat.made[0];n=len(coat.made[1]);z=p['V'][:,2];i=[k for k,q in enumerate(S.parts) if q is p][0];S.parts[i]=thin.thinbody(p,np.nonzero((np.arange(len(z))>=n)&(z>1.10)&~((z>1.27)&(p['V'][:,1]<.02)))[0],620)[0]
def build():
    S.parts.clear();legs();fly();boots();coat();trims();coatfolds();front();brooch();neck();collar();straps();pockets();arms();hands();pot();head();thinlining();return S.parts
# ---------------------------------------------------------------- poses
def feet(D,A,root,l,r,tl=8,tr=-52,kl=.7,kr=.6):
    A['LeftFoot']=rz(tl);A['RightFoot']=rz(tr);A['LeftToes']=A['LeftFoot'];A['RightToes']=A['RightFoot'];limb(D,A,root,'RightUpperLeg','RightLowerLeg','RightFoot',r,(kr,-1,0));limb(D,A,root,'LeftUpperLeg','LeftLowerLeg','LeftFoot',l,(kl,-1,0))
def hold(D,A,root,at):
    """both hands round the lower half of the pot"""
    for s,x,h in(('Left',1,HL[0]),('Right',-1,HL[1])):
        limb(D,A,root,s+'UpperArm',s+'LowerArm',s+'Hand',at+h,(x*.42,.75,-.70));hand(A,s,(x*-.42,-.82,-.34),(x*-.80,.30,.42));curl(D,s,26,34,-6,12)
def asdrawn():
    """the turn of the head that shows it from the drawing's side just as the drawing does"""
    import vform as F
    c=np.radians(YAW);cam=np.stack([[np.cos(c),np.sin(c),0],[-np.sin(c),np.cos(c),0],[0,0,1.]]);own=np.stack([F.ROWU/F.s_,F.VIEW,-F.ROWV/F.s_]);U,_,Vt=np.linalg.svd(cam.T@own);return U@Vt
def stand():
    """as drawn: weight on her right leg, the pot held in front of her"""
    D={'Hips':ry(-1.5),'Spine':ry(2.2)@rx(-1),'Chest':ry(1.6)@rx(-2),'UpperChest':ry(.4)@rx(1),'Neck':rx(3),'Head':rx(-1)};A={'Head':asdrawn()};root=np.array([-.018,0,-.006]);feet(D,A,root,(.184,-.050,.110),(-.092,.055,.110));hold(D,A,root,POT);return D,A,root
def caught():
    """found out: shoulders up, the pot drawn close, the head turned a little away"""
    D={'Hips':rx(1),'Spine':rx(2),'Chest':rx(3),'UpperChest':rx(2),'Neck':rx(1)@rz(-4),'Head':rx(2)@rz(-6)@ry(-3),'LeftShoulder':ry(-9),'RightShoulder':ry(9)};A={};root=np.array([-.010,.012,-.008]);feet(D,A,root,(.110,-.045,.110),(-.110,.040,.110),6,-24,.15,-.15);hold(D,A,root,POT+[.018,.022,.030]);return D,A,root
GRIP,DROP=.325,(.300,-.110)
def hang():
    """lies almost level under the kite as Tam does: arms forward to the bar, head up, legs behind"""
    D={'Hips':rx(80),'Spine':rx(-6),'Chest':rx(-8),'UpperChest':rx(-7),'Neck':rx(-20),'Head':rx(-24),'LeftShoulder':rz(6)@ry(-8),'RightShoulder':rz(-6)@ry(8)};A={};root=np.zeros(3);R,Tr=G.fk(D,A,root);h=R['Hips']@J['Hips']+Tr['Hips'];dn=R['Hips']@np.array([0,0,-1.]);fw=R['Hips']@np.array([0,-1.,0])
    for s,x in(('Left',1),('Right',-1)):
        sh=R[s+'UpperArm']@J[s+'UpperArm']+Tr[s+'UpperArm'];limb(D,A,root,s+'UpperArm',s+'LowerArm',s+'Hand',(x*(GRIP+.005),sh[1]-DROP[0],sh[2]+DROP[1]),(x*1.,.25,-.55));hand(A,s,(x*-.05,-1,.10),(0,-.10,-1));curl(D,s,72,78,30,30)
        limb(D,A,root,s+'UpperLeg',s+'LowerLeg',s+'Foot',tuple(np.array([x*(.105+.015*(x>0)),*(h+dn*(.818 if x<0 else .814)-fw*(.012 if x<0 else -.004))[1:]])),(x*.15,-.1,-1));A[s+'Foot']=A[s+'LowerLeg']@rx(40);A[s+'Toes']=A[s+'Foot']@rx(6)
    return D,A,root
POSES=dict(stand=stand,hang=hang,caught=caught)
def close():
    import toon as TN
    from PIL import Image
    P=build();R,Tr=G.bones(stand());M=TN.merge(G.moved(P,R,Tr));f=Image.open(HERE+'/vesna_face_calm.png');o=Image.new('RGB',(2400,1600));k=0
    for c,sp,az,el in(((0,0,1.36),.42,23,2),((0,0,1.36),.42,-50,15),((0,0,1.36),.42,150,15),((-.01,-.22,1.0),.44,23,2),((-.01,-.22,1.0),.44,-30,30),((0,0,.12),.42,60,10)): o.paste(TN.view(M,az,el,np.array(c),sp,800,800,face=f,line=3),(800*(k%3),800*(k//3)));k+=1
    o.save(HERE+'/_close.png')
def farparts():
    """which parts the version for far away is made of and how many triangles each may keep. Every part is made simple on its own; what lies on the coat stands off it a little more, because a coarse coat would come through"""
    want=dict(legLeft=110,legRight=110,bootLeft=90,bootRight=90,soleLeft=24,soleRight=24,coat=530,button=10,goat=40,strap=136,collar=110,inner=40,neck=36,sleeveLeft=150,sleeveRight=150,cuffLeft=40,cuffRight=40,cuffband=30,glovecuffLeft=44,glovecuffRight=44,palmLeft=32,palmRight=32,finger=24,thumbLeft=20,thumbRight=20,skull=315,ear=26,mass=310,bun=150,wisp=24);out=[];gl=0
    for p in build():
        n=sum(len(f)-2 for f in p['F']);k=p['name'];V=p['V'];size=np.ptp(V,0).max()
        if p['obj']=='pot': continue
        if k in('shade','fold') and size>.20 or k=='trim':
            c=np.array([0,.004,0]);d=(V-c)*[1,1,0];p=dict(p,V=V+d/np.linalg.norm(d,axis=1)[:,None]*(.0030 if k=='trim' else .0045));w=int(n*(.38 if k=='trim' else .45))
        elif k=='bell': w=max(8,int(n*.16))
        elif k=='glint':
            gl+=1
            if gl>1: continue
            p=dict(p,V=V+p['NV']*.0025);w=130
        elif k in want: w=want[k]
        else: continue
        out.append((dict(p,A=np.zeros(len(V))),w,None))
    return out
def parts():
    pick=lambda P:[{k:p.get(k) for k in('obj','name','V','F','C','A','S','W','UV','NV','nface','posed')} for p in P];FP=[(pick([p])[0],n,c) for p,n,c in farparts()];P=build();o=dict(name='vesna',far=FP,parts=pick(P),J=J,PAR=S.PAR,ORD=G.ORD,poses={n:G.bones(f()) for n,f in POSES.items()},objects=['pilot','head','pot'],face=HERE+'/vesna_face_calm.png');o['poses']['rest']=G.bones(({},{},np.zeros(3)));pickle.dump(o,open(HERE+'/parts.pkl','wb'))
def look(only=None):
    import toon as TN
    from PIL import Image
    from collections import Counter
    P=build();c=Counter()
    for p in P: c[p['name'].replace('Left','').replace('Right','')]+=TN.tris([p])
    print('tris',TN.tris([p for p in P if p['obj']!='pot']),'pot',TN.tris([p for p in P if p['obj']=='pot']),c.most_common())
    for p in P:
        d=[(f[i],f[(i+1)%len(f)]) for f in p['F'] for i in range(len(f))];s=set(d);bad=[k for k in d if (k[1],k[0]) not in s]
        if (bad and p['name'] not in('lines','glint')) or not np.isfinite(p['V']).all(): print('open',p['name'],len(bad))
    f=Image.open(HERE+'/vesna_face_calm.png');d=Image.open('/home/user/game-studio/project/kitewake/new-designs/vesna-gemini.png').convert('RGB')
    R,Tr=G.bones(stand());M=TN.merge(G.moved(P,R,Tr));k=1152*MPP
    if only!='poses':
        # the drawing's own view: same size, same middle
        m=np.array([0,0,1.30]);y0=576+int(round((1.30-(1.447-(576-249.2)*MPP))/MPP));im=TN.view(M,YAW,0,m,2304*MPP,864,2304,face=f,persp=5.).crop((0,576+0+(576-y0)*-1-0,864,0)) if 0 else TN.view(M,YAW,0,m,2304*MPP,864,2304,face=f,persp=8.);yc=249.2+(1.447-1.30)/MPP;im=im.crop((0,int(1152-yc),864,int(1152-yc)+1152));m=np.array([0,0,.89]);o=Image.new('RGB',(864,1152),(227,227,227));o.paste(im,(8,0));q=Image.new('RGB',(864*3,1152));q.paste(d,(0,0));q.paste(o,(864,0));q.paste(Image.blend(d,o,.5),(1728,0));q.save(HERE+'/_draw.png')
        ov=Image.new('RGB',(2400,1200));
        for i,az in enumerate((0,90,180,-90)): ov.paste(TN.view(M,az,3,m,k,600,1200,face=f),(600*i,0))
        ov.save(HERE+'/_turn.png')
    if only!='draw':
        o=Image.new('RGB',(2400,1500))
        for i,(ps,az,el) in enumerate(((caught,23,3),(caught,-60,8),(caught,150,8),(stand,-35,35),(hang,20,5),(hang,-20,40),(hang,90,5),(hang,180,30))):
            R,Tr=G.bones(ps());Q=[p for p in G.moved(P,R,Tr) if not(ps is hang and p['obj']=='pot')];c=np.mean([p['V'].mean(0) for p in Q if p['name'] in('coat',)],0);o.paste(TN.view(TN.merge(Q),az,el,c+[0,0,.12 if ps is not hang else 0],1.5 if ps is hang else 1.8,600,750,face=f),(600*(i%4),750*(i//4)))
        o.save(HERE+'/_poses.png')
if __name__=='__main__': {'parts':parts,'look':look,'draw':lambda:look('draw'),'poses':lambda:look('poses'),'close':close}[sys.argv[1]]()
