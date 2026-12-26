# python-with-bpy build.py [-x] [-v] [name ...]   builds harbour_house and the village houses. -x writes the glb files here.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE); import bpy; from collections import Counter
bpy.ops.wm.read_factory_settings(use_empty=True); import parts,hero,village
def check(o): # closed, and outward
    import bmesh; bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=0); n=sum(1 for e in bm.edges if len(e.link_faces)!=2); v=bm.calc_volume(signed=True); bm.free(); return 'open edges %d, volume %.0f'%(n,v)
names=[a for a in sys.argv[1:] if a[0]!='-'] or ['harbour_house']+list(village.KIND)
for i,name in enumerate(names):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if name=='harbour_house': h,f,o=hero.hero(),hero.far(),hero.ORIGIN
    else: h,f,o=village.house(name,False,7+i),village.house(name,True),(0,0,0)
    a=h.mesh(name,o); h.place_empties(o); b=f.mesh('far_'+name,o); co=[v.co for v in a.data.vertices]
    print('%s: near %d, far %d triangles, %d empties, size'%(name,len(a.data.polygons),len(b.data.polygons),len(h.empties)),' '.join('%.2f..%.2f'%(min(c[k] for c in co),max(c[k] for c in co)) for k in range(3)),'|',check(a),'| far',check(b))
    if '-v' in sys.argv: k=Counter(h.sid); print(Counter({c:sum(n for i,n in k.items() if h.solids[i]['c'][0]==c) for c in set(x['c'][0] for x in h.solids)}))
    if os.environ.get('SCRATCH'): bpy.ops.wm.save_as_mainfile(filepath=os.path.join(os.environ['SCRATCH'],name+'.blend'))
    if '-x' in sys.argv:
        for q in (a,b): del q['solid']
        bpy.ops.export_scene.gltf(filepath=os.path.join(HERE,name+'.glb'),export_format='GLB',export_yup=True,export_apply=True,export_vertex_color='ACTIVE',export_normals=True,export_extras=False)
