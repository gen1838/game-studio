# The simpler houses of Shrug for the rows: low, two floors, and wide with the door below the eave.
# Origin mid-base, door side towards -Y. Bases go 8 m down, for slopes.
import math,numpy as np
from parts import *
from mathutils.geometry import delaunay_2d_cdt
OAK='paint:#8a6d51'; OAKL='paint:#a5825f'; OAKD='paint:#6f5540'; PALE='paint:#dcb894'; LIP='roof:#d6ab9c'; SILL='paint:#cdb698'; DARK='paint:#5b4336'; PANE='paint:#4d5155'; STEPS='paint:#a59a8e'; ARCH='paint:#d99a72'
TILES=['roof:#ffffff','roof:#f7ece6','roof:#fff6ea','roof:#eedcd4','paint:#dcae8c']
class Clay(House):
    """the clay plaster picture has its damp foot at the bottom, so it stands on the ground: 5 m high, and mirrored above 4.6 m"""
    def uv(s,c,p,fn,o):
        if c.startswith('worn'): return o['field'](p,fn)
        if not c.startswith('wall'): return (0,0)
        z=p[2]+o.get('up',0.); z=max(0.,z if z<4.6 else 9.2-z); return ((p[1]/5+.13) if abs(fn[0])>=abs(fn[1]) else (p[0]/5+.52),.012+z/5.1)
def split(o,z):
    """a level cut through the faces, so that the picture can turn there"""
    bm=bmesh.new(); w=[bm.verts.new(p) for p in o['v']]; names=sorted(set(o['c']))
    for q,c in zip(o['f'],o['c']): bm.faces.new([w[i] for i in q]).material_index=names.index(c)
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,z),plane_no=(0,0,1),dist=1e-5); bm.verts.index_update(); o['v']=np.array([q.co[:] for q in bm.verts]); o['f']=[[q.index for q in f.verts] for f in bm.faces]; o['c']=[names[f.material_index] for f in bm.faces]; bm.free(); return o
def clean(o):
    """good triangles instead of long slivers, which would draw stray lines"""
    bm=bmesh.new(); w=[bm.verts.new(p) for p in o['v']]; names=sorted(set(o['c']))
    for q,c in zip(o['f'],o['c']): bm.faces.new([w[i] for i in q]).material_index=names.index(c)
    bmesh.ops.dissolve_limit(bm,angle_limit=.002,verts=bm.verts[:],edges=bm.edges[:],delimit={'MATERIAL'}); bm.verts.index_update(); o['v']=np.array([q.co[:] for q in bm.verts]); F=[];C=[]
    for f in bm.faces:
        ids=[q.index for q in f.verts]; c=names[f.material_index]; n=f.normal; a=n.orthogonal().normalized(); b=n.cross(a); P=[(q.co.dot(a),q.co.dot(b)) for q in f.verts]; k=len(ids); T=[]
        if k>4:
            R=delaunay_2d_cdt([Vector(q) for q in P],[],[list(range(k))],1,1e-6)
            if len(R[0])==k and all(len(q)==1 for q in R[3]): T=[[ids[R[3][i][0]] for i in t] for t in R[2]]
        if len(T)!=k-2: T=[ids]
        F+=T; C+=[c]*len(T)
    o['f']=F; o['c']=C; bm.free(); return o
KIND=dict(shrug_low=dict(w=6.3,d=6.6,h=2.95,s=.633),shrug_tall=dict(w=5.4,d=6.0,h=5.6,s=.633),shrug_wide=dict(w=5.6,d=7.6,h=3.0,s=.60,turn=True))
def nm(o,name):
    """name a part and turn all its faces outwards"""
    o['name']=name; bm=bmesh.new(); w=[bm.verts.new(p) for p in o['v']]; fs=[bm.faces.new([w[i] for i in q]) for q in o['f']]; old=[q.calc_center_median().copy() for q in fs]
    bmesh.ops.recalc_face_normals(bm,faces=fs); bm.verts.index_update(); bm.faces.index_update(); o['f']=[[x.vert.index for x in q.loops] for q in fs]; bm.free(); return o
def small(name,far=False,seed=1):
    k=KIND[name]; h=Clay(seed); W,D,H,S=k['w']/2,k['d']/2,k['h'],k['s']; A=W+.34; AP=H+.22+S*W; Y0,Y1=-D-.32,D+.32; zt=lambda d:AP-S*d; C_,S_=1/math.hypot(1,S),S/math.hypot(1,S)
    on=lambda g,d,y,q:V(g*(d+q*S_),y,zt(d)+q*C_); sag=lambda y:.10*math.sin(math.pi*min(1,max(0,(y-Y0)/(Y1-Y0)))); F=(V(0,-D,0),V(1,0,0),V(0,-1,0)); R=(V(W,0,0),V(0,1,0),V(1,0,0)); B_=(V(0,D,0),V(-1,0,0),V(0,1,0)); Q=(V(-W,0,0),V(0,-1,0),V(-1,0,0))
    def drop(o):
        for p in o['v']: p[2]-=sag(p[1])*max(0,1-abs(p[0])/A)
        return o
    def bx(pl,u0,u1,n0,n1,z0,z1,c,n): O,U_,N=pl; return nm(h.box(O+U_*u0+N*n0+V(0,0,z0),O+U_*u1+N*n1+V(0,0,z1),c),n)
    def plate(pl,P,n0,n1,c,n):
        O,U_,N=pl; v=[O+U_*a+N*q+V(0,0,b) for q in (n0,n1) for a,b in P]; m=len(P); o=h.solid(v,[tuple(range(m)),tuple(range(m,2*m))[::-1]]+[(i,m+i,m+(i+1)%m,(i+1)%m) for i in range(m)],c); h._volume(o); return nm(o,n)
    # walls: five-cornered, a little lower in the middle than the boards above them
    nm(h.prism([(-W,-8.),(W,-8.),(W,zt(W)-.10),(0,AP-.21),(-W,zt(W)-.10)],'y',-D,D,WALL),'wall'); split(h.solids[-1],0.); H>4 and not far and split(h.solids[-1],4.6)
    # roof
    if far:
        for g in (1,-1): 
            ys=(Y0,0,Y1); v=[on(g,d,y,q) for y in ys for d,q in ((0,.12),(A+.08,.12),(A+.08,-.08),(0,-.10))]
            for i in range(0,12,4): v[i][0]=v[i+3][0]=g*.003
            o=h.solid(v,[(0,1,2,3),(11,10,9,8)]+[(4*i+j,4*i+(j+1)%4,4*i+4+(j+1)%4,4*i+4+j) for i in range(2) for j in range(4)],[OAKL]*2+['roof:#f0dfd8',OAKL,OAKD,OAKD]*2); h._volume(o); drop(o)
    else:
        n=int(round((Y1-Y0-.06)/(.82 if name=='shrug_tall' else .88))); pitch=(Y1-Y0-.06)/n; ys=[Y0+.03+pitch*(i+.5) for i in range(n)]; w=pitch*.44; rows=3; e=(A+.12-.10)/rows
        for g in (1,-1):
            v=[on(g,d,y,q) for y in np.linspace(Y0+.05,Y1-.05,3) for d,q in ((0,0),(A,0),(A,-.10),(0,-.10))]
            for i in range(0,12,4): v[i][0]=v[i+3][0]=g*.004
            o=h.solid(v,[(0,1,2,3),(11,10,9,8)]+[(4*i+j,4*i+(j+1)%4,4*i+4+(j+1)%4,4*i+4+j) for i in range(2) for j in range(4)],[OAKL]*2+[LIP,OAKL,OAKD,OAKD]*2); h._volume(o); nm(drop(o),'boards')
            up=V(g*S_,0,C_); down=V(g*C_,0,-S_)
            for yc in ys:
                base=lambda d:[on(g,d,yc-w,-.03),on(g,d,yc+w,-.03)]; v=base(.10); f=[];c=[]; ink=[0,0]; prev=None; lo=0
                for r in range(rows):
                    a=.10+r*e; t=TILES[int(h.r.choice(5,p=[.46,.2,.18,.12,.04]))]; j=h.u(-.015,.015); m=len(v); v+=[on(g,a,yc-w*.58+j,.10),on(g,a,yc+w*.58+j,.10),on(g,a+e+.04,yc-w*.66+j,.17),on(g,a+e+.04,yc+w*.66+j,.17)]+base(a+e+.03); ink+=[0,0,1,1,0,0]
                    if prev: f+=[(prev,prev+1,m+1,m),(lo,prev,m),(lo+1,m+1,prev+1)]; c+=[LIP]*3
                    else: f+=[(0,m,m+1,1)]; c+=[t]
                    f+=[(m,m+1,m+3,m+2),(lo,m,m+2,m+4),(lo+1,m+5,m+3,m+1),(lo,m+4,m+5,lo+1)]; c+=[t]*3+[DARK]; prev=m+2; lo=m+4
                f+=[(prev,lo,lo+1,prev+1)]; c+=[LIP]
                def nn(p,fn,yc=yc):
                    if abs(fn@down)>.55 or fn@up<-.5: return fn
                    t=(p[1]-yc)/w; return V(0,1,0)*t*1.15+up*max(.25,1.05-abs(t)*.75)
                o=h.solid(v,f,c,nn); o['ink']=ink; h._volume(o); nm(drop(o),'tile')
            for y in (Y0-.03,Y1-.04): nm(h.prism([(g*x,z) for x,z in ((.004,AP-.20),(A,zt(A)-.19),(A+.03,zt(A)-.02),(.004,AP+.01))],'y',y,y+.07,OAKL),'verge')
            for d in (.52*W,.95*W): z=zt(d)-.27; nm(h.beam((g*d,-D-.24,z),(g*d,-D+.15,z),.26,.26,OAKL),'purlin')
        m=3; q=(Y1-Y0)/m
        for i in range(m):
            a=np.linspace(0,math.pi,4); P=[(Y0-.03+q*i,.25),(min(Y0+q*(i+1)+.05,Y1+.03),.215)]; v=[V(r*math.cos(t),y,AP+.02+r*math.sin(t)*.95) for y,r in P for t in a]; o=h.solid(v,[(0,1,2,3),(7,6,5,4)]+[(j,4+j,5+j,1+j) for j in range(3)]+[(0,3,7,4)],[LIP,LIP]+[TILES[i%3]]*3+[DARK],lambda p,fn:fn if abs(fn[1])>.6 or fn[2]<-.5 else V(p[0],0,p[2]-AP)); h._volume(o); nm(drop(o),'ridge tile')
    # openings
    def window(pl,u,z,w=.9,t=1.05,shut=False,plain=False):
        a,b=u-w/2,u+w/2; plain_=pl is B_ or pl is Q
        if plain_ and far: return
        def cross(): m=(a+b)/2; bx(pl,a,b,-.1,.03,z,z+t,PANE,'window'); bx(pl,m-.04,m+.04,-.05,.055,z+.01,z+t-.01,OAK,'window'); m=z+t*.52; bx(pl,a+.01,b-.01,-.05,.05,m-.04,m+.04,OAK,'window')
        if plain_ and not far: cross(); bx(pl,a-.02,b+.02,-.05,.14,z-.17,z-.005,SILL,'sill'); return
        if far: bx(pl,a,b,-.1,.03,z,z+t,PANE,'window'); not plain and shut and bx(pl,a-.16,b+.16,-.1,.08,z+t,z+t+.19,OAKL,'lintel'); shut and bx(pl,a-.53,b+.53,-.1,.018,z-.03,z+t-.03,OAKL,'shutter'); return
        if plain: bx(pl,a,b,-.1,.02,z,z+t,OAK,'window'); bx(pl,a+.08,b-.08,-.05,.035,z+.08,z+t-.08,PANE,'window')
        else: cross()
        bx(pl,a-.18,b+.18,-.05,.10,z+t+.005,z+t+.20,OAKL,'lintel'); bx(pl,a-.02,b+.02,-.05,.14,z-.17,z-.005,SILL,'sill')
        for x in ((a-.56,b+.05) if shut else ()): bx(pl,x,x+.51,-.03,.075,z-.03,z+t-.03,OAKL,'shutter')
    def door(pl,c,r=.58,zs=1.62):
        A_=lambda R,n,a0=0.:[(c+R*math.cos(t),zs+R*math.sin(t)) for t in np.linspace(a0,math.pi-a0,n)]
        plate(pl,[(c-r,-.1),(c+r,-.1)]+A_(r,4 if far else 5),-.1,.012,OAK if far else DARK,'door'); m=4 if far else 5; P=A_(r+.30,m,.42)+A_(r+.005,m,.42)[::-1]; plate(pl,P,-.1,.075,ARCH,'arch stone')
        if not far:
            q=r-.05; w=2*q/3
            for i in range(3):
                a,b=c-q+w*i+.008,c-q+w*(i+1)-.008; top=[(b,zs+q*(.42 if i==2 else .90)),(a,zs+q*(.42 if i==0 else .90))]; plate(pl,[(a,-.05),(b,-.05)]+top,-.05,.038,OAKL if i==1 else OAK,'door')
            for z in (.38,1.50): bx(pl,c-q+.02,c+q*.45,-.02,.062,z,z+.10,'paint:#565650','iron')
            bx(pl,c+q-.17,c+q-.09,-.02,.085,.95,1.17,'paint:#565650','iron')
        bx(pl,c-r-.15,c+r+.15,-.1,.55,-.5,.05,STEPS,'step')
    def chimney(x,y,z1,c=.42):
        z0=zt(abs(x))-.6; nm(h.hull([(x+a*q,y+b*q,z) for z,q in (((z0,c*1.1),(z1,c*.95)) if far else ((z0,c*1.22),(z1-1.1,c),(z1,c*.95))) for a in (-1,1) for b in (-1,1)],WALL),'chimney'); h.solids[-1]['up']=1.2-z0
        nm(h.prism([(x-c-.16,z1-.08),(x+c+.16,z1-.08),(x,z1+.44)],'y',y-c-.12,y+c+.12,TILES[1]),'cap')
        for pl,u,q in () if far else (((V(0,y-c,0),V(1,0,0),V(0,-1,0)),x,.05),((V(x+c,0,0),V(0,1,0),V(1,0,0)),y,.05)): bx(pl,u-.15,u+.15,-.12,.012,z1-.52,z1-.16,DARK,'chimney')
    if name=='shrug_low':
        door(F,-1.1); window(F,1.35,1.0,.9,.95); window(F,0,3.25,.62,.6,plain=True); window(R,.3,1.0,1.05,1.05,True); window(Q,0,1.05); window(B_,.4,1.05); chimney(1.0,1.5,AP+1.15); h.mark('shelf',(W,-2.1,1.5),math.pi/2)
    elif name=='shrug_tall':
        door(F,-.85); window(F,1.2,1.0,.8,.95); window(F,0,3.75,.95,1.1,True); window(R,0,3.75,.95,1.1); window(Q,0,3.75,.95,1.1); window(B_,0,3.75,.95,1.1); chimney(-.95,1.2,AP+1.0)
    else:
        door(R,-1.5); window(R,1.4,.95,1.15,1.1,True); window(F,0,1.05,.95,1.0); window(F,0,3.2,.6,.6,plain=True); window(Q,.6,1.05); chimney(-.9,-1.6,AP+1.1); h.mark('bench',(W+.36,3.2,0),math.pi/2)
    if k.get('turn'): # the long side with the door looks to -Y
        T=np.array([[0,1,0],[-1,0,0],[0,0,1.]])
        for o in h.solids:
            o['v']=o['v']@T.T
            if callable(o['n']): o['n']=lambda p,fn,f=o['n']:T@V(*f(T.T@V(*p),T.T@V(*fn)))
        h.empties=[(n,T@p,y-math.pi/2) for n,p,y in h.empties]
    return h
