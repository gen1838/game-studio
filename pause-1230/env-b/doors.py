# finds the doors of the house models: planks that stand on the floor side by side. python3 doors.py <pieces folder ...> -> json {name: [[x, z of the sill's front, half width, yaw]]}
import json,struct,sys,glob,os,math
out={}
def parts(p):
    d=open(p,'rb').read();N=struct.unpack('<I',d[12:16])[0];j=json.loads(d[20:20+N]);b=28+N
    for m in j['meshes']:
        if m.get('name','').startswith('far'):continue
        for q in m['primitives']:
            def rd(ai):
                a=j['accessors'][ai];v=j['bufferViews'][a['bufferView']];o=b+v.get('byteOffset',0)+a.get('byteOffset',0);c={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']];f={5126:'f',5123:'H',5121:'B',5125:'I'}[a['componentType']];s=v.get('byteStride') or struct.calcsize(f'<{c}{f}');return [struct.unpack_from(f'<{c}{f}',d,o+i*s) for i in range(a['count'])]
            key=[tuple(round(c,3) for c in p) for p in rd(q['attributes']['POSITION'])];idx=[i[0] for i in rd(q['indices'])] if 'indices' in q else range(len(key));par={}
            def find(a):
                while par.setdefault(a,a)!=a:par[a]=par[par[a]];a=par[a]
                return a
            for i in range(0,len(idx),3):
                a,c,e=(key[k] for k in idx[i:i+3]);par[find(a)]=find(c);par[find(c)]=find(e)
            g={}
            for k in set(key):g.setdefault(find(k),[]).append(k)
            for ps in g.values():yield [min(p[i] for p in ps) for i in range(3)],[max(p[i] for p in ps) for i in range(3)]
for folder in sys.argv[1:]:
    for p in sorted(glob.glob(folder+'/*.glb')):
        try:ps=list(parts(p))
        except Exception as e:continue
        doors=[]
        for ax,o in((0,2),(2,0)):
            pl=[(l,h) for l,h in ps if -.16<l[1]<.12 and 1.7<h[1]<2.8 and h[o]-l[o]<.16 and .12<h[ax]-l[ax]<.4]
            for s in(1,-1):
                side=sorted((l,h) for l,h in pl if (l[o]+h[o])*s>0);run=[]
                side.sort(key=lambda t:t[0][ax])
                for t in side+[None]:
                    if t and (not run or t[0][ax]-run[-1][1][ax]<.12 and abs(t[0][o]-run[-1][0][o])<.3):run.append(t);continue
                    if len(run)>=3:
                        a=run[0][0][ax];c=run[-1][1][ax]
                        if c-a>.7:
                            f=max(h[o] if s>0 else -l[o] for l,h in run);step=[(h[o] if s>0 else -l[o]) for l,h in ps if h[1]<.2 and h[1]>-.05 and l[ax]<(a+c)/2<h[ax] and (h[o] if s>0 else -l[o])>f and h[1]-l[1]<.8 and h[ax]-l[ax]>(c-a)*.45]
                            front=max(step+[f]);mid=(a+c)/2
                            doors.append([round(mid if ax==0 else front*s,2),round(front*s if ax==0 else mid,2),round((c-a)/2,2),round(math.atan2(s if ax==2 else 0,s if ax==0 else 0),3)])
                    run=[t] if t else []
        if doors:out[os.path.basename(p)[:-4]]=doors
print(json.dumps(out))
