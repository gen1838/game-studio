# Second roofs by the wind, stones without moss, better places for the quilts. After lb2_make.py; may be run again.
import json,shutil,struct
B='/tmp/claude-0/s/599889995537/scratchpad/env-b/';K=B+'work/kitewake/';P='/home/user/game-studio/project/environment/kitewake/longbreath-house/new-look/'
f=K+'sky/pieces.json';L=[l for l in open(f).read().split('\n') if not any(l.startswith(f'  "longbreath_{k}_b"') for k in('low','tall','store'))];out=[]
for l in L:
    for k,side in(('low',[-1,0]),('tall',[-1,0]),('store',[0,-1])):
        if l.startswith(f'  "longbreath_{k}":'):
            g=P+f'longbreath_{k}_b.glb';shutil.copy(g,K+'sky/pieces/new/');b=open(g,'rb').read();n=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+n])
            t=max(sum(j['accessors'][p['indices']]['count']//3 for p in m['primitives']) for m in j['meshes'])
            e=json.loads('{'+l.strip().rstrip(',')+'}')[f'longbreath_{k}'];e.pop('snow_side',None);e.pop('other_side',None)
            out.append('  "longbreath_%s": %s,'%(k,json.dumps({**e,"snow_side":side,"other_side":f"longbreath_{k}_b"})))
            e['file']=f'res://sky/pieces/new/longbreath_{k}_b.glb';e['triangles']=t;l='  "longbreath_%s_b": %s,'%(k,json.dumps(e))
    out.append(l)
s='\n'.join(out);json.loads(s);open(f,'w').write(s)
f=K+'sky/place_things.gd';s=open(f).read()
if 'func _in_lee' not in s:
    a='''		var stands := _at_its_door(m, kind, kit.at(at, yaw + kit.r.randf_range(-0.08, 0.08), 1.05))
''';assert s.count(a)==1
    s=s.replace(a,a+'''		kind = _in_lee(kind, stands)
''')
    a='''## What feet leave before a door''';assert s.count(a)==1
    s=s.replace(a,'''## Snow stays on the side of a roof that the wind does not reach. "snow_side" in pieces.json says where a house has it,
## [x, z] in the house's own metres, and "other_side" names the same house with the snow on the other side.
static func _in_lee(kind: String, x: Transform3D) -> String:
	var about := SkyPieces.about(kind)
	if not about.has("snow_side"):
		return kind
	var side := x.basis * Vector3(about["snow_side"][0], 0.0, about["snow_side"][1])
	return about["other_side"] if side.dot(SkyKit.WIND) < 0.0 else kind


'''+a)
    a='''	for i in CORNERS:
		var a := ring[i]
''';assert s.count(a)==1
    s=s.replace(a,'''	var first := bag.v.size()
'''+a)
    a='''		bag.quad(a, a + Vector3(0.0, -0.2, 0.0), b + Vector3(0.0, -0.2, 0.0), b, colour.darkened(0.2))
''';assert s.count(a)==1
    s=s.replace(a,a+'''	_no_moss(m, first)
''')
    a='''		kit.box(Transform3D(turn, on), Vector3(half * 2.0 + 0.5, sill - on.y, TREAD + 0.04)''';assert s.count(a)==1
    i=s.index(a);j=s.index('\n',i)+1
    s=s[:i]+'		var first := kit.s.v.size()\n'+s[i:j]+'		_no_moss(m, first)\n'+s[j:]
    open(f,'w').write(s)
f=K+'sky/island_maker.gd';s=open(f).read();a='''		_kit.box(_kit.at(on, _kit.r.randf() * TAU), Vector3(_kit.r.randf_range(0.75, 1.15), 0.18, _kit.r.randf_range(0.6, 0.85)), SkyKit.STONE.lightened(0.25), 0.88, 0.09)
'''
if 'var first := _kit.s.v.size() # no moss' not in s:
    assert s.count(a)==1;s=s.replace(a,'		var first := _kit.s.v.size() # no moss in snow\n'+a+'		SkyPlaceThings._no_moss(self, first)\n');open(f,'w').write(s)
print('MADE 3')
