"""Builds Tam in Blender from parts.pkl: tam.glb and tam.blend (rigged, three poses), tam_pilot.glb (kite pose, applied).
Run: python data.py, then <python with bpy> build.py <output folder>"""
import bpy,sys,os,pickle,numpy as np
from mathutils import Matrix,Vector
HERE=os.path.dirname(os.path.abspath(__file__));OUT=sys.argv[1] if len(sys.argv)>1 else HERE
D=pickle.load(open(HERE+'/parts.pkl','rb'));J=D['J'];ORD=D['ORD']
def srgb(h): return [int(h[i:i+2],16)/255 for i in(1,3,5)]
def reset(): bpy.ops.wm.read_factory_settings(use_empty=True)
def material(name,img=None):
    m=bpy.data.materials.new(name);m.use_nodes=True;t=m.node_tree;b=next(n for n in t.nodes if n.type=='BSDF_PRINCIPLED');b.inputs['Roughness'].default_value=1.;b.inputs['Metallic'].default_value=0.
    if img:
        i=t.nodes.new('ShaderNodeTexImage');i.image=bpy.data.images.load(img);t.links.new(i.outputs['Color'],b.inputs['Base Color'])
    else:
        a=t.nodes.new('ShaderNodeVertexColor');a.layer_name='Color';t.links.new(a.outputs['Color'],b.inputs['Base Color'])
    return m
def move(p,pose):
    """V and copied normals in a pose"""
    if pose is None: return p['V'],p['NV']
    R,T=D['poses'][pose];V=np.zeros_like(p['V']);N=None if p['NV'] is None else np.zeros_like(p['NV'])
    for b,w in p['W'].items():
        V+=w[:,None]*(p['V']@R[b].T+T[b])
        if N is not None: N+=w[:,None]*(p['NV']@R[b].T)
    return V,N
def point(q,bone,pose):
    if pose is None: return q
    R,T=D['poses'][pose];return R[bone]@q+T[bone]
def make(name,parts,mats,origin,pose=None,rigid=None):
    V=[];F=[];C=[];A=[];S=[];UV=[];M=[];N={};W={};o=0;BL=[]
    for p in parts:
        v,nv=(p['V'],p['NV']) if rigid is not None else move(p,pose)
        if rigid is not None: v=rigid(v)
        for i,f in enumerate(p['F']):
            F.append([o+a for a in f]);c=srgb(p['C'][i]);C+=[c+[float(p['A'][a])] for a in f];UV+=[tuple(u) for u in p['UV'][i]] if p['UV'] else [(0,0)]*len(f);M.append(1 if i<(p['nface'] or 0) else 0)
            if i<(p['nface'] or 0):
                for k in range(len(f)): C[-len(f)+k]=[1,1,1,float(p['A'][f[k]])]     # the picture already holds the skin colour
        S+=[(o+a,o+b) for a,b in p['S'] or ()]
        if nv is not None:
            for i,n in enumerate(nv): N[o+i]=n
        for b,w in p['W'].items(): W.setdefault(b,[]).append((o,w))
        q=p.get('B');q=np.zeros_like(v) if q is None else q
        if pose is not None and rigid is None: q=q@D['poses'][pose][0]['Head'].T      # the blink turns with the head
        if BV: v=v+q*BV
        BL.append(q);V.append(v);o+=len(v)
    V=np.concatenate(V)-origin;me=bpy.data.meshes.new(name);me.from_pydata(V.tolist(),[],F);me.validate(clean_customdata=False)
    assert len(me.polygons)==len(F),name
    me.polygons.foreach_set('use_smooth',[True]*len(F));me.polygons.foreach_set('material_index',M if len(mats)>1 else [0]*len(F))
    ca=me.color_attributes.new('Color','BYTE_COLOR','CORNER');ca.data.foreach_set('color_srgb',np.array(C,'f').ravel());me.color_attributes.active_color=ca;me.color_attributes.render_color_index=0
    if any(p['UV'] for p in parts): l=me.uv_layers.new(name='UVMap');l.data.foreach_set('uv',np.array(UV,'f').ravel())
    sh=set((min(a,b),max(a,b)) for a,b in S)
    if sh:
        at=me.attributes.new('sharp_edge','BOOLEAN','EDGE');at.data.foreach_set('value',[tuple(sorted(e.vertices)) in sh for e in me.edges])
    for m in mats: me.materials.append(m)
    ob=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(ob);ob.location=origin
    BL=np.concatenate(BL)
    if np.abs(BL).max()>1e-6 and '--still' not in sys.argv:
        ob.shape_key_add(name='Basis');k=ob.shape_key_add(name='blink');k.data.foreach_set('co',(V+BL).astype('f').ravel());k.value=float(os.environ.get('KEY','0'))
    if N:
        me.update();cn=np.array([l.normal[:] for l in me.corner_normals] if False else [list(c.vector) for c in me.corner_normals])
        for l in me.loops:
            if l.vertex_index in N: cn[l.index]=N[l.vertex_index]
        me.normals_split_custom_set([tuple(x) for x in cn])
    return ob,W
BV=float(os.environ.get('BLINK','0'))
def by(o): return [p for p in D['parts'] if p['obj']==o]
def tris(): return {o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in bpy.data.objects if o.type=='MESH'}
def export(path,**k):
    bpy.ops.export_scene.gltf(filepath=path,export_format='GLB',export_yup=True,export_vertex_color='ACTIVE',export_all_vertex_colors=False,export_normals=True,export_texcoords=True,export_materials='EXPORT',export_cameras=False,export_lights=False,**k);print(path,os.path.getsize(path)//1024,'kB',tris(),sum(tris().values()))
FACE=HERE+'/tam_face_%s.png'%os.environ.get('LOOK','calm')
def far(pose):
    """distant version: every part welded to a coarse copy, 1,500 triangles in all"""
    for name,obj,target in(('far_pilot','pilot',930),('far_head','head',470),('far_scarf','scarf',100)):
        src=bpy.data.objects[obj]
        if obj=='head': keep=('skull','cap','band');
        me=src.data.copy();o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o);o.location=src.location
        o.shape_key_clear() if o.data.shape_keys else None;n=sum(len(p.vertices)-2 for p in me.polygons);m=o.modifiers.new('d','DECIMATE');m.ratio=min(1,target/n);m.use_collapse_triangulate=True
        dg=bpy.context.evaluated_depsgraph_get();o.data=bpy.data.meshes.new_from_object(o.evaluated_get(dg),depsgraph=dg);o.modifiers.clear()
def pilot():
    reset();mt=material('paint');mf=material('face',FACE);hip=point(J['Hips'],'Hips','hang')
    def rel(v): return v-hip
    make('pilot',by('pilot'),[mt],hip,'hang');make('head',by('head'),[mt,mf],point(J['Head'],'Head','hang'),'hang')
    # the scarf runs straight back from where it leaves the wrap
    at=point(D['scarf0'],'UpperChest','hang');make('scarf',by('scarf'),[mt],at,None,lambda v:v-D['scarf0']+at)
    bc=point(D['bell0'],'UpperChest','hang');make('bell',by('bell'),[mt],bc,None,lambda v:v-D['bell0']+bc)
    for s,n in(('Left','grip_l'),('Right','grip_r')):
        e=bpy.data.objects.new(n,None);bpy.context.scene.collection.objects.link(e);e.empty_display_size=.05
        a=(J[s+'Fingers1']+J[s+'Fingers2'])/2;f=J[s+'Fingers1']-J[s+'Hand'];f/=np.linalg.norm(f);p=np.cross(f,[0,1.,0]);p/=np.linalg.norm(p);p=p if p[2]<0 else -p;e.location=point(J[s+'Fingers1']+p*.030+f*.006,s+'Hand','hang')
    # origin of the file: between the hips
    for o in bpy.data.objects: o.location=Vector(o.location)-Vector(hip)
    if '--far' in sys.argv: far('hang')
    bpy.context.view_layer.update();print('grips',[tuple(round(x,3) for x in bpy.data.objects[n].location) for n in('grip_l','grip_r')]);export(OUT+'/tam_pilot.glb')
def rigged():
    reset();mt=material('paint');mf=material('face',FACE);sc=bpy.context.scene;ad=bpy.data.armatures.new('TamRig');ar=bpy.data.objects.new('TamRig',ad);sc.collection.objects.link(ar);bpy.context.view_layer.objects.active=ar;bpy.ops.object.mode_set(mode='EDIT')
    kid={b:[c for c in ORD if D['PAR'][c]==b] for b in ORD};follow={'Hips':'Spine','Spine':'Chest','Chest':'UpperChest','UpperChest':'Neck','Neck':'Head'}
    for s in('Left','Right'): follow.update({s+'Shoulder':s+'UpperArm',s+'UpperArm':s+'LowerArm',s+'LowerArm':s+'Hand',s+'Hand':s+'Fingers1',s+'Fingers1':s+'Fingers2',s+'Thumb1':s+'Thumb2',s+'UpperLeg':s+'LowerLeg',s+'LowerLeg':s+'Foot',s+'Foot':s+'Toes'})
    for b in ORD:
        e=ad.edit_bones.new(b);e.head=J[b];pr=D['PAR'][b]
        if b in follow: e.tail=J[follow[b]]
        else:
            d=J[b]-J[pr];d=d/max(np.linalg.norm(d),1e-6);d={'Head':np.array([0,0,1.]),'Satchel':np.array([0,0,-1.]),'Bell':np.array([0,0,-1.])}.get(b,d);e.tail=J[b]+d*{'Head':.25,'Satchel':.15,'Bell':.04}.get(b,.04)
        if pr: e.parent=ad.edit_bones[pr]
    bpy.ops.object.mode_set(mode='OBJECT')
    for n in('pilot','head','scarf','bell'):
        ob,W=make(n,by(n),[mt,mf] if n=='head' else [mt],np.zeros(3))
        for b,l in W.items():
            g=ob.vertex_groups.new(name=b)
            for o,w in l:
                for i in np.nonzero(w>.004)[0]: g.add([int(o+i)],float(w[i]),'REPLACE')
        ob.parent=ar;m=ob.modifiers.new('rig','ARMATURE');m.object=ar
        cnt=[len(v.groups) for v in ob.data.vertices];assert min(cnt)>0 and max(cnt)<=4,(n,min(cnt),max(cnt))
    ar.animation_data_create()
    for pn,(R,T) in D['poses'].items():
        if pn=='rest': continue
        act=bpy.data.actions.new(pn);act.use_fake_user=True;ar.animation_data.action=act
        for pb in ar.pose.bones: pb.rotation_mode='QUATERNION';pb.matrix_basis.identity()
        for b in ORD:
            M=np.eye(4);M[:3,:3]=R[b];M[:3,3]=T[b];pb=ar.pose.bones[b];bpy.context.view_layer.update();pb.matrix=Matrix(M.tolist())@pb.bone.matrix_local
        bpy.context.view_layer.update()
        for b in ORD:
            pb=ar.pose.bones[b];pb.keyframe_insert('rotation_quaternion',frame=1)
            if b=='Hips': pb.keyframe_insert('location',frame=1)
        err=max(np.abs(np.array(ar.pose.bones[b].head)-(R[b]@J[b]+T[b])).max() for b in ORD);print('pose',pn,'largest error %.4f m'%err)
    ar.animation_data.action=bpy.data.actions['stand']
    export(OUT+'/tam.glb',export_animations=True,export_animation_mode='ACTIONS',export_skins=True,export_all_influences=False)
    bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=OUT+'/tam.blend',compress=True)
def still(name,pose,waves):
    """no bones, scarf laid in the wind: only for looking at her with the game's ink"""
    reset();mt=material('paint');mf=material('face',FACE)
    for n in('pilot','head','bell'): make(n,by(n),[mt,mf] if n=='head' else [mt],np.zeros(3),pose)
    for i,V in enumerate(D[waves]):
        k=iter([V]);make('scarf%d'%i,by('scarf'),[mt],np.zeros(3),None,lambda v:V)
    export(OUT+name)
if '--look' in sys.argv: still('/e_'+os.environ['NAME']+'.glb','rest','trail')
elif '--still' in sys.argv: still('/tam_still.glb','stand','waves');still('/tam_turn.glb','rest','trail')
else: pilot();rigged()
