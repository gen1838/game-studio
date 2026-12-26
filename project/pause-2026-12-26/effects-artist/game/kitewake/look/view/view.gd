extends Node3D
## Looks at any kite and any effect without playing: run view.tscn, change picture with left and right.
## For pictures on disk: `-- --shots=/folder [--only=behind,bank] [--kite=tam]`. Saves each and quits.

## `frames`: how long to wait for the picture. `act`: what happens in it, see _act.
const VIEWS := {
	"behind": {"from": Vector3(0, 2.6, 10), "at": Vector3(0, 0.7, -8), "fov": 60.0},
	"side": {"from": Vector3(-8, 1.0, 1.5), "at": Vector3(0, 0.2, 1.5), "fov": 55.0},
	"bank": {"from": Vector3(0, 2.6, 10.5), "at": Vector3(1.5, 0.7, -8), "fov": 60.0, "bank": 58.0, "load": 2.5},
	"stall": {"from": Vector3(0, 2.6, 9.5), "at": Vector3(0, 0.4, -8), "fov": 58.0, "speed": 14.0, "stalled": true, "load": 0.1},
	"dive": {"from": Vector3(0, 2.6, 13), "at": Vector3(0, 0.4, -8), "fov": 68.0, "speed": 56.0, "load": 0.8},
	"brake": {"from": Vector3(0, 2.6, 9.5), "at": Vector3(0, 0.4, -8), "fov": 58.0, "speed": 21.0, "spread": 1.0, "load": 1.2},
	"hurt": {"from": Vector3(-3, 3.4, 8.5), "at": Vector3(0, 0.3, 0), "fov": 58.0, "hurt": 0.75},
	"front": {"from": Vector3(1.5, 0.6, -8), "at": Vector3(0, 0.3, 0), "fov": 55.0, "pennant": true, "glance": false},
	"pennant_side": {"from": Vector3(-14, 2.0, 1), "at": Vector3(0, 1.6, 2), "fov": 55.0, "pennant": true},
	"far": {"from": Vector3(0, 0, 200), "at": Vector3(0, 0, 0), "fov": 60.0, "row": true},
	"far_front": {"from": Vector3(0, 0, -250), "at": Vector3(0, 0, 0), "fov": 60.0, "row": true, "pennant": true},
	# With --backdrop=/any/picture.png: the warning in front of a real place, seen by whoever is attacked.
	"warned": {"from": Vector3(0, 0, -200), "at": Vector3(0, 0, 0), "fov": 65.0, "pennant": true, "places": [[1105, 590], [905, 900], [760, 330], [400, 330], [300, 860]]},
	"bolts": {"from": Vector3(0, 0, 0), "at": Vector3(0, 0, -50), "fov": 62.0, "kites": 0, "frames": 26, "act": "bolts"},
	"hit": {"from": Vector3(0, 2.6, 11), "at": Vector3(0, 0.4, -8), "fov": 58.0, "frames": 9, "act": "hit"},
	"hit_late": {"from": Vector3(0, 2.6, 11), "at": Vector3(0, 0.4, -8), "fov": 58.0, "frames": 38, "act": "hit"},
	"slip": {"from": Vector3(0, 2.6, 11), "at": Vector3(0, 0.4, -8), "fov": 60.0, "frames": 30, "act": "slip", "bank": -35.0, "load": 1.8},
	"speed": {"from": Vector3(0, 2.6, 13), "at": Vector3(0, 0.4, -8), "fov": 68.0, "speed": 58.0, "load": 0.8, "frames": 45, "act": "speed"},
	"warm": {"from": Vector3(0, 2.6, 10), "at": Vector3(0, 0.7, -8), "fov": 60.0, "frames": 40, "act": "warm"},
	"warm_inside": {"from": Vector3(0, 2.6, 10), "at": Vector3(0, 0.7, -8), "fov": 60.0, "frames": 40, "act": "warm_inside"},
	"sink": {"from": Vector3(0, 2.6, 10), "at": Vector3(0, 0.7, -8), "fov": 60.0, "frames": 40, "act": "sink"},
	"bell_near": {"from": Vector3(0, 2.6, 10), "at": Vector3(0, 0.7, -8), "fov": 60.0, "frames": 40, "act": "bell_near", "fog": true},
	"bell_far": {"from": Vector3(0, 2.6, 10), "at": Vector3(0, 0.7, -8), "fov": 60.0, "frames": 40, "act": "bell_far", "fog": true},
	"bell_false": {"from": Vector3(0, 2.6, 10), "at": Vector3(0, 0.7, -8), "fov": 60.0, "frames": 33, "act": "bell_false", "fog": true},
	"great_bell": {"from": Vector3(0, 2.6, 10), "at": Vector3(0, 0.7, -8), "fov": 60.0, "frames": 60, "act": "great_bell", "fog": true},
	"great_bell_behind": {"from": Vector3(0, 2.6, 10), "at": Vector3(0, 0.7, -8), "fov": 60.0, "frames": 60, "act": "great_bell_behind", "fog": true},
}

var _kites: Array[KiteModel] = []
var _camera := Camera3D.new()
var _name := "behind"
var _person := "tam"
var _effects: Effects
var _around: Environment
var _sides: Array[Node3D] = []
var _extra: Array[Node] = []
var _frame := 0


func _ready() -> void:
	_scenery()
	add_child(_camera)
	_camera.far = 3000.0
	_effects = (load("res://look/effects.tscn") as PackedScene).instantiate()
	add_child(_effects)
	Air.source = self
	var folder := ""
	var only: PackedStringArray = PackedStringArray(VIEWS.keys())
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--shots="):
			folder = argument.trim_prefix("--shots=")
		elif argument.begins_with("--only="):
			only = argument.trim_prefix("--only=").split(",")
		elif argument.begins_with("--kite="):
			_person = argument.trim_prefix("--kite=")
	for name in only:
		if VIEWS.has(name):
			_name = name
			_show()
			if folder.is_empty():
				return
			for i in 95:
				_step()
			for i in int(VIEWS[name].get("frames", 2)):
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(folder.path_join(name + ".png"))
			print("%s: %d draw calls, %d triangles in the whole picture" % [name, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	if not folder.is_empty():
		if _kites.is_empty():
			return get_tree().quit()
		var kite := _kites[0]
		print("kite: %d triangles, %d surfaces, problems: %s" % [kite.kite.triangles, kite.kite.textures.size(), kite.kite.problems])
		var start := Time.get_ticks_usec()
		for i in 1000:
			kite.pose(34.0, 0.3, 1.0, false, 0.0, 1.0 / 60.0)
		print("pose: %.0f microseconds" % ((Time.get_ticks_usec() - start) / 1000.0))
		get_tree().quit()


func _physics_process(_delta: float) -> void:
	for step: int in [-1, 1]:
		if Input.is_action_just_pressed(&"ui_right" if step > 0 else &"ui_left"):
			var names := VIEWS.keys()
			_name = names[posmod(names.find(_name) + step, names.size())]
			_show()
			return
	_step()


func _process(delta: float) -> void:
	_act(VIEWS[_name].get("act", ""), delta)
	_frame += 1


## The air for the effects, as a sky would give it.
func sample_air(_position: Vector3, out: Air) -> void:
	out.lift = 8.0 if _name == "warm_inside" else (-6.0 if _name == "sink" else 0.0)
	out.cloud = 1.0 if VIEWS[_name].has("fog") else 0.0


func _act(what: String, delta: float) -> void:
	var again := _frame % 150 == 0
	match what:
		"bolts":
			# At you from 110 m, against cloud, sky and rock, and some of yours going out.
			if _frame % 15 == 0:
				for x: float in [-60.0, -8.0, 45.0]:
					var from := Vector3(x, 18.0 if x < -10.0 else 1.0, -110.0)
					_effects.bolts.fire(from, (Vector3(x * 0.02, -0.5, 0) - from).normalized() * 150.0, true)
				_effects.bolts.fire(Vector3(3, -1.5, -8), Vector3(6, 3, -150), false)
		"hit":
			if again:
				_effects.scraps.burst(Vector3(1.8, 0.6, 0.4), Vector3.ZERO)
				_effects.scraps.burst(Vector3(-30, 14, -90), Vector3.ZERO)
		"slip", "speed":
			if again and what == "slip":
				_effects.streaks.start(_kites[0])
			var t := minf(_frame % 150 / 30.0, 1.0)
			var side := -20.0 * smoothstep(0.0, 1.0, t) if what == "slip" else 0.0
			var ahead := float(VIEWS[_name].get("speed", 34.0)) * (_frame % 150) / 60.0
			_kites[0].position = Vector3(side, 0, -ahead)
			_kites[0].reset_physics_interpolation()
			_camera.position = (VIEWS[_name]["from"] as Vector3) + Vector3(side * 0.6, 0, -ahead)
			_camera.reset_physics_interpolation()
			if what == "speed":
				_effects.speed_lines.follow(_camera.position, Vector3(0, 0, -58), delta)
		"warm":
			if _frame == 0:
				for place: Array in [[Vector3(-190, -160, -330), 8.0], [Vector3(170, -120, -420), -6.0]]:
					var column := AirDrift.column(60.0, 300.0, place[1])
					column.position = place[0]
					add_child(column)
					_extra.append(column)
		"bell_near", "bell_far", "bell_false":
			if again:
				_effects.bells.ring(Vector3(3, 6, -20) if what == "bell_near" else Vector3(-60, 40, -380) if what == "bell_far" else Vector3(20, 10, -120), what == "bell_false")


		"great_bell", "great_bell_behind":
			if _frame % 400 == 0:
				Effects.great_bell(Vector3(500, 0, -700 if what == "great_bell" else 700))


func _show() -> void:
	for kite in _kites:
		kite.queue_free()
	_kites.clear()
	for old in _extra:
		old.queue_free()
	_extra.clear()
	_effects.clear()
	_frame = 0
	var view: Dictionary = VIEWS[_name]
	var places: Array[Vector3] = [Vector3.ZERO]
	if view.get("kites", 1) == 0:
		places.clear()
	if view.has("places"):
		# Places in a picture of 1920 by 1080, turned into metres at that distance.
		places.clear()
		var metre := 540.0 / (absf(view["from"].z) * tan(deg_to_rad(float(view["fov"]) * 0.5)))
		for spot: Array in view["places"]:
			places.append(Vector3(-(spot[0] - 960.0) / metre, (540.0 - spot[1]) / metre, 0))
	if view.has("row"):
		# Against sky, cloud and rock, at the same distance.
		places = [Vector3(-55, 22, 0), Vector3(0, -6, 0), Vector3(62, -4, 0)]
	for place in places:
		var kite := KiteModel.new()
		add_child(kite)
		kite.setup(_person if not view.has("pennant") else "rival")
		kite.position = place
		kite.rotation.z = -deg_to_rad(view.get("bank", 0.0))
		kite.set_pennant(view.has("pennant"))
		kite.set_hurt(view.get("hurt", 0.0))
		_kites.append(kite)
	_camera.fov = view["fov"]
	_camera.look_at_from_position(view["from"], view["at"])
	_camera.make_current()
	_camera.reset_physics_interpolation()
	# Only what is behind the kite, so that nothing hides it.
	var from: Vector3 = view["from"]
	_sides[0].visible = from.z > -1.0 and not view.has("fog")
	_sides[1].visible = from.z < 0.0 and not view.has("fog") and not view.has("places")
	if view.has("places"):
		_hang_backdrop()
	_around.fog_enabled = view.has("fog")
	# As in the real sky. It changes how strong added light looks.
	_around.adjustment_enabled = view.get("act", "").begins_with("great_bell")


func _hang_backdrop() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--backdrop="):
			var picture := Image.load_from_file(argument.trim_prefix("--backdrop="))
			var paint := StandardMaterial3D.new()
			paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			paint.albedo_texture = ImageTexture.create_from_image(picture)
			var sheet := QuadMesh.new()
			var tall := 2.0 * 900.0 * tan(deg_to_rad(_camera.fov * 0.5))
			sheet.size = Vector2(tall * picture.get_width() / picture.get_height(), tall)
			sheet.material = paint
			var shown := MeshInstance3D.new()
			shown.mesh = sheet
			shown.position = Vector3(0, 0, -900)
			_camera.add_child(shown)
			_extra.append(shown)


func _step() -> void:
	var view: Dictionary = VIEWS[_name]
	for kite in _kites:
		kite.pose(view.get("speed", 34.0), deg_to_rad(view.get("bank", 0.0)), view.get("load", 1.0), view.get("stalled", false), view.get("spread", 0.0), 1.0 / 60.0)


func _scenery() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 35, 0)
	sun.light_color = Color(1.0, 0.95, 0.85)
	sun.light_energy = 1.15
	add_child(sun)
	var around := Environment.new()
	var sky := Sky.new()
	var paint := ProceduralSkyMaterial.new()
	paint.sky_top_color = Color(0.32, 0.58, 0.80)
	paint.sky_horizon_color = Color(0.74, 0.87, 0.90)
	paint.ground_horizon_color = Color(0.93, 0.95, 0.95)
	paint.ground_bottom_color = Color(0.82, 0.88, 0.93)
	sky.sky_material = paint
	around.background_mode = Environment.BG_SKY
	around.sky = sky
	around.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	around.ambient_light_color = Color(0.72, 0.80, 0.92)
	around.ambient_light_energy = 0.55
	var world := WorldEnvironment.new()
	world.environment = around
	add_child(world)
	_around = around
	around.fog_light_color = Color(0.90, 0.93, 0.95)
	around.fog_density = 0.09
	around.fog_sky_affect = 1.0
	# Cloud and rock behind the middle and the right, seen from either side.
	for side: float in [-1.0, 1.0]:
		var holder := Node3D.new()
		add_child(holder)
		_sides.append(holder)
		for i in 14:
			_lump(Vector3(-24.0 + 8.0 * (i % 7), -30.0 + 13.0 * (i / 7) + 4.0 * sin(i * 2.4), side * (60.0 + 5.0 * (i % 3))), 17.0 + 3.0 * sin(i * 1.7), Color(0.98, 0.98, 0.97), holder)
		var rock := _lump(Vector3(80, -20, side * 70.0), 1.0, Color(0.37, 0.33, 0.33), holder)
		var block := BoxMesh.new()
		block.size = Vector3(70, 90, 30)
		block.material = rock.mesh.surface_get_material(0)
		rock.mesh = block


func _lump(at: Vector3, size: float, color: Color, holder: Node3D) -> MeshInstance3D:
	var shown := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = size
	ball.height = size * 1.6
	ball.radial_segments = 20
	ball.rings = 10
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	paint.roughness = 1.0
	ball.material = paint
	shown.mesh = ball
	shown.position = at
	holder.add_child(shown)
	return shown
