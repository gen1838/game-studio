extends FlightPiece
## The last picture of a flight: a second camera that stands still, while a load comes to rest and the kites fly on by themselves.
## {"piece": "held_view", "camera": [x, y, z], "at": [x, y, z], "seconds": 4.5, "kites": {"player": {"position", "yaw", "speed", "path"}, ...},
##  "load": [{"to": [x, y, z]}, {"to": [x, y, z], "in": seconds}, ...]}. The first point of "load" is where it is seen first.
## "rail": height of the underside of a rail along Z from which it hangs on a rope. "until_said": a line that may finish first.
## From here on the flight is won: the player's kite has a racer's pilot, and no key does anything but skip the picture.

## Degrees from the lowest to the highest line of the picture.
const LENS := 45.0
## Seconds before a press skips. A button held since before the cut does not count.
const SKIP_FROM := 0.5
const SKIPS: Array[StringName] = [&"fire", &"bell", &"line", &"slip", &"slip_left", &"slip_right", &"slip_up", &"slip_down", &"spread"]

## Seconds after which it ends, whoever is still talking.
const LONGEST := 6.0

var _camera: Camera3D = null


func begin() -> void:
	for id: String in step["kites"]:
		var kite: Node3D = player() if id == "player" else facts.kites.get(id)
		if not is_instance_valid(kite):
			continue
		var data: Dictionary = step["kites"][id]
		var pilot := Racer.new({"path": data["path"], "patience": 0.0}, facts.map)
		kite.set(&"pilot", pilot)
		if id != "player":
			facts.pilots[id] = pilot
		Game.world.put(kite, data)
	var bell := Game.world.get_node_or_null(^"SharedBell") as FlightSharedBell
	if bell != null:
		bell.come_to_rest(step["load"], float(step.get("rail", INF)))
	_camera = Camera3D.new()
	_camera.name = "HeldView"
	_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_camera.fov = LENS
	_camera.far = Game.world.camera.far
	_camera.near = Game.world.camera.near
	_camera.cull_mask = Game.world.camera.cull_mask
	_camera.environment = Game.world.camera.environment
	_camera.attributes = Game.world.camera.attributes
	Game.world.add_child(_camera)
	_camera.look_at_from_position(LaneMap.point(step["camera"]), LaneMap.point(step["at"]))
	_camera.make_current()


func tick(_delta: float) -> StringName:
	_hide_display()
	if facts.in_step >= float(step.get("seconds", 4.5)) and (_is_said() or facts.in_step >= LONGEST):
		return DONE
	if facts.in_step >= SKIP_FROM and SKIPS.any(func(action: StringName) -> bool: return Input.is_action_just_pressed(action)):
		return DONE
	return &""


func _is_said() -> bool:
	return not step.has("until_said") or facts.is_true({"after": step["until_said"]})


## Every tick, because the pause shows the display again. If it can keep the spoken words alone, it does.
func _hide_display() -> void:
	var ui := Game.world.get_parent().get_node_or_null(^"Ui")
	var display: Variant = ui.get(&"display") if ui != null else null
	if display is Control:
		if &"only_words" in display:
			display.set(&"only_words", true)
		else:
			display.visible = false


func target() -> Vector3:
	return LaneMap.point(step["at"])


func leads() -> bool:
	return false
