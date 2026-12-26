class_name KwIsland
extends Node3D
# Builds any island from one data file in res://islands/. The same file, seed and state always give the same island.
#   var isle := KwIsland.make("doorstep", {"state": "alive", "detail": 1, "body": true})
# state: "alive", "closed" (no bell, no washing, no flags, overgrown). detail: 1 near, 2 far. body: add collision.
# Forward is -Z, Y up, metres. The harbour street of every island is at y = 0.
const LIFE := ["washing", "pennant", "person", "cargo", "crane", "pennants"]
const PLANTS := ["tree", "pine", "bush", "gourd", "tuft", "root"]
var data: Dictionary
var rock: KwRock
var alive := true
var far := false
var q: Kit
var pieces := KwPieces.new()
var solids: Array = [] # [Transform3D, size]: boxes a kite can hit
static var mats := {}

static func mat(p: String, key := "") -> ShaderMaterial:
	var k := p + key
	if not mats.has(k):
		var m := ShaderMaterial.new(); m.shader = load("res://%s.gdshader" % p); mats[k] = m
	return mats[k]
static func read(n: String) -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string("res://islands/%s.json" % n))

static func make(n: String, o := {}) -> KwIsland:
	var i := KwIsland.new(); i.name = n; i.data = read(n); i._build(n, o); return i

func _build(n: String, o: Dictionary) -> void:
	if o.has("bare"): data.props = data.props.filter(func(p: Dictionary) -> bool: return p.type == "scatter" and p.what in PLANTS)
	alive = o.get("state", "alive") == "alive"; far = o.get("detail", 1) > 1
	rock = KwRock.new(data)
	var file := "user://rock_%s_%d_%s.res" % [n, 2 if far else 1, str(hash(JSON.stringify(data.shape) + JSON.stringify(data.limewash) + JSON.stringify(data.bounds))).substr(0, 8)]
	var mesh: Mesh
	if FileAccess.file_exists(file) and not o.get("rebuild", false): mesh = load(file)
	else:
		mesh = Mesher.new().build(rock.sdf, rock.tint, KwRock.v3(data.bounds[0]), KwRock.v3(data.bounds[1]), data.cell * (2.0 if far else 1.0), data.get("reach", 1.0)); ResourceSaver.save(mesh, file)
	var m := mat("rock", n); var c: Dictionary = data.colours
	for k: String in ["rock_a", "rock_b", "crack", "grass_a", "grass_b"]: m.set_shader_parameter(k, KwRock.col(c[k]))
	m.set_shader_parameter("band", data.get("band", 0.05)); m.set_shader_parameter("columns", data.get("columns", 0.0))
	_add(mesh, m)
	q = Kit.new(); q.plain = far; q.r.seed = int(data.get("seed", 1))
	for k: String in ["wall", "roof", "trim"]: q.set(k, KwRock.col(c[k]))
	var idx := 0
	for p: Dictionary in data.props:
		idx += 1; q.r.seed = int(data.get("seed", 1)) * 1000 + idx # one prop never disturbs another
		if (p.type in LIFE or p.get("alive_only", false)) and not alive: continue
		if p.get("closed_only", false) and alive: continue
		if far and p.get("small", false): continue
		_prop(p)
	if q.s.v.size(): _add(q.s.mesh(), mat("paint"))
	if q.c.v.size(): _add(q.c.mesh(), mat("cloth"))
	pieces.flush(self, {"wall": q.wall, "roof": q.roof, "trim": q.trim}, o.get("body", false))
	if o.get("body", false): _body(mesh)

func _body(rock_mesh: Mesh) -> void: # layer 1 is land
	var b := StaticBody3D.new(); b.name = "Land"; b.collision_layer = 1; b.collision_mask = 0; add_child(b)
	var r := CollisionShape3D.new(); r.shape = rock_mesh.create_trimesh_shape(); b.add_child(r)
	for e: Array in solids:
		var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = e[1]; c.shape = s; c.transform = e[0]; b.add_child(c)
# A built thing: the model if there is one, else the stand-in. size also becomes its box for hits.
func built(n: String, x: Transform3D, stand_in: Callable, size := Vector3.ZERO, box_at := Vector3.ZERO) -> void:
	if size != Vector3.ZERO: solids.append([x * Transform3D(Basis.IDENTITY, box_at), size])
	if not pieces.put(n, x): stand_in.call()

func _add(m: Mesh, mt: Material) -> void:
	var i := MeshInstance3D.new(); i.mesh = m; i.material_override = mt; add_child(i)

func col(a: Variant, d: Color) -> Color:
	if a is Array: return KwRock.col(a[q.r.randi() % a.size()])
	return KwRock.col(a) if a is String else d
func rng(a: Variant, d: float) -> float: return q.r.randf_range(a[0], a[1]) if a is Array else (float(a) if a != null else d)
func on_ledge(level: int, a: float, t := 0.5) -> Vector3:
	var h := rock.prim("hill"); var y := h.lv[level]; var nx := h.lv[level + 1] if level + 1 < h.lv.size() else h.h
	var o := h.axis(y); var r := lerpf(h.smooth_r(y), h.smooth_r(nx), t); var x := o.x + cos(a) * r; var z := o.y + sin(a) * r
	return Vector3(x, rock.ground(x, z, y + h.at.y + 5.0), z)
func place(p: Dictionary) -> Vector3: # [x, z] stands on the rock, [x, y, z] is exact
	var a: Array = p.at; return Vector3(a[0], rock.ground(a[0], a[1], p.get("from", 60.0)), a[1]) if a.size() == 2 else KwRock.v3(a)

func _house(at: Vector3, yaw: float, p: Dictionary) -> void:
	var x := q.at(at, yaw + rng(p.get("turn"), q.r.randf_range(-0.12, 0.12))); var w := rng(p.get("w"), q.r.randf_range(6.2, 8.2)); var d := rng(p.get("d"), 6.6); var h := rng(p.get("h"), q.r.randf_range(4.8, 7.6))
	q.houses.append(at)
	built(p.get("piece", "house_tall" if h > 7.0 else "house_small"), x, func() -> void: q.house(x, w, d, h, col(p.get("wall"), q.wall), col(p.get("roof"), q.roof), col(p.get("trim"), q.trim), 0.0 if not alive else p.get("lit", 0.0), p.get("deep", 7.0)), Vector3(w, h * 1.4, d), Vector3(0, h * 0.7, 0))

func _thing(w: String, at: Vector3, yaw: float, p: Dictionary) -> void:
	var s := rng(p.get("size"), 1.0); var c := col(p.get("colour"), Color(0.4, 0.5, 0.25))
	match w:
		"house": _house(at, yaw, p)
		"hive": built("hive", q.at(at, yaw, s), func() -> void: q.hive(q.at(at, yaw, s), c))
		"tree": q.tree(at, s, c)
		"pine": q.tree(at, s, c, 1)
		"bush": q.bush(at, s, c)
		"gourd": q.blob(at + Vector3(0, s * 0.4, 0), Vector3(s, s * 0.75, s), c, 0.05)
		"tuft": q.tuft(at, s, c)
		"goat": q.goat(at - Vector3(0, 0.1, 0), yaw, s)
		"pennant": q.pennant(at, s, s * 0.95, c, KwRock.col("#f8efd9"))
		"person": q.person(at, yaw, c, p.get("wave", false))

func _prop(p: Dictionary) -> void:
	match p.type:
		"steps": _steps(p)
		"ledge": # things in a ring on the ledges of a hill
			for e: Array in p.spots:
				_thing(p.what, on_ledge(int(e[0]), e[1], p.get("in", 0.5)), -e[1] + PI / 2, p)
		"rows": # beehives, vines: broken rows on every ledge, clear of the steps and houses
			var h := rock.prim("hill")
			for l: float in p.levels:
				var y := h.lv[int(l)]; var r := h.smooth_r(y); var a: float = p.from_angle; var run := 0; var gap := 0
				while a < p.to_angle:
					a += p.gap / r
					if gap > 0: gap -= 1; continue
					run += 1
					if run > q.r.randi_range(4, 8): run = 0; gap = q.r.randi_range(2, 6)
					var at := on_ledge(int(l), a, p.get("in", 0.5))
					if at.y < y - 3.0 or at.y > y + 3.5 or q.near_house(at, 6.2) or q.near_step(at, 3.4): continue
					_thing(p.what, at, -a + PI / 2, p)
		"scatter":
			var made := 0
			for i in int(p.count) * 14:
				if made >= p.count: break
				var x := q.r.randf_range(p.x[0], p.x[1]); var z := q.r.randf_range(p.z[0], p.z[1]); var y := rock.ground(x, z, p.get("from", 60.0))
				if y < p.y[0] or y > p.y[1] or q.near_house(Vector3(x, y, z), p.get("clear", 5.0)) or q.near_step(Vector3(x, y, z), 4.0): continue
				var sl := absf(rock.ground(x + 1.5, z, y + 4.0) - y) + absf(rock.ground(x, z + 1.5, y + 4.0) - y)
				if sl > p.get("slope", 2.0): continue
				_thing(p.what, Vector3(x, y, z), p.get("yaw", q.r.randf_range(-0.4, 0.4) if p.what == "house" else q.r.randf() * TAU), p); made += 1
		"one": _thing(p.what, place(p), p.get("yaw", 0.0), p)
		"arc": # close rows of houses round a cove, facing its middle; r may list two rows
			var o := KwRock.v2(p.centre); var st: float = p.get("stretch", 1.0)
			for r: float in p.r:
				var a: float = p.to[0]
				while a < p.to[1]:
					var w := q.r.randf_range(8.0, 13.0); var d := Vector2(cos(a) * st, -sin(a)) * r + o; var y := rock.ground(d.x, d.y, p.y + 7.0)
					if absf(y - p.y) < 5.0 and not q.near_house(Vector3(d.x, y, d.y), 7.5): _house(Vector3(d.x, y, d.y), a - PI / 2 + (PI / 2 if q.r.randf() < 0.5 else 0.0), {"w": w * 0.94, "d": 8.5, "h": p.h, "roof": p.roof, "trim": p.trim, "wall": p.wall, "deep": 5.0})
					a += w * q.r.randf_range(0.98, 1.3) / r
		"hanging": # roots and creepers under the rim
			for n in int(p.count):
				var a := q.r.randf() * TAU; var y := q.r.randf_range(p.y[0], p.y[1]); var e := rock.edge(a, y, p.far); var o := Vector3(cos(a), 0, sin(a))
				if Vector2(e.x, e.z).length() > 5.0: q.creeper(e + o * 0.5, o, q.r.randf_range(p.size[0], p.size[1]), col(p.get("colour"), Color(0.3, 0.42, 0.22)))
		"rim_wall": # knee-high limewashed stones along the edge: the pale line that shows where an island ends
			var a := 0.0; var st: Array = p.get("skip", [])
			while a < TAU:
				var e := rock.edge(a, -1.2, p.far, KwRock.v2(p.get("centre"))); var skip := false
				for s: Array in st:
					if absf(wrapf(a - s[0], -PI, PI)) < s[1]: skip = true
				var r := Vector2(e.x, e.z).length()
				var x := q.at(Vector3(e.x * 0.975, -1.1, e.z * 0.975), -a + PI / 2 + q.r.randf_range(-0.12, 0.12)); var z := Vector3(q.r.randf_range(3.3, 4.2), q.r.randf_range(1.75, 2.1), 1.6)
				if not skip and r > 5.0: built("rim_stone", x, func() -> void: q.box(x, z, q.vary(Kit.LIME, 0.04), 0.93))
				a += 3.0 / maxf(r, 10.0)
		"deck":
			var x := q.at(place(p), p.get("yaw", 0.0)); var l: float = p.get("length", 60.0); var w: float = p.get("width", 15.0)
			built("deck", x, func() -> void: q.deck(x, l, w, p.get("strut", 18.0), alive), Vector3(w, 1.0, l), Vector3(0, -0.5, l * 0.5))
			if p.has("bell"): _frame(x * q.at(Vector3(p.get("bell_x", -13.0), 0, -5), 0.12), p.bell, true, false)
			if alive and p.get("busy", true): 
				var y := x * q.at(Vector3(w * 0.5 + 2.5, 0, 2), 0.5); built("crane", y, func() -> void: q.crane(y, 9.0))
				q.cargo(x * Vector3(4.5, 0, 4)); q.person(x * Vector3(-3, 0, 26), 0.3, Color(0.72, 0.28, 0.2), true); q.person(x * Vector3(-1.4, 0, 22), 0.1, Color(0.2, 0.35, 0.5))
		"bell_frame": _frame(q.at(place(p), p.get("yaw", 0.0)), p.size, p.get("bell", true), p.get("lit", false))
		"big_bell": _bell(q.at(place(p)), p.size)
		"washing": q.washing(KwRock.v3(p.a), KwRock.v3(p.b), p.colours.map(func(s: String) -> Color: return KwRock.col(s)), p.get("size", 1.8))
		"tower": q.rod(place(p) - Vector3(0, 3, 0), place(p) + Vector3(0, p.h, 0), p.r, p.r1, col(p.colour, Kit.LIME), 12)
		"roof": q.rod(place(p), place(p) + Vector3(0, p.h, 0), p.r, p.get("r1", 0.2), col(p.colour, q.roof), 12)
		"lamp_room": q.rod(place(p), place(p) + Vector3(0, p.h, 0), p.r, p.r, Kit.LAMP if alive else Kit.GLASS, 12)
		"sails": 
			var m := place(p)
			for i in 4:
				var t := i * PI / 2 + 0.4; var d := Vector3(cos(t), sin(t), 0); var e := Vector3(-d.y, d.x, 0); var l: float = p.size
				q.beam(m, m + d * l, 0.5, Kit.WOOD); q.c.quad(m + d * l * 0.2, m + d * l * 0.97, m + d * l * 0.97 + e * l * 0.24, m + d * l * 0.2 + e * l * 0.2, Color(0.97, 0.92, 0.8))
		"stilts": _stilts(p)
		"bridge": _bridge(KwRock.v3(p.a), KwRock.v3(p.b), p.get("sag", 7.0))
		"racks":
			for i in int(p.count):
				var x: float = p.x + i * p.step; var y := rock.ground(x, 2.0, 30.0); var h: float = p.h
				for z: float in [-10.0, 12.0]: q.beam(Vector3(x, y - 1, z), Vector3(x, h, z), 0.7, Kit.WOOD)
				q.beam(Vector3(x, h - 1, -12), Vector3(x, h - 1, 14), 0.6, Kit.WOOD)
				if alive or i in p.get("rags", []):
					var c := col(p.colours, Color.RED); var lo := 4.0 if alive else q.r.randf_range(h * 0.35, h * 0.6)
					q.c.quad(Vector3(x, h - 1, -8), Vector3(x, h - 1, 9), Vector3(x + 2.5, lo, 8), Vector3(x + 2, lo + (0.0 if alive else 5.0), -8), c)

func _frame(x: Transform3D, h: float, bell: bool, lit: bool) -> void: # models are 10 m high; the size in the file scales them
	built("bell_frame", x.scaled_local(Vector3.ONE * h / 10.0), func() -> void: q.bell_frame(x, h, false, Kit.WOOD if alive else Kit.WOOD.lerp(Color(0.5, 0.48, 0.47), 0.6), lit))
	if bell and alive: _bell(x * q.at(Vector3(0, h * 0.96, 0)), h * 0.4) # the bell is its own piece, so that a lane can lose it
func _bell(x: Transform3D, h: float) -> void: built("bell", x.scaled_local(Vector3.ONE * h / 4.0), func() -> void: q.bell_at(x, h))

func _steps(p: Dictionary) -> void: # a zigzag stair with exactly p.count steps up the hill
	var h := rock.prim("hill"); var legs: Array = p.legs; var total := int(p.count); var y := 0.0; var a: float = p.start; var side := -1.0; var done := 0
	var rise: float = p.climb / total; var wall := Color(0.84, 0.77, 0.66)
	for l in legs.size():
		var cnt := total - done if l == legs.size() - 1 else int(round(float(total) / legs.size())); var wide: float = legs[l]
		for i in cnt:
			y += rise; done += 1
			var aa := a + side * wide * (i + 0.5) / cnt; var o := h.axis(y); var r := h.smooth_r(y) + 1.4; var at := Vector3(o.x + cos(aa) * r, y, o.y + sin(aa) * r); var x := q.at(at, -aa + PI / 2)
			var run := h.smooth_r(y) * wide / cnt * 1.06
			built("stair_step", x.scaled_local(Vector3(run / 0.5, 1, 1)), func() -> void:
				q.box(x * q.at(Vector3(0, -6.0, -2.2)), Vector3(run, 5.72, 5.6), wall.darkened(0.05 * (int(i / 3.0) % 3)))
				q.box(x * q.at(Vector3(0, -0.28, -2.2)), Vector3(run, 0.3, 5.9), Kit.LIME)
				q.box(x * q.at(Vector3(0, -0.4, 0.85)), Vector3(run, 1.05, 0.42), Kit.LIME))
			if i % 6 == 0: q.steps_at.append(at)
		a += side * wide; side = -side
		var o := h.axis(y); var r := h.smooth_r(y) - 0.4
		q.box(q.at(Vector3(o.x + cos(a) * r, y - 7, o.y + sin(a) * r), -a + PI / 2), Vector3(5.6, 6.8, 6.4), wall); q.box(q.at(Vector3(o.x + cos(a) * r, y - 0.25, o.y + sin(a) * r), -a + PI / 2), Vector3(5.9, 0.35, 6.7), Kit.LIME)

func _stilts(p: Dictionary) -> void: # houses on timber legs, pushed against a cliff that faces +z
	var dark := Color(0.4, 0.28, 0.22)
	for e: Array in p.at:
		var z: float = p.get("from", 45.0)
		while rock.sdf(Vector3(e[0], e[1], z)) > 0.4 and z > -40.0: z -= 0.3
		var o := Vector3(e[0], e[1], z + 2.4)
		if pieces.put("house_stilts", q.at(o, 0.0)): continue
		q.house(q.at(o, q.r.randf_range(-0.1, 0.1)), 6.6, 6.0, q.r.randf_range(5, 6.8), q.wall, q.roof, q.trim, 1.0 if e.size() > 2 else 0.0, 0.8)
		q.box(q.at(o + Vector3(0, -1.0, 1.2)), Vector3(9.5, 0.5, 8.5), dark.lightened(0.15))
		for s: float in [-3.6, 3.6]:
			q.beam(o + Vector3(s, -0.8, 4.8), o + Vector3(s * 0.7, -10.0, -4.0), 0.5, dark); q.beam(o + Vector3(s, 1.0, 5.2), o + Vector3(s, -1, 5.2), 0.2, dark)
		q.beam(o + Vector3(-4.6, 0.7, 5.2), o + Vector3(4.6, 0.7, 5.2), 0.18, dark)

func _bridge(a: Vector3, b: Vector3, sag: float) -> void:
	var last := a; var rope := Color(0.85, 0.74, 0.55); var n := int(a.distance_to(b) / 1.25)
	for i in n + 1:
		var t := i / float(n); var p := a.lerp(b, t) - Vector3(0, sin(t * PI) * sag, 0); q.box(q.at(p), Vector3(1.0, 0.2, 2.2), q.vary(Kit.WOODL, 0.15))
		for z: float in [-1.1, 1.1]:
			q.beam(last + Vector3(0, 1.3, z), p + Vector3(0, 1.3, z), 0.14, rope)
			if i % 3 == 0: q.beam(p + Vector3(0, 0, z), p + Vector3(0, 1.3, z), 0.09, rope)
		last = p
