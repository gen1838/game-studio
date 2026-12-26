extends Camera3D
## Stand-in for flight/chase_camera.gd: sits behind the kite. World sets `target` and makes it current.

var target: Node3D = null


func _ready() -> void:
	far = 4000.0
	_physics_process(0.0)


func _physics_process(_delta: float) -> void:
	if is_instance_valid(target):
		var behind := target.global_basis.z
		look_at_from_position(target.global_position + behind * 14.0 + Vector3.UP * 4.0, target.global_position - behind * 20.0)
