# Rubble walls and slates, for the houses of Sunday: colours, how stone.png lies on a wall, one slate.
import math,numpy as np
from parts import *
from shrug import nm,clean
WALL_FAR='wall:#cfcdc7'
HIGH=3.9; STRIP=(3.96,4.52); WIDE=.46 # as in pictures.py
OAK='paint:#82735f'; OAKL='paint:#978871'; OAKD='paint:#65584a'; IRONS='paint:#4c4a48'; PANE='paint:#4e5558'; BROWN='paint:#7f6a5c'; GUTTER='paint:#7a6c5d'; LIME='paint:#d6cfc3'; FOOT='paint:#aaa696'; STEPS='paint:#9b9a93'; POT='paint:#ae8a70'; UNDER='paint:#4b4a48'
STONES=['paint:#a09e92','paint:#94938c','paint:#a9a598','paint:#8d8f8d']
SLATES=['roof:#ffffff','roof:#e6e9ea','roof:#f8f5e8','roof:#d9dddf']; SPECIAL=['paint:#999474','paint:#918e76','paint:#7f898e','paint:#988f80']
BLUE=('paint:#7d95a3','paint:#758d9b','paint:#647a87'); YELLOW=('paint:#d0ba82','paint:#c6af76','paint:#a5946c'); PINK=('paint:#cfa49c','paint:#c69a92','paint:#a5807a')
class Stone(House):
    """uv for stone.png. A colour may carry the field its face lies in: wall:#ffffff@+3.9 rubble moved up or down, @s,a,b,.. a strip"""
    flat=False # far versions: one plain spot of each picture, WALL_FAR is the mean tone
    def uv(s,c,p,fn,o):
        if s.flat: return (0.5171, 0.9761) if c.startswith('wall') else (0.0435, 0.9956) if c.startswith('roof') else (0,0)
        if o.get('turned'): p,fn=V(-p[1],p[0],p[2]),V(-fn[1],fn[0],fn[2]) # turned a quarter after it was built
        if not c.startswith('wall'): return House.uv(s,c,p,fn,o)
        t=c.split('@')[1] if '@' in c else '0'; along=p[1]+.65 if abs(fn[0])>=abs(fn[1]) else p[0]+2.6
        if t[0]!='s': return (along/5,(p[2]-float(t))/5)
        _,n,axis,edge,sign,up=t.split(','); return ((p[2]+float(up))/5,(STRIP[int(n)]+(p[int(axis)]-float(edge))*float(sign))/5)
def fields(o,R):
    """divide the wall into fields of the picture. R: (normal, axis along the wall, from edge, direction, z0, z1, strip, place of the plane or None)"""
    bm=bmesh.new(); w=[bm.verts.new(p) for p in o['v']]; names=sorted(set(o['c']))
    for q,c in zip(o['f'],o['c']): bm.faces.new([w[i] for i in q]).material_index=names.index(c)
    bm.normal_update(); on_=lambda f,N,at:f.normal@Vector(N)>.99 and (at is None or abs(f.calc_center_median()@Vector(N)-at)<.003)
    def cut(F,co,no):
        g=set(F)|{e for f in F for e in f.edges}|{v for f in F for v in f.verts}; bmesh.ops.bisect_plane(bm,geom=list(g),plane_co=co,plane_no=no,dist=1e-4)
    for z in (0.,HIGH): cut(bm.faces[:],(0,0,z),(0,0,1))
    for N,ax,e,s,z0,z1,n,at in R:
        A=Vector([float(i==ax) for i in range(3)])
        for co,no in ((A*(e+s*WIDE),A),(Vector((0,0,z0)),Vector((0,0,1))),(Vector((0,0,z1)),Vector((0,0,1)))):
            F=[f for f in bm.faces if on_(f,N,at) and min((v.co[ax]-e)*s for v in f.verts)<WIDE-1e-3 and max((v.co[ax]-e)*s for v in f.verts)>1e-3 and min(v.co.z for v in f.verts)<z1-1e-3 and max(v.co.z for v in f.verts)>z0+1e-3]
            F and cut(F,co,no)
    bm.normal_update(); C=[]
    for f in bm.faces:
        m=f.calc_center_median(); c='wall:#ffffff'
        for i,(N,ax,e,s,z0,z1,n,at) in enumerate(R):
            if on_(f,N,at) and -.001<(m[ax]-e)*s<WIDE and z0<m.z<z1: c+='@s,%d,%d,%.4f,%d,%.2f'%(n,ax,e,s,(i//2)*1.37%5); break
        else: c+='@%.2f'%(HIGH if m.z>HIGH else -HIGH if m.z<0 else 0)
        C.append(c)
    bm.verts.index_update(); o['v']=np.array([q.co[:] for q in bm.verts]); o['f']=[[q.index for q in f.verts] for f in bm.faces]; o['c']=C; bm.free(); return clean(o)
def colour(h): return SPECIAL[int(h.r.choice(4,p=[.4,.25,.2,.15]))] if h.r.random()<.085 else SLATES[int(h.r.choice(4,p=[.4,.25,.2,.15]))]
def slate(h,on,g,a,b,y0,y1,c,t=.07,j=.022,xr=0.,c_=.7345):
    """one slate: a closed wedge, thick at its lower end. a, b: from the ridge; y0, y1: along"""
    q=[h.u(-j,j),h.u(-j,j),h.u(-.005,.005),h.u(-.005,.005)]; v=[on(g,a,y0,0.),on(g,a,y1,0.),on(g,b+q[0],y0+q[2],t),on(g,b+q[1],y1+q[3],t),on(g,b+q[0]-.01,y0+q[2],.016),on(g,b+q[1]-.01,y1+q[3],.016)]
    o=h.solid(v,[(0,1,3,2),(0,4,5,1),(2,3,5,4),(0,2,4),(1,5,3)],c); m=(h.u(0,4),h.u(0,4)); o['uv']=lambda p,fn:((p[1]+m[0])/4,(abs(p[0]-xr)/c_+m[1])/4); return nm(o,'slate')
