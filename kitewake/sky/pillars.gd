class_name SkyPillars
extends RefCounted
## Pillar stone (basalt) as rock for RockShape, kind "pillars": upright columns with four to seven sides, broad ones in
## the high masses and narrow ones at the feet, each with its own top and foot. By environment, for Long Breath.
## A recipe: {"kind": "pillars", "at": [x, y, z], "seed",
##  "top", "base": [[m from the axis, height], ...]; no pillar where the top is not above the base,
##  "around": [[angle, share], ...] widens (above 1) or narrows both on that side; angles as in atan2(z, x),
##  "ribs": [[angle, half its width, m from the axis at the bottom, at its shoulder, height of the shoulder, m a stage], ...]
##   buttresses: big masses that lean on the middle and fall in stages,
##  "sizes": [m half across at the feet, m half across where it is high], "tall": height from which a pillar is broad,
##  "masses": [m across, m up or down]: whole groups of pillars end higher or lower together,
##  "uneven": m a single top differs, "broken": share of pillars that broke off, "level": tops down here stay even,
##  "rim": [from m, to m from the axis, share, m high]: stumps that stand up from a level ground,
##  "in": share by which the pillars lean inwards, the most of it below "bend" m,
##  "beds": [heights at which all are worn back], "gap": half an open joint}. Heights count from "at".
## The joints are open only near the outside: behind them stands a whole core.

const SKIN := 3.2 # metres of open joint before the core begins
const SAFE := 20.0
const SQUARE := 4.0

var gap: float
var beds: PackedFloat32Array
var reach: float
var n: int
var most: float # half across the broadest
var lean_in: float
var bend: float
var high := -INF
var low := INF
## A row for each value, so that threads only read: middle x, z, top, base, slope of the top in x and z, a number of
## its own, half across.
var cells: Array[PackedFloat32Array] = []
var _d: Dictionary
var _seed: int
var _groups := FastNoiseLite.new()
## For each cell those next to it: [their numbers, x, m to the side between them, z of the way there].
var _beside: Array[Array] = []
var _squares: Array[PackedInt32Array] = [] # whose cell may a point in this square be?
var _outer: PackedFloat32Array = [] # widest radius of the solid at each height, by metres from `low`


func _init(d: Dictionary) -> void:
	_d = d
	gap = d.get("gap", 0.14)
	beds = PackedFloat32Array(d.get("beds", []))
	_seed = int(d.get("seed", 1))
	lean_in = d.get("in", 0.0)
	bend = d.get("bend", 40.0)
	var sizes: Array = d.get("sizes", [2.6, 4.4])
	most = sizes[1]
	_groups.seed = _seed + 5
	_groups.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_groups.fractal_type = FastNoiseLite.FRACTAL_NONE
	_groups.frequency = 0.5 / float(d.get("masses", [18.0, 0.0])[0])
	var widest := 1.0
	for one: Array in d.get("around", []):
		widest = maxf(widest, one[1])
	reach = maxf(d["top"][-1][0], d["base"][-1][0]) * widest
	for rib: Array in d.get("ribs", []):
		reach = maxf(reach, float(rib[2]) + float(rib[1]))
	reach += most
	_sow(sizes)
	n = ceili(reach / SQUARE) + 2
	_order()


## Seeds as far apart as they are broad.
func _sow(sizes: Array) -> void:
	for i in 8:
		cells.append(PackedFloat32Array())
	var dice := RandomNumberGenerator.new()
	dice.seed = _seed * 977 + 3
	var shelf: Dictionary[Vector2i, PackedInt32Array] = {}
	var tall: float = _d.get("tall", 40.0)
	var tries := int(reach * reach * 4.0 / (float(sizes[0]) ** 2) * 9.0)
	for i in tries:
		# the broad ones first, or they find no room
		var share := 1.0 - float(i) / tries
		var x := dice.randf_range(-reach, reach)
		var z := dice.randf_range(-reach, reach)
		var chance := dice.randf()
		if x * x + z * z > reach * reach:
			continue
		var line := _line(x, z)
		var there := line.x - line.y > 0.5
		var broad := clampf(line.x / tall, 0.0, 1.0) if there else 0.5
		var wide := lerpf(sizes[0], sizes[1], clampf(broad * 0.75 + (chance - 0.5) * 0.8, 0.0, 1.0))
		if (wide - float(sizes[0])) / maxf(sizes[1] - sizes[0], 0.01) < share - 0.45:
			continue
		var on := Vector2i(floori(x / most / 2.0), floori(z / most / 2.0))
		var free := true
		for dj in range(-1, 2):
			for di in range(-1, 2):
				for other in shelf.get(on + Vector2i(di, dj), PackedInt32Array()):
					var room := (wide + cells[7][other]) * 0.88
					free = free and (cells[0][other] - x) ** 2 + (cells[1][other] - z) ** 2 > room * room
		if not free:
			continue
		var top := line.x
		var base := line.y
		var slope := Vector2(dice.randf() - 0.5, dice.randf() - 0.5) * 0.26
		if there:
			var level: float = _d.get("level", -INF)
			var uneven: float = _d.get("uneven", 2.0)
			var rim: Array = _d.get("rim", [])
			var far := Vector2(x, z).length()
			if top > level:
				top += _groups.get_noise_2d(x, z) * float(_d.get("masses", [18.0, 0.0])[1]) + (dice.randf() - 0.5) * 2.0 * uneven
				if dice.randf() < float(_d.get("broken", 0.0)): # snapped off: a steep, slanting top
					top -= (top - maxf(base, 0.0)) * dice.randf_range(0.1, 0.38)
					slope = Vector2(x, z).normalized().rotated(dice.randf_range(-0.9, 0.9)) * -dice.randf_range(0.35, 0.8)
				top = maxf(top, level)
			elif not rim.is_empty() and far > rim[0] and far < rim[1] and _groups.get_noise_2d(x * 1.7, z * 1.7 + 300.0) > 1.0 - 2.0 * float(rim[2]):
				top += float(rim[3]) * dice.randf_range(0.15, 1.3)
			base += (dice.randf() - 0.5) * 1.6 * uneven
			high = maxf(high, top + wide * slope.length())
			low = minf(low, base)
		var made := cells[0].size()
		var values := [x, z, top, base, slope.x, slope.y, dice.randf() * 977.0, wide]
		for k in 8:
			cells[k].append(values[k])
		if not shelf.has(on):
			shelf[on] = PackedInt32Array()
		shelf[on].append(made)


## Top and foot at a place, before chance.
func _line(x: float, z: float) -> Vector2:
	var angle := atan2(z, x)
	var far := Vector2(x, z).length()
	var r := far / _around(angle)
	var top := _on(_d["top"], r)
	var base := _on(_d["base"], r)
	for rib: Array in _d.get("ribs", []):
		var way := Vector2.from_angle(rib[0])
		var along := Vector2(x, z).dot(way)
		var side := absf(Vector2(x, z).cross(way))
		var t := (along - float(rib[3])) / (float(rib[2]) - float(rib[3])) # 0 at its shoulder, 1 at its foot
		if along <= 0.0 or t > 1.0 or side > float(rib[1]) * lerpf(0.75, 1.0, clampf(t, 0.0, 1.0)):
			continue
		var stage: float = rib[5]
		var up := float(rib[4]) * pow(1.0 - clampf(t, 0.0, 1.0), 0.72) - 0.3 * stage * side / float(rib[1])
		up = lerpf(up, ceilf(up / stage) * stage, 0.85)
		if up > top or top - base <= 0.5:
			top = maxf(top, up)
			base = minf(base, float(_d["base"][0][1]))
	return Vector2(top, base)


func _around(angle: float) -> float:
	var line: Array = _d.get("around", [])
	if line.is_empty():
		return 1.0
	for i in line.size():
		var a: Array = line[i]
		var b: Array = line[(i + 1) % line.size()]
		var span := fposmod(float(b[0]) - float(a[0]), TAU)
		var on := fposmod(angle - float(a[0]), TAU)
		if on <= span:
			return lerpf(a[1], b[1], smoothstep(0.0, 1.0, on / maxf(span, 0.001)))
	return 1.0


static func _on(line: Array, r: float) -> float:
	if r <= line[0][0]:
		return line[0][1]
	for i in range(1, line.size()):
		if r <= line[i][0]:
			return lerpf(line[i - 1][1], line[i][1], (r - line[i - 1][0]) / (line[i][0] - line[i - 1][0]))
	return 0.0 # nothing stands out here


## Who stands beside whom, and which cells a square can belong to. A point belongs to the cell with the least
## distance squared less its breadth squared: broad pillars get broad cells, and all sides stay plane.
func _order() -> void:
	var side := n * 2 + 1
	var many := cells[0].size()
	var near: Dictionary[Vector2i, PackedInt32Array] = {}
	var pace := most * 2.0
	for at in many:
		var on := Vector2i(floori(cells[0][at] / pace), floori(cells[1][at] / pace))
		if not near.has(on):
			near[on] = PackedInt32Array()
		near[on].append(at)
	for at in many:
		var next: PackedInt32Array = []
		var ways: PackedVector3Array = []
		var o := Vector2(cells[0][at], cells[1][at])
		var on := Vector2i(floori(o.x / pace), floori(o.y / pace))
		for dj in range(-2, 3):
			for di in range(-2, 3):
				for other in near.get(on + Vector2i(di, dj), PackedInt32Array()):
					var q := Vector2(cells[0][other], cells[1][other])
					var far := q.distance_to(o)
					if other == at or far > (cells[7][at] + cells[7][other]) * 1.75:
						continue
					var way := (q - o) / far
					var share := (far * far + cells[7][at] ** 2 - cells[7][other] ** 2) / (2.0 * far)
					next.append(other)
					ways.append(Vector3(way.x, o.dot(way) + share, way.y))
		_beside.append([next, ways])
	for j in side:
		for i in side:
			var a := Vector2(i - n, j - n) * SQUARE
			var middle := a + Vector2.ONE * SQUARE * 0.5
			var on := Vector2i(floori(middle.x / pace), floori(middle.y / pace))
			var found: Array[Vector2] = []
			var least := INF
			for dj in range(-2, 3):
				for di in range(-2, 3):
					for other in near.get(on + Vector2i(di, dj), PackedInt32Array()):
						var q := Vector2(cells[0][other], cells[1][other])
						var off := (q - middle).abs()
						var closest := (off - Vector2.ONE * SQUARE * 0.5).max(Vector2.ZERO).length_squared()
						var w := cells[7][other] ** 2
						least = minf(least, (off + Vector2.ONE * SQUARE * 0.5).length_squared() - w)
						found.append(Vector2(other, closest - w))
			var can: PackedInt32Array = []
			for one in found:
				if one.y <= least:
					can.append(int(one.x))
			_squares.append(can)
	_outer.resize(ceili(high - low) + 2)
	_outer.fill(-1.0)
	for at in many:
		var far := Vector2(cells[0][at], cells[1][at]).length() + cells[7][at]
		if cells[2][at] - cells[3][at] > 0.5:
			for y in range(floori(cells[3][at] - low), ceili(cells[2][at] - low) + 1):
				if y >= 0 and y < _outer.size():
					_outer[y] = maxf(_outer[y], far)


## `p` counts from "at".
func dist(p: Vector3) -> float:
	var grown := 1.0
	if lean_in > 0.0:
		grown += lean_in * (1.0 - exp(-maxf(p.y, 0.0) / bend))
		p.x *= grown
		p.z *= grown
	var away := Vector2(p.x, p.z).length()
	var over := maxf(p.y - high, low - p.y)
	if over > SAFE or away > reach + SAFE:
		return maxf(over, (away - reach) / grown)
	var widest := -1.0
	var a := clampi(floori(p.y - low - SAFE), 0, _outer.size() - 1)
	var b := clampi(ceili(p.y - low + SAFE), 0, _outer.size() - 1)
	for y in range(a, b + 1, 2):
		widest = maxf(widest, _outer[y])
	if away > widest + SAFE:
		return (away - widest) / grown
	var side := n * 2 + 1
	var i := floori(p.x / SQUARE) + n
	var j := floori(p.z / SQUARE) + n
	if i < 0 or j < 0 or i >= side or j >= side:
		return maxf(away - reach, 1.0) / grown
	var own := -1
	var nearest := INF
	for at in _squares[j * side + i]:
		var d := (cells[0][at] - p.x) ** 2 + (cells[1][at] - p.z) ** 2 - cells[7][at] ** 2
		if d < nearest:
			nearest = d
			own = at
	if own < 0:
		return most
	var worn := 0.0
	for bed in beds:
		worn = maxf(worn, 1.3 * smoothstep(1.5, 0.7, absf(p.y - bed)))
	var there := cells[2][own] - cells[3][own] > 0.5
	var up_own := maxf(_top(own, p), cells[3][own] - p.y) if there else INF
	var solid := up_own < 0.0
	var cap := most * 2.2
	var mass := -up_own if solid else minf(up_own, cap) # metres to the outside from within, or to the rock from outside
	var edge := most
	var body := _piece(own, p.y)
	var next: PackedInt32Array = _beside[own][0]
	var ways: PackedVector3Array = _beside[own][1]
	for k in next.size():
		var way := ways[k]
		var to_side := maxf(way.y - p.x * way.x - p.z * way.z, 0.0)
		if to_side > cap:
			continue
		var at := next[k]
		edge = minf(edge, to_side)
		var up := maxf(_top(at, p), cells[3][at] - p.y) if cells[2][at] - cells[3][at] > 0.5 else INF
		if solid:
			mass = minf(mass, maxf(to_side, -up))
		elif up < INF:
			mass = minf(mass, maxf(to_side + _piece(at, p.y), up))
	if not solid:
		return (mass * 0.9 + worn) / grown
	mass = minf(mass, cap)
	var skin := -mass + (body + worn) * smoothstep(SKIN, SKIN * 0.6, mass)
	var joint := minf(gap * (0.6 + cells[7][own] * 0.16) + 0.35 * smoothstep(0.8, 0.2, _cut(own, p.y)) * 0.5 - edge, SKIN - mass)
	return maxf(skin, joint) * 0.9 / grown


func _top(at: int, p: Vector3) -> float:
	return p.y - cells[2][at] - (p.x - cells[0][at]) * cells[4][at] - (p.z - cells[1][at]) * cells[5][at]


## A pillar is cut across, broad ones less often, and no two pieces are quite as thick: metres this one lies back.
func _piece(at: int, y: float) -> float:
	var own: float = cells[6][at]
	var piece := floori(y / _long(at) + own)
	return (0.15 + 0.13 * cells[7][at]) * fposmod(sin(piece * 12.9898 + own) * 43758.5453, 1.0)


## Metres to the nearest of those cuts.
func _cut(at: int, y: float) -> float:
	var u := fposmod(y / _long(at) + cells[6][at], 1.0)
	return minf(u, 1.0 - u) * _long(at)


func _long(at: int) -> float:
	return (5.0 + 2.4 * cells[7][at]) * (0.7 + 0.7 * fposmod(cells[6][at] * 0.37, 1.0))
