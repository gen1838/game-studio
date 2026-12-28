class_name World
extends Node3D
## Puts one flight together from the owners' folders. Each constant below is a loading point: as soon as
## the file exists it is used, and until then a plain stand-in from core/standin/ takes its place.

const SKY := "res://sky/sky.tscn"
const KITE := "res://flight/kite.tscn"
const PLAYER_PILOT := "res://flight/player_pilot.gd"
const CAMERA := "res://flight/chase_camera.gd"
const EFFECTS := "res://look/effects.tscn"
const RUNNER := "res://flights/runner.gd"
const FLIGHT := "res://flights/%s.json"

## Values for `layers` and `cull_mask`: seen only in the mirror, a light stand-in for something heavy, or only in the
## main picture. The mirror has a budget of its own, see architecture.md.
const MIRROR_ONLY := 4
const MAIN_ONLY := 8

## The contents of flights/<name>.json, or an empty dictionary.
var flight: Dictionary = {}
## Height of the cloud sea's top in metres, from the flight's "sea_level".
var sea_level := 0.0
var sky: Node = null
var player: Node3D = null
var camera: Camera3D = null
var runner: Node = null

var _sky_flight := ""
var _kites: Array[Node3D] = []
## Kites whose attack has been warned of and has not ended.
var _attackers: Array[Node3D] = []


func _ready() -> void:
	Events.attack_warned.connect(func(kite: Node3D, _target: Node3D) -> void:
		if kite not in _attackers:
			_attackers.append(kite))
	Events.attack_ended.connect(func(kite: Node3D) -> void: _attackers.erase(kite))


## The effects' shaders move by the flight's clock, whichever sky the flight has.
func _process(_delta: float) -> void:
	if ProjectSettings.has_setting("shader_globals/kw_time"):
		RenderingServer.global_shader_parameter_set(&"kw_time", Game.seconds())


## The values all shaders share start as project.godot declares them: a clear morning. A sky changes what it
## wants. Without this, a sky that sets none of them would show the light and haze of the flight before.
func _fresh_shader_values() -> void:
	for setting: Dictionary in ProjectSettings.get_property_list():
		var path: String = setting["name"]
		if path.begins_with("shader_globals/"):
			var declared: Dictionary = ProjectSettings.get_setting(path)
			if not str(declared["type"]).begins_with("sampler"):
				RenderingServer.global_shader_parameter_set(path.trim_prefix("shader_globals/"), declared["value"])
	if ProjectSettings.has_setting("shader_globals/cloud_y"):
		RenderingServer.global_shader_parameter_set(&"cloud_y", sea_level)


## Builds the flight. A restart keeps the sky, because building islands may be slow.
func build(flight_name: String) -> void:
	var keep_sky := sky != null and _sky_flight == flight_name
	_clear_kites()
	flight = Parts.data(FLIGHT % flight_name)
	sea_level = flight.get("sea_level", 0.0)
	if not keep_sky:
		_clear_sky()
		_sky_flight = flight_name
		_fresh_shader_values()
		# A flight may name a sky of its own, as the practice flight does.
		sky = Parts.make(flight.get("sky", SKY), "res://core/standin/sky.gd")
		sky.name = "Sky"
		add_child(sky)
		if sky.has_method(&"setup"):
			sky.call(&"setup", flight)
	Air.source = sky if sky.has_method(&"sample_air") else null

	player = add_kite(&"player", Parts.make(PLAYER_PILOT, ""), flight.get("start", {}))
	camera = Parts.make(CAMERA, "res://core/standin/camera.gd")
	camera.name = "Camera"
	camera.process_physics_priority = 100
	camera.cull_mask &= ~MIRROR_ONLY
	camera.set(&"target", player)
	add_child(camera)
	camera.make_current()
	if ResourceLoader.exists(EFFECTS):
		_add_extra(Parts.make(EFFECTS, ""), "Effects")
	if ResourceLoader.exists(RUNNER):
		runner = Parts.make(RUNNER, "")
		runner.process_physics_priority = -50
		_add_extra(runner, "Runner")
	_out_of_mirror()
	# Before the flight is prepared, or its cover would prepare what the look then draws in another way.
	get_tree().call_group(&"look_switch", &"refresh")


## The mirror hangs just behind the player's own kite, whose wing would hide part of what follows.
func _out_of_mirror() -> void:
	var look := player.get_node_or_null(^"Look")
	if look == null:
		return
	var leave_out := func(node: Node) -> void:
		if node is GeometryInstance3D:
			(node as GeometryInstance3D).layers = MAIN_ONLY
	for node: Node in look.find_children("*", "GeometryInstance3D", true, false):
		leave_out.call(node)
	# What it puts on later, too.
	look.child_entered_tree.connect(leave_out)


## The only way to put a kite into the air. `pilot` answers `think(kite, delta) -> KiteInput`.
## `place`: {"position": [x, y, z], "yaw": 0, "pitch": 0, "speed": 34}, all optional, angles in degrees.
func add_kite(id: StringName, pilot: Object, place: Dictionary = {}) -> Node3D:
	var kite: Node3D = Parts.make(KITE, "res://core/standin/kite.gd")
	kite.name = id
	if pilot is Node:
		kite.add_child(pilot)
	kite.set(&"pilot", pilot)
	add_child(kite)
	kite.add_to_group(&"kites")
	_kites.append(kite)
	put(kite, place)
	Events.kite_added.emit(kite)
	return kite


func remove_kite(kite: Node3D) -> void:
	_kites.erase(kite)
	# His pilot will not think again, so nobody else can say it.
	if kite in _attackers:
		Events.attack_ended.emit(kite)
	Events.kite_removed.emit(kite)
	kite.queue_free()


## Moves a kite to a place. Yaw 0 looks along -Z, 90 along +X. Pitch above 0 is nose up.
func put(kite: Node3D, place: Dictionary) -> void:
	var at: Array = place.get("position", [0.0, sea_level + Rules.num("sky.start_height"), 0.0])
	var angles := Vector3(deg_to_rad(place.get("pitch", 0.0)), -deg_to_rad(place.get("yaw", 0.0)), 0.0)
	var pose := Transform3D(Basis.from_euler(angles), Vector3(at[0], at[1], at[2]))
	kite.call(&"place_at", pose, float(place.get("speed", Rules.num("flight.level_speed"))))
	kite.reset_physics_interpolation()


## Every kite in the air, the player first, in the order they were added.
func kites() -> Array[Node3D]:
	return _kites.duplicate()


## Removes everything, for harbour and title.
func clear() -> void:
	_clear_kites()
	_clear_sky()


func _add_extra(node: Node, called: String) -> void:
	node.name = called
	add_child(node)


func _clear_kites() -> void:
	for child: Node in get_children():
		if child != sky:
			# Out of the tree now, so that nothing of the old flight runs or keeps its name.
			remove_child(child)
			child.queue_free()
	_kites.clear()
	_attackers.clear()
	player = null
	camera = null
	runner = null


func _clear_sky() -> void:
	Air.source = null
	_sky_flight = ""
	if sky != null:
		remove_child(sky)
		sky.queue_free()
		sky = null
