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


static func bend(p: Vector3) -> Vector3:
	return p + Vector3(0.9 * sin(p.y * 0.13 + p.z * 0.03), 1.7 * sin(p.x * 0.043 + 1.7) + 1.4 * sin(p.z * 0.051 + p.x * 0.021), 0.9 * sin(p.y * 0.11 + p.x * 0.037))


static func bed(j: int) -> float:
	return j + (rand(mix(j, 17, 5)).x - 0.5) * 0.8


## Width and height of a block for an island's `band` and `columns`, as in the shader.
static func size_of(band: float, columns: float) -> Vector2:
	return Vector2(lerpf(17.0, 7.0, columns), lerpf(0.5 / maxf(band, 0.01), 26.0, columns))


## `at` in the island's own space. Returns [number, metres to the nearest edge]. Push a block out by its number,
## rand(number).z, and cut a groove where the metres are small.
static func block(at: Vector3, size: Vector2) -> Array:
	var p := bend(at)
	var u := p.y / size.y
	var j := floori(u)
	if u < bed(j):
		j -= 1
	elif u >= bed(j + 1):
		j += 1
	var level := minf(u - bed(j), bed(j + 1) - u) * size.y
	var shift := rand(mix(j, 3, 11)) * 7.0
	var q := Vector2(p.x, p.z) / size.x + Vector2(shift.x, shift.y)
	var d1 := 100.0
	var d2 := 100.0
	var a := Vector2.ZERO
	var b := Vector2.ONE
	var one := 0
	for z in range(-1, 2):
		for x in range(-1, 2):
			var cell := Vector2i(floori(q.x) + x, floori(q.y) + z)
			var h := mix(cell.x, j, cell.y)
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
	return [one, minf(level, (a + b).dot((b - a).normalized()) * 0.5 * size.x)]
