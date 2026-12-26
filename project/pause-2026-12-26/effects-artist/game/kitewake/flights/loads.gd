class_name FlightLoads
extends Node3D
## Shows the crates of a flight where `facts.loads` says they are: adrift under their cloths, or in a row
## behind and below the player once they are on the line. The runner makes it. A load's model is
## props/<its id>.glb, else props/crate.glb, else a plain box. Adrift it shows its part `cloth`, on the line
## `cloth_folded`.

## Metres from the kite to the first load on the line, and from one to the next.
const LINE := Vector3(0.0, -4.0, 5.0)
const NEXT := Vector3(0.0, -1.2, 3.5)

var facts: FlightFacts = null

var _shown: Dictionary[String, Node3D] = {}


func _physics_process(delta: float) -> void:
	if facts == null or not is_instance_valid(facts.player):
		return
	var place := 0
	for id: String in facts.loads:
		var load: Dictionary = facts.loads[id]
		if not _shown.has(id):
			_shown[id] = _model(id)
			add_child(_shown[id])
			# effects draws the line to the nearest of these.
			_shown[id].add_to_group(&"crates")
			_shown[id].position = load["at"]
			_fold(_shown[id], load["hooked"])
		if load["hooked"]:
			# It swings after the kite, a little late.
			var hang: Vector3 = facts.player.position + facts.player.basis.orthonormalized() * (LINE + NEXT * place)
			_fold(_shown[id], true)
			_shown[id].position = _shown[id].position.lerp(hang, 1.0 - exp(-9.0 * delta))
			place += 1
		else:
			_fold(_shown[id], false)
			_shown[id].position = load["at"]


static func _fold(model: Node3D, folded: bool) -> void:
	for part: Node3D in model.find_children("cloth*", "Node3D", true, false):
		part.visible = folded == (part.name == &"cloth_folded")


static func _model(id: String) -> Node3D:
	for path: String in ["res://props/%s.glb" % id, "res://props/crate.glb"]:
		if ResourceLoader.exists(path):
			var model: Node3D = (load(path) as PackedScene).instantiate()
			for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
				part.mesh = AnimeLook.painted(part.mesh, {})
				part.layers = SkyLight.LAND_LAYER
				AnimeLook.dress(part)
			return model
	var box := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = Vector3(1.3, 1.3, 1.3)
	box.mesh = shape
	return box
