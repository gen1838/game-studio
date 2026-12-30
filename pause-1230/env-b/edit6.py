import json,os,math
def sub(p,rs):
    s=open(p).read()
    for a,b in rs:
        assert s.count(a)==1,(p,a,s.count(a)); s=s.replace(a,b)
    open(p+'.n','w').write(s); os.replace(p+'.n',p)
sub('sky/rock_shape.gd',[
('var ledges: Array; var off3: Vector3\n','var ledges: Array; var off3: Vector3; var runs: Dictionary\n'),
('		ledges = d.get("ledges", [])','		runs = d.get("runs_out", {}) # of a hill: {"angle", "half": [per terrace], "soft"}: there each terrace fades into a slope at its own angle\n		ledges = d.get("ledges", [])'),
('					R = lerpf(step_r(p.y)','''					if not runs.is_empty():
						var aside := absf(angle_difference(u.angle(), runs["angle"]))
						var i := lv.size() - 1
						while i > 0 and p.y < lv[i]: i -= 1
						var ends: float = runs["half"][i % (runs["half"] as Array).size()] + 0.5 * RockShape.n1.get_noise_2d(u.x * 80.0, u.y * 80.0 + i * 50.0)
						m = lerpf(m, smoothstep(runs["soft"] * 0.5, runs["soft"] * -0.5, aside - ends), smoothstep(1.9, 1.5, aside))
					R = lerpf(step_r(p.y)''')])
sub('sky/place_things.gd',[
('		"fields": _fields(m, p)\n','		"fields": _fields(m, p)\n		"rubble": _rubble(m, p)\n'),
('		if float(one[3]) > 6.0: # a cloth over one end\n','		if p.has("trodden"):\n			m._patch(x, float(one[3]) * 0.5 + 1.6, 3.6, Color.html(p["trodden"]), 0.12, 18)\n		if float(one[3]) > 6.0: # a cloth over one end\n')])
s=open('sky/place_things.gd').read()+'''

## Fallen blocks where the terraces of a hill run out into its slope.
## {"axis": [x, z], "far": m from there, "heaps": [[angle, floor's height, blocks], ...]}
static func _rubble(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var axis := RockShape.v2(p["axis"])
	var stone := Color.html(p["colour"])
	for heap: Array in p["heaps"]:
		for i in int(heap[2]):
			var angle: float = heap[0] + kit.r.randfn(0.0, 0.07)
			var foot := m.rock.edge(angle, float(heap[1]) + 1.2, p["far"], Vector3(axis.x, 0.0, axis.y) if false else axis)
			var away := Vector3(cos(angle), 0.0, sin(angle))
			var size := kit.r.randf_range(0.9, 1.7) * (1.7 if i % 5 == 0 else 1.0)
			var at := foot + away * (0.4 + absf(kit.r.randfn(0.0, 2.6)))
			at.y = m._drawn_ground(Vector3(at.x, m.rock.ground(at.x, at.z, foot.y + 3.0), at.z)) - size * 0.3
			if kit.near_house(at, 5.0) or kit.near_step(at, 0.4) or absf(at.y - foot.y) > 7.0:
				continue
			var lies := Transform3D(Basis.from_euler(Vector3(kit.r.randf_range(-0.35, 0.35), kit.r.randf() * TAU, kit.r.randf_range(-0.35, 0.35))), at)
			kit.box(lies, Vector3(size * kit.r.randf_range(1.0, 1.6), size, size * kit.r.randf_range(0.8, 1.2)), kit.vary(stone, 0.12), 0.8, size * 0.1)
'''
s=s.replace('Vector3(axis.x, 0.0, axis.y) if false else axis)','axis)')
open('sky/place_things.gd.n','w').write(s); os.replace('sky/place_things.gd.n','sky/place_things.gd')
def arc(R,a,b,n): return [[round(232+R*math.cos(a+(b-a)*i/n),1),round(R*math.sin(a+(b-a)*i/n),1)] for i in range(n+1)]
p='sky/islands/halfloaf.json';d=json.load(open(p)); E="#cba36c"
half=[0.8,0.5,0.68,0.36]; A=3.55; lv=d['hill']['levels']
d['hill']['runs_out']={"angle":A,"half":half,"soft":0.75}
M=d['machines']
i=[k for k,m in enumerate(M) if m['type']=='town'][0]
track=[[97,66]]+arc(148,2.62,2.36,4)+[[133,112],[126,124],[114,129],[104.6,121.5]]
M.insert(i,{"type":"street","colour":E,"wide":3.2,"steam":0,"through":track,"houses":[]})
heaps=[]
for k,l in enumerate(lv): heaps+=[[round(A-half[k],2),l,14],[round(A+half[k],2),l,14]]
M.append({"type":"rubble","axis":[-50,50],"far":130,"colour":"#a8694a","heaps":heaps})
[m for m in M if m['type']=='cargo_stacks'][0]['trodden']=E
print(track,heaps)
json.dump(d,open(p+'.n','w'),indent=1,ensure_ascii=False); os.replace(p+'.n',p)
