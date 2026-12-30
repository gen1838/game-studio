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
		"quilts": _quilts(m, p)
		"bent_pines": _bent_pines(m, p)
		"rim_wall": _rim_wall(m, p)
		"farmsteads": _farmsteads(m, p)
		"wall_greens": _wall_greens(m, p)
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


## Houses shoulder to shoulder in arcs round a bay, above and behind each other.
## {"at": middle of the bay, "from", "to": angles, "rows": [{"r": m to the wall or, without one, to the back of the
## houses, "y": height, "wall": stands against rock, "out": looks away from the bay, "lane": m of a lane with washing
## over it}], "kinds": pieces in turn, "steam", "keep": [[x0, z0, x1, z1], ...] where nothing stands,
## "tubes": [{"through": [[x, y, z], ...], "r": m}] ways of kites that stay free}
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
			kit.houses.append(at)
			m.piece(kind, kit.at(at, atan2(way.x, way.z) + (PI * 0.5 if turned else 0.0), scale).scaled_local(Vector3(1.0, tall, 1.0)), kit.r.randf() < float(p.get("steam", 0.35)))
			since_line += broad
			if since_line > float(p.get("lines", 15.0)) and row.has("lane"):
				since_line = 0.0
				var a := at + way * (deep * 0.5) + Vector3.UP * 5.2
				var b := at + way * (deep * 0.5 + float(row["lane"])) + Vector3.UP * 5.0
				kit.washing(a, b, ["#f3ead0", "#c9554a", "#6f8fb0", "#e9d9b0"].map(func(c: String) -> Color: return Color.html(c)), 1.25)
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
	var kit := m._kit
	for one: Array in p["at"]:
		var y := m._drawn_ground(Vector3(one[0], m.rock.ground(one[0], one[1], float(p.get("from", 160.0))), one[1]))
		var x := kit.at(Vector3(one[0], y, one[1]), one[2])
		var many := int(float(one[3]) / 1.7)
		for layer in int(one[4]):
			for i in many - layer:
				for row in 2:
					if layer > 0 and kit.r.randf() < 0.16:
						continue
					var on := Vector3((i - (many - layer - 1) * 0.5) * 1.7, layer * 1.42 - 0.1, (row - 0.5) * 1.75)
					var what := kit.r.randf()
					if what < 0.62:
						kit.box(x * kit.at(on, kit.r.randf_range(-0.09, 0.09)), Vector3(1.55, 1.42, 1.6), kit.vary(SkyKit.WOODL, 0.16))
					elif what < 0.8:
						kit.rod(x * on, x * (on + Vector3.UP * 1.42), 0.72, 0.68, kit.vary(Color(0.52, 0.36, 0.24), 0.1), 9)
					else:
						kit.box(x * kit.at(on), Vector3(1.6, 1.36, 1.65), kit.vary(Color(0.86, 0.72, 0.42), 0.08), 0.86)
		if p.has("trodden"):
			m._patch(x, float(one[3]) * 0.5 + 1.6, 3.6, Color.html(p["trodden"]), 0.12, 18)
		if float(one[3]) > 6.0: # a cloth over one end
			var cloth := Color.html(["#c9554a", "#6f8fb0", "#d9b24e"][kit.r.randi() % 3])
			kit.box(x * kit.at(Vector3(float(one[3]) * 0.3, float(one[4]) * 1.42 - 1.0, 0)), Vector3(3.2, 0.95, 3.9), cloth, 0.82)
		m.out.solids.append([x * kit.at(Vector3(0, float(one[4]) * 0.71, 0)), Vector3(float(one[3]), float(one[4]) * 1.42, 3.4)])
		kit.houses.append(x.origin)


## Market stalls under striped cloth, and hand carts, all lower than 3 m. {"at": [[x, z, yaw], ...], "carts": the same}
static func _stalls(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var i := 0
	for one: Array in p["at"]:
		var y := m._drawn_ground(Vector3(one[0], m.rock.ground(one[0], one[1], 20.0), one[1]))
		var x := kit.at(Vector3(one[0], y, one[1]), one[2])
		var cloth := Color.html(["#c9554a", "#d9b24e", "#6f8fb0", "#7f9a62"][i % 4])
		for q: Vector2 in [Vector2(-1.5, -0.9), Vector2(1.5, -0.9), Vector2(1.5, 0.9), Vector2(-1.5, 0.9)]:
			kit.beam(x * Vector3(q.x, -0.2, q.y), x * Vector3(q.x, 2.05 if q.y > 0.0 else 2.6, q.y), 0.11, SkyKit.WOOD)
		for k in 6: # stripes
			var a := -1.8 + k * 0.6
			var tone := cloth if k % 2 == 0 else Color(0.95, 0.91, 0.80)
			kit.s.quad(x * Vector3(a, 2.68, -1.15), x * Vector3(a + 0.6, 2.68, -1.15), x * Vector3(a + 0.6, 2.0, 1.35), x * Vector3(a, 2.0, 1.35), tone)
			kit.s.quad(x * Vector3(a, 2.0, 1.35), x * Vector3(a + 0.6, 2.0, 1.35), x * Vector3(a + 0.6, 1.72, 1.4), x * Vector3(a, 1.72, 1.4), tone.darkened(0.08))
		kit.box(x * kit.at(Vector3(0, 0.0, 0.5)), Vector3(3.0, 0.95, 0.9), kit.vary(SkyKit.WOODL, 0.1))
		for k in 5:
			kit.ball(x * Vector3(-1.2 + k * 0.6, 1.08, 0.5), Vector3(0.27, 0.2, 0.3), [Color(0.83, 0.62, 0.30), Color(0.72, 0.34, 0.22), Color(0.88, 0.80, 0.58)][(k + i) % 3], 6)
		kit.houses.append(x.origin)
		i += 1
	for one: Array in p.get("carts", []):
		var y := m._drawn_ground(Vector3(one[0], m.rock.ground(one[0], one[1], 20.0), one[1]))
		var x := kit.at(Vector3(one[0], y, one[1]), one[2])
		kit.box(x * kit.at(Vector3(0, 0.62, 0)), Vector3(1.5, 0.5, 2.3), kit.vary(SkyKit.WOODL, 0.1), 1.12)
		for q: float in [-1.0, 1.0]:
			kit.rod(x * Vector3(q * 0.82, 0.55, 0), x * Vector3(q * 0.94, 0.55, 0), 0.58, 0.58, SkyKit.WOOD, 10)
			kit.beam(x * Vector3(q * 0.5, 0.8, 1.1), x * Vector3(q * 0.42, 0.15, 2.6), 0.1, SkyKit.WOOD)
		for k in 4:
			kit.ball(x * Vector3((k % 2 - 0.5) * 0.7, 1.25, -0.55 + (k / 2) * 0.95), Vector3(0.42, 0.34, 0.5), kit.vary(Color(0.83, 0.74, 0.56), 0.06), 7, 0.06)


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
		m.piece(house[2], kit.at(at, atan2(-off.x, -off.y)), true)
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
			var lies := Transform3D(Basis.from_euler(Vector3(kit.r.randf_range(-0.35, 0.35), kit.r.randf() * TAU, kit.r.randf_range(-0.35, 0.35))), at)
			kit.box(lies, Vector3(size * kit.r.randf_range(1.0, 1.6), size, size * kit.r.randf_range(0.8, 1.2)), kit.vary(stone, 0.12), 0.8, size * 0.1)


## Quilts airing: over long rails, and out of the gables of every house. Nobody lives here who could need so many.
## {"rails": [[x, z, x, z], ...], "houses": {"<piece>": [m the wall stands from the middle, m high the quilt hangs]}, "colours"}
static func _quilts(m: IslandMaker, p: Dictionary) -> void:
	const WIDE := 1.7
	var kit := m._kit
	var tones: Array[Color] = []
	for one: String in p["colours"]:
		tones.append(Color.html(one))
	for rail: Array in p["rails"]:
		var from := Vector2(rail[0], rail[1])
		var to := Vector2(rail[2], rail[3])
		var count := maxi(1, int(from.distance_to(to) / (WIDE + 0.35)))
		var tops: Array[Vector3] = []
		for i in count + 1:
			var on := from.lerp(to, float(i) / count)
			var y := m._drawn_ground(Vector3(on.x, m.rock.ground(on.x, on.y, 12.0), on.y))
			tops.append(Vector3(on.x, y + 1.75, on.y))
			kit.beam(Vector3(on.x, y - 0.5, on.y), tops[i], 0.16, SkyKit.WOOD)
		for i in count:
			var a := tops[i]
			var b := tops[i + 1]
			if absf(a.y - b.y) > 1.2:
				continue
			kit.beam(a, b, 0.12, SkyKit.WOODL)
			if kit.r.randf() < 0.08:
				continue
			var way := (b - a).normalized()
			var side := way.cross(Vector3.UP).normalized()
			var middle := (a + b) * 0.5 + Vector3.UP * 0.1
			_quilt(kit, middle, way, (side * 0.16 + Vector3.DOWN).normalized(), WIDE, kit.r.randf_range(1.0, 1.35), tones)
			_quilt(kit, middle, way, (side * -0.16 + Vector3.DOWN).normalized(), WIDE, kit.r.randf_range(0.8, 1.3), tones)
	for called: String in p["houses"]:
		var wall: Array = p["houses"][called]
		for at: Transform3D in m.out.pieces.get(called, []):
			for end: float in [1.0, -1.0]:
				for off: float in [-1.1, 1.1]:
					if kit.r.randf() < 0.22:
						continue
					var top := at * Vector3(off, float(wall[1]) + kit.r.randf_range(-0.15, 0.15), end * (float(wall[0]) + 0.14))
					var way := (at.basis * Vector3.RIGHT).normalized()
					var out_by := (at.basis * Vector3(0.0, 0.0, end)).normalized()
					kit.beam(top - way * 0.95 + out_by * 0.1, top + way * 0.95 + out_by * 0.1, 0.09, SkyKit.WOOD)
					_quilt(kit, top + out_by * 0.1, way, (out_by * 0.05 + Vector3.DOWN).normalized(), 1.5, kit.r.randf_range(1.5, 2.0), tones)


## One quilt of patches that hangs from `top`.
static func _quilt(kit: SkyKit, top: Vector3, way: Vector3, down: Vector3, wide: float, long: float, tones: Array[Color]) -> void:
	var out_by := way.cross(-down).normalized()
	var first := kit.r.randi() % tones.size()
	var other := (first + 1 + kit.r.randi() % (tones.size() - 1)) % tones.size()
	for i in 3:
		for j in 3:
			var on := top + way * wide * ((i - 1) / 3.0) + down * long * ((j + 1) / 3.0)
			var tone := tones[first if (i + j) % 2 == 0 else other]
			kit.box(Transform3D(Basis(way, -down, out_by), on), Vector3(wide / 3.0, long / 3.0, 0.13), kit.vary(tone, 0.05))


## Young pines tied down so that they grow into ribs, and a rack of finished ribs beside them.
## {"at": [x, z], "yaw": where they bend to, "count", "rack": [x, z, yaw]}
static func _bent_pines(m: IslandMaker, p: Dictionary) -> void:
	const BOW := 2.5
	var kit := m._kit
	var middle := RockShape.v2(p["at"])
	var way := Vector3(sin(p["yaw"]), 0.0, cos(p["yaw"]))
	var side := way.cross(Vector3.UP)
	var bark := Color(0.40, 0.29, 0.21)
	for i in int(p["count"]):
		var on := Vector3(middle.x, 0.0, middle.y) + side * (i - (int(p["count"]) - 1) * 0.5) * 2.4
		on.y = m._drawn_ground(Vector3(on.x, m.rock.ground(on.x, on.z, 12.0), on.z)) - 0.2
		var bow := BOW * kit.r.randf_range(0.85, 1.1)
		var last := on
		for k in range(1, 8):
			var turn := k / 7.0 * 1.85
			var next := on + way * bow * (1.0 - cos(turn)) + Vector3.UP * bow * sin(turn)
			kit.rod(last, next, 0.15 - k * 0.014, 0.136 - k * 0.014, bark, 6)
			if k > 3:
				kit.blob(next, Vector3(0.5, 0.34, 0.5) * (1.25 - k * 0.08), Color(0.25, 0.38, 0.30))
			last = next
		kit.rod(last, Vector3(last.x, on.y, last.z) + way * 0.4, 0.035, 0.035, Color(0.72, 0.62, 0.45), 5)
	var rack: Array = p["rack"]
	var foot := m._drawn_ground(Vector3(rack[0], m.rock.ground(rack[0], rack[1], 12.0), rack[1]))
	var x := kit.at(Vector3(rack[0], foot, rack[1]), rack[2])
	for q: float in [-2.0, 2.0]:
		kit.beam(x * Vector3(q, -0.4, 0.0), x * Vector3(q, 2.3, 0.0), 0.18, SkyKit.WOOD)
	kit.beam(x * Vector3(-2.2, 2.2, 0.0), x * Vector3(2.2, 2.2, 0.0), 0.14, SkyKit.WOOD)
	for i in 9: # ribs leaning on it, all with the same bend
		var last := x * Vector3((i - 4) * 0.42, 0.0, 1.1)
		for k in range(1, 6):
			var t := k / 5.0
			var next := x * Vector3((i - 4) * 0.42, 3.1 * t, 1.1 - 1.25 * sin(t * PI * 0.62))
			kit.rod(last, next, 0.06, 0.06, SkyKit.WOODL.lightened(0.12), 5)
			last = next
