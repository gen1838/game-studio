extends Node
## Test driver. Only in test copies: tools/lib.mjs adds it as the first autoload and leaves this folder
## out of release copies. `-- --drive=<file.json>` plays a drive, `-- --check[=part]` runs tests/.
## The drive's format is in project/kitewake/architecture.md.

const RATE := 60
## Nothing is drawn until this long before a picture, which saves most of the time. A shot can ask for
## more with "warm", for example to let slow particles fill the air.
const WARM_SECONDS := 0.15
const KNOWN := ["flight", "seed", "seconds", "log_every", "out", "place", "inputs", "shots", "save", "fail_on_purpose"]


## Collects everything the engine reports as an error, from the first autoload on.
class Watch:
	extends Logger
	var lock := Mutex.new()
	var errors: Array[String] = []

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _notify: bool, type: int, traces: Array[ScriptBacktrace]) -> void:
		# Of the warnings only those count that say something is drawn wrong or is not there. As in tools/lib.mjs.
		var said := code + rationale
		if type == ERROR_TYPE_WARNING and "but it was removed at some point" not in said and not ("part " in said and " is missing" in said):
			return
		var place := "%s:%d in %s" % [file, line, function]
		for trace: ScriptBacktrace in traces:
			if trace.get_frame_count() > 0:
				place = "%s:%d in %s" % [trace.get_frame_file(0), trace.get_frame_line(0), trace.get_frame_function(0)]
				break
		lock.lock()
		var text := "%s (%s)" % [rationale if not rationale.is_empty() else code, place]
		# One line for each different error: a fault in a tick would come back 60 times a second.
		if text not in errors:
			errors.append(text)
		lock.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass

	func take() -> Array[String]:
		lock.lock()
		var found := errors.duplicate()
		errors.clear()
		lock.unlock()
		return found


var watch := Watch.new()
var _drive: Dictionary = {}
var _tick := -1
var _end := 0
var _log: FileAccess = null
## Every different error so far.
var _seen: Dictionary[String, bool] = {}
var _held: Dictionary[StringName, float] = {}
var _shots_open := 0
var _done := false


func _init() -> void:
	OS.add_logger(watch)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = 1000
	set_physics_process(false)
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--drive="):
			_begin(argument.trim_prefix("--drive="))
		elif argument.begins_with("--check"):
			# Now and not in _check: the ui is made ready in between, and would make the window full screen.
			Game.pause_without_focus = false
			_check.call_deferred(argument.trim_prefix("--check").trim_prefix("="))
		elif argument.begins_with("--measure="):
			Game.pause_without_focus = false
			_measure.call_deferred(argument.trim_prefix("--measure="))


## Drives and checks begin their flights at once. By its path and not by its name: the tools always take this folder
## from the working tree, so it has to fit a core/ of an earlier commit too.
func _no_cover() -> void:
	if ResourceLoader.exists("res://core/preparing.gd"):
		load("res://core/preparing.gd").set(&"on", false)


func _begin(path: String) -> void:
	Game.pause_without_focus = false
	_no_cover()
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary:
		push_error("Drive: %s is missing or is not a JSON object" % path)
		data = {"seconds": 0}
	_drive = data
	for key: String in _drive:
		if key not in KNOWN:
			push_error("Drive: unknown field \"%s\"" % key)
	Game.load_progress(_drive.get("save", ""))
	_end = roundi(_drive.get("seconds", 10.0) * RATE)
	if _drive.has("out"):
		_log = FileAccess.open(_drive["out"], FileAccess.WRITE)
		if _log == null:
			push_error("Drive: cannot write %s" % _drive["out"])
	for signal_data: Dictionary in Events.get_script().get_script_signal_list():
		var called: String = signal_data["name"]
		Events.connect(called, func(...values: Array) -> void: _note_event(called, signal_data["args"], values))
	RenderingServer.render_loop_enabled = false
	get_tree().physics_frame.connect(_before_tick)
	set_physics_process(true)


## Before every other node's tick: count, and start the flight in the first one.
func _before_tick() -> void:
	if _done:
		return
	_tick += 1
	if _tick == 0:
		var flight: String = _drive.get("flight", "first_flight")
		# An empty name stays at the title, for menus.
		if not flight.is_empty():
			Game.start_flight(flight, int(_drive.get("seed", 1)))
			if _drive.has("place"):
				Game.world.put(Game.world.player, _drive["place"])
		_press_for(0)


## Presses and releases what the drive wants at this tick. Called at the end of the tick before, because
## Godot shows "just pressed" only from the next tick on.
func _press_for(tick: int) -> void:
	var wanted: Dictionary[StringName, float] = {}
	for input: Dictionary in _drive.get("inputs", []):
		var from := roundi(input.get("from", 0.0) * RATE)
		var to := maxi(from + 1, roundi(input.get("to", input.get("from", 0.0)) * RATE))
		if input.has("action") and tick == from and not InputMap.has_action(input["action"]):
			push_error("Drive: no input action called %s" % input["action"])
		elif tick >= from and tick < to:
			_want(wanted, input)
	for action: StringName in _held.keys():
		if not wanted.has(action):
			_send(action, 0.0)
			_held.erase(action)
	for action: StringName in wanted:
		if _held.get(action, 0.0) != wanted[action]:
			_send(action, wanted[action])
			_held[action] = wanted[action]
	Input.flush_buffered_events()


## The left stick steers and gives a slip its direction, as it does on a gamepad.
func _want(wanted: Dictionary[StringName, float], input: Dictionary) -> void:
	if input.has("steer"):
		_want_stick(wanted, "steer", input["steer"])
		_want_stick(wanted, "slip", input["steer"])
	if input.has("slip"):
		_want_stick(wanted, "slip", input["slip"])
		wanted[&"slip"] = 1.0
	if input.has("spread"):
		wanted[&"spread"] = input["spread"]
	if input.has("action") and InputMap.has_action(input["action"]):
		wanted[StringName(input["action"])] = input.get("strength", 1.0)


func _want_stick(wanted: Dictionary[StringName, float], stick: String, at: Array) -> void:
	if at[0] != 0.0:
		wanted[StringName(stick + ("_right" if at[0] > 0.0 else "_left"))] = absf(at[0])
	if at[1] != 0.0:
		wanted[StringName(stick + ("_up" if at[1] > 0.0 else "_down"))] = absf(at[1])


func _send(action: StringName, strength: float) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = strength > 0.0
	event.strength = strength
	Input.parse_input_event(event)


## After every other node's tick: log, pictures, end.
func _physics_process(_delta: float) -> void:
	if _done:
		return
	if _drive.get("fail_on_purpose", false) and _tick == 5:
		var nothing: Node = null
		nothing.get_child(0)
	_note_errors()
	if _tick % maxi(1, int(_drive.get("log_every", 6))) == 0:
		_note_state()
	var drawing := false
	for shot: Dictionary in _drive.get("shots", []):
		var at := mini(roundi(shot["at"] * RATE), _end)
		var warm := roundi(shot.get("warm", WARM_SECONDS) * RATE)
		drawing = drawing or (_tick >= at - warm and _tick <= at)
		if _tick == at:
			_shoot(shot["file"])
	RenderingServer.render_loop_enabled = drawing or _shots_open > 0
	if _tick >= _end:
		_finish()
	else:
		_press_for(_tick + 1)


func _shoot(file: String) -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Drive: no picture without a screen: %s" % file)
		return
	_shots_open += 1
	await RenderingServer.frame_post_draw
	if get_viewport().get_texture().get_image().save_png(file) != OK:
		push_error("Drive: cannot write %s" % file)
	_shots_open -= 1


func _finish() -> void:
	_done = true
	while _shots_open > 0:
		await get_tree().process_frame
	_note_errors()
	_write({"t": _seconds(), "end": true, "errors": _seen.size(), "stand_ins": Parts.stand_ins, "build": Game.build_id})
	if _log != null:
		_log.close()
	print("DRIVE errors=%d seconds=%s stand_ins=%s" % [_seen.size(), _seconds(), ",".join(Parts.stand_ins)])
	await Game.quit(0 if _seen.is_empty() else 1)


func _note_state() -> void:
	var kites: Array[Dictionary] = []
	if Game.world != null:
		for kite: Node3D in Game.world.kites():
			kites.append({
				"id": str(kite.name),
				"position": _plain(kite.position),
				"speed": _plain(kite.get(&"speed")),
				"height": _plain(kite.position.y - Game.world.sea_level),
				"hull": _plain(kite.get(&"hull")),
				"shots": _plain(kite.get(&"shots")),
				"flags": kite.call(&"flags") if kite.has_method(&"flags") else [],
			})
	_write({"t": _seconds(), "phase": Game.phase, "kites": kites})


func _note_event(called: String, fields: Array, values: Array) -> void:
	var data := {}
	for i in values.size():
		data[fields[i]["name"]] = _plain(values[i])
	_write({"t": _seconds(), "event": called, "data": data})


func _note_errors() -> void:
	for text: String in watch.take():
		if not _seen.has(text):
			_seen[text] = true
			_write({"t": _seconds(), "error": text})


func _write(entry: Dictionary) -> void:
	if _log != null:
		_log.store_line(JSON.stringify(entry))


func _seconds() -> float:
	return snappedf(maxi(_tick, 0) / float(RATE), 0.001)


## Turns a value into something JSON can hold: a kite becomes its id, a vector a list.
func _plain(value: Variant) -> Variant:
	if value is float:
		return snappedf(value, 0.001)
	if value is Vector2:
		return [snappedf(value.x, 0.001), snappedf(value.y, 0.001)]
	if value is Vector3:
		return [snappedf(value.x, 0.001), snappedf(value.y, 0.001), snappedf(value.z, 0.001)]
	if value is Node:
		return str(value.name)
	return value


## Whole flights in real time, with the time of every picture: core/driver/frame_watch.gd, tools/measure.mjs.
func _measure(file: String) -> void:
	Game.load_progress("")
	var meter: Node = load("res://core/driver/frame_watch.gd").new()
	add_child(meter)
	await meter.call(&"run", file, load("res://tests/check.gd").new(get_tree(), watch))
	for found: String in watch.take():
		print("MEASURE said: %s" % found)
	await Game.quit(0)


func _check(part: String) -> void:
	_no_cover()
	Game.load_progress("")
	var runner: Node = load("res://tests/run.gd").new()
	get_tree().root.add_child(runner)
	get_tree().quit(await runner.call(&"run", part, watch))
