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
## Off in tests, where the window never has the focus.
var pause_without_focus := true
## "kite-..." in a build, "source" when run from the editor.
var build_id := "source"

var _save := SaveFile.new(SAVE_FILE)
var _player_fell := false
var _down_ticks := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = -100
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


func start_flight(flight_name: String, with_seed: int = 1) -> void:
	flight = flight_name
	seed_value = with_seed
	tick = 0
	_player_fell = false
	_down_ticks = 0
	world.build(flight_name)
	_enter(FLYING)
	Events.flight_started.emit(flight, seed_value)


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
	world.clear()
	_enter(HARBOUR)


func to_title() -> void:
	world.clear()
	_enter(TITLE)


func pause() -> void:
	if phase == FLYING:
		_enter(PAUSED)


func resume() -> void:
	if phase == PAUSED:
		_enter(FLYING)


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


func _physics_process(_delta: float) -> void:
	if phase == FLYING or phase == DOWN:
		tick += 1
	if phase == FLYING and _player_fell:
		_enter(DOWN)
	elif phase == DOWN:
		_down_ticks += 1
		if _down_ticks >= int(Rules.num("sky.restart_time") * Engine.physics_ticks_per_second):
			restart()
	if Input.is_action_just_pressed(&"pause"):
		if phase == PAUSED:
			resume()
		else:
			pause()
	elif Input.is_action_just_pressed(&"restart") and (phase == FLYING or phase == DOWN):
		restart()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and pause_without_focus:
		pause()


func _enter(next: StringName) -> void:
	if next == phase:
		return
	var before := phase
	phase = next
	get_tree().paused = next == PAUSED
	Events.phase_changed.emit(before, next)
