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
const STOP := 50.0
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
var _ways: Dictionary[String, bool] = {}
## Pictures of the flight in which loading, scripts or compiling alone took longer than DIP.
var _held_up := 0
## Size of each file of compiled shaders at the last search, and whose it is.
var _compiled: Dictionary[String, int] = {}
var _called: Dictionary[String, String] = {}
## What the cover drew in the last picture. By the time of the search it has already set out the next one.
var _way := ""
## Nothing is drawn before this second of the flight, to come quickly to a place.
var _from := 0.0
## Tick of the last search.
var _looked := 0
## Shaders changed for a first day. Nobody else may hold them yet, and then the change would be lost.
var _kept: Array[Shader] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)


func run(file: String, t: Check) -> void:
	var asked: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file))
	var out: String = asked["out"]
	_file = FileAccess.open(out.path_join("slow.csv"), FileAccess.WRITE)
	_file.store_line("flight,seconds,ms,scripts,draw,wait,gpu,calls,triangles,step,x,y,z,new resources,new video MB,events,ways of drawing first in view since the last search,compiled since the last stop")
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
	RenderingServer.frame_pre_draw.connect(func() -> void:
		_way = load("res://core/preparing.gd").get(&"drawing") if ResourceLoader.exists("res://core/preparing.gd") else ""
		_drawing = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(func() -> void: _drawn = Time.get_ticks_usec())
	var title := await _title()
	var summary := PackedStringArray(["%s, %s, %s, window %s, V-Sync %s" % [Game.build_id, RenderingServer.get_video_adapter_name(), OS.get_name(), DisplayServer.window_get_size(),
		"off" if DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED else "ON, could not be turned off"]])
	if not title.is_empty():
		summary.append(title)
	_from = asked.get("from", 0.0)
	if asked.get("bare", false) and ResourceLoader.exists("res://core/preparing.gd"):
		load("res://core/preparing.gd").set(&"on", false)
		summary.append("without the cover: nothing is prepared")
	if asked.get("first_day", false):
		var number: int = asked.get("day", 0)
		if number == 0:
			number = 1000 + int(Time.get_unix_time_from_system()) % 1000000
		summary.append("first day: %d shaders changed by the number %d, so nothing compiled before can be used again" % [as_on_the_first_day("res://", number), number])
		# The changed shaders have other names, so the game's own list does not fit them.
		var list := "res://tests/days/%d.json" % number
		if FileAccess.file_exists(list) and ResourceLoader.exists("res://core/lean_shaders.gd"):
			summary.append("  empty cache files laid out for them: %d" % load("res://core/lean_shaders.gd").call(&"lay_out", list))
		else:
			summary.append("  no list of names for this number: the engine compiles all variants, slower than in the player's game")
	if asked.get("parts", false):
		summary.append_array(await _parts(asked["flights"][0]))
		_write(out, summary) # already now: the flights may take too long
	for flight: String in asked["flights"]:
		_times.clear()
		_starts.clear()
		_slow_scripts = 0
		_slow_draw = 0
		_slow_wait = 0
		_held_up = 0
		_flight = flight
		var how: Dictionary = await Pilots.fly(t, flight, _hands(flight), float(asked.get("seconds", 600.0)), 1000, _keep_sky)
		_flight = ""
		RenderingServer.render_loop_enabled = true
		summary.append_array(_sum(flight, how))
		for i in 30:
			await get_tree().process_frame
	_file.close()
	_write(out, summary)
	for line: String in summary:
		print("MEASURE %s" % line)


func _write(out: String, summary: PackedStringArray) -> void:
	var note := FileAccess.open(out.path_join("summary.txt"), FileAccess.WRITE)
	note.store_string("\n".join(summary) + "\n")
	note.close()


## What the start of a flight is made of, one part after the other and without the cover. After this the first flight is
## no first flight any more, so its start says nothing. By their paths, because this folder has to fit earlier commits.
func _parts(flight: String) -> PackedStringArray:
	var said := PackedStringArray(["parts of a start, in ms (the start of %s below is a second one)" % flight])
	var pieces: GDScript = load("res://sky/pieces.gd")
	var from := Time.get_ticks_usec()
	var biggest: Mesh = null
	for called: String in pieces.call(&"names"):
		for part: Dictionary in pieces.call(&"_model", called):
			var mesh: Mesh = part["mesh"]
			if biggest == null or mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() > biggest.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size():
				biggest = mesh
	said.append("  all models of the list: %.0f" % _since(from))
	from = Time.get_ticks_usec()
	for i in 20:
		biggest.surface_get_arrays(0)
	said.append("  one mesh of %d corners back from the graphics card: %.2f" % [biggest.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size(), _since(from) / 20.0])
	from = Time.get_ticks_usec()
	for file in ResourceLoader.list_directory("res://sky/baked"):
		load("res://sky/baked/" + file)
	said.append("  all finished islands from the disk: %.0f" % _since(from))
	var cover: bool = load("res://core/preparing.gd").get(&"on")
	load("res://core/preparing.gd").set(&"on", false)
	for i in 2:
		from = Time.get_ticks_usec()
		Game.start_flight(flight, 1)
		said.append("  building %s, time %d: %.0f" % [flight, i + 1, _since(from)])
		Game.to_harbour()
	for i in 2:
		said.append(await _end_parts(flight, i + 1))
	load("res://core/preparing.gd").set(&"on", cover)
	return said


## The end of a won flight, piece by piece, as Game.finish_flight() does it, but without its file.
func _end_parts(flight: String, time: int) -> String:
	Game.start_flight(flight, 1)
	for i in 10:
		await RenderingServer.frame_post_draw
	var said := PackedStringArray()
	var from := Time.get_ticks_usec()
	Game.progress["flights"][flight] = {"won": true, "best_seconds": 1.0}
	Events.flight_ended.emit(flight, true)
	said.append("flight_ended %.1f" % _since(from))
	from = Time.get_ticks_usec()
	Game.world.clear()
	said.append("clearing the world %.1f" % _since(from))
	Game.phase = Game.HARBOUR
	for link: Dictionary in Events.phase_changed.get_connections():
		from = Time.get_ticks_usec()
		(link["callable"] as Callable).call(Game.FLYING, Game.HARBOUR)
		if _since(from) >= 0.5:
			var whose: Object = (link["callable"] as Callable).get_object()
			said.append("%s %.1f" % [(whose.get_script() as Script).resource_path.get_file() if whose != null and whose.get_script() != null else "?", _since(from)])
	from = Time.get_ticks_usec()
	await RenderingServer.frame_pre_draw
	said.append("rest until drawing, where the old world is let go %.1f" % _since(from))
	for i in 3:
		from = Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		said.append("picture %.1f" % _since(from))
	return "  end of %s, time %d: %s" % [flight, time, ", ".join(said)]


func _since(from: int) -> float:
	return (Time.get_ticks_usec() - from) / 1000.0


## Waits at the title until core/ahead.gd has read everything. Nobody may see that in the title's picture.
func _title() -> String:
	for i in 30:
		await get_tree().process_frame
	var ahead := Game.get_node_or_null(^"Ahead")
	if ahead == null:
		return ""
	var begun := Time.get_ticks_usec()
	var longest := 0.0
	var pictures := 0
	while not ahead.call(&"is_done") and Time.get_ticks_usec() - begun < 60000000:
		var before := Time.get_ticks_usec()
		await get_tree().process_frame
		longest = maxf(longest, (Time.get_ticks_usec() - before) / 1000.0)
		pictures += 1
	return "title: reading ahead took %.1f s in %d pictures, the longest %.0f ms\n  %s: no picture at the title over %.0f ms" % [
		(Time.get_ticks_usec() - begun) / 1000000.0, pictures, longest, "FAILED" if longest > STOP else "passed", STOP]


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
	RenderingServer.render_loop_enabled = Game.preparing or Game.seconds() >= _from or Game.phase != Game.FLYING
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
	_held_up += int(not start and maxf(scripts, draw) > DIP)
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
		_file.store_line("%s,%.2f,%.1f,%.1f,%.1f,%.1f,%.1f,%d,%d,%s,%.0f,%.0f,%.0f,%d,%.1f,%s,%s,%s" % [_flight, Game.seconds(), whole, scripts, draw, wait,
			RenderingServer.viewport_get_measured_render_time_gpu(get_tree().root.get_viewport_rid()),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			step, at.x, at.y, at.z, resources - _resources, (memory - _memory) / 1048576.0, _note, _new_ways() if whole > SEARCH and not Game.preparing else "", "; ".join(_new_compiled()) if whole > SEARCH else ""])
	# What came into view without a stop is not to be blamed for the next one.
	if whole <= SEARCH and Game.tick >= _looked + 15:
		_new_ways()
	if whole > SEARCH or Game.tick >= _looked + 15 or Game.tick < _looked:
		_looked = Game.tick
	_resources = resources
	_memory = memory


## Makes this run count as a first day: the graphics driver, too, keeps what it has compiled, by the shader's text.
## Each shader of the game gets a sum that never changes the picture, with a number of its own for this run.
func as_on_the_first_day(folder: String, number: int) -> int:
	var changed := 0
	for entry in ResourceLoader.list_directory(folder):
		var path := folder.path_join(entry)
		if entry.ends_with("/"):
			changed += as_on_the_first_day(path.trim_suffix("/"), number)
		elif entry.get_extension() == "gdshader":
			var shader: Shader = load(path)
			var into := "COLOR" if shader.get_mode() == Shader.MODE_SKY else "ALBEDO"
			var where := "SKY_COORDS.x" if shader.get_mode() == Shader.MODE_SKY else "FRAGCOORD.x"
			var end := _end_of(shader.code, "void sky()" if shader.get_mode() == Shader.MODE_SKY else "void fragment()")
			if end > 0:
				shader.code = shader.code.insert(end, "\n\t%s.r += %s < -%d.5 ? 1.0 : 0.0;\n" % [into, where, number])
				_kept.append(shader)
				changed += 1
	return changed


## Where the last bracket of this function is.
func _end_of(code: String, called: String) -> int:
	var at := code.find(called)
	if at < 0:
		return -1
	at = code.find("{", at)
	var deep := 0
	for i in range(at, code.length()):
		deep += int(code[i] == "{") - int(code[i] == "}")
		if deep == 0:
			return i
	return -1


## What the engine has compiled since the last search. It keeps a file for each shader and saves it again with each
## further variant. The files have numbers for names; which shader it is, is learned while the cover draws one at a time.
## A stop in drawing without any of this was made by the graphics driver alone.
func _new_compiled(folder := "user://shader_cache") -> PackedStringArray:
	var found := PackedStringArray()
	for inside in DirAccess.get_directories_at(folder):
		found.append_array(_new_compiled(folder.path_join(inside)))
	for file in DirAccess.get_files_at(folder):
		var path := folder.path_join(file)
		var opened := FileAccess.open(path, FileAccess.READ)
		var bytes := opened.get_length() if opened != null else 0
		var before: int = _compiled.get(path, 0)
		if bytes == before:
			continue
		_compiled[path] = bytes
		if not _called.has(path):
			_called[path] = "%s %s" % [file.left(6), _way.get_slice(",", 0)]
		found.append("%s %s %+d kB%s" % ["new" if before == 0 else "more", _called[path], (bytes - before) / 1024, "" if _way.is_empty() else " by " + _way.replace(",", "")])
	return found


## Ways of drawing (core/preparing.gd) that are in view now and were not at the last search: the graphics driver may
## have compiled them since.
func _new_ways() -> String:
	var found := PackedStringArray()
	var camera := get_viewport().get_camera_3d()
	# By its path, because this folder has to fit a core/ of an earlier commit too.
	if camera == null or not ResourceLoader.exists("res://core/preparing.gd"):
		return ""
	var preparing: GDScript = load("res://core/preparing.gd")
	for node: GeometryInstance3D in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		if not preparing.call(&"in_view", node, camera):
			continue
		for way: String in preparing.call(&"ways", node):
			if not _ways.has(way):
				_ways[way] = true
				found.append(way.replace(",", ""))
	return "; ".join(found)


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
	var whole_start := 0.0
	for one in _starts:
		longest_start = maxf(longest_start, one)
		whole_start += one
	return PackedStringArray([
		"%s: %s after %.0f s, falls %d, %d pictures" % [flight, "finished" if how["ended"] else "NOT finished", how["seconds"], how["falls"], sorted.size()],
		"  middle %.1f ms (%.0f a second), worst 1%% %.1f ms on average, longest stop %.0f ms" % [sorted[sorted.size() / 2], 1000.0 / sorted[sorted.size() / 2], sum / worst.size(), sorted[-1]],
		"  until half a second into the flight: %.1f s in %d pictures, the longest %.1f s" % [whole_start / 1000.0, _starts.size(), longest_start / 1000.0],
		"  %s: %d pictures in flight needed more than %.0f ms for scripts, loading or compiling" % ["FAILED" if _held_up > 0 else "passed", _held_up, DIP],
		"  over %.0f ms: %d pictures (most of it scripts and loading %d, drawing and compiling %d, waiting for the card %d); over %.0f ms: %d" % [DIP, dips, _slow_scripts, _slow_draw, _slow_wait, STOP, stops]])
