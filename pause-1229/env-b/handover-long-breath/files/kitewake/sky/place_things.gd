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
		"washing_masts": _washing_masts(m, p)
		"icicles": _icicles(m, p)
		"grain": _grain(m, p)
		"log_pile": _log_pile(m, p)
		"charcoal": _charcoal(m, p)
		"trunk_rope": _trunk_rope(m, p)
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
	for i in int(p["count"]) * 40:
		if made >= int(p["count"]):
			return
		var x := r.randf_range(p["x"][0], p["x"][1])
		var z := r.randf_range(p["z"][0], p["z"][1])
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


## Snow blown round each house and left behind it, against the walls that the wind does not reach. {"size": m}
static func _snow_drifts(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var lee := Vector3(SkyKit.WIND.x, 0.0, SkyKit.WIND.z).normalized()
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
	for i in ROUND:
		var j := (i + 1) % ROUND
		for k in 3:
			m._kit.s.quad(rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i], SNOW)
		m._kit.s.tri(top, rings[3][i], rings[3][j], SNOW)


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
