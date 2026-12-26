# Timber houses on stone columns, with pine.png, basalt.png and Mind the Goat's shingle.png. Used by breath.py and breath_row.py.
import os,math,numpy as np
import parts; from parts import *
from wood import Wood,Roof,nm,tone,framed
from plaster import plate,bar,level,Plaster
HERE=os.path.dirname(os.path.abspath(__file__)); parts.PICTURES=HERE; parts.FILES={'wall':'pine.png','roof':os.path.join(HERE,'..','goat-house','shingle.png'),'worn':'basalt.png'}
OAK='wall:#ffffff@t'; OAKG='wall:#d6dadc@t'; DARKW='paint:#4b4039'; IRONS='paint:#565a60'; PANE='paint:#3a4752'; COL='worn:#ffffff@f'; ROCK='paint:#63666b'; SNOW='paint:#dfe6ec'
FRONT_W=(.79,.855,.875); FRONT_C=(.80,.81,.80); SIDE_C=(.95,.915,.84) # colour of the light in the picture: the gable cool, the long side warm
G_=lambda y=0.:(V(0,y,0),V(1,0,0),V(0,-1,0))
class Pine(Wood):
    """tags of wood.py; @k<n> standing boards that begin at n, @c chimney stones; worn: what o['field'] says"""
    _volume=Plaster._volume
    def uv(s,c,p,fn,o):
        if c[:4]=='worn': return (.80,.75) if s.flat else o['field'](p,fn)
        if s.flat and c[:4]=='wall': return dict(k=(.30,.415),c=(.02,.075),t=(.62,.905)).get(c.split('@')[1][0],(.62,.905))
        t=c.split('@')[1] if '@' in c else ''
        if t[:1]=='k': a=p[1] if abs(fn[0])>=abs(fn[1]) else p[0]; return ((p[2]+float(t[1:]))/4,(1+min(1.746,max(.004,a-float(t[1:]))))/4)
        if t[:1]=='c': a=p[1] if abs(fn[0])>=abs(fn[1]) else p[0]; return ((a*.85+.3)/4,min(.996,max(.004,abs(p[2]-o['z0'])))/4)
        return Wood.uv(s,c,p,fn,o)
def fields(o,step=1.75,x0=0.):
    """cut a board wall every 1.75 m, where the picture of the boards ends; no line is drawn there"""
    bm=bmesh.new(); w=[bm.verts.new(p) for p in o['v']]; names=sorted(set(o['c']))
    for q,c in zip(o['f'],o['c']): bm.faces.new([w[i] for i in q]).material_index=names.index(c)
    lo,hi=o['v'].min(0),o['v'].max(0)
    for ax,off in ((0,x0),(1,0.)):
        for k in range(math.floor((lo[ax]-off)/step),math.ceil((hi[ax]-off)/step)+1):
            z=off+k*step
            if lo[ax]+.01<z<hi[ax]-.01: bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=[z if i==ax else 0 for i in range(3)],plane_no=[1. if i==ax else 0 for i in range(3)],dist=1e-5)
    bm.verts.index_update(); bm.normal_update(); o['v']=np.array([q.co[:] for q in bm.verts]); F=[]; C=[]
    for f in bm.faces:
        c=names[f.material_index]; n=f.normal; F.append([q.index for q in f.verts])
        if c.endswith('@k'): m=f.calc_center_median(); a,off=(m[1],0.) if abs(n[0])>abs(n[1]) else (m[0],x0); c+='%.3f'%(off+step*math.floor((a-off)/step))
        C.append(c)
    o['f'],o['c']=F,C; bm.free(); return o
class Kick(Roof):
    """a shingle roof whose slope is steeper at the ridge. P: (level distance from the ridge, height of the boards)"""
    def __init__(R,h,xr,P,y0,y1,sag=.08): Roof.__init__(R,h,xr,P[0][1],1.3,P[-1][0],y0,y1,(),sag); R.P=np.array(P,float); R.S=np.r_[0,np.cumsum(np.hypot(*np.diff(R.P,axis=0).T))]
    def z(R,d): a,b=R.P[-2:]; return float(np.interp(d,*R.P.T)) if d<=b[0] else b[1]+(d-b[0])*(b[1]-a[1])/(b[0]-a[0])
    def on(R,g,d,y,q): s=(R.z(max(0,d-.12))-R.z(d+.12))/(d+.12-max(0,d-.12)); l=math.hypot(1,s); return V(R.xr+g*(d+q*s/l),y,R.z(d)+q/l)
    def at(R,s): return float(np.interp(s,R.S,R.P[:,0])) # level distance for a way along the slope
    def knots(R,cut=.05): return list(R.P[:-1,0])+[R.e-cut]
    def deck(R,c=DARKW,th=.08,parts=2):
        D=R.knots(); n=len(D)
        for g in (1,-1):
            v=[R.on(g,d,y,q)*(1,1,1) for y in np.linspace(R.y0+.05,R.y1-.05,parts+1) for d,q in [(d,0.) for d in D]+[(d,-th) for d in D[::-1]]]; m=2*n
            for i in range(0,len(v),m): v[i][0]=v[i+m-1][0]=R.xr+g*.004
            o=R.h.solid(v,[tuple(range(m)),tuple(range(len(v)-m,len(v)))[::-1]]+[(m*i+j,m*i+(j+1)%m,m*i+m+(j+1)%m,m*i+m+j) for i in range(parts) for j in range(m)],c); R.h._volume(o); nm(R.drop(o),'boards')
    def rows(R,n,per=3,w=.385,sides=(1,-1),tones=('ffffff','f4efea','fff6ec')):
        for g in sides:
            for r in range(n): a,b=(R.at(R.S[-1]*q/n) for q in (r,r+1)); row(R.h,lambda d,y,q,g=g:R.on(g,d,y,q),max(.09,a-.05),b+(.03 if r==n-1 else 0),R.y0,R.y1,per,w,tones,r,R.drop)
    def edge(R,g,y0,y1,deep=.19,top=.05,c=OAK):
        D=[.02]+R.knots(-.01)[1:]; a=[R.on(g,d,0,top) for d in D]+[R.on(g,d,0,top-deep) for d in D[::-1]]; a[0][0]=a[-1][0]=R.xr+g*.004; o=R.h.prism([(p[0],p[2]) for p in a],'y',y0,y1,c); R.h._volume(o); o['ax']=V(g*.62,0,-.78); return nm(R.drop(o),'verge')
def row(h,on,top,end,y0,y1,per,w,tones,r,drop=lambda o:o):
    """one course of shingles, laid in pieces that show `per` shingles each"""
    n=max(1,round((y1-y0)/w)); k=per if r%2 else per-1; y=y0; first=True
    while n>0:
        m=min(n,k if first else per); m=m if n-m!=1 else m+1; m=min(m,4,n); first=False; b=y+(y1-y)*m/n; e=end+h.u(-.022,.022); t=h.u(-.006,.006); s=h.u(-.012,.012)
        v=[on(d+(s if d==e and q==1 else 0),yy,q0+(.045 if q else 0)) for d,q0 in ((top,-.048),(e,.052+t)) for yy in (y+.002,b-.002) for q in (0,1)]
        o=h.solid(v,[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)],'roof:#'+tones[int(h.r.integers(len(tones)))]); h._volume(o); c0=int(h.r.integers(9-m)); j=int(h.r.integers(5)); U=[((c0+(m-.015 if i%4>=2 else .015))/8,1-(j+(.012 if i<4 else .985))/5) for i in range(8)]
        o['uv']=lambda p,fn,o=o,U=U:U[int(((o.get('v0',o['v'])-p)**2).sum(1).argmin())]; o['q']=lambda p:True; nm(drop(o),'shingle'); y=b; n-=m
def columns(h,x0,x1,y0,y1,z0,z1,w=.46,out=.07,c=COL,cuts=None,jit=.05,floor=-2.):
    """a wall of stone columns: every column a broad face with a flank on both sides. x0..x1, y0..y1: the bottom of the grooves"""
    S=[]; P=[]; T=[(V(x0,y0,0),V(x1,y0,0),V(0,-1,0)),(V(x1,y0,0),V(x1,y1,0),V(1,0,0)),(V(x1,y1,0),V(x0,y1,0),V(0,1,0)),(V(x0,y1,0),V(x0,y0,0),V(-1,0,0))]
    for i,(A,B,N) in enumerate(T):
        L_=np.linalg.norm(B-A); U_=(B-A)/L_; n=round(L_/w); t=[0]+[L_*k/n+h.u(-jit,jit) for k in range(1,n)]+[L_]; t=cuts[i] if cuts and i in cuts else t; S.append((A,U_,N,t))
        for k,(a,b) in enumerate(zip(t,t[1:])):
            if k: P.append(A+U_*a)
            if k: P.append(A+U_*(a+.075)+N*out)
            if k<len(t)-2: P.append(A+U_*(b-.075)+N*out)
        P.append(B+U_*out+N*out)
    m=len(P); o=h.solid([V(p[0],p[1],z) for z in (z0,z1) for p in P],[tuple(range(m))[::-1],tuple(range(m,2*m))]+[(j,(j+1)%m,m+(j+1)%m,m+j) for j in range(m)],[ROCK,ROCK]+[c]*m); h._volume(o)
    def field(p,fn):
        if abs(fn[2])>.7: return (.80,.75)
        i=max(range(4),key=lambda i:fn@S[i][2]); A,U_,N,t=S[i]; a=(V(*p)-A)@U_-(fn@U_)*.03; k=min(len(t)-2,max(0,int(np.searchsorted(t,a))-1)); u=((V(*p)-A)@U_-t[k])/(t[k+1]-t[k]); s=(k*5+i*2)%6; return ((100*s+3+94*min(1,max(0,u)))/1024,min(.998,max(.002,(p[2]-floor+.04)/4.85)))
    o['field']=field; o['S']=S; return nm(o,'columns')
def light(h,FRONT_W=FRONT_W,FRONT_C=FRONT_C,SIDE_C=SIDE_C):
    """the light of the picture on the front gable and on the long side"""
    if h.flat: # plain faces take the mean tone of their picture, lines included
        for o in h.solids: o['c']=[tone(c,.84 if c.endswith('@c') else .93) if c[:4]=='wall' else c for c in o['c']]
    for o in h.solids:
        for i,(f,c) in enumerate(zip(o['f'],o['c'])):
            q=o['v'][f]; n=sum(np.cross(q[k],q[(k+1)%len(f)]) for k in range(len(f))); l=np.linalg.norm(n)
            if c[:4]=='wall' and n[1]<-.75*l: o['c'][i]=tone(c,FRONT_W)
            if c[:4]=='worn' and c[-1:]=='f': o['c'][i]=tone(c,FRONT_C if n[1]<-.6*l else SIDE_C)
def snow(h,on,L_,th=.03):
    """thin patches of old snow. L_: (d, y, half depth, half width)"""
    for d,y,a,b in L_: P=[(d+a*math.sin(t)*h.u(.6,1.1),y+b*math.cos(t)*h.u(.8,1.1)) for t in np.linspace(0,2*math.pi,8)[:-1]]; v=[on(*p,q) for q in (.0,th) for p in P]; o=h.hull(v,SNOW); nm(o,'snow'); o['q']=lambda p:True
def leaf(h,pl,c,r,zs,tone_='ffffff',n=9,t=.05,z0=0.):
    """arched door leaf with two pointed straps and a ring"""
    O,U_,N=pl; o=plate(h,pl,[(c-r-.02,z0-.03),(c+r+.02,z0-.03)]+[(c+(r+.02)*math.cos(a),zs+(r+.02)*math.sin(a)) for a in np.linspace(0,math.pi,n)],-t,0.,'worn:#%s@d'%tone_,'door'); H=(zs+r-z0)/2.28
    o['field']=lambda p,fn:((620+170*min(1.29,max(.01,((V(*p)-O)@U_-c+r)/(2*r)*1.3)))/1024,(.02*170+170*min(2.31,max(.0,(p[2]-z0)/H)))/1024); ends(h,pl,c-r+.03,r*1.35,z0+.42,zs*.98+.0*z0); q=c+r*.62; z=z0+1.0
    nm(h.tube([O+U_*(q+.075*math.sin(a))+N*.045+V(0,0,z-.09-.10*math.cos(a)) for a in np.linspace(0,2*math.pi,7)],.017,IRONS,3),'iron'); bar(h,pl,q-.035,q+.035,-.02,.06,z-.03,z+.10,IRONS,'iron')
def ends(h,pl,a,l,*zs):
    for z in zs: plate(h,pl,[(a,z-.055),(a+l*.84,z-.04),(a+l*.88,z-.085),(a+l,z+.0),(a+l*.88,z+.085),(a+l*.84,z+.04),(a,z+.055)],-.02,.03,IRONS,'iron')
J=lambda a,*b:{tuple(sorted((a,q))) for q in b}
JOINED=(J('frame','step')|J('columns','pane')|J('post','pane','bars')|J('collar','purlin')|J('wall','frame','pane','bars','post','belt','tie','brace','boards','purlin','rafter','pole','verge','bracket','shingle','snow','collar','chimney','iron','door','columns','lintel')|J('columns','post','belt','bracket','step','door','iron','glow','lintel','shed','shed beam','frame','snow','foundation','brace','bars')
 |J('post','belt','tie','brace','frame','collar','rafter','bracket','shed beam','shed','snow','purlin')|J('frame','frame','pane','bars','brace','tie','belt','snow','collar','rafter','door','iron')|J('pane','bars')|J('bars','bars','glow','lintel','frame')|J('belt','belt','brace','bracket','snow','shed','shingle')|J('tie','brace','purlin','verge','boards','tie','rafter')|J('collar','brace','boards','verge')
 |J('brace','brace','shed beam','shed','rafter')|J('boards','boards','shingle','pole','verge','purlin','rafter','chimney','brace')|J('verge','verge','shingle','pole','purlin','shed')|J('pole','shingle','chimney','purlin')|J('shingle','snow','chimney','shed')|J('shed','shed','shed beam','snow')|J('door','iron','step')|J('iron','iron')|J('chimney','chimney','snow')|J('glow','glow','bread')|J('bracket','bracket')|J('purlin','rafter')|J('foundation','foundation','step','post')|J('lintel','snow'))
