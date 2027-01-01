import bpy,pickle,numpy as np
bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath='out/fergus_pilot.glb');o=[]
for b in bpy.data.objects:
    if b.type!='MESH': continue
    m=b.data;W=np.array(b.matrix_world);V=np.array([v.co for v in m.vertices])@W[:3,:3].T+W[:3,3];F=[tuple(p.vertices) for p in m.polygons];a=m.color_attributes[0] if m.color_attributes else None
    C=[]
    for p in m.polygons: q=np.array((a.data[p.loop_indices[0]] if a.domain=='CORNER' else a.data[p.vertices[0]]).color_srgb)[:3] if a else np.array([.8,.7,.6]);C.append(tuple(q))
    u=m.uv_layers[0].data if m.uv_layers else None;o.append(dict(name=b.name,V=V,F=F,C=C,mat=[m.materials[p.material_index].name.split('.')[0]=='face' for p in m.polygons],UV=[[tuple(u[i].uv) for i in p.loop_indices] for p in m.polygons] if u else None,loc=[tuple(x) for x in b.matrix_world.translation]  if 0 else None))
pickle.dump(o,open('_glb.pkl','wb'));print([(q['name'],len(q['F'])) for q in o])
