# Picture of a built house in the approved look, to compare with the approved picture. Not used by the game.
# python-with-bpy shot.py file.blend out.npz picture|x,y,z,tx,ty,tz,lens [object name]    then: python3 ink.py out.npz out.png [approved.png]
import sys,os,math,json; import bpy,numpy as np; from mathutils import Vector,Matrix
src,out,view=sys.argv[1:4]; only=sys.argv[4] if len(sys.argv)>4 else 'harbour_house'; HERE=os.path.dirname(os.path.abspath(__file__)); W,H=1440,1080
CAM=dict(az=.681,el=.038,d=33.005,f=1535.873,t=(-.844,2.329,3.037)); ORIGIN=(-2.83,5.8,0.) # fitted to house-final-gemini.png, 1152 x 864
bpy.ops.wm.open_mainfile(filepath=src); s=bpy.context.scene
for o in list(s.objects):
    if o.type!='MESH' or not (o.name in only.split(',')): bpy.data.objects.remove(o)
def ground(): # stand-in island for the picture only
    v=[];f=[];n=56; R=[(1,0.),(1.02,-.16),(.96,-1.0),(.74,-2.3),(.38,-3.8)]; ca,sa=math.cos(CAM['az']),math.sin(CAM['az'])
    for k,z in R:
        for i in range(n): a=2*math.pi*i/n; w=1+.045*math.sin(a*3+1)+.03*math.sin(a*7)+.02*math.sin(a*13+k*4); x,y=.9+9.0*k*w*math.cos(a),2.2+11.8*k*w*math.sin(a); v.append((x*ca-y*sa-ORIGIN[0],x*sa+y*ca-ORIGIN[1],z-.03+(.05*math.sin(i*2.1) if z else 0)))
    for r in range(len(R)-1): f+=[(r*n+i,(r+1)*n+i,(r+1)*n+(i+1)%n,r*n+(i+1)%n)[::-1] for i in range(n)]
    f.append(tuple(range(n))); me=bpy.data.meshes.new('ground'); me.from_pydata(v,[],f); me.update(); m=bpy.data.materials.new('paint_g'); me.materials.append(m); c=[(.682,.718,.412) if p.index==len(f)-1 or p.index<n else (.608,.529,.412) for p in me.polygons]
    a=me.color_attributes.new('Color','BYTE_COLOR','CORNER'); a.data.foreach_set('color_srgb',[x for p,k in zip(me.polygons,c) for _ in p.vertices for x in (*k,1)]); o=bpy.data.objects.new('ground',me); s.collection.objects.link(o)
if os.environ.get('GROUND','1')=='1': ground()
c=bpy.data.cameras.new('c'); cam=bpy.data.objects.new('c',c); s.collection.objects.link(cam); s.camera=cam; c.sensor_width=36
if view=='picture':
    az,el=CAM['az'],CAM['el']; fw=Vector((-math.sin(az)*math.cos(el),math.cos(az)*math.cos(el),-math.sin(el))); cam.location=Vector(CAM['t'])-Vector(ORIGIN)-fw*CAM['d']; cam.rotation_euler=fw.to_track_quat('-Z','Y').to_euler(); c.lens=36*CAM['f']/1152
else: q=[float(x) for x in view.split(',')]; cam.location=q[:3]; cam.rotation_euler=(Vector(q[3:6])-Vector(q[:3])).to_track_quat('-Z','Y').to_euler(); c.lens=q[6]
# regions: faces joined over every edge that gets no ink line
MAT=['wall','roof','trim','lamp','paint']
base=0; EDGES=[]; MW=lambda:np.array(cam.matrix_world.inverted()); bpy.context.view_layer.update(); CI=MW()
for o in [o for o in s.objects if o.type=='MESH']:
    me=o.data; nf=len(me.polygons); co=np.array([v.co[:] for v in me.vertices]); key={}; idx=np.empty(len(co),int); sid=list(o['solid']) if 'solid' in o else [0]*nf
    lv=np.array([l.vertex_index for l in me.loops]); ln=np.array([x.vector[:] for x in me.corner_normals]); col=np.empty(len(lv)*4); me.color_attributes['Color'].data.foreach_get('color_srgb',col); col=col.reshape(-1,4); par=list(range(nf))
    def find(a):
        while par[a]!=a: par[a]=par[par[a]]; a=par[a]
        return a
    ed={}
    for p in me.polygons:
        ls=list(p.loop_indices)
        for i in range(len(ls)):
            a,b=ls[i],ls[(i+1)%len(ls)]; ka,kb=(sid[p.index],*np.round(co[lv[a]],4)),(sid[p.index],*np.round(co[lv[b]],4))
            if ka>kb: a,b,ka,kb=b,a,kb,ka
            ed.setdefault((ka,kb),[]).append((p.index,a,b))
    for q in ed.values():
        if len(q)!=2: continue
        (p,a,b),(p2,a2,b2)=q; bend=min(ln[a]@ln[a2],ln[b]@ln[b2])<math.cos(math.radians(20)); tint=np.abs(col[a,:3]-col[a2,:3]).max()>.004 or me.polygons[p].material_index!=me.polygons[p2].material_index; quiet=col[a,3]<.5 and col[b,3]<.5
        if quiet or not (bend or tint): par[find(p)]=find(p2)
        else: EDGES.append((*co[lv[a]],*co[lv[b]],col[a,3],col[b,3]))
    at=me.attributes.new('reg','FLOAT','FACE'); at.data.foreach_set('value',[base+1+sid[i] for i in range(nf)]); base+=nf+1
    mt=me.attributes.new('mt','FLOAT','FACE'); nm=[m.name.split('.')[0] for m in me.materials]; mt.data.foreach_set('value',[MAT.index(nm[p.material_index]) if nm[p.material_index] in MAT else 5 for p in me.polygons]); o['faces']=nf
def mat(kind):
    m=bpy.data.materials.new(kind); m.use_nodes=True; t=m.node_tree; t.nodes.clear(); N=lambda x:t.nodes.new('ShaderNode'+x); out=N('OutputMaterial')
    if kind=='light': b=N('BsdfDiffuse'); b.inputs[0].default_value=(1,1,1,1); t.links.new(b.outputs[0],out.inputs[0]); return m
    e=N('Emission'); t.links.new(e.outputs[0],out.inputs[0]); 
    if kind=='flat': a=N('Attribute'); a.attribute_name='Color'; t.links.new(a.outputs['Color'],e.inputs[0]); return m
    x=N('CombineXYZ'); a=N('Attribute'); a.attribute_name='reg'; b=N('Attribute'); b.attribute_name='mt'; d=N('CameraData'); t.links.new(a.outputs['Fac'],x.inputs[0]); t.links.new(d.outputs['View Distance'],x.inputs[1]); t.links.new(b.outputs['Fac'],x.inputs[2]); t.links.new(x.outputs[0],e.inputs[0]); return m
r=s.render; r.engine='CYCLES'; y=s.cycles; y.device='CPU'; y.max_bounces=0; r.threads_mode='FIXED'; r.threads=2; r.film_transparent=True; r.resolution_x=W; r.resolution_y=H; r.image_settings.file_format='OPEN_EXR'; r.image_settings.color_mode='RGBA'; r.image_settings.color_depth='32'
w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; (w.node_tree.nodes.get('Background') or w.node_tree.nodes.new('ShaderNodeBackground')).inputs[1].default_value=0
l=bpy.data.lights.new('sun','SUN'); l.energy=math.pi; l.angle=.004; so=bpy.data.objects.new('sun',l); s.collection.objects.link(so); so.rotation_euler=Vector((-.56,-.39,-.73)).to_track_quat('-Z','Y').to_euler()
def go(kind,smp,box):
    m=mat(kind)
    for o in s.objects:
        if o.type=='MESH': 
            for i in range(len(o.data.materials)): o.data.materials[i]=m
    y.samples=smp; y.use_adaptive_sampling=False; y.use_denoising=False; r.resolution_percentage=200; y.pixel_filter_type='BOX'; y.filter_width=.01 if box else 1.; f=out+'.'+kind+'.exr'; r.filepath=f; bpy.ops.render.render(write_still=True); im=bpy.data.images.load(f); im.colorspace_settings.name='Non-Color'; a=np.empty(im.size[0]*im.size[1]*4,np.float32); im.pixels.foreach_get(a); os.remove(f); return a.reshape(im.size[1],im.size[0],4)[::-1]
np.savez(out,E=np.array(EDGES),CI=CI,F=c.lens/36*W*2,A=go('flat',1,True),L=go('id',1,True),S=go('light',4,False)[...,0])
