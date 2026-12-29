extends Node
## Autoload `Game`. Owns the phase, the current flight, its clock, its random numbers and the save.
## Others read these and call the functions; nobody else writes them.

const TITLE := &"title"
const HARBOUR := &"harbour"
const FLYING := &"flying"
const PAUSED := &"paused"
const DOWN := &"down"

const SAVE_FILE := "user://save.json"

## Read only for everyone else.
var phase: StringName = TITLE
var flight := ""
var seed_value := 1
## Physics ticks since this flight began. Stands still while paused.
var tick := 0
## Set by core/main.gd. Holds sky, kites and camera.
var world: World = null
## What is saved: {"version", "flights": {name: {"won", "best_seconds"}}, "flags": {}, "settings": {}}.
## `flags` belongs to the story and the flights, `settings` to the ui. Call `save()` after a change.
var progress: Dictionary = {}
## Empty until something stops the game from saving. The ui should show it.
var save_problem := ""
## Set by the ui: true while a menu is open that lies deeper than the pause screen. The pause action then
## belongs to the ui, as "one level back", and does not resume the game.
var menu_deep := false
## True while a flight that has begun waits behind a cover until all it can show has been drawn once
## (core/preparing.gd). The phase is already `flying`, the clock stands still. Written by core only.
var preparing := false
## Off in tests, where the window never has the focus.
var pause_without_focus := true
## "kite-..." in a build, "source" when run from the editor.
var build_id := "source"

var _preparing := Preparing.new()
var _save := SaveFile.new(SAVE_FILE)
var _player_fell := false
var _down_ticks := 0
var _was_deep := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = -100
	LeanShaders.lay_out()
	add_child(_preparing)
	var ahead := Ahead.new()
	ahead.name = "Ahead"
	add_child(ahead)
	var build: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://core/build.json")) if FileAccess.file_exists("res://core/build.json") else null
	if build is Dictionary:
		build_id = build["id"]
	Events.kite_fell.connect(func(kite: Node3D, _reason: String) -> void:
		if world != null and kite == world.player:
			_player_fell = true)
	load_progress(SAVE_FILE)


## Seconds since this flight began. Use this and never the wall clock.
func seconds() -> float:
	return float(tick) / Engine.physics_ticks_per_second


## A seeded generator with a stream of its own, so that one part's use of chance never shifts another's.
## Ask once when a flight starts and keep it.
func random(stream: String) -> RandomNumberGenerator:
	var generator := RandomNumberGenerator.new()
	generator.seed = hash("%d/%s/%s" % [seed_value, flight, stream])
	return generator


## For the ui: as start_flight, but with the cover on the screen while the world is built. Without a window the
## flight begins at once.
func open_flight(flight_name: String, with_seed: int = 1) -> void:
	if not preparing and await _preparing.cover():
		start_flight(flight_name, with_seed)


func start_flight(flight_name: String, with_seed: int = 1) -> void:
	flight = flight_name
	seed_value = with_seed
	tick = 0
	_player_fell = false
	_down_ticks = 0
	world.build(flight_name)
	_enter(FLYING)
	Events.flight_started.emit(flight, seed_value)
	# The look may change layers and materials of what now stands there. At once and before the flight is prepared,
	# or ways of drawing would be prepared that are not used, and those that are used would be missing.
	get_tree().call_group(&"look_switch", &"refresh")
	_preparing.begin(world)


## The same flight from its start, with the same seed.
func restart() -> void:
	start_flight(flight, seed_value)


## Called by the flight runner when the goal is reached or given up.
func finish_flight(won: bool) -> void:
	if won:
		var before: Dictionary = progress["flights"].get(flight, {})
		progress["flights"][flight] = {"won": true, "best_seconds": minf(seconds(), before.get("best_seconds", INF))}
		save()
	Events.flight_ended.emit(flight, won)
	to_harbour()


func to_harbour() -> void:
	_preparing.stop()
	world.clear()
	_enter(HARBOUR)


func to_title() -> void:
	_preparing.stop()
	world.clear()
	_enter(TITLE)


func pause() -> void:
	if phase == FLYING:
		_enter(PAUSED)


func resume() -> void:
	if phase == PAUSED:
		_enter(FLYING)


## Ends the program. The sound goes first: the audio thread needs a moment to let go of what was playing,
## or the engine reports it as "resources still in use at exit".
func quit(code: int = 0) -> void:
	var sound := world.get_parent().get_node_or_null(^"Sound") if world != null else null
	if sound != null:
		sound.queue_free()
		for i: int in 5:
			await get_tree().process_frame
			OS.delay_msec(20)
	get_tree().quit(code)


func save() -> bool:
	save_problem = _save.write(progress)
	if save_problem.is_empty():
		Events.game_saved.emit()
	else:
		Events.save_failed.emit(save_problem)
	return save_problem.is_empty()


## Reads another save file and keeps using it. An empty path means: never touch a file.
func load_progress(path: String) -> void:
	_save = SaveFile.new(path)
	progress = _save.read()
	save_problem = _save.problem


## Works round a crash in Godot 4.8 (github.com/godotengine/godot/issues/124217). Each change of a playing
## sound's volume retires a piece of memory that the audio thread may still be copying, and the engine frees
## it two pictures later without asking. The audio thread holds this lock while it mixes, so once a picture
## we wait until the present mix is over. Then nobody uses the old piece any more when it is freed.
## Remove this once the engine has fixed it.
func _process(_delta: float) -> void:
	AudioServer.lock()
	AudioServer.unlock()


func _physics_process(_delta: float) -> void:
	if preparing:
		return
	if phase == FLYING or phase == DOWN:
		tick += 1
	if phase == FLYING and _player_fell:
		_enter(DOWN)
	elif phase == DOWN:
		_down_ticks += 1
		if _down_ticks >= int(Rules.num("sky.restart_time") * Engine.physics_ticks_per_second):
			restart()
	if Input.is_action_just_pressed(&"pause"):
		if phase != PAUSED:
			pause()
		# The ui may have closed that menu between the press and this tick, so the last tick counts too.
		elif not menu_deep and not _was_deep:
			resume()
	_was_deep = menu_deep


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and pause_without_focus:
		pause()


func _enter(next: StringName) -> void:
	if next == phase:
		return
	var before := phase
	phase = next
	get_tree().paused = next == PAUSED or preparing
	Events.phase_changed.emit(before, next)
