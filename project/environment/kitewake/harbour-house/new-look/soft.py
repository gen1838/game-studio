# Rounded parts for the houses of the new look (project/art/kitewake/look-guide.md). Z up, front towards -Y, metres.
# A colour is ('#rrggbb', kind); the kind goes into UV.x (kind = -1 in soft_piece.gdshader), so a whole house is ONE material and one draw.
import bpy, bmesh, math, numpy as np
from mathutils import Vector
V=lambda *a: np.array(a,float)
WALL=('#f1ede4',8); FOOT=('#c9bfb4',8); STRAW=('#d6ba78',7); ENDS=('#b3965f',7); WOOD=('#a07d5a',4); WOOD2=('#7f644b',4)
BLUE=('#7399b8',4); BLUE2=('#7399b8',4); FRAME=('#86a9c0',4); STONE=('#cbbda6',5); GREY=('#a3a5a4',5); ROPE=('#b39a70',0); GLASS=('#5f7486',9); HOLE=('#5d4a3b',5)
NAMES={13:'glow',12:'clay',8:'wall',7:'roof_straw',4:'wood',5:'stone',9:'metal',0:'cloth'}
class Soft:
    def __init__(s,seed,bend=None): s.v=[]; s.f=[]; s.c=[]; s.part=[]; s.n=0; s.r=np.random.default_rng(seed); s.bend=bend or (lambda p:p); s.shade=[]; s.marks=[]; s.over=[]
    def u(s,a,b): return s.r.uniform(a,b)
    def add(s,bm,c,bent=True,shade=None):
        """takes a bmesh over. c: colour, or function(face)->colour. bent: follows the walls. shade(point)->0..1 towards the wall's foot colour"""
        bmesh.ops.triangulate(bm,faces=bm.faces[:]); bmesh.ops.dissolve_degenerate(bm,dist=1e-4,edges=bm.edges[:]); bmesh.ops.triangulate(bm,faces=bm.faces[:]); bm.verts.index_update(); k=len(s.v)
        for w in bm.verts: p=V(*w.co); s.shade.append(shade(p) if shade else 0.); s.v.append(s.bend(p) if bent else p)
        for q in bm.faces: s.f.append([w.index+k for w in q.verts]); s.c.append(c(q) if callable(c) else c); s.part.append(s.n)
        s.n+=1; bm.free()
    def round(s,bm,w,seg=1,keep=lambda e:True,angle=30):
        g=[e for e in bm.edges if len(e.link_faces)==2 and e.calc_face_angle(0)>math.radians(angle) and keep(e)]
        if w>0: bmesh.ops.bevel(bm,geom=g,offset=w,segments=seg,profile=.5,affect='EDGES',clamp_overlap=True,material=-1)
    def hull(s,pts,c,w=.04,seg=1,bent=True,open=None):
        """convex part with rounded edges. open(point): True for the points of the hidden side, which is left out"""
        bm=bmesh.new(); [bm.verts.new(p) for p in pts]; bmesh.ops.convex_hull(bm,input=bm.verts[:]); bmesh.ops.delete(bm,geom=[q for q in bm.verts if not q.link_faces],context='VERTS')
        bmesh.ops.dissolve_limit(bm,angle_limit=.09,verts=bm.verts[:],edges=bm.edges[:]); bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]); bm.normal_update()
        o=(lambda p:open(V(*p))) if open else (lambda p:False); s.round(bm,w,seg,lambda e:not all(o(q.co) for q in e.verts))
        if open: bmesh.ops.delete(bm,geom=[q for q in bm.faces if all(o(x.co) for x in q.verts)],context='FACES')
        s.add(bm,c,bent)
    def box(s,pl,u0,u1,n0,n1,z0,z1,c,w=.04,j=0.,**k):
        """box on a wall pl=(origin, along, outwards), its back in the wall is left out"""
        O,U,N=pl; q=lambda:s.u(-j,j) if j else 0.
        s.hull([O+U*(u+q())+N*n+V(0,0,z+q()) for u in (u0,u1) for n in (n0,n1) for z in (z0,z1)],c,min(w,.3*min(u1-u0,z1-z0)),open=lambda p:(p-O)@N<n0+1e-4,**k)
    def block(s,lo,hi,c,w=.05,bent=False,open=None): s.hull([V(x,y,z) for x in (lo[0],hi[0]) for y in (lo[1],hi[1]) for z in (lo[2],hi[2])],c,w,bent=bent,open=open)
    def beam(s,p,q,w,h,c,r=.035,up=(0,1,0)):
        p,q=V(*p),V(*q); d=q-p; d/=np.linalg.norm(d); x=np.cross(d,V(*up)); x/=np.linalg.norm(x); z=np.cross(x,d); s.hull([e+x*a*w/2+z*b*h/2 for e in (p,q) for a in (-1,1) for b in (-1,1)],c,r,bent=False)
    def grid(s,rings,c,caps=True,bent=False,closed=True):
        """rings of equal length joined to a skin"""
        bm=bmesh.new(); R=[[bm.verts.new(p) for p in r] for r in rings]; n=len(R[0]); 
        for a,b in zip(R,R[1:]):
            for i in range(n if closed else n-1): bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i]))
        if caps: bm.faces.new(R[0][::-1]); bm.faces.new(R[-1])
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]); s.add(bm,c,bent)
    def tube(s,P,r,c,k=4):
        P=np.array(P,float); T=np.gradient(P,axis=0); R=[]
        for p,t in zip(P,T): t=t/np.linalg.norm(t); a=np.cross(t,V(0,1,0)); a/=np.linalg.norm(a); b=np.cross(t,a); R.append([p+r*(math.cos(q)*a+math.sin(q)*b) for q in np.arange(k)*2*math.pi/k])
        s.grid(R,c,caps=False)
    def mark(s,name,p,yaw=0.): s.marks.append((name,V(*p),yaw))
    # ---- worn plaster: corner colours that fade out into the wall, laid 1 cm on it
    def onwall(s,pl,tree):
        O,U,N=pl
        def f(u,z,out=.012):
            p=s.bend(O+U*u+V(0,0,z)); hit=tree.ray_cast(Vector(p+N*.5),Vector(-N)); return V(*hit[0])+N*out if hit[0] is not None else p+N*out
        return f
    def worn(s,pl,tree,patches=(),cracks=(),c=WALL):
        """patches: (u, z, half width, half height, strength 0..1); cracks: lists of (u, z, half width of the line)"""
        at=s.onwall(pl,tree); N=pl[2]
        def lay(P,T,S,c=c):
            k=len(s.v); s.v+=P; s.shade+=S; 
            for t in T:
                a=np.cross(P[t[1]]-P[t[0]],P[t[2]]-P[t[0]]); t=t if a@N>0 else t[::-1]; s.f.append([i+k for i in t]); s.c.append(c); s.part.append(s.n)
            s.n+=1
        for u,z,a,b,q in patches:
            n=8; r=[s.u(.75,1.2) for _ in range(n)]; P=[]; S=[]
            for e,m in ((1.,0.),(.62,q)):
                for i in range(n): t=2*math.pi*i/n; x,y=u+a*r[i]*e*math.cos(t),z+b*r[i]*e*math.sin(t); f=s.foot(y); P.append(at(x,y)); S.append(f+(1-f)*m)
            lay(P,[(i,(i+1)%n,n+i) for i in range(n)]+[((i+1)%n,n+(i+1)%n,n+i) for i in range(n)]+[(n,n+i,n+i+1) for i in range(1,n-1)],S)
        for C in cracks: 
            P=[]; m=len(C)
            for u,z,w in C: P+=[at(u-w,z,.014),at(u+w,z,.014)]
            lay(P,[t for i in range(m-1) for t in ((2*i,2*i+1,2*i+2),(2*i+1,2*i+3,2*i+2))],[.75]*len(P))
    def bare(s,pl,tree,u,z,L): # stones where plaster has fallen off. L: (from the left, up, width, height) each
        at=s.onwall(pl,tree); s.worn(pl,tree,[(u,z,.62,.40,.95)])
        for a,b,w,t in L:
            bm=bmesh.new(); O=[(0,.05),(.06,0),(w-.05,.01),(w,.06),(w-.02,t-.05),(w-.07,t),(.04,t-.01)]; m=len(O); R=[[bm.verts.new(at(u+a+(x if k else w/2+(x-w/2)*.80),z+b+(y if k else t/2+(y-t/2)*.74),.012 if k else .04)) for x,y in O] for k in (1,0)]
            bm.faces.new(R[1]); [bm.faces.new((R[0][i],R[0][(i+1)%m],R[1][(i+1)%m],R[1][i])) for i in range(m)]; bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]); bm.normal_update()
            if sum((f.normal.dot(Vector(pl[2])) for f in bm.faces))<0: bmesh.ops.reverse_faces(bm,faces=bm.faces[:])
            s.add(bm,STONE,False)
    def foot(s,z): return max(0.,min(1.,1-z/.75))*.8
    def tree(s,k0): # the skin made since face k0
        from mathutils.bvhtree import BVHTree
        return BVHTree.FromPolygons([tuple(p) for p in s.v],s.f[k0:])
    # ---- walls with real openings
    def walls(s,poly,y0,y1,holes,cuts,w=.08,rim=.035):
        """poly: outline in x and z, drawn out along y. holes: (pl,u0,u1,z0,z1,depth). cuts: heights where the wall may bend"""
        def ob(bm): me=bpy.data.meshes.new('t'); bm.to_mesh(me); bm.free(); o=bpy.data.objects.new('t',me); bpy.context.scene.collection.objects.link(o); return o
        bm=bmesh.new(); a=[bm.verts.new((x,y0,z)) for x,z in poly]; b=[bm.verts.new((x,y1,z)) for x,z in poly]; n=len(poly); bm.faces.new(a); bm.faces.new(b[::-1]); [bm.faces.new((a[i],b[i],b[(i+1)%n],a[(i+1)%n])) for i in range(n)]; bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
        s.round(bm,w,2,lambda e:abs(e.verts[0].co.z-e.verts[1].co.z)>1 and abs(e.verts[0].co.x-e.verts[1].co.x)<.01); body=ob(bm); cut=bmesh.new()
        for (O,U,N),u0,u1,z0,z1,d in holes:
            P=[cut.verts.new(O+U*u+N*m+V(0,0,z)) for u in (u0,u1) for m in (-d,.5) for z in (z0,z1)]; [cut.faces.new([P[i] for i in q]) for q in ((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3))]
        bmesh.ops.recalc_face_normals(cut,faces=cut.faces[:]); m=body.modifiers.new('b','BOOLEAN'); m.solver='EXACT'; m.object=ob(cut); bm=bmesh.new(); bm.from_object(body,bpy.context.evaluated_depsgraph_get()); [bpy.data.objects.remove(o) for o in list(bpy.context.scene.collection.objects) if o.name[0]=='t' and o.name.split('.')[0]=='t']
        bmesh.ops.dissolve_limit(bm,angle_limit=.01,verts=bm.verts[:],edges=bm.edges[:]); bm.normal_update()
        def rimmed(e): # the outer edge of an opening: both ends on the wall, one side wall and one side reveal
            c=(e.verts[0].co+e.verts[1].co)/2
            for (O,U,N),u0,u1,z0,z1,d in holes:
                q=V(*c)-O; u=q@U
                if all(abs((V(*k.co)-O)@N)<1e-3 for k in e.verts) and u0-1e-3<u<u1+1e-3 and z0-1e-3<c.z<z1+1e-3: return True
        s.round(bm,rim,1,rimmed,80)
        for z in cuts: bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],dist=1e-4,plane_co=(0,0,z),plane_no=(0,0,1))
        gone=[q for q in bm.faces if any((q.calc_center_median()-Vector(O)).dot(Vector(N))<-d+.004 and (q.calc_center_median()-Vector(O)).dot(Vector(N))>-d-.004 and u0<(V(*q.calc_center_median())-O)@U<u1 and z0<q.calc_center_median().z<z1 for (O,U,N),u0,u1,z0,z1,d in holes)]; bmesh.ops.delete(bm,geom=gone,context='FACES')
        s.add(bm,WALL,True,lambda p:s.foot(p[2]))
    def along(s,v,f,c,fn):
        """UV.x: the kind. UV.y, for walls laid in stone (14, 15): metres along the wall; the glTF export turns y into 1-y, so 1-metres is written"""
        out=np.zeros((len(f),3,2)); k=np.array([q[1] for q in c]); out[:,:,0]=k[:,None]; w=(k==14)|(k==15); P=v[f]; x=(np.abs(fn[:,0])>np.abs(fn[:,1]))[:,None]
        out[:,:,1]=np.where(w[:,None],1-np.where(x,P[:,:,1]+3.7,P[:,:,0]),0); return out.reshape(-1,2)
    # ---- one mesh
    def mesh(s,name,split=58,one=True):
        v=np.array(s.v); f=np.array(s.f); a=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); L=np.linalg.norm(a,axis=1); ok=L>1e-8; f,a,L=f[ok],a[ok],L[ok]; c=[q for q,k in zip(s.c,ok) if k]; fn=a/L[:,None]; near={}; key=[tuple(np.round(p,4)) for p in v]
        for i,t in enumerate(f): [near.setdefault((key[j]),[]).append(i) for j in t]
        part=np.array(s.part)[ok]; cs=math.cos(math.radians(split)); N=[]
        for i,t in enumerate(f): # large flat faces keep their own light, the rounding carries the change
            for j in t: q=[k for k in near[key[j]] if part[k]==part[i]]; q=np.array(q); q=q[fn[q]@fn[i]>cs]; m=(fn[q]*L[q][:,None]).sum(0); N.append(m/max(np.linalg.norm(m),1e-9))
        used=sorted(set(q[1] for q in c),reverse=True); me=bpy.data.meshes.new(name); me.from_pydata([tuple(p) for p in v],[],f.tolist())
        for m in (['kinds'] if one else [NAMES[k] for k in used]): x=bpy.data.materials.get(m) or bpy.data.materials.new(m); x.use_nodes=x.use_backface_culling=True; x.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=1; x.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(1,1,1,1); me.materials.append(x)
        if not one: me.polygons.foreach_set('material_index',[used.index(q[1]) for q in c])
        rgb=lambda h:V(*(int(h[i:i+2],16)/255 for i in (1,3,5))); col=np.ones((len(f)*3,4)); foot=rgb(getattr(s,'footc',FOOT[0])); 
        for i,t in enumerate(f):
            for k,j in enumerate(t): col[i*3+k,:3]=rgb(c[i][0])*(1-s.shade[j])+foot*s.shade[j]
        me.uv_layers.new(name='UVMap').data.foreach_set('uv',s.along(v,f,c,fn).astype(np.float32).ravel())
        at=me.color_attributes.new('Color','BYTE_COLOR','CORNER'); at.data.foreach_set('color_srgb',col.astype(np.float32).ravel()); me.color_attributes.active_color=at
        me.polygons.foreach_set('use_smooth',[True]*len(f)); me.normals_split_custom_set([tuple(n) for n in N]); me.update(); o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o); return o
