extends Node3D
## Stand-in for flight/kite.tscn: turns, dives and climbs, but knows no stall and no weapons.
## It shows what World and the test driver need from a kite: `pilot`, `speed`, `hull`, `shots`,
## `place_at(pose, speed)` and `flags()`.

var pilot: Object = null
var speed := 0.0
var hull := 0.0
var shots := 0.0
var velocity := Vector3.ZERO


func _ready() -> void:
	hull = Rules.num("player_kite.hull")
	shots = Rules.num("player_arms.spring_size")
	_part(Vector3(7.0, 0.15, 1.8), Color(0.9, 0.35, 0.2))
	_part(Vector3(0.5, 0.5, 4.0), Color(0.5, 0.35, 0.2))


func place_at(pose: Transform3D, at_speed: float) -> void:
	transform = pose
	speed = at_speed


func flags() -> Array[String]:
	return ["stand_in"]


func _physics_process(delta: float) -> void:
	var asked: KiteInput = pilot.call(&"think", self, delta) if pilot != null else _from_actions()
	var turn := deg_to_rad(Rules.num("flight.best_turn_rate")) * delta
	rotation.y -= asked.steer.x * turn
	rotation.x = clampf(rotation.x + asked.steer.y * turn, -1.3, 1.3)
	var pull := Rules.num("flight.steady_pull") - Rules.num("flight.drag") * speed * speed
	pull += Rules.num("flight.gravity_along_path") * sin(-rotation.x)
	speed = maxf(speed + (pull - asked.spread * Rules.num("flight.spread_brake")) * delta, Rules.num("flight.stall_speed"))
	velocity = -basis.z * speed + Vector3.UP * Air.sample(position).lift
	position += velocity * delta
	if asked.bell:
		Events.bell_rung.emit(self, position)


func _from_actions() -> KiteInput:
	var asked := KiteInput.new()
	asked.steer = Input.get_vector(&"steer_left", &"steer_right", &"steer_down", &"steer_up")
	asked.spread = Input.get_action_strength(&"spread")
	asked.bell = Input.is_action_just_pressed(&"bell")
	return asked


func _part(size: Vector3, colour: Color) -> void:
	var shown := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	var paint := StandardMaterial3D.new()
	paint.albedo_color = colour
	mesh.material = paint
	shown.mesh = mesh
	add_child(shown)
