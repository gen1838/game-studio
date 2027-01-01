class_name IslandMaker
extends RefCounted
## Shapes one island: its place, size, hills, rocks and decks from flights/map.json, and its character from
## sky/islands/<name>.json (or default.json). Slow, so sky/make/bake.mjs does it once and saves the result.
## The same files always give the same island. Forward is -Z, metres, ground at the map's "centre" is y = 0.

const MAP := "res://flights/map.json"
const STYLE := "res://sky/islands/%s.json"
const BAKED := "res://sky/baked/%s.res"
## Count up when the code of this file, RockShape, RockMesher or SkyKit changes what an island looks like.
const VERSION := 42
## With more triangles than this, an island's plants are a mesh of their own, which ends sooner: two draws more.
const HEAVY := 35_000
## Count up when RockShape, SkyMountain or RockMesher changes: only then is unchanged rock shaped again.
const ROCK_VERSION := 6 # raise VERSION with it
## Height of a step in metres.
const STEP := 0.18
const LIFE := ["washing", "pennant", "person", "cargo", "bell"]

var rock: RockShape
var out := BakedIsland.new()

var _style: Dictionary
var _place: Dictionary
var _kit: SkyKit = SkyKit.new()
var _alive := true
## In an island with "two_states": what only one of them has, by state, while things are placed. See _only().
var _layers: Dictionary[String, Dictionary] = {}
var _layer := ""
## How many of each kind stand already.
var _turns: Dictionary[String, int] = {}
## Makes the things of the new look, see make_soft().
var soft := false
## Where a street lies high over its ground.
var ramps: Array[Vector3] = []
## Tilled earth, where no grass grows: [from the island to its own space, half its size, middle]; none longer than 24 m.
var tilled: Array[Array] = []
var _walks: PackedVector3Array = []
var _floor: Dictionary[Vector2i, PackedVector3Array] = {} # the rock's faces that look up, by squares of FLOOR metres
const FLOOR := 6.0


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
	return JSON.stringify([VERSION, local(place), style_of(id), "" if style_of(id).get("two_states", false) else place.get("state", "")], "", true).md5_text()


## True when the finished island still fits the map, its style and the measures of the things that stand on it.
static func is_fresh(made: BakedIsland, id: String, place: Dictionary) -> bool:
	return made != null and made.key == key(id, place) \
			and made.measures.has_all(made.pieces.keys()) and made.measures.keys().all(func(called: String) -> bool: return made.measures[called] == SkyPieces.measure(called))


## File name of the finished island. A flight may show an island in another state than its usual one: with "two_states" in
## its style both are in one file, otherwise the other state is baked as an island of its own.
static func file(id: String, place: Dictionary) -> String:
	return BAKED % (id + ("-" + str(place["state"]) if place.has("state") and not style_of(id).get("two_states", false) else ""))


static func _list(at: Vector3) -> Array:
	return [snappedf(at.x, 0.01), snappedf(at.y, 0.01), snappedf(at.z, 0.01)]


# Making

func make(id: String, place: Dictionary, quick := false, before: BakedIsland = null) -> BakedIsland:
	_style = style_of(id)
	_place = local(place)
	_alive = (_style.get("state", "alive") if _style.get("two_states", false) else place.get("state", _style.get("state", "alive"))) != "closed"
	out.key = key(id, place)
	var plan := {"shape": _shape(), "limewash": _style.get("limewash", []), "grass_above": _style.get("grass_above", -4.0), "spots": _style.get("spots", []), "painted": _style.get("painted", []), "damp": _style.get("damp", 0.0)}
	if _style.has("bare_walls"):
		plan["bare_walls"] = _style["bare_walls"]
	if _style.has("turf"):
		plan["turf"] = [_style["turf"], 2]
	rock = RockShape.new(plan)
	out.rock_key = JSON.stringify([ROCK_VERSION, plan, _style.get("cell"), _style.get("triangles"), _place["radius"], _place["depth"], quick], "", true).md5_text()
	if before != null and before.rock_key == out.rock_key:
		out.near_rock = before.near_rock
		out.far_rock = before.far_rock
		out.land = before.land
	else:
		_shape_rock(quick)
	_place_things()
	if not quick and not soft:
		out.brow = _slices(out.near_rock.get_aabb())
	return out


## Level slices through the rock, from a little below the lowest thing that stands on it upwards, for SkyBrow.
const SLICE := 3.0
const APART := 4.0
## Every square of a slice lies at least so many metres inside the rock.
const INSIDE := 0.5

func _slices(room: AABB) -> Dictionary:
	var low := room.end.y
	for called: String in out.pieces:
		for at: Transform3D in out.pieces[called]:
			low = minf(low, at.origin.y - APART)
	low = maxf(low, room.position.y)
	var wide := ceili(room.size.x / SLICE)
	var deep := ceili(room.size.z / SLICE)
	var high := maxi(0, ceili((room.end.y - low) / APART))
	var full: PackedByteArray = []
	for k in high:
		var inside: PackedByteArray = []
		for j in deep + 1:
			for i in wide + 1:
				inside.append(int(rock.sdf(Vector3(room.position.x + i * SLICE, low + k * APART, room.position.z + j * SLICE)) < -INSIDE))
		for j in deep:
			for i in wide:
				var at := j * (wide + 1) + i
				full.append(inside[at] & inside[at + 1] & inside[at + wide + 1] & inside[at + wide + 2])
	return {"from": Vector3(room.position.x, low, room.position.z), "cell": SLICE, "apart": APART, "wide": wide, "deep": deep, "high": high, "full": full}


func _shape_rock(quick: bool) -> void:
	var from := Vector3.INF
	var to := -Vector3.INF
	for box: AABB in _bounds():
		from = from.min(box.position)
		to = to.max(box.end)
	var wide := maxf(to.x - from.x, to.z - from.z)
	var cell: float = _style.get("cell", clampf(wide / 105.0, 1.3, 2.7)) * (2.0 if quick else 1.0)
	var light: Array = _style.get("triangles", []) # near and far: cut with sharp edges, then made lighter
	var mesher := RockMesher.new()
	mesher.sharp = not light.is_empty() and not quick
	out.near_rock = mesher.build(rock.sdf, rock.tint, from, to, cell)
	if mesher.sharp:
		var full := out.near_rock
		out.near_rock = RockMesher.lighter(full, light[0])
		out.far_rock = RockMesher.lighter(full, light[1])
	else:
		out.far_rock = out.near_rock if quick else RockMesher.new().build(rock.sdf, rock.tint, from, to, cell * 2.2)
	if _style.has("bare_walls") and not quick:
		out.near_rock = RockMesher.bare_walls(out.near_rock, _style["bare_walls"])
		out.far_rock = RockMesher.bare_walls(out.far_rock, _style["bare_walls"])
	if _style.has("turf") and not quick: # [least m2, from this height]
		out.near_rock = RockMesher.only_turf(out.near_rock, _style["turf"][0], _style["turf"][1])
		out.far_rock = RockMesher.only_turf(out.far_rock, _style["turf"][0], _style["turf"][1])
	out.land = ConcavePolygonShape3D.new()
	out.land.backface_collision = true
	out.land.set_faces(out.near_rock.get_faces())


func _place_things() -> void:
	_props(int(_style.get("seed", 1)))
	for streak: Array in _style.get("streaks", []): # drawn water marks: [x, y, z, m long, half its width, colour]
		if not soft or streak.size() > 5: # the new look paints damp in its shader, but knows no dye
			_streak(RockShape.v3(streak), streak[3], streak[4], Color.html(streak[5] if streak.size() > 5 else _style["colours"]["rock_b"]).darkened(0.0 if streak.size() > 5 else 0.24))
	if _style.has("turf"):
		_turf_edge()
	if _style.has("masonry"):
		_masonry(_style["masonry"])
	for last: Dictionary in _style.get("last", []): # what grows beside walls and paths
		if soft and last["type"] in ["lip", "tufts"]: # drawn blades; the new look has real grass
			continue
		_kit.r.seed = 5
		_prop(last)
	var plants := SkyKit.Bag.new()
	for called: String in out.pieces:
		if soft and called in SOFT_PLANTS: # they are models there
			continue
		if SkyPieces.grown(called):
			_grow(called, out.pieces[called], plants if called in SOFT_PLANTS else _kit.s) # a deck and the pale rim are seen from as far as the island
		out.measures[called] = SkyPieces.measure(called)
	out.plants = null
	if plants.v.size() / 3 > HEAVY:
		out.plants = plants.mesh()
	else:
		_kit.s.v.append_array(plants.v)
		_kit.s.n.append_array(plants.n)
		_kit.s.c.append_array(plants.c)
	out.things = _kit.s.mesh() if _kit.s.v.size() > 0 else null
	out.cloth = _kit.c.mesh() if _kit.c.v.size() > 0 else null
	for state in _layers:
		var layer := _layers[state]
		for called: String in layer["pieces"]:
			if SkyPieces.grown(called) and not (soft and called in SOFT_PLANTS):
				_grow(called, layer["pieces"][called], layer["s"])
			out.measures[called] = SkyPieces.measure(called)
		out.loose[state] = {"things": layer["s"].mesh() if layer["s"].v.size() > 0 else null, "cloth": layer["c"].mesh() if layer["c"].v.size() > 0 else null}
		if not soft:
			out.loose[state].merge({"pieces": layer["pieces"], "solids": layer["solids"], "vents": layer["vents"]})


## Places what only one state of the island has, "alive" or "closed". With "two_states" both are placed, each in its own
## layer, so that a flight can choose without another bake; otherwise only that of the state that is made.
func _only(state: String, place: Callable) -> void:
	if not _style.get("two_states", false):
		if _alive == (state == "alive"):
			place.call()
		return
	if _layer != "":
		if _layer == state:
			place.call()
		return
	_apart(state, place)


## Places something in a layer of its own, which a flight shows or not. See BakedIsland.loose.
func _apart(state: String, place: Callable) -> void:
	if not _layers.has(state):
		var empty: SkyKit = SkySoftKit.new() if soft else SkyKit.new()
		_layers[state] = {"s": empty.s, "c": empty.c, "pieces": {}, "solids": [], "vents": []}
	var layer := _layers[state]
	var both := [_kit.s, _kit.c, out.pieces, out.solids, out.vents]
	_layer = state
	_kit.s = layer["s"]
	_kit.c = layer["c"]
	out.pieces = layer["pieces"]
	out.solids = layer["solids"]
	out.vents = layer["vents"]
	place.call()
	_layer = ""
	_kit.s = both[0]
	_kit.c = both[1]
	out.pieces = both[2]
	out.solids = both[3]
	out.vents = both[4]


## See SkyPieces.grown().
func _grow(called: String, places: Array, into: SkyKit.Bag) -> void:
	var colour: Dictionary = _style["colours"]
	var arrays := SkyPieces.stand_in(called, {"wall": Color.html(colour["wall"]), "roof": Color.html(colour["roof"]), "trim": Color.html(colour["trim"])}, _alive).surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var ways: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var tint := Color.WHITE
	var plant: bool = SkyPieces.about(called).get("ink", false) and called != "rim_stone"
	if called == "deck" and _style.has("deck_wear"):
		for at: Transform3D in places:
			_worn_deck(points, ways, colours, at, _style["deck_wear"], into)
		return
	if called == "rim_stone":
		tint = Color.html(_style["colours"]["rim"]) if _style.get("colours", {}).has("rim") else SkyKit.LIME
	for k in places.size():
		var at: Transform3D = places[k]
		var turn := at.basis.orthonormalized()
		var tone := tint * (0.965 + 0.05 * fposmod(k * 0.618, 1.0) if SkyPieces.about(called).get("ink", false) else 1.0) # no two quite alike
		for i in points.size():
			if plant and maxf(points[i - i % 3].y, maxf(points[i - i % 3 + 1].y, points[i - i % 3 + 2].y)) < -0.1:
				continue # under the ground
			into.v.append(at * points[i])
			into.n.append(turn * ways[i])
			into.c.append(Color(colours[i].r * tone.r, colours[i].g * tone.g, colours[i].b * tone.b, 0.75 if plant else colours[i].a))


## A harbour's deck as its weather has left it: all of it is wood, so no moss grows on it, and what blows about on the
## island lies along its edges, where no kite sweeps it away. "deck_wear": {"boards": the colour they have turned to,
## "lies": colour of what lies at the edge, "reach": m it comes in at most, "spots": colour of old marks, "many": 0 to 1}
func _worn_deck(points: PackedVector3Array, ways: PackedVector3Array, colours: PackedColorArray, at: Transform3D, wear: Dictionary, into: SkyKit.Bag) -> void:
	var size := at.basis.get_scale()
	var turn := at.basis.orthonormalized()
	var boards := Color.html(wear["boards"])
	var lies := Color.html(wear["lies"])
	var spots := Color.html(wear.get("spots", wear["boards"]))
	var reach: float = wear["reach"]
	var noise := FastNoiseLite.new() # not the island's dice: nothing else changes with it
	noise.seed = int(_style.get("seed", 1))
	noise.frequency = 0.16
	var first := into.v.size()
	var here := func(p: Vector3, base: Color) -> Color:
		var limed := base.s < 0.2
		var on := base if limed else base.lerp(boards, 0.6)
		var x := p.x * size.x
		var z := p.z * size.z
		var many := 0.5 + 0.5 * noise.get_noise_2d(x * 0.8 + 300.0, z * 0.8)
		on = on.lerp(spots, smoothstep(1.0 - float(wear.get("many", 0.0)), 1.1 - float(wear.get("many", 0.0)), many) * (0.35 if limed else 0.6))
		var inside := minf(15.0 * size.x - absf(x), 30.0 * size.z - absf(z)) if p.x > -15.45 else 3.5 * size.z - absf(z - 4.0 * size.z)
		var line := reach * clampf(0.5 + 0.9 * noise.get_noise_2d(x, z), 0.0, 1.0) # how far it comes in here
		return on.lerp(lies, 0.94 * smoothstep(line, line - 0.45 * reach, inside))
	for i in range(0, points.size(), 3):
		var three: Array[Vector3] = [points[i], points[i + 1], points[i + 2]]
		var up := (ways[i] + ways[i + 1] + ways[i + 2]).y > 2.4
		if not up or (points[i].y < -0.1 and points[i].x > -15.45): # sides, joists
			for k in 3:
				into.v.append(at * three[k])
				into.n.append(turn * ways[i + k])
				into.c.append(colours[i + k] if colours[i + k].s < 0.2 else colours[i + k].lerp(boards, 0.6))
			continue
		var open: Array = [three]
		while not open.is_empty(): # small enough for an edge that runs in and out
			var one: Array = open.pop_back()
			var far := 0
			for k in 3:
				if ((one[k] - one[(k + 1) % 3]) * size).length() > ((one[far] - one[(far + 1) % 3]) * size).length():
					far = k
			var a: Vector3 = one[far]
			var b: Vector3 = one[(far + 1) % 3]
			var c: Vector3 = one[(far + 2) % 3]
			if ((a - b) * size).length() > 1.9:
				var half := (a + b) * 0.5
				open.append([a, half, c])
				open.append([half, b, c])
				continue
			for p: Vector3 in [a, b, c]:
				into.v.append(at * p)
				into.n.append(turn * ways[i])
				into.c.append(here.call(p, colours[i]))
	if into is SkySoftKit.SoftBag:
		(into as SkySoftKit.SoftBag).wood.append_array([first, into.v.size()])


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
	for one: Dictionary in ([] if _style.get("own_rocks", false) else _place["rocks"]): # "own_rocks": its "extra" fills their boxes instead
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
	if steam and about.has("vents"):
		_only("alive", func() -> void:
			for vent: Array in about["vents"]:
				out.vents.append([at * RockShape.v3(vent), float(vent[3]) * size.x, vent[4] if vent.size() > 4 else "chimney"]))
	for part: Dictionary in about.get("parts", []):
		var on := _kit.at(RockShape.v3(part["at"]), part.get("yaw", 0.0), part.get("size", 1.0))
		var put := func() -> void:
			piece(part["what"], at * (on * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO) if part.get("lay", false) else on), steam)
		if part.get("alive_only", false):
			_only("alive", put)
		else:
			put.call()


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
	var from := foot - way * 9.25 + Vector3(0.0, 8.45, 0.0)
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
	piece("hoist_car", _kit.at(from.lerp(to, float(p["car"])) + side * 1.4, PI * 0.5 - angle))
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
	line.append(foot - side * 7.2 + Vector3(0.0, 1.5, 0.0))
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
		piece("potter_wheel", row * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(x, 0.6, 0.0)))
		_kit.rod(row * Vector3(x, -4.0, 0.0), row * Vector3(x, 0.5, 0.0), 0.6, 0.5, SkyKit.STONE, 7)
		piece("pots", row * _kit.at(Vector3(x, 0.0, 4.4)))
	var end := (count + 0.6) * from.distance_to(to) / count
	for z: float in [-1.4, 1.4]: # the belt runs along both sides of every wheel
		_kit.beam(row * Vector3(1.6, 0.6, z), row * Vector3(end + 1.5, 0.6, z), 0.4, Color(0.36, 0.2, 0.13))


func _props(seed_number: int) -> void:
	for lane: Array in _style.get("keep_clear", []): # [middle x, z, heading in degrees, m long, m wide]: nobody builds in a way out
		var way := Vector2.from_angle(deg_to_rad(float(lane[2]) - 90.0))
		for i in ceili(lane[3] / 6.0) + 1:
			for side: float in [-0.3, 0.0, 0.3]:
				var on: Vector2 = Vector2(lane[0], lane[1]) + way * (i * 6.0 - lane[3] * 0.5) + way.orthogonal() * side * float(lane[4])
				_kit.houses.append(Vector3(on.x, 0.0, on.y))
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
		if not _place["decks"][called].get("harbour", _place["decks"][called]["length"] >= 50.0): # a household's own, with no harbour behind it
			_small_deck(_place["decks"][called], _style.get("decks", {}).get(called, "planks"))
			continue
		_deck(_place["decks"][called], _style.get("bells", {}).get(called, {}))
	var index := 0
	for prop: Dictionary in _style.get("props", []):
		index += 1
		_kit.r.seed = seed_number * 1000 + index # one prop never disturbs another
		if prop["type"] in LIFE or prop.get("what", "") in LIFE or prop.get("alive_only", false):
			_only("alive", _prop.bind(prop))
		elif prop.get("closed_only", false):
			_only("closed", _prop.bind(prop))
		else:
			_prop(prop)


## With "light_mirror" the first look, which only the mirror's small picture still shows, does without what is too small to be seen there:
## loose stones, drawn blades of turf, dry walls of a metre and the tips of roots.
func _too_small(what: String) -> bool:
	return not soft and _style.get("light_mirror", false) and what in ["scree", "lip", "wall", "root tip"]


func _prop(p: Dictionary) -> void:
	if _too_small(p["type"]):
		return
	if p.has("loose") and _layer == "":
		_apart(p["loose"], _prop.bind(p))
		return
	if SkyPlaceThings.make(self, p): # what only one island has
		return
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
		"stairway":
			SkyQuay.stairway(self, p)
		"stack":
			SkyQuay.stack(self, p)
		"mast":
			SkyQuay.mast(self, p)
		"one":
			_thing(p["what"], _spot(p), p.get("yaw", 0.0), p)
		"hanging":
			for i in int(p["count"]):
				var angle := _kit.r.randf() * TAU
				var edge := rock.edge(angle, _kit.r.randf_range(p["y"][0], p["y"][1]), _reach())
				var away := Vector3(cos(angle), 0.0, sin(angle))
				if Vector2(edge.x, edge.z).length() > 5.0 and not _in_passage(edge, 7.0):
					_kit.creeper(edge + away * 0.5, away, _span(p["size"], 8.0), _colour(p.get("colour"), Color(0.3, 0.42, 0.22)))
		"rim":
			_rim(p)
		"main_house": # with its yard, which needs room of its own
			var at := _spot(p)
			at.y = _drawn_ground(at)
			for i in 6:
				_kit.houses.append(at + Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 6.0) * 6.0)
			_thing(p["what"], at, p.get("yaw", 0.0), p)
			if p.get("lit_when_closed", false): # somebody stayed
				_only("closed", func() -> void:
					for vent: Array in SkyPieces.about(p["what"]).get("vents", []):
						out.vents.append([_kit.at(at, p.get("yaw", 0.0), p.get("size", 1.0)) * RockShape.v3(vent), float(vent[3]) * float(p.get("size", 1.0)), vent[4] if vent.size() > 4 else "chimney"]))
			if p.has("earth"):
				_trodden(_kit.at(at, p.get("yaw", 0.0)), p["earth"])
		"street":
			_street(p)
		"field":
			_field(p)
		"clay_pit":
			_clay_pit(p)
		"rope_bridge":
			_rope_bridge(p)
		"pen": # a dry wall round goats, open where `yaw` looks
			var at := _spot(p)
			var stones := ceili(TAU * float(p["size"]) / 2.2)
			for i in stones:
				var turn := TAU * i / stones
				if absf(angle_difference(turn, p.get("yaw", 0.0))) * float(p["size"]) < 2.4:
					continue
				var on := at + Vector3(cos(turn), 0.0, sin(turn)) * float(p["size"])
				on.y = _drawn_ground(on) - 0.5
				_kit.houses.append(on)
				_kit.box(_kit.at(on, -turn + PI / 2.0), Vector3(2.35, 1.6 + _kit.r.randf_range(-0.15, 0.2), 0.8), Color.html(p["colour"]).lightened(_kit.r.randf_range(0.0, 0.14)), 0.95, 0.06)
		"wayside":
			_wayside(p)
		"vats":
			_vats(p)
		"slates":
			_slates(p)
		"boiler_square":
			_boiler_square(_kit.at(_spot(p), p.get("yaw", 0.0)), p["size"])
		"earth":
			_patch(_kit.at(_spot(p), p.get("yaw", 0.0)), p["size"][0], p["size"][1], Color.html(p["colour"]), p.get("lift", 0.12), int(p.get("rays", 48)))
		"path":
			_path(p["through"].map(func(on: Array) -> Vector2: return RockShape.v2(on)), p.get("wide", 2.2), 6.0)
		"cellars":
			_cellars(p)
		"scree":
			_scree(p)
		"watchers":
			SkyWatchers.make(self, p)
		"homes":
			_homes(p)
		"tiles_drying":
			_tiles_drying(p)
		"gutter":
			_gutter(p)
		"cistern":
			_cistern(_spot(p), p["size"])
		"spring": # the vent in its cleft
			var at := _spot(p)
			_kit.houses.append(at)
			_only("alive", func() -> void: out.vents.append([at, float(p["size"]), "pipe"]))
		"roots":
			for i in int(p["count"]):
				_root(_kit.r.randf() * TAU, _kit.r.randf_range(p["y"][0], p["y"][1]), _span(p["size"], 6.0))
		"lip":
			_lip(p)
		"tufts": # they grow where nobody walks and no goat reaches: beside paths and walls
			for i in range(0, _walks.size(), int(p.get("every", 3))):
				var from := _walks[i] + Vector3(_kit.r.randf_range(-2.4, 2.4), 0.0, _kit.r.randf_range(-2.4, 2.4))
				var y := rock.ground(from.x, from.z, from.y + 1.5)
				if absf(y - from.y) < 0.5:
					_kit.tuft(Vector3(from.x, y - 0.05, from.z), _span(p["size"], 0.9), _colour(p.get("colour"), Color(0.5, 0.57, 0.31)))
		"bell", "frame": # a frame stands there also when its bell is gone
			_bell_frame(_kit.at(_spot(p), p.get("yaw", 0.0)), p["size"])
		"washing":
			var a := RockShape.v3(p["a"])
			var b := RockShape.v3(p["b"])
			var posts := Vector2(a.y - rock.ground(a.x, a.z, a.y), b.y - rock.ground(b.x, b.z, b.y)) + Vector2.ONE * 0.5
			_kit.washing(a, b, p["colours"].map(func(c: String) -> Color: return Color.html(c)), p.get("size", 1.8), posts if maxf(posts.x, posts.y) < 14.0 else Vector2(5.0, 5.0))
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
	for moved: Dictionary in _style.get("moved", []) if what == "house" else []: # out from under a deck, say; its row keeps its dice
		if Vector2(at.x - moved["from"][0], at.z - moved["from"][1]).length() < 2.5:
			at = Vector3(moved["to"][0], 0.0, moved["to"][1])
			at.y = rock.ground(at.x, at.z, moved.get("below", 12.0))
			yaw = moved.get("yaw", yaw)
			if moved.has("lift"):
				p = p.merged({"lift": moved["lift"]}, true)
			break
	var size := _span(p.get("size"), 1.0)
	match what:
		"house":
			_kit.houses.append(at)
			var tall := _kit.r.randf() < float(p.get("tall", 0.45))
			var turn := yaw + (_kit.r.randf_range(-0.12, 0.12) if p.get("crooked", true) else 0.0)
			var scale := _kit.r.randf_range(0.92, 1.14) * size
			scale = p.get("scale", scale)
			# Not every fire is lit. Chosen by the place, so that nothing else changes with it.
			var kind := "house_tall" if tall else "house_small"
			var own: Array = _style.get("houses", {}).get(kind, [])
			if not own.is_empty(): # the island's own houses in turn, so that no two neighbours are alike
				_turns[kind] = _turns.get(kind, -1) + 1
				kind = own[_turns[kind] % own.size()]
			var stands := _settled(kind, _kit.at(at, turn, scale), 1.5, p.get("lift", 0.0))
			piece(kind, stands, fposmod(at.x * 0.618 + at.z * 0.377, 1.0) < float(p.get("steam", 0.4)))
			_beside(kind, stands)
		"tower", "hall", "shrug_kiln":
			_kit.houses.append(at)
			piece(what, _kit.at(at, yaw, size))
			if p.get("fire", false):
				piece(what + "_fire", _kit.at(at, yaw, size))
		"hive", "crane":
			built(what, _kit.at(at, yaw, size))
		"tree":
			built("tree", _kit.at(at, _kit.r.randf_range(-0.25, 0.25), size))
		"fruit": # small, and walled against the wind: soil and tall wood are scarce
			var torn := rock.prim("gorge")
			if torn and torn.gorge.broken(at): # nobody plants on what has fallen
				_kit.r.randf()
				return
			built("tree", _kit.at(at, _kit.r.randf_range(-0.25, 0.25), size))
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
			var colour := _colour(p.get("colour"), Color(0.4, 0.5, 0.25))
			built("heather" if colour.b > colour.g else "bush", _kit.at(at, _kit.r.randf() * TAU, size))
		"pumpkin": # sunk a little, as the ground is seldom level
			piece("shrug_pumpkin", _kit.at(at + Vector3.DOWN * size * 0.04, yaw, size))
		"tuft":
			_kit.tuft(at, size, _colour(p.get("colour"), Color(0.6, 0.6, 0.3)))
		"goat":
			_goat(at, yaw, size)
		"pennant":
			piece("wind_flag", _kit.at(at, -0.245, size / 13.0))
		"person":
			_kit.person(at, yaw, _colour(p.get("colour"), Color(0.3, 0.4, 0.5)), p.get("wave", false))
		_:
			_kit.houses.append(at)
			var stands := _settled(what, _kit.at(at, yaw, size))
			stands.origin.y += float(p.get("lift", 0.0)) # its flagstones lie higher than the bare ground
			piece(what, stands)


## A house stands as high as the ground, as drawn, before its first door: "door" in pieces.json, a list of
## [x, z of the sill's front, half its width, yaw]. Where the ground falls away from a door, stone steps lead down.
const SILL := 0.05
const TREAD := 0.34

func _settled(house: String, at: Transform3D, most := 1.5, lift := 0.0) -> Transform3D: # `most`: metres it may go down; `lift`: trodden earth lies so much over the bare ground
	var doors: Array = SkyPieces.about(house).get("door", [])
	if doors.is_empty():
		return at
	var high := -INF
	for side: float in [-0.8, 0.0, 0.8]:
		for ahead: float in [0.15, 0.6]:
			high = maxf(high, _drawn_ground(at * _before(doors[0], side, ahead)))
	at.origin.y = clampf(high, at.origin.y - most, at.origin.y + 0.8) + lift
	if soft:
		var dice := _kit.r.state # the first look knows no steps and must go on with the same dice
		for door: Array in doors:
			_door_steps(at, door)
		_kit.r.state = dice
	return at


static func _before(door: Array, side: float, ahead: float) -> Vector3:
	return Vector3(door[0], 0.0, door[1]) + Vector3(side * door[2], 0.0, ahead).rotated(Vector3.UP, door[3])


func _door_steps(at: Transform3D, door: Array) -> void:
	var out_way := at * Transform3D(Basis(Vector3.UP, door[3]), Vector3.ZERO)
	var sill := (at * Vector3(0.0, SILL, 0.0)).y
	for i in 12:
		var top := sill - 0.17 * (i + 1)
		var middle := at * _before(door, 0.0, TREAD * (i + 0.5))
		var low := INF
		for side: float in [-1.0, 0.0, 1.0]:
			for ahead: float in [1.2, 1.8]:
				low = minf(low, _drawn_ground(at * _before(door, side, TREAD * (i + ahead))))
		if low > top + 0.17 - 0.1: # from here one steps onto the ground
			return
		_kit.box(Transform3D(out_way.basis.orthonormalized(), Vector3(middle.x, minf(low, top) - 0.4, middle.z)), Vector3((float(door[2]) * 2.0 + 0.5) * at.basis.get_scale().x, top - minf(low, top) + 0.4, TREAD * 1.1), SkyKit.STONE)


## A goat on its ledge looks over the edge, one on level ground grazes, and any other stands with one foot raised.
func _goat(at: Vector3, yaw: float, size: float) -> void:
	at.y = _drawn_ground(at)
	if at.y > 8.0:
		for i in 16:
			var ahead := Vector3(0.0, 0.0, 1.0).rotated(Vector3.UP, TAU * i / 16.0)
			for step in 7:
				var on := at + ahead * step * 0.5
				if absf(_drawn_ground(on) - at.y) > 0.25 + step * 0.1:
					break
				var over := on + ahead * 0.5
				var below := _drawn_ground(over)
				if below < at.y - 1.5 or (below == over.y and not _floor.is_empty() and rock.sdf(over + Vector3.DOWN * 1.5) > 0.0):
					var stand := on - ahead * 0.45 * size
					stand.y = _drawn_ground(stand)
					if absf(stand.y - at.y) < 0.6:
						piece("goat_ledge", _kit.at(stand + Vector3.DOWN * 0.02, TAU * i / 16.0, size))
						return
					break
	var level := true
	for off: float in [-0.8, 0.8, 1.4]:
		var on := at + Vector3(0.0, 0.0, off * size).rotated(Vector3.UP, yaw)
		level = level and absf(_drawn_ground(on) - at.y) < 0.14
	piece("goat_graze" if level and _kit.r.randf() < 0.6 else "goat_stand", _kit.at(at + Vector3.DOWN * 0.02, yaw, size))


## What people keep beside their door, where the ground is level enough for it.
func _beside(house: String, at: Transform3D) -> void:
	var beside: Dictionary = SkyPieces.about(house).get("beside", {})
	if beside.is_empty():
		return
	var own := at * _kit.at(Vector3(beside["at"][0], 0.0, beside["at"][1]), beside["yaw"])
	var low := INF
	var high := -INF
	for on: Vector3 in [own * Vector3(-1.1, 0.0, 0.9), own * Vector3(1.1, 0.0, 0.9), own * Vector3(-1.1, 0.0, 0.1), own * Vector3(1.1, 0.0, 0.1)]:
		var y := rock.ground(on.x, on.z, at.origin.y + 2.0)
		low = minf(low, y)
		high = maxf(high, y)
	if high - low > 0.35 or absf(low - at.origin.y) > 0.9:
		return
	_turns[house] = _turns.get(house, -1) + 1
	own.origin.y = low
	piece(beside["what"][_turns[house] % beside["what"].size()], own.orthonormalized())


## Houses, hives or vines in broken rows on the ledges of the first hill, clear of steps and houses.
func _rows(p: Dictionary) -> void:
	var hill := rock.prims_of("hill")[int(p.get("hill", 0))]
	for level: float in p["levels"]:
		var radius := hill.smooth_r(hill.lv[int(level)])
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
			if hill.cliffs and p["what"] == "house" and level > 0.0: # its back stands against the rock, its front clear of the edge
				var room := hill.reach(angle, hill.floor_at(int(level), angle)) - _wall_at(hill, int(level), angle)
				if is_nan(room) or room < 7.4:
					continue
				var o := hill.axis(at.y)
				var out_by := _wall_at(hill, int(level), angle) + 3.9
				at = Vector3(o.x + cos(angle) * out_by, at.y, o.y + sin(angle) * out_by)
				at.y = rock.ground(at.x, at.z, at.y + 3.0)
			if absf(at.y - hill.floor_at(int(level), angle) - hill.at.y) > (1.0 if hill.cliffs else 3.5) or is_nan(at.y) or (hill.cliffs and hill.cliffs.bare(angle) > 0.0) or _kit.near_house(at, p.get("clear", 6.2)) or _kit.near_step(at, p.get("from_steps", 3.4)) or (p["what"] == "house" and _in_lane(at)):
				continue
			if hill.cliffs and p["what"] == "house" and level > 0.0 and not _stands(at, -angle + PI / 2.0):
				continue
			_thing(p["what"], at, -angle + PI / 2.0, p)


## Whether all four corners of a house have ground: nobody builds over the edge of a terrace.
func _stands(at: Vector3, yaw: float, deep := 0.8, size := 1.0) -> bool:
	var x := _kit.at(at, yaw, size)
	for corner: Vector3 in [Vector3(3.4, 0.0, 3.4), Vector3(-3.4, 0.0, 3.4), Vector3(3.4, 0.0, -2.6), Vector3(-3.4, 0.0, -2.6)]:
		var on := x * corner
		if rock.ground(on.x, on.z, at.y + 3.0) < at.y - deep:
			return false
	return true


func _scatter(p: Dictionary) -> void:
	var made := 0
	var left := 0
	var tries := 0
	var last := Vector3.ZERO
	var near: float = p.get("near", 15.0)
	for i in int(p["count"]) * (600 if p.get("yard", false) else 200 if p["what"] == "house" else 60 if p.has("group") else 14):
		if made >= p["count"]:
			break
		var x := _kit.r.randf_range(p["x"][0], p["x"][1])
		var z := _kit.r.randf_range(p["z"][0], p["z"][1])
		if left > 0 and tries < 40: # neighbours build close together
			tries += 1
			x = last.x + _kit.r.randf_range(-near, near)
			z = last.z + _kit.r.randf_range(-near, near)
			if x < p["x"][0] or x > p["x"][1] or z < p["z"][0] or z > p["z"][1]:
				continue
		elif left > 0:
			left = 0
		var y := rock.ground(x, z, p["y"][1] + 4.0)
		var at := Vector3(x, y, z)
		if y < p["y"][0] or y > p["y"][1] or _kit.near_house(at, p.get("apart", 30.0) if p.has("group") and left == 0 and made > 0 else p.get("clear", 5.0)) or _kit.near_step(at, 4.0) or _near_deck(at, 6.0) or (p["what"] == "house" and _in_lane(at)):
			continue
		var slope := absf(rock.ground(x + 1.5, z, y + 4.0) - y) + absf(rock.ground(x, z + 1.5, y + 4.0) - y)
		if slope > p.get("slope", 2.0):
			continue
		var yaw: float = p.get("yaw", _kit.r.randf_range(-0.4, 0.4) if p["what"] == "house" else _kit.r.randf() * TAU)
		if p.has("face"): # its back to the wall, its door towards the middle
			yaw = atan2(p["face"][0] - x, p["face"][1] - z)
		if p["what"] == "house" and not _stands(at, yaw, p.get("deep", 0.8), 1.2): # a house may be a little larger and stand a little askew
			continue
		if p.get("yard", false): # the door looks to the middle or, where the ground falls away there, to a side with room to walk out
			var its := _with_way_out(at, yaw, p)
			if its.is_empty():
				continue
			_thing(p["what"], at, its["yaw"], its)
		else:
			_thing(p["what"], at, yaw, p)
		if p.has("earth") and not _style.get("moved", []).any(func(one: Dictionary) -> bool: # no trodden earth where the house has gone elsewhere
				return Vector2(at.x - one["from"][0], at.z - one["from"][1]).length() < 2.5 and Vector2(one["to"][0] - one["from"][0], one["to"][1] - one["from"][1]).length() > 6.0):
			_patch(_kit.at(at, yaw), 5.0, 6.0, Color.html(p["earth"]), 0.12, 20)
		made += 1
		tries = 0
		last = at
		left = left - 1 if left > 0 else int(p.get("group", 1)) - 1


## The house that comes next in a row of scattered ones, tall or low, turned so that one can walk out of its door: `p` with
## "tall" and "yaw" for this one. Empty where no house can stand so.
func _with_way_out(at: Vector3, yaw: float, p: Dictionary) -> Dictionary:
	var tall := _kit.r.randf() < float(p.get("tall", 0.45))
	var scale := _kit.r.randf_range(0.92, 1.12)
	for turn: float in [0.0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2, 1.6, -1.6, 2.1, -2.1]:
		if not _stands(at, yaw + turn, p.get("deep", 0.8), 1.2):
			continue
		for high: bool in [tall, not tall]:
			var kind := "house_tall" if high else "house_small"
			var own: Array = _style.get("houses", {}).get(kind, [])
			if not own.is_empty():
				kind = own[(_turns.get(kind, -1) + 1) % own.size()]
			var x := _kit.at(at, yaw + turn, scale)
			x.origin.y = SkyPlaceThings._at_its_door(self, kind, x).origin.y
			if x.origin.y > at.y - 1.4 and x.origin.y < at.y + 0.75 and SkyPlaceThings._has_yard(self, kind, x): # as far as _settled() goes
				var its := p.duplicate()
				its.merge({"tall": 1.0 if high else 0.0, "yaw": yaw + turn, "crooked": false, "scale": scale, "lift": 0.12}, true)
				return its
	return {}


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
	_deck_struts(x.orthonormalized(), size)
	for z: float in [-30.0, -10.2, 10.2, 30.0]:
		built("deck_lantern", x.orthonormalized() * _kit.at(Vector3(-0.51 * size.x, 0.0, z * size.z / 60.0)))
	var side := x.orthonormalized()
	var edge := -size.x * 0.5
	var ground := func(px: float, pz: float) -> Vector3:
		var p := side * Vector3(px, 0.0, pz)
		return Vector3(p.x, rock.ground(p.x, p.z, at.y + 6.0), p.z)
	# The harbour's winch lifts kites and cargo. Its wheel faces those who come in, well beside their way.
	var near := 1.0 if land_on_left else -1.0
	var foot: Vector3 = ground.call(edge - 17.0 - (0.0 if land_on_left else 6.0), 25.0 * near)
	piece(_style.get("winch", "harbour_winch"), _kit.at(Vector3(foot.x, minf(foot.y, at.y - 1.0), foot.z), yaw))
	if bell.is_empty():
		_bell_frame(_kit.at(ground.call(edge - 13.0, -15.0), side.basis.get_euler().y + 0.25), 11.0)
	else:
		var stand := Vector3(bell["at"][0], 0.0, bell["at"][1])
		stand.y = rock.ground(stand.x, stand.z, at.y + 6.0)
		_kit.houses.append(stand) # houses make room for it
		_bell_frame(_kit.at(stand, bell.get("yaw", side.basis.get_euler().y)), bell.get("high", 11.0))
	_only("alive", func() -> void:
		built("crane", _kit.at(ground.call(edge - 9.0, 17.0), side.basis.get_euler().y + 1.2, 1.1))
		_kit.cargo(ground.call(edge - 13.0, 13.0))
		_kit.person(ground.call(edge - 9.0, 4.0), side.basis.get_euler().y + PI / 2.0, Color(0.72, 0.28, 0.2), true)
		_kit.person(ground.call(edge - 10.5, 1.0), side.basis.get_euler().y + PI / 2.0, Color(0.2, 0.35, 0.5)))


## A household's landing place, made by its people from what they had: "stone", a paved terrace that ends in planks;
## "planks", odd boards on beams; "balcony", short boards with a rail towards the hill; "roof", the flat top of a
## shed with straw along its eaves. Where rock is near it stands on it, elsewhere braces reach back to the cliff.
func _small_deck(deck: Dictionary, kind: String) -> void:
	var at := RockShape.v3(deck["at"])
	var x := _kit.at(at, -deg_to_rad(deck.get("yaw", 0.0)))
	var size := Vector3(deck["width"], 2.0, deck["length"])
	out.solids.append([x * _kit.at(Vector3.DOWN), size, "deck"])
	var before := _kit.r.state # the rest of the island keeps its dice
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([kind, at.round()])
	var foot := {"stone": SkyKit.STONE.darkened(0.12), "roof": _kit.wall}.get(kind, Color.html(_style["stones"][0]) if _style.has("clay_earth") else SkyKit.STONE) as Color
	var ground := func(px: float, pz: float) -> float: # the rock's height below the deck's top, there
		var on := x * Vector3(px, 0.0, pz)
		return at.y - rock.ground(on.x, on.z, at.y + 1.0)
	var long := 7
	for i in long:
		for j in 3:
			var px := size.x * (j - 1) / 3.0
			var pz := size.z * ((i + 0.5) / long - 0.5)
			var down: float = ground.call(px, pz)
			for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
				down = maxf(down, ground.call(px + q.x * size.x * 0.15, pz + q.y * size.z * 0.45 / long))
			if down < DECK_WALL: # a wall of stones or the shed itself, down to the rock
				_kit.box(x * _kit.at(Vector3(px, -down - 1.0, pz)), Vector3(size.x / 3.0 - 0.02, down + 0.35, size.z / long - 0.02), foot)
	_kit.wooden(true)
	for i in 6: # joists under the boards, and two great beams that carry them
		_kit.box(x * _kit.at(Vector3(0.0, -1.2, size.z * (i - 2.5) * 0.19)), Vector3(size.x * 0.97, 0.6, 0.6), DECK_BEAM.lightened(0.08))
	for side: float in [-1.0, 1.0]:
		_kit.box(x * _kit.at(Vector3(side * size.x * 0.33, -2.05, 0.0)), Vector3(0.95, 0.9, size.z * 0.985), DECK_BEAM)
	for share: float in [-0.38, 0.0, 0.38]:
		var sides := [-1.0, 1.0]
		sides.sort_custom(func(a: float, b: float) -> bool:
			var one: float = ground.call(a * size.x * 0.33, share * size.z)
			var other: float = ground.call(b * size.x * 0.33, share * size.z)
			if absf(one - other) > 0.01:
				return one < other
			return rock.sdf(x * Vector3(a * size.x * 0.33, -8.0, share * size.z)) < rock.sdf(x * Vector3(b * size.x * 0.33, -8.0, share * size.z))) # no rock right below either: the side of the cliff
		var feet: Array[Vector3] = [] # of the pair nearer to the rock; the outer pair stands on them too if it finds no rock
		for side: float in sides:
			var down: float = ground.call(side * size.x * 0.33, share * size.z)
			if down >= DECK_WALL:
				feet = _brace(x, Vector3(side * size.x * 0.33, -1.8, share * size.z), feet)
			else: # here the wall stands on rock, and so can the struts of the other side
				for beside: float in [-1.15, 1.15]:
					feet.append(Vector3(side * size.x * 0.2, -down - 0.6, share * size.z + beside))
	_kit.wooden(false)
	var whole := Rect2(-size.x * 0.5, -size.z * 0.5, size.x, size.z)
	var landward := 1.0 if ground.call(size.x * 0.5 + 5.0, 0.0) < ground.call(-size.x * 0.5 - 5.0, 0.0) else -1.0
	match kind:
		"paving", "stone":
			_flags(x, Rect2(-size.x * 0.5, -size.z * 0.175, size.x, size.z * 0.675), kind == "paving", dice)
			_boards(x, Rect2(-size.x * 0.5, -size.z * 0.5, size.x, size.z * 0.325), false, 0.5, dice)
		"hives", "balcony":
			_boards(x, whole, true, 0.25, dice)
		"tidy":
			_boards(x, whole, false, 0.0, dice, 0.25)
		"roof":
			_boards(x, whole, false, 0.1, dice)
			for side: float in [-1.0, 1.0]:
				for i in 9: # straw along the eaves
					var tilt := Basis(Vector3.BACK, side * -0.7)
					_kit.box(x * Transform3D(tilt, Vector3(side * (size.x * 0.5 + 0.55), -0.85, size.z * ((i + 0.5) / 9.0 - 0.5))), Vector3(1.9, 0.5, size.z / 9.0 + 0.05), Color.html(_style["colours"]["roof"]).darkened(dice.randf_range(0.0, 0.12)))
		_:
			_boards(x, whole, false, 0.8, dice)
	_limed_edges(x, size, kind == "tidy", dice)
	for z: float in [-0.46, 0.46]:
		built("deck_lantern", x * _kit.at(Vector3(landward * (size.x * 0.5 + 0.5), 0.0, z * size.z)))
	var way_in := _deck_steps(x * (Transform3D.IDENTITY if landward < 0.0 else Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)), size) * -landward
	_deck_side(x, size, kind, landward, way_in)
	_kit.r.state = before


## Deeper than this below a small deck its rock is too far for a wall: beams and struts carry it there.
const DECK_WALL := 6.5
## What carries a deck.
const DECK_BEAM := Color(0.55, 0.455, 0.35)


## What people here do with every edge that somebody could fall over: white lime with a broad brush, worn by feet and
## rain, along both long edges, and a white stone at each corner.
func _limed_edges(x: Transform3D, size: Vector3, tidy: bool, dice: RandomNumberGenerator) -> void:
	for side: float in [-1.0, 1.0]:
		var z := -size.z * 0.5 + 0.9
		while z < size.z * 0.5 - 1.2:
			var length := minf(size.z if not soft else 3.0 if tidy else dice.randf_range(0.9, 3.4), size.z * 0.5 - 0.9 - z)
			var wide := 0.5 if tidy else dice.randf_range(0.32, 0.72)
			_kit.box(x * _kit.at(Vector3(side * (size.x * 0.5 - 0.12 - wide * 0.5), -0.06, z + length * 0.5)), Vector3(wide, 0.09, length), SkyKit.LIME.darkened(dice.randf_range(0.02, 0.05 if tidy else 0.16)))
			z += length + (0.12 if tidy else dice.randf_range(0.08, 0.35) if dice.randf() < 0.7 else dice.randf_range(0.8, 2.0))
		for end: float in [-1.0, 1.0]:
			_kit.box(x * _kit.at(Vector3(side * (size.x * 0.5 - 0.35), -1.2, end * (size.z * 0.5 - 0.4))), Vector3(1.1, 1.24, 1.1), SkyKit.LIME.darkened(0.04))


## Stone laid over the walls of a deck. `neat`: small pale flags in rows; otherwise great rough slabs as the rock gave them.
func _flags(x: Transform3D, field: Rect2, neat: bool, dice: RandomNumberGenerator) -> void:
	var tint := SkyKit.STONE.lightened(0.42) if neat else SkyKit.STONE.darkened(0.04)
	if not soft: # only the mirror shows it so
		_kit.box(x * _kit.at(Vector3(field.get_center().x, -0.5, field.get_center().y)), Vector3(field.size.x, 0.5, field.size.y), tint)
		return
	var rows := 15 if neat else 7
	for i in rows:
		var deep := field.size.y / rows
		var count := 8 if neat else dice.randi_range(3, 4)
		var cuts: Array[float] = [0.0]
		for j in range(1, count): # neat rows are set off by half a stone, so that no joint runs through
			cuts.append(clampf((j - (0.5 if neat and i % 2 == 1 else 0.0) + (0.0 if neat else dice.randf_range(-0.22, 0.22))) / count, 0.03, 0.97))
		cuts.append(1.0)
		for j in count:
			var from := field.position.x + cuts[j] * field.size.x
			var to := field.position.x + cuts[j + 1] * field.size.x
			_kit.box(x * _kit.at(Vector3((from + to) * 0.5, -0.5 - dice.randf_range(0.0, 0.04), field.position.y + (i + 0.5) * deep)), Vector3(to - from - (0.1 if neat else 0.2), 0.5, deep - (0.1 if neat else 0.2)), tint.lightened(dice.randf_range(0.0, 0.2)).darkened(dice.randf_range(0.0, 0.1)))


## What tells from the air whose deck it is, on its landward side, beyond the edge and lower than a man:
## nothing stands where a kite lands. `way_in`: where the steps are.
func _deck_side(x: Transform3D, size: Vector3, kind: String, landward: float, way_in: float) -> void:
	var edge := landward * size.x * 0.5
	if kind in ["hives", "balcony"]:
		_kit.wooden(true)
		for i in 9:
			var z := size.z * (i / 8.0 - 0.5) * 0.9
			if absf(z - way_in) < 2.6:
				continue
			_kit.box(x * _kit.at(Vector3(edge + landward * 0.15, -0.2, z)), Vector3(0.26, 1.3, 0.26), DECK_BEAM)
			if i < 8 and absf(z + size.z * 0.056 - way_in) > 3.6:
				_kit.box(x * _kit.at(Vector3(edge + landward * 0.15, 0.95, z + size.z * 0.056)), Vector3(0.28, 0.16, size.z * 0.113), SkyKit.WEATHERED)
		_kit.wooden(false)
	if kind in ["hives", "washing"]: # they stand on a ledge of their own
		_kit.wooden(true)
		for part: Array in [[-0.45, way_in - 1.6], [way_in + 1.6, 0.45]] if absf(way_in) < size.z * 0.5 else [[-0.45, size.z * 0.45]]:
			var from: float = part[0] * size.z if part[0] == -0.45 else part[0]
			var to: float = part[1] * size.z if part[1] == 0.45 else part[1]
			if to - from < 3.0:
				continue
			_kit.box(x * _kit.at(Vector3(edge + landward * 1.35, -0.7, (from + to) * 0.5)), Vector3(2.1, 0.25, to - from), SkyKit.WEATHERED_DARK)
			for z: float in [from + 0.5, to - 0.5]:
				_kit.beam(x * Vector3(edge + landward * 2.1, -0.7, z), x * Vector3(edge, -2.2, z), 0.35, DECK_BEAM)
			if kind == "hives":
				for i in int((to - from) / 2.2):
					built("hive", x * _kit.at(Vector3(edge + landward * 1.45, -0.45, from + 1.1 + i * 2.2), -landward * PI * 0.5, 1.15))
			else:
				var a := x * Vector3(edge + landward * 1.6, 1.75, from + 0.4)
				var b := x * Vector3(edge + landward * 1.6, 1.75, to - 0.4)
				_prop({"type": "washing", "a": [a.x, a.y, a.z], "b": [b.x, b.y, b.z], "colours": ["#f7f0db", "#8fb3cf", "#f7f0db", "#c9b6d8", "#efe2b4"], "size": 1.5})
		_kit.wooden(false)
	if kind == "stone": # a kerb of the same rock
		for i in 9 if soft else 0:
			var z := size.z * (-0.14 + i * 0.075)
			if absf(z - way_in) > 2.6:
				_kit.box(x * _kit.at(Vector3(edge + landward * 0.55, -0.9, z)), Vector3(1.0, 1.3 + 0.2 * (i % 3), size.z * 0.07), SkyKit.STONE.lightened(0.06 * (i % 2)), 0.9)


## Boards over `field` (x and z of a deck). `odd`: how unevenly they end; the solid part ends with the field.
## `mixed`: how far one board differs from the next, up to 1.
func _boards(x: Transform3D, field: Rect2, across: bool, odd: float, dice: RandomNumberGenerator, mixed := 1.0) -> void:
	var wide := field.size.y if across else field.size.x
	var far := field.size.x if across else field.size.y
	var count := roundi(wide / 0.95) if soft else 1 # the old shape is only seen in the mirror
	_kit.wooden(true)
	for i in count:
		var w := wide / count
		var side := -wide * 0.5 + (i + 0.5) * w
		var joint := far * dice.randf_range(-0.2, 0.2)
		for half: Array in [[-far * 0.5 - dice.randf_range(0.0, odd), joint], [joint, far * 0.5 + dice.randf_range(0.0, odd)]]:
			var middle: float = (half[0] + half[1]) * 0.5
			var length: float = half[1] - half[0] - 0.06
			var on := Vector3(middle, -0.42, side) if across else Vector3(side, -0.42, middle)
			on += Vector3(field.get_center().x, dice.randf_range(-0.05, 0.0), field.get_center().y)
			_kit.box(x * _kit.at(on), Vector3(length, 0.42, w - 0.07) if across else Vector3(w - 0.07, 0.42, length), SkyKit.WEATHERED.lerp(SkyKit.WEATHERED_DARK, 0.4 + (dice.randf() - 0.4) * mixed))
	_kit.wooden(false)


## Two great struts side by side from a deck's beam down to the nearest rock, on whichever side that is. Each foot
## stands on a stone bracket let into the rock, and a short beam ties the two. Without rock in reach they stand on
## `spare`. Returns their two feet.
func _brace(x: Transform3D, from: Vector3, spare: Array[Vector3]) -> Array[Vector3]:
	for step in range(4, 40):
		var run := step * 0.6
		for steep: float in [1.0, 1.7]:
			for way: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
				var slope := (way + Vector3.DOWN * steep).normalized()
				if rock.sdf(x * (from + slope * run)) >= 0.0:
					continue
				var beside := way.cross(Vector3.UP)
				var feet: Array[Vector3] = []
				for side: float in [-1.15, 1.15]:
					var top := from + beside * side
					var length := run - 2.4
					while length < run + 8.0 and rock.sdf(x * (top + slope * length)) >= 0.0:
						length += 0.3
					var foot := top + slope * (length - 0.9)
					feet.append(foot)
					_kit.beam(x * top, x * foot, 1.0, DECK_BEAM.lightened(0.05))
					if not soft:
						continue
					_kit.wooden(false)
					var seat := x * Transform3D(Basis(way, Vector3.UP, beside), foot + way * 0.5)
					_kit.box(seat * _kit.at(Vector3(0.0, -0.75, 0.0)), Vector3(2.6, 0.9, 1.9), SkyKit.STONE.lightened(0.12))
					_kit.box(seat * _kit.at(Vector3(0.6, -1.6, 0.0)), Vector3(1.9, 0.85, 1.5), SkyKit.STONE)
					_kit.wooden(true)
				var tie := from + slope * run * 0.45
				_kit.beam(x * (tie - beside * 1.9), x * (tie + beside * 1.9), 0.55, DECK_BEAM)
				return feet
	if spare.size() == 2:
		var apart := (spare[1] - spare[0]).normalized() * 1.15
		for i in 2:
			_kit.beam(x * (from + apart * (i * 2 - 1)), x * spare[i], 1.0, DECK_BEAM.lightened(0.05))
		var tie := from.lerp((spare[0] + spare[1]) * 0.5, 0.45)
		_kit.beam(x * (tie - apart * 1.6), x * (tie + apart * 1.6), 0.55, DECK_BEAM)
		return spare
	push_error("a deck of this island has a strut without a foot at %s" % from)
	return []


## Wooden steps from a small deck down to where its people live. `x` has the land on its -x side.
## Says how far along the deck they are.
func _deck_steps(x: Transform3D, size: Vector3) -> float:
	for z: float in [6.0, -6.0, 13.0, -13.0, 0.0]:
		for out_by in range(1, 13):
			var on := x * Vector3(-size.x * 0.5 - out_by, 0.0, z)
			var down := x.origin.y - rock.ground(on.x, on.z, x.origin.y + 3.0)
			if down < -0.6 or down > out_by * 0.95:
				continue
			var count := maxi(1, roundi(maxf(down, 0.2) / 0.25))
			_kit.wooden(true)
			for i in count:
				_kit.box(x * _kit.at(Vector3(-size.x * 0.5 - out_by * (i + 0.5) / count, -0.15 - down * (i + 0.5) / count, z)), Vector3(out_by / float(count) + 0.06, 0.12, 1.8), DECK_BEAM)
			for edge: float in [-0.95, 0.95]:
				_kit.beam(x * Vector3(-size.x * 0.5, -0.3, z + edge), x * Vector3(-size.x * 0.5 - out_by, -0.3 - down, z + edge), 0.22, DECK_BEAM)
			_kit.wooden(false)
			return z
	return 1000.0


## What carries a harbour's deck: beams laid on the rim, and great struts in pairs whose feet stand on stone brackets let
## into the cliff below it.
func _deck_struts(x: Transform3D, size: Vector3) -> void:
	_kit.wooden(true)
	for share: float in [-0.4, -0.135, 0.135, 0.4]:
		for beside: float in [-1.2, 1.2]:
			var z := size.z * share + beside
			var foot := func(down: float) -> Vector3: # where the rock begins, seen from under the deck
				var on := Vector3(size.x * 0.4, -down, z * 0.95)
				while on.x > -size.x * 0.5 - 40.0 and rock.sdf(x * on) > 0.0:
					on.x -= 0.5
				return on - Vector3(0.4, 0.0, 0.0)
			var rim: Vector3 = foot.call(1.6)
			_kit.beam(x * Vector3(maxf(rim.x - 1.5, -size.x * 0.5 - 14.0), -1.0, z), x * Vector3(size.x * 0.49, -1.0, z), 0.75, DECK_BEAM)
			for one: Array in [[foot.call(19.0), Vector3(size.x * 0.42, -2.2, z)], [foot.call(10.0), Vector3(0.0, -2.2, z)]]:
				var at: Vector3 = one[0]
				_kit.beam(x * at, x * (one[1] as Vector3), 1.1, DECK_BEAM.lightened(0.05))
				if not soft: # the mirror's small picture does without
					continue
				_kit.wooden(false)
				_kit.box(x * _kit.at(at + Vector3(-0.2, -1.4, 0.0)), Vector3(3.0, 1.0, 2.0), SkyKit.STONE.lightened(0.12))
				_kit.box(x * _kit.at(at + Vector3(-0.8, -2.4, 0.0)), Vector3(2.2, 1.0, 1.6), SkyKit.STONE)
				_kit.wooden(true)
	for along: float in [size.x * 0.42, 0.0]: # two great beams under the joists, which the struts carry
		_kit.beam(x * Vector3(along, -1.85, -size.z * 0.49), x * Vector3(along, -1.85, size.z * 0.49), 0.95, DECK_BEAM)
	_kit.wooden(false)


## The bell is its own piece, so that a lane can lose it. Models are 10 m (frame) and 4 m (bell) high.
func _bell_frame(at: Transform3D, high: float) -> void:
	built("bell_frame", at.scaled_local(Vector3.ONE * high / 10.0))
	_only("alive", func() -> void: piece("bell", (at * _kit.at(Vector3(0.0, high * 0.96, 0.0))).scaled_local(Vector3.ONE * high * 0.1)))


## A zigzag stair with exactly p.count steps up the first hill.
func _steps(p: Dictionary) -> void:
	var hill := rock.prim("hill")
	if hill.cliffs:
		_cut_steps(hill, int(p["count"]))
		return
	_stair(p, 0.0, func(y: float) -> Vector2: return hill.axis(y), func(turn: float, y: float) -> float: return hill.reach(turn, y))


## The same number of steps in flights that lie in their own cuts in the rock, from terrace to terrace. Paths join them.
func _cut_steps(hill: RockShape.Prim, total: int) -> void:
	var climb := 0.0
	for flight: Array in hill.cliffs.flights:
		var rise := hill.cliffs.rise(hill.lv, flight)
		climb += rise.y - rise.x
	var done := 0
	var sum := 0.0
	for flight: Array in hill.cliffs.flights:
		var rise := hill.cliffs.rise(hill.lv, flight)
		sum += rise.y - rise.x
		var count := roundi(total * sum / climb) - done
		done += count
		var way := signf(angle_difference(flight[1], flight[2]))
		_flight(hill, flight, rise, count, way)


## One flight on its ledge: steps with a dark riser between the wall and a row of side stones.
func _flight(hill: RockShape.Prim, flight: Array, rise: Vector2, count: int, way: float) -> void:
	var turn := angle_difference(flight[1], flight[2])
	var on := func(share: float, out_by: float, y: float) -> Vector3:
		var angle: float = flight[1] + turn * share
		var o := hill.axis(rise.y)
		var radius := hill.reach(angle, rise.y) + out_by
		return Vector3(o.x + cos(angle) * radius, y, o.y + sin(angle) * radius)
	_treads(on, rise, count, way, -1.75, 0.0)


## on(share, metres out from the wall, height) says where the flight lies. `under`: how thick it is at the wall, where
## it is built against the rock and not cut into it.
func _treads(on: Callable, rise: Vector2, count: int, way: float, inner: float, under: float, rail := false) -> void:
	const OUTER := 0.9
	var stones: Array = _style.get("masonry", _style).get("stones", ["#a08e74", "#938169"]).map(func(one: String) -> Color: return Color.html(one))
	var quad := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, colour: Color) -> void:
		if way > 0.0:
			_kit.s.quad(a, b, c, d, colour)
		else:
			_kit.s.quad(d, c, b, a, colour)
	for i in count:
		var from := float(i) / count
		var to := float(i + 1) / count
		var top := lerpf(rise.x, rise.y, to) + 0.12
		var low := top - (rise.y - rise.x) / count # the tread slopes, so that the riser is a step people can take
		var front := low + STEP
		var stone: Color = _kit.vary(stones[0].lightened(0.5 if rail else 0.25), 0.04)
		if soft:
			_soft_step(on, from, to, low - 0.25, front, top, inner, OUTER, i, stone)
		else:
			quad.call(on.call(from, inner, low), on.call(from, OUTER, low), on.call(from, OUTER, front), on.call(from, inner, front), stone.darkened(0.5))
			quad.call(on.call(from, inner, front), on.call(from, OUTER, front), on.call(to, OUTER, top), on.call(to, inner, top), stone)
		if i % 4 == 0 or i == count - 1:
			_kit.steps_at.append(on.call((from + to) * 0.5, -0.4, top))
	var length: float = (on.call(0.0, OUTER, 0.0) as Vector3).distance_to(on.call(1.0, OUTER, 0.0))
	var blocks := maxi(roundi(length / 1.7), 2)
	var far := OUTER + 0.55
	for i in blocks: # side stones, high enough for a hand
		var from := (i + 0.03) / blocks
		var to := (i + 0.97) / blocks
		var high := _kit.r.randf_range(0.62, 0.85)
		if rail: # they stay below the treads, which one then sees from the valley too, and a wooden rail stands on them
			high = 0.06
			_rail(on, rise, from, float(i + 1) / blocks, OUTER + 0.3, i == blocks - 1)
		var stone: Color = _kit.vary(stones[_kit.r.randi() % stones.size()].lightened(0.15), 0.05)
		var y0 := lerpf(rise.x, rise.y, from)
		var y1 := lerpf(rise.x, rise.y, to)
		if soft:
			(_kit as SkySoftKit).block([on.call(from, OUTER, y0 - 0.4), on.call(to, OUTER, y1 - 0.4), on.call(to, far, y1 - 1.6), on.call(from, far, y0 - 1.6),
					on.call(from, OUTER, y0 + high), on.call(to, OUTER, y1 + high), on.call(to, far, y1 + high), on.call(from, far, y0 + high)] as Array[Vector3], 0.13, stone, [1])
			if under > 0.0:
				quad.call(on.call(from, inner, y0 - under), on.call(to, inner, y1 - under), on.call(to, far, y1 - 1.6), on.call(from, far, y0 - 1.6), stone.darkened(0.3))
			continue
		quad.call(on.call(from, far, y0 - 1.6), on.call(to, far, y1 - 1.6), on.call(to, far, y1 + high), on.call(from, far, y0 + high), stone)
		quad.call(on.call(to, OUTER, y1 - 0.4), on.call(from, OUTER, y0 - 0.4), on.call(from, OUTER, y0 + high), on.call(to, OUTER, y1 + high), stone.darkened(0.08))
		quad.call(on.call(from, far, y0 + high), on.call(to, far, y1 + high), on.call(to, OUTER, y1 + high), on.call(from, OUTER, y0 + high), stone.lightened(0.12))
		quad.call(on.call(from, OUTER, y0 - 0.4), on.call(from, far, y0 - 1.6), on.call(from, far, y0 + high), on.call(from, OUTER, y0 + high), stone.darkened(0.2))
		if under > 0.0:
			quad.call(on.call(from, inner, y0 - under), on.call(to, inner, y1 - under), on.call(to, far, y1 - 1.6), on.call(from, far, y0 - 1.6), stone.darkened(0.3))


## One length of a stair's wooden rail: a post, the handrail and a thinner one at the knee. `last`: with the post at its end.
func _rail(on: Callable, rise: Vector2, from: float, to: float, out_by: float, last: bool) -> void:
	var a: Vector3 = on.call(from, out_by, lerpf(rise.x, rise.y, from))
	var b: Vector3 = on.call(to, out_by, lerpf(rise.x, rise.y, to))
	for post: Vector3 in ([a, b] if last else [a]):
		_kit.beam(post - Vector3.UP * 0.3, post + Vector3.UP * 1.25, 0.17, SkyKit.WOOD)
	_kit.beam(a + Vector3.UP * 1.2, b + Vector3.UP * 1.2, 0.13, SkyKit.WOODL)
	_kit.beam(a + Vector3.UP * 0.7, b + Vector3.UP * 0.7, 0.09, SkyKit.WOODL)


## One step of the new look: its front edge is round, and no two are quite as high.
func _soft_step(on: Callable, from: float, to: float, low: float, front: float, top: float, inner: float, outer: float, i: int, stone: Color) -> void:
	const ROUND := 0.05
	var up := 0.02 * sin(i * 2.399)
	var share := (to - from) * 0.12
	(_kit as SkySoftKit).block([on.call(from, inner, low), on.call(from, outer, low), on.call(to + share, outer, low), on.call(to + share, inner, low),
			on.call(from, inner, front + up), on.call(from, outer, front + up), on.call(to + share, outer, top + up), on.call(to + share, inner, top + up)] as Array[Vector3], ROUND, stone, [1, 3, 4, 5])


## Everything the new look has of its own. `before`: the island as it is, whose rock, places and dice stay the same.
func make_soft(id: String, place: Dictionary, before: BakedIsland) -> SoftIsland:
	soft = true
	_kit = SkySoftKit.new()
	make(id, place, false, before)
	var made := SoftIsland.new()
	made.key = soft_key(before)
	made.things = out.things
	made.cloth = out.cloth
	made.loose = out.loose
	made.near_rock = RockBevel.of(before.near_rock, 0.27, int(_style.get("bevel", 21_000)), 40.0) # what is far stays as it is
	for called: String in SOFT_PLANTS:
		if out.pieces.has(called):
			made.plants[called] = out.pieces[called]
	_grass(made)
	return made


const SOFT_VERSION := 11
## Grown things that are models of their own in the new look.
const SOFT_PLANTS := ["heather", "bush", "tree"]

static func soft_key(before: BakedIsland) -> String:
	return "%s %d" % [before.key, SOFT_VERSION]


## Tufts on every meadow, in drifts with gaps: not on ways, steps, decks and floors of houses.
func _grass(made: SoftIsland) -> void:
	const EACH := 4.6 # clumps of three tufts on a square metre where it grows best
	var arrays := out.near_rock.surface_get_arrays(0)
	var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var tri: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var thick: float = _style.get("grass", 1.0) # 1: meadow, 0.05: a few tufts through snow, and no flowers
	var drift := FastNoiseLite.new()
	drift.seed = 5
	drift.frequency = 0.2 # drifts of 2 to 5 m
	var dice := RandomNumberGenerator.new()
	dice.seed = 11
	var floors: Array[Array] = []
	for solid: Array in out.solids:
		floors.append([(solid[0] as Transform3D).affine_inverse(), solid[1] * 0.5 + Vector3(0.4, 1.5, 0.4), (solid[0] as Transform3D).origin])
	floors.append_array(tilled)
	var fields: Dictionary[Vector2i, Array] = {}
	for i in range(0, tri.size(), 3):
		var a := at[tri[i]]
		var b := at[tri[i + 1]]
		var c := at[tri[i + 2]]
		var way := (c - a).cross(b - a)
		var size := way.length() * 0.5
		if size < 0.001 or way.y / (size * 2.0) < 0.82 or colours[tri[i]].a + colours[tri[i + 1]].a + colours[tri[i + 2]].a < 1.8:
			continue
		var count := int(size * EACH * thick + dice.randf())
		for k in count:
			var u := dice.randf()
			var v := dice.randf()
			if u + v > 1.0:
				u = 1.0 - u
				v = 1.0 - v
			var on := a + (b - a) * u + (c - a) * v
			var grows := smoothstep(-0.32, 0.3, drift.get_noise_2d(on.x, on.z))
			if dice.randf() > grows * 0.35 + 0.65 or not _free_for_grass(on, floors):
				continue
			var field := Vector2i(floori(on.x / SkyGrass.FIELD), floori(on.z / SkyGrass.FIELD))
			if not fields.has(field):
				fields[field] = []
			fields[field].append([on, way.normalized(), grows])
	for i in SkyGrass.FLOWERS.size():
		made.flowers.append({})
	var all := 0
	for field in fields:
		all += fields[field].size()
	for field in fields:
		if thick > 0.5:
			_flowers(made, field, fields[field], drift, dice)
		var numbers: PackedFloat32Array = []
		var tufts := fields[field] # their order is by triangle: mix it, as the first ones are those seen from afar
		for i in range(tufts.size() - 1, 0, -1):
			var j := dice.randi() % (i + 1)
			var other: Array = tufts[i]
			tufts[i] = tufts[j]
			tufts[j] = other
		var lasting := int(tufts.size() * SkyGrass.LASTING)
		var farthest := int(tufts.size() * SkyGrass.FARTHEST)
		var high := 0.0
		if all > MANY and not _landing_near(field):
			tufts.resize(lasting) # who flies by is too far away for the rest
		for i in tufts.size():
			var on: Vector3 = tufts[i][0]
			high += on.y / tufts.size()
			var up := (tufts[i][1] as Vector3).lerp(Vector3.UP, 0.5).normalized()
			var turn := Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, dice.randf() * TAU)
			turn = turn.scaled_local(Vector3.ONE * lerpf(0.5, 1.05, tufts[i][2]) * dice.randf_range(0.85, 1.2) * (1.3 if tufts[i][2] > 0.95 and dice.randf() < 0.12 else 1.0))
			on -= up * 0.02
			numbers.append_array([turn.x.x, turn.y.x, turn.z.x, on.x, turn.x.y, turn.y.y, turn.z.y, on.y, turn.x.z, turn.y.z, turn.z.z, on.z,
					dice.randf_range(48.0, SkyGrass.END) if i < farthest else dice.randf_range(32.0, SkyGrass.MIDDLE) if i < lasting else dice.randf_range(14.0, 20.0), dice.randf(), 0.0, 0.0])
		made.grass[field] = numbers
		made.grass_far[field] = lasting
		made.grass_high[field] = high


## In some squares of the meadow one group of 5 to 20 flowers of a kind. The same kind grows in the same part of it.
func _flowers(made: SoftIsland, field: Vector2i, tufts: Array, drift: FastNoiseLite, dice: RandomNumberGenerator) -> void:
	if tufts.size() < 30 or dice.randf() > 0.4:
		return
	var middle: Vector3 = tufts[dice.randi() % tufts.size()][0]
	var kind := clampi(int((drift.get_noise_2d(field.x * 0.9 + 300.0, field.y * 0.9) + 0.45) / 0.3), 0, SkyGrass.FLOWERS.size() - 1)
	var most := dice.randi_range(5, 20)
	var numbers: PackedFloat32Array = []
	for tuft: Array in tufts:
		var on: Vector3 = tuft[0] + Vector3(0.12, -0.02, 0.1)
		if numbers.size() >= most * SkyGrass.FLOWER_NUMBERS or on.distance_to(middle) > 1.7 or dice.randf() < 0.25:
			continue
		var turn := Basis(Vector3.UP, dice.randf() * TAU).scaled(Vector3.ONE * dice.randf_range(0.9, 1.35))
		numbers.append_array([turn.x.x, turn.y.x, turn.z.x, on.x, turn.x.y, turn.y.y, turn.z.y, on.y, turn.x.z, turn.y.z, turn.z.z, on.z, 1.0, 1.0, 1.0, 1.0, dice.randf_range(40.0, 60.0), dice.randf(), 0.0, 0.0])
	if numbers.size() >= 5 * SkyGrass.FLOWER_NUMBERS:
		made.flowers[kind][field] = numbers


## An island with more clumps than this has the short-lived ones only near its decks and its great house.
const MANY := 200_000

func _landing_near(field: Vector2i) -> bool:
	var on := (Vector2(field) + Vector2(0.5, 0.5)) * SkyGrass.FIELD
	for called: String in _place["decks"]:
		if on.distance_to(Vector2(_place["decks"][called]["at"][0], _place["decks"][called]["at"][2])) < 90.0:
			return true
	for machine: Dictionary in _style.get("machines", []):
		if machine["type"] == "main_house" and on.distance_to(RockShape.v2(machine["at"])) < 60.0:
			return true
	return false


func _free_for_grass(on: Vector3, floors: Array[Array]) -> bool:
	if _near_deck(on, 1.0) or _kit.near_step(on, -0.3):
		return false
	for one: Array in floors:
		if absf(one[2].x - on.x) < 14.0 and absf(one[2].z - on.z) < 14.0:
			var inside: Vector3 = (one[0] as Transform3D * on).abs()
			var room: Vector3 = one[1]
			if inside.x < room.x and inside.y < room.y and inside.z < room.z:
				return false
	for way in _walks:
		if absf(way.x - on.x) < 1.4 and absf(way.z - on.z) < 1.4 and absf(way.y - on.y) < 2.0:
			return false
	return true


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
	var stone := Color.html(_style.get("masonry", _style).get("stones", ["#a08e74"])[0])
	const PARTS := 6
	for leg in legs.size():
		var count := total - done if leg == legs.size() - 1 else roundi(float(total) / legs.size())
		var turn: float = side * legs[leg]
		var wall: Array[Vector3] = [] # middle of the island and metres to the wall, at a few places on the way
		for i in PARTS + 1:
			var high := y + rise * count * i / PARTS
			var o: Vector2 = middle.call(high)
			wall.append(Vector3(o.x, radius_at.call(angle + turn * i / PARTS, high), o.y))
		var start := angle
		var on := func(share: float, out_by: float, height: float) -> Vector3:
			var i := mini(int(share * PARTS), PARTS - 1)
			var here := wall[i].lerp(wall[i + 1], share * PARTS - i)
			return Vector3(here.x + cos(start + turn * share) * (here.y + 0.7 + out_by), height, here.z + sin(start + turn * share) * (here.y + 0.7 + out_by))
		_treads(on, Vector2(y, y + rise * count), count, side, -1.9, 3.6, p.get("rail", false))
		done += count
		y += rise * count
		angle += turn
		side = -side
		var landing := _kit.at((on.call(1.0, -0.2, y) as Vector3) + Vector3.DOWN * 0.45, -angle + PI / 2.0)
		_kit.box(landing, Vector3(3.8, 0.55, 3.6), stone.lightened(0.2), 0.97)
		_kit.box(landing * _kit.at(Vector3(0.0, -2.4, -0.7)), Vector3(1.7, 2.4, 1.2), stone.darkened(0.15), 2.0) # its bracket, let into the rock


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
		var hang := func(low: float, short: float) -> void:
			var z: float = p["z"]
			_kit.c.quad(Vector3(x, high - 1.0, z - 8.0), Vector3(x, high - 1.0, z + 9.0), Vector3(x + 2.5, low, z + 8.0), Vector3(x + 2.0, low + short, z - 8.0), _colour(p["colours"], Color.RED))
		if float(i) in p.get("rags", []):
			_only("closed", func() -> void: hang.call(_kit.r.randf_range(high * 0.35, high * 0.6), 5.0))
		_only("alive", hang.bind(4.0, 0.0))


## Dry-stone walls hold up a terrace wherever something stands on it, and rubble lies under the bare cliffs.
func _masonry(p: Dictionary) -> void:
	var hill := rock.prim("hill")
	_kit.r.seed = 77
	var stones: Array = p["stones"].map(func(one: String) -> Color: return Color.html(one))
	var stands: Array[Vector3] = []
	for called: String in out.pieces:
		if called.begins_with("house") or called == "hive":
			for at: Transform3D in out.pieces[called]:
				stands.append(at.origin)
	for level in range(1, hill.lv.size()):
		var count := int(TAU * hill.smooth_r(hill.lv[level]) / 2.3)
		var line: Array[Vector3] = []
		for i in count + 1:
			var angle := TAU * i / count
			var way := Vector2.from_angle(angle)
			var y := hill.floor_at(level, angle)
			if is_nan(y) or hill.cliffs.bare(angle) > 0.0:
				line.append(Vector3.INF)
				continue
			var o := hill.axis(y)
			var radius := hill.reach(angle, y)
			var r := radius + 5.0
			while r > radius - 7.0 and rock.sdf(Vector3(o.x + way.x * r, y - 0.7, o.y + way.y * r)) > 0.0:
				r -= 0.25
			var at := Vector3(o.x + way.x * (r + 0.25), y, o.y + way.y * (r + 0.25))
			var wanted := r > radius - 5.0 and not _kit.near_step(at, 0.0) and stands.any(func(one: Vector3) -> bool: return absf(one.y - y) < 2.5 and Vector2(one.x - at.x, one.z - at.z).length() < 11.0)
			line.append(at if wanted else Vector3.INF)
		var way: Array[Vector3] = []
		for i in count + 1: # people walk between the wall and the doors
			if line[i] != Vector3.INF and i < count:
				var inwards := Vector3(hill.at.x, 0.0, hill.at.z) - Vector3(line[i].x, 0.0, line[i].z)
				var on := line[i] + inwards.normalized() * 1.7
				way.append(Vector3(on.x, rock.ground(on.x, on.z, line[i].y + 1.0), on.z))
			else:
				if way.size() > 2:
					_walk(way, 1.5)
				way = []
		for i in count:
			var a := line[i]
			var b := line[i + 1]
			if a == Vector3.INF or b == Vector3.INF or a.distance_to(b) > 4.0 or absf(a.y - b.y) > 0.5:
				continue
			for course in 3:
				_wall_stone(a, b, a.y - 2.3 + course * 1.0, 1.0, 0.5 if course % 2 == 1 else 0.0, stones)
	for i in int(p.get("rubble", 0)):
		var angle := _kit.r.randf_range(p["from"], p["to"])
		var foot: float = p["feet"][_kit.r.randi() % p["feet"].size()]
		var o := hill.axis(foot)
		var way := Vector2.from_angle(angle)
		var r := hill.reach(angle, foot) + 4.0
		while r > 6.0 and rock.sdf(Vector3(o.x + way.x * r, foot + 5.0, o.y + way.y * r)) > 0.0:
			r -= 0.5
		r += _kit.r.randf_range(1.0, 9.0)
		var x := o.x + way.x * r
		var z := o.y + way.y * r
		var y := rock.ground(x, z, foot + 9.0)
		var size := _kit.r.randf_range(0.9, 1.7) * (2.0 if _kit.r.randf() < 0.2 else 1.0)
		if y < foot - 2.0 or _kit.near_step(Vector3(x, y, z), 3.0) or _kit.near_house(Vector3(x, y, z), 7.0):
			continue
		var turn := Basis.from_euler(Vector3(_kit.r.randf_range(-0.35, 0.35), _kit.r.randf() * TAU, _kit.r.randf_range(-0.35, 0.35)))
		_kit.box(Transform3D(turn, Vector3(x, y - size * 0.35, z)), Vector3(size * 1.5, size, size * 1.1), stones[_kit.r.randi() % stones.size()], 0.8, size * 0.1)


## One stone's width of a course, front and top only. Every second course is cut in the middle, as a mason does.
func _wall_stone(a: Vector3, b: Vector3, y: float, high: float, shift: float, stones: Array) -> void:
	var out_way := Vector3(b.z - a.z, 0.0, a.x - b.x).normalized()
	if out_way.dot(a - Vector3(_place["hills"][0]["at"][0], a.y, 0.0)) < 0.0:
		out_way = -out_way
	for part: Vector2 in ([Vector2(0.0, 1.0)] if shift == 0.0 else [Vector2(0.0, 0.5), Vector2(0.5, 1.0)]):
		var forth := out_way * _kit.r.randf_range(0.2, 0.5)
		var p := a.lerp(b, part.x + 0.02) + forth
		var q := a.lerp(b, part.y - 0.02) + forth
		p.y = y
		q.y = y
		var up := Vector3.UP * (high * _kit.r.randf_range(0.88, 0.96))
		var back := -out_way * 1.1
		var colour: Color = stones[_kit.r.randi() % stones.size()]
		if soft:
			(_kit as SkySoftKit).block([p, q, q + back, p + back, p + up, q + up, q + up + back, p + up + back] as Array[Vector3], 0.14, colour, [1, 4])
			continue
		_kit.s.quad(p, q, q + up, p + up, colour)
		_kit.s.quad(p + up, q + up, q + up + back, p + up + back, colour.lightened(0.12))


## A worn way: trodden earth with a ragged edge and a flat stone here and there. Things keep clear of it.
func _path(through: Array, wide: float, from: float) -> void:
	var line: Array[Vector3] = []
	for i in through.size() - 1:
		var a: Vector2 = through[i]
		var b: Vector2 = through[i + 1]
		var count := maxi(int(a.distance_to(b) / 2.0), 1)
		for k in count + (1 if i == through.size() - 2 else 0):
			var on := a.lerp(b, float(k) / count)
			line.append(Vector3(on.x, rock.ground(on.x, on.y, from), on.y))
	if not soft:
		_walk(line, wide)
		return
	var shown := _kit.s
	_kit.s = SkyKit.Bag.new() # the first look's way half sinks into the drawn rock; what it notes for others still counts
	_walk(line, wide)
	_kit.s = shown
	_worn_way(_curve(through.map(func(on: Vector2) -> Array: return [on.x, on.y])), wide * 0.5, Color.html(_style.get("earth", "#c49a5c")))


func _walk(line: Array[Vector3], wide: float) -> void:
	var earth := Color.html(_style.get("masonry", {}).get("earth", "#cbb38a"))
	var left: Array[Vector3] = []
	var right: Array[Vector3] = []
	for i in line.size():
		var way := line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]
		var side := Vector3(-way.z, 0.0, way.x).normalized() * wide * 0.5
		left.append(line[i] - side * _kit.r.randf_range(0.75, 1.2) + Vector3.UP * 0.09)
		right.append(line[i] + side * _kit.r.randf_range(0.75, 1.2) + Vector3.UP * 0.09)
		_walks.append(line[i])
		if i % 2 == 0:
			_kit.steps_at.append(line[i])
	for i in line.size() - 1:
		if absf(line[i].y - line[i + 1].y) > 1.2:
			continue
		_kit.s.quad(right[i], right[i + 1], left[i + 1], left[i], earth)
		if _kit.r.randf() < 0.45:
			var at := line[i].lerp(line[i + 1], 0.5) + Vector3(_kit.r.randf_range(-0.4, 0.4), -0.1, _kit.r.randf_range(-0.4, 0.4))
			_kit.box(_kit.at(at, _kit.r.randf() * TAU), Vector3(_kit.r.randf_range(0.7, 1.3), 0.24, _kit.r.randf_range(0.6, 0.9)), SkyKit.STONE.lightened(0.25), 0.85, 0.08)


## The height of the rock as it is drawn, or `at`'s own where there is none. RockShape.ground() is up to 0.35 m off: too
## much for what lies flat.
func _drawn_ground(at: Vector3) -> float:
	if _floor.is_empty():
		var all := out.near_rock.get_faces()
		for i in range(0, all.size(), 3):
			if (all[i + 2] - all[i]).cross(all[i + 1] - all[i]).normalized().y < 0.35:
				continue
			var from := all[i].min(all[i + 1]).min(all[i + 2]) / FLOOR
			var to := all[i].max(all[i + 1]).max(all[i + 2]) / FLOOR
			for x in range(floori(from.x), floori(to.x) + 1):
				for z in range(floori(from.z), floori(to.z) + 1):
					if not _floor.has(Vector2i(x, z)):
						_floor[Vector2i(x, z)] = PackedVector3Array()
					_floor[Vector2i(x, z)].append_array([all[i], all[i + 1], all[i + 2]])
	var faces: PackedVector3Array = _floor.get(Vector2i(floori(at.x / FLOOR), floori(at.z / FLOOR)), PackedVector3Array())
	var high := -INF
	for i in range(0, faces.size(), 3):
		var hit: Variant = Geometry3D.ray_intersects_triangle(at + Vector3.UP * 5.0, Vector3.DOWN, faces[i], faces[i + 1], faces[i + 2])
		if hit != null:
			high = maxf(high, hit.y)
	return high if high > at.y - 5.0 else at.y


## Dark stone where rain runs down a wall from `top`, `long` metres, as three runs of unequal length. It lies on the
## rock as drawn, a hand before it, and starts anew under every ledge.
func _streak(top: Vector3, long: float, half: float, wet: Color) -> void:
	var foot := Vector2.ZERO
	var least := INF
	for hill in rock.prims_of("hill"):
		var axis := hill.axis(top.y - hill.at.y)
		if axis.distance_to(Vector2(top.x, top.z)) < least:
			least = axis.distance_to(Vector2(top.x, top.z))
			foot = axis
	var away := (Vector2(top.x, top.z) - foot).normalized()
	var out_ := Vector3(away.x, 0.0, away.y)
	var side := Vector3(-away.y, 0.0, away.x)
	var faces := PackedVector3Array()
	var all := out.near_rock.get_faces()
	for i in range(0, all.size(), 3):
		var middle := (all[i] + all[i + 1] + all[i + 2]) / 3.0
		if middle.y < top.y + 6.0 and middle.y > top.y - long - 6.0 and absf((middle - top).dot(side)) < half * 4.0 + 9.0 and absf((middle - top).dot(out_)) < 40.0:
			faces.append_array([all[i], all[i + 1], all[i + 2]])
	for run: Array in [[-2.3, 0.0, 0.55, 0.6], [0.0, 0.0, 1.0, 1.0], [1.9, 0.12, 0.72, 0.5]]: # [m aside, begins, ends, width]
		var count := maxi(int(long * (run[2] - run[1]) / 1.1), 4)
		var before: Array[Vector3] = []
		for i in count + 1:
			var t := float(i) / count
			var y := top.y - long * lerpf(run[1], run[2], t)
			var wide: float = half * run[3] * pow(1.0 - t, 0.6) * (1.0 + 0.45 * RockShape.n2.get_noise_2d(y * 9.0, top.x + run[0] * 30.0))
			var middle: Vector3 = side * (run[0] * half + 0.5 * RockShape.n1.get_noise_2d(y * 5.0, top.z + run[0] * 30.0))
			var now: Array[Vector3] = []
			for k in 3:
				var from: Vector3 = Vector3(top.x, y, top.z) + middle + side * wide * (k - 1) + out_ * 30.0
				var near := INF
				for j in range(0, faces.size(), 3):
					var hit: Variant = Geometry3D.ray_intersects_triangle(from, -out_, faces[j], faces[j + 1], faces[j + 2])
					if hit != null:
						near = minf(near, from.distance_to(hit))
				if near < 60.0:
					now.append(from - out_ * (near - 0.14))
			if now.size() < 3:
				before = []
				continue
			if not before.is_empty():
				for k in 2:
					if absf((now[k] - before[k]).dot(out_)) < 0.8 and absf((now[k + 1] - before[k + 1]).dot(out_)) < 0.8 and absf((now[k] - now[k + 1]).dot(out_)) < 1.8:
						_kit.s.quad(before[k], now[k], now[k + 1], before[k + 1], wet)
			before = now


## A patch of bare earth that follows the ground. Its edge runs in and out as grass creeps back, with a dark line round it.
func _patch(middle: Transform3D, wide: float, long: float, colour: Color, lift := 0.12, rays := 48) -> void:
	var rings: Array[Array] = []
	var count := maxi(ceili(maxf(wide, long) / 3.6), 2)
	var in_snow := _style.has("snow") or _style.has("clay_earth") # there it has no line: it runs out into the snow, or the grass
	var snow := Color.html(_style["colours"]["grass_a"])
	var line := 2.2 if in_snow else 0.28
	for j in count + 2: # the last one is the line, which lies lowest, so that it never crosses other earth
		var ring: Array[Vector3] = []
		for i in rays:
			var way := Vector2.from_angle(TAU * i / rays)
			var far := 0.92 + 0.3 * RockShape.n1.get_noise_2d(way.x * 40.0 + middle.origin.x, way.y * 40.0 + middle.origin.z) + 0.07 * RockShape.n1.get_noise_2d(way.x * 150.0, way.y * 150.0)
			var share := minf(float(j) / count, 1.0) * far
			var on := middle * Vector3(way.x * (wide * share + (line if j > count else 0.0)), 0.0, way.y * (long * share + (line if j > count else 0.0)))
			on.y = _drawn_ground(on) + (lift if j <= count else 0.03)
			if j == 0 and absf(on.y - middle.origin.y) > 1.3:
				on.y = middle.origin.y
			elif j > 0 and absf(on.y - rings[j - 1][i].y) > 1.3: # no earth hangs over the edge of a ledge
				on = rings[j - 1][i] - Vector3.UP * 0.02
			ring.append(on)
		rings.append(ring)
	for j in count + 1:
		for i in rays:
			var k := (i + 1) % rays
			if in_snow:
				var outer := colour.lerp(snow, 0.25) if j == count - 1 else snow if j == count else colour
				var inner := colour.lerp(snow, 0.25) if j == count else colour
				SkyPlaceThings._blend(self, [rings[j][i], rings[j + 1][i], rings[j + 1][k]] as Array[Vector3], [inner, outer, outer] as Array[Color])
				if j > 0:
					SkyPlaceThings._blend(self, [rings[j][i], rings[j + 1][k], rings[j][k]] as Array[Vector3], [inner, outer, inner] as Array[Color])
				continue
			var tone := colour if j < count else colour.darkened(0.42)
			_kit.s.tri(rings[j][i], rings[j + 1][i], rings[j + 1][k], tone)
			if j > 0:
				_kit.s.tri(rings[j][i], rings[j + 1][k], rings[j][k], tone)


## Bare earth round a house, where people work: `earth` is [colour, half width, half length, door x, door z]. Flat stones
## lead from the door.
func _trodden(house: Transform3D, earth: Array) -> void:
	_patch(house, earth[1], earth[2], Color.html(earth[0]), 0.12, 72)
	for i in 9:
		var on := house * Vector3(earth[3] + (0.55 if i % 2 == 0 else -0.5) + _kit.r.randf_range(-0.15, 0.15), 0.0, earth[4] + 0.6 + i * 0.62)
		on.y = _drawn_ground(on) + 0.06 - (float(earth[5]) if earth.size() > 5 else 0.0) # the sixth number: how much deeper they lie
		var first := _kit.s.v.size() # no moss in snow
		_kit.box(_kit.at(on, _kit.r.randf() * TAU), Vector3(_kit.r.randf_range(0.75, 1.15), 0.18, _kit.r.randf_range(0.6, 0.85)), SkyKit.STONE.lightened(0.25), 0.88, 0.09)
		SkyPlaceThings._no_moss(self, first)


## Tufts along the edge of the turf on the rocks, so that it does not end like cut paper.
func _turf_edge() -> void:
	var rim: Array[PackedVector3Array] = []
	RockMesher.turf(out.near_rock, _style["turf"][0], _style["turf"][1], rim)
	_kit.r.seed = 7
	var greens: Array = _style.get("turf_tufts", [_style["colours"]["grass_a"], _style["colours"]["grass_b"]]) # two colours, where the grass on the ledges is lighter than the drawn one
	var clear: float = _style.get("turf_clear", 0.0) # metres round a house, and half of it beside a path, where none stand: in the shade single blades look black
	var due := 0.0
	for edge in rim:
		var long := edge[0].distance_to(edge[1])
		due += long
		while due > 3.4:
			due -= 3.4
			var on := edge[0].lerp(edge[1], _kit.r.randf()).lerp(edge[2], 0.06)
			if _kit.s != null and not _kit.near_house(on, maxf(clear, 3.0)) and (clear == 0.0 or not _kit.near_step(on, clear * 0.5)):
				_kit.tuft(on - Vector3.UP * 0.08, _kit.r.randf_range(0.55, 1.05), Color.html(greens[0 if _kit.r.randf() < 0.6 else 1]))


## What grows and lies beside a way that people walk every day: stones pushed aside, low bushes, flowers.
func _wayside(p: Dictionary) -> void:
	for i in range(0, _walks.size(), int(p.get("every", 3))):
		var turn := _kit.r.randf() * TAU
		var on := _walks[i] + Vector3(cos(turn), 0.0, sin(turn)) * _kit.r.randf_range(p["away"][0], p["away"][1])
		if _kit.near_house(on, 5.0) or _kit.near_step(on, 1.6) or _near_deck(on, 3.0):
			continue
		var ground := _drawn_ground(on)
		if absf(ground - on.y) > 1.2:
			continue
		on.y = ground
		match _kit.r.randi() % 5:
			0, 1:
				for k in 1 + _kit.r.randi() % 3:
					var size := _kit.r.randf_range(0.5, 1.3)
					var at := on + Vector3(_kit.r.randf_range(-1.3, 1.3), -0.15, _kit.r.randf_range(-1.3, 1.3))
					_kit.box(_kit.at(at, _kit.r.randf() * TAU), Vector3(size, size * 0.6, size * 0.8), _kit.vary(Color.html(p["stone"]), 0.1), 0.62, 0.12)
			2:
				built("bush", _kit.at(on, _kit.r.randf() * TAU, _kit.r.randf_range(0.8, 1.5)))
			_:
				var colour := _colour(p["flowers"], Color.WHITE)
				for k in 7:
					var foot := on + Vector3(_kit.r.randf_range(-1.2, 1.2), 0.0, _kit.r.randf_range(-1.2, 1.2))
					var top := foot + Vector3(0.08, _kit.r.randf_range(0.35, 0.6), 0.03)
					_kit.s.tri(foot + Vector3(0.12, 0.0, 0.0), foot - Vector3(0.12, 0.0, 0.0), top, Color.html(_style["colours"]["grass_b"]))
					var wide := _kit.r.randf_range(0.13, 0.2)
					_kit.s.quad(top + Vector3(-wide, 0.0, -wide), top + Vector3(-wide, 0.06, wide), top + Vector3(wide, 0.0, wide), top + Vector3(wide, 0.06, -wide), colour)


## Vats of stone that stand dry, with a crust of the last dye on the bottom.
func _vats(p: Dictionary) -> void:
	var index := 0
	for vat: Array in p["at"]:
		var at := Vector3(vat[0], 0.0, vat[1])
		at.y = _drawn_ground(Vector3(at.x, rock.ground(at.x, at.z, 20.0), at.z))
		_kit.houses.append(at)
		var size: float = vat[2]
		var dye := Color.html(p["dyes"][index % p["dyes"].size()])
		index += 1
		for i in 12:
			var turn := TAU * i / 12.0
			var on := at + Vector3(cos(turn), 0.0, sin(turn)) * size
			_kit.box(_kit.at(on + Vector3.DOWN * 0.6, -turn + PI / 2.0), Vector3(TAU * size / 12.0 * 0.97, 1.9, 0.6), _kit.vary(Color.html(p["stone"]), 0.08), 0.94)
		for i in 12:
			var a := at + Vector3(cos(TAU * i / 12.0), 0.0, sin(TAU * i / 12.0)) * size + Vector3.UP * 0.35
			var b := at + Vector3(cos(TAU * (i + 1) / 12.0), 0.0, sin(TAU * (i + 1) / 12.0)) * size + Vector3.UP * 0.35
			_kit.s.tri(at + Vector3.UP * 0.3, a, b, dye.darkened(0.12 * (i % 3)))


## Slates split and stood on edge in rows, ready for roofs that nobody built any more.
func _slates(p: Dictionary) -> void:
	for place: Array in p["at"]:
		var at := _kit.at(Vector3(place[0], 0.0, place[1]), place[2])
		at.origin.y = _drawn_ground(Vector3(place[0], rock.ground(place[0], place[1], 20.0), place[1]))
		_kit.houses.append(at.origin)
		for i in 9:
			if i == 6: # one has been taken
				continue
			_kit.box(at * Transform3D(Basis(Vector3.FORWARD, 0.16), Vector3((i - 4) * 0.42, -0.1, _kit.r.randf_range(-0.08, 0.08))), Vector3(0.2, _kit.r.randf_range(1.2, 1.6), 1.9), _kit.vary(Color.html(p["stone"]), 0.12))


func _curve(through: Array) -> Curve2D:
	var curve := Curve2D.new()
	for i in through.size():
		var before := RockShape.v2(through[maxi(i - 1, 0)])
		var after := RockShape.v2(through[mini(i + 1, through.size() - 1)])
		var pull := (after - before) / 6.0 if i > 0 and i < through.size() - 1 else Vector2.ZERO
		curve.add_point(RockShape.v2(through[i]), -pull, pull)
	return curve


## Bare earth on the rock as drawn, with a worn edge. Rows of five points across it, about 1.8 m apart.
func _worn_way(curve: Curve2D, half: float, colour: Color) -> Array[Array]:
	var count := ceili(curve.get_baked_length() / 1.8)
	var rows: Array[Array] = []
	for i in count + 1:
		var along := curve.get_baked_length() * i / count
		var on := curve.sample_baked(along, true)
		var way := (curve.sample_baked(along + 0.5, true) - curve.sample_baked(along - 0.5, true)).normalized()
		var side := Vector2(-way.y, way.x)
		var left := half * (1.0 + 0.35 * RockShape.n1.get_noise_2d(on.x * 5.0, on.y * 5.0))
		var right := half * (1.0 + 0.35 * RockShape.n1.get_noise_2d(on.x * 5.0 + 90.0, on.y * 5.0))
		var row: Array[Vector3] = []
		for off: float in [-left - 0.28, -left, 0.0, right, right + 0.28]:
			var here := Vector3(on.x + side.x * off, 0.0, on.y + side.y * off)
			here.y = rock.ground(here.x, here.z, 20.0) if i == 0 else rows[i - 1][2].y
			here.y = _drawn_ground(here) + (0.12 if absf(off) <= maxf(left, right) and off != -left - 0.28 and off != right + 0.28 else 0.03)
			row.append(here)
		rows.append(row)
	for i in count:
		for k in 4:
			_kit.s.quad(rows[i][k], rows[i + 1][k], rows[i + 1][k + 1], rows[i][k + 1], colour if k in [1, 2] else colour.darkened(0.42))
	for end: Vector3 in [rows[0][2], rows[-1][2]]: # a way ends round, or runs into the earth it leads to
		_patch(_kit.at(end, 0.0), half * 1.12, half * 1.12, colour, 0.12, 14)
	return rows


## A trodden way with houses along it whose doors look onto it: "houses" is [metres along, side, kind] each, where side
## -1 is left and 1 right as one walks from the first point.
func _street(p: Dictionary) -> void:
	var colour := Color.html(p["colour"])
	var half: float = p.get("wide", 3.6) * 0.5
	var curve := _curve(p["through"])
	var rows := _worn_way(curve, half, colour)
	for row: Array in rows:
		_walks.append(row[2])
	for i in range(0, rows.size(), 2):
		_kit.steps_at.append(rows[i][2])
	if p.has("overgrown"): # few walk here now: grass creeps in from the sides, the middle stays trodden
		for row: Array in rows:
			if _kit.r.randf() < p["overgrown"]:
				_kit.tuft((row[2] as Vector3).lerp(row[1 if _kit.r.randf() < 0.5 else 3], _kit.r.randf_range(0.95, 1.2)) - Vector3.UP * 0.1, _kit.r.randf_range(0.5, 1.0), Color.html(_style["colours"]["grass_b"]).lightened(0.1))
	for house: Array in p.get("houses", []):
		var on := curve.sample_baked(house[0], true)
		var way := (curve.sample_baked(house[0] + 2.0, true) - curve.sample_baked(house[0] - 2.0, true)).normalized()
		var off := Vector2(-way.y, way.x) * float(house[1])
		var at := Vector3(on.x, 0.0, on.y) + Vector3(off.x, 0.0, off.y) * (half + 5.6)
		at.y = _drawn_ground(Vector3(at.x, rock.ground(at.x, at.z, 20.0), at.z))
		var yaw := atan2(-off.x, -off.y)
		if not _stands(at, yaw, 0.8, 1.1):
			push_warning("%s: no level ground for a house at %s" % [p["type"], at])
			continue
		_thing("house", at, yaw, {"tall": 1.0 if house[2] == "tall" else 0.0, "steam": p.get("steam", 0.4), "size": 1.05, "lift": 0.09})
		_patch(_kit.at(at, yaw), 5.2, 7.0, colour, 0.12, 20)


## Broken stone at the foot of two walls, thicker towards the wall: "way" is [x, z, half the width between the walls] each.
func _scree(p: Dictionary) -> void:
	var way: Array = p["way"]
	for i in int(p["count"]):
		var k := _kit.r.randi() % (way.size() - 1)
		var a := Vector2(way[k][0], way[k][1])
		var b := Vector2(way[k + 1][0], way[k + 1][1])
		var side := (b - a).normalized().orthogonal() * (1.0 if _kit.r.randf() < 0.5 else -1.0)
		var on := a.lerp(b, _kit.r.randf()) + side * (float(way[k][2]) - 0.6 - 6.0 * pow(_kit.r.randf(), 2.0))
		var size := lerpf(p["size"][0], p["size"][1], pow(_kit.r.randf(), 3.0))
		var at := Vector3(on.x, rock.ground(on.x, on.y, p["from"]), on.y)
		at.y = _drawn_ground(at)
		var lies := Transform3D(Basis.from_euler(Vector3(_kit.r.randf_range(-0.3, 0.3), _kit.r.randf() * TAU, _kit.r.randf_range(-0.3, 0.3))), at + Vector3.DOWN * size * 0.25)
		_kit.box(lies, Vector3(size, size * _kit.r.randf_range(0.5, 0.75), size * _kit.r.randf_range(0.6, 0.95)), _kit.vary(Color.html(p["stone"]), 0.1), 0.72, size * 0.1)


## Pumpkins in rows on ridges of dug earth, behind a knee-high wall with a gap on its +Z side.
func _field(p: Dictionary) -> void:
	var at := _spot(p)
	var field := _kit.at(at, p.get("yaw", 0.0))
	var wide: float = p["size"][0] * 0.5
	var long: float = p["size"][1] * 0.5
	var soil := Color.html(p["colour"])
	var gap: float = p.get("rows", 3.4)
	var ground := func(x: float, z: float, up: float) -> Vector3:
		var on := field * Vector3(x, 0.0, z)
		on.y = _drawn_ground(on) + up
		return on
	var rows := int(wide * 2.0 / gap)
	var cuts := ceili(long * 2.0 / 2.4)
	for i in rows:
		var x := (i + 0.5) * gap - rows * gap * 0.5
		for k in cuts:
			var a := lerpf(-long, long, float(k) / cuts) + 0.6
			var b := lerpf(-long, long, float(k + 1) / cuts) + (0.6 if k < cuts - 1 else -0.6)
			for strip: Array in [[-0.5, 0.05, -0.2, 0.34, 0.0], [-0.2, 0.34, 0.2, 0.34, 0.1], [0.2, 0.34, 0.5, 0.05, 0.0]]: # a ridge's two sides and its back
				_kit.s.quad(ground.call(x + strip[2] * gap, a, strip[3]), ground.call(x + strip[2] * gap, b, strip[3]), ground.call(x + strip[0] * gap, b, strip[1]), ground.call(x + strip[0] * gap, a, strip[1]), soil.lightened(strip[4]))
		var z := -long + 1.8
		while z < long - 1.4:
			var size := _span(p["pumpkins"], 2.0)
			z += size * 0.5
			var here: Vector3 = ground.call(x + _kit.r.randf_range(-0.25, 0.25), z, 0.26)
			if _kit.r.randf() < p.get("full", 0.7):
				_thing("pumpkin", here, _kit.r.randf() * TAU, {"size": size})
			for leaf in 3: # big leaves lie on the ridge between them
				var turn := _kit.r.randf() * TAU
				var foot := here + Vector3(cos(turn), 0.0, sin(turn)) * size * 0.42
				var out_ := Vector3(cos(turn), 0.0, sin(turn)) * 0.95
				var side := Vector3(-out_.z, 0.0, out_.x) * 0.6
				_kit.s.quad(foot, foot + out_ * 0.6 + side + Vector3.UP * 0.4, foot + out_ * 1.3 + Vector3.UP * 0.12, foot + out_ * 0.6 - side + Vector3.UP * 0.4, Color.html(_style["colours"]["grass_b"]).lightened(0.05 * leaf))
			z += size * 0.5 + p.get("apart", 1.3)
	for wall: Array in [[-1, 0], [1, 0], [0, -1], [0, 1]]: # low dry walls
		var half := long if wall[0] != 0 else wide
		var stones := ceili((half * 2.0 + 1.6) / 2.3)
		for i in stones:
			var t := lerpf(-half - 0.8, half + 0.8, (i + 0.5) / stones)
			if wall[1] == 1 and absf(t) < 2.2:
				continue
			var on: Vector3 = ground.call(wall[0] * (wide + 1.0) + (t if wall[0] == 0 else 0.0), wall[1] * (long + 1.0) + (t if wall[1] == 0 else 0.0), -0.5)
			_kit.houses.append(on + Vector3.UP * 0.5)
			_kit.box(_kit.at(on, p.get("yaw", 0.0) + (PI * 0.5 if wall[0] != 0 else 0.0) + _kit.r.randf_range(-0.04, 0.04)), Vector3(2.5, 1.35 + _kit.r.randf_range(-0.15, 0.2), 0.75), Color.html(p.get("wall", "#a8705a")).lightened(_kit.r.randf_range(0.0, 0.12)))


## Planks on two ropes from one hill to another: at `x`, from about `y`, wherever the rock begins on either side.
func _rope_bridge(p: Dictionary) -> void:
	var ends: Array[Vector3] = []
	for way: float in [-1.0, 1.0]:
		var z := 0.0
		while rock.sdf(Vector3(p["x"], p["y"], z)) > 0.0 and absf(z) < 90.0:
			z += way * 0.3
		z += way * 2.2
		var foot := Vector3(p["x"], rock.ground(p["x"], z, p["y"] + 12.0), z)
		foot.y = _drawn_ground(foot)
		ends.append(foot)
	var long := ends[0].distance_to(ends[1])
	var rope := Color.html("#b99a6b")
	var line := func(t: float, x: float, up: float) -> Vector3:
		return ends[0].lerp(ends[1], t) + Vector3(x, up - long * 0.075 * 4.0 * t * (1.0 - t), 0.0)
	var planks := int(long / 0.62)
	for i in planks:
		var at: Vector3 = line.call((i + 0.5) / planks, _kit.r.randf_range(-0.06, 0.06), 0.1)
		var next: Vector3 = line.call((i + 1.0) / planks, 0.0, 0.1)
		var lean := Basis(Vector3.RIGHT, -atan2(next.y - at.y, 0.31)) * Basis(Vector3.UP, _kit.r.randf_range(-0.05, 0.05))
		if i % 17 != 11: # one is missing here and there
			_kit.box(Transform3D(lean, at), Vector3(1.7, 0.1, 0.46), _kit.vary(SkyKit.WOODL, 0.1))
	const PARTS := 22
	for side: float in [-0.8, 0.8]:
		for end: Vector3 in ends:
			_kit.rod(end + Vector3(side, -1.2, 0.0), end + Vector3(side, 1.5, 0.0), 0.17, 0.15, SkyKit.WOOD, 6)
			var back := signf(end.z) * 2.2
			var stake := end + Vector3(side * 1.4, 0.0, back)
			_kit.rod(end + Vector3(side, 1.2, 0.0), Vector3(stake.x, _drawn_ground(stake), stake.z), 0.06, 0.06, rope, 4)
		for i in PARTS:
			var a := float(i) / PARTS
			var b := float(i + 1) / PARTS
			_kit.rod(line.call(a, side, 1.2), line.call(b, side, 1.2), 0.06, 0.06, rope, 4)
			_kit.rod(line.call(a, side, 0.0), line.call(b, side, 0.0), 0.06, 0.06, rope, 4)
			if i > 0:
				_kit.rod(line.call(a, side, 0.0), line.call(a, side, 1.2), 0.035, 0.035, rope, 3)


## Clean paving with four sawn-off bolts, where a boiler stood until it was taken away.
func _boiler_square(at: Transform3D, size: float) -> void:
	at.origin.y = _drawn_ground(at.origin)
	_kit.houses.append(at.origin)
	_patch(at, size * 0.95, size * 0.95, Color.html("#5d4a44"), 0.12, 28)
	const STONES := 4
	for i in STONES:
		for k in STONES:
			var side := size / STONES
			_kit.box(at * _kit.at(Vector3((i - 1.5) * side, -0.6, (k - 1.5) * side)), Vector3(side * 0.95, 0.95, side * 0.95), _kit.vary(Color.html("#d9c9b4"), 0.05), 0.97)
	for x: float in [-0.32, 0.32]:
		for z: float in [-0.32, 0.32]:
			_kit.rod(at * Vector3(x * size, 0.2, z * size), at * Vector3(x * size, 0.75, z * size), 0.13, 0.13, Color.html("#8a4a33"), 6)


## Where the potters dig: a bank of spoil round a hollow in steps, with rain in it as red as the clay. Open towards +Z.
func _clay_pit(p: Dictionary) -> void:
	const RAYS := 40
	var pit := _kit.at(_spot(p), p.get("yaw", 0.0))
	pit.origin.y = _drawn_ground(pit.origin)
	var clay := Color.html(p["colour"])
	var size: float = p["size"]
	_kit.houses.append(pit.origin)
	_patch(pit, size * 1.3, size * 1.3, clay, 0.17, 56)
	var profile := [[1.02, 0.1, 0.0], [0.9, 1.7, 0.1], [0.8, 1.8, 0.12], [0.76, 1.0, -0.22], [0.66, 0.95, 0.04], [0.62, 0.3, -0.3], [0.54, 0.42, -0.08], [0.5, 0.38, -0.45], [0.3, 0.36, 0.0], [0.26, 0.36, 0.0], [0.0, 0.36, 0.0]] # [share of the way out, height, tone]
	var rings: Array[Array] = []
	for ring: Array in profile:
		var row: Array[Vector3] = []
		for i in RAYS:
			var turn := TAU * i / RAYS
			var gate := smoothstep(0.35, 0.75, absf(angle_difference(turn, PI * 0.5))) # carts go in and out here
			var rough := 1.0 + 0.12 * RockShape.n1.get_noise_2d(cos(turn) * 60.0, sin(turn) * 60.0 + ring[0] * 14.0)
			var on := pit * Vector3(cos(turn) * size * ring[0] * rough, 0.0, sin(turn) * size * ring[0] * rough)
			on.y = _drawn_ground(on) if ring[0] > 0.6 else maxf(pit.origin.y, _drawn_ground(on)) if ring[0] > 0.5 else pit.origin.y + 0.1
			on.y += maxf(ring[1] * (gate if ring[0] > 0.6 else 1.0), 0.21)
			row.append(on)
		rings.append(row)
	for j in rings.size() - 1:
		var tone: float = profile[j + 1][2]
		var here := Color.html(p["water"]).lightened(0.16 if j == rings.size() - 3 else 0.0) if j >= rings.size() - 4 else clay.lightened(tone) if tone > 0.0 else clay.darkened(-tone)
		for i in RAYS:
			var k := (i + 1) % RAYS
			_kit.s.quad(rings[j + 1][i], rings[j][i], rings[j][k], rings[j + 1][k], here)


## Doors into a slope, each in a short wall of rough stones: clay stays wet behind them. "at": [x, z, yaw of the way out].
func _cellars(p: Dictionary) -> void:
	var stone := Color.html(p["stone"])
	for place: Array in p["at"]:
		var at := _kit.at(Vector3(place[0], 0.0, place[1]), place[2])
		at.origin.y = _drawn_ground(at * Vector3(0.0, 0.0, 1.4)) - 0.1
		_kit.houses.append(at.origin)
		var lay := func(x: float, y: float, wide: float, high: float) -> void:
			_kit.box(at * _kit.at(Vector3(x, y, _kit.r.randf_range(-0.07, 0.07)), _kit.r.randf_range(-0.03, 0.03)), Vector3(wide * 0.97, high * 0.97, 1.1), _kit.vary(stone, 0.1), 0.97, 0.03)
		for side: float in [-1.0, 1.0]:
			for course in 4:
				var y := -0.5 + course * 0.72
				var split := _kit.r.randf_range(0.5, 0.75)
				lay.call(side * (0.95 + split * 0.5), y, split, 0.72)
				lay.call(side * (0.95 + split + (1.35 - split) * 0.5), y, 1.35 - split, 0.72)
			lay.call(side * 2.85, -0.5, 1.1, 1.3) # its wings hold the earth back
			lay.call(side * 2.7, 0.8, 0.8, 0.7)
		lay.call(0.0, 2.38, 3.3, 0.5)
		for x: float in [-1.55, -0.45, 0.7, 1.7]:
			lay.call(x, 2.86, 1.05, 0.42)
		for i in 3:
			_kit.box(at * _kit.at(Vector3((i - 1) * 0.63, 0.0, -0.12)), Vector3(0.6, 2.36, 0.14), _kit.vary(Color.html(p["wood"]), 0.08))
		for y: float in [0.5, 1.75]:
			_kit.box(at * _kit.at(Vector3(0.0, y, -0.02)), Vector3(1.7, 0.2, 0.1), Color.html(p["wood"]).darkened(0.15))
		lay.call(0.0, -0.28, 1.8, 0.36)
		out.solids.append([at * _kit.at(Vector3(0.0, 1.5, 0.0)), Vector3(4.6, 3.4, 1.1)])


## New tiles leaning on low boards in the sun. "at": [x, z, yaw], a board is 5 m long.
func _tiles_drying(p: Dictionary) -> void:
	var clay := Color.html(p["colour"])
	for place: Array in p["at"]:
		var at := _kit.at(Vector3(place[0], 0.0, place[1]), place[2])
		at.origin.y = _drawn_ground(at.origin)
		_kit.houses.append(at.origin)
		for x: float in [-2.1, 0.0, 2.1]:
			_kit.box(at * _kit.at(Vector3(x, -0.3, 0.0)), Vector3(0.4, 0.75, 0.8), _kit.vary(SkyKit.STONE, 0.1), 0.92)
		_kit.box(at * _kit.at(Vector3(0.0, 0.44, 0.0)), Vector3(5.0, 0.12, 0.9), SkyKit.WOODL)
		for i in 9:
			if _kit.r.randf() < 0.1: # one has been taken
				continue
			_kit.box(at * Transform3D(Basis(Vector3.FORWARD, 0.42), Vector3((i - 4) * 0.52 - 0.1, 0.54, _kit.r.randf_range(-0.04, 0.04))), Vector3(0.09, 0.62, 0.72), _kit.vary(clay, 0.1))


## A channel of split slate that led used dye from the vats to the island's edge; the stain is still in it.
func _gutter(p: Dictionary) -> void:
	var line: Array[Vector3] = []
	for i in p["through"].size() - 1:
		var a := RockShape.v2(p["through"][i])
		var b := RockShape.v2(p["through"][i + 1])
		var count := maxi(int(a.distance_to(b) / 1.9), 1)
		for k in count + (1 if i == p["through"].size() - 2 else 0):
			var on := a.lerp(b, float(k) / count)
			line.append(Vector3(on.x, _drawn_ground(Vector3(on.x, rock.ground(on.x, on.y, 20.0), on.y)), on.y))
			_walks.append(line[-1]) # no grass in it
	for i in line.size() - 1:
		var way := (line[i + 1] - line[i])
		if absf(way.y) > 1.2:
			continue
		var side := Vector3(-way.z, 0.0, way.x).normalized()
		var stain := Color.html(p["stain"]).lerp(Color.html(p["stone"]), 0.25 + 0.3 * _kit.r.randf())
		_kit.s.quad(line[i] + side * 0.42 + Vector3.UP * 0.16, line[i + 1] + side * 0.42 + Vector3.UP * 0.16, line[i + 1] - side * 0.42 + Vector3.UP * 0.16, line[i] - side * 0.42 + Vector3.UP * 0.16, stain)
		for edge: float in [-0.55, 0.55]:
			if _kit.r.randf() < 0.12: # nine years: some have fallen away
				continue
			_kit.box(_kit.at(line[i].lerp(line[i + 1], 0.5) + side * edge + Vector3.DOWN * 0.3, atan2(way.x, way.z) + _kit.r.randf_range(-0.05, 0.05)), Vector3(0.22, 0.72, way.length() * 0.96), _kit.vary(Color.html(p["stone"]), 0.08), 0.95)


## A round stone tank at a gully's foot: what rain leaves behind.
func _cistern(at: Vector3, size: float) -> void:
	_kit.houses.append(at)
	for i in 14:
		var angle := TAU * i / 14.0
		var on := at + Vector3(cos(angle), 0.0, sin(angle)) * size
		_kit.box(_kit.at(on + Vector3.DOWN, -angle + PI / 2.0), Vector3(TAU * size / 14.0 * 0.96, 2.3, 0.8), _kit.vary(SkyKit.STONE.lightened(0.12), 0.1), 0.94)
	for i in 14:
		var a := TAU * i / 14.0
		var b := TAU * (i + 1) / 14.0
		_kit.s.tri(at + Vector3(0.0, 0.9, 0.0), at + Vector3(cos(a) * size, 0.9, sin(a) * size), at + Vector3(cos(b) * size, 0.9, sin(b) * size), Color.html("#7fb0b4"))
	out.solids.append([_kit.at(at + Vector3.UP * 0.3), Vector3(size * 1.8, 2.0, size * 1.8)])


## Is a passage cut through the rock within `more` metres of here? Nothing hangs into a way that is flown.
func _in_passage(at: Vector3, more: float) -> bool:
	for one in rock.prims_of("chain"):
		if one.mode == "cut" and one.dist(at) < more:
			return true
	return false


## Heather and trees reach through the soil and hang out below the rim.
func _root(angle: float, y: float, long: float) -> void:
	var away := Vector3(cos(angle), 0.0, sin(angle))
	var side := Vector3(-away.z, 0.0, away.x)
	var at := rock.edge(angle, y, _reach()) - away * 0.8
	if Vector2(at.x, at.z).length() < 8.0 or _in_passage(at, 7.0):
		return
	var bark := Color.html("#6f5642")
	for branch in 3:
		var from := at
		var thick := 0.3 - branch * 0.07
		for i in 3:
			var to := from + (away * (0.9 - i * 0.6) + Vector3.DOWN * (0.5 + i * 0.35) + side * _kit.r.randf_range(-0.6, 0.6) + side * (branch - 1) * 0.5) * long * 0.28
			if not (i == 2 and _too_small("root tip")):
				_kit.rod(from, to, thick, thick * 0.62, bark, 3 if _too_small("root tip") else 4)
			from = to
			thick *= 0.62


## Turf that hangs over the rim in ragged blades.
func _lip(p: Dictionary) -> void:
	var grass := Color.html(_style["colours"]["grass_a"])
	var angle := 0.0
	var low := 0.3
	while angle < TAU:
		var a := rock.edge(angle, -1.6, _reach())
		var step := 1.7 / maxf(Vector2(a.x, a.z).length(), 10.0)
		var b := rock.edge(angle + step, -1.6, _reach())
		var away := Vector3(cos(angle), 0.0, sin(angle))
		angle += step
		if a.distance_to(b) > 3.5 or _near_deck(a, 1.0) or _kit.near_step(a, 1.0):
			continue
		var back_a := a - away * 2.2
		var back_b := b - away * 2.2
		back_a.y = rock.ground(back_a.x, back_a.z, 3.0) + 0.06
		back_b.y = rock.ground(back_b.x, back_b.z, 3.0) + 0.06
		if minf(back_a.y, back_b.y) < -3.0:
			continue
		var out_a := a + away * 0.7
		var out_b := b + away * 0.7
		out_a.y = back_a.y - 0.45
		out_b.y = back_b.y - 0.45
		var from := _kit.s.n.size()
		_kit.s.quad(back_b, back_a, out_a, out_b, grass)
		var hem := _kit.r.randf_range(0.15, 0.5) # an uneven hem, and a few long tongues over it
		var low_a := out_a + Vector3.DOWN * low
		low = hem
		var low_b := out_b + Vector3.DOWN * hem
		_kit.s.quad(out_b, out_a, low_a, low_b, grass.darkened(0.06))
		var cut := _kit.r.randf_range(0.3, 0.7)
		var long := _kit.r.randf_range(p["size"][0], p["size"][1]) * (1.0 if _kit.r.randf() < 0.35 else 0.4)
		_kit.s.tri(low_a.lerp(low_b, cut), low_a, low_a.lerp(low_b, cut * 0.4) + Vector3.DOWN * long, grass.darkened(0.06))
		_kit.s.tri(low_b, low_a.lerp(low_b, cut), low_a.lerp(low_b, 0.5 + cut * 0.4) + Vector3.DOWN * long * _kit.r.randf_range(0.3, 0.9), grass.darkened(0.06))
		for i in range(from, _kit.s.n.size()): # it takes the light of the turf above
			_kit.s.n[i] = Vector3.UP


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
	for view: Array in _style.get("views", []): # what the approach must see: [from x, z, to x, z, half width]
		var on := Vector2(at.x, at.z)
		if Geometry2D.get_closest_point_to_segment(on, Vector2(view[0], view[1]), Vector2(view[2], view[3])).distance_to(on) < view[4]:
			return true
	return false


func _on_ledge(hill: RockShape.Prim, level: int, angle: float, share: float) -> Vector3:
	var y := hill.floor_at(level, angle)
	if is_nan(y):
		return Vector3(0.0, NAN, 0.0)
	var next := hill.h
	for i in range(hill.lv.size() - 1, level, -1):
		if not is_nan(hill.floor_at(i, angle)):
			next = hill.floor_at(i, angle)
	var o := hill.axis(y)
	var r := lerpf(hill.reach(angle, y), hill.reach(angle, next), share)
	var at := Vector2(o.x + cos(angle) * r, o.y + sin(angle) * r)
	return Vector3(at.x, rock.ground(at.x, at.y, y + hill.at.y + 5.0), at.y)


## How far out the rock above a terrace begins.
func _wall_at(hill: RockShape.Prim, level: int, angle: float) -> float:
	for i in range(level + 1, hill.lv.size()):
		var high := hill.floor_at(i, angle)
		if not is_nan(high):
			return hill.reach(angle, high)
	return hill.r1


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


## What a household keeps by its door: "near" is where its house stands, "house" one that is built for it, "boxes" is packed or packed_few, "pegs" the
## board on the wall, "wall" a dry wall beside the house where its quilt can hang.
func _homes(p: Dictionary) -> void:
	for home: Dictionary in p["at"]:
		var near := Vector2(home["near"][0], home["near"][1])
		if home.has("house"): # [x, z, yaw, size]: set down last, so that no other house moves for it
			var its: Array = home["house"]
			var ground := Vector3(near.x, rock.ground(near.x, near.y, float(home["y"]) + 5.0), near.y)
			_kit.houses.append(ground)
			piece("house_small", _settled("house_small", _kit.at(ground, its[2], its[3])))
		var x := Transform3D()
		var least := INF
		for called: String in ["house_small", "house_tall"]:
			for at: Transform3D in out.pieces.get(called, []):
				var far := Vector2(at.origin.x, at.origin.z).distance_to(near)
				if far < least and absf(at.origin.y - float(home["y"])) < 5.0:
					least = far
					x = at
		var on := func(here: Vector3) -> Vector3:
			var at := x * here
			at.y = _drawn_ground(at)
			return at
		var yaw := x.basis.get_euler().y
		if home.has("boxes"):
			var spot: Vector3 = on.call(Vector3(1.55, 0.0, 3.4))
			for side: Vector3 in [Vector3(0.5, 0.0, 4.4), Vector3(2.6, 0.0, 4.4), Vector3(2.6, 0.0, 3.5)]:
				spot.y = minf(spot.y, on.call(side).y)
			piece(home["boxes"], _kit.at(spot, yaw))
		if home.has("pegs"):
			piece(home["pegs"], x * _kit.at(Vector3(-2.85, 0.0, 3.24)))
		if home.has("wall"):
			var wall: Array = home["wall"] # [x, z, yaw], seen from the house
			var foot: Vector3 = on.call(Vector3(wall[0], 0.0, wall[1]))
			var stands := _kit.at(foot, yaw + float(wall[2]))
			for side: float in [-1.2, 1.2]:
				stands.origin.y = maxf(stands.origin.y, _drawn_ground(stands * Vector3(side, 0.0, 0.0)))
			if not _too_small("wall"):
				_quilt_wall(stands)


## 3 m of dry stone, 1.4 m high and 0.4 m thick, with a flat top.
func _quilt_wall(x: Transform3D) -> void:
	for row in 5:
		var from := -1.5
		while from < 1.49:
			var long := minf(_kit.r.randf_range(0.45, 0.85), 1.5 - from)
			if 1.5 - from - long < 0.3:
				long = 1.5 - from
			var high := 1.0 if row == 0 else 0.35
			_kit.box(x * _kit.at(Vector3(from + long * 0.5, (row * 0.35 if row > 0 else -0.65), 0.0)), Vector3(long - 0.02, high - 0.015, 0.4 + _kit.r.randf_range(-0.03, 0.03)), _kit.vary(SkyKit.STONE.lightened(0.16), 0.09))
			from += long
		if row == 3:
			break
