import json,math
def sub(p,rs):
    s=open(p).read()
    for a,b in rs:
        assert s.count(a)==1,(p,a,s.count(a)); s=s.replace(a,b)
    open(p,'w').write(s)
sub('sky/rock_shape.gd',[('			l = maxf(l, one["much"])\n','			l = maxf(l, one["much"]) if one["much"] > PLAIN else DAMP # 0: moss, where the lee keeps it damp\n')])
sub('sky/island_maker.gd',[
('var soft := false\n','var soft := false\n## Tilled earth, where no grass grows: [from the island to its own space, half its size, middle]; none longer than 24 m.\nvar tilled: Array[Array] = []\n'),
('	var fields: Dictionary[Vector2i, Array] = {}\n','	floors.append_array(tilled)\n	var fields: Dictionary[Vector2i, Array] = {}\n')])
sub('sky/island.gd',[('	if style.has("snow_wind"):','	if style.has("moss"): # [colour, how much of it on damp rock]\n		paint.set_shader_parameter("moss", Color(Color.html(style["moss"][0]), style["moss"][1]))\n	if style.has("snow_wind"):')])
sub('look/soft/soft_land.gdshader',[
('uniform float snow = 0.0;','uniform vec4 moss : source_color = vec4(0.45, 0.50, 0.42, 0.0); // alpha: how much of it grows on damp rock\nuniform float snow = 0.0;'),
('step(COLOR.b, 0.11 - own.y * 0.08));\n','step(COLOR.b, 0.11 - own.y * 0.08));\n		col = mix(col, moss.rgb * (0.84 + 0.32 * own.z), moss.a * step(COLOR.b, 0.11 - own.y * 0.08));\n')])
sub('look/soft/soft_piece.gdshader',[('	int what = kind == -2','''	if (COLOR.a < 0.97 && own.r > 0.3 && own.r > own.g * 1.9) // tiles of an older roof: SkyPieces gives a house its age in COLOR.a
		own *= COLOR.a > 0.85 ? vec3(0.70, 0.82, 0.95) : vec3(0.47, 0.70, 0.95);
	int what = kind == -2''')])
sub('sky/pieces.gd',[
('		tones.append(_tone(i))\n	var shown','		tones.append(_tone(i, called))\n	var shown'),
('_tone(k) if not _few','_tone(k, called) if not _few'),
('static func _tone(i: int) -> Color:\n','static func _tone(i: int, called := "") -> Color:\n'),
('	return Color(tone, tone, tone * (0.97 + 0.06 * fposmod(i * 0.382, 1.0)))','	# Alpha: the age of its tiles, for look/anime.gdshader. 1 new, 0.9 weathered, 0.8 old and dark.\n	var age: float = [1.0, 0.9, 1.0, 0.8, 0.9][(i * 7 + i / 5) % 5] if about(called).get("roofs", false) else 1.0\n	return Color(tone, tone, tone * (0.97 + 0.06 * fposmod(i * 0.382, 1.0)), age)')])
s=open('sky/pieces.json').read()
for n in('low','tall','store'):
    a='"halfloaf_%s": {'%n; assert s.count(a)==1; s=s.replace(a,a+'"roofs": true, ')
json.loads(s);open('sky/pieces.json','w').write(s)
sub('sky/place_things.gd',[
('		"stalls": _stalls(m, p)\n','		"stalls": _stalls(m, p)\n		"fields": _fields(m, p)\n		"rim_wall": _rim_wall(m, p)\n		"farmsteads": _farmsteads(m, p)\n'),
('''			var kind: String = kinds[turn % kinds.size()]
			turn += 1''','''			if p.has("thin") and (angle < p["thin"][0] or angle > p["thin"][1]) and kit.r.randf() < 0.3: # the town ends in gardens
				angle += 7.0 / float(row["r"])
				continue
			var kind: String = kinds[turn % kinds.size()]
			turn += 1'''),
('''				angle += 1.5 / float(row["r"])
''','''				angle += float(p.get("alley", 1.5)) / float(row["r"])
''')])
s=open('sky/place_things.gd').read()
s+='''

## Long flat stones laid end to end, half sunk. `from` and `to` are on the ground.
static func _low_wall(m: IslandMaker, from: Vector2, to: Vector2, gaps := 0.15) -> void:
	const LONG := 4.4
	var kit := m._kit
	var count := maxi(1, roundi(from.distance_to(to) / LONG))
	var way := (to - from) / count
	for i in count:
		if kit.r.randf() < gaps:
			continue
		var on := from + way * (i + 0.5)
		var y := m._drawn_ground(Vector3(on.x, m.rock.ground(on.x, on.y, 12.0), on.y))
		var at := Vector3(on.x, y - 0.45, on.y)
		if y < -3.0 or m._near_deck(at, 3.0) or kit.near_step(at, 1.8) or kit.near_house(at, 4.2):
			continue
		kit.box(kit.at(at, -way.angle() + kit.r.randf_range(-0.04, 0.04)), Vector3(way.length() * 1.03, kit.r.randf_range(0.95, 1.3), 0.75), kit.vary(Color(0.70, 0.61, 0.50), 0.08), 0.94)


## Strips of corn, stubble and dug earth side by side, with low walls round and between them.
## {"plots": [{"at": [x, z], "yaw", "size": [m across all strips, m along them], "strips": ["ripe", "stubble", "dug"]}, ...]}
static func _fields(m: IslandMaker, p: Dictionary) -> void:
	const CELL := 3.0
	const GAP := {"ripe": 1.6, "stubble": 2.2, "dug": 2.0}
	const TONE := {"ripe": Color(0.86, 0.66, 0.27), "stubble": Color(0.82, 0.70, 0.45), "dug": Color(0.56, 0.40, 0.28)}
	const HIGH := {"ripe": 1.1, "stubble": 0.26, "dug": 0.3}
	var kit := m._kit
	for plot: Dictionary in p["plots"]:
		var middle := RockShape.v2(plot["at"])
		var side := Vector2.from_angle(plot.get("yaw", 0.0))
		var along := Vector2(-side.y, side.x)
		var wide: float = plot["size"][0]
		var long: float = plot["size"][1]
		var strips: Array = plot["strips"]
		var share := wide / strips.size()
		var free := func(on: Vector2) -> bool:
			var y := m.rock.ground(on.x, on.y, 12.0)
			var at := Vector3(on.x, y, on.y)
			return y > -2.6 and y < 1.5 and not kit.near_house(at, 5.0) and not kit.near_step(at, 1.2) and not m._near_deck(at, 3.0)
		var ground := func(across: float, down: float, up: float) -> Vector3:
			var on := middle + side * across + along * down
			return Vector3(on.x, m._drawn_ground(Vector3(on.x, m.rock.ground(on.x, on.y, 12.0), on.y)) + up, on.y)
		for i in strips.size():
			var what: String = strips[i]
			var start := -wide * 0.5 + share * i + 0.9
			var end := start + share - 1.8
			var rows := maxi(1, int((end - start) / float(GAP[what])))
			var gap := (end - start) / rows
			var cuts := ceili(long / CELL)
			for k in cuts:
				var a := -long * 0.5 + long * k / cuts
				var b := -long * 0.5 + long * (k + 1) / cuts
				if not free.call(middle + side * (start + end) * 0.5 + along * (a + b) * 0.5):
					continue
				var tone: Color = kit.vary(TONE[what], 0.05)
				for j in rows:
					var x := start + gap * j
					var high: float = HIGH[what] * kit.r.randf_range(0.88, 1.12)
					var own := tone.darkened(0.07 * (j % 2))
					var deep := own.darkened(0.24 if what == "ripe" else 0.08)
					var foot := 0.05
					var p0: Vector3 = ground.call(x, a, foot)
					var p1: Vector3 = ground.call(x, b, foot)
					var t0: Vector3 = ground.call(x + gap * (0.14 if what == "ripe" else 0.4), a, high)
					var t1: Vector3 = ground.call(x + gap * (0.14 if what == "ripe" else 0.4), b, high)
					var u0: Vector3 = ground.call(x + gap * (0.86 if what == "ripe" else 0.6), a, high)
					var u1: Vector3 = ground.call(x + gap * (0.86 if what == "ripe" else 0.6), b, high)
					var q0: Vector3 = ground.call(x + gap, a, foot)
					var q1: Vector3 = ground.call(x + gap, b, foot)
					kit.s.quad(p0, p1, t1, t0, deep)
					kit.s.quad(t0, t1, u1, u0, own)
					kit.s.quad(u0, u1, q1, q0, deep)
					if k == 0 and what == "ripe":
						kit.s.quad(p0, t0, u0, q0, deep)
					if k == cuts - 1 and what == "ripe":
						kit.s.quad(q1, u1, t1, p1, deep)
		for i in strips.size() + 1:
			var across := -wide * 0.5 + share * i
			_low_wall(m, middle + side * across - along * long * 0.5, middle + side * across + along * long * 0.5, 0.12 if i in [0, strips.size()] else 0.35)
		for q: float in [-0.5, 0.5]:
			_low_wall(m, middle - side * wide * 0.5 + along * long * q, middle + side * wide * 0.5 + along * long * q, 0.2)
		var tiles := Vector2i(ceili(wide / 22.0), ceili(long / 22.0))
		for i in tiles.x:
			for j in tiles.y:
				var on := middle + side * ((i + 0.5) / tiles.x - 0.5) * wide + along * ((j + 0.5) / tiles.y - 0.5) * long
				var x := kit.at(Vector3(on.x, 0.0, on.y), -side.angle())
				m.tilled.append([x.affine_inverse(), Vector3(wide / tiles.x * 0.5, 3.0, long / tiles.y * 0.5), x.origin])


## One low wall along the rim, old and broken: runs of long stones, gaps, and bushes that grow over it.
static func _rim_wall(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var angle := 0.0
	while angle < TAU:
		var edge := m.rock.edge(angle, -1.2, m._reach())
		var radius := Vector2(edge.x, edge.z).length()
		var step := 4.5 / maxf(radius, 10.0)
		var next := m.rock.edge(angle + step, -1.2, m._reach())
		angle += step
		var stands := RockShape.n1.get_noise_1d(angle * radius * 0.55 + float(p.get("seed", 0)))
		if radius < 8.0 or stands < float(p.get("gaps", -0.05)):
			continue
		var a := Vector2(edge.x, edge.z) * 0.972
		var b := Vector2(next.x, next.z) * 0.972
		_low_wall(m, a, b, 0.0)
		if stands > 0.12 and kit.r.randf() < 0.3:
			var on := a * 0.99
			var at := Vector3(on.x, m.rock.ground(on.x, on.y, 8.0), on.y)
			if not m._near_deck(at, 6.0) and not kit.near_house(at, 4.0):
				m.built("bush", kit.at(at, kit.r.randf() * TAU, kit.r.randf_range(0.7, 1.15)))


## Houses along a way out of the town, turned to it, each with a walled yard at its side.
## {"through": [[x, z], ...], "houses": [[m along, side -1 or 1, piece], ...]}
static func _farmsteads(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var curve := Curve2D.new()
	for one: Array in p["through"]:
		curve.add_point(RockShape.v2(one))
	for house: Array in p["houses"]:
		var on := curve.sample_baked(house[0], true)
		var way := (curve.sample_baked(house[0] + 3.0, true) - curve.sample_baked(house[0] - 3.0, true)).normalized()
		var off := Vector2(-way.y, way.x) * float(house[1])
		var size: Array = SkyPieces.about(house[2])["size"]
		var flat := on + off * (3.2 + float(size[2]) * 0.5)
		var at := Vector3(flat.x, m.rock.ground(flat.x, flat.y, 12.0), flat.y)
		if absf(at.y) > 2.0 or kit.near_house(at, 7.0) or m._near_deck(at, 8.0):
			push_warning("farmsteads: no room at %s" % at)
			continue
		m.piece(house[2], kit.at(at, atan2(-off.x, -off.y)), true)
		var a := on + off * 3.0 + way * float(size[0]) * 0.5
		var b := a + way * 8.0
		var c := b + off * 10.0
		var d := c - way * (8.0 + float(size[0]))
		_low_wall(m, a + way * 3.0, b, 0.0)
		_low_wall(m, b, c, 0.0)
		_low_wall(m, c, d, 0.0)
		kit.houses.append(at)
'''
open('sky/place_things.gd','w').write(s)
def arc(R,a,b,n): return [[round(232+R*math.cos(a+(b-a)*i/n),1),round(R*math.sin(a+(b-a)*i/n),1)] for i in range(n+1)]
p='sky/islands/halfloaf.json';d=json.load(open(p)); E="#cba36c"
d['moss']=["#6d7a63",0.8]
d['painted'][0].update(much=0.0,angles=[2.5,3.46])
M=d['machines']
M=[m for m in M if m['type']!='town' or m['from']>2.6]
t=[m for m in M if m['type']=='town'][0]; t['thin']=[2.70,3.28]
st=[m for m in M if m['type']=='street']
p3=st[-1]; path=[[63,72],[53,100],[41,128],[28,150]]; p3.update(through=path,houses=[],wide=4)
M+= [{"type":"street","colour":E,"wide":5,"steam":0,"through":arc(176,2.68,2.38,4),"houses":[]},
 {"type":"street","colour":E,"wide":3.4,"steam":0,"through":[[92,-46],[48,-80],[6,-86],[-34,-80],[-62,-66]],"houses":[]},
 {"type":"round_stair","axis":[-50,50],"far":125,"climb":[1,42],"start":-1.62,"way":-1,"grade":0.36},
 {"type":"town","at":[232,0],"from":2.35,"to":2.63,"steam":0.3,"lines":13,"alley":0.2,"kinds":["halfloaf_store","halfloaf_low","halfloaf_store"],"keep":t['keep'],"tubes":t['tubes'],
  "rows":[{"r":165,"y":0},{"r":165.5,"y":0,"out":True,"lane":7},{"r":187,"y":0},{"r":187.5,"y":0,"out":True}]},
 {"type":"farmsteads","through":path,"houses":[[34,1,"halfloaf_low"],[52,-1,"halfloaf_tall"],[64,1,"halfloaf_store"],[80,-1,"halfloaf_low"]]},
 {"type":"fields","plots":[
  {"at":[78,-124],"yaw":0.35,"size":[62,40],"strips":["ripe","stubble","ripe","dug"]},
  {"at":[-72,-108],"yaw":-0.35,"size":[70,46],"strips":["stubble","ripe","ripe","stubble","dug"]},
  {"at":[70,150],"yaw":0.7,"size":[34,30],"strips":["ripe","stubble"]},
  {"at":[-78,164],"yaw":0.12,"size":[58,24],"strips":["ripe","dug","stubble","ripe"]}]}]
cs=[m for m in M if m['type']=='cargo_stacks'][0]
cs['at']=[[100,44,1.5,9,3],[101,-24,1.6,8,3],[103,58,1.4,7,2],[100,86,0.9,8,3],[107,93,0.9,8,3],[115,101,0.9,7,2],[96,-54,1.4,8,3],[20,170,0.2,6,3],[-14,-150,0.3,6,2]]
d['machines']=M
d['props']=[{"type":"rim_wall","gaps":-0.03,"seed":40} if q['type']=='rim' else q for q in d['props']]
json.dump(d,open(p,'w'),indent=1)
