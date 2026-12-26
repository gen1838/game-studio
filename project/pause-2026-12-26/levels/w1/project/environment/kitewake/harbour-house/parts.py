# Low-poly parts for the approved harbour house and the village houses. Flat vertex colours only, every part closed.
# Rules: project/kitewake/look-anime.md. A colour is written "material:#hex"; wall, roof and trim are white tones that the island colours.
import bpy, bmesh, math, os, numpy as np
from mathutils import Vector, Matrix
from mathutils.geometry import tessellate_polygon
WALL='wall:#ffffff'; STAIN='wall:#f1e7d3'; ROOF='roof:#ffffff'; TRIM='trim:#ffffff'; DOOR='trim:#e4e8ec'
STONE='paint:#d5cdb9'; STEP='paint:#d9d3c4'; WOOD='paint:#7c6955'; WOODL='paint:#8d7860'; ROPE='paint:#a8925f'; IRON='paint:#575352'; GLASS='paint:#5d6b78'; WEIGHT='paint:#a9a59c'; LAMP='lamp:#ffe2a0'
PICTURES=os.path.dirname(os.path.abspath(__file__)) # folder of the pictures
FILES={'wall':'plaster.png','roof':'thatch.png','worn':os.path.join(PICTURES,'worn.png')}
V=lambda *a: np.array(a,float)
def stone_n(faces,c):
    faces=[V(*f) for f in faces]; c=V(*c)
    def n(p,fn):
        for f in faces:
            if fn@f>.8: return f
        q=p-c; return q-sum(f*(q@f) for f in faces)*.9
    return n
class House:
    def __init__(s,seed=3): s.solids=[]; s.empties=[]; s.r=np.random.default_rng(seed)
    def u(s,a,b): return s.r.uniform(a,b)
    def solid(s,v,f,c,normal=None,quiet=None,name=''):
        """v: points, f: polygons, c: one colour or one per polygon. normal(point, face normal)->normal for soft parts.
        quiet(point)->True where no ink line starts"""
        v=np.asarray(v,float); c=[c]*len(f) if isinstance(c,str) else list(c); s.solids.append(dict(v=v,f=[list(map(int,q)) for q in f],c=c,n=normal,q=quiet,name=name)); return s.solids[-1]
    def hull(s,pts,c,quiet=None,normal=None):
        bm=bmesh.new(); [bm.verts.new(p) for p in pts]; bmesh.ops.convex_hull(bm,input=bm.verts[:]); 
        lone=[w for w in bm.verts if not w.link_faces]; bmesh.ops.delete(bm,geom=lone,context='VERTS'); bmesh.ops.dissolve_limit(bm,angle_limit=.02,verts=bm.verts[:],edges=bm.edges[:]); bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]); bm.verts.index_update()
        v=[w.co[:] for w in bm.verts]; f=[[w.index for w in q.verts] for q in bm.faces]; bm.free(); return s.solid(v,f,c,normal,quiet)
    def box(s,lo,hi,c,quiet=None):
        lo=np.minimum(lo,hi) if 0 else np.asarray(lo,float); hi=np.asarray(hi,float); a,b=np.minimum(lo,hi),np.maximum(lo,hi)
        v=[(x,y,z) for x in (a[0],b[0]) for y in (a[1],b[1]) for z in (a[2],b[2])]; f=[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]; return s.solid(v,f,c,None,quiet)
    def beam(s,p,q,w,h,c=WOOD,up=(0,0,1),sides=4,taper=1.):
        """square (4) or round (6, 8) timber from p to q"""
        p,q=V(*p),V(*q); d=q-p; L=np.linalg.norm(d); d/=L; up=V(*up); up=up if abs(d@up)<.95 else V(0,1,0) if abs(d[1])<.9 else V(1,0,0); x=np.cross(d,up); x/=np.linalg.norm(x); z=np.cross(x,d)
        a=np.arange(sides)*2*np.pi/sides+np.pi/sides; k=1/math.cos(np.pi/sides); ring=[(math.cos(t)*k*w/2,math.sin(t)*k*h/2) for t in a]
        v=[p+x*i+z*j for i,j in ring]+[q+(x*i+z*j)*taper for i,j in ring]; n=sides; f=[list(range(n))[::-1],list(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)]
        o=s.solid(v,f,c); s._fix(o); 
        if sides>4: o['n']='round'
        return o
    def _fix(s,o): # outward normals for a convex part
        v=o['v']; m=v.mean(0)
        for i,f in enumerate(o['f']):
            p=v[f]; n=np.cross(p[1]-p[0],p[2]-p[0]); 
            if n@(p.mean(0)-m)<0: o['f'][i]=f[::-1]
    def slab(s,O,U_,N,u0,u1,z0,z1,out=.028,c=STONE,cut=.07,wob=.02,depth=.10,quiet=None):
        quiet=quiet or (lambda p:(p-V(*O))@V(*N)<-.02)
        """flat stone let into a wall: O wall origin, U_ along the wall, N outwards"""
        O,U_,N=V(*O),V(*U_),V(*N); w=lambda: s.u(-wob,wob); k=min(cut,(u1-u0)*.3,(z1-z0)*.3); P=[(u0+k,z0),(u1-k,z0),(u1,z0+k),(u1,z1-k),(u1-k,z1),(u0+k,z1),(u0,z1-k),(u0,z0+k)]; g=int(s.r.integers(4)); P=[q for i,q in enumerate(P) if i not in ((0,5),(1,4),(3,6),(2,7))[g]] if wob>.013 else P; P=[(a+w(),b+w()) for a,b in P]
        return s.hull([O+U_*a+V(0,0,b)+N*o for o in (out,-depth) for a,b in P],c,quiet,stone_n([N],O+U_*(u0+u1)/2+V(0,0,(z0+z1)/2)))
    def corner(s,C,A,B_,a,b,z0,z1,out=.03,c=STONE,cut=.08):
        """stone that wraps a house corner. C corner, A and B_ point away from it along both walls"""
        C,A,B_=V(*C),V(*A),V(*B_); pts=[]
        for D,E,l in ((A,B_,a),(B_,A,b)):
            for t,z in ((-out,z0),(-out,z1),(l-cut,z1),(l,z1-cut),(l,z0+cut),(l-cut,z0)): pts.append(C+D*(t+s.u(-.012,.012)*(t>0))-E*out+V(0,0,z+s.u(-.012,.012)))
        q=C-A*out-B_*out; return s.hull(pts,c,lambda p:np.linalg.norm((p-q)[:2])<.03,stone_n([-A,-B_],C+(A*a+B_*b)*.3+V(0,0,(z0+z1)/2)))
    def prism(s,poly,axis,a,b,c): 
        """polygon (list of 2D points, counter-clockwise or not) drawn out along x, y or z"""
        n=len(poly); mk={'x':lambda p,t:(t,p[0],p[1]),'y':lambda p,t:(p[0],t,p[1]),'z':lambda p,t:(p[0],p[1],t)}[axis]; v=[mk(p,a) for p in poly]+[mk(p,b) for p in poly]
        f=[list(range(n)),list(range(n,2*n))[::-1]]+[(i,n+i,n+(i+1)%n,(i+1)%n) for i in range(n)]; o=s.solid(v,f,c); bm=bmesh.new(); w=[bm.verts.new(p) for p in o['v']]; [bm.faces.new([w[i] for i in q]) for q in o['f']]; bm.faces.ensure_lookup_table(); bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]); bm.verts.index_update(); o['f']=[[x.index for x in q.verts] for q in bm.faces]; bm.free(); return o
    def tube(s,P,r,c=ROPE,sides=5,flat=1.):
        P=np.asarray(P,float); T=np.gradient(P,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); n=np.cross(T[0],V(.31,.2,.9)); n/=np.linalg.norm(n); v=[]
        for i,p in enumerate(P):
            n=n-T[i]*(n@T[i]); n/=np.linalg.norm(n); b=np.cross(T[i],n); v+= [p+r*(math.cos(t)*n+math.sin(t)*b) for t in np.arange(sides)*2*np.pi/sides]
        k=sides; m=len(P); f=[[i*k+j,i*k+(j+1)%k,(i+1)*k+(j+1)%k,(i+1)*k+j] for i in range(m-1) for j in range(k)]+[list(range(k))[::-1],[(m-1)*k+j for j in range(k)]]
        o=s.solid(v,f,c); o['n']='tube'; o['axis']=(P,k); return o
    def blob(s,c0,r,c,n=6,rings=3,drop=0.):
        c0=V(*c0); r=np.broadcast_to(np.asarray(r,float),(3,)); pts=[c0+r*V(0,0,1),c0-r*V(0,0,1)]
        for j in range(1,rings+1):
            t=np.pi*j/(rings+1)
            for i in range(n): a=2*np.pi*(i+.5*(j%2))/n; k=1+drop*math.cos(t)*-1; pts.append(c0+r*V(math.cos(a)*math.sin(t)*k,math.sin(a)*math.sin(t)*k,math.cos(t)))
        return s.hull(pts,c,None,lambda p,fn:(p-c0)/(r*r))
    def carve(s,o,cuts,op='DIFFERENCE'):
        """cut closed recesses into a solid. cuts: solids whose colours show inside the recess. op='UNION' welds them on instead"""
        def ob(q):
            me=bpy.data.meshes.new('t'); names=sorted(set(q['c'])); me.from_pydata([tuple(p) for p in q['v']],[],q['f'])
            for n in names: me.materials.append(bpy.data.materials.get(n) or bpy.data.materials.new(n))
            me.polygons.foreach_set('material_index',[names.index(n) for n in q['c']]); me.update(); x=bpy.data.objects.new('t',me); bpy.context.scene.collection.objects.link(x); return x
        a=ob(o); 
        for q in cuts:
            b=ob(q); m=a.modifiers.new('b','BOOLEAN'); m.operation=op; m.solver='EXACT'; m.object=b; m.material_mode='TRANSFER'
            s.solids=[x for x in s.solids if x is not q]
        dg=bpy.context.evaluated_depsgraph_get(); me=bpy.data.meshes.new_from_object(a.evaluated_get(dg)); o['v']=np.array([w.co[:] for w in me.vertices]); o['f']=[list(p.vertices) for p in me.polygons]; o['c']=[me.materials[p.material_index].name for p in me.polygons]
        for x in [x for x in bpy.context.scene.collection.objects if x.name.split('.')[0]=='t']: bpy.data.objects.remove(x)
    def stains(s,o,pl,L_):
        """pale patches let 1 cm into a wall, without a line. L_: list of (u, z, half width, half height)"""
        O,U_,N=pl; cuts=[]; pts=[]
        for u,z,a,b in L_:
            n=9; P=[]
            for i in range(n): t=2*np.pi*i/n; k=s.u(.72,1.12); P.append((u+a*k*math.cos(t),z+b*k*math.sin(t)))
            v=[O+U_*x+V(0,0,y)+N*q for q in (-.012,.3) for x,y in P]; f=[list(range(n)),list(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)]; w=s.solid(v,f,[STAIN,STAIN]+[STAIN]*n); c0=np.mean(v,0); pts+=v[:n]+[p-N*(N@(p-O)) for p in v[:n]]
            for i,q in enumerate(w['f']):
                e=w['v'][q]; g=np.cross(e[1]-e[0],e[2]-e[0]); w['f'][i]=q if g@(e.mean(0)-c0)>0 else q[::-1]
            cuts.append(w)
        s.carve(o,cuts); old=o['q']; pts=np.array(pts); o['q']=lambda p:(old(p) if old else False) or np.linalg.norm(pts-p,axis=1).min()<.02
    def mark(s,name,p,yaw=0.): s.empties.append((name,V(*p),yaw))

    # ---- thatch: rows of points from one eave to the other, closed below, ragged at the eaves and the ends
    def stitch(s,A,ta,B_,tb):
        f=[];i=j=0
        while i<len(A)-1 or j<len(B_)-1:
            if j==len(B_)-1 or (i<len(A)-1 and ta[i+1]<=tb[j+1]): f.append((A[i],A[i+1],B_[j])); i+=1
            else: f.append((A[i],B_[j+1],B_[j])); j+=1
        return f
    def thatch(s,rows,under,soft,c=ROOF,quiet=None,band=None):
        """rows: list of (n points,3) running the same way, first and last are the ragged eaves (or a hidden edge); under: rows back.
        A fourth number in a point is its ink (1 draws, 0 not). band {row: colour} colours the strip after that row"""
        v=[];ids=[];ts=[];ink=[];cc=[]
        for R in list(rows)+list(under): R=np.asarray(R,float); ink+=list(R[:,3]) if R.shape[1]>3 else [None]*len(R); R=R[:,:3]; ids.append(list(range(len(v),len(v)+len(R)))); v+=list(R); d=np.maximum.accumulate((R-R[0])@(R[-1]-R[0])); ts.append(d/d[-1])
        f=[]; m=len(ids)
        for k in range(m): a,b=k,(k+1)%m; g=s.stitch(ids[a],ts[a],ids[b],ts[b]); f+=g; cc+=[(band or {}).get(k,c)]*len(g)
        f.append([q[0] for q in ids]); f.append([q[-1] for q in ids][::-1]); o=s.solid(v,f,cc+[c,c],soft,quiet); o['ink']=ink; s._volume(o); return o
    def _volume(s,o):
        t=0; v=o['v']
        for f in o['f']:
            for i in range(1,len(f)-1): t+=v[f[0]]@np.cross(v[f[i]],v[f[i+1]])
        if t<0: o['f']=[q[::-1] for q in o['f']]

    # ---- join
    def uv(s,c,p,fn,o): # metres to picture: thatch.png shows 4 m, plaster.png 5 m
        if c.startswith('wall'): return (p[1]/5+.13,p[2]/5+.31) if abs(fn[0])>=abs(fn[1]) else (p[0]/5+.52,p[2]/5+.07)
        if c.startswith('roof'):
            if 'uv' in o: return o['uv'](p,fn)
            if abs(fn[1])>.75: return (p[0]/4,p[2]/4)
            return (p[1]/4,-(abs(p[0]-o.get('xr',0))*.69-p[2]*.73)/4)
        return (0,0)
    def mesh(s,name,origin,tris=True):
        uv=[];vs=[];fs=[];cs=[];ns=[];al=[];sid=[]; off=0; origin=V(*origin)
        for k,o in enumerate(s.solids):
            v=o['v']; q=np.array([bool(o['q'](p)) for p in v]) if o['q'] else np.zeros(len(v),bool); q=np.array([a if i is None else i<.5 for a,i in zip(q,o['ink'])]) if 'ink' in o else q
            for f,c in zip(o['f'],o['c']):
                p=v[f]; fn=np.zeros(3)
                for i in range(len(f)): fn+=np.cross(p[i],p[(i+1)%len(f)])
                L=np.linalg.norm(fn)
                if L<1e-9: continue
                fn/=L; T=[f] if len(f)==3 else [[f[i] for i in t] for t in tessellate_polygon([[Vector(x) for x in p]])]
                for t in T:
                    a=np.cross(v[t[1]]-v[t[0]],v[t[2]]-v[t[0]]); 
                    if np.linalg.norm(a)<1e-9: continue
                    if a@fn<0: t=t[::-1]
                    fs.append([i+off for i in t]); cs.append(c); sid.append(k)
                    for i in t:
                        if o['n'] is None: n=fn
                        elif o['n']=='tube':
                            P,kk=o['axis']; n=v[i]-P[i//kk]; n=n if len(f)==4 else fn
                        elif o['n']=='round': 
                            h=len(v)//2; m=v[:h].mean(0) if i<h else v[h:].mean(0); n=v[i]-m if len(f)==4 else fn
                        else: n=o['n'](v[i],fn)
                        uv.append(s.uv(c,v[i],fn,o)); ns.append(n/max(np.linalg.norm(n),1e-9)); al.append(0. if q[i] else 1.)
            vs.append(v-origin); off+=len(v)
        me=bpy.data.meshes.new(name); me.from_pydata([tuple(p) for p in np.concatenate(vs)],[],fs); mats=['wall','roof','trim','lamp','paint','worn']; used=[m for m in mats if any(c.startswith(m+':') for c in cs)]
        for m in used:
            x=bpy.data.materials.get(m) or bpy.data.materials.new(m); x.use_nodes=True; b=x.node_tree.nodes.get('Principled BSDF'); b.inputs['Base Color'].default_value=(1,1,1,1); b.inputs['Roughness'].default_value=1; b.inputs['Metallic'].default_value=0
            if m=='lamp': b.inputs['Emission Color'].default_value=(1,.76,.4,1); b.inputs['Emission Strength'].default_value=1
            f=os.path.join(PICTURES,FILES.get(m,'-'))
            if os.path.exists(f) and not name.startswith('far_') and not b.inputs['Base Color'].is_linked: t=x.node_tree.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(f,check_existing=True); x.node_tree.links.new(t.outputs[0],b.inputs['Base Color'])
            me.materials.append(x)
        me.polygons.foreach_set('material_index',[used.index(c.split(':')[0]) for c in cs])
        srgb=[[int(c.split('#')[1][i:i+2],16)/255 for i in (0,2,4)] for c in cs]; col=np.ones((len(cs)*3,4)); col[:,:3]=np.repeat(np.array(srgb),3,0); col[:,3]=al
        l_=me.uv_layers.new(name='UVMap'); l_.data.foreach_set('uv',np.array(uv,np.float32).ravel()); at=me.color_attributes.new('Color','BYTE_COLOR','CORNER'); at.data.foreach_set('color_srgb',col.astype(np.float32).ravel()); me.color_attributes.active_color=at; me.color_attributes.render_color_index=0
        me.polygons.foreach_set('use_smooth',[True]*len(fs)); me.normals_split_custom_set([tuple(n) for n in ns]); me.update()
        ob=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(ob); ob['solid']=sid; s.sid=sid; return ob
    def place_empties(s,origin):
        for n,p,yaw in s.empties: e=bpy.data.objects.new(n,None); e.location=p-V(*origin); e.rotation_euler=(0,0,yaw); e.empty_display_size=.5; bpy.context.scene.collection.objects.link(e)
