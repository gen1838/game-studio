# Look D, anime film background / anime 3D game: the geometry of house-A.blend with flat colour, stepped light and thin lines.
# Three cheap passes (flat colour; sun in red + open sky in blue; group id + depth), put together below. usage: python lookD.py full|close out.npy [pct]
import sys,os,math,time; import bpy, numpy as np; from mathutils import Vector
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE); from mats import G,sr
view,out=sys.argv[1:3]; pct=int(sys.argv[3]) if len(sys.argv)>3 else 100; TL=float(os.environ.get('TL','35'))
bpy.ops.wm.open_mainfile(filepath=os.path.join(HERE,'house-A.blend')); s=bpy.context.scene
for o in [o for o in s.objects if o.type in('LIGHT','CAMERA')]: bpy.data.objects.remove(o)
def sp(t,az,el,d): a=math.radians(az);e=math.radians(el); return (t[0]+d*math.sin(a)*math.cos(e),t[1]-d*math.cos(a)*math.cos(e),t[2]+d*math.sin(e))
def cam(loc,t,lens):
    c=bpy.data.cameras.new('cam'); c.lens=lens; c.sensor_fit='HORIZONTAL'; c.sensor_width=36; o=bpy.data.objects.new('cam',c); s.collection.objects.link(o); o.location=loc; o.rotation_euler=(Vector(t)-o.location).to_track_quat('-Z','Y').to_euler(); s.camera=o
if view=='full': T=(.0,-1.0,2.75); D=30; cam(sp(T,36,17,D),T,48.5)
else: T=(.62,-3.0,2.2); D=13.5; cam(sp(T,24,11,D),T,62)
obs=[o for o in s.objects if o.type=='MESH']; key=lambda o:o.name.split('.')[0]
# flat colours: (low tone, main tone, light accent)
COL=dict(wall=('#E9DFD2','#FBF4E6','#FFFDF6'),stone=('#A9A6A8','#C6C0B8','#DDD6CA'),paving=('#B9B3AC','#D2CABD','#E4DDD0'),rock=('#9E968F','#C4B8A8','#E2D6C0'),wood=('#93583A','#B5714A','#D0905F'),plank=('#B07A4E','#CB9560','#E2B27C'),
 log=('#A87850','#C89A6C','#E2BE90'),shingle=('#8A7480','#A68C90','#C0A8A4'),blue=('#2A6FB8','#3C8AD2','#62A9E6'),hive=('#3F8FD0','#5AAAE4','#86C6F2'),hiveroof=('#E8E0D0','#FAF4E8','#FFFFFF'),white=('#E8E4DC','#FCF8F0','#FFFFFF'),thatch=('#D99A3E','#F0BC55','#FBD87E'),thatchbase=('#C88A38','#D99E44','#E8B45A'),
 rope=('#A87446','#C08C56','#D6A872'),iron=('#3E4258','#50546A','#6A6E84'),brass=('#D08A24','#F2B838','#FFE07A'),glass=('#3E6E96','#5E94BC','#A8D4EC'),dark=('#2C2A44','#322F4A','#383552'),clay=('#C0603E','#D87850','#EC9870'),ground=('#5FA244','#7DBE4E','#C9A876'),grass=('#5AA544','#86C850','#B8E068'),ivy=('#3F8F4A','#66B450','#9AD468'),
 leaf=('#5A9A58','#7CB868','#A0D080'),flower=('#7C62D0','#9C82E8','#C0AAF8'),petal=('#FFFFFF','#FFFFFF','#FFFFFF'),yolk=('#FFC23A','#FFC23A','#FFC23A'),rose=('#F07C98','#F79CB0','#FFC4CC'))
GRP=dict(wall=1,stone=1,paving=2,rock=3,wood=4,plank=5,log=6,shingle=7,blue=8,hive=9,hiveroof=10,white=11,thatch=12,thatchbase=12,rope=13,iron=14,brass=15,glass=16,dark=17,clay=18,ground=19,grass=19,ivy=20,leaf=19,flower=19,petal=19,yolk=19,rose=20)
def emit(g,c): e=g.n('Emission'); g.put(e.inputs[0],c); g.l(e.outputs[0],g.out.inputs[0]); return g.mat
def flat(k):
    g=G('flat_'+k); lo,mi,hi=COL[k]; big=g.noise(g.pos,.55,2,.4); r=g.rnd
    if k in('thatch','thatchbase'): t=g.add(g.mul(g.z,.5),g.mul(g.m('SUBTRACT',r,.5),.30)); c=g.mix(g.ss(t,-.55,.05),lo,mi); c=g.mix(g.ss(t,.12,.55,0,.8),c,hi); c=g.mix(g.ss(g.y,.75,1.,0,.25),c,hi)
    elif k in('grass','leaf','ivy'): t=g.add(g.mul(g.z,.6),g.mul(g.m('SUBTRACT',r,.5),.5)); c=g.mix(g.ss(g.y,.05,.8),lo,mi); c=g.mix(g.mul(g.ss(g.y,.45,1.),g.ss(t,-.2,.5)),c,hi)
    elif k=='ground': c=g.mix(g.ss(big,.4,.6),lo,mi); c=g.mix(g.ss(g.z,.3,.6),c,hi)
    elif k=='wall': # wash over stone, a clean painted patch edge
        st=g.mix(g.ss(r,.2,.8),COL['stone'][0],COL['stone'][1]); st=g.mix(g.ss(g.y,.45,.8,0,.55),st,'#8F8C98'); w=g.mix(g.ss(big,.42,.58),lo,mi); w=g.mix(g.ss(g.sep(g.pos)[2],1.2,-.1,0,.6),w,'#D8C9BC'); c=g.mix(g.ss(g.z,.42,.52),st,w)
    elif k=='stone': c=g.mix(g.ss(r,.15,.85),lo,mi); c=g.mix(g.ss(g.y,.55,.95,0,.7),c,hi); c=g.mix(g.ss(g.add(g.mul(g.z,.9),g.mul(big,.4)),.56,.62,0,.85),c,COL['wall'][1])
    elif k in('rock','paving'): mp=g.n('Mapping'); g.l(g.pos,mp.inputs[0]); mp.inputs['Scale'].default_value=(.2,.2,1.5); b=g.noise(mp.outputs[0],1.3,1,.3,.3); c=g.mix(g.ss(b,.44,.54),lo,mi) if k=='rock' else g.mix(r,lo,mi); c=g.mix(g.ss(g.y,.5,.9,0,.7),c,hi); c=g.mix(g.ss(g.sep(g.nor)[2],.55,.75,0,.55),c,hi)
    elif k=='glass': c=g.mix(g.ss(g.m('FRACT',g.mul(g.add(g.sep(g.pos)[0],g.sep(g.pos)[2]),1.15)),.55,.60),lo,mi); c=g.mix(g.ss(g.m('FRACT',g.mul(g.add(g.sep(g.pos)[0],g.sep(g.pos)[2]),1.15)),.80,.84),c,hi)
    elif k=='brass': c=g.mix(g.ss(g.m('ABSOLUTE',g.add(g.sep(g.nor)[0],.15)),.22,.10),mi,hi); c=g.mix(g.ss(g.sep(g.nor)[0],.35,.6),c,lo)
    else: c=g.mix(g.ss(r,.1,.7),lo,mi); c=g.mix(g.ss(g.y,.55,.95,0,.65),c,hi)
    return emit(g,c)
def idm(k):
    g=G('id_'+k); n=g.n('CombineXYZ'); n.inputs[0].default_value=GRP[k]; cd=g.n('CameraData'); g.l(cd.outputs['View Distance'],n.inputs[1])
    cr=g.mul(g.sep(g.nor)[0],1.) ; g.l(g.add(g.mul(g.sep(g.nor)[2],2.),cr),n.inputs[2]); return emit(g,n.outputs[0])
def setm(f):
    for o in obs: o.data.materials[0]=f(o.data['k'])
for o in obs: o.data['k']=o.data.materials[0].name.split('.')[0]
r=s.render; r.engine='CYCLES'; c=s.cycles; c.device='CPU'; c.max_bounces=0; c.diffuse_bounces=0; r.threads_mode='FIXED'; r.threads=2; r.film_transparent=True; r.resolution_x=1440; r.resolution_y=1080; r.use_persistent_data=False
r.image_settings.file_format='OPEN_EXR'; r.image_settings.color_mode='RGBA'; r.image_settings.color_depth='32'; w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; bg=w.node_tree.nodes.get('Background') or w.node_tree.nodes.new('ShaderNodeBackground'); bg.inputs[1].default_value=0
def go(name,smp,p,tl=0,dn=False,box=False):
    c.samples=smp; c.use_adaptive_sampling=False; c.use_denoising=dn; c.time_limit=tl; r.resolution_percentage=p; c.pixel_filter_type='BOX' if box else 'BLACKMAN_HARRIS'; c.filter_width=.01 if box else 1.5
    f=os.path.join(HERE,'tmpD-%s-%s.exr'%(view,name)); r.filepath=f; t=time.time(); bpy.ops.render.render(write_still=True); im=bpy.data.images.load(f); im.colorspace_settings.name='Non-Color'; a=np.empty(im.size[0]*im.size[1]*4,np.float32); im.pixels.foreach_get(a); print(name,'%.0fs'%(time.time()-t),flush=True); os.remove(f); return a.reshape(im.size[1],im.size[0],4)[::-1]
cache={}
PART=os.environ.get('PART','12') # 1 = colour and id, 2 = light; both parts keep each command short
if '1' in PART:
    F={k:flat(k) for k in COL}; setm(lambda k:F[k]); A=go('flat',7,pct,18)
    I={k:idm(k) for k in COL}; setm(lambda k:I[k]); L=go('id',1,pct*2,0,False,True)
    np.savez(out+'.part1.npz',A=A.astype(np.float32),L=L[...,:3].astype(np.float32),La=L[...,3].astype(np.float32))
    if '2' not in PART: sys.exit()
else: q=np.load(out+'.part1.npz'); A,L=q['A'],np.concatenate([q['L'],q['La'][...,None]],-1)
# light pass: sun red, sky blue
def lit(k):
    g=G('lit_'+k); b=g.n('BsdfDiffuse'); b.inputs[0].default_value=(1,1,1,1); g.l(b.outputs[0],g.out.inputs[0]); 
    if k in('grass','leaf','flower','petal','ivy','thatch'): # soft leafy and straw masses: light them as one body
        up=g.n('CombineXYZ'); up.inputs[2].default_value=1.; v=(0,-.35,.9) if k!='ivy' else (-.2,-1,.35); g.l(g.vm('NORMALIZE',g.vm('ADD',g.vm('SCALE',g.nor,None,.75 if k=='thatch' else .5),v)),b.inputs['Normal'])
    return g.mat
Q={k:lit(k) for k in COL}; setm(lambda k:Q[k]); l=bpy.data.lights.new('sun','SUN'); l.energy=math.pi; l.color=(1,0,0); l.angle=math.radians(1.2); o=bpy.data.objects.new('sun',l); s.collection.objects.link(o); C=(0,0,0); o.location=sp(C,36-58,44,40); o.rotation_euler=(Vector(C)-o.location).to_track_quat('-Z','Y').to_euler()
bg.inputs[0].default_value=(0,0,1,1); bg.inputs[1].default_value=1.; c.max_bounces=1; c.denoiser='OPENIMAGEDENOISE'; c.denoising_input_passes='RGB_ALBEDO_NORMAL'; S=go('light',14,pct,TL,True)
np.savez(out,A=A.astype(np.float32),L=L[...,:3].astype(np.float32),La=L[...,3].astype(np.float32),S=S.astype(np.float32),D=D)
