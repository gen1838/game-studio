class_name SkyBrow
extends Node
## From below the edge of an island nobody sees what stands on top of it, yet it would be drawn. Each thing here is
## left out while the straight line from the eye to every corner of it goes through a level slice of the rock. It
## still throws its shadow. Child of the island.

## Corners looked at in one frame: about a millisecond. Two frames go round Doorstep, a metre of flight.
const EACH := 1800
## After a jump this long everything is looked at again before the next picture.
const JUMP := 20.0

## BakedIsland.brow
var slices: Dictionary = {}
## [node, its corners in the island's space, its cast_shadow, whether it is left out now]
var things: Array[Array] = []
var _eye := Vector3.INF
var _thing := 0
var _corner := 0
var _slice := 0


## Corners of a box that stands at `at`, for add().
static func corners(at: Transform3D, room: AABB) -> PackedVector3Array:
	var found: PackedVector3Array = []
	for i in 8:
		found.append(at * room.get_endpoint(i))
	return found


## The corners of what a mesh fills, taken for each square of eight metres.
static func corners_of(mesh: Mesh) -> PackedVector3Array:
	var rooms: Dictionary[Vector2i, AABB] = {}
	for on: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var square := Vector2i(floori(on.x / 8.0), floori(on.z / 8.0))
		rooms[square] = rooms[square].expand(on) if rooms.has(square) else AABB(on, Vector3.ZERO)
	var found: PackedVector3Array = []
	for square in rooms:
		found.append_array(corners(Transform3D.IDENTITY, rooms[square]))
	return found


func add(node: GeometryInstance3D, all: PackedVector3Array) -> void:
	things.append([node, all, node.cast_shadow, false])


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera != null:
		look_from(camera.global_position)


func look_from(at: Vector3) -> void:
	var eye := at - (get_parent() as Node3D).global_position
	var left := 1 << 30 if eye.distance_to(_eye) > JUMP else EACH
	if left == EACH and eye == _eye:
		return
	if left > EACH:
		_thing = 0
		_corner = 0
	_eye = eye
	var seen := 0
	while left > 0 and seen < things.size():
		var thing := things[_thing]
		var all: PackedVector3Array = thing[1]
		var out := true
		while _corner < all.size() and left > 0:
			left -= 1
			if not behind_rock(eye, all[_corner]):
				out = false
				break
			_corner += 1
		if out and _corner < all.size():
			return # goes on from this corner in the next frame
		_leave_out(thing, out)
		_corner = 0
		_thing = (_thing + 1) % things.size()
		seen += 1
		left -= 1


func _leave_out(thing: Array, out: bool) -> void:
	if thing[3] == out:
		return
	thing[3] = out
	var node: GeometryInstance3D = thing[0]
	if thing[2] == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		node.visible = not out
	else:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if out else thing[2]


## Whether a slice of the rock lies between an eye below it and a point above it. Both in the island's space.
func behind_rock(eye: Vector3, on: Vector3) -> bool:
	var from: Vector3 = slices["from"]
	var apart: float = slices["apart"]
	var lowest := maxi(0, floori((eye.y - from.y) / apart) + 1)
	var highest := mini(int(slices["high"]) - 1, ceili((on.y - from.y) / apart) - 1)
	if highest < lowest:
		return false
	_slice = clampi(_slice, lowest, highest) # the one that hid the last corner most likely hides this one too
	if _full(eye, on, _slice):
		return true
	for k in range(highest, lowest - 1, -1):
		if k != _slice and _full(eye, on, k):
			_slice = k
			return true
	return false


func _full(eye: Vector3, on: Vector3, k: int) -> bool:
	var from: Vector3 = slices["from"]
	var across := eye.lerp(on, (from.y + k * float(slices["apart"]) - eye.y) / (on.y - eye.y))
	var i := floori((across.x - from.x) / float(slices["cell"]))
	var j := floori((across.z - from.z) / float(slices["cell"]))
	var wide: int = slices["wide"]
	var deep: int = slices["deep"]
	return i >= 0 and j >= 0 and i < wide and j < deep and (slices["full"] as PackedByteArray)[(k * deep + j) * wide + i] == 1
