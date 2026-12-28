# python-with-bpy build.py [-x] [-n] [house ...]   builds Doorstep's houses of the new look. -x writes the glb files here. -n: one material for each kind.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[HERE,os.path.dirname(HERE)]; import bpy; from collections import Counter
import soft,houses,harbour
for name in [a for a in sys.argv[1:] if a[0]!='-'] or ['harbour_house']+list(houses.KIND):
    bpy.ops.wm.read_factory_settings(use_empty=True); one='-n' not in sys.argv
    h,f=(harbour.make(),harbour.make(True)) if name=='harbour_house' else (houses.house(name,3),houses.far(name,3)); a=h.mesh(name,one=one); b=f.mesh('far_'+name,40,one)
    for n,p,yaw in h.marks: e=bpy.data.objects.new(n,None); e.location=p; e.rotation_euler=(0,0,yaw); bpy.context.scene.collection.objects.link(e)
    co=[v.co for v in a.data.vertices]; print('%s: near %d, far %d triangles, %d marks, size'%(name,len(a.data.polygons),len(b.data.polygons),len(h.marks)),' '.join('%.2f..%.2f'%(min(c[k] for c in co),max(c[k] for c in co)) for k in range(3)),'' if '-v' not in sys.argv else (Counter(c[0] for c in h.c),Counter(c[0] for c in f.c)))
    if '-x' in sys.argv: bpy.ops.export_scene.gltf(filepath=os.path.join(HERE,name+'.glb'),export_format='GLB',export_yup=True,export_apply=True,export_vertex_color='ACTIVE',export_normals=True)
