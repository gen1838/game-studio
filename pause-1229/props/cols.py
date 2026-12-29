import bpy,sys,glob,collections
P='/home/user/game-studio/kitewake/props/'
L="bell_frame bell bell_clapper bell_rope crane wheel wheel_gear wheel_copper wheel_copper_gear harbour_winch hoist_wheel hoist_pinion hoist_house hoist_head hoist_head_wheel hoist_car hoist_rope deck_lantern hand_winch hand_winch_drum boiler boiler_pipe weather_vane weather_vane_arrow winch winch_crank winch_drum wind_flag wind_flag_cloth handle_bell house_bell house_bell_clapper house_fence rope_fence rope_fence_net drum".split()
T=collections.defaultdict(lambda: [0,set()])
for n in L:
    bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=P+n+'.glb')
    for o in bpy.data.objects:
        if o.type!='MESH' : continue
        ca=o.data.color_attributes[0]
        for f in o.data.polygons:
            i=f.loop_indices[0] if ca.domain=='CORNER' else o.data.loops[f.loop_indices[0]].vertex_index
            c=ca.data[i].color_srgb; h='#%02x%02x%02x'%tuple(round(x*255) for x in c[:3])
            m=o.data.materials[f.material_index].name.split('.')[0]
            T[(m,h)][0]+=f.area;T[(m,h)][1].add(n)
for (m,h),(a,s) in sorted(T.items(),key=lambda q:-q[1][0]): print(m,h,round(a,1),' '.join(sorted(s))[:110])
