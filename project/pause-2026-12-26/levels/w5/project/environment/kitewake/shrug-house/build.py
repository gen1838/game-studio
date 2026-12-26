# python-with-bpy build.py [-x] [-v] [name ...]   builds the houses of Shrug. -x writes the glb files here.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE); import bpy,bmesh; from collections import Counter,defaultdict
bpy.ops.wm.read_factory_settings(use_empty=True); import numpy as np, shrug
from mathutils.bvhtree import BVHTree
from mathutils import Vector
def check(o):
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=0); n=sum(1 for e in bm.edges if len(e.link_faces)!=2); bm.free(); return 'open edges %d'%n
def crossings(h,allowed):
    """every pair of parts whose surfaces cut each other, less the pairs that are meant to be joined"""
    T=[]
    for o in h.solids: v=[Vector(p) for p in o['v']]; T.append((BVHTree.FromPolygons(v,o['f'],epsilon=0),o['v'].min(0),o['v'].max(0)))
    bad=defaultdict(list); good=Counter()
    for i in range(len(T)):
        for j in range(i+1,len(T)):
            if (T[i][1]>T[j][2]).any() or (T[j][1]>T[i][2]).any(): continue
            if T[i][0].overlap(T[j][0]):
                k=tuple(sorted((h.solids[i]['name'],h.solids[j]['name'])))
                if k in allowed: good[k]+=1
                else: bad[k].append(((np.maximum(T[i][1],T[j][1])+np.minimum(T[i][2],T[j][2]))/2).round(2).tolist())
    return bad,good
if __name__=='__main__':
    for name in [a for a in sys.argv[1:] if a[0]!='-'] or list(shrug.BUILD):
        bpy.ops.wm.read_factory_settings(use_empty=True); make,make_far,o=shrug.BUILD[name]; h=make(); a=h.mesh(name,o); h.place_empties(o); f=make_far() if make_far else None; b=f and f.mesh('far_'+name,o); co=np.array([v.co for v in a.data.vertices])
        print('%s: near %d, far %d triangles, %d empties, size'%(name,len(a.data.polygons),len(b.data.polygons) if b else 0,len(h.empties)),co.min(0).round(2),co.max(0).round(2),'|',check(a),'| far',b and check(b))
        for i in h.solids: # name parts that are not closed
            e=Counter(tuple(sorted((tuple(np.round(i['v'][a],4)),tuple(np.round(i['v'][b],4))))) for f_ in i['f'] for a,b in zip(f_,f_[1:]+f_[:1])); n=sum(v!=2 for v in e.values()); m=Counter((tuple(np.round(i['v'][a],4)),tuple(np.round(i['v'][b],4))) for f_ in i['f'] for a,b in zip(f_,f_[1:]+f_[:1])); m=sum(k>1 and a!=b for (a,b),k in m.items()); m and print('  a face looks inwards:',i['name'],m,i['v'].mean(0).round(1)); n and print('  not closed:',i['name'],n,i['v'].mean(0).round(1))
        if '-v' in sys.argv: k=Counter(); [k.update({h.solids[i]['name']:1}) for i in h.sid]; print(k.most_common())
        bad,good=crossings(h,shrug.JOINED); print('  joined on purpose:',dict(good)); print('  CUTS BY ACCIDENT:',{k:(len(v),v[:4]) for k,v in bad.items()} or 'none')
        if '-x' in sys.argv:
            for q in (a,b):
                if q: del q['solid']
            bpy.ops.export_scene.gltf(filepath=os.path.join(os.environ.get('OUT',HERE),name+'.glb'),export_format='GLB',export_yup=True,export_apply=True,export_vertex_color='ACTIVE',export_normals=True,export_extras=False)
