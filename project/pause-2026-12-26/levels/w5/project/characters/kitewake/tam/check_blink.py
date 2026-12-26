"""A blink needs two things together: the picture tam_face_blink and the shape key `blink` at 1.
The key alone smears the painted lid over the eye, the picture alone lies on an open eye.
python3 check_blink.py file.glb script.gd ...   ends with 1 if a file uses only one of the two.
A script counts as using the key when it sets the blend shape "blink", and the picture when it names tam_face_blink."""
import json,re,struct,sys
def look(path):
    d=open(path,'rb').read();n=struct.unpack('<I',d[12:16])[0];g=json.loads(d[20:20+n]);key=0.;has=False
    for i,m in enumerate(g['meshes']):
        names=m.get('extras',{}).get('targetNames',[])
        if 'blink' in names:
            has=True;k=names.index('blink');w=[m.get('weights')]+[q.get('weights') for q in g['nodes'] if q.get('mesh')==i];key=max([key]+[x[k] for x in w if x])
    return any('blink' in (q.get('name','')+q.get('uri','')) for q in g.get('images',[])),key,has
def script(path):
    t='\n'.join(l.split('#')[0] for l in open(path,encoding='utf8'));return 'tam_face_blink' in t,1. if re.search(r'blend_shape',t) and re.search(r'["\'/]blink["\']',t) else 0.,True
def ok(picture,key): return picture==(key>.5)
if __name__=='__main__':
    bad=0
    for f in sys.argv[1:]:
        p,k,has=(script if f.endswith('.gd') else look)(f);r=ok(p,k);bad+=not r;print('ok  ' if r else 'BAD ',f,'| blink picture',p,'| key',round(k,2) if has else 'none in this file')
    sys.exit(bad>0)
