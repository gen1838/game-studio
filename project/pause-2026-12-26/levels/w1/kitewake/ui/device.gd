class_name UiDevice
extends Node
## Knows which device the player used last. One of these lives in ui.tscn; everybody may read `pad` and `brand`.

signal changed()

const STICK_MOVED := 0.4
const MOUSE_MOVED := 6.0

static var pad := false
## "letters" (Xbox, Steam and unknown), "shapes" (PlayStation) or "switch".
static var brand := "letters"
static var current: UiDevice = null


func _init() -> void:
	current = self


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var pads := Input.get_connected_joypads()
	if not pads.is_empty():
		_use(true, pads[0])


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		_use(true, event.device)
	elif event is InputEventJoypadMotion and absf(event.axis_value) > STICK_MOVED:
		_use(true, event.device)
	elif event is InputEventKey and event.pressed or event is InputEventMouseButton and event.pressed:
		_use(false, 0)
	elif event is InputEventMouseMotion and event.relative.length() > MOUSE_MOVED:
		_use(false, 0)


func _use(is_pad: bool, device: int) -> void:
	var called := brand
	if is_pad:
		var model := Input.get_joy_name(device).to_lower()
		called = "letters"
		for part: String in ["playstation", "dualsense", "dualshock", "ps3", "ps4", "ps5", "sony"]:
			if model.contains(part):
				called = "shapes"
		for part: String in ["nintendo", "switch", "joy-con"]:
			if model.contains(part):
				called = "switch"
	if is_pad != pad or called != brand:
		pad = is_pad
		brand = called
		changed.emit()
