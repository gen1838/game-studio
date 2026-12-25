class_name IslandMaker
extends RefCounted
## Shapes one island: its place, size, hills, rocks and decks from flights/map.json, and its character from
## sky/islands/<name>.json (or default.json). Slow, so sky/make/bake.mjs does it once and saves the result.
## The same files always give the same island. Forward is -Z, metres, ground at the map's "centre" is y = 0.

const MAP := "res://flights/map.json"
const STYLE := "res://sky/islands/%s.json"
const BAKED := "res://sky/baked/%s.res"
## Count up when the code of this file, RockShape, RockMesher or SkyKit changes what an island looks like.
const VERSION := 5
const LIFE := ["washing", "pennant", "person", "cargo", "bell"]

var rock: RockShape
var out := BakedIsland.new()

var _style: Dictionary
var _place: Dictionary
var _kit := SkyKit.new()
var _alive := true


# Reading

static func read(path: String) -> Dictionary:
	var found: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	return found if found is Dictionary else {}


static func style_of(id: String) -> Dictionary:
	var own := read(STYLE % id)
	var base := read(STYLE % "default")
	base.merge(own, true)
	return base


static func middle(place: Dictionary) -> Vector3:
	if place.has("centre"):
		return RockShape.v3(place["centre"])
	var sum := Vector3.ZERO
	for one: Dictionary in place.get("rocks", []):
		sum += RockShape.v3(one["at"])
	return sum / maxf(place.get("rocks", []).size(), 1.0)


## The map's entry seen from the island's own middle, without what does not change its shape. An island that
## only moves keeps its key, so it need not be made again.
static func local(place: Dictionary) -> Dictionary:
	var from := middle(place)
	var found := {"radius": float(place.get("radius", 0.0)), "depth": float(place.get("depth", 0.0)), "hills": [], "rocks": [], "decks": {}}
	for list: String in ["hills", "rocks"]:
		for one: Dictionary in place.get(list, []):
			var moved := one.duplicate()
			moved["at"] = _list(RockShape.v3(one["at"]) - from)
			found[list].append(moved)
	for called: String in place.get("decks", {}):
		var deck: Dictionary = place["decks"][called].duplicate()
		deck["at"] = _list(RockShape.v3(deck["at"]) - from)
		found["decks"][called] = deck
	return found


static func key(id: String, place: Dictionary) -> String:
	return JSON.stringify([VERSION, local(place), style_of(id), place.get("state", "")], "", true).md5_text()


## File name of the finished island. A flight may show an island in another state than its usual one.
static func file(id: String, place: Dictionary) -> String:
	return BAKED % (id + ("-" + str(place["state"]) if place.has("state") else ""))


static func _list(at: Vector3) -> Array:
	return [snappedf(at.x, 0.01), snappedf(at.y, 0.01), snappedf(at.z, 0.01)]


# Making

func make(id: String, place: Dictionary, quick := false) -> BakedIsland:
	_style = style_of(id)
	_place = local(place)
	_alive = place.get("state", _style.get("state", "alive")) != "closed"
	out.key = key(id, place)
	rock = RockShape.new({"shape": _shape(), "limewash": _style.get("limewash", []), "grass_above": _style.get("grass_above", -4.0)})
	var from := Vector3.INF
	var to := -Vector3.INF
	for box: AABB in _bounds():
		from = from.min(box.position)
		to = to.max(box.end)
	var wide := maxf(to.x - from.x, to.z - from.z)
	var cell: float = _style.get("cell", clampf(wide / 105.0, 1.3, 2.7)) * (2.0 if quick else 1.0)
	out.near_rock = RockMesher.new().build(rock.sdf, rock.tint, from, to, cell)
	out.far_rock = out.near_rock if quick else RockMesher.new().build(rock.sdf, rock.tint, from, to, cell * 2.2)
	out.land = ConcavePolygonShape3D.new()
	out.land.backface_collision = true
	out.land.set_faces(out.near_rock.get_faces())
	_props(int(_style.get("seed", 1)))
	out.things = _kit.s.mesh() if _kit.s.v.size() > 0 else null
	out.cloth = _kit.c.mesh() if _kit.c.v.size() > 0 else null
	return out


## The map's plain shapes as rock, a little inside them, so that a way that is free on the map stays free.
func _shape() -> Array:
	var shapes: Array = []
	var radius: float = _place["radius"]
	for i in (0 if _style.get("own_hills", false) else _place["hills"].size()):
		var hill: Dictionary = _place["hills"][i]
		var high: float = hill["height"]
		var steps := []
		var count := clampi(roundi(high / 15.0), 2, 9)
		for j in count:
			steps.append(high * 0.95 * j / count)
		var one := {"kind": "hill", "at": hill["at"], "r": hill["foot"] - 3.0, "r1": hill["top"], "h": high, "pow": 1.12, "wobble": 0.1, "levels": steps, "wild": 0.5, "wild_side": 0.9}
		one.merge(_style.get("hill", {}), true)
		one.merge(_style.get("hills", {}).get(str(i), {}), true)
		shapes.append(one)
	if radius > 0.0:
		for part: String in ["shelf", "root"]:
			var one := {"kind": "shelf", "at": [0, 0, 0], "r": radius - 6.0, "h": 10.0, "wobble": radius * 0.08, "soft": 1.5} if part == "shelf" \
					else {"kind": "root", "at": [0, -5, 0], "r": radius * 0.88, "h": _place["depth"] - 5.0, "pow": 0.8, "rough": clampf(radius * 0.09, 2.5, 7.0), "bed": 13.0, "soft": 1.0}
			var wish: Variant = _style.get(part, {})
			if wish != null:
				one.merge(wish, true)
				shapes.append(one)
	for one: Dictionary in _place["rocks"]:
		var size := RockShape.v3(one["size"])
		var rough := clampf(minf(size.x, size.z) * 0.12, 0.8, 4.0)
		shapes.append({"kind": "slab", "at": one["at"], "size": _list(size * 0.5 - Vector3.ONE * rough), "yaw": one.get("yaw", 0.0), "rough": rough, "bed": 9.0, "wobble": rough * 0.5, "soft": 5.0})
	shapes.append_array(_style.get("extra", []))
	return shapes


func _bounds() -> Array[AABB]:
	var boxes: Array[AABB] = []
	var radius: float = _place["radius"]
	if radius > 0.0:
		var side := radius * 1.12 + 4.0
		boxes.append(AABB(Vector3(-side, -_place["depth"] - 10.0, -side), Vector3(side * 2.0, _place["depth"] + 24.0, side * 2.0)))
	for hill: Dictionary in _place["hills"]:
		var foot: float = hill["foot"] * 1.12 + 6.0
		boxes.append(AABB(RockShape.v3(hill["at"]) - Vector3(foot, 4.0, foot), Vector3(foot * 2.0, hill["height"] + 14.0, foot * 2.0)))
	for one: Dictionary in _place["rocks"]:
		var size := Vector3.ONE * RockShape.v3(one["size"]).length() if one.has("yaw") else RockShape.v3(one["size"])
		boxes.append(AABB(RockShape.v3(one["at"]) - size * 0.5, size).grow(8.0))
	if _style.has("bounds"):
		boxes.append(AABB(RockShape.v3(_style["bounds"][0]), RockShape.v3(_style["bounds"][1]) - RockShape.v3(_style["bounds"][0])))
	return boxes


# Placing. A built thing is only noted by name. The model, or its stand-in, is put there in the game.

func built(called: String, at: Transform3D, size := Vector3.ZERO, box_at := Vector3.ZERO) -> void:
	if not out.pieces.has(called):
		out.pieces[called] = [] as Array[Transform3D]
	out.pieces[called].append(at)
	if size != Vector3.ZERO:
		out.solids.append([(at * Transform3D(Basis.IDENTITY, box_at)).orthonormalized(), size * at.basis.get_scale()])


func _props(seed_number: int) -> void:
	for called: String in _place["decks"]:
		_kit.r.seed = seed_number * 1000 + called.hash() % 997
		_deck(_place["decks"][called])
	var index := 0
	for prop: Dictionary in _style.get("props", []):
		index += 1
		_kit.r.seed = seed_number * 1000 + index # one prop never disturbs another
		if (prop["type"] in LIFE or prop.get("alive_only", false)) and not _alive:
			continue
		if prop.get("closed_only", false) and _alive:
			continue
		_prop(prop)


func _prop(p: Dictionary) -> void:
	match p["type"]:
		"steps":
			_steps(p)
		"rows":
			_rows(p)
		"scatter":
			_scatter(p)
		"one":
			_thing(p["what"], _spot(p), p.get("yaw", 0.0), p)
		"hanging":
			for i in int(p["count"]):
				var angle := _kit.r.randf() * TAU
				var edge := rock.edge(angle, _kit.r.randf_range(p["y"][0], p["y"][1]), _reach())
				var away := Vector3(cos(angle), 0.0, sin(angle))
				if Vector2(edge.x, edge.z).length() > 5.0:
					_kit.creeper(edge + away * 0.5, away, _span(p["size"], 8.0), _colour(p.get("colour"), Color(0.3, 0.42, 0.22)))
		"rim":
			_rim(p)
		"bell":
			var at := _kit.at(_spot(p), p.get("yaw", 0.0))
			_bell_frame(at, p["size"], true)
		"frame":
			_bell_frame(_kit.at(_spot(p), p.get("yaw", 0.0)), p["size"], false)
		"washing":
			_kit.washing(RockShape.v3(p["a"]), RockShape.v3(p["b"]), p["colours"].map(func(c: String) -> Color: return Color.html(c)), p.get("size", 1.8))
		"cargo":
			_kit.cargo(_spot(p))
		"racks":
			_racks(p)
		"stilts":
			for one: Array in p["at"]:
				var z: float = p.get("from", 45.0)
				while rock.sdf(Vector3(one[0], one[1], z)) > 0.4 and z > -_reach():
					z -= 0.3
				built("house_stilts", _kit.at(Vector3(one[0], one[1], z + 2.4)), Vector3(7.0, 9.0, 6.6), Vector3(0.0, 4.5, 0.0))


func _thing(what: String, at: Vector3, yaw: float, p: Dictionary) -> void:
	var size := _span(p.get("size"), 1.0)
	match what:
		"house":
			_kit.houses.append(at)
			var tall := _kit.r.randf() < float(p.get("tall", 0.45))
			var turn := yaw + (_kit.r.randf_range(-0.12, 0.12) if p.get("crooked", true) else 0.0)
			var scale := _kit.r.randf_range(0.92, 1.14) * size
			var high := 13.0 if tall else 9.0
			built("house_tall" if tall else "house_small", _kit.at(at, turn, scale), Vector3(7.0, high, 6.6), Vector3(0.0, high * 0.5, 0.0))
		"tower", "hall":
			var box := Vector3(18.0, 40.0, 18.0) if what == "tower" else Vector3(24.0, 26.0, 38.0)
			_kit.houses.append(at)
			built(what, _kit.at(at, yaw, size), box, Vector3(0.0, box.y * 0.5, 0.0))
		"hive", "crane":
			built(what, _kit.at(at, yaw, size))
		"tree":
			_kit.tree(at, size, _colour(p.get("colour"), Color(0.4, 0.5, 0.25)))
		"pine":
			_kit.tree(at, size, _colour(p.get("colour"), Color(0.25, 0.36, 0.28)), 1)
		"bush":
			_kit.bush(at, size, _colour(p.get("colour"), Color(0.4, 0.5, 0.25)))
		"gourd":
			_kit.blob(at + Vector3(0, size * 0.4, 0), Vector3(size, size * 0.75, size), _colour(p.get("colour"), Color(0.9, 0.5, 0.2)), 0.05)
		"tuft":
			_kit.tuft(at, size, _colour(p.get("colour"), Color(0.6, 0.6, 0.3)))
		"goat":
			_kit.goat(at - Vector3(0, 0.1, 0), yaw, size)
		"pennant":
			_kit.pennant(at, size, size * 0.95, _colour(p.get("colour"), Color(0.9, 0.7, 0.2)), Color.html("#f8efd9"))
		"person":
			_kit.person(at, yaw, _colour(p.get("colour"), Color(0.3, 0.4, 0.5)), p.get("wave", false))


## Houses, hives or vines in broken rows on the ledges of the first hill, clear of steps and houses.
func _rows(p: Dictionary) -> void:
	var hill := rock.prims_of("hill")[int(p.get("hill", 0))]
	for level: float in p["levels"]:
		var y := hill.lv[int(level)]
		var radius := hill.smooth_r(y)
		var angle: float = p["from_angle"]
		var run := 0
		var gap := 0
		while angle < p["to_angle"]:
			angle += p["gap"] / radius
			if gap > 0:
				gap -= 1
				continue
			run += 1
			if run > _kit.r.randi_range(int(p.get("run", [4, 8])[0]), int(p.get("run", [4, 8])[1])):
				run = 0
				gap = _kit.r.randi_range(1, int(p.get("holes", 5)))
			var at := _on_ledge(hill, int(level), angle, p.get("in", 0.5))
			if absf(at.y - y - hill.at.y) > 3.5 or _kit.near_house(at, p.get("clear", 6.2)) or _kit.near_step(at, p.get("from_steps", 3.4)):
				continue
			_thing(p["what"], at, -angle + PI / 2.0, p)


func _scatter(p: Dictionary) -> void:
	var made := 0
	for i in int(p["count"]) * 14:
		if made >= p["count"]:
			break
		var x := _kit.r.randf_range(p["x"][0], p["x"][1])
		var z := _kit.r.randf_range(p["z"][0], p["z"][1])
		var y := rock.ground(x, z, p["y"][1] + 4.0)
		var at := Vector3(x, y, z)
		if y < p["y"][0] or y > p["y"][1] or _kit.near_house(at, p.get("clear", 5.0)) or _kit.near_step(at, 4.0) or _near_deck(at, 6.0):
			continue
		var slope := absf(rock.ground(x + 1.5, z, y + 4.0) - y) + absf(rock.ground(x, z + 1.5, y + 4.0) - y)
		if slope > p.get("slope", 2.0):
			continue
		_thing(p["what"], at, p.get("yaw", _kit.r.randf_range(-0.4, 0.4) if p["what"] == "house" else _kit.r.randf() * TAU), p)
		made += 1


## Knee-high limewashed stones: the pale line that shows where an island ends.
func _rim(p: Dictionary) -> void:
	var angle := 0.0
	while angle < TAU:
		var edge := rock.edge(angle, -1.2, _reach())
		var radius := Vector2(edge.x, edge.z).length()
		angle += p.get("gap", 3.0) / maxf(radius, 10.0)
		var at := _kit.at(Vector3(edge.x * 0.985, -1.1, edge.z * 0.985), -angle + PI / 2.0 + _kit.r.randf_range(-0.12, 0.12), _kit.r.randf_range(0.92, 1.12))
		if radius > 5.0 and not _near_deck(at.origin, 2.0):
			built("rim_stone", at)


func _deck(deck: Dictionary) -> void:
	var at := RockShape.v3(deck["at"])
	var yaw := -deg_to_rad(deck.get("yaw", 0.0))
	var size := Vector3(deck["width"], 2.0, deck["length"])
	out.solids.append([_kit.at(at + Vector3.DOWN, yaw), size, "deck"])
	# The piece has its land on the -x side. Seen from the other side it stands turned about.
	var land_on_left := (Basis(Vector3.UP, yaw) * Vector3.LEFT).dot(-at) > 0.0
	var x := _kit.at(at, yaw if land_on_left else yaw + PI)
	x = x * Transform3D(Basis.from_scale(Vector3(size.x / 30.0, 1.0, size.z / 60.0)), Vector3.ZERO)
	built("deck", x)
	var side := x.orthonormalized()
	var edge := -size.x * 0.5
	var ground := func(px: float, pz: float) -> Vector3:
		var p := side * Vector3(px, 0.0, pz)
		return Vector3(p.x, rock.ground(p.x, p.z, at.y + 6.0), p.z)
	_bell_frame(_kit.at(ground.call(edge - 13.0, -15.0), side.basis.get_euler().y + 0.25), 11.0, _alive)
	if _alive:
		built("crane", _kit.at(ground.call(edge - 9.0, 17.0), side.basis.get_euler().y + 1.2, 1.1))
		_kit.cargo(ground.call(edge - 13.0, 13.0))
		_kit.person(ground.call(edge - 9.0, 4.0), side.basis.get_euler().y + PI / 2.0, Color(0.72, 0.28, 0.2), true)
		_kit.person(ground.call(edge - 10.5, 1.0), side.basis.get_euler().y + PI / 2.0, Color(0.2, 0.35, 0.5))


## The bell is its own piece, so that a lane can lose it. Models are 10 m (frame) and 4 m (bell) high.
func _bell_frame(at: Transform3D, high: float, bell: bool) -> void:
	built("bell_frame", at.scaled_local(Vector3.ONE * high / 10.0))
	if bell:
		built("bell", (at * _kit.at(Vector3(0.0, high * 0.96, 0.0))).scaled_local(Vector3.ONE * high * 0.1))


## A zigzag stair with exactly p.count steps up the first hill.
func _steps(p: Dictionary) -> void:
	var hill := rock.prim("hill")
	var legs: Array = p["legs"]
	var total := int(p["count"])
	var rise: float = p["climb"] / total
	var angle: float = p["start"]
	var side := -1.0
	var y := 0.0
	var done := 0
	var stone := Color(0.84, 0.77, 0.66)
	for leg in legs.size():
		var count := total - done if leg == legs.size() - 1 else roundi(float(total) / legs.size())
		var wide: float = legs[leg]
		for i in count:
			y += rise
			done += 1
			var turn := angle + side * wide * (i + 0.5) / count
			var middle_at := hill.axis(y)
			var radius := hill.smooth_r(y) + 2.2
			var at := Vector3(middle_at.x + cos(turn) * radius, y, middle_at.y + sin(turn) * radius)
			var run := hill.smooth_r(y) * wide / count * 1.06
			built("stair_step", _kit.at(at, -turn + PI / 2.0).scaled_local(Vector3(run / 0.5, 1.0, 1.0)))
			if i % 4 == 0:
				_kit.steps_at.append(at)
		angle += side * wide
		side = -side
		var o := hill.axis(y)
		var r := hill.smooth_r(y) + 0.6
		var landing := _kit.at(Vector3(o.x + cos(angle) * r, y - 8.0, o.y + sin(angle) * r), -angle + PI / 2.0)
		_kit.box(landing, Vector3(6.4, 7.8, 7.4), stone)
		_kit.box(landing * _kit.at(Vector3(0.0, 7.75, 0.0)), Vector3(6.8, 0.35, 7.8), SkyKit.LIME)


func _racks(p: Dictionary) -> void:
	for i in int(p["count"]):
		var x: float = p["x"] + i * p["step"]
		var y := rock.ground(x, p["z"], 20.0)
		var high: float = p["h"]
		for z: float in [-11.0, 13.0]:
			_kit.beam(Vector3(x, y - 1.0, p["z"] + z), Vector3(x, high, p["z"] + z), 0.8, SkyKit.WOOD)
			out.solids.append([_kit.at(Vector3(x, (y + high) * 0.5, p["z"] + z)), Vector3(1.0, high - y, 1.0)])
		_kit.beam(Vector3(x, high - 1.0, p["z"] - 13.0), Vector3(x, high - 1.0, p["z"] + 15.0), 0.7, SkyKit.WOOD)
		out.solids.append([_kit.at(Vector3(x, high - 1.0, p["z"] + 1.0)), Vector3(1.0, 1.0, 28.0)])
		if _alive or float(i) in p.get("rags", []):
			var low := 4.0 if _alive else _kit.r.randf_range(high * 0.35, high * 0.6)
			var z: float = p["z"]
			_kit.c.quad(Vector3(x, high - 1.0, z - 8.0), Vector3(x, high - 1.0, z + 9.0), Vector3(x + 2.5, low, z + 8.0), Vector3(x + 2.0, low + (0.0 if _alive else 5.0), z - 8.0), _colour(p["colours"], Color.RED))


# Small help

func _reach() -> float:
	return maxf(_place["radius"] * 1.15 + 6.0, 60.0)


func _near_deck(at: Vector3, more: float) -> bool:
	for called: String in _place["decks"]:
		var deck: Dictionary = _place["decks"][called]
		var off := (at - RockShape.v3(deck["at"])).rotated(Vector3.UP, deg_to_rad(deck.get("yaw", 0.0)))
		if absf(off.x) < deck["width"] * 0.5 + more and absf(off.z) < deck["length"] * 0.5 + more:
			return true
	return false


func _on_ledge(hill: RockShape.Prim, level: int, angle: float, share: float) -> Vector3:
	var y := hill.lv[level]
	var next := hill.lv[level + 1] if level + 1 < hill.lv.size() else hill.h
	var o := hill.axis(y)
	var r := lerpf(hill.smooth_r(y), hill.smooth_r(next), share)
	var at := Vector2(o.x + cos(angle) * r, o.y + sin(angle) * r)
	return Vector3(at.x, rock.ground(at.x, at.y, y + hill.at.y + 5.0), at.y)


## [x, z] stands on the rock, [x, y, z] is exact.
func _spot(p: Dictionary) -> Vector3:
	var at: Array = p["at"]
	return Vector3(at[0], rock.ground(at[0], at[1], p.get("from", 160.0)), at[1]) if at.size() == 2 else RockShape.v3(at)


func _colour(wish: Variant, otherwise: Color) -> Color:
	if wish is Array:
		return Color.html(wish[_kit.r.randi() % wish.size()])
	return Color.html(wish) if wish is String else otherwise


func _span(wish: Variant, otherwise: float) -> float:
	return _kit.r.randf_range(wish[0], wish[1]) if wish is Array else (float(wish) if wish != null else otherwise)
