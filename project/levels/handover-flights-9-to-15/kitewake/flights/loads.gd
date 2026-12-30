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
## Worn out: how high its cloth still stands, 1 is full.
const SLACK := 0.62

var _shown: Dictionary[String, Node3D] = {}
## Metres from the kite, for those on the line.
var _off: Dictionary[String, Vector3] = {}
var _pose: StringName = &""
var _honked_at := -INF


func _physics_process(delta: float) -> void:
	if facts == null or not is_instance_valid(facts.player):
		return
	var place := 0
	# What was delivered is gone.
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
			_shown[id].rotation.y = lerp_angle(_shown[id].rotation.y, yaw, 1.0 - exp(-SWING * delta))
			_fold(_shown[id], true)
			if load.has("adrift"):
				_shown[id].scale = Vector3.ONE
			_off[id] = _off.get(id, _shown[id].position - facts.player.position).lerp(hang, 1.0 - exp(-SWING * delta))
			_shown[id].position = facts.player.position + _off[id]
			place += 1
		else:
			_off.erase(id)
			_fold(_shown[id], false)
			_shown[id].position = load["at"]
		if load.get("shy", false):
			# Tired, it cannot hold the crate level any more.
			_shown[id].rotation.x = lerp_angle(_shown[id].rotation.x, 0.0 if load["hooked"] else deg_to_rad(22.0) * float(load.get("tired", 0.0)), 1.0 - exp(-delta))
			var cloth := _shown[id].find_child("cloth", true, false) as Node3D
			if cloth != null:
				# The slack cloth sinks down over it: that is seen from far, as the tilt is not.
				cloth.scale.y = lerpf(cloth.scale.y, lerpf(1.0, SLACK, float(load.get("tired", 0.0))), 1.0 - exp(-delta))
			_feel(_shown[id], load)


func _ready() -> void:
	Events.line_spoken.connect(func(who: String, _key: String) -> void:
		if who == "goose" and facts != null:
			_honked_at = facts.seconds)


## Its neck points to +Z of the model, so that side turns to the player.
func _feel(goose: Node3D, load: Dictionary) -> void:
	var to: Vector3 = facts.player.position - goose.position
	var pose := &"calm"
	if facts.seconds - maxf(facts.flinched_at, _honked_at) < WINGS or not load["hooked"] and load.get("upset", false):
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
			return model
	var box := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = Vector3(1.6, 0.06, 1.1) if id == "letter" else Vector3(1.3, 1.3, 1.3)
	box.mesh = shape
	return box
