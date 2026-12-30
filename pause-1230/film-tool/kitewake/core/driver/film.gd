extends Node
## Films a flight with the engine's movie writer: every picture is drawn, however long it takes. Started by
## tools/film.mjs with a file: {"flight", "pilot" or "path", "place", "step", "seed", "drive",
## "from", "to", "size", "signs", "camera", "who", "sound"}. "sound" is "mix", or one of "wind",
## "effects" and "music" for a run that draws no world and gives only that sound. With "stills", a list of seconds, only
## those are drawn. With "scout" it films nothing and says what happens when.
##
## The movie writer begins with the program and cannot wait. So a plain sheet hides everything until the film's first
## picture, and the tool cuts the film where the sheet goes away. Until shortly before, nothing is drawn, which saves time.

const Pilots := preload("res://tests/flights_pilots.gd")
const RATE := 60
## The tool takes one of the first pictures to learn what the sheet looks like.
const SHEET := 40
## Seconds drawn behind the sheet, so that streaks, seeds and grass are there in the first picture.
const WARM := 1.5
## Seconds drawn before each still.
const STILL := 0.15
const LAND := 1
## Buses that are not heard in each kind of sound. Nobody ever speaks.
const SILENT := {
	"mix": ["Voices", "Menu"],
	"wind": ["Voices", "Menu", "Music", "Signals", "Kites"],
	"effects": ["Voices", "Menu", "Music", "Air", "Flutter"],
	"music": ["Voices", "Menu", "Signals", "Wind"],
}
## How far a colour may be from grey: a compressed picture is never quite exact.
const GREY := 0.03

var _asked: Dictionary = {}
var _sheet := CanvasLayer.new()
var _camera: Camera3D = null
var _flutter_duck := AudioEffectAmplify.new()
var _shot: Dictionary = {}
var _tick := -1
var _done := false
## Where the camera of a fly-by stands, and directions that follow the kite a moment late.
var _stand := Vector3.INF
var _way := Vector3.ZERO
var _up := Vector3.UP
## Meshes and pictures of kites that were looked at, and whether they are grey.
var _looked: Dictionary[Resource, bool] = {}


func _init() -> void:
	name = "Film"
	process_mode = Node.PROCESS_MODE_ALWAYS
	# After the game's own camera.
	process_physics_priority = 101
	set_physics_process(false)


## Gives the drive to play, or an empty dictionary when a scripted pilot flies.
func prepare(path: String) -> Dictionary:
	_asked = JSON.parse_string(FileAccess.get_file_as_string(path))
	if _asked.get("scout", false):
		for signal_data: Dictionary in Events.get_script().get_script_signal_list():
			var called: String = signal_data["name"]
			Events.connect(called, func(...values: Array) -> void: _tell(called, values))
		return {}
	_shot = _asked["camera"]
	var paper := ColorRect.new()
	paper.color = Color(0.2, 0.2, 0.2)
	paper.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sheet.layer = 128
	_sheet.add_child(paper)
	add_child(_sheet)
	if not _asked.has("drive"):
		return {}
	var drive: Dictionary = _asked["drive"]
	drive["seconds"] = float(_asked["to"]) + 0.5
	drive.erase("shots")
	drive.erase("out")
	return drive


## Nobody speaks in a film, and no words of the story show.
func _hush() -> void:
	for link: Dictionary in Events.line_spoken.get_connections():
		var whose: Object = (link["callable"] as Callable).get_object()
		var script := whose.get_script() as Script if whose != null else null
		if script != null and (script.resource_path.begins_with("res://ui/") or script.resource_path.begins_with("res://sound/")):
			Events.line_spoken.disconnect(link["callable"])
	var sound: Sound = Sound._it
	if sound == null:
		push_error("Film: there is no sound")
		return
	# The same takes in every run, or the four files would not belong together.
	sound._rng.seed = 1
	# The flutter of the own wings belongs to the wind, but it shares a bus with bolts and hits.
	AudioServer.add_bus()
	var flutter := AudioServer.bus_count - 1
	AudioServer.set_bus_name(flutter, &"Flutter")
	AudioServer.set_bus_send(flutter, &"Wind")
	AudioServer.add_bus_effect(flutter, _flutter_duck)
	for kind: String in ["flutter", "luff"]:
		sound._loops[kind].bus = &"Flutter"
	_keep_silent()


func _keep_silent() -> void:
	for bus: String in SILENT[_asked["sound"]]:
		AudioServer.set_bus_mute(AudioServer.get_bus_index(bus), true)
	_flutter_duck.volume_db = Sound._it._duckers["Kites"].volume_db
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(&"Flutter"), AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Kites")))


## The size comes from the settings the tool puts beside the program: the movie writer reads it before anything runs.
func set_size() -> void:
	if _asked.get("scout", false):
		return
	_hush()
	var root := get_tree().root
	root.msaa_3d = Viewport.MSAA_4X
	# The same flight again, so it fits the picture. The black shows the tool where the sheet goes away.
	root.disable_3d = _asked["sound"] != "mix" or _asked.get("blind", false)
	if root.disable_3d:
		RenderingServer.set_default_clear_color(Color.BLACK)


## Waits until the tool can know the sheet, then nothing is drawn until shortly before the film.
func begin() -> void:
	for i in SHEET:
		await get_tree().process_frame
	# The engine names the size of the picture times the scale of the signs.
	var size := Vector2i((get_tree().root.get_texture().get_size() / get_tree().root.content_scale_factor).round())
	if size != Vector2i(int(_asked["size"][0]), int(_asked["size"][1])):
		_done = true
		print("FILM stopped: the picture is %d x %d. Is the screen smaller than the film?" % [size.x, size.y])
		get_tree().quit(1)
		return
	RenderingServer.render_loop_enabled = false
	set_physics_process(true)


func fly(t: Check) -> void:
	if _asked.get("scout", false):
		set_physics_process(true)
	else:
		await begin()
	if _asked.has("test"):
		# A check that flies by itself, with things that are not in the game. The film ends it.
		var parts: PackedStringArray = str(_asked["test"]).split(":")
		await load("res://tests/" + parts[0]).new().call(parts[1], t)
	else:
		var flight: String = _asked["flight"]
		await Pilots.fly(t, flight, _pilot(flight), float(_asked["to"]) + 0.5, 1000, _keep_sky, _asked.get("step", ""))
	if not _done:
		push_error("Film: the flight ended before second %s" % _asked["to"])


func _pilot(flight: String) -> Callable:
	var who: String = _asked.get("pilot", "own")
	var number := int(_asked.get("seed", 1))
	if _asked.has("path"):
		return Pilots.good(_asked["path"])
	if who == "attack":
		return func(_map: LaneMap, _step: int) -> Object: return Attacker.new()
	if who != "own":
		return Pilots.fighter(who, true, number)
	match flight:
		"ring_for_ladle":
			return Pilots.by_ear("ladle.harbour", number)
		"nine_to_me":
			var rescue: GDScript = load("res://tests/test_flights_rescue.gd")
			return func(_map: LaneMap, _step: int) -> Object: return rescue.get_script_constant_map()["Rescuer"].new(number)
	return load("res://core/driver/frame_watch.gd").new()._hands(flight)


## Goes straight for the rival and shoots when he is near and in front.
class Attacker:
	extends RefCounted

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var rival: Node3D = null
		for other: Node3D in Game.world.kites():
			if other != kite:
				rival = other
		if rival == null:
			return KiteInput.new()
		var way := rival.position - kite.position
		var asked := Steering.ask(kite, Steering.toward(kite, rival.position))
		# Behind him he brakes, or he would fly past.
		if way.length() < 30.0:
			asked.spread = 0.5
		asked.fire = way.length() < 55.0 and Steering.heading(kite).angle_to(way) < 0.12
		return asked


## The checks turn off what the sky does for the picture.
func _keep_sky() -> void:
	if Game.world.sky == null:
		return
	if not Game.world.sky.is_processing():
		Game.world.sky.set_process(true)


func _physics_process(_delta: float) -> void:
	if Game.phase == Game.TITLE or Game.world == null or not is_instance_valid(Game.world.player):
		return
	_tick += 1
	if _tick == 0 and _asked.has("place"):
		Game.world.put(Game.world.player, _asked["place"])
	if _asked.get("scout", false):
		_scout()
		return
	if _done:
		return
	_keep_silent()
	_keep_sky()
	if not _asked.get("warm", true):
		_hide_warm_air()
	var start := roundi(float(_asked["from"]) * RATE)
	if _tick == maxi(0, start - roundi(WARM * RATE)):
		RenderingServer.render_loop_enabled = true
		var ui := get_tree().root.find_child("Ui", true, false) as CanvasLayer
		if ui != null and (not _asked.get("signs", false) or _asked["sound"] != "mix"):
			ui.visible = false
	if _asked.has("stills"):
		RenderingServer.render_loop_enabled = _asked["stills"].any(func(second: float) -> bool: return absf(_tick / float(RATE) - second + STILL / 2.0) <= STILL / 2.0 + 0.05)
	if _tick >= start - roundi(WARM * RATE):
		if (_tick - start) % RATE == 0 or _tick == start - roundi(WARM * RATE) or _tick == 0:
			var real := _real_ones()
			if not real.is_empty():
				# The sheet is up or the tool throws the film away: it needs "FILM done".
				_done = true
				_sheet.visible = true
				print("FILM stopped: %s" % real)
				get_tree().quit(1)
				return
		_film((start - _tick) / float(RATE))
	if _tick == start:
		_sheet.visible = false
	if _tick >= roundi(float(_asked["to"]) * RATE) and not _done:
		_done = true
		print("FILM done")
		if _asked.has("test"):
			Game.quit(0)


## `left`: seconds until the film's first picture, below zero during the film.
func _film(left: float) -> void:
	var kite := Game.world.player
	var at := kite.global_position
	var nose := -kite.global_basis.z
	var fresh := _camera == null
	if fresh:
		_camera = Camera3D.new()
		_camera.near = 0.25
		_camera.far = Game.world.camera.far
		_camera.cull_mask = Game.world.camera.cull_mask
		_camera.fov = _shot.get("fov", 60.0)
		_camera.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_camera)
		_way = nose
	# The game makes its own camera current at the start and after every fall.
	if not _camera.is_current():
		_camera.make_current()
	if _asked["who"] == "eyes":
		var look := kite.get_node_or_null(^"Look") as KiteModel
		var head := look.global_transform * look.kite.head_at if look != null and look.kite != null else at
		# With the whole kite go its shadow and what trails from its wings.
		kite.visible = false
		var share := 1.0 if fresh else 1.0 - exp(-1.0 / RATE / float(_shot["late"]))
		var turn := kite.global_basis.orthonormalized()
		_camera.global_transform = Transform3D(turn if fresh else _camera.global_basis.orthonormalized().slerp(turn, share), head)
		if fresh:
			_camera.reset_physics_interpolation()
		return
	if _shot["kind"] == "game":
		var game := Game.world.camera
		_camera.global_transform = game.global_transform
		_camera.fov = minf(game.fov * float(_shot.get("wider", 1.0)), 110.0)
		if fresh:
			_camera.reset_physics_interpolation()
		return
	_way = _way.slerp(nose, 1.0 - exp(-1.0 / RATE / maxf(_shot.get("late", 0.15), 0.01))).normalized() if _way.dot(nose) > -0.99 else nose
	var flat := Vector3(_way.x, 0.0, _way.z).normalized()
	var right := flat.cross(Vector3.UP)
	var eye := at
	var to := at
	match _shot["kind"]:
		"beside":
			eye = at - (_way * Vector3(1.0, 0.6, 1.0)).normalized() * float(_shot["back"]) + Vector3.UP * float(_shot["up"]) + right * float(_shot["side"])
			to = at + _way * float(_shot.get("aim", 6.0))
		"look_back":
			eye = at + _way * float(_shot["ahead"]) + Vector3.UP * float(_shot["up"]) + right * float(_shot["side"])
		"orbit":
			var angle := deg_to_rad(float(_shot["from"]) - maxf(-left, 0.0) * float(_shot["turn"]))
			eye = at + flat.rotated(Vector3.UP, angle) * float(_shot["away"]) + Vector3.UP * float(_shot["up"])
		"fly_by":
			if not _stand.is_finite():
				# As far ahead as the kite will be when the film begins.
				var there := at + nose * (float(kite.get(&"speed")) * maxf(left, 0.0) + float(_shot["ahead"]))
				_stand = there + right * float(_shot["side"]) + Vector3.UP * float(_shot["up"])
				if _shot.has("at"):
					_stand = Vector3(_shot["at"][0], _shot["at"][1], _shot["at"][2])
				_stand = _free(at, _stand)
			eye = _stand
	if _shot["kind"] != "fly_by":
		eye = _free(at, eye)
	if eye.distance_to(to) > 0.1:
		# "roll": how much of the kite's bank the horizon shows.
		_up = _up.slerp(Vector3.UP.slerp(kite.global_basis.y.normalized(), float(_shot.get("roll", 0.0))), 1.0 if fresh else 1.0 - exp(-1.0 / RATE / 0.18)).normalized()
		_camera.look_at_from_position(eye, to, _up)
	if fresh:
		_camera.reset_physics_interpolation()


## What a film may not show (decision D60): a kite or pilot that is not grey. Empty if all is well.
## The warning pennant is red on purpose: it is a signal of the game and part of nobody's kite.
func _real_ones() -> String:
	var models := get_tree().root.find_children("*", "Node3D", true, false).filter(func(node: Node) -> bool: return node is KiteModel)
	if models.is_empty():
		return "no kite was found to look at"
	for model: KiteModel in models:
		var whose := "the kite of %s" % model.person
		var seen := 0
		for shown: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			for i in shown.mesh.get_surface_count() if shown.mesh != null else 0:
				var paint := shown.get_surface_override_material(i) as ShaderMaterial
				if paint == null or not paint.get_shader_parameter(&"paint") is Texture2D:
					continue
				seen += 1
				var picture: Texture2D = paint.get_shader_parameter(&"paint")
				if not _looked.has(picture):
					_looked[picture] = _is_grey_picture(picture)
				if not _looked.has(shown.mesh):
					_looked[shown.mesh] = _are_grey_corners(shown.mesh)
				if not (_looked[picture] and _looked[shown.mesh]):
					return "%s is not plain grey. Real kites and people never show in a film" % whose
		if seen == 0:
			return "%s has nothing that could be checked" % whose
	return ""


func _is_grey(color: Color) -> bool:
	return maxf(color.r, maxf(color.g, color.b)) - minf(color.r, minf(color.g, color.b)) <= GREY


func _is_grey_picture(picture: Texture2D) -> bool:
	var image := picture.get_image()
	if image == null or image.is_empty():
		return false
	image = image.duplicate()
	if image.is_compressed() and image.decompress() != OK:
		return false
	for y in range(0, image.get_height(), maxi(1, image.get_height() / 128)):
		for x in range(0, image.get_width(), maxi(1, image.get_width() / 128)):
			if not _is_grey(image.get_pixel(x, y)):
				return false
	return true


func _are_grey_corners(mesh: Mesh) -> bool:
	for i in mesh.get_surface_count():
		var colors: Variant = mesh.surface_get_arrays(i)[Mesh.ARRAY_COLOR]
		if colors != null and not Array(colors).all(_is_grey):
			return false
	return true


## One line a second, and one for each event: to find the moments worth a film.
func _scout() -> void:
	var kite := Game.world.player
	if _tick % RATE == 0:
		var nose := -kite.global_basis.z
		var near := ""
		for other in Game.world.kites():
			if other != kite:
				var way := kite.global_position.direction_to(other.global_position)
				near += " %s %.0f m %s" % [other.name, kite.global_position.distance_to(other.global_position), "ahead" if nose.dot(way) > 0.8 else "behind" if nose.dot(way) < -0.5 else "beside"]
		print("SCOUT %5.1f at %s, %.0f m/s, nose %.0f, bank %.0f, lift %.1f, cloud %.1f, step %s,%s" % [_tick / float(RATE), Vector3i(kite.global_position), float(kite.get(&"speed")), rad_to_deg(asin(clampf(nose.y, -1.0, 1.0))),
			rad_to_deg(kite.global_basis.get_euler().z), Air.sample(kite.global_position).lift, Air.sample(kite.global_position).cloud, Game.world.runner.get(&"facts").step if Game.world.runner != null and Game.world.runner.get(&"facts") != null else "", near])
	if _tick >= roundi(float(_asked["to"]) * RATE) and not _done:
		_done = true
		print("FILM done")


func _tell(called: String, values: Array) -> void:
	if called in ["phase_changed", "game_saved", "line_spoken"] or _tick < 0:
		return
	print("SCOUT %5.1f     %s %s" % [_tick / float(RATE), called, ", ".join(values.map(func(value: Variant) -> String: return str((value as Node).name) if value is Node else str(value)))])


## Strokes, seeds and the small cloud over them, for a film about something else.
func _hide_warm_air() -> void:
	if _tick % 30 != 0:
		return
	for node: Node in get_tree().root.find_children("*", "MeshInstance3D", true, false):
		if node is SeedsLook or node is PuffLook:
			node.layers = 0
			if node.get_parent().get_parent() == Game.world.sky:
				for shown: VisualInstance3D in node.get_parent().find_children("*", "VisualInstance3D", true, false):
					shown.layers = 0


## Nearer to the kite if there is rock between.
func _free(from: Vector3, to: Vector3) -> Vector3:
	var ray := PhysicsRayQueryParameters3D.create(from, to, LAND)
	var hit := Game.world.get_world_3d().direct_space_state.intersect_ray(ray)
	return to if hit.is_empty() else from.lerp(hit["position"], 0.9)
