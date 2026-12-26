# Rubble walls and slates, for the houses of Sunday: colours, how the pictures lie on walls, roofs and doors, slates, clips, door boards.
import math,numpy as np
from parts import *
from shrug import nm,clean
WALL_FAR='wall:#ffffff'; DAMP='bdc9ab'; PERIOD=3.3; HIGH=3.9; STRIP=(3.96,4.52); WIDE=.46 # as in pictures.py
SCALE=.6; DOORS=((.05,2.05),(.82,2.05),(1.59,2.05)); BEAMS=((2.40,2.05),(2.40,2.27),(2.40,2.49)); BW,BH=2.0,.28 # as in ../harbour-house/worn_picture.py
OAK='paint:#82735f'; OAKL='paint:#978871'; OAKD='paint:#65584a'; IRONS='paint:#4c4a48'; PANE='paint:#4e5558'; BROWN='paint:#7f6a5c'; GUTTER='paint:#7a6c5d'; LIME='paint:#d6cfc3'; FOOT='paint:#aaa696'; STEPS='paint:#9b9a93'; POT='paint:#ae8a70'; UNDER='paint:#4b4a48'
STONES=['paint:#a09e92','paint:#94938c','paint:#a9a598','paint:#8d8f8d']
SLATES=['roof:#ffffff','roof:#e9ebec','roof:#f6f4ec','roof:#dcdfe1','roof:#d0dae6']
BLUE=('paint:#7d95a3','paint:#758d9b','paint:#647a87'); YELLOW=('paint:#d0ba82','paint:#c6af76','paint:#a5946c'); PINK=('paint:#cfa49c','paint:#c69a92','paint:#a5807a')
class Stone(House):
    """uv for stone.png, slate.png and worn.png. A colour may carry the field its face lies in: wall:#ffffff@3.3 rubble moved down, @s,a,b,.. a strip"""
    flat=False # far versions: the mean tone of each picture
    def uv(s,c,p,fn,o):
        if s.flat: return (.5,4.47/5) if c.startswith('wall') else o.get('far_uv',(.5,.012)) if c.startswith('roof') else (0,0)
        if o.get('turned'): p,fn=V(-p[1],p[0],p[2]),V(-fn[1],fn[0],fn[2]) # turned a quarter after it was built
        if c.startswith('worn'): return o['field'](p,fn)
        if not c.startswith('wall'): return House.uv(s,c,p,fn,o)
        t=c.split('@')[1] if '@' in c else '0'; along=p[1]+.65 if abs(fn[0])>=abs(fn[1]) else p[0]+2.6
        if t[0]!='s': return (along/5,(p[2]-float(t))/5)
        _,n,axis,edge,sign,up=t.split(','); return ((p[2]+float(up))/5,(STRIP[int(n)]+(p[int(axis)]-float(edge))*float(sign))/5)
def fields(o,R,tone=lambda n,z:'ffffff'):
    """divide the wall into fields of the picture. R: (normal, axis along the wall, from edge, direction, z0, z1, strip, place of the plane or None).
    tone(normal, z): the lit colour of a face"""
    bm=bmesh.new(); w=[bm.verts.new(p) for p in o['v']]; names=sorted(set(o['c']))
    for q,c in zip(o['f'],o['c']): bm.faces.new([w[i] for i in q]).material_index=names.index(c)
    bm.normal_update(); on_=lambda f,N,at:f.normal@Vector(N)>.99 and (at is None or abs(f.calc_center_median()@Vector(N)-at)<.003)
    def cut(F,co,no):
        g=set(F)|{e for f in F for e in f.edges}|{v for f in F for v in f.verts}; bmesh.ops.bisect_plane(bm,geom=list(g),plane_co=co,plane_no=no,dist=1e-4)
    for z in (-2*PERIOD,-PERIOD,0.,HIGH,HIGH+PERIOD): cut(bm.faces[:],(0,0,z),(0,0,1))
    for N,ax,e,s,z0,z1,n,at in R:
        A=Vector([float(i==ax) for i in range(3)])
        for co,no in ((A*(e+s*WIDE),A),(Vector((0,0,z0)),Vector((0,0,1))),(Vector((0,0,z1)),Vector((0,0,1)))):
            F=[f for f in bm.faces if on_(f,N,at) and min((v.co[ax]-e)*s for v in f.verts)<WIDE-1e-3 and max((v.co[ax]-e)*s for v in f.verts)>1e-3 and min(v.co.z for v in f.verts)<z1-1e-3 and max(v.co.z for v in f.verts)>z0+1e-3]
            F and cut(F,co,no)
    bm.normal_update(); C=[]
    for f in bm.faces:
        if not names[f.material_index].startswith('wall'): C.append(names[f.material_index]); continue
        m=f.calc_center_median(); c='wall:#'+tone(f.normal,m.z)
        for i,(N,ax,e,s,z0,z1,n,at) in enumerate(R):
            if on_(f,N,at) and -.001<(m[ax]-e)*s<WIDE and z0<m.z<z1: c+='@s,%d,%d,%.4f,%d,%.2f'%(n,ax,e,s,0 if z0<=.2 else 1.37*(i%3)+.6-z0); break
        else: c+='@%.2f'%(PERIOD*(max(0,math.ceil((m.z-HIGH)/PERIOD)) if m.z>0 else math.floor(m.z/PERIOD)))
        C.append(c)
    bm.verts.index_update(); o['v']=np.array([q.co[:] for q in bm.verts]); o['f']=[[q.index for q in f.verts] for f in bm.faces]; o['c']=C; bm.free(); return clean(o)
def colour(h): return SLATES[int(h.r.choice(5,p=[.38,.25,.2,.13,.04]))]
def slate(h,on,g,a,b,y0,y1,c,t=.07,j=.022,xr=0.,c_=.7345):
    """one slate: a closed wedge, thick at its lower end. a, b: from the ridge; y0, y1: along. The picture runs on from slate to slate"""
    q=[h.u(-j,j),h.u(-j,j),h.u(-.005,.005),h.u(-.005,.005)]; v=[on(g,a,y0,0.),on(g,a,y1,0.),on(g,b+q[0],y0+q[2],t),on(g,b+q[1],y1+q[3],t),on(g,b+q[0]-.01,y0+q[2],.016),on(g,b+q[1]-.01,y1+q[3],.016)]
    o=h.solid(v,[(0,1,3,2),(0,4,5,1),(2,3,5,4),(0,2,4),(1,5,3)],c); o['uv']=lambda p,fn:roof_uv(p,xr,c_,g); return nm(o,'slate')
def roof_uv(p,xr,c_,g=1): return ((p[1]+(6.53 if g>0 else 2.9))/6.7,1-min(4.05,abs(p[0]-xr)/c_)/4.2)
def ring(h,at,way,r=.082,l=.055,n=8,c=BROWN):
    """a round clip on a pipe"""
    at,way=V(*at),V(*way); way/=np.linalg.norm(way); return nm(h.tube([at-way*l/2,at+way*l/2],r,c,n),'clip')
def boards(h,pl,a,b,n0,n1,z0,z1,cols,n):
    """a door leaf in one piece; its boards differ a little in colour, which gives a thin line between them"""
    O,U_,N=pl; us=[a+(b-a)*i/n for i in range(n+1)]; P=[(u,z) for z in (z0,z1) for u in us]; v=[O+U_*u+N*n1+V(0,0,z) for u,z in P]+[O+U_*u+N*n0+V(0,0,z) for u in (a,b) for z in (z0,z1)]; m=n+1; k=2*m
    f=[(i,i+1,m+i+1,m+i) for i in range(n)]+[(k,k+1,k+3,k+2),(0,m,k+1,k),(n,m+n,k+3,k+2)]+[(i,i+1,k) for i in range(n)]+[(n,k+2,k)]+[(m+i,m+i+1,k+1) for i in range(n)]+[(m+n,k+3,k+1)]; return nm(h.solid(v,f,[cols[i%2] for i in range(n)]+[cols[2]]*(len(f)-n)),'door')
def damp_base(o):
    """far versions: the wall below the ground in the damp tone, cut level at 0"""
    bm=bmesh.new(); w=[bm.verts.new(p) for p in o['v']]; names=sorted(set(o['c']))
    for q,c in zip(o['f'],o['c']): bm.faces.new([w[i] for i in q]).material_index=names.index(c)
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,0),plane_no=(0,0,1),dist=1e-5); bm.verts.index_update(); o['v']=np.array([q.co[:] for q in bm.verts]); o['f']=[[q.index for q in f.verts] for f in bm.faces]; o['c']=['wall:#'+DAMP if f.calc_center_median().z<0 else names[f.material_index] for f in bm.faces]; bm.free(); return o
