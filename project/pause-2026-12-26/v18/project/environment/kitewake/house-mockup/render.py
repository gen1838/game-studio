# usage: python render.py A full|close|x,y,z,tx,ty,tz,lens pct samples out.png [minx,miny,maxx,maxy]
import sys,os,time,math; import bpy; from mathutils import Vector
HERE=os.path.dirname(os.path.abspath(__file__)); LK,view,pct,smp,out=sys.argv[1:6]; bord=[float(t) for t in sys.argv[6].split(',')] if len(sys.argv)>6 else None
bpy.ops.wm.open_mainfile(filepath=os.path.join(HERE,'house-%s.blend'%LK)); s=bpy.context.scene
for o in [o for o in s.objects if o.type in('LIGHT','CAMERA')]: bpy.data.objects.remove(o)
CAMAZ=36
def cam(loc,t,lens):
    c=bpy.data.cameras.new('cam'); c.lens=lens; c.sensor_fit='HORIZONTAL'; c.sensor_width=36; o=bpy.data.objects.new('cam',c); s.collection.objects.link(o); o.location=loc; o.rotation_euler=(Vector(t)-o.location).to_track_quat('-Z','Y').to_euler(); s.camera=o
def sp(t,az,el,d): a=math.radians(az);e=math.radians(el); return (t[0]+d*math.sin(a)*math.cos(e),t[1]-d*math.cos(a)*math.cos(e),t[2]+d*math.sin(e))
if view=='full': T=(.0,-1.0,2.75); cam(sp(T,CAMAZ,17,30),T,48.5)
elif view=='close': T=(.62,-3.0,2.2); cam(sp(T,24,11,13.5),T,62)
else: v=[float(t) for t in view.split(',')]; cam(v[:3],v[3:6],v[6])
C=(0,-1,3.5); K=5.2; P=K*K
def area(az,el,d,size,p,col,sp_=None): # az measured from the camera towards camera-left, look.md convention
    l=bpy.data.lights.new('L','AREA'); l.shape='DISK'; l.size=size*K; l.energy=p*P; l.color=col; o=bpy.data.objects.new('L',l); s.collection.objects.link(o); o.location=sp(C,CAMAZ-az,el,d*K); o.rotation_euler=(Vector(C)-o.location).to_track_quat('-Z','Y').to_euler()
w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; bg=w.node_tree.nodes.get('Background') or w.node_tree.nodes.new('ShaderNodeBackground'); s.view_settings.view_transform='AgX'
LG=dict(A=(((.95,.90,.86),.35),[(45,40,3.2,1.5,150,(1,.86,.70)),(-55,15,3.4,2.4,34,(1,.85,.80)),(-145,40,3,1.2,110,(1,.93,.84))],'AgX - Medium High Contrast',.3),
 B=(((.45,.55,.65),.75),[(72,34,3.4,.6,330,(1,.82,.60)),(-50,10,3.4,2.2,60,(.45,.65,.80)),(-140,35,3,.6,90,(.55,.85,.95))],'AgX - High Contrast',.0),
 C=(((.90,.95,1),.42),[(50,44,3.4,.7,390,(1,.97,.91)),(-70,20,3.6,2.4,20,(.92,.96,1)),(-150,45,3.2,1.4,40,(1,1,1))],'None',0.))[LK]
bg.inputs[0].default_value=LG[0][0]+(1,); bg.inputs[1].default_value=LG[0][1]
for l in LG[1]: area(*l)
s.view_settings.look=LG[2]; s.view_settings.exposure=LG[3]+float(os.environ.get('EXPO','0'))
r=s.render; r.engine='CYCLES'; c=s.cycles; c.device='CPU'; c.samples=int(smp); c.use_adaptive_sampling=True; c.adaptive_threshold=.04; c.use_denoising=True; c.denoiser='OPENIMAGEDENOISE'; c.denoising_input_passes='RGB_ALBEDO_NORMAL'; c.denoising_prefilter='FAST'; c.max_bounces=3; c.diffuse_bounces=2; c.glossy_bounces=2; c.transparent_max_bounces=4; c.sample_clamp_indirect=3; c.time_limit=float(os.environ.get('TL','0')); c.seed=int(os.environ.get('SEED','0'))
r.threads_mode='FIXED'; r.threads=2; r.film_transparent=True; r.resolution_x=1440; r.resolution_y=1080; r.resolution_percentage=int(pct)
if bord: r.use_border=True; r.use_crop_to_border=False; r.border_min_x,r.border_min_y,r.border_max_x,r.border_max_y=bord
r.image_settings.file_format='PNG'; r.image_settings.color_mode='RGBA'; r.filepath=os.path.join(HERE,'tmp-'+os.path.basename(out)); t=time.time(); bpy.ops.render.render(write_still=True); print('render %.0fs'%(time.time()-t))
