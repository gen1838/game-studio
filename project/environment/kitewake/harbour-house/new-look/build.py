# python-with-bpy build.py [-x] [-n] [house ...]   builds the houses of the new look. -x writes the glb files here. -n: one material for each kind.
import sys,os,math; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[HERE,os.path.dirname(HERE)]; import bpy; from collections import Counter
import soft,houses,village
def far(name,near): # the far model of today in the new colours: hidden backs left out, the timbers over the openings for them
    f=village.house(name,True); h=soft.Soft(1); new={'wall':soft.WALL,'roof':soft.STRAW}
    table={village.GLASS:soft.GLASS,village.STONE:soft.STONE,village.STEP:soft.STONE,village.TRIM:soft.BLUE,village.DOOR:soft.BLUE2,village.WOOD:soft.WOOD,village.WOODL:soft.WOOD}
    k=village.KIND[name]; W,D=k['w']/2,k['d']/2; o=f.mesh('t',(0,0,0)); m=o.data
    sid=list(f.sid); h.v=[tuple(v.co) for v in m.vertices]; h.shade=[0.]*len(h.v)
    for p in m.polygons:
        if p.normal.z<-.99 and all(h.v[i][2]<-1 for i in p.vertices): continue # below the ground
        q=f.solids[sid[p.index]]['c'][0]
        if q.split(':')[0]!='wall' and q.split(':')[0]!='roof' and all(abs(h.v[i][0])<W-.01 and abs(h.v[i][1])<D-.01 for i in p.vertices): continue
        h.f.append(list(p.vertices)); h.c.append(new.get(q.split(':')[0]) or table[q]); h.part.append(sid[p.index])
    S=k['rise']/(W+.1); Z=k['h']+k['rise']+.30; low={i for q,t in zip(h.f,h.c) if t==soft.STRAW for i in q}
    h.v=[(x,y,z-.18) if i in low and z<Z-S*(math.sqrt(x*x+.09)-.3)-.3 else (x,y,z) for i,(x,y,z) in enumerate(h.v)] # the thicker straw of the near model
    for n,((O,U,N),u0,u1,out,z0,z1) in enumerate(near.over):
        j=len(h.v); h.v+=[tuple(O+U*u+N*m+soft.V(0,0,z)) for m,z in ((0,z1),(out,z1),(out,z0)) for u in (u0,u1)]; h.shade+=[0.]*6; t=[(0,2,3),(0,3,1),(2,4,5),(2,5,3)]; h.f+=[[j+i for i in q] for q in t]; h.c+=[soft.WOOD]*4; h.part+=[900+n]*4
    bpy.data.objects.remove(o); return h
for name in [a for a in sys.argv[1:] if a[0]!='-'] or ['house_tall']:
    bpy.ops.wm.read_factory_settings(use_empty=True); one='-n' not in sys.argv; h=houses.house(name,3); a=h.mesh(name,one=one); b=far(name,h).mesh('far_'+name,30,one)
    for n,p in h.marks: e=bpy.data.objects.new(n,None); e.location=p; bpy.context.scene.collection.objects.link(e)
    co=[v.co for v in a.data.vertices]; print('%s: near %d, far %d triangles, size'%(name,len(a.data.polygons),len(b.data.polygons)),' '.join('%.2f..%.2f'%(min(c[k] for c in co),max(c[k] for c in co)) for k in range(3)),'' if '-v' not in sys.argv else sorted(Counter((p,c[0]) for p,c in zip(h.part,h.c)).items()))
    if '-x' in sys.argv: bpy.ops.export_scene.gltf(filepath=os.path.join(HERE,name+'.glb'),export_format='GLB',export_yup=True,export_apply=True,export_vertex_color='ACTIVE',export_normals=True)
