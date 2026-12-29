# nl.py out.png w h samples camx,y,z tx,ty,tz fov  file@x@y@deg@scale ...   (Blender axes)
import bpy,sys,math
from mathutils import Vector
import json
out,w,h,sm,cam,to,fov,*items=sys.argv[1:]
NL='/home/user/game-studio/project/props/kitewake/new-look/'
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
facts=json.load(open(NL+'textures/textures.json'))
def mat(m,tex=None):
    m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF']
    for l in list(b.inputs['Base Color'].links): t.links.remove(l)
    a=t.nodes.new('ShaderNodeVertexColor');a.layer_name='Color' if tex!='ground' else ''
    src=a.outputs[0]
    if tex in facts:
        i=t.nodes.new('ShaderNodeTexImage');i.image=bpy.data.images.load(NL+'textures/'+tex+'.png')
        u=t.nodes.new('ShaderNodeUVMap');mp=t.nodes.new('ShaderNodeMapping');k=1/facts[tex]['metres'];mp.inputs['Scale'].default_value=(k,k,k)
        t.links.new(u.outputs[0],mp.inputs[0]);t.links.new(mp.outputs[0],i.inputs[0])
        x=t.nodes.new('ShaderNodeMix');x.data_type='RGBA';x.blend_type='MULTIPLY';x.inputs[0].default_value=1
        d=t.nodes.new('ShaderNodeMix');d.data_type='RGBA';d.blend_type='DIVIDE';d.inputs[0].default_value=1;d.inputs[7].default_value=(*[c**2.2 for c in facts[tex]['mean']],1)
        t.links.new(i.outputs[0],d.inputs[6]);t.links.new(d.outputs[2],x.inputs[6]);t.links.new(src,x.inputs[7]);src=x.outputs[2]
    t.links.new(src,b.inputs['Base Color']);b.inputs['Roughness'].default_value=1;b.inputs['Specular IOR Level'].default_value=.1
    if tex=='plant':
        tr=t.nodes.new('ShaderNodeBsdfTranslucent');ms=t.nodes.new('ShaderNodeMixShader');ms.inputs[0].default_value=.5;t.links.new(src,tr.inputs[0]);t.links.new(b.outputs[0],ms.inputs[1]);t.links.new(tr.outputs[0],ms.inputs[2]);t.links.new(ms.outputs[0],t.nodes['Material Output'].inputs[0])
for it in items:
    f,x,y,d,s=it.split('@');old=set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=f)
    new=set(bpy.data.objects)-old
    for o in new:
        if o.name.startswith('far_'): bpy.data.objects.remove(o);continue
        if o.type!='MESH': continue
        o.data.color_attributes[0].name='Color'
        for m in o.data.materials: mat(m,m.name.split('.')[0])
        if o.parent is None:
            o.rotation_mode='XYZ';o.location=(float(x),float(y),0);o.rotation_euler=(0,0,math.radians(float(d)));o.scale=(float(s),)*3
bpy.ops.mesh.primitive_plane_add(size=200);g=bpy.context.object;m=bpy.data.materials.new('g');m.use_nodes=True;m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.17,.27,.07,1);m.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=1;m.node_tree.nodes['Principled BSDF'].inputs['Specular IOR Level'].default_value=0;g.data.materials.append(m)
l=bpy.data.lights.new('s','SUN');l.energy=4.2;l.color=(1,.9,.74);l.angle=.03;lo=bpy.data.objects.new('s',l);lo.rotation_euler=(math.radians(50),0,math.radians(-42));sc.collection.objects.link(lo)
wd=bpy.data.worlds.new('w');sc.world=wd;wd.use_nodes=True;wd.node_tree.nodes['Background'].inputs[0].default_value=(.42,.62,.9,1);wd.node_tree.nodes['Background'].inputs[1].default_value=.75
c=bpy.data.cameras.new('c');co=bpy.data.objects.new('c',c);sc.collection.objects.link(co);sc.camera=co
p=Vector([float(q) for q in cam.split(',')]);t=Vector([float(q) for q in to.split(',')]);co.location=p;co.rotation_euler=(t-p).to_track_quat('-Z','Y').to_euler();c.angle=math.radians(float(fov))
sc.render.engine='CYCLES';sc.cycles.samples=int(sm);sc.cycles.use_denoising=True;sc.cycles.max_bounces=3
sc.view_settings.view_transform='Standard';sc.render.resolution_x=int(w);sc.render.resolution_y=int(h);sc.render.filepath=out;bpy.ops.render.render(write_still=True)
