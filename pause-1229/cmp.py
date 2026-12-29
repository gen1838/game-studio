import json,struct,sys,os,glob,numpy as np
D='/home/user/game-studio/project/environment/kitewake/'
def load(p):
    b=open(p,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); B=b[28+n:]
    out=dict(mats=[m['name'] for m in j.get('materials',[])],img=len(j.get('images',[])),marks={},mesh={},kinds=set())
    for n in j['nodes']:
        if 'mesh' not in n: out['marks'][n['name']]=np.r_[n.get('translation',[0,0,0]),n.get('rotation',[0,0,0,1])]; continue
        lo=np.full(3,1e9); hi=-lo; tri=0
        for p in j['meshes'][n['mesh']]['primitives']:
            a=j['accessors'][p['attributes']['POSITION']]; lo=np.minimum(lo,a['min']); hi=np.maximum(hi,a['max']); tri+=j['accessors'][p['indices']]['count']//3
            if len(out['mats'])==1 and 'TEXCOORD_0' in p['attributes']:
                a=j['accessors'][p['attributes']['TEXCOORD_0']]; v=j['bufferViews'][a['bufferView']]; u=np.frombuffer(B,np.float32,a['count']*2,v.get('byteOffset',0)+a.get('byteOffset',0))[::2]; out['kinds']|=set(np.unique(u).round(2).tolist())
        out['mesh'][n['name']]=(tri,lo,hi)
    return out
for isl in sys.argv[1:]:
    for p in sorted(glob.glob(D+isl+'-house/new-look/*.glb')):
        n=os.path.basename(p); a,b=load(D+isl+'-house/'+n),load(p); d=max([np.abs(a['marks'][k][:3]-b['marks'][k][:3]).max() for k in a['marks'] if k in b['marks']]+[0])
        print(n[:-4],'marks',len(b['marks']),'same names' if set(a['marks'])==set(b['marks']) else 'NAMES DIFFER '+str(set(a['marks'])^set(b['marks'])),'moved %.4f'%d,'| meshes','same' if set(a['mesh'])==set(b['mesh']) else 'DIFFER %s %s'%(list(a['mesh']),list(b['mesh'])),b['mats'],b['img'],'kinds',sorted(b['kinds']))
        for k in b['mesh']:
            if k in a['mesh']: x,y=a['mesh'][k],b['mesh'][k]; print('   %-24s %5d -> %5d  grew low %s high %s'%(k,x[0],y[0],(x[1]-y[1]).round(2),(y[2]-x[2]).round(2)))
