class_name SkyPlaceThings
extends RefCounted
## What only one island has: for IslandMaker, whose recipe names the "type". By environment.
##   bay_stair   stone steps along the wall of a round bay ("pit"), from ledge to ledge
##   round_stair wooden steps round a needle, on beams let into it
##   lamp_top    the high lamp in its small house
##   snow_pines  pines the wind has bent, with snow on their branches
##   icicles     in groups below the rim
##   grain       a field of ripe grain that follows the ground
##   log_pile, charcoal, trunk_rope

const SNOW := Color(0.93, 0.95, 0.99)
const ICE := Color(0.76, 0.86, 0.93)
const PINE := Color(0.27, 0.40, 0.33)


## True when `p` was one of these.
static func make(m: IslandMaker, p: Dictionary) -> bool:
	match p["type"]:
		"bay_stair": _bay_stair(m, p)
		"round_stair": _round_stair(m, p)
		"lamp_top": _lamp_top(m, p)
		"snow_pines": _snow_pines(m, p)
		"snow_drifts": _snow_drifts(m, p)
		"town": _town(m, p)
		"harbour_crane": _harbour_crane(m, p)
		"cargo_stacks": _cargo_stacks(m, p)
		"stalls": _stalls(m, p)
		"fields": _fields(m, p)
		"rubble": _rubble(m, p)
		"lane": _lane(m, p)
		"quilts": _quilts(m, p)
		"edge_path": _edge_path(m, p)
		"homesteads": _homesteads(m, p)
		"sack_poles": _sack_poles(m, p)
		"rim_wall": _rim_wall(m, p)
		"farmsteads": _farmsteads(m, p)
		"wall_greens": _wall_greens(m, p)
		"washing_masts": _washing_masts(m, p)
		"icicles": _icicles(m, p)
		"grain": _grain(m, p)
		"log_pile": _log_pile(m, p)
		"charcoal": _charcoal(m, p)
		"trunk_rope": _trunk_rope(m, p)
		"jory_camp": SkyCamp.camp(m)
		"jory_sits": SkyCamp.sitting(m)
		_: return false
	return true


## {"at": middle of the bay, "r": its wall there, "from": [angle, y], "to": [angle, y]}
static func _bay_stair(m: IslandMaker, p: Dictionary) -> void:
	var middle := RockShape.v2(p["at"])
	var a: Array = p["from"]
	var b: Array = p["to"]
	var turn := angle_difference(a[0], b[0])
	const PARTS := 24
	var walls: PackedFloat32Array = []
	for i in PARTS + 1:
		var angle: float = a[0] + turn * i / PARTS
		var y := lerpf(a[1], b[1], float(i) / PARTS) + 1.2
		var r: float = p["r"] - 7.0
		while r < p["r"] + 6.0 and m.rock.sdf(Vector3(middle.x + cos(angle) * r, y, middle.y + sin(angle) * r)) > 0.0:
			r += 0.25
		walls.append(r)
	for turns in 3: # people build straight along uneven rock
		for i in range(1, PARTS):
			walls[i] = minf(walls[i], (walls[i - 1] + walls[i + 1]) * 0.5)
	var on := func(share: float, out_by: float, y: float) -> Vector3:
		var angle: float = a[0] + turn * share
		var at := clampf(share, 0.0, 1.0) * PARTS
		var r := lerpf(walls[floori(at)], walls[ceili(at)], at - floorf(at)) - 0.9 - out_by
		return Vector3(middle.x + cos(angle) * r, y, middle.y + sin(angle) * r)
	m._treads(on, Vector2(a[1], b[1]), roundi((b[1] - a[1]) / IslandMaker.STEP), -signf(turn), -1.75, 4.0)


## {"axis": [x, z], "climb": [from y, to y], "start": angle, "grade": metres up for one along}
static func _round_stair(m: IslandMaker, p: Dictionary) -> void:
	var axis := RockShape.v2(p["axis"])
	var y: float = p["climb"][0]
	var angle: float = p["start"]
	const RISE := 0.26
	var kit := m._kit
	var i := 0
	var smooth := -1.0
	var ahead := func(turn: float, up: float) -> float:
		var r: float = p.get("far", 66.0)
		while r > 1.0 and m.rock.sdf(Vector3(axis.x + cos(turn) * r, up + 0.6, axis.y + sin(turn) * r)) > 0.2:
			r -= 0.4
		return r
	var last := Vector3.INF
	while y < p["climb"][1]:
		if i % 4 == 0:
			var most := 0.0
			for k in 4:
				most = maxf(most, ahead.call(angle + k * 0.05, y))
			smooth = most if smooth < 0.0 else lerpf(smooth, most, 0.5)
		var r := smooth + 0.75
		var way := Vector3(cos(angle), 0.0, sin(angle))
		var at := Vector3(axis.x, y, axis.y) + way * r
		kit.box(kit.at(at, -angle + PI / 2.0), Vector3(1.0, 0.12, 1.9), kit.vary(SkyKit.WOODL, 0.08))
		if i % 5 == 0:
			kit.beam(at + way * 0.8 - Vector3.UP * 0.1, at - way * 2.2 - Vector3.UP * 2.0, 0.22, SkyKit.WOOD)
			kit.beam(at + way * 0.85, at + way * 0.85 + Vector3.UP * 1.15, 0.13, SkyKit.WOOD)
			if last != Vector3.INF:
				kit.beam(last, at + way * 0.85 + Vector3.UP * 1.1, 0.1, Color(0.62, 0.5, 0.36))
			last = at + way * 0.85 + Vector3.UP * 1.1
			kit.steps_at.append(at)
		angle += float(p.get("way", 1.0)) * RISE / float(p["grade"]) / maxf(r, 2.0)
		y += RISE
		i += 1


## A lantern as large as a shed under a steep roof, on the highest pillars. The same height as the map's hill.
static func _lamp_top(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var at := RockShape.v3(p["at"])
	var top := m.rock.ground(at.x, at.z, at.y + 12.0)
	var base := Vector3(at.x, top, at.z)
	var x := kit.at(base, 0.3)
	kit.box(x * kit.at(Vector3(0, -2.5, 0)), Vector3(6.4, 2.9, 6.4), kit.vary(SkyKit.STONE), 0.96)
	for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		kit.beam(x * Vector3(q.x * 2.2, 0.2, q.y * 2.2), x * Vector3(q.x * 1.9, 6.2, q.y * 1.9), 0.42, SkyKit.WOOD)
		kit.beam(x * Vector3(q.x * 2.1, 3.0, q.y * 2.1), x * Vector3(q.x * -2.1 if q.x == q.y else q.x * 2.1, 3.0, q.y * 2.1 if q.x == q.y else q.y * -2.1), 0.2, SkyKit.WOOD)
	kit.box(x * kit.at(Vector3(0, 0.4, 0)), Vector3(2.0, 1.2, 2.0), kit.vary(SkyKit.STONE), 0.85)
	kit.box(x * kit.at(Vector3(0, 1.7, 0)), Vector3(2.3, 3.4, 2.3), SkyKit.LAMP)
	kit.box(x * kit.at(Vector3(0, 6.1, 0)), Vector3(6.2, 0.3, 6.2), SkyKit.WOOD)
	kit.box(x * kit.at(Vector3(0, 6.4, 0)), Vector3(6.0, 4.4, 6.0), Color(0.42, 0.36, 0.33), 0.08)
	m.out.solids.append([x * kit.at(Vector3(0, 5.0, 0)), Vector3(5.6, 10.0, 5.6)])
	kit.houses.append(base)


## {"count", "x", "z", "y", "slope", "size", "clear"}: as "scatter", see there. "least": from the axis of the needle.
static func _snow_pines(m: IslandMaker, p: Dictionary) -> void:
	var r := m._kit.r
	var made := 0
	var woods: Array[Vector2] = []
	for i in int(p.get("groups", 0)):
		woods.append(Vector2(r.randf_range(p["x"][0], p["x"][1]), r.randf_range(p["z"][0], p["z"][1])))
	for i in int(p["count"]) * 40:
		if made >= int(p["count"]):
			return
		var x := r.randf_range(p["x"][0], p["x"][1])
		var z := r.randf_range(p["z"][0], p["z"][1])
		if not woods.is_empty() and r.randf() < 0.85: # in groups with gaps between; a few stand alone
			var wood := woods[r.randi() % woods.size()]
			x = wood.x + r.randfn() * 6.5
			z = wood.y + r.randfn() * 6.5
		var y := m.rock.ground(x, z, float(p["y"][1]) + 3.0)
		var at := Vector3(x, y, z)
		if y < p["y"][0] or y > p["y"][1] or m._kit.near_house(at, p.get("clear", 6.0)) or m._kit.near_step(at, 2.0) or m._near_deck(at, 8.0) or m._in_lane(at):
			continue
		if absf(m.rock.ground(x + 0.8, z, y + 2.0) - y) + absf(m.rock.ground(x, z + 0.8, y + 2.0) - y) > float(p.get("slope", 1.0)):
			continue
		pine(m._kit, at, r.randf_range(p["size"][0], p["size"][1]))
		m._kit.houses.append(at)
		made += 1


static func pine(kit: SkyKit, at: Vector3, high: float, snow := true) -> void:
	var lean := SkyKit.WIND.normalized() * high * 0.13
	var green := kit.vary(PINE, 0.14)
	kit.rod(at - Vector3(0, 1.5, 0), at + Vector3(0, high * 0.55, 0) + lean * 0.3, high * 0.032, high * 0.016, SkyKit.WOOD, 6)
	const TIERS := 6
	for k in TIERS:
		var t := float(k) / TIERS
		var top := at + Vector3(0, high * lerpf(0.42, 1.0, t), 0) + lean * pow(lerpf(0.42, 1.0, t), 2.0)
		var wide := high * lerpf(0.235, 0.075, t) * kit.r.randf_range(0.9, 1.1)
		var drop := high * lerpf(0.23, 0.17, t)
		_skirt(kit, top, wide, drop, 9, lean * 0.16, green.darkened(0.16 * (1.0 - t)), 1.0)
		if snow:
			_skirt(kit, top + Vector3(0, high * 0.012, 0), wide * 0.74, drop * 0.66, 9, lean * 0.1, SNOW, 0.55)


## A cone whose edge hangs in points, open below, with a dark inside.
static func _skirt(kit: SkyKit, top: Vector3, wide: float, drop: float, points: int, lean: Vector3, colour: Color, whole: float) -> void:
	var turn := kit.r.randf() * TAU
	var ring: Array[Vector3] = []
	for i in points * 2:
		var angle := turn + TAU * i / (points * 2)
		var far := (1.0 if i % 2 == 0 else 0.66) * kit.r.randf_range(0.86, 1.12)
		ring.append(top + Vector3(cos(angle) * wide * far, -drop * (1.0 if i % 2 == 0 else 0.78) * lerpf(1.0, far, 0.3), sin(angle) * wide * far) + lean)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		kit.s.tri(top, a, b, colour)
		if whole == 1.0:
			kit.s.tri(top - Vector3(0, drop * 0.45, 0), b, a, colour.darkened(0.45))


## Groups of three to five where snow melts over the edge.
static func _icicles(m: IslandMaker, p: Dictionary) -> void:
	var r := m._kit.r
	for i in int(p["count"]):
		var angle := r.randf() * TAU
		for k in r.randi_range(3, 5):
			var edge := m.rock.edge(angle + k * 0.012 * r.randf_range(0.8, 1.6), r.randf_range(p["y"][0], p["y"][1]), 100.0)
			var from := edge - Vector3(cos(angle), 0.0, sin(angle)) * 0.25 + Vector3.UP * 0.2
			var long := r.randf_range(p["size"][0], p["size"][1]) * (1.0 if k == 1 else 0.6)
			m._kit.rod(from, from + Vector3.DOWN * long, long * 0.09, 0.01, ICE, 5)


## {"at": [x, z], "size": radius, "rows": metres between two, "bare": [[x, z, radius], ...] where nothing is sown}
static func _grain(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var middle := RockShape.v2(p["at"])
	var size: float = p["size"]
	var gap: float = p.get("rows", 1.7)
	var way := Vector2.from_angle(p.get("yaw", 0.3))
	var side := Vector2(-way.y, way.x)
	var gold := Color.html(p.get("colour", "#d9b24e"))
	var rows := int(size / gap)
	const LONG := 2.6
	for j in range(-rows, rows + 1):
		var along := -size
		var before: Array = []
		while along <= size:
			var on := middle + side * j * gap + way * along
			var edge := size * (1.0 + 0.16 * RockShape.n1.get_noise_2d((on - middle).angle() * 40.0, 7.0))
			var free := (on - middle).length() < edge
			for hole: Array in p.get("bare", []):
				free = free and on.distance_to(Vector2(hole[0], hole[1])) > hole[2]
			var here: Array = []
			if free:
				var y := m._drawn_ground(Vector3(on.x, m.rock.ground(on.x, on.y, 60.0), on.y))
				if absf(y - float(p["y"])) < 3.5 and not kit.near_house(Vector3(on.x, y, on.y), 4.0) and not kit.near_step(Vector3(on.x, y, on.y), -0.4):
					var high := 0.95 + kit.r.randf_range(-0.12, 0.12)
					var half := gap * 0.42
					for q: Array in [[-half, 0.0], [-half * 0.7, high], [half * 0.7, high], [half, 0.0]]:
						here.append(Vector3(on.x + side.x * q[0] + high * 0.12 * signf(q[1]), y + q[1], on.y + side.y * q[0]))
			if here.size() == 4 and before.size() == 4:
				var tone := gold.lightened(kit.r.randf_range(0.0, 0.12)) if j % 2 == 0 else gold.darkened(kit.r.randf_range(0.02, 0.1))
				kit.s.quad(before[0], here[0], here[1], before[1], tone.darkened(0.22))
				kit.s.quad(before[1], here[1], here[2], before[2], tone)
				kit.s.quad(before[2], here[2], here[3], before[3], tone.darkened(0.22))
			before = here
			along += LONG


static func _log_pile(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var at := RockShape.v2(p["at"])
	var y := m._drawn_ground(Vector3(at.x, m.rock.ground(at.x, at.y, float(p.get("y", 6.0)) + 4.0), at.y))
	var x := kit.at(Vector3(at.x, y, at.y), p.get("yaw", 0.0))
	var long: float = p.get("long", 9.0)
	for row in 3:
		for i in 5 - row:
			var middle := Vector3(0.0, 0.42 + row * 0.7, (i - (4 - row) * 0.5) * 0.84)
			var end := kit.r.randf_range(-0.5, 0.5)
			kit.rod(x * (middle + Vector3(-long * 0.5 + end, 0, 0)), x * (middle + Vector3(long * 0.5 + end, 0, 0)), 0.42, 0.34, kit.vary(Color(0.53, 0.41, 0.31), 0.12), 7)
	kit.houses.append(x.origin)


## A small covered heap that smokes for days: branches turn to charcoal in it.
static func _charcoal(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var at := RockShape.v2(p["at"])
	var y := m._drawn_ground(Vector3(at.x, m.rock.ground(at.x, at.y, float(p.get("y", 6.0)) + 4.0), at.y))
	var size: float = p.get("size", 2.6)
	var base := Vector3(at.x, y - 0.3, at.y)
	kit.rod(base, base + Vector3.UP * size * 0.55, size, size * 0.72, Color(0.36, 0.31, 0.30), 10)
	kit.rod(base + Vector3.UP * size * 0.55, base + Vector3.UP * size * 0.95, size * 0.72, size * 0.16, Color(0.42, 0.37, 0.35), 10)
	kit.houses.append(base)
	m.out.vents.append([base + Vector3.UP * size * 0.95, 0.6, "chimney"])


## Trunks come down on a rope from the ledge, which juts out far enough for them to hang free.
static func _trunk_rope(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var from := RockShape.v3(p["from"]) # on the ledge
	from.y = m.rock.ground(from.x, from.z, from.y + 6.0)
	var to := RockShape.v2(p["to"])
	var out_way := Vector3(to.x - from.x, 0.0, to.y - from.z).normalized()
	var tip := Vector3(to.x, from.y + 4.2, to.y)
	for q: float in [-1.0, 1.0]:
		var side := Vector3(-out_way.z, 0.0, out_way.x) * q
		kit.beam(from + side * 1.5 - out_way * 2.0 - Vector3.UP, from + side * 0.4 + Vector3.UP * 4.6, 0.4, SkyKit.WOOD)
		kit.beam(from + side * 1.5 + out_way * 1.5 - Vector3.UP, from + side * 0.4 + Vector3.UP * 4.6, 0.4, SkyKit.WOOD)
	kit.beam(from - out_way * 3.0 + Vector3.UP * 4.4, tip, 0.42, SkyKit.WOOD)
	var ground := m.rock.ground(to.x, to.y, 20.0)
	var hang := lerpf(ground, tip.y, 0.42)
	var rope := Color(0.80, 0.70, 0.52)
	kit.beam(Vector3(to.x, hang + 1.6, to.y), tip, 0.14, rope)
	var side := Vector3(-out_way.z, 0.0, out_way.x)
	for q: float in [-1.0, 1.0]:
		kit.beam(Vector3(to.x, hang + 1.6, to.y), Vector3(to.x, hang + 0.3, to.y) + side * q * 2.0, 0.1, rope)
	kit.rod(Vector3(to.x, hang, to.y) - side * 4.5, Vector3(to.x, hang, to.y) + side * 4.5, 0.42, 0.34, Color(0.53, 0.41, 0.31), 8)
	kit.houses.append(Vector3(to.x, ground, to.y))


## Snow blown round each house and left behind it, against the walls that the wind does not reach. People keep
## the ways out of their doors clear. {"size": m}
static func _snow_drifts(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var lee := Vector3(SkyKit.WIND.x, 0.0, SkyKit.WIND.z).normalized()
	var ways_out: Array[Vector3] = []
	for called: String in m.out.pieces:
		var door := _door(called)
		if not door.is_empty():
			for stands: Transform3D in m.out.pieces[called]:
				ways_out.append(_before(stands, door, 0.0, 0.2))
				ways_out.append(_before(stands, door, 0.0, 1.8))
	for solid: Array in m.out.solids.duplicate():
		var size: Vector3 = solid[1]
		var x: Transform3D = solid[0]
		if solid.size() > 2 or size.y < 3.0 or size.y > 9.0 or size.x > 14.0 or size.z > 14.0:
			continue
		for turn: float in [0.0, 1.05, -1.05]:
			var way := lee.rotated(Vector3.UP, turn)
			var own := x.basis.orthonormalized().inverse() * way
			var wall := minf(size.x * 0.5 / maxf(absf(own.x), 0.01), size.z * 0.5 / maxf(absf(own.z), 0.01))
			var on := x.origin + way * (wall + 0.2)
			var y := m.rock.ground(on.x, on.z, x.origin.y + 3.0)
			if absf(y - (x.origin.y - size.y * 0.5)) > 2.5 or kit.near_step(Vector3(on.x, y, on.z), 1.2):
				continue
			var big := float(p.get("size", 2.6)) * (1.0 if turn == 0.0 else 0.65) * kit.r.randf_range(0.8, 1.2)
			if ways_out.any(func(one: Vector3) -> bool: return Vector2(one.x - on.x, one.z - on.z).length() < big * 1.25 + 0.9 and absf(one.y - y) < 3.0):
				continue
			_mound(m, Vector3(on.x, y - 0.12, on.z), way, Vector3(big, big * 0.36, big * 1.25))


static func _mound(m: IslandMaker, at: Vector3, way: Vector3, size: Vector3) -> void:
	const ROUND := 12
	var side := way.cross(Vector3.UP)
	var rings: Array[Array] = []
	for k in 4:
		var up := k / 3.0 # 0 at the ground, 1 near the top
		var ring: Array[Vector3] = []
		for i in ROUND:
			var angle := TAU * i / ROUND
			var off := (way * cos(angle) * size.x + side * sin(angle) * size.z) * lerpf(1.0, 0.18, up)
			var on := at + off
			on.y = lerpf(m.rock.ground(on.x, on.z, at.y + 2.0) - 0.1, at.y + size.y, smoothstep(0.0, 1.0, up)) if absf(m.rock.ground(on.x, on.z, at.y + 2.0) - at.y) < 1.5 else at.y - 0.2 + size.y * smoothstep(0.0, 1.0, up)
			ring.append(on)
		rings.append(ring)
	var top := at + Vector3.UP * size.y * 1.04
	var first := m._kit.s.v.size()
	for i in ROUND:
		var j := (i + 1) % ROUND
		for k in 3:
			m._kit.s.quad(rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i], SNOW)
		m._kit.s.tri(top, rings[3][i], rings[3][j], SNOW)
	_no_moss(m, first)


## Washing across a way for kites, between two masts that stand clear of it. Nothing of it is solid.
## {"at": [x, z] its middle, "yaw": which way the lines run, "half": m to a mast, "lines": [heights], "size", "colours"}
static func _washing_masts(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var way := Vector3(sin(p.get("yaw", 0.0)), 0.0, cos(p.get("yaw", 0.0)))
	var top: float = p["lines"].max() + 1.6
	var ends: Array[Vector3] = []
	for q: float in [-1.0, 1.0]:
		var foot := RockShape.v3([p["at"][0], 0.0, p["at"][1]]) + way * q * (float(p["half"]) + 1.5)
		foot.y = m.rock.ground(foot.x, foot.z, top)
		var head := Vector3(foot.x, top, foot.z) - way * q * 1.5
		kit.rod(foot - Vector3.UP * 1.5, head, 0.34, 0.16, SkyKit.WOOD, 7)
		for turn: float in [0.6, -0.6]: # held from outside
			var stay := foot + (way * q).rotated(Vector3.UP, turn) * (top - foot.y) * 0.42
			stay.y = m.rock.ground(stay.x, stay.z, top)
			kit.beam(stay, head - Vector3.UP * 0.8, 0.09, Color(0.80, 0.70, 0.52))
		kit.houses.append(foot)
		ends.append(head)
	var colours: Array = p["colours"].map(func(c: String) -> Color: return Color.html(c))
	for y: float in p["lines"]:
		kit.washing(Vector3(ends[0].x, y, ends[0].z), Vector3(ends[1].x, y, ends[1].z), colours, p.get("size", 3.0))


## Houses shoulder to shoulder in arcs round a bay, above and behind each other.
## {"at": middle of the bay, "from", "to": angles, "rows": [{"r": m to the wall or, without one, to the back of the
## houses, "y": height, "wall": stands against rock, "out": looks away from the bay, "lane": m of a lane with washing
## over it}], "kinds": pieces in turn, "steam", "keep": [[x0, z0, x1, z1], ...] where nothing stands,
## "tubes": [{"through": [[x, y, z], ...], "r": m}] ways of kites that stay free, "earth": colour of the worn ground at
## doors, "leave": [[x, z], ...] places where no house stands}
static func _town(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var middle := RockShape.v2(p["at"])
	var kinds: Array = p["kinds"]
	var turn := 0
	for row: Dictionary in p["rows"]:
		var angle: float = row.get("from", p["from"])
		var last: float = row.get("to", p["to"])
		var together := kit.r.randi_range(4, 8)
		var since_line := 9.0
		while angle < last:
			if p.has("thin") and (angle < p["thin"][0] or angle > p["thin"][1]) and kit.r.randf() < 0.3: # the town ends in gardens
				angle += 7.0 / float(row["r"])
				continue
			var kind: String = kinds[turn % kinds.size()]
			turn += 1 + int(kit.r.randf() < 0.3)
			var size: Array = SkyPieces.about(kind)["size"]
			var scale := kit.r.randf_range(0.92, 1.08)
			var tall := 1.0
			if row.get("high", 0) > 0 and turn % int(row["high"]) == 0: # a few stand out above the roofs
				tall = 1.38
			var turned := kit.r.randf() < 0.16 # its gable to the neighbour
			var broad: float = (float(size[2 if turned else 0]) - 0.9) * scale
			var deep: float = float(size[0 if turned else 2]) * scale
			var half := broad * 0.5 / float(row["r"])
			var on := Vector2.from_angle(angle + half)
			var back: float = row["r"]
			var y: float = row["y"]
			if row.get("wall", false):
				back -= 7.0
				while back < float(row["r"]) + 6.0 and m.rock.sdf(Vector3(middle.x + on.x * back, y + 2.5, middle.y + on.y * back)) > 0.0:
					back += 0.3
			var out_by := 1.0 if row.get("out", false) else -1.0
			var flat := middle + on * (back + out_by * (deep * 0.5 - 0.3))
			var at := Vector3(flat.x, m.rock.ground(flat.x, flat.y, y + 4.0), flat.y)
			var way := Vector3(on.x, 0.0, on.y) * out_by # where its door looks
			var front := at + way * (deep * 0.5 + 1.5)
			angle += half * 2.0 + 0.1 / float(row["r"])
			if absf(at.y - y) > 1.8 or absf(m.rock.ground(front.x, front.z, y + 4.0) - y) > 2.0 or not _is_free(p, at) \
					or kit.near_house(at, 4.6) or kit.near_step(at, 3.4) or m._near_deck(at, 7.0):
				angle -= half * 1.5
				together = kit.r.randi_range(3, 6)
				continue
			at.y = minf(at.y, m.rock.ground(front.x, front.z, y + 4.0) + 0.25)
			var stands := _at_its_door(m, kind, kit.at(at, atan2(way.x, way.z) + (PI * 0.5 if turned else 0.0), scale).scaled_local(Vector3(1.0, tall, 1.0)))
			var steams := kit.r.randf() < float(p.get("steam", 0.35))
			if not _has_yard(m, kind, stands): # half a house further on there may be room
				angle -= half * 1.5
				continue
			at = stands.origin
			kit.houses.append(at)
			var dice: int = kit.r.state # what one house is given moves no other
			if not p.get("leave", []).any(func(one: Array) -> bool: return Vector2(at.x, at.z).distance_to(RockShape.v2(one)) < 1.5):
				m.piece(kind, stands, steams)
				_doorstep(m, kind, stands, p.get("earth", ""))
			kit.r.state = dice
			since_line += broad
			if since_line > float(p.get("lines", 15.0)) and row.has("lane"):
				since_line = 0.0
				var a := at + way * (deep * 0.5) + Vector3.UP * 5.2
				var b := at + way * (deep * 0.5 + float(row["lane"])) + Vector3.UP * 5.0
				kit.washing(a, b, ["#f3ead0", "#8fae84", "#6f8fb0", "#e9d9b0"].map(func(c: String) -> Color: return Color.html(c)), 1.25)
				_post_down(m, a)
				_post_down(m, b)
			together -= 1
			if together <= 0: # an alley
				together = kit.r.randi_range(3, 6)
				angle += float(p.get("alley", 1.5)) / float(row["r"])


static func _is_free(p: Dictionary, at: Vector3) -> bool:
	for one: Array in p.get("keep", []):
		if at.x > one[0] and at.z > one[1] and at.x < one[2] and at.z < one[3]:
			return false
	for tube: Dictionary in p.get("tubes", []):
		for i in tube["through"].size() - 1:
			for up: float in [0.0, 4.0, 8.5]:
				var on := at + Vector3.UP * up
				var near := Geometry3D.get_closest_point_to_segment(on, RockShape.v3(tube["through"][i]), RockShape.v3(tube["through"][i + 1]))
				if near.distance_to(on) < float(tube["r"]) + 5.0:
					return false
	return true


## The big cranes of a harbour: a mast on a stone foot, a jib, a wheel that steam turns, and a load in the air.
## {"at": [x, z], "yaw": where the jib points (0 = +Z), "high": m}
static func _harbour_crane(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var at := m._spot(p)
	var x := kit.at(at, p.get("yaw", 0.0))
	var h: float = p["high"]
	var wood := Color(0.50, 0.37, 0.25)
	var rope := Color(0.80, 0.70, 0.52)
	var foot := h * 0.26
	kit.box(x * kit.at(Vector3(0, -1.2, 0)), Vector3(foot, 2.6, foot), kit.vary(SkyKit.STONE), 0.92)
	for q: float in [-1.0, 1.0]: # two legs, side by side, tied together
		kit.beam(x * Vector3(q * foot * 0.36, 1.0, -h * 0.05), x * Vector3(q * h * 0.03, h * 0.86, 0), h * 0.045, wood)
		kit.beam(x * Vector3(q * foot * 0.36, 1.0, -h * 0.30), x * Vector3(q * h * 0.03, h * 0.70, -h * 0.02), h * 0.034, wood)
		kit.beam(x * Vector3(q * h * 0.035, h * 0.40, h * 0.02), x * Vector3(q * h * 0.012, h * 1.02, h * 0.66), h * 0.038, wood)
		kit.beam(x * Vector3(q * h * 0.03, h * 0.85, 0), x * Vector3(q * h * 0.02, h * 1.0, h * 0.62), 0.12, rope)
		kit.beam(x * Vector3(q * h * 0.03, h * 0.85, 0), x * Vector3(q * foot * 0.4, 1.2, -h * 0.34), 0.12, rope)
	for y: float in [0.28, 0.52, 0.76]:
		kit.beam(x * Vector3(-foot * 0.36 * (1.05 - y), h * y, -h * 0.03), x * Vector3(foot * 0.36 * (1.05 - y), h * y, -h * 0.03), h * 0.028, wood)
	for t: float in [0.25, 0.5, 0.75]:
		var on := Vector3(0, lerpf(h * 0.40, h * 1.02, t), lerpf(h * 0.02, h * 0.66, t))
		kit.beam(x * (on - Vector3(h * 0.035, 0, 0)), x * (on + Vector3(h * 0.035, 0, 0)), h * 0.02, wood)
	# the wheel, with a rim, spokes and an axle
	var hub := Vector3(0, h * 0.24, -h * 0.17)
	var big := h * 0.155
	kit.beam(x * (hub - Vector3(foot * 0.42, 0, 0)), x * (hub + Vector3(foot * 0.42, 0, 0)), h * 0.03, SkyKit.STONE.darkened(0.45))
	for i in 12:
		var a := TAU * i / 12.0
		var b := TAU * (i + 1) / 12.0
		for q: float in [-0.07, 0.07]:
			kit.beam(x * (hub + Vector3(q * h, cos(a) * big, sin(a) * big)), x * (hub + Vector3(q * h, cos(b) * big, sin(b) * big)), h * 0.022, wood.darkened(0.12))
			if i % 2 == 0:
				kit.beam(x * (hub + Vector3(q * h, 0, 0)), x * (hub + Vector3(q * h, cos(a) * big, sin(a) * big)), h * 0.014, wood)
		kit.beam(x * (hub + Vector3(-0.08 * h, cos(a) * big, sin(a) * big)), x * (hub + Vector3(0.08 * h, cos(a) * big, sin(a) * big)), h * 0.014, wood.lightened(0.1))
	# what hangs from it: a net full of sacks
	var tip := Vector3(0, h * 1.02, h * 0.66)
	var low := tip.y * float(p.get("hangs", 0.42))
	kit.beam(x * tip, x * Vector3(0, low + h * 0.09, tip.z), 0.14, rope)
	for i in 7:
		kit.ball(x * Vector3(cos(i * 2.4) * h * 0.035, low + (i % 3) * h * 0.022, tip.z + sin(i * 2.4) * h * 0.035), Vector3.ONE * h * 0.036, kit.vary(Color(0.83, 0.74, 0.56), 0.06), 7, 0.06)
	for i in 4:
		kit.beam(x * Vector3(0, low + h * 0.09, tip.z), x * Vector3(cos(i * PI / 2.0) * h * 0.06, low, tip.z + sin(i * PI / 2.0) * h * 0.06), 0.09, rope)
	kit.beam(x * tip, x * (hub + Vector3(0, big * 0.5, 0)), 0.12, rope)
	# its engine: a shed with a pipe
	var shed := x * kit.at(Vector3(foot * 0.95 * float(p.get("shed", 1.0)), -0.4, -h * 0.17))
	kit.box(shed, Vector3(3.4, 3.4, 4.2), Color(0.86, 0.74, 0.56))
	kit.box(shed * kit.at(Vector3(0, 3.4, 0)), Vector3(4.2, 1.7, 5.0), Color(0.70, 0.31, 0.22), 0.25)
	kit.rod(shed * Vector3(0.8, 3.0, -0.9), shed * Vector3(0.8, 7.2, -0.9), 0.42, 0.34, Color(0.36, 0.34, 0.36), 8)
	m.out.vents.append([shed * Vector3(0.8, 7.3, -0.9), 1.1, "chimney"])
	m.out.solids.append([x * kit.at(Vector3(0, h * 0.42, -h * 0.05)), Vector3(foot * 0.8, h * 0.88, h * 0.26)])
	m.out.solids.append([shed * kit.at(Vector3(0, 2.0, 0)), Vector3(3.6, 5.0, 4.4)])
	kit.houses.append(at)
	kit.houses.append(shed.origin)


## Boxes, bales, barrels and sacks as high as a man can lift them. {"at": [[x, z, yaw, m long, layers], ...]}
static func _cargo_stacks(m: IslandMaker, p: Dictionary) -> void:
	const LONG := 2.45
	const HIGH := 1.6
	var kit := m._kit
	for one: Array in p["at"]:
		var y := m._drawn_ground(Vector3(one[0], m.rock.ground(one[0], one[1], float(p.get("from", 160.0))), one[1]))
		var x := kit.at(Vector3(one[0], y, one[1]), one[2])
		var many := int(one[3])
		var dice := RandomNumberGenerator.new()
		dice.seed = hash([one[0], one[1]])
		if p.has("trodden"):
			_worn(m, x, many * LONG * 0.5 + 1.8, 3.4, Color.html(p["trodden"]))
			m.tilled.append([x.affine_inverse(), Vector3(many * LONG * 0.5 + 0.8, 3.0, 2.3), x.origin])
		for layer in 2:
			for i in many:
				for row in 2:
					var kind := "halfloaf_cargo_b" if layer == 1 and dice.randf() < 0.45 else "halfloaf_cargo_a"
					var on := Vector3((i - (many - 1) * 0.5) * LONG, layer * HIGH, (row - 0.5) * 1.72)
					m.piece(kind, x * kit.at(on, (PI if dice.randf() < 0.5 else 0.0) + dice.randf_range(-0.04, 0.04)))
		m.out.solids.append([x * kit.at(Vector3(0, HIGH, 0)), Vector3(many * LONG, HIGH * 2.0, 3.4)])
		kit.houses.append(x.origin)


## Market stalls under striped cloth, and hand carts, all lower than 3 m. {"at": [[x, z, yaw], ...], "carts": the same}
static func _stalls(m: IslandMaker, p: Dictionary) -> void:
	var i := 0
	for place: String in ["at", "carts"]:
		for one: Array in p.get(place, []):
			var y := m._drawn_ground(Vector3(one[0], m.rock.ground(one[0], one[1], 20.0), one[1]))
			var x := m._kit.at(Vector3(one[0], y, one[1]), one[2])
			if place == "at":
				m.piece("halfloaf_stall_" + ["a", "b", "c"][i % 3], x)
				m._kit.houses.append(x.origin)
			else:
				m.piece("halfloaf_cart" if i % 2 == 0 else "halfloaf_cart_empty", x)
			i += 1


## Creepers over the rock behind the houses. {"at": middle of the bay, "from", "to": angles, "walls": [[r, y at its top], ...],
## "gap": m between two, "long": [m, m], "colours"}
static func _wall_greens(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var middle := RockShape.v2(p["at"])
	for wall: Array in p["walls"]:
		var angle: float = p["from"]
		while angle < p["to"]:
			angle += float(p["gap"]) * kit.r.randf_range(0.5, 1.5) / float(wall[0])
			var on := Vector2.from_angle(angle)
			var r: float = float(wall[0]) - 9.0
			var y: float = float(wall[1]) - 1.2
			while r < float(wall[0]) + 8.0 and m.rock.sdf(Vector3(middle.x + on.x * r, y, middle.y + on.y * r)) > 0.0:
				r += 0.3
			if r >= float(wall[0]) + 8.0:
				continue
			var at := Vector3(middle.x + on.x * (r - 0.3), y + 1.4, middle.y + on.y * (r - 0.3))
			if kit.near_step(at, 2.0):
				continue
			var colours: Array = p["colours"]
			kit.creeper(at, Vector3(-on.x, 0.0, -on.y), kit.r.randf_range(p["long"][0], p["long"][1]), Color.html(colours[kit.r.randi() % colours.size()]))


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
				if [Vector2(start, a), Vector2(end, a), Vector2(start, b), Vector2(end, b)].any(func(q: Vector2) -> bool: return not free.call(middle + side * q.x + along * q.y)): # nor over the rim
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
					kit.s.quad(p1, p0, t0, t1, deep)
					kit.s.quad(t1, t0, u0, u1, own)
					kit.s.quad(u1, u0, q0, q1, deep)
					if k == 0 and what == "ripe":
						kit.s.quad(q0, u0, t0, p0, deep)
					if k == cuts - 1 and what == "ripe":
						kit.s.quad(p1, t1, u1, q1, deep)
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
		var stands := _at_its_door(m, house[2], kit.at(at, atan2(-off.x, -off.y)))
		at = stands.origin
		m.piece(house[2], stands, true)
		_doorstep(m, house[2], stands, p.get("earth", ""))
		var a := on + off * 3.0 + way * float(size[0]) * 0.5
		var b := a + way * 8.0
		var c := b + off * 10.0
		var d := c - way * (8.0 + float(size[0]))
		_low_wall(m, a + way * 3.0, b, 0.0)
		_low_wall(m, b, c, 0.0)
		_low_wall(m, c, d, 0.0)
		kit.houses.append(at)


## Fallen blocks where the terraces of a hill run out into its slope.
## {"axis": [x, z], "far": m from there, "heaps": [[angle, floor's height, blocks], ...]}
static func _rubble(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var axis := RockShape.v2(p["axis"])
	var stone := Color.html(p["colour"])
	for heap: Array in p["heaps"]:
		for i in int(heap[2]):
			var angle: float = heap[0] + kit.r.randfn(0.0, 0.07)
			var foot := m.rock.edge(angle, float(heap[1]) + 1.2, p["far"], axis)
			var away := Vector3(cos(angle), 0.0, sin(angle))
			var size := kit.r.randf_range(0.9, 1.7) * (1.7 if i % 5 == 0 else 1.0)
			var at := foot + away * (0.4 + absf(kit.r.randfn(0.0, 2.6)))
			at.y = m._drawn_ground(Vector3(at.x, m.rock.ground(at.x, at.z, foot.y + 3.0), at.z)) - size * 0.3
			if kit.near_house(at, 5.0) or kit.near_step(at, 0.4) or absf(at.y - foot.y) > 7.0:
				continue
			var lies := Transform3D(Basis.from_euler(Vector3(kit.r.randf_range(-0.7, 0.7), kit.r.randf() * TAU, kit.r.randf_range(-0.7, 0.7))), at)
			kit.box(lies, Vector3(size * kit.r.randf_range(1.0, 1.6), size, size * kit.r.randf_range(0.8, 1.2)), kit.vary(stone, 0.16), kit.r.randf_range(0.5, 0.8), size * 0.2)


## The ground as it is drawn, under a point near it.
static func _under(m: IslandMaker, at: Vector3) -> float:
	return m._drawn_ground(Vector3(at.x, m.rock.ground(at.x, at.z, at.y + 3.0), at.z))


## A house so high that one can walk in: the stone before its door lies a low step over the ground there, as drawn.
## Its walls go deep enough for a slope behind. "door" in pieces.json: [[x, z of that stone's front, half its width, yaw], ...]
static func _at_its_door(m: IslandMaker, kind: String, x: Transform3D) -> Transform3D:
	var door := _door(kind)
	if door.is_empty():
		return x
	var high := -INF
	for side: float in [-0.8, 0.0, 0.8]:
		for out_by: float in [0.1, 0.5]:
			high = maxf(high, _under(m, _before(x, door, side * float(door[2]), out_by)))
	if absf(high - x.origin.y) > 3.5:
		push_warning("%s at %s: the ground at its door is %.1f m away" % [kind, x.origin.round(), high - x.origin.y])
		return x
	x.origin.y = high + 0.16 - 0.05 * x.basis.get_scale().y
	return x


## Whether one can walk out of the door: no edge of a terrace, nothing steeper than its steps, no ramp of a street over it.
static func _has_yard(m: IslandMaker, kind: String, x: Transform3D) -> bool:
	var door := _door(kind)
	if door.is_empty():
		return true
	for side: float in [-0.9, 0.0, 0.9]:
		for i in 13:
			var out_by := 0.3 + 0.2 * i
			var on := _before(x, door, side * float(door[2]), out_by)
			var falls := on.y - _under(m, on)
			if falls > 0.2 + 0.45 * out_by or falls < (-0.12 if out_by < 0.6 else -0.35):
				return false
	var out_there := _before(x, door, 0.0, 1.0)
	return not m.ramps.any(func(one: Vector3) -> bool: return one.distance_to(out_there) < 2.6)


static func _door(kind: String) -> Array:
	var doors: Array = SkyPieces.about(kind).get("door", [])
	return [] if doors.is_empty() else doors[0]


## A place before a door: metres to its side and out from its stone.
static func _before(x: Transform3D, door: Array, side: float, out_by: float) -> Vector3:
	return x * (Vector3(door[0], 0.05, door[1]) + Basis(Vector3.UP, door[3]) * Vector3(side, 0.0, out_by))


## Snow stays on the side of a roof that the wind does not reach. "snow_side" in pieces.json says where a house has it,
## [x, z] in the house's own metres, and "other_side" names the same house with the snow on the other side.
static func _in_lee(kind: String, x: Transform3D) -> String:
	var about := SkyPieces.about(kind)
	if not about.has("snow_side"):
		return kind
	var side := x.basis * Vector3(about["snow_side"][0], 0.0, about["snow_side"][1])
	return about["other_side"] if side.dot(SkyKit.WIND) < 0.0 else kind


## What feet leave before a door: worn earth, a few flagstones, and steps where the ground falls away.
static func _doorstep(m: IslandMaker, kind: String, x: Transform3D, earth: String) -> void:
	var door := _door(kind)
	if door.is_empty() or earth == "":
		return
	var kit := m._kit
	var dice := RandomNumberGenerator.new() # its own, so that nothing else on the island moves
	dice.seed = hash(x.origin.round())
	var half: float = door[2]
	var turn := (x.basis.orthonormalized() * Basis(Vector3.UP, door[3])).orthonormalized()
	var sill := _before(x, door, 0.0, 0.0).y
	const RISE := 0.17
	const TREAD := 0.34
	var out_by := 0.0 # where the last step ends
	for i in 8: # all the way out: the ground may fall again after a level piece
		var from := TREAD * i
		var low := INF
		for side: float in [-0.8, 0.0, 0.8]:
			for ahead: float in [0.1, 0.3, 0.5]:
				low = minf(low, _under(m, _before(x, door, side * half, from + ahead)))
		if sill - low < 0.08:
			sill = low
			continue
		sill = maxf(sill - RISE, low + 0.03)
		var on := _before(x, door, 0.0, from + TREAD * 0.5)
		on.y = low - 0.3
		var first := kit.s.v.size()
		kit.box(Transform3D(turn, on), Vector3(half * 2.0 + 0.5, sill - on.y, TREAD + 0.04), Color(0.72, 0.69, 0.62).darkened(dice.randf() * 0.08))
		_no_moss(m, first)
		out_by = from + TREAD
	var middle := _before(x, door, 0.0, out_by + 0.75)
	_worn(m, Transform3D(turn, middle), half + 0.7, 1.35, Color.html(earth))
	m.tilled.append([Transform3D(turn, middle).affine_inverse(), Vector3(half + 0.5, 3.0, 1.2), middle])
	for i in 3:
		var on := _before(x, door, dice.randf_range(-0.45, 0.45) * half + (0.2 if i % 2 == 0 else -0.2), out_by + 0.36 + i * 0.62)
		_slab(m, on, dice.randf_range(0.27, 0.38), dice)


## A flat stone in the ground, with an uneven edge.
static func _slab(m: IslandMaker, at: Vector3, size: float, dice: RandomNumberGenerator) -> void:
	const CORNERS := 6
	var bag := m._kit.s
	var colour := Color(0.74, 0.71, 0.64).darkened(dice.randf() * 0.12)
	var y := _under(m, at) + 0.12
	var ring: Array[Vector3] = []
	for i in CORNERS:
		var way := Vector2.from_angle(TAU * (i + dice.randf_range(-0.2, 0.2)) / CORNERS) * size * dice.randf_range(0.85, 1.15)
		ring.append(Vector3(at.x + way.x * 1.2, y, at.z + way.y))
	var first := bag.v.size()
	for i in CORNERS:
		var a := ring[i]
		var b := ring[(i + 1) % CORNERS]
		bag.tri(Vector3(at.x, y, at.z), a, b, colour)
		bag.quad(a, a + Vector3(0.0, -0.2, 0.0), b + Vector3(0.0, -0.2, 0.0), b, colour.darkened(0.2))
	_no_moss(m, first)


## A triangle whose corners have colours of their own, seen from above.
static func _blend(m: IslandMaker, at: Array[Vector3], colours: Array[Color]) -> void:
	var bag := m._kit.s
	var way := (at[2] - at[0]).cross(at[1] - at[0])
	if way.length_squared() < 1e-8:
		return
	if way.y < 0.0:
		at = [at[0], at[2], at[1]]
		colours = [colours[0], colours[2], colours[1]]
		way = -way
	bag.v.append_array(at)
	bag.n.append_array([way.normalized(), way.normalized(), way.normalized()])
	bag.c.append_array(colours)
	_no_moss(m, bag.v.size() - 3)


## Corners of earth, snow and the stones in them, from `from` on: on an island in snow, or with "clay_earth", no moss grows there.
static func _no_moss(m: IslandMaker, from: int) -> void:
	var bag := m._kit.s as SkySoftKit.SoftBag
	if bag != null and (m._style.has("snow") or m._style.has("clay_earth")):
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


## Bare earth that fades into the meadow.
static func _worn(m: IslandMaker, x: Transform3D, wide: float, long: float, earth: Color) -> void:
	const RAYS := 12
	var grass := Color.html(m._style["colours"]["grass_a"])
	var middle := Vector3(x.origin.x, _under(m, x.origin) + 0.1, x.origin.z)
	var rings: Array[Array] = [[], []]
	for i in RAYS:
		var way := Vector2.from_angle(TAU * i / RAYS)
		var far := 1.0 + 0.3 * RockShape.n1.get_noise_2d(way.x * 40.0 + middle.x * 7.0, way.y * 40.0 + middle.z * 7.0)
		for j in 2:
			var share := far * (0.72 if j == 0 else 1.15)
			var on := x * Vector3(way.x * wide * share, 0.0, way.y * long * share)
			on.y = _under(m, on) + (0.09 if j == 0 else 0.02)
			if absf(on.y - middle.y) > 0.9: # no earth hangs over an edge
				on = middle.lerp(on, 0.3)
				on.y = _under(m, on) + 0.03
			rings[j].append(on)
	for i in RAYS:
		var k := (i + 1) % RAYS
		_blend(m, [middle, rings[0][i], rings[0][k]] as Array[Vector3], [earth, earth, earth] as Array[Color])
		_blend(m, [rings[0][i], rings[1][i], rings[1][k]] as Array[Vector3], [earth, grass, grass] as Array[Color])
		_blend(m, [rings[0][i], rings[1][k], rings[0][k]] as Array[Vector3], [earth, grass, earth] as Array[Color])


## The posts of a washing line are 5 m long (SkyKit.washing). Where the ground lies lower, they go on down to it.
static func _post_down(m: IslandMaker, top: Vector3) -> void:
	var ground := _under(m, top - Vector3.UP * 5.0) - 0.4
	if ground < top.y - 4.95:
		m._kit.beam(Vector3(top.x, ground, top.z), top - Vector3.UP * 4.9, 0.16, SkyKit.WOODL)


## Where a street meets a low ledge its earth lies as a ramp before it, no steeper than one can push a cart.
static func _ramped(m: IslandMaker, rows: Array[Array]) -> void:
	const MOST := 0.7 # m from one row to the next, which are 1.8 m apart
	var last := rows.size() - 1
	for k in range(1, 5):
		var ground := rows.map(func(row: Array) -> float: return row[k].y)
		for order: Array in [range(1, last + 1), range(last - 1, -1, -1)]:
			for i: int in order:
				var from: int = i - 1 if order[0] == 1 else i + 1
				if absf(ground[from] - ground[i]) < 3.5:
					rows[i][k].y = maxf(rows[i][k].y, rows[from][k].y - MOST)
	for row: Array in rows: # and level enough from side to side
		var high: float = maxf(maxf(row[1].y, row[2].y), maxf(row[3].y, row[4].y))
		for k in range(1, 5):
			if high - row[k].y < 3.5:
				row[k].y = maxf(row[k].y, high - 0.5)
			if row[k].y > m._drawn_ground(row[k]) + 0.3:
				m.ramps.append(row[k])


## A street of trodden earth between houses. Unlike "street" it has no drawn line at its sides: the earth thins out
## into the grass. {"colour", "wide": m, "through": [[x, z], ...], "houses"}. Earth has to stay greyer than wood, or the new
## look paints it as boards (SkySoftKit.kind_of).
static func _lane(m: IslandMaker, p: Dictionary) -> void:
	var through: Array = p["through"]
	var curve := Curve2D.new()
	for i in through.size():
		var pull := (RockShape.v2(through[mini(i + 1, through.size() - 1)]) - RockShape.v2(through[maxi(i - 1, 0)])) / 6.0 if i > 0 and i < through.size() - 1 else Vector2.ZERO
		curve.add_point(RockShape.v2(through[i]), -pull, pull)
	var earth := Color.html(p["colour"])
	var grass := Color.html(m._style["colours"]["grass_a"])
	var half: float = p.get("wide", 3.6) * 0.5
	var count := ceili(curve.get_baked_length() / 1.8)
	var rows: Array[Array] = []
	var tones: Array[Array] = []
	for i in count + 1:
		var along := curve.get_baked_length() * i / count
		var on := curve.sample_baked(along, true)
		var way := (curve.sample_baked(along + 0.5, true) - curve.sample_baked(along - 0.5, true)).normalized()
		var side := Vector2(-way.y, way.x)
		var left := half * (1.0 + 0.35 * RockShape.n1.get_noise_2d(on.x * 5.0, on.y * 5.0))
		var right := half * (1.0 + 0.35 * RockShape.n1.get_noise_2d(on.x * 5.0 + 90.0, on.y * 5.0))
		var fade := (1.6 if m._style.has("snow") else 1.0) * (0.7 + 0.5 * absf(RockShape.n1.get_noise_2d(on.x * 23.0, on.y * 23.0 + 40.0)))
		var row: Array[Vector3] = []
		var tone: Array[Color] = []
		for off: float in [-left - fade, -left, -left * 0.45, right * 0.45, right, right + fade]:
			var here := Vector3(on.x + side.x * off, 0.0, on.y + side.y * off)
			here.y = m.rock.ground(here.x, here.z, 20.0) if i == 0 else (rows[i - 1][2] as Vector3).y
			var rim := off < -left or off > right
			here.y = m._drawn_ground(here)
			for beside: float in [-0.9, 0.9]: # the edge of a ledge may lie between two rows
				var near := m._drawn_ground(here + Vector3(way.x, 0.0, way.y) * beside)
				if not rim and near > here.y + 0.5 and near < here.y + 3.5:
					here.y = near
			here.y += 0.02 if rim else 0.12
			row.append(here)
			var trodden := earth.lightened(0.10) if absf(off) < minf(left, right) * 0.5 else earth
			tone.append(grass if rim else trodden.darkened(0.06 * RockShape.n1.get_noise_2d(here.x * 11.0, here.z * 11.0) + 0.03))
		rows.append(row)
		tones.append(tone)
		var middle := (row[2] + row[3]) * 0.5
		m._walks.append(middle)
		if i % 2 == 0:
			m._kit.steps_at.append(middle)
		if i % 3 == 1: # no tufts grow on it
			var floor_ := Transform3D(Basis(Vector3.UP, atan2(way.x, way.y)), middle)
			m.tilled.append([floor_.affine_inverse(), Vector3(half * 0.95, 3.0, 2.8), middle])
	_ramped(m, rows)
	for i in count:
		for k in 5:
			_blend(m, [rows[i][k], rows[i + 1][k], rows[i + 1][k + 1]] as Array[Vector3], [tones[i][k], tones[i + 1][k], tones[i + 1][k + 1]] as Array[Color])
			_blend(m, [rows[i][k], rows[i + 1][k + 1], rows[i][k + 1]] as Array[Vector3], [tones[i][k], tones[i + 1][k + 1], tones[i][k + 1]] as Array[Color])
	for end: Array in [rows[0], rows[-1]]: # it ends round, or runs into the earth it leads to
		_worn(m, Transform3D(Basis.IDENTITY, (end[2] + end[3]) * 0.5), half * 1.3, half * 1.3, earth)
	_lane_houses(m, p, curve, half)


## Houses along a lane whose doors look onto it: "houses" is [metres along, side, kind] each, where side -1 is left and
## 1 right as one walks from the first point. "leave": [[x, z], ...] places where none stands.
static func _lane_houses(m: IslandMaker, p: Dictionary, curve: Curve2D, half: float) -> void:
	var kit := m._kit
	for house: Array in p.get("houses", []):
		var on := curve.sample_baked(house[0], true)
		var way := (curve.sample_baked(house[0] + 2.0, true) - curve.sample_baked(house[0] - 2.0, true)).normalized()
		var off := Vector2(-way.y, way.x) * float(house[1])
		var flat := on + off * (half + 5.6)
		var at := Vector3(flat.x, m.rock.ground(flat.x, flat.y, 20.0), flat.y)
		var yaw := atan2(-off.x, -off.y)
		if not m._stands(at, yaw, 1.2, 1.1):
			push_warning("lane: no level ground for a house at %s" % at)
			continue
		var kind: String = "house_tall" if house[2] == "tall" else "house_small"
		var own: Array = m._style.get("houses", {}).get(kind, [])
		if not own.is_empty():
			m._turns[kind] = m._turns.get(kind, -1) + 1
			kind = own[m._turns[kind] % own.size()]
		var stands := _at_its_door(m, kind, kit.at(at, yaw + kit.r.randf_range(-0.08, 0.08), 1.05))
		kind = _in_lee(kind, stands)
		kit.houses.append(stands.origin)
		var dice: int = kit.r.state # what one house is given moves no other
		if not p.get("leave", []).any(func(one: Array) -> bool: return Vector2(at.x, at.z).distance_to(RockShape.v2(one)) < 1.5):
			m.piece(kind, stands, fposmod(at.x * 0.618 + at.z * 0.377, 1.0) < float(p.get("steam", 0.4)))
			m._beside(kind, stands)
			_doorstep(m, kind, stands, p.get("earth", ""))
		kit.r.state = dice


## A trodden path along the edge of a round bay, with a rail before the drop. No kite stops at it.
## {"at": middle of the bay, "r": about where its edge is, "parts": [[from, to], ...] angles, "colour", "wide"}
static func _edge_path(m: IslandMaker, p: Dictionary) -> void:
	const GAP := 3.2
	var kit := m._kit
	var middle := RockShape.v2(p["at"])
	var dice := RandomNumberGenerator.new()
	dice.seed = 71
	for part: Array in p["parts"]:
		var count := int((part[1] - part[0]) * float(p["r"]) / GAP)
		var edge: Array[Vector3] = []
		for i in count + 1:
			var on := Vector2.from_angle(lerpf(part[0], part[1], float(i) / count))
			var found := Vector3.INF
			for step in 36: # from the open air inwards, to the first ground of the town's own height
				var flat := middle + on * (float(p["r"]) - 6.0 + step * 0.5)
				var ground := m._drawn_ground(Vector3(flat.x, 0.0, flat.y))
				var behind := middle + on * (float(p["r"]) - 5.2 + step * 0.5)
				if ground < -0.01 and ground > -4.0 and absf(m._drawn_ground(Vector3(behind.x, 0.0, behind.y)) - ground) < 0.5:
					found = Vector3(flat.x, ground, flat.y)
					break
			edge.append(found)
		var through := []
		var last := Vector3.INF
		for i in count + 1:
			if edge[i] == Vector3.INF:
				last = Vector3.INF
				continue
			var away := (Vector2(edge[i].x, edge[i].z) - middle).normalized()
			if i % 3 == 0:
				through.append([edge[i].x + away.x * 3.0, edge[i].z + away.y * 3.0])
			var foot := _under(m, edge[i] + Vector3(away.x, 0.0, away.y) * 0.9)
			var post := Vector3(edge[i].x + away.x * 0.9, foot, edge[i].z + away.y * 0.9)
			if m._near_deck(post, 2.0) or kit.near_step(post, -0.5):
				last = Vector3.INF
				continue
			var top := post + Vector3(dice.randf_range(-0.05, 0.05), dice.randf_range(1.0, 1.15), dice.randf_range(-0.05, 0.05))
			kit.beam(post - Vector3.UP * 0.4, top, 0.16, SkyKit.WOODL)
			if last != Vector3.INF and last.distance_to(top) < GAP * 1.8:
				kit.beam(last - Vector3.UP * 0.12, top - Vector3.UP * 0.12, 0.1, SkyKit.WOODL)
				kit.beam(last - Vector3.UP * 0.58, top - Vector3.UP * 0.58, 0.08, SkyKit.WOODL)
			last = top
		if through.size() > 2:
			_lane(m, {"through": through, "wide": p["wide"], "colour": p["colour"]})


## Houses here and there on the ground and on the terraces, every door towards one place and with a way out.
## {"kinds": [...], "count", "x", "z", "y": [from, to], "face": [x, z], "clear": m apart, "slope", "steam", "earth", "seed",
## "leave": [[x, z], ...] places where no house stands}
static func _homesteads(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var before: int = kit.r.state
	var dice := RandomNumberGenerator.new() # its own: what is given to one house moves no other thing
	dice.seed = int(p["seed"])
	var made := 0
	for i in int(p["count"]) * 120:
		if made >= int(p["count"]):
			break
		var x := dice.randf_range(p["x"][0], p["x"][1])
		var z := dice.randf_range(p["z"][0], p["z"][1])
		var turn := dice.randf_range(-0.3, 0.3)
		var scale := dice.randf_range(0.95, 1.1)
		var y := m.rock.ground(x, z, float(p["y"][1]) + 4.0)
		var at := Vector3(x, y, z)
		if y < p["y"][0] or y > p["y"][1] or kit.near_house(at, p["clear"]) or kit.near_step(at, 5.0) or m._near_deck(at, 8.0) or m._in_lane(at) \
				or absf(m.rock.ground(x + 1.5, z, y + 4.0) - y) + absf(m.rock.ground(x, z + 1.5, y + 4.0) - y) > p["slope"]:
			continue
		var yaw := atan2(float(p["face"][0]) - x, float(p["face"][1]) - z) + turn
		var kind: String = p["kinds"][made % p["kinds"].size()]
		if not m._stands(at, yaw, 1.6, 1.1):
			continue
		var stands := _at_its_door(m, kind, kit.at(at, yaw, scale))
		if absf(stands.origin.y - y) > 1.6 or not _has_yard(m, kind, stands):
			continue
		kit.houses.append(stands.origin)
		made += 1
		if p.get("leave", []).any(func(one: Array) -> bool: return Vector2(x, z).distance_to(RockShape.v2(one)) < 1.5):
			continue
		m.piece(kind, stands, fposmod(x * 0.618 + z * 0.377, 1.0) < float(p["steam"]))
		m._beside(kind, stands)
		_doorstep(m, kind, stands, p["earth"])
	if made < int(p["count"]):
		push_warning("homesteads: room for %d of %d" % [made, p["count"]])
	kit.r.state = before


## Leaning poles from which sacks hang over the rim, each with a pennant in the wind. Nothing tall may grow round them.
## {"at": [[x, z, turn in degrees], ...]}
static func _sack_poles(m: IslandMaker, p: Dictionary) -> void:
	for one: Array in p["at"]:
		var at := Vector3(one[0], 0.0, one[1])
		at.y = m._drawn_ground(Vector3(at.x, m.rock.ground(at.x, at.z, 160.0), at.z))
		var x := m._kit.at(at, deg_to_rad(one[2]))
		m.piece("sack_hanger", x)
		m.piece("sack_pennant", m._kit.at(x * Vector3(0.0, 14.45, -0.94), -0.245)) # with the wind, as every flag here
		for r: float in [0.0, 9.0, 18.0, 25.0]:
			for i in 10:
				m._kit.houses.append(at + Vector3(r, 0.0, 0.0).rotated(Vector3.UP, TAU * i / 10.0))
