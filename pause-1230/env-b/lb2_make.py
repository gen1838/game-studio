# Long Breath's repairs (soft brown earth, no green) and the maker's quilts. May be run again.
import json,shutil,glob,os
B='/tmp/claude-0/s/599889995537/scratchpad/env-b/';K=B+'work/kitewake/';R='/home/user/game-studio/project/'
def edit(f,pairs,mark):
    s=open(K+f).read()
    if mark in s:return
    for a,b in pairs:
        assert s.count(a)==1,(f,s.count(a),a[:90]);s=s.replace(a,b)
    open(K+f,'w').write(s)
# corners that are earth or snow: clay keeps its colour, stone would grow green moss
edit('sky/soft_kit.gd',[('const LEAF_KIND := 6.0\n','const LEAF_KIND := 6.0\nconst CLAY_KIND := 12.0\n'),
('''up to which, and so on
''','''up to which, and so on
	var earth: PackedInt32Array = [] ## from which corner on, up to which: trodden earth on snow, which keeps its colour and grows no moss
'''),
('''kind_of(c[i]), 0.0))
''','''kind_of(c[i]), 0.0))
		for k in range(0, earth.size() - 1, 2):
			for i in range(earth[k], earth[k + 1]):
				uv[i].x = CLAY_KIND
''')],'CLAY_KIND')
edit('sky/kit.gd',[('''	func mesh() -> ArrayMesh:
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = n; arr[Mesh.ARRAY_COLOR] = c
''','''	## A model's surface, with the colours of its file as the screen shows them. Alpha and UV stay: cloth.gdshader reads them.
	func pour(arrays: Array, at: Transform3D) -> void:
		var from: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]; var ways: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var tones: PackedColorArray = arrays[Mesh.ARRAY_COLOR]; var says: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		uv.resize(v.size())
		for i: int in arrays[Mesh.ARRAY_INDEX]:
			var tone := tones[i].linear_to_srgb()
			tone.a = tones[i].a
			v.append(at * from[i]); n.append((at.basis * ways[i]).normalized()); c.append(tone); uv.append(says[i])
	func mesh() -> ArrayMesh:
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = n; arr[Mesh.ARRAY_COLOR] = c
		if not uv.is_empty(): uv.resize(v.size()); arr[Mesh.ARRAY_TEX_UV] = uv
'''),('var c := PackedColorArray()\n','var c := PackedColorArray(); var uv := PackedVector2Array() # only what pour() brought has one\n')],'func pour')
edit('sky/island_maker.gd',[('''		for i in rays:
			var k := (i + 1) % rays
			var tone := colour if j < count else colour.darkened(0.42)
''','''		for i in rays:
			var k := (i + 1) % rays
			if in_snow:
				var outer := colour.lerp(snow, 0.25) if j == count - 1 else snow if j == count else colour
				var inner := colour.lerp(snow, 0.25) if j == count else colour
				SkyPlaceThings._blend(self, [rings[j][i], rings[j + 1][i], rings[j + 1][k]] as Array[Vector3], [inner, outer, outer] as Array[Color])
				if j > 0:
					SkyPlaceThings._blend(self, [rings[j][i], rings[j + 1][k], rings[j][k]] as Array[Vector3], [inner, outer, inner] as Array[Color])
				continue
			var tone := colour if j < count else colour.darkened(0.42)
'''),
('''	var count := maxi(ceili(maxf(wide, long) / 3.6), 2)
	for j in count + 2: #''','''	var count := maxi(ceili(maxf(wide, long) / 3.6), 2)
	var in_snow := _style.has("snow") # there it has no line: it runs out into the snow
	var snow := Color.html(_style["colours"]["grass_a"])
	var line := 2.2 if in_snow else 0.28
	for j in count + 2: #'''),
('(wide * share + (0.28 if j > count else 0.0)), 0.0, way.y * (long * share + (0.28 if j > count else 0.0)))','(wide * share + (line if j > count else 0.0)), 0.0, way.y * (long * share + (line if j > count else 0.0)))')],'in_snow')
SKY='''

## Corners of earth, snow and the stones in them, from `from` on: on an island in snow no moss grows there.
static func _no_moss(m: IslandMaker, from: int) -> void:
	var bag := m._kit.s as SkySoftKit.SoftBag
	if bag != null and m._style.has("snow"):
		bag.earth.append_array([from, bag.v.size()])


## Quilts airing, models of sky/pieces/quilts/ poured into the island's one cloth: {"hang": [[model, x, y, z of the middle of its
## upper edge, yaw, size], ...], "rails": [[[x, y, z], [x, y, z], m its posts go down], ...]}
static func _quilts(m: IslandMaker, p: Dictionary) -> void:
	for rail: Array in p["rails"]:
		var a := RockShape.v3(rail[0])
		var b := RockShape.v3(rail[1])
		m._kit.beam(a, b, 0.08, SkyKit.WOODL)
		var posts := maxi(ceili(a.distance_to(b) / 4.2), 1)
		for i in posts + 1:
			var top := a.lerp(b, float(i) / posts)
			m._kit.beam(top + Vector3.DOWN * float(rail[2]), top + Vector3.UP * 0.08, 0.14, SkyKit.WOOD)
	for one: Array in p["hang"]:
		var scene := (load("res://sky/pieces/quilts/%s.glb" % one[0]) as PackedScene).instantiate()
		var part := scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		m._kit.c.pour(part.mesh.surface_get_arrays(0), m._kit.at(Vector3(one[1], one[2], one[3]), one[4], one[5]))
		scene.free()
'''
edit('sky/place_things.gd',[('''	bag.c.append_array(colours)
''','''	bag.c.append_array(colours)
	_no_moss(m, bag.v.size() - 3)
'''+SKY),
('''	var top := at + Vector3.UP * size.y * 1.04
''','''	var top := at + Vector3.UP * size.y * 1.04
	var first := m._kit.s.v.size()
'''),
('''		m._kit.s.tri(top, rings[3][i], rings[3][j], SNOW)
''','''		m._kit.s.tri(top, rings[3][i], rings[3][j], SNOW)
	_no_moss(m, first)
'''),
('''		var fade := 0.7 + 0.5 *''','''		var fade := (1.6 if m._style.has("snow") else 1.0) * (0.7 + 0.5 *'''),
('on.y * 23.0 + 40.0))\n','on.y * 23.0 + 40.0)))\n'),
('''		"lane": _lane(m, p)
''','''		"lane": _lane(m, p)
		"quilts": _quilts(m, p)
''')],'func _quilts')
f=K+'sky/islands/long_breath.json';s=open(f).read().replace('#a08c7a','#8c7159');d=json.loads(s);d['grass']=0
json.dump(d,open(f,'w'),indent=1,ensure_ascii=False)
os.makedirs(K+'sky/pieces/quilts',exist_ok=True)
for g in glob.glob(R+'props/kitewake/new-look/islands/quilt_rail_*.glb')+glob.glob(R+'props/kitewake/new-look/islands/quilt_gable_*.glb'):shutil.copy(g,K+'sky/pieces/quilts/')
f=K+'flights/map.json';t=open(f).read()
if '"long_breath_quilts"' not in t:
    e={"centre":[20,210,4000],"rocks":[{"at":[-6,224,4006],"size":[16,14,16]}],"note":"Quilts airing on rails and at the gables: only in flight 25, together with long_breath. Its one stone is hidden inside the needle's foot."}
    i=t.index('    "sun_rock_long_breath"');t=t[:i]+'    "long_breath_quilts": '+json.dumps(e)+',\n'+t[i:];json.loads(t);open(f,'w').write(t)
Z={"order":96,"title":"B","about":"b","story":"a1_f1","sea_level":120,"time_of_day":10,"islands":["long_breath","sun_rock_long_breath"],"start":{"position":[118,300,3500],"yaw":180,"pitch":0,"speed":32},"air":[],"steps":[],"linger":2,"lines":[]}
json.dump(Z,open(K+'flights/zz_q0.json','w'));Z["islands"].append("long_breath_quilts");json.dump(Z,open(K+'flights/zz_q.json','w'))
c=lambda n,f,t,**k:dict(name=n,island='long_breath',**{'from':f,'to':t},**k)
V=[c('qa_way',[112,48,-210],[72,4,0]),c('qa_near',[112,20,-62],[58,3,4]),c('qa_street',[66,0,-3],[44,2.5,-24],eye=1.7),c('qa_door',[74,0,26],[58,3,18],eye=1.7),c('qa_deck',[106,13,34],[62,3,8]),c('qa_300',[300,60,60],[0,50,0])]
json.dump({"flight":"zz_q","cams":V},open(B+'cams_q.json','w'))
json.dump({"flight":"zz_q0","cams":[dict(v,name=v['name'].replace('qa','q0')) for v in V]},open(B+'cams_q0.json','w'))
print('MADE')
# the reef's low rocks: a level cap for the gallows, inside the 24 x 24 m agreed with the flights
f=K+'sky/islands/reef.json';d=json.load(open(f))
if not any(x['kind']=='slab' for x in d['extra']):
    for x in d['props']:
        x['size']=16;x['yaw']=0.698;d['extra'].append({"kind":"slab","at":[x['at'][0],30.1,x['at'][1]],"size":[11.4,9.0,11.4],"rough":0.4,"bed":9.0,"wobble":0.6,"soft":2.0})
    json.dump(d,open(f,'w'),indent=1)
