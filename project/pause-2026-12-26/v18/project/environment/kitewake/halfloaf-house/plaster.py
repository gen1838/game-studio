# Plastered houses with stone corners, timber and round tiles, on plaster.png, crust.png and Ladle's roof.png. Used by loaf.py, mill.py and loaf_row.py.
import os,math,numpy as np
import parts; from parts import *
import wood; from wood import Wood,nm,tone
import shrug; from shrug import cover,eave_row,clean
import ladle; from ladle import tiled,FARSPOT,whole_arch,ARCH_S
HERE=os.path.dirname(os.path.abspath(__file__)); parts.PICTURES=HERE; parts.FILES={'wall':'plaster.png','roof':os.path.join(HERE,'..','ladle-house','roof.png'),'worn':'crust.png'}
PLAIN='wall:#ffffff@p'; OAK='wall:#ffffff@t'; OAKG='wall:#f0fcfa@t'; OAKD='paint:#5a4636'; BED='paint:#7d6350'; PANE='paint:#707c82'; IRONS='paint:#5f5e5a'; LIP='roof:#c79a8c'; CREAM='wall:#fffdf4@t'
TILES=['roof:#ffffff','roof:#f7ece6','roof:#fff6ea','roof:#eedcd4']; SLAB=['paint:#c4b299','paint:#b9a88f','paint:#ccbba2']
G_=lambda y=0.:(V(0,y,0),V(1,0,0),V(0,-1,0))
class Plaster(Wood):
    """tags besides timber @t: @p plain plaster, @f what o['field'] says; worn: @h wall of the main house, @m wall of the mill"""
    def mesh(s,*a,**k):
        if type(s).__name__!='Tower': parts.FILES['worn']='crust.png'
        return Wood.mesh(s,*a,**k)
    def _volume(s,o): # turn every face outwards, wherever the part stands
        bm=bmesh.new(); w=[bm.verts.new(p) for p in o['v']]; g=[bm.faces.new([w[i] for i in q]) for q in o['f']]; bmesh.ops.recalc_face_normals(bm,faces=g); bm.verts.index_update(); o['f']=[[x.index for x in q.verts] for q in g]; bm.free()
    def uv(s,c,p,fn,o):
        t=c.split('@')[1] if '@' in c else ''
        if c[:4]=='roof' and s.flat: return o.get('far_uv',FARSPOT)
        if s.flat and c[:4]=='wall' and t!='t': return (3.94/4,2.07/4)
        if o.get('back'): p,fn=o['back'](p,fn)
        if t=='f': return o['field'](p,fn)
        if t=='h': u=p[1] if abs(fn[0])>abs(fn[1]) else -p[0]; return (min(5.48,max(.01,u))*110/1024,min(6.385,max(.01,p[2]))*110/1024)
        if t=='p': a=p[1]+.9 if abs(fn[0])>=abs(fn[1]) else p[0]+2.3; return (a/4,.004+abs((p[2]/3.96)%1.-.5)*.98)
        return Wood.uv(s,c,p,fn,o)
def level(o,zs=(-1.98,0.,1.98,3.96,5.94,7.92)):
    """cut a wall where the plaster picture turns back, every 1.98 m, so that it is not stretched; no line is drawn there"""
    bm=bmesh.new(); w=[bm.verts.new(p) for p in o['v']]; names=sorted(set(o['c']))
    for q,c in zip(o['f'],o['c']): bm.faces.new([w[i] for i in q]).material_index=names.index(c)
    for z in zs: bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,z),plane_no=(0,0,1),dist=1e-5)
    bm.verts.index_update(); o['v']=np.array([q.co[:] for q in bm.verts]); o['f']=[[q.index for q in f.verts] for f in bm.faces]; o['c']=[names[f.material_index] for f in bm.faces]; bm.free(); return o
def turn(o,M,t):
    """move a finished part; its picture stays on it"""
    M=np.array(M,float); t=V(*t); o['v0']=o['v']; o['v']=o['v']@M.T+t; q=o['q']; f=o['n']; o['back']=lambda p,fn:(M.T@(V(*p)-t),M.T@V(*fn))
    if q: o['q']=lambda p:q(M.T@(V(*p)-t))
    if callable(f): o['n']=lambda p,fn:M@V(*f(M.T@(V(*p)-t),M.T@V(*fn)))
    if 'ax' in o: o['ax0']=o['ax']
    return o
def plate(h,pl,P,n0,n1,c,n):
    """polygon P (along, up) on the plane pl, from n0 to n1 outwards"""
    O,U_,N=pl; v=[O+U_*a+N*q+V(0,0,b) for q in (n0,n1) for a,b in P]; m=len(P); o=h.solid(v,[tuple(range(m)),tuple(range(m,2*m))[::-1]]+[(i,m+i,m+(i+1)%m,(i+1)%m) for i in range(m)],c); h._volume(o); return nm(o,n)
def bar(h,pl,a,b,n0,n1,z0,z1,c,n): # a timber or stone lying on a wall
    o=plate(h,pl,[(a,z0),(b,z0),(b,z1),(a,z1)],n0,n1,c,n); e=(b-a,n1-n0,z1-z0); o['ax']=(pl[1],pl[2],V(0,0,1))[int(np.argmax(e))]; return o
def window(h,pl,a,b,z0,z1,cuts,lint=.22,sill=.19,jamb=.08,frame=OAK,sillc=None,pane=PANE,deep=.16,cross=True,out=.09,over=.15):
    """an opening a..b, z0..z1 let into the wall, with lintel, sill, side boards and a cross of bars"""
    O,U_,N=pl
    if cuts is not None: w=plate(h,pl,[(a,z0),(b,z0),(b,z1),(a,z1)],-deep,.3,'paint:#5b4535','cut'); w['c'][0]=pane; cuts.append(w)
    bar(h,pl,a-over,b+over,-.06,out,z1,z1+lint,frame,'lintel'); bar(h,pl,a-over,b+over-.01,-.06,out+.03,z0-sill,z0,sillc or frame,'sill')
    for u0,u1 in ((a-jamb,a+.012),(b-.012,b+jamb)): bar(h,pl,u0,u1,-.10,.028,z0-.004,z1+.004,frame,'jamb')
    if cross:
        m,z=(a+b)/2,(z0+z1)/2; bar(h,pl,m-.022,m+.022,-deep-.02,-deep+.05,z0-.03,z1+.03,OAK,'bars'); bar(h,pl,a-.03,b+.03,-deep-.02,-deep+.046,z-.022,z+.022,OAK,'bars')
        for u0,u1 in ((a-.03,a+.05),(b-.05,b+.03)): bar(h,pl,u0,u1,-deep-.02,-deep+.04,z0-.03,z1+.03,OAK,'bars')
def far_window(h,pl,a,b,z0,z1,lint=.22,sill=.19,over=.15,frame=OAK): bar(h,pl,a-over,b+over,-.05,.05,z0-sill,z1+lint,frame,'frame'); bar(h,pl,a-.02,b+.02,-.04,.065,z0,z1,'paint:#6b655f','pane')
def quoins(h,C,A,B_,zs,la,lb,out=.035,tone_=('ffffff','ffffff'),k0=0):
    """stones that wrap a corner. C corner; A, B_ point away from it along both walls; la, lb: reach of each stone; tone_: along A, along B_"""
    C,A,B_=V(*C),V(*A),V(*B_)
    for i,(z0,z1) in enumerate(zip(zs,zs[1:])):
        a,b=la[i%len(la)],lb[i%len(lb)]; k=(i*5+k0)%6; P=[(-out,-out),(a,-out),(a,.02),(.02,b),(-out,b)]; v=[C+A*x+B_*y+V(0,0,z) for z in (z0+.001,z1-.001) for x,y in P]
        o=h.solid(v,[(4,3,2,1,0),(5,6,7,8,9)]+[(j,(j+1)%5,5+(j+1)%5,5+j) for j in range(5)],['wall:#d8d0c8@f']*2+['wall:#%s@f'%tone_[0],'wall:#d8d0c8@f','wall:#d8d0c8@f','wall:#d8d0c8@f','wall:#%s@f'%tone_[1]]); h._volume(o); o['q']=lambda p:True
        def field(p,fn,a=a,b=b,k=k,z0=z0,z1=z1):
            q=p-C; x,y=q@A,q@B_; t=(p[2]-z0)/(z1-z0)
            if abs(fn[2])>.7: return ((.4*k+.2)/4,2.35/4)
            f=abs(fn@B_)>abs(fn@A); u=(x+out)/(a+out) if f else (y+out)/(b+out); u=.5 if x>a-.01 and not f or y>b-.01 and f else u; kk=k if f else (k+2)%6; return ((.4*kk+.004+.392*min(1,max(0,u)))/4,(2.004+.694*t)/4)
        o['field']=field; nm(o,'quoin')
class Tiled:
    """a roof of round tiles, ridge along y at xr. ap: height of the boards at the ridge; s: slope; E: level distance to the eave"""
    def __init__(R,h,xr,ap,s,E,y0,y1,cols,rows,hh=.135,sag=0.,fall=0.,d0=.05): R.h,R.xr,R.ap,R.s,R.E,R.y0,R.y1,R.n,R.hh,R.d0=h,xr,ap,s,E,y0,y1,rows,hh,d0; R.C=1/math.hypot(1,s); R.S=s*R.C; p=(y1-y0)/cols; R.p=p; R.w=p*.445; R.ys=[y0+p*(i+.5) for i in range(cols)]; R.e=(E-d0)/rows; R.a,R.f=sag,fall
    def z(R,d): return R.ap-R.s*d
    def on(R,g,d,y,q): return V(R.xr+g*(d+q*R.S),y,R.z(d)+q*R.C)
    def drop(R,o):
        for p in o['v']: t=min(1,max(0,(p[1]-R.y0)/(R.y1-R.y0))); p[2]-=(R.a*math.sin(math.pi*t)+R.f*t)*max(0,1-abs(p[0]-R.xr)/R.E)
        return o
    def use(R): shrug.on,shrug.S_,shrug.C_=R.on,R.S,R.C
    def tones(R,n): return [TILES[int(R.h.r.choice(4,p=[.5,.2,.18,.12]))] for _ in range(n)]
    def boards(R,g,th=.10,c=OAKD,parts=3,top=None,y0=None,y1=None):
        ys=np.linspace((R.y0 if y0 is None else y0)+.05,(R.y1 if y1 is None else y1)-.05,parts+1); v=[R.on(g,d,y,q) for y in ys for d,q in ((0,-.0),(R.E-.05,-.0),(R.E-.05,-th),(0,-th))]
        for i in range(0,len(v),4): v[i][0]=v[i+3][0]=R.xr+g*.004
        n=len(v); o=R.h.solid(v,[(0,1,2,3),(n-1,n-2,n-3,n-4)]+[(4*i+j,4*i+(j+1)%4,4*i+4+(j+1)%4,4*i+4+j) for i in range(parts) for j in range(4)],([c]*2+[top or 'paint:#5a3a2c',c,c,c]*parts)); R.h._volume(o); return nm(R.drop(o),'boards')
    def tiles(R,g,cut=None,eave=True,every=1):
        """cut(i, r): True where a tile is left out. eave: the lowest row in one piece"""
        R.use(); h=R.h; m=R.n-1 if eave else R.n
        for i,y in enumerate(R.ys):
            r=0
            while r<m:
                if cut and cut(i,r): r+=1; continue
                q=r
                while q<m and not (cut and cut(i,q)): q+=1
                nm(R.drop(tiled(h,cover(h,g,y,R.d0+r*R.e,R.e,q-r,R.tones(q-r),R.w,R.hh,every),R.ys,R.d0,R.e,R.n,R.xr,R.ap,R.C,R.S,0)),'tile'); r=q
        if eave: d=R.d0+m*R.e; nm(R.drop(tiled(h,eave_row(h,g,R.ys,d,R.E+.03,R.tones(len(R.ys)),R.w,R.hh),R.ys,d,R.E+.03-d,1,R.xr,R.ap,R.C,R.S,row=min(8,m))),'eave tiles')
    def verge(R,g,y,t=.07,deep=.30,c=OAKG,d0=.004):
        P=[(R.xr+g*x,z) for x,z in ((d0,R.z(d0)-deep),(R.E-.01,R.z(R.E)-deep*.8),(R.E+.0,R.z(R.E)-.02),(d0,R.z(d0)-.02))]; o=R.h.prism(P,'y',y,y+t,c); o['ax']=V(g*R.C,0,-R.S); return nm(o,'verge')
    def eave_board(R,g,c=OAK): o=R.h.box((R.xr+g*(R.E-.05),R.y0+.075,R.z(R.E)-.15),(R.xr+g*(R.E+.012),R.y1-.075,R.z(R.E)+.015),c); o['ax']=V(0,1,0); return nm(o,'eave board')
    def ridge(R,n,r=.21,up=-.05,skirt=.27,side=6):
        h=R.h; q=(R.y1-R.y0+.06)/n; zc=R.ap+(R.hh+.02)/R.C+up; A=[(1.,-skirt/r)]+[(math.cos(t),math.sin(t)) for t in np.linspace(.12,math.pi-.12,side-1)]+[(-1.,-skirt/r)]
        for i in range(n):
            y=R.y0-.03+q*i; a,b=(y,r*(.93 if i else 1.)),(min(y+q+.05,R.y1+.04),r*1.04); m=side+1
            v=[V(R.xr+k*c,yy,zc+k*q_) for yy,k in (a,b) for c,q_ in A]; o=h.solid(v,[tuple(range(m))[::-1],tuple(range(m,2*m))]+[(j,j+1,m+j+1,m+j) for j in range(side)]+[(side,0,m,m+side)],[BED if i==0 else LIP,LIP]+[TILES[(0,2,1)[i%3]]]*side+[OAKD],lambda p,fn:fn if abs(fn[1])>.6 else V(p[0]-R.xr,0,max(.6*r,p[2]-zc))); h._volume(o)
            m8=int(h.r.integers(8)); c8=int(h.r.integers(8)); o['uv']=lambda p,fn,y=y,m8=m8,c8=c8,o=o:((m8+.5+.27*max(-1,min(1,(p[0]-R.xr)/r)))/8,1-(c8+min(.985,max(.02,(p[1]-y)/q)))/9); nm(R.drop(o),'ridge tile')
        o=h.prism([(R.xr-r*.80,R.z(r*.8)-.02),(R.xr+r*.80,R.z(r*.8)-.02),(R.xr+r*.7,zc-skirt*.6),(R.xr-r*.7,zc-skirt*.6)],'y',R.y0+.09,R.y1-.09,BED); nm(R.drop(o),'ridge bed')
def arch_cell(u,v): return (min(3.735,max(.012,u))*153.6/1024,1-(309-min(.955,max(.012,v))*153.6)/1024)
def door_leaf(h,pl,c,r,zs,z0=.0,tone_='ffffff',n=7,t=.06):
    """arched leaf whose boards are painted, with two straps and a ring"""
    A=[(c+(r+.02)*math.cos(a),zs+(r+.02)*math.sin(a)) for a in np.linspace(0,math.pi,n)]; O,U_,N=pl; o=plate(h,pl,[(c-r-.02,z0-.03),(c+r+.02,z0-.03)]+A,-t,0.,'wall:#%s@f'%tone_,'door'); H=zs+r-z0
    o['field']=lambda p,fn:((2.5+min(2.28,max(.02,(p[2]-z0)/max(1,H/2.28)))*.59)/4,(2.0+min(1.19,max(.01,((V(*p)-O)@U_-c+r)/(2*r)*1.2))*.59)/4)
    for z in (z0+.45,z0+min(1.58,zs*.98)): plate(h,pl,[(c-r+.03,z),(c+r*.42,z+.01),(c+r*.55,z+.055),(c+r*.42,z+.10),(c-r+.03,z+.11)],-.02,.03,IRONS,'iron')
    q=c+r*.50; z=z0+.98; nm(h.tube([O+U_*(q+.075*math.sin(a))+N*.045+V(0,0,z-.09-.10*math.cos(a)) for a in np.linspace(0,2*math.pi,7)],.016,IRONS,3),'iron'); bar(h,pl,q-.035,q+.035,-.02,.06,z-.03,z+.05,IRONS,'iron')
J=lambda a,*b:{tuple(sorted((a,q))) for q in b}
JOINED=(J('wall','wall','boards','tile','eave tiles','verge','rafter','purlin','timber','lintel','sill','jamb','bars','quoin','arch stone','door','step','iron','ridge tile','ridge bed','frame','pane','dormer','eave board','band')
 |J('boards','boards','tile','eave tiles','verge','eave board','rafter','purlin','timber','ridge bed','ridge tile','dormer','quoin','tie')|J('tile','tile','verge','ridge bed','ridge tile','eave tiles','eave board','dormer','timber','skylight','quoin','sill')|J('eave tiles','verge','eave board','quoin')
 |J('ridge tile','ridge tile','ridge bed','verge','purlin')|J('verge','verge','purlin','eave board','timber','ridge bed')|J('eave board','rafter')|J('timber','timber','purlin','rafter','quoin','dormer','sill','jamb','lintel','bars')|J('jamb','lintel','sill','bars')|J('bars','bars','lintel','sill','dormer')|J('lintel','dormer')|J('sill','dormer')|J('jamb','dormer')
 |J('iron','door','iron')|J('arch stone','step','door')|J('door','step')|J('quoin','quoin','rafter','purlin')|J('skylight','skylight'))
