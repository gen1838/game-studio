class_name SkyGorge
extends RefCounted
## A gorge through the edge of an island: a piece of the mountain broke off along a line and slid outwards and one step
## down. Both walls show the same beds and blocks, a hump on one is a hollow in the other, and on the outer side
## everything lies `drop` metres lower. By environment, for Doorstep; the room to fly in was measured by levels.
## "way": [x, y of the floor, z, half the free width, top on the hill's side, top on the outer side, how thick the
##  outer piece is, how rough 0 to 1] every few metres; the hill lies to its right,
## "rooms": free boxes beside the way: {"at", "size", "yaw", "scar": above this height its walls lie back},
## "clefts": [x, z, x, z, half width] narrow cracks, for example in a room's corners,
## "blocks": fallen blocks wedged between the walls: {"at", "size", "yaw", "tilt", "roll",
##  "grow": m its half height grows with each metre along its length},
## "lanes": ways in to landing places that cross here: [x, y, z, yaw, half width, climb], free above.

const STEP := 1.5
const FREE := 0.3 ## metres the walls stand back from the measured room, on average
const OPEN := 1e6

var drop := 6.0
var size: Vector2
var root := 40.0
var rows: Array[PackedFloat32Array] = [] # per value of "way" one list
var from: Vector2
var count: Vector2i
var off: PackedFloat32Array ## distance from the free width, for each square of the plan; below 0 inside
var along: PackedFloat32Array ## which point of the way is nearest
var turned: PackedFloat32Array ## 1 on the hill's side, -1 on the outer side
var rooms: Array[Dictionary] = []
var blocks: Array[Dictionary] = []
var clefts: Array = []
var lanes: Array = []


func _init(d: Dictionary) -> void:
	drop = d.get("drop", drop)
	root = d.get("root", root)
	size = LandBlocks.size_of(d.get("band", 0.07), 0.0)
	clefts = d.get("clefts", [])
	lanes = d.get("lanes", [])
	for i in 8:
		var row: PackedFloat32Array = []
		for one: Array in d["way"]:
			row.append(one[i])
		rows.append(row)
	for one: Dictionary in d.get("rooms", []):
		rooms.append({"x": Transform3D(Basis(Vector3.UP, -deg_to_rad(one.get("yaw", 0.0))), RockShape.v3(one["at"])).affine_inverse(), "half": RockShape.v3(one["size"]) * 0.5, "scar": one.get("scar", OPEN), "top": one.get("top", -OPEN), "thick": one.get("thick", 0.0)})
	for one: Dictionary in d.get("blocks", []):
		var turn := Basis(Vector3.UP, -deg_to_rad(one["yaw"])) * Basis(Vector3.RIGHT, deg_to_rad(one["tilt"])) * Basis(Vector3.BACK, deg_to_rad(one["roll"]))
		blocks.append({"x": Transform3D(turn, RockShape.v3(one["at"])).affine_inverse(), "half": RockShape.v3(one["size"]) * 0.5, "grow": one.get("grow", 0.0)})
	_plan()


func _plan() -> void:
	const AROUND := 75.0
	var low := Vector2(OPEN, OPEN)
	var high := -low
	for i in rows[0].size():
		low = low.min(Vector2(rows[0][i], rows[2][i]))
		high = high.max(Vector2(rows[0][i], rows[2][i]))
	from = low - Vector2.ONE * AROUND
	count = Vector2i(((high - low + Vector2.ONE * AROUND * 2.0) / STEP).ceil()) + Vector2i.ONE
	off.resize(count.x * count.y)
	along.resize(off.size())
	turned.resize(off.size())
	for i in count.x:
		for j in count.y:
			var p := from + Vector2(i, j) * STEP
			var best := OPEN
			var where := 0.0
			var aside := 1.0
			for k in rows[0].size() - 1:
				var a := Vector2(rows[0][k], rows[2][k])
				var way := Vector2(rows[0][k + 1], rows[2][k + 1]) - a
				var share := clampf((p - a).dot(way) / way.length_squared(), 0.0, 1.0)
				var away := (p - a - way * share).length() - lerpf(rows[3][k], rows[3][k + 1], share)
				if away < best:
					best = away
					where = k + share
					aside = signf(way.cross(p - a))
			var n := i * count.y + j
			off[n] = best
			along[n] = where
			turned[n] = aside


func _at(list: PackedFloat32Array, k: float) -> float:
	var i := clampi(int(k), 0, list.size() - 2)
	return lerpf(list[i], list[i + 1], k - i)


## How far this point lies outside a room, below 0 inside, seen from above.
static func _outside(q: Vector3, half: Vector3) -> float:
	var a := Vector2(absf(q.x) - half.x, absf(q.z) - half.z)
	return minf(maxf(a.x, a.y), 0.0) + Vector2(maxf(a.x, 0.0), maxf(a.y, 0.0)).length()


## `d`: the rock without the gorge.
func of(p: Vector3, d: float) -> float:
	var on := (Vector2(p.x, p.z) - from) / STEP
	if on.x < 0.0 or on.y < 0.0 or on.x >= count.x - 1 or on.y >= count.y - 1:
		return d
	var i := int(on.x)
	var j := int(on.y)
	var n := i * count.y + j
	var u := on.x - i
	var v := on.y - j
	var away := lerpf(lerpf(off[n], off[n + count.y], u), lerpf(off[n + 1], off[n + count.y + 1], u), v)
	var close := i * count.y + j if u + v < 1.0 else n + count.y + 1
	var k := along[close]
	var side := turned[close]
	var thick := _at(rows[6], k)
	if away > thick + 60.0:
		return d
	var rough := _at(rows[7], k)
	var low := _at(rows[1], k)
	# Both walls ask at the same point of the way for their stone, so they fit together.
	var stone := 0.0
	var close_by := absf(away) < 12.0
	var y := p.y if side > 0.0 else p.y + drop
	if close_by:
		stone = SkyMountain.stone(Vector3(_at(rows[0], k), y, _at(rows[2], k)), size, 0.7, 0.9, 0.5)
		if side < 0.0:
			stone = -stone - 0.4
		stone = clampf(lerpf(0.45 * sin(y * 0.55 + 1.3 * sin(k * 0.45)), stone, rough), -1.5, 0.8)
	var back := 1.1 * smoothstep(0.0, 0.8, y - low - 34.0) + 1.3 * smoothstep(0.0, 0.8, y - low - 50.0) # two ledges, high above the kites
	var uneven := 0.7 * RockShape.n2.get_noise_2d(p.x * 3.0, p.z * 3.0)
	var hollow := maxf(away - FREE + stone - back, low - 0.7 + uneven - p.y)
	var edge := away # how far from the nearest free room, seen from above
	var room_top := -OPEN
	for one in rooms:
		var q: Vector3 = one["x"] * p
		var half: Vector3 = one["half"]
		var out_by := _outside(q, half)
		var face := clampf(0.4 * SkyMountain.stone(p, size, 0.7, 0.9, 0.5), -0.7, 0.5) if absf(out_by) < 12.0 else 0.0
		var scar: float = one["scar"]
		if scar < OPEN: # above, more has come down, in a round hollow
			if out_by < edge or out_by < one["thick"]:
				room_top = maxf(room_top, one["top"])
			if out_by < edge:
				edge = out_by
				thick = maxf(thick, one["thick"] + 9.0 * RockShape.n1.get_noise_2d(p.x * 1.1 + 40.0, p.z * 1.1))
			var lies_back := maxf(p.y - scar - 3.0 * RockShape.n1.get_noise_2d(p.x * 2.0, p.z * 2.0), 0.0)
			face -= minf(lies_back * 0.55, 9.0)
			for crack: Array in clefts:
				var a := Vector2(crack[0], crack[1])
				var way := Vector2(crack[2], crack[3]) - a
				var share := clampf((Vector2(p.x, p.z) - a).dot(way) / way.length_squared(), 0.0, 1.0)
				out_by = minf(out_by, (Vector2(p.x, p.z) - a - way * share).length() - lerpf(crack[4], 0.5, share))
			hollow = minf(hollow, maxf(out_by - FREE + face, -half.y - q.y + uneven))
		else:
			hollow = minf(hollow, maxf(out_by - FREE + face, absf(q.y) - half.y - 0.4))
	# The rock that carries the way and stands beside it.
	var wall := OPEN
	if edge < thick + 14.0:
		var outer := side < 0.0 or edge < away - 0.01
		var far := maxf(edge, 0.0)
		var crown := (_at(rows[5], k) if outer else _at(rows[4], k)) + 5.0 * RockShape.n1.get_noise_2d(p.x * 1.6, p.z * 1.6)
		crown = maxf(crown, room_top + 4.0 * RockShape.n1.get_noise_2d(p.x * 1.6, p.z * 1.6))
		if outer:
			thick *= 1.0 + 0.45 * RockShape.n1.get_noise_2d(p.x * 0.8, p.z * 0.8 + 70.0)
		if outer: # seen from outside it goes down in the hill's own steps
			var fall := (far - 5.0) / 8.0
			crown -= 13.0 * maxf(floorf(fall) + smoothstep(0.75, 1.0, fposmod(fall, 1.0)), 0.0)
		crown += 2.0 * SkyMountain.stone(Vector3(p.x, y, p.z), size, 0.6, 0.0, 0.0) if close_by else 0.0
		var skin := SkyMountain.stone(p, size, 2.0, 2.2, 0.9) if absf(far - thick) < 14.0 else 0.0
		var under := -8.0 - root * (1.0 + 0.7 * RockShape.n1.get_noise_2d(p.x * 1.3, p.z * 1.3)) * clampf(1.0 - far / maxf(thick, 1.0), 0.0, 1.0) if outer else -8.0
		wall = maxf(maxf((far - thick - skin) * 0.85, (p.y - crown) * 0.9), (under - p.y - 0.6 * skin) * 0.7)
		for last: int in [0, rows[0].size() - 1]: # there it breaks off, across the way
			var next := 1 if last == 0 else last - 1
			var out_way := Vector2(rows[0][last] - rows[0][next], rows[2][last] - rows[2][next]).normalized()
			var beyond := out_way.dot(Vector2(p.x - rows[0][last], p.z - rows[2][last]))
			if absf(k - last) < 3.0 and beyond > -12.0:
				var lean := 0.5 * maxf(low - 4.0 - p.y, 0.0) + 9.0 * RockShape.n1.get_noise_2d(p.x * 1.5 + p.z * 1.5, p.y * 1.5) # below it draws back
				wall = maxf(wall, (beyond - 1.0 + lean - SkyMountain.stone(p, size, 2.4, 2.4, 0.9)) * 0.75)
	for lane: Array in lanes:
		var way := Vector2.from_angle(deg_to_rad(lane[3] - 90.0))
		var q := Vector2(p.x - lane[0], p.z - lane[2])
		var before := -q.dot(way)
		if before > 22.0 and before < 170.0:
			wall = RockShape.smax(wall, minf(lane[4] + 2.0 * uneven - absf(q.cross(way)), p.y - lane[1] - before * lane[5] + 7.0), 2.0)
	var found := RockShape.smax(RockShape.smin(d, wall, 3.0), -hollow, 0.4)
	for one in blocks: # with their own beds, which lie askew since the fall
		var q: Vector3 = one["x"] * p
		var half: Vector3 = one["half"]
		half.y += clampf(q.z, -half.z, half.z) * float(one["grow"])
		var a := q.abs() - half
		var out_by := maxf(a.x, maxf(a.y, a.z))
		if out_by < 10.0:
			var worn := RockShape.smax(RockShape.smax(a.x, a.y, 1.6), a.z, 2.5)
			found = RockShape.smin(found, worn - SkyMountain.stone(q + Vector3(300.0, 40.0, 100.0), size, 0.7, 1.0, 0.7) * 0.8, 1.0)
	return found


## Whether no sun dries the rock here (its wall looks away from the sun), whether grass can hold, and whether the rock
## broke only lately, so that nobody has limed it.
func paint(p: Vector3, n: Vector3) -> Vector3:
	var on := (Vector2(p.x, p.z) - from) / STEP
	if on.x < 0.0 or on.y < 0.0 or on.x >= count.x - 1 or on.y >= count.y - 1:
		return Vector3(0.0, 1.0, 0.0)
	var m := int(on.x) * count.y + int(on.y)
	if off[m] > 6.0:
		return Vector3(0.0, 1.0, 1.0 if off[m] < 38.0 or turned[m] < 0.0 and off[m] < 75.0 else 0.0)
	var k := along[m]
	var low := _at(rows[1], k)
	var wet := 0.0
	if absf(n.y) < 0.75 and n.z < -0.15 and turned[m] > 0.0: # it climbs the wall in tongues, from where the water drips
		var high := 16.0 + 26.0 * RockShape.n1.get_noise_2d(p.x * 5.0 + p.z * 5.0, 7.0) + 5.0 * RockShape.n2.get_noise_2d(p.x * 4.0, p.y)
		wet = 1.0 if p.y - low < high else 0.0
	return Vector3(wet, 1.0 if off[m] > 1.0 or _at(rows[7], k) > 0.9 and n.y > 0.8 else 0.0, 1.0)


## Whether this place belongs to the broken part, where nobody plants or builds.
func broken(p: Vector3) -> bool:
	var on := (Vector2(p.x, p.z) - from) / STEP
	if on.x < 0.0 or on.y < 0.0 or on.x >= count.x - 1 or on.y >= count.y - 1:
		return false
	var m := int(on.x) * count.y + int(on.y)
	return off[m] < 8.0 or turned[m] < 0.0 and off[m] < 60.0
