class_name FlightLoads
extends Node3D
## Shows the crates of a flight where `facts.loads` says they are: adrift under their cloths, or hanging
## beside the player once they are on the line. The runner makes it. A load's model is
## props/<its id>.glb, else props/crate.glb, else a plain box. Adrift it shows its part `cloth`, on the line
## `cloth_folded`. The goose shows how it feels about you: calm, angry when you are near, wings when it jumps or honks.

## Metres from the kite to the loads on the line, in the order of catching. The picture ends about a metre under
## his feet, so they hang beside him: the first two left, the third, the goose, right, where no board covers it.
const HANG: Array[Vector3] = [Vector3(-2.1, -1.2, -0.6), Vector3(-3.6, -1.1, -1.2), Vector3(2.2, -1.1, -0.6)]
## On a deck they stand beside his feet.
const STAND := 0.05
## How quickly it follows a turn, 1/s.
const SWING := 5.0

var facts: FlightFacts = null

## The goose: metres at which it gets angry, seconds its wings are out, and m/s below which it rides calmly.
const ANGRY := 160.0
const WINGS := 1.0
const CALM_SPEED := 26.0

var _shown: Dictionary[String, Node3D] = {}
## Metres from the kite, for those on the line.
var _off: Dictionary[String, Vector3] = {}
var _pose: StringName = &""
var _honked_at := -INF

## What is tied on from the start leans on its rope like a pendulum: this share of the true angle, at most so many degrees, so quickly (1/s).
const LEAN := 0.5
const LEAN_MOST := 22.0
const LEAN_EASE := 2.5
## Its direction without the lean, the pull it feels, and the kite's velocity one tick ago.
var _yaw := 0.0
var _pull := Vector3.ZERO
var _velocity := Vector3.INF
## The other model of a load that "stands", shown on a deck.
var _standing: Node3D = null


func _physics_process(delta: float) -> void:
	if facts == null or not is_instance_valid(facts.player):
		return
	var place := 0
	for id: String in _shown.keys():
		if not facts.loads.has(id):
			_shown[id].queue_free()
			_shown.erase(id)
			_off.erase(id)
	for id: String in facts.loads:
		var load: Dictionary = facts.loads[id]
		if not _shown.has(id):
			_shown[id] = _model(load.get("model", id))
			# "adrift": so many times as large until it is on the line, to be seen from afar.
			_shown[id].scale = Vector3.ONE * float(load.get("adrift", load.get("scale", 1.0)))
			if load.has("hang"):
				# Tied on from the start: effects draws the rope to here.
				_shown[id].set_meta(&"tied", Vector3(0.0, 0.1, 0.0))
			add_child(_shown[id])
			# effects draws the line to the nearest of these.
			_shown[id].add_to_group(&"crates")
			_shown[id].position = load["at"]
			_fold(_shown[id], load["hooked"])
		if load.get("stowed", false) and load["hooked"]:
			# A letter goes into the satchel as soon as it is on the line.
			_shown[id].visible = false
			_shown[id].remove_from_group(&"crates")
		elif load["hooked"]:
			# It hangs straight down whatever the wings do, and swings round after the kite a little late.
			var ahead := Steering.heading(facts.player)
			var yaw := atan2(-ahead.x, -ahead.z)
			var hang: Vector3 = Basis(Vector3.UP, yaw) * (load["hang"] if load.has("hang") else _place(place))
			if load.has("hang"):
				# Without the tilt of the last tick, which _tilt adds anew.
				_shown[id].rotation = Vector3(0.0, _yaw, 0.0)
			_shown[id].rotation.y = lerp_angle(_shown[id].rotation.y, yaw, 1.0 - exp(-SWING * delta))
			_yaw = _shown[id].rotation.y if load.has("hang") else _yaw
			_fold(_shown[id], true)
			if load.has("adrift"):
				_shown[id].scale = Vector3.ONE
			_off[id] = _off.get(id, _shown[id].position - facts.player.position).lerp(hang, 1.0 - exp(-SWING * delta))
			_shown[id].position = facts.player.position + _off[id]
			if load.has("hang"):
				_tilt(_shown[id], delta)
				_stand(id, load, yaw)
			place += 1
		else:
			_off.erase(id)
			_fold(_shown[id], false)
			_shown[id].position = load["at"]
		if load.get("shy", false):
			_feel(_shown[id], load)


func _ready() -> void:
	Events.line_spoken.connect(func(who: String, _key: String) -> void:
		if who == "goose" and facts != null:
			_honked_at = facts.seconds)


## Only the picture leans; `facts.loads` knows nothing of it.
func _tilt(model: Node3D, delta: float) -> void:
	var velocity: Vector3 = facts.player.get(&"velocity")
	if _velocity.is_finite() and velocity.distance_to(_velocity) < 5.0:
		_pull = _pull.lerp((velocity - _velocity) / delta, 1.0 - exp(-LEAN_EASE * delta))
	_velocity = velocity
	var side := Vector3(_pull.x, 0.0, _pull.z) * LEAN
	if side.length() < 0.01:
		return
	var angle := minf(atan(side.length() / 9.8), deg_to_rad(LEAN_MOST))
	model.rotate(Vector3.UP.cross(side).normalized(), angle)


## "stands": another model as long as the kite is on a deck, beside the pilot's feet and without a rope.
func _stand(id: String, load: Dictionary, yaw: float) -> void:
	if str(load.get("stands", "")).is_empty():
		return
	var down: bool = "landed" in facts.player.call(&"flags")
	if down and _standing == null:
		_standing = _model(load["stands"])
		_standing.scale = Vector3.ONE * float(load.get("scale", 1.0))
		add_child(_standing)
	if down == _shown[id].visible:
		_shown[id].visible = not down
		if down:
			_shown[id].remove_from_group(&"crates")
		else:
			_shown[id].add_to_group(&"crates")
	if _standing != null:
		_standing.visible = down
		_standing.position = facts.player.position + Basis(Vector3.UP, yaw) * Vector3(load["hang"].x, STAND, load["hang"].z)
		_standing.rotation.y = yaw


## Its neck points to +Z of the model, so that side turns to the player.
func _feel(goose: Node3D, load: Dictionary) -> void:
	var to: Vector3 = facts.player.position - goose.position
	var pose := &"calm"
	if facts.seconds - maxf(facts.flinched_at, _honked_at) < WINGS:
		pose = &"wings"
	elif load["hooked"] and float(facts.player.get(&"speed")) > CALM_SPEED or not load["hooked"] and to.length() < ANGRY:
		pose = &"angry"
	if not load["hooked"] and Vector2(to.x, to.z).length() > 1.0:
		goose.rotation.y = atan2(to.x, to.z)
	if pose != _pose and goose.find_child("pose_calm", true, false) != null:
		_pose = pose
		GoosePoses.be(goose, pose)


func _place(number: int) -> Vector3:
	var at := HANG[mini(number, HANG.size() - 1)]
	return Vector3(at.x, STAND, at.z) if "landed" in facts.player.call(&"flags") else at


static func _fold(model: Node3D, folded: bool) -> void:
	for part: Node3D in model.find_children("cloth*", "Node3D", true, false):
		part.visible = folded == (part.name == &"cloth_folded")


static func _model(id: String) -> Node3D:
	for path: String in ["res://props/%s.glb" % id, "" if id == "letter" else "res://props/crate.glb"]:
		if ResourceLoader.exists(path):
			var model: Node3D = (load(path) as PackedScene).instantiate()
			for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
				part.mesh = AnimeLook.painted(part.mesh, {})
				part.layers = SkyLight.LAND_LAYER
				AnimeLook.dress(part)
			return model
	var box := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = Vector3(1.6, 0.06, 1.1) if id == "letter" else Vector3(1.3, 1.3, 1.3)
	box.mesh = shape
	return box
