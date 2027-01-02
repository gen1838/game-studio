class_name SkyCamp
extends RefCounted
## Jory's camp on his ledge, flight 23. Hurt, he could not climb: he threw a loop of his kite's tail line over the horn and
## hauled up the broken half of his cross spar with the sail still laced to it. The line's other end is tied to the tail of
## the kite, which leans on the rock with the rest of its sail as a roof, and holds it there. By props.

## Metres for one step of the drawing project/characters/kitewake/kites.cjs, where these corners are.
const M := 0.0145
const NOSE := Vector2(0, -260)
const LEFT := Vector2(-250, -30)
const TAIL := Vector2(0, 190)
const CROSS := Vector2(0, -30)
const WHITE := Color(0.985, 0.965, 0.92)
## The kitchen's red check after years of sun and gravy.
const CHECK := Color(0.72, 0.49, 0.40)
const BOW := Color(0.42, 0.55, 0.60)
const LINE := Color(0.34, 0.26, 0.19)
const SPAR := Color(0.47, 0.33, 0.22)
## The torn piece: metres along its spar and down.
const TORN: Array[Vector2] = [Vector2(-1.7, 0), Vector2(2.6, 0), Vector2(2.5, 1.5), Vector2(2.05, 1.8), Vector2(2.1, 2.7), Vector2(1.4, 2.4), Vector2(1.2, 3.5),
		Vector2(0.65, 3.1), Vector2(0.35, 4.4), Vector2(-0.3, 3.7), Vector2(-0.7, 4.7), Vector2(-1.1, 3.8), Vector2(-1.7, 4.1), Vector2(-1.5, 2.2)]
## Where the spar hangs, and the way its sail faces: to whoever comes round Doorstep from the east.
const HORN := Vector3(-1.1, 11.8, -6.2)
const FACE := Vector3(0.8, 0, 0.6)


static func camp(m: IslandMaker) -> void:
	var tail := _shelter(m)
	_signal(m, tail)


## Where the kite leans: {"foot": its nose on the ground, "east", "out": ways along its lower edge and away from the rock,
## "rise": the way up along its sail, "seat": where he sits}. The first place where nothing of it is in the rock and its tail touches it.
static func _place(m: IslandMaker) -> Dictionary:
	for turn: float in [0.9, 0.7, 0.5, 1.1, 0.3, 1.3, 0.1]:
		var out := Vector3(sin(turn), 0, cos(turn))
		var east := Vector3(out.z, 0, -out.x)
		for step in 50:
			var foot := Vector3(-1.0, 2.0, -8.0) + out * (1.5 + step * 0.15) - east * 2.9
			var seat := foot + east * 5.5 - out * 0.9
			var low := INF
			var high := -INF
			for i in 6:
				var y := m._drawn_ground(foot + east * i * 0.99)
				low = minf(low, y)
				high = maxf(high, y)
			seat.y = m._drawn_ground(seat)
			if high - low > 0.55 or low < -1.0 or absf(seat.y - high) > 0.6:
				continue
			foot.y = lerpf(low, high, 0.6) + 0.05
			for k in 14:
				var lean := 0.6 + k * 0.05
				var found := {"foot": foot, "east": east, "out": out, "rise": Vector3.UP * sin(lean) - out * cos(lean), "seat": seat}
				var free := true
				for p: Vector2 in [TAIL, TAIL.lerp(CROSS, 0.5), CROSS, CROSS.lerp(NOSE, 0.5), TAIL.lerp(LEFT, 0.5), CROSS.lerp(LEFT, 0.5)]:
					free = free and m.rock.sdf(_on(found, p)) > 0.1
				if free and m.rock.sdf(_on(found, TAIL)) < 0.45:
					return found
	push_error("Jory's camp: no place for the kite")
	return {"foot": Vector3.ZERO, "east": Vector3.RIGHT, "out": Vector3.BACK, "rise": Vector3.UP, "seat": Vector3.ZERO}


static func _on(place: Dictionary, p: Vector2) -> Vector3:
	var along := (LEFT - NOSE).normalized()
	var up := Vector2(-along.y, along.x)
	if up.dot(CROSS - NOSE) < 0.0:
		up = -up
	return place["foot"] + (place["east"] * (p - NOSE).dot(along) + place["rise"] * (p - NOSE).dot(up)) * M


## The kite on its left front edge, its tail against the rock. Gives the place of the tail.
static func _shelter(m: IslandMaker) -> Vector3:
	var kit := m._kit
	var place := _place(m)
	var out: Vector3 = place["out"]
	var on := func(p: Vector2) -> Vector3: return _on(place, p)
	var face := (place["east"] as Vector3).cross(place["rise"]).normalized()
	if face.dot(out) < 0.0:
		face = -face
	var sag := func(p: Vector2) -> Vector3: # full between its spars, blown in by the wind
		return on.call(p) - face * 0.0011 * M * absf(p.x) * minf(absf(p.y - CROSS.y), 120.0) * 1.6
	for sail: Array in [[NOSE, CROSS, LEFT], [LEFT, CROSS, TAIL], [NOSE, Vector2(38, -215), Vector2(22, -170), Vector2(64, -150), Vector2(30, -110), Vector2(52, -70), CROSS]]: # the last is what is left of the torn half
		_sew(kit, sail, 38.0, CROSS, face, sag, func(p: Vector2) -> Color:
			var odd := (floori(p.x / 76.0) + floori((p.y - CROSS.y) / 76.0)) % 2 == 0
			return Color(CHECK if odd else WHITE, 0.0))
	var rod := func(a: Vector2, b: Vector2, wide: float, thin: float, colour: Color) -> void:
		kit.rod(on.call(a) + face * 0.04, on.call(b) + face * 0.04, wide, thin, colour, 6)
	kit.wooden(true)
	rod.call(NOSE, TAIL, 0.075, 0.06, SPAR)
	rod.call(LEFT, CROSS + Vector2(44, 6), 0.06, 0.07, SPAR)
	rod.call(CROSS + Vector2(40, 2), CROSS + Vector2(72, -6), 0.045, 0.006, SPAR.lightened(0.35)) # where it broke
	rod.call(CROSS + Vector2(40, 9), CROSS + Vector2(60, 16), 0.035, 0.006, SPAR.lightened(0.35))
	kit.wooden(false)
	kit.made_of(0)
	rod.call(NOSE, LEFT, 0.03, 0.03, LINE)
	rod.call(LEFT, TAIL, 0.03, 0.03, LINE)
	kit.ball(on.call(CROSS) + face * 0.06, Vector3.ONE * 0.13, LINE, 6)
	kit.made_of(-1)
	for i in 5: # stones on the edge that lies on the ground, so that the wind does not take it
		var at: Vector3 = on.call(NOSE.lerp(LEFT, 0.04 + i * 0.23)) + out * 0.1
		at.y = m._drawn_ground(Vector3(at.x, 1.0, at.z)) - 0.08
		kit.box(kit.at(at, i * 1.3), Vector3(0.62, 0.36 + 0.07 * (i % 3), 0.46), Color(0.63, 0.57, 0.50), 0.78, 0.04)
	return on.call(TAIL)


static func _signal(m: IslandMaker, tail: Vector3) -> void:
	var kit := m._kit
	var way := Vector3(FACE.z, 0, -FACE.x)
	var ring: Array[Vector3] = []
	for i in 12:
		var turn := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 12.0)
		var far := 0.2
		while far < 3.0 and m.rock.sdf(HORN + turn * far) < 0.1:
			far += 0.05
		ring.append(HORN + turn * far)
	var out := 0.0
	for s: float in [-0.8, -0.4, 0.0, 0.4, 0.8]: # the spar lies against the rock's face
		var far := 0.2
		while far < 3.5 and m.rock.sdf(HORN + way * s + FACE * far) < 0.14:
			far += 0.05
		out = maxf(out, far)
	var middle := HORN + FACE * out
	kit.wooden(true)
	kit.rod(middle - way * 1.85, middle + way * 2.75, 0.085, 0.06, SPAR, 6)
	kit.rod(middle - way * 1.8, middle - way * 2.25 + Vector3.UP * 0.1, 0.05, 0.006, SPAR.lightened(0.35), 5) # the other side of the break
	kit.wooden(false)
	kit.made_of(0)
	for i in 12: # the loop round the horn, which takes the spar in
		var ends := [ring[i], ring[(i + 1) % 12]]
		kit.rod(ends[0], ends[1], 0.05, 0.05, LINE, 5)
	for s: float in [-0.2, 0.2]:
		kit.rod(middle + way * s - FACE * 0.25 + Vector3.UP * 0.12, middle - way * s + FACE * 0.1 - Vector3.UP * 0.1, 0.05, 0.05, LINE, 5)
	for i in 8: # lacing
		kit.ball(middle + way * (-1.6 + i * 0.58), Vector3(0.12, 0.13, 0.12), LINE, 5)
	# The tail line with its bows, from the spar's end down to the kite.
	var from := middle + way * 2.6
	var last := from
	for i in range(1, 9):
		var t := i / 8.0
		var next := from.lerp(tail, t) + SkyKit.WIND * 0.7 * sin(t * PI)
		kit.rod(last, next, 0.035, 0.035, LINE, 5)
		last = next
	kit.made_of(-1)
	var wild := kit.c.v.size()
	for i in [2, 3, 4, 5, 6]:
		var t: float = i / 8.0
		var at := from.lerp(tail, t) + SkyKit.WIND * 0.7 * sin(t * PI)
		for side: float in [-1.0, 1.0]:
			var tip := at + Vector3(0.1, 0.12 * side, 0) + way * side * 0.55
			kit.c.tri(at, tip + Vector3.UP * 0.24, tip - Vector3.UP * 0.24, Color(BOW, 0.3))
	var wind := SkyKit.WIND.normalized()
	_sew(kit, TORN, 0.3, Vector2.ZERO, FACE, func(p: Vector2) -> Vector3:
		var t := p.y
		return middle + way * p.x + Vector3.DOWN * (t * 0.94) + wind * (0.1 * t + 0.06 * t * t) + FACE * (0.1 + sin(p.x * 2.1 + t * 1.5) * 0.11 * t),
		func(p: Vector2) -> Color:
			var odd := p.y > 3.0 and p.x < 0.3 and (floori(p.x / 0.6) + floori(p.y / 0.6)) % 2 == 0
			return Color(CHECK if odd else WHITE, clampf(p.y / 3.6, 0.0, 1.0)))
	if kit.c is SkySoftKit.SoftBag:
		(kit.c as SkySoftKit.SoftBag).wild.append_array([wild, kit.c.v.size()])


## Cloth in the shape of `outline`, in squares of `cell` counted from `from`, each bent by `on` and coloured by `colour`, whose alpha says how free it is.
## Its normals look to the `front`: on the far side of the light a cloth shades itself in stripes.
static func _sew(kit: SkyKit, outline: Array, cell: float, from: Vector2, front: Vector3, on: Callable, colour: Callable) -> void:
	var shape := PackedVector2Array(outline)
	var room := Rect2(shape[0], Vector2.ZERO)
	for p in shape:
		room = room.expand(p)
	var turned := func(p: Vector2) -> Vector3:
		var h := cell * 0.2
		var way := ((on.call(p + Vector2(h, 0)) - on.call(p - Vector2(h, 0))) as Vector3).cross(on.call(p + Vector2(0, h)) - on.call(p - Vector2(0, h))).normalized()
		return way if way.dot(front) > 0.0 else -way
	for i in range(floori((room.position.x - from.x) / cell), ceili((room.end.x - from.x) / cell)):
		for k in range(floori((room.position.y - from.y) / cell), ceili((room.end.y - from.y) / cell)):
			var a := from + Vector2(i, k) * cell
			var tint: Color = colour.call(a + Vector2.ONE * cell * 0.5)
			for part: PackedVector2Array in Geometry2D.intersect_polygons(shape, PackedVector2Array([a, a + Vector2(cell, 0), a + Vector2(cell, cell), a + Vector2(0, cell)])):
				for one in Geometry2D.triangulate_polygon(part):
					var p := part[one]
					kit.c.v.append(on.call(p))
					kit.c.n.append(turned.call(p))
					kit.c.c.append(Color(tint, (colour.call(p) as Color).a))


## Until Jory has a figure of his own: one of the watchers, seated, one leg stretched out. Beside its east end, out of the wind.
static func sitting(m: IslandMaker) -> void:
	var kit := m._kit
	var place := _place(m)
	var to: Vector3 = place["east"] * 0.35 + place["out"]
	var x := kit.at(place["seat"], atan2(to.x, to.z)).translated_local(Vector3(0, -0.56, 0))
	var coat := Color.html(SkyWatchers.COATS[2])
	var below := Color.html(SkyWatchers.COATS[6])
	kit.made_of(SkyWatchers.CLOTH)
	SkyWatchers._turned(kit, x, [[0.56, 0.22, 0.2], [0.72, 0.24, 0.2], [0.95, 0.19, 0.16], [1.22, 0.235, 0.16], [1.36, 0.16, 0.12], [1.42, 0.06, 0.06]], coat)
	for limb: Array in [[Vector3(-0.11, 0.7, 0.08), Vector3(-0.16, 1.05, 0.42), 0.11, 0.09, below], [Vector3(-0.16, 1.05, 0.42), Vector3(-0.16, 0.6, 0.62), 0.09, 0.07, below],
			[Vector3(0.11, 0.69, 0.08), Vector3(0.2, 0.65, 0.95), 0.11, 0.075, below], [Vector3(-0.22, 1.27, 0), Vector3(-0.3, 1.02, 0.14), 0.075, 0.06, coat],
			[Vector3(-0.3, 1.02, 0.14), Vector3(-0.15, 1.08, 0.36), 0.06, 0.045, coat], [Vector3(0.22, 1.27, 0), Vector3(0.3, 1.0, 0.05), 0.075, 0.06, coat], [Vector3(0.3, 1.0, 0.05), Vector3(0.18, 0.8, 0.28), 0.06, 0.045, coat]]:
		SkyWatchers._limb(kit, x, limb[0], limb[1], limb[2], limb[3], limb[4])
	kit.made_of(SkyWatchers.FLESH)
	SkyWatchers._turned(kit, x, [[1.38, 0.055, 0.055], [1.46, 0.085, 0.09], [1.57, 0.125, 0.135], [1.68, 0.1, 0.11], [1.74, 0.02, 0.02]], Color.html(SkyWatchers.SKIN[0]))
	kit.made_of(SkyWatchers.LOCKS)
	SkyWatchers._turned(kit, x.translated_local(Vector3(0, 0, -0.04)), [[1.5, 0.08, 0.06], [1.6, 0.145, 0.135], [1.71, 0.12, 0.13], [1.79, 0.01, 0.01]], Color.html(SkyWatchers.HAIR[1]))
	kit.made_of(-1)
