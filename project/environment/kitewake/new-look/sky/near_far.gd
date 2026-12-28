class_name SkyNearFar
extends Node
## Shows each thing of a group either as its near model with ink or as its far one, whichever its own distance asks
## for. Everything stays one draw call for each material. Child of one of the nodes it looks after.

const FAR := 150.0
## Metres the camera moves before the group is sorted again.
const STEP := 6.0

## [node, its MultiMesh, where the part sits in the model, true for the far model]
var parts: Array[Array] = []
var places: Array[Transform3D] = []
var tones: PackedColorArray = []
## Up to here a thing shows its near model and its ink.
var until := FAR
## The same for all things at once, for a look whose near models end sooner. Set by look/soft/soft_look.gd.
static var most := INF
var _most := INF
var _eye := Vector3.INF
var _near: PackedInt32Array = []
var _sorted := false


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	sort_for(camera.global_position)


## Shows what someone at this place in the world sees.
func sort_for(at: Vector3) -> void:
	var eye := (get_parent() as Node3D).global_transform.affine_inverse() * at
	if _sorted and eye.distance_to(_eye) < STEP and _most == most:
		return
	_eye = eye
	_most = most
	var near: PackedInt32Array = []
	var far: PackedInt32Array = []
	for i in places.size():
		if places[i].origin.distance_to(eye) < minf(until, most):
			near.append(i)
		else:
			far.append(i)
	if _sorted and near == _near:
		return
	_sorted = true
	_near = near
	for part: Array in parts:
		var many: MultiMesh = part[1]
		var chosen := far if part[3] else near
		(part[0] as Node3D).visible = not chosen.is_empty()
		many.visible_instance_count = chosen.size()
		for k in chosen.size():
			many.set_instance_transform(k, places[chosen[k]] * (part[2] as Transform3D))
			many.set_instance_color(k, tones[chosen[k]])
