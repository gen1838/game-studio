class_name SkyMountain
extends RefCounted
## The reasons in a hill's shape, for RockShape. All angles in radians, 0 is +x and PI / 2 is +z.
## Lee side: a terrace for every level of the hill, cut level into the rock. Windward side: bare cliffs in few high
## steps, a shoulder, and above it a crest whose beds dip away from the wind. Gullies run where rain runs.
## Blocks are art's LandBlocks, so carved grooves and drawn ink lie on the same edges.

var size := Vector2(17.0, 7.0)
var steps: PackedFloat32Array
var lee: Array = []
var shoulder := 80.0
var gap := Vector2(24.0, 12.0)
var top := Vector2(123.0, 0.35)
var rubble := 2.5 ## metres that fallen blocks lie back from the edge of the ledge that carries them
var gullies: Array = []
## Rock parts of the lee side: [from, to, for each terrace the metres it lies higher or lower, or null where it is missing].
var sectors: Array = []
## Bare rock from the crest to the rim: [from, to].
var faces: Array = []
## Where the crest stands back above a broad terrace: [from, to, height, m back there, m back at the top].
var broad: Array = []
## Stairs cut into the wall above a terrace, up to the next one: [terrace, angle below, angle above].
var flights: Array = []


func _init(d: Dictionary) -> void:
	size = LandBlocks.size_of(d.get("band", 0.07), 0.0)
	steps = PackedFloat32Array(d["wind_levels"])
	lee = d["wind"] # [begins, full, still full, ends]
	shoulder = d["shoulder"]
	gap = RockShape.v2(d["gap"])
	top = RockShape.v2(d["top"])
	rubble = d.get("rubble", rubble)
	gullies = d.get("gullies", [])
	sectors = d.get("sectors", [])
	faces = d.get("faces", [])
	broad = d.get("broad", [])
	flights = d.get("stairs", [])


## Spurs of hard rock and hollows between them: a share of the hill's plain radius, never more than it.
func spur(angle: float, y: float) -> float:
	var u := Vector2.from_angle(angle)
	return 0.9 + 0.1 * clampf(RockShape.n1.get_noise_2d(u.x * 48.0 + 31.0, u.y * 48.0 + y * 0.25) * 2.4, -1.0, 1.0)


func back(angle: float, y: float) -> float:
	var most := 0.0
	for one: Array in broad:
		if y > one[2] + 1.0:
			var here := smoothstep(0.0, 0.2, angle_difference(one[0], angle)) * smoothstep(0.0, 0.2, angle_difference(angle, one[1]))
			most = maxf(most, here * lerpf(one[3], one[4], clampf((y - one[2]) / 50.0, 0.0, 1.0)))
	return most


static func within(angle: float, from: float, to: float) -> bool:
	return angle_difference(from, angle) >= 0.0 and angle_difference(angle, to) > 0.0


## The height of every terrace at this angle, NAN where there is none.
func floors(levels: PackedFloat32Array, angle: float) -> PackedFloat32Array:
	var found := levels.duplicate()
	for one: Array in sectors:
		if within(angle, one[0], one[1]):
			for i in found.size():
				found[i] = NAN if one[2][i] == null else found[i] + float(one[2][i])
	return found


## 1 on a bare face, 0 beside it.
func bare(angle: float) -> float:
	var most := 0.0
	for one: Array in faces:
		most = maxf(most, smoothstep(-0.03, 0.03, angle_difference(one[0], angle)) * smoothstep(-0.03, 0.03, angle_difference(angle, one[1])))
	return most


## A flight as [height below, height above], from the two terraces it joins.
func rise(levels: PackedFloat32Array, flight: Array) -> Vector2:
	return Vector2(floors(levels, flight[1])[int(flight[0])], floors(levels, flight[2])[int(flight[0]) + 1])


## 0 where people live, 1 where the wind hits.
func windy(angle: float) -> float:
	var a := fposmod(angle, TAU)
	return smoothstep(lee[0], lee[1], a) * smoothstep(lee[3], lee[2], a)


## How far a block stands out, in metres: its bed is hard or soft, it has moved a little, and joints are open.
static func stone(p: Vector3, block_size: Vector2, moved: float, soft: float, joint: float) -> float:
	var b := LandBlocks.block(p, block_size)
	var soft_here := LandBlocks.is_soft(b[2])
	var pillar := LandBlocks.rand(b[3]) # what stands between the same joints comes forward or falls together
	var out_by := moved * (1.3 if pillar.y > 0.84 else -1.3 if pillar.y < 0.12 else 0.0)
	return (LandBlocks.rand(b[0]).z - 0.5) * 1.4 * moved + (0.0 if soft_here else out_by) - (soft if soft_here else 0.0) - joint * smoothstep(1.0, 0.2, b[1])


## `p` from the hill's foot, `o` on the island.
func dist(p: Vector3, o: Vector3, hill: RockShape.Prim) -> float:
	var q := Vector2(p.x, p.z) + Vector2(hill.at.x, hill.at.z) - hill.axis(maxf(p.y, 0.0))
	var l := q.length()
	if l > hill.r * 1.3 + 30.0:
		return (l - hill.r * 1.15) * 0.8
	if p.y < 0.0:
		return maxf((l - hill.r) * 0.8, -p.y - 2.0)
	var u := q / maxf(l, 0.01)
	var angle := atan2(u.y, u.x)
	var w := windy(angle)
	var near := absf(l - hill.smooth_r(p.y)) < 40.0
	var here := PackedFloat32Array()
	for high in floors(hill.lv, angle):
		if not is_nan(high):
			here.append(high)
	var naked := bare(angle)
	var d := 0.0
	if w < 1.0:
		var x := stone(o, size, 0.9, 1.5, 0.7) if near else 0.0
		for high in here:
			if p.y < high and p.y > high - 3.2:
				x = maxf(x, 0.0) # sound rock under every terrace wall
		var cut := -1e9
		var ramp := 1e9 # rock the masons left standing under the outer half of a stair
		for flight: Array in flights:
			var share := angle_difference(flight[1], angle) / angle_difference(flight[1], flight[2])
			if share > -0.08 and share < 1.08:
				var climb := rise(hill.lv, flight)
				var step := lerpf(climb.x, climb.y, clampf(share, 0.0, 1.0))
				if p.y > climb.x - 1.0 and p.y < climb.y + 0.5:
					var wild := clampf(smoothstep(2.6, 4.5, absf(p.y - step - 1.0)), 0.0, 1.0) # masons smooth no more than they must
					x = lerpf(0.5, x, wild)
					cut = maxf(cut, minf(minf(l - (hill.reach(angle, climb.y) - 1.9 + wild * clampf(x, -1.5, 1.3)), p.y - step), climb.y + 1.0 - p.y))
				if p.y > climb.x - 3.0 and share > 0.0 and share < 1.0:
					ramp = minf(ramp, maxf(l - hill.reach(angle, climb.y) - 1.4 - 0.12 * (step - p.y), p.y - step))
		d = minf(maxf(_stack(hill, here, l, p.y, x, q, 0.0), cut), ramp)
		if naked > 0.0: # steep, and broken into blocks, without a terrace
			var high := top.x - top.y * maxf(q.x, -12.0)
			var steep := maxf((l - hill.reach(angle, p.y) - (stone(o, size, 2.6, 2.6, 1.0) if near else 0.0) - 1.0) * 0.8, p.y - high)
			d = lerpf(d, steep, naked)
	if w > 0.0:
		var x := stone(o, size, 2.4, 2.8, 1.0) if near else 0.0
		x = minf(x, lerpf(3.0, 0.4, smoothstep(shoulder, shoulder + 25.0, p.y))) # what hung out over the crest fell long ago
		var windward := _stack(hill, steps, l, p.y, x + 1.5, q, w)
		d = windward if w >= 1.0 else lerpf(d, windward, w)
	for one: Dictionary in gullies:
		var off := absf(angle_difference(angle, one["angle"])) * l
		var share := 1.0 - off / float(one["width"])
		if share > 0.0:
			var high: float = one.get("top", 1e9)
			d += float(one["depth"]) * minf(share * 1.6, 1.0) * smoothstep(high, high - 2.0, p.y) * smoothstep(-1.0, 1.0, p.y)
	return d


## Flat discs one on another. `x` moves their edges only, so that every floor stays level.
func _stack(hill: RockShape.Prim, levels: PackedFloat32Array, l: float, y: float, x: float, q: Vector2, w: float) -> float:
	var k := levels.size()
	while k > 0 and y < levels[k - 1]:
		k -= 1
	var angle := q.angle()
	var d := 1e9
	var ledge := 1e9 # how far the floor below reaches
	for i: int in [k - 1, k]:
		if i < 0:
			continue
		var high := top.x - top.y * maxf(q.x, -12.0) if i >= levels.size() else levels[i]
		var r := hill.reach(angle, high if i < levels.size() else maxf(levels[-1] + 5.0, y))
		if high > shoulder + 1.0:
			r -= w * maxf(lerpf(gap.x, gap.y, clampf((high - shoulder) / 40.0, 0.0, 1.0)) - back(angle, high), 0.0)
		if w > 0.0 and i == k: # blocks that fell from the cliff lie at its foot
			var foot := levels[k - 1] if k > 0 else 0.0
			var fallen := w * maxf(10.0 - (y - foot), 0.0) * 1.2 * smoothstep(-0.05, 0.3, RockShape.n1.get_noise_2d(q.x * 1.4, q.y * 1.4))
			r += minf(fallen, maxf(ledge - rubble - r, 0.0))
		if i < k:
			ledge = r
		d = minf(d, maxf((l - r - (x if i == k else 0.0)) * 0.85, y - high))
	return d
