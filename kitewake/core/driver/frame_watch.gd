extends Node
## Flies whole flights by itself, in real time and with V-Sync off, and times every picture. Started by
## tools/measure.mjs with a file: {"flights": [...], "out": "/abs/folder", "full": false, "seconds": 600}.
## Writes one line for each slow picture to <out>/slow.csv and a summary to <out>/summary.txt.
##
## scripts: from the first tick to the start of drawing, so also loading. draw: handing the picture to the
## graphics driver, where shaders are compiled. wait: the rest, for the graphics card. gpu: what the card needed for
## a picture shortly before, as the engine measures it.

const Pilots := preload("res://tests/flights_pilots.gd")
const Play := preload("res://tests/test_flights_play.gd")
const SLOW := 16.7
const DIP := 20.0 # ms: below 50 pictures a second
const STOP := 100.0
## From here on it is worth looking for what was new in the picture. The search is not counted.
const SEARCH := 33.0
## Loading at the start is a pause before the flight. It is told apart.
const START := 0.5

var _file: FileAccess = null
var _flight := ""
var _times := PackedFloat32Array()
var _starts := PackedFloat32Array()
var _slow_scripts := 0
var _slow_draw := 0
var _slow_wait := 0
var _note := ""
var _begin := 0
var _drawing := 0
var _drawn := 0
var _resources := 0
var _memory := 0
var _shaders: Dictionary[String, bool] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)


func run(file: String, t: Check) -> void:
	var asked: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file))
	var out: String = asked["out"]
	_file = FileAccess.open(out.path_join("slow.csv"), FileAccess.WRITE)
	_file.store_line("flight,seconds,ms,scripts,draw,wait,gpu,calls,triangles,step,x,y,z,new resources,new video MB,events,shaders first seen since the last search")
	if asked.get("full", false):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(get_tree().root.get_viewport_rid(), true)
	for signal_data: Dictionary in Events.get_script().get_script_signal_list():
		var called: String = signal_data["name"]
		Events.connect(called, func(...values: Array) -> void: _tell(called, values))
	get_tree().physics_frame.connect(_mark)
	get_tree().process_frame.connect(_mark)
	RenderingServer.frame_pre_draw.connect(func() -> void: _drawing = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(func() -> void: _drawn = Time.get_ticks_usec())
	for i in 30:
		await get_tree().process_frame
	var summary := PackedStringArray(["%s, %s, %s, window %s, V-Sync %s" % [Game.build_id, RenderingServer.get_video_adapter_name(), OS.get_name(), DisplayServer.window_get_size(),
		"off" if DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED else "ON, could not be turned off"]])
	for flight: String in asked["flights"]:
		_times.clear()
		_starts.clear()
		_slow_scripts = 0
		_slow_draw = 0
		_slow_wait = 0
		_flight = flight
		var how: Dictionary = await Pilots.fly(t, flight, _hands(flight), float(asked.get("seconds", 600.0)), 1000, _keep_sky)
		_flight = ""
		summary.append_array(_sum(flight, how))
		for i in 30:
			await get_tree().process_frame
	_file.close()
	var text := "\n".join(summary)
	var note := FileAccess.open(out.path_join("summary.txt"), FileAccess.WRITE)
	note.store_string(text + "\n")
	note.close()
	for line: String in summary:
		print("MEASURE %s" % line)


## Those scripted players of the levels' checks who finish these flights.
func _hands(flight: String) -> Callable:
	match flight:
		"the_letter":
			return Pilots.good(Play.LETTER_WARM)
		"pascos_stairs":
			return Pilots.good(Play.STAIRS_GOOD)
	return Pilots.fighter("beginner", true, 1)


## The checks turn off what the sky does for the picture. Here it has to be paid for.
func _keep_sky() -> void:
	if Game.world.sky != null and not Game.world.sky.is_processing():
		Game.world.sky.set_process(true)


func _tell(called: String, values: Array) -> void:
	var what := called
	if not values.is_empty() and values[0] is Node:
		what += ":" + str((values[0] as Node).name)
	if what not in _note:
		_note += (" " if not _note.is_empty() else "") + what


## The first signal after a picture is where the next one begins.
func _mark() -> void:
	if _begin > 0 and _drawn <= _begin:
		return
	var now := Time.get_ticks_usec()
	if _begin > 0 and not _flight.is_empty():
		_count((now - _begin) / 1000.0, (_drawing - _begin) / 1000.0, (_drawn - _drawing) / 1000.0, (now - _drawn) / 1000.0)
	_note = ""
	# What the search took belongs to no picture.
	_begin = Time.get_ticks_usec()


func _count(whole: float, scripts: float, draw: float, wait: float) -> void:
	var start := Game.seconds() < START
	(_starts if start else _times).append(whole)
	var resources := int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
	var memory := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)
	if whole > SLOW:
		if not start and whole > DIP:
			var most := maxf(scripts, maxf(draw, wait))
			_slow_scripts += int(scripts == most)
			_slow_draw += int(draw == most and scripts != most)
			_slow_wait += int(wait == most and scripts != most and draw != most)
		var step := ""
		var at := Vector3.ZERO
		if Game.world != null and is_instance_valid(Game.world.player):
			at = Game.world.player.position
		if Game.world != null and is_instance_valid(Game.world.runner) and Game.world.runner.get(&"facts") != null:
			step = Game.world.runner.get(&"facts").step
		_file.store_line("%s,%.2f,%.1f,%.1f,%.1f,%.1f,%.1f,%d,%d,%s,%.0f,%.0f,%.0f,%d,%.1f,%s,%s" % [_flight, Game.seconds(), whole, scripts, draw, wait,
			RenderingServer.viewport_get_measured_render_time_gpu(get_tree().root.get_viewport_rid()),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			step, at.x, at.y, at.z, resources - _resources, (memory - _memory) / 1048576.0, _note, _new_shaders() if whole > SEARCH else ""])
	_resources = resources
	_memory = memory


## Shaders of what may be seen now and was not there at the last search: they may have been compiled since.
func _new_shaders() -> String:
	var found := PackedStringArray()
	for node: GeometryInstance3D in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		if not node.is_visible_in_tree():
			continue
		var paints: Array[Material] = [node.material_override]
		var mesh: Mesh = null
		if node is MeshInstance3D:
			mesh = (node as MeshInstance3D).mesh
			for i in (node as MeshInstance3D).get_surface_override_material_count():
				paints.append((node as MeshInstance3D).get_surface_override_material(i))
		elif node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			mesh = (node as MultiMeshInstance3D).multimesh.mesh
		if mesh != null and node.material_override == null:
			for i in mesh.get_surface_count():
				paints.append(mesh.surface_get_material(i))
		for paint: Material in paints:
			if paint is ShaderMaterial and (paint as ShaderMaterial).shader != null:
				var path := (paint as ShaderMaterial).shader.resource_path.get_file()
				if not _shaders.has(path):
					_shaders[path] = true
					found.append(path)
	return " ".join(found)


func _sum(flight: String, how: Dictionary) -> PackedStringArray:
	if _times.is_empty():
		return PackedStringArray(["%s: no pictures" % flight])
	var sorted := _times.duplicate()
	sorted.sort()
	var worst := sorted.slice(int(sorted.size() * 0.99))
	var sum := 0.0
	for one in worst:
		sum += one
	var dips := 0
	var stops := 0
	for one in sorted:
		dips += int(one > DIP)
		stops += int(one > STOP)
	var longest_start := 0.0
	for one in _starts:
		longest_start = maxf(longest_start, one)
	return PackedStringArray([
		"%s: %s after %.0f s, falls %d, %d pictures" % [flight, "finished" if how["ended"] else "NOT finished", how["seconds"], how["falls"], sorted.size()],
		"  middle %.1f ms (%.0f a second), worst 1%% %.1f ms on average, longest stop %.0f ms, loading at the start %.0f ms" % [sorted[sorted.size() / 2], 1000.0 / sorted[sorted.size() / 2], sum / worst.size(), sorted[-1], longest_start],
		"  over %.0f ms: %d pictures (most of it scripts and loading %d, drawing and compiling %d, waiting for the card %d); over %.0f ms: %d" % [DIP, dips, _slow_scripts, _slow_draw, _slow_wait, STOP, stops]])
