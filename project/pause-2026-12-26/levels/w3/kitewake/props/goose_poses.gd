class_name GoosePoses
extends RefCounted
## The goose of flight 8 has three poses in props/crate_goose.glb: `pose_calm`, `pose_angry` (neck out) and `pose_wings`
## (against the boards). `GoosePoses.be(model, &"angry")` shows one and hides the others; the body stays. By props.

const POSES: Array[StringName] = [&"calm", &"angry", &"wings"]


static func be(model: Node3D, pose: StringName) -> void:
	if pose not in POSES:
		push_error("no such goose: %s" % pose)
		return
	for part: Node3D in model.find_children("pose_*", "Node3D", true, false):
		part.visible = part.name == StringName("pose_" + pose)
