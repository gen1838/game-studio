class_name LandBlocks
extends RefCounted
## The same large cut blocks that land.gdshader draws, for whoever carves the rock. Keep it equal to
## land_blocks.gdshaderinc. By art. Rules: project/kitewake/look-land.md.

const ALL := 0xFFFFFFFF


static func mix(x: int, y: int, z: int) -> int:
	var h := (((x & ALL) * 1597334677) ^ ((y & ALL) * 3812015801) ^ ((z & ALL) * 2798796415)) & ALL
	h = ((h ^ (h >> 15)) * 2246822519) & ALL
	h = ((h ^ (h >> 13)) * 3266489917) & ALL
	return h ^ (h >> 16)


## Three chances from 0 to 1.
static func rand(h: int) -> Vector3:
	return Vector3(h & 1023, (h >> 10) & 1023, (h >> 20) & 1023) / 1023.0


## Beds dip a few degrees and wave a little. At a fault the whole pile has slipped.
static func bend(p: Vector3) -> Vector3:
	var bent := p + Vector3(0.9 * sin(p.y * 0.13 + p.z * 0.03), 1.7 * sin(p.x * 0.043 + 1.7) + 1.4 * sin(p.z * 0.051 + p.x * 0.021), 0.9 * sin(p.y * 0.11 + p.x * 0.037))
	bent.y += p.x * 0.075 - p.z * 0.04 + (rand(mix(floori(fault(p)), 41, 7)).x - 0.5) * 14.0
	return bent


## Which slice between two faults this is, and how far across it. Faults stand steep and about FAULTS metres apart.
const FAULTS := 64.0
static func fault(p: Vector3) -> float:
	return (p.x * 0.93 + p.z * 0.37 + p.y * 0.24 + 3.0 * sin(p.y * 0.07 + p.z * 0.05) + 21.0) / FAULTS


const KNOWN := 128 # beds from -KNOWN to KNOWN are worked out once: carving asks for them millions of times
static var _beds := _all_beds()


static func _all_beds() -> PackedFloat32Array:
	var found := PackedFloat32Array()
	for j in range(-KNOWN, KNOWN + 1):
		found.append(_bed(j))
	return found


static func bed(j: int) -> float:
	return _beds[j + KNOWN] if absi(j) <= KNOWN else _bed(j)


## Lower edge of bed j. Four beds make a round: a thin one, a thick one, a thin one and the thickest, or the other way.
static func _bed(j: int) -> float:
	var k := posmod(j, 4)
	var turn := (j - k) / 4
	var far := [0.0, 0.34, 1.68, 2.16] if rand(mix(turn, 23, 9)).y < 0.55 else [0.0, 0.82, 1.14, 2.72]
	return turn * 4 + far[k] + (rand(mix(j, 17, 5)).x - 0.5) * 0.2 - 0.05


## A thin bed is soft: wind and water have worn it back.
static func is_soft(j: int) -> bool:
	return bed(j + 1) - bed(j) < 0.62


## Joints run through two or four beds. Beds with the same answer share theirs.
static func joints(j: int) -> int:
	var turn := floori(j / 4.0)
	return turn * 2 if rand(mix(turn, 31, 3)).z < 0.5 else turn * 2 + (1 if posmod(j, 4) > 1 else 0)


## Width and height of a block for an island's `band` and `columns`, as in the shader.
static func size_of(band: float, columns: float) -> Vector2:
	return Vector2(lerpf(17.0, 7.0, columns), lerpf(0.5 / maxf(band, 0.01), 26.0, columns))


## `at` in the island's own space. Returns [number, metres to the nearest edge, bed, number of its pillar]. Push a block
## out by its number, rand(number).z, and cut a groove where the metres are small. A pillar runs through all beds that
## share their joints.
static func block(at: Vector3, size: Vector2) -> Array:
	var p := bend(at)
	var u := p.y / size.y
	var j := floori(u)
	if u < bed(j):
		j -= 1
	elif u >= bed(j + 1):
		j += 1
	var level := minf(u - bed(j), bed(j + 1) - u) * size.y
	var set_ := joints(j)
	var shift := rand(mix(set_, 3, 11)) * 7.0
	var lean := rand(mix(set_, 13, 2)) - Vector3(0.5, 0.5, 0.5)
	var q := (Vector2(p.x, p.z) + p.y * 0.6 * Vector2(lean.x, lean.y)) / size.x + Vector2(shift.x, shift.y)
	var d1 := 100.0
	var d2 := 100.0
	var a := Vector2.ZERO
	var b := Vector2.ONE
	var one := 0
	for z in range(-1, 2):
		for x in range(-1, 2):
			var cell := Vector2i(floori(q.x) + x, floori(q.y) + z)
			var h := mix(cell.x, set_, cell.y)
			var chance := rand(h)
			var to := Vector2(cell) + Vector2(0.12, 0.12) + 0.76 * Vector2(chance.x, chance.y) - q
			var d := to.length_squared()
			if d < d1:
				d2 = d1
				b = a
				d1 = d
				a = to
				one = h
			elif d < d2:
				d2 = d
				b = to
	var slip := fault(at)
	slip = minf(slip - floorf(slip), ceilf(slip) - slip) * FAULTS
	return [mix(one, j, 1), minf(minf(level, slip), (a + b).dot((b - a).normalized()) * 0.5 * size.x), j, one]
