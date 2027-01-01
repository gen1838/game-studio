class_name SkyWatchers
extends RefCounted
## People who stand along a way and look at something, with their banners: "way" [x, z] each, "count" people, "look"
## [x, z] where they look, "banners" how many, "side" how far beside the way these stand. Seen from 15 m and more.

const COATS := ["#3f5f7a", "#8a4038", "#b98a3e", "#6d6f4a", "#d8cdb4", "#7b5a6e", "#5b4a3c", "#93a3a0", "#a8624a"]
const SKIN := ["#e3b393", "#c98f68", "#a66d48", "#7d4f36"]
const HAIR := ["#3a2a22", "#6b4326", "#a9652f", "#d9c9a6", "#8d8a86"]
const BANNERS := ["#b8483a", "#d9a441", "#446f9c", "#efe6cf"]
const CLOTH := 0
const FLESH := 1
const LOCKS := 2
const ROUND := 7


static func make(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var way := m._curve(p["way"])
	var look := Vector3(p["look"][0], 0.0, p["look"][1])
	var long := way.get_baked_length()
	var stand: Array[Vector2] = []
	var tries := 0
	while stand.size() < int(p["count"]) and tries < 4000: # families: two to six close together, then a gap
		var along := kit.r.randf() * long
		for i in kit.r.randi_range(2, 6):
			tries += 1
			var here := along + kit.r.randf_range(-2.2, 2.2)
			if here < 0.0 or here > long or stand.size() >= int(p["count"]):
				continue
			var ahead := (way.sample_baked(minf(here + 0.5, long), true) - way.sample_baked(maxf(here - 0.5, 0.0), true)).normalized()
			var on := way.sample_baked(here, true) + ahead.orthogonal() * kit.r.randf_range(-1.9, 1.9)
			if stand.any(func(other: Vector2) -> bool: return other.distance_to(on) < 0.62):
				continue
			var at := _ground(m, on)
			if is_nan(at.y):
				continue
			stand.append(on)
			var to := look - at
			_person(kit, kit.at(at, atan2(to.x, to.z) + kit.r.randf_range(-0.4, 0.4), kit.r.randf_range(0.92, 1.1) * (0.66 if kit.r.randf() < 0.2 else 1.0)))
	for i in int(p.get("banners", 0)):
		var along := long * i / maxf(int(p["banners"]) - 1, 1.0)
		var ahead := (way.sample_baked(minf(along + 0.5, long), true) - way.sample_baked(maxf(along - 0.5, 0.0), true)).normalized()
		var side := ahead.orthogonal() * float(p.get("side", 2.0))
		var at := _ground(m, way.sample_baked(along, true) + side)
		if is_nan(at.y): # the rim runs in here
			at = _ground(m, way.sample_baked(along, true) + side * 0.5)
		if not is_nan(at.y):
			_banner(kit, at, Vector3(-ahead.y, 0.0, ahead.x), Color.html(BANNERS[i % BANNERS.size()]), Color.html(BANNERS[(i + 3) % BANNERS.size()]))


## The ground as drawn, or no number where it is steep or missing.
static func _ground(m: IslandMaker, on: Vector2) -> Vector3:
	var at := Vector3(on.x, m.rock.ground(on.x, on.y, 9.0), on.y)
	var high := m._drawn_ground(at)
	for q: Vector2 in [Vector2(0.5, 0.0), Vector2(-0.5, 0.0), Vector2(0.0, 0.5), Vector2(0.0, -0.5)]:
		var beside := Vector3(on.x + q.x, m.rock.ground(on.x + q.x, on.y + q.y, 9.0), on.y + q.y)
		if absf(m._drawn_ground(beside) - high) > 0.6 or beside.y < -4.0:
			return Vector3(0.0, NAN, 0.0)
	return Vector3(on.x, high, on.y)


static func _person(kit: SkyKit, x: Transform3D) -> void:
	var r := kit.r
	var coat := kit.vary(Color.html(COATS[r.randi() % COATS.size()]), 0.12)
	var below := kit.vary(Color.html(COATS[r.randi() % COATS.size()]), 0.12).darkened(0.25)
	var skin := Color.html(SKIN[r.randi() % SKIN.size()])
	var hair := Color.html(HAIR[r.randi() % HAIR.size()])
	var stout := r.randf_range(0.92, 1.22)
	kit.made_of(CLOTH)
	if r.randf() < 0.5: # a skirt
		_turned(kit, x, [[-0.1, 0.3, 0.28], [0.12, 0.31, 0.29], [0.9, 0.18 * stout, 0.16 * stout]], below)
	else:
		for side: float in [-0.1, 0.1]:
			_limb(kit, x, Vector3(side * 1.25, -0.1, 0.0), Vector3(side, 0.85, 0.0), 0.085, 0.115, below)
	_turned(kit, x, [[0.62, 0.25 * stout, 0.2 * stout], [0.95, 0.19 * stout, 0.16 * stout], [1.22, 0.235 * stout, 0.16 * stout], [1.36, 0.16, 0.12], [1.42, 0.06, 0.06]], coat)
	var hands: Array[Vector3] = []
	var pose := r.randf()
	for side: float in [-1.0, 1.0]:
		var from := Vector3(side * 0.22 * stout, 1.27, 0.0)
		var elbow := Vector3(side * 0.31 * stout, 1.0, 0.03)
		var hand := Vector3(side * 0.28 * stout, 0.76, 0.12)
		if pose < 0.22 or (pose < 0.5 and side > 0.0): # both arms up, or one
			elbow = Vector3(side * r.randf_range(0.36, 0.44), 1.46, 0.06)
			hand = Vector3(side * r.randf_range(0.26, 0.44), 1.82, 0.12)
		elif pose < 0.68 and side > 0.0: # against the sun
			elbow = Vector3(0.4, 1.38, 0.18)
			hand = Vector3(0.13, 1.64, 0.2)
		elif pose > 0.86: # folded
			elbow = Vector3(side * 0.31 * stout, 1.03, 0.06)
			hand = Vector3(side * -0.06, 1.1, 0.24)
		_limb(kit, x, from, elbow, 0.075, 0.06, coat)
		_limb(kit, x, elbow, hand, 0.06, 0.045, coat)
		hands.append(hand)
	kit.made_of(FLESH)
	_turned(kit, x, [[1.38, 0.055, 0.055], [1.46, 0.085, 0.09], [1.57, 0.125, 0.135], [1.68, 0.1, 0.11], [1.74, 0.02, 0.02]], skin)
	for hand in hands:
		_turned(kit, x.translated_local(hand), [[-0.055, 0.01, 0.01], [0.0, 0.055, 0.055], [0.06, 0.01, 0.01]], skin, 5)
	var worn := r.randf()
	if worn < 0.3: # a straw hat
		kit.made_of(CLOTH)
		_turned(kit, x, [[1.63, 0.3, 0.3], [1.68, 0.15, 0.15], [1.79, 0.12, 0.12], [1.81, 0.01, 0.01]], kit.vary(Color.html("#d8b976"), 0.08))
	elif worn < 0.5: # a cloth round the head
		kit.made_of(CLOTH)
		_turned(kit, x.translated_local(Vector3(0.0, 0.0, -0.035)), [[1.44, 0.1, 0.1], [1.58, 0.15, 0.145], [1.71, 0.12, 0.13], [1.78, 0.01, 0.01]], Color.html(BANNERS[r.randi() % BANNERS.size()]))
	else:
		kit.made_of(LOCKS)
		_turned(kit, x.translated_local(Vector3(0.0, 0.0, -0.04)), [[1.5 if worn < 0.75 else 1.36, 0.08, 0.06], [1.6, 0.145, 0.135], [1.71, 0.12, 0.13], [1.79, 0.01, 0.01]], hair)
	kit.made_of(-1)
	if pose < 0.5 and r.randf() < 0.45: # waves a cloth
		var from := x * (hands[1] + Vector3(0.0, 0.03, 0.0))
		var wind := SkyKit.WIND.normalized() * 0.75
		var tint := Color.html(BANNERS[r.randi() % BANNERS.size()])
		kit.c.quad(from, from + wind * 0.5 + Vector3(0.0, 0.12, 0.0), from + wind * 0.5 + Vector3(0.0, -0.3, 0.0), from + Vector3(0.0, -0.1, 0.0), tint)
		kit.c.quad(from + wind * 0.5 + Vector3(0.0, 0.12, 0.0), from + wind + Vector3(0.0, 0.05, 0.0), from + wind + Vector3(0.0, -0.4, 0.0), from + wind * 0.5 + Vector3(0.0, -0.3, 0.0), tint)


## A round body about its own middle: [height, half its width, half its depth] each, from below.
static func _turned(kit: SkyKit, x: Transform3D, rings: Array, colour: Color, n := ROUND) -> void:
	var at := func(ring: int, i: int) -> Vector3:
		var turn := TAU * i / n
		return x * Vector3(cos(turn) * rings[ring][1], rings[ring][0], sin(turn) * rings[ring][2])
	var out := func(ring: int, i: int) -> Vector3:
		var a: Array = rings[maxi(ring - 1, 0)]
		var b: Array = rings[mini(ring + 1, rings.size() - 1)]
		var turn := TAU * i / n
		return (x.basis * Vector3(cos(turn), (a[1] - b[1]) / maxf(b[0] - a[0], 0.01), sin(turn))).normalized()
	for ring in rings.size() - 1:
		for i in n:
			_face(kit, [at.call(ring, i), at.call(ring, i + 1), at.call(ring + 1, i + 1)], [out.call(ring, i), out.call(ring, i + 1), out.call(ring + 1, i + 1)], colour)
			_face(kit, [at.call(ring, i), at.call(ring + 1, i + 1), at.call(ring + 1, i)], [out.call(ring, i), out.call(ring + 1, i + 1), out.call(ring + 1, i)], colour)


static func _limb(kit: SkyKit, x: Transform3D, from: Vector3, to: Vector3, wide: float, thin: float, colour: Color) -> void:
	var up := (to - from).normalized()
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	_turned(kit, x * Transform3D(Basis(side, up, side.cross(up)), from), [[-0.02, wide, wide], [(to - from).length() + 0.02, thin, thin]], colour, 5)


static func _face(kit: SkyKit, at: Array, turned: Array, colour: Color) -> void:
	var middle: Vector3 = turned[0] + turned[1] + turned[2]
	var way := (at[2] - at[0] as Vector3).cross(at[1] - at[0])
	if way.length_squared() < 1e-12:
		return
	var order := [0, 1, 2] if way.dot(middle) > 0.0 else [0, 2, 1]
	for i: int in order:
		kit.s.v.append(at[i])
		kit.s.n.append(turned[i])
		kit.s.c.append(colour)


## A household's cloth on a tall pole, hung from a crossbar: `across` is the way that bar runs.
static func _banner(kit: SkyKit, at: Vector3, across: Vector3, colour: Color, band: Color) -> void:
	kit.wooden(true)
	kit.rod(at + Vector3.DOWN * 0.8, at + Vector3.UP * 11.2, 0.14, 0.09, SkyKit.WEATHERED_DARK, 7)
	kit.rod(at + Vector3.UP * 10.8 - across * 1.45, at + Vector3.UP * 10.8 + across * 1.45, 0.07, 0.07, SkyKit.WEATHERED_DARK, 6)
	kit.wooden(false)
	var out := SkyKit.WIND.normalized()
	var fields := [[0.0, 0.3, colour], [0.3, 0.42, band], [0.42, 0.7, colour], [0.7, 0.82, band], [0.82, 1.0, colour]]
	for field: Array in fields:
		for k in 3:
			var on := func(side: float, down: float) -> Vector3:
				var hem := 0.22 * absf(side) if down > 0.99 else 0.0
				return at + Vector3.UP * (10.72 - 4.2 * down + hem) + across * side * 1.3 + out * (0.25 + 0.7 * down * down)
			var a := -1.0 + k * 2.0 / 3.0
			var b := a + 2.0 / 3.0
			kit.c.quad(on.call(a, field[0]), on.call(b, field[0]), on.call(b, field[1]), on.call(a, field[1]), field[2])
