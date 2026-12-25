class_name IslandMaker
extends RefCounted
## Shapes one island: its place, size, hills, rocks and decks from flights/map.json, and its character from
## sky/islands/<name>.json (or default.json). Slow, so sky/make/bake.mjs does it once and saves the result.
## The same files always give the same island. Forward is -Z, metres, ground at the map's "centre" is y = 0.

const MAP := "res://flights/map.json"
const STYLE := "res://sky/islands/%s.json"
const BAKED := "res://sky/baked/%s.res"
## Count up when the code of this file, RockShape, RockMesher or SkyKit changes what an island looks like.
const VERSION := 8
## Height of a step in metres.
const STEP := 0.18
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


## True when the finished island still fits the map, its style and the measures of the things that stand on it.
static func is_fresh(made: BakedIsland, id: String, place: Dictionary) -> bool:
	return made != null and made.key == key(id, place) \
			and made.pieces.keys().all(func(called: String) -> bool: return made.measures.get(called, "") == SkyPieces.measure(called))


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
	for called: String in out.pieces:
		out.measures[called] = SkyPieces.measure(called)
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


## A thing that pieces.json describes completely: what a kite can hit, where its steam leaves, and its parts.
func piece(called: String, at: Transform3D, steam := true) -> void:
	var about := SkyPieces.about(called)
	built(called, at)
	var size := at.basis.get_scale()
	var boxes: Array = about.get("boxes", [[[0, about["size"][1] * 0.5, 0], about["size"]]] if about["solid"] else [])
	for box: Array in boxes:
		out.solids.append([(at * Transform3D(Basis.IDENTITY, RockShape.v3(box[0]))).orthonormalized(), RockShape.v3(box[1]) * size])
	if steam and _alive:
		for vent: Array in about.get("vents", []):
			out.vents.append([at * RockShape.v3(vent), float(vent[3]) * size.x, vent[4] if vent.size() > 4 else "chimney"])
	for part: Dictionary in about.get("parts", []):
		piece(part["what"], at * _kit.at(RockShape.v3(part["at"]), part.get("yaw", 0.0), part.get("size", 1.0)), steam)


## Doorstep's honey hoist: a cable with a box car from the foot of the first hill to its hives. Rows of houses
## keep clear of it, as they do of the stairs. The cable itself stops no kite.
func _hoist(p: Dictionary) -> void:
	var hill := rock.prim("hill")
	var angle: float = p["angle"]
	var o := hill.axis(0.0)
	var way := Vector3(cos(angle), 0.0, sin(angle))
	var foot := Vector3(o.x, 0.0, o.y) + way * float(p["foot"])
	foot.y = rock.ground(foot.x, foot.z, 20.0)
	var head := _on_ledge(hill, int(p["level"]), angle, 0.35)
	_thing("hoist_house", foot, PI * 0.5 - angle, {})
	piece("hoist_head", _kit.at(head, PI * 0.5 - angle))
	var side := Vector3(-way.z, 0.0, way.x)
	var from := foot + Vector3(0.0, 13.0, 0.0)
	var to := head + Vector3(0.0, 7.0, 0.0)
	for i in 21:
		var on := from.lerp(to, i / 20.0)
		_kit.steps_at.append(Vector3(on.x, rock.ground(on.x, on.z, on.y), on.z))
		if i in [6, 11, 16]: # posts
			var ground := _kit.steps_at[-1]
			for q: float in [-1.0, 1.0]:
				_kit.beam(ground + side * q * 3.2 - Vector3.UP * 2.0, on + side * q * 1.7 + Vector3.UP * 0.6, 0.55, SkyKit.WOOD)
			_kit.beam(on - side * 2.6, on + side * 2.6, 0.5, SkyKit.WOOD)
	for q: float in [-1.4, 1.4]:
		_kit.beam(from + side * q, to + side * q, 0.3, Color(0.25, 0.2, 0.2))
	var car := _kit.at(from.lerp(to, float(p["car"])) + side * 1.4, PI * 0.5 - angle)
	_kit.beam(car.origin, car * Vector3(0.0, -2.2, 0.0), 0.3, SkyKit.BRASS)
	_kit.box(car * _kit.at(Vector3(0.0, -7.0, 0.0)), Vector3(5.2, 4.6, 5.2), Color.html("#c3a668"))
	_kit.box(car * _kit.at(Vector3(0.0, -2.5, 0.0)), Vector3(5.8, 0.5, 5.8), SkyKit.COPPER)
	# Its steam comes from the harbour's spring through one long pipe, which is green: nobody scrapes it any more.
	var a := Vector2(p["pipe"][0], p["pipe"][1])
	var b := Vector2(foot.x, foot.z) + Vector2(side.x, side.z) * -7.0
	var bend := wrapf(b.angle() - a.angle(), -PI, PI)
	var line := []
	for i in 19:
		var on := Vector2.from_angle(a.angle() + bend * i / 18.0) * lerpf(a.length(), b.length(), i / 18.0)
		var at := Vector3(on.x, rock.ground(on.x, on.y, 8.0), on.y)
		_kit.rod(at + Vector3.DOWN, at + Vector3.UP * 1.3, 0.5, 0.4, SkyKit.STONE, 6)
		line.append(at + Vector3.UP * 1.5)
		var out_way := Vector3(on.x, 0.0, on.y).normalized() * 3.0
		_kit.steps_at.append(at + out_way)
		_kit.steps_at.append(at - out_way)
	line.append(foot + Vector3(0.0, 3.0, 0.0))
	_kit.pipe(line, 0.38, SkyKit.GREEN_COPPER)


## Shrug's wheel house: one long belt turns a row of potters' wheels, with pots drying beside them.
func _belt(p: Dictionary) -> void:
	var from := Vector3(p["from"][0], 0.0, p["from"][1])
	var to := Vector3(p["to"][0], 0.0, p["to"][1])
	var count := int(p["count"])
	var yaw := atan2(-(to - from).z, (to - from).x)
	var high := -INF
	for i in count + 1:
		var at := from.lerp(to, float(i) / count)
		high = maxf(high, rock.ground(at.x, at.z, 20.0))
		_kit.houses.append(Vector3(at.x, high, at.z))
	var start := Vector3(from.x, high, from.z)
	piece("belt_house", _kit.at(start, yaw))
	var row := _kit.at(start, yaw)
	for i in count:
		var x := (i + 1.6) * from.distance_to(to) / count
		piece("potter_wheel", row * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(x, 1.5, 0.0)))
		_kit.rod(row * Vector3(x, -4.0, 0.0), row * Vector3(x, 1.4, 0.0), 0.6, 0.5, SkyKit.STONE, 7)
		piece("pots", row * _kit.at(Vector3(x, 0.0, 4.4)))
	var end := (count + 0.6) * from.distance_to(to) / count
	for z: float in [-1.6, 1.6]: # the belt runs along both sides of every wheel
		_kit.beam(row * Vector3(0.0, 1.5, z), row * Vector3(end + 1.5, 1.5, z), 0.4, Color(0.36, 0.2, 0.13))


func _props(seed_number: int) -> void:
	for machine: Dictionary in _style.get("machines", []): # first, because houses make room for them
		_kit.r.seed = seed_number
		match machine["type"]:
			"hoist":
				_hoist(machine)
			"belt":
				_belt(machine)
			_:
				_prop(machine)
	for called: String in _place["decks"]:
		_kit.r.seed = seed_number * 1000 + called.hash() % 997
		_deck(_place["decks"][called], _style.get("bells", {}).get(called, {}))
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
		"cliff_stair":
			_cliff_stair(p)
		"bell_row":
			_bell_row(p)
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
			# Not every fire is lit. Chosen by the place, so that nothing else changes with it.
			piece("house_tall" if tall else "house_small", _kit.at(at, turn, scale), fposmod(at.x * 0.618 + at.z * 0.377, 1.0) < float(p.get("steam", 0.4)))
		"tower", "hall":
			_kit.houses.append(at)
			piece(what, _kit.at(at, yaw, size))
		"hive", "crane":
			built(what, _kit.at(at, yaw, size))
		"tree":
			_kit.tree(at, size, _colour(p.get("colour"), Color(0.4, 0.5, 0.25)))
		"fruit": # small, and walled against the wind: soil and tall wood are scarce
			_kit.tree(at, size, _colour(p.get("colour"), Color(0.4, 0.5, 0.25)))
			for i in 5:
				var turn := PI + atan2(SkyKit.WIND.z, SkyKit.WIND.x) + (i - 2) * 0.55
				var stand := at + Vector3(cos(turn), 0.0, sin(turn)) * size * 0.55
				_kit.box(_kit.at(stand + Vector3.DOWN * 0.8, -turn + PI / 2.0), Vector3(size * 0.34, 2.0, 0.6), SkyKit.STONE)
		"stump":
			_kit.rod(at + Vector3.DOWN, at + Vector3.UP * size, size * 0.75, size * 0.6, SkyKit.WOODL, 7)
		"low_wall":
			for i in 5:
				_kit.box(_kit.at(at + Vector3((i - 2) * 2.2, -0.8, 0.12 * (i - 2) * (i - 2)).rotated(Vector3.UP, yaw), yaw - (i - 2) * 0.1), Vector3(2.4, 1.9, 0.7), SkyKit.STONE)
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
		_:
			_kit.houses.append(at)
			piece(what, _kit.at(at, yaw, size))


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
			if absf(at.y - y - hill.at.y) > 3.5 or _kit.near_house(at, p.get("clear", 6.2)) or _kit.near_step(at, p.get("from_steps", 3.4)) or (p["what"] == "house" and _in_lane(at)):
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
		if y < p["y"][0] or y > p["y"][1] or _kit.near_house(at, p.get("clear", 5.0)) or _kit.near_step(at, 4.0) or _near_deck(at, 6.0) or (p["what"] == "house" and _in_lane(at)):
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
		if radius > 5.0 and not _near_deck(at.origin, 2.0) and not _kit.near_step(at.origin, 3.0):
			built("rim_stone", at)


## `bell` may put the harbour's bell elsewhere: {"at": [x, z], "high": m of its frame, "yaw"}.
func _deck(deck: Dictionary, bell: Dictionary) -> void:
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
	# The harbour's winch lifts kites and cargo. Its wheel faces those who come in, well beside their way.
	var near := 1.0 if land_on_left else -1.0
	var foot: Vector3 = ground.call(edge - 17.0 - (0.0 if land_on_left else 6.0), 25.0 * near)
	piece("harbour_winch", _kit.at(Vector3(foot.x, minf(foot.y, at.y - 1.0), foot.z), yaw))
	if bell.is_empty():
		_bell_frame(_kit.at(ground.call(edge - 13.0, -15.0), side.basis.get_euler().y + 0.25), 11.0, _alive)
	else:
		var stand := Vector3(bell["at"][0], 0.0, bell["at"][1])
		stand.y = rock.ground(stand.x, stand.z, at.y + 6.0)
		_kit.houses.append(stand) # houses make room for it
		_bell_frame(_kit.at(stand, bell.get("yaw", side.basis.get_euler().y)), bell.get("high", 11.0), _alive)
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
	_stair(p, 0.0, func(y: float) -> Vector2: return hill.axis(y), func(_turn: float, y: float) -> float: return hill.smooth_r(y))


## A stair cut into the cliff, from a street below the island up to its rim.
func _cliff_stair(p: Dictionary) -> void:
	_stair(p, p["from"], func(_y: float) -> Vector2: return Vector2.ZERO, func(turn: float, y: float) -> float:
		var sum := 0.0
		for i in 5: # the cliff without its small bumps
			var on := rock.edge(turn + (i - 2) * 0.03, y - 0.5, _reach())
			sum += Vector2(on.x, on.z).length()
		return sum / 5.0)


## Steps are STEP high, as people need them. The rest of the climb is in their long sloping treads.
func _stair(p: Dictionary, from: float, middle: Callable, radius_at: Callable) -> void:
	var legs: Array = p["legs"]
	var total := int(p["count"])
	var rise: float = p["climb"] / total
	var angle: float = p["start"]
	var side := -1.0
	var y := from
	var done := 0
	var stone := Color(0.56, 0.49, 0.41)
	for leg in legs.size():
		var count := total - done if leg == legs.size() - 1 else roundi(float(total) / legs.size())
		var wide: float = legs[leg]
		for i in count:
			y += rise
			done += 1
			var turn := angle + side * wide * (i + 0.5) / count
			var middle_at: Vector2 = middle.call(y)
			var bare: float = radius_at.call(turn, y)
			var at := Vector3(middle_at.x + cos(turn) * (bare + 2.2), y, middle_at.y + sin(turn) * (bare + 2.2))
			var tread := _kit.at(at, -turn + PI / 2.0).scaled_local(Vector3(bare * wide / count * 1.06 / 0.5, 1.0, 1.0))
			tread.basis.x.y = -side * maxf(rise - STEP, 0.0) / 0.5
			built("stair_step", tread)
			if i % 4 == 0:
				_kit.steps_at.append(at)
		angle += side * wide
		side = -side
		var o: Vector2 = middle.call(y)
		var r: float = radius_at.call(angle, y) + 0.6
		var landing := _kit.at(Vector3(o.x + cos(angle) * r, y - 8.0, o.y + sin(angle) * r), -angle + PI / 2.0)
		_kit.box(landing, Vector3(6.4, 7.8, 7.4), stone)
		_kit.box(landing * _kit.at(Vector3(0.0, 7.75, 0.0)), Vector3(6.8, 0.35, 7.8), stone.lightened(0.18))


## Bells of falling size on a beam, for a tune.
func _bell_row(p: Dictionary) -> void:
	var from := RockShape.v3(p["from"])
	var to := RockShape.v3(p["to"])
	_kit.beam(from, to, 0.7, SkyKit.WOOD)
	_kit.beam(RockShape.v3(p["stay"]), from.lerp(to, 0.8), 0.25, SkyKit.WOODL)
	for i in int(p["count"]):
		var share := i / (float(p["count"]) - 1.0)
		piece("handle_bell", _kit.at(from.lerp(to, lerpf(0.36, 0.95, share)) + Vector3.DOWN * 0.4, 0.0, lerpf(1.2, 0.7, share)))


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


## True where a house would stand in the way of a kite that comes in to a deck or leaves it straight on.
func _in_lane(at: Vector3) -> bool:
	for called: String in _place["decks"]:
		var deck: Dictionary = _place["decks"][called]
		var off := (at - RockShape.v3(deck["at"])).rotated(Vector3.UP, deg_to_rad(deck.get("yaw", 0.0)))
		var out: float = absf(off.z) - deck["length"] * 0.5
		if absf(off.x) < 24.0 and out < (190.0 if off.z > 0.0 else 100.0) and off.y + 16.0 > maxf(out, 0.0) * 0.12:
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
