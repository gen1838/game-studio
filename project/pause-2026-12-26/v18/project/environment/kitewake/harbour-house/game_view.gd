extends Node3D
## Draws a model in the game's own anime renderer (look/anime.gd, sky/light.gd). See view.sh.
## -- a.glb[@x@y@z@degrees],b.glb... out.png picture|back|x,y,z,tx,ty,tz,fov [near|far] [hour]     (positions are Godot metres)
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var light: Node3D = load("res://sky/light.gd").new()
	add_child(light)
	light.dress()
	light.set_hour(float(a[4]) if a.size() > 4 else 11.0)
	light.set_sea(-300.0)
	var around: Environment = light._look
	var camera := Camera3D.new()
	add_child(camera)
	camera.far = 3000.0
	if a[2] == "picture" or a[2] == "back": # the camera and light of house-final-gemini.png, or of house-back-gemini.png
		var az := 0.681; var el := 0.038
		var way := Vector3(-sin(az) * cos(el), -sin(el), -cos(az) * cos(el))
		var at := Vector3(-0.844 + 2.83, 3.037, -(2.329 - 5.8)) - way * 33.005
		var turn := Basis.IDENTITY
		if a[2] == "back":
			turn = Basis(Vector3.UP, PI)
			at = turn * at
			way = turn * way
		camera.look_at_from_position(at, at + way)
		camera.fov = rad_to_deg(2.0 * atan(432.0 / 1535.873))
		around.background_mode = Environment.BG_COLOR
		around.background_color = Color(0.80, 0.82, 0.85)
		for sun: DirectionalLight3D in [light._land_sun, light._sun]:
			sun.look_at_from_position(Vector3.ZERO, turn * Vector3(-0.56, -0.73, 0.39))
	else:
		var q := Array(a[2].split(",")).map(func(t: String) -> float: return float(t))
		camera.look_at_from_position(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]))
		camera.fov = q[6]
		if OS.get_environment("SUN") == "picture": # light of the approved pictures, for a door side turned to the left
			around.background_mode = Environment.BG_COLOR
			around.background_color = Color(0.86, 0.89, 0.91)
			for sun: DirectionalLight3D in [light._land_sun, light._sun]:
				sun.look_at_from_position(Vector3.ZERO, Vector3(-0.56, -0.73, 0.39))
	camera.make_current()
	var far := a.size() > 3 and a[3] == "far"
	for one in a[0].split(","):
		_place(one.split("@"), far)
	var ground := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 11.5 if a[2] == "picture" or a[2] == "back" else 34.0; disc.bottom_radius = disc.top_radius * 0.7; disc.height = 3.0; disc.radial_segments = 40
	ground.mesh = disc
	var paint := ShaderMaterial.new()
	paint.shader = load("res://look/anime.gdshader")
	paint.set_shader_parameter("tint", Color(_env("GROUND", "#aeb769")))
	ground.material_override = paint
	ground.position = Vector3(0.8, -1.53, 1.5) if a[2] != "back" else Vector3(-0.8, -1.53, -1.0)
	ground.layers = 2
	add_child(ground)
	for i in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(a[1])
	get_tree().quit()


func _env(what: String, normal: String) -> String:
	return OS.get_environment(what) if OS.get_environment(what) else normal


func _place(what: PackedStringArray, far: bool) -> void:
	var state := GLTFState.new()
	var doc := GLTFDocument.new()
	if doc.append_from_file(what[0], state) != OK:
		return
	var root := doc.generate_scene(state)
	var tint := _env("TINT", "#f7f4e8,#dfc387,#7ea4b8").split(",") # wall, roof, trim
	add_child(root)
	if what.size() > 4:
		root.position = Vector3(float(what[1]), float(what[2]), float(what[3]))
		root.rotation_degrees.y = float(what[4])
	for node: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		node.visible = String(node.name).begins_with("far_") == far
		if not node.visible:
			continue
		node.layers = 2
		for i in node.mesh.get_surface_count(): # reduced sizes of the pictures, as the game's import makes them
			var skin := node.mesh.surface_get_material(i) as BaseMaterial3D
			if skin and skin.albedo_texture and not skin.albedo_texture.get_image().has_mipmaps():
				var picture := skin.albedo_texture.get_image()
				picture.generate_mipmaps()
				skin.albedo_texture = ImageTexture.create_from_image(picture)
		node.mesh = AnimeLook.painted(node.mesh, {"wall": Color(tint[0]), "roof": Color(tint[1]), "trim": Color(tint[2])})
		var count := 0
		for i in node.mesh.get_surface_count():
			count += node.mesh.surface_get_array_index_len(i) / 3
		if not far:
			AnimeLook.dress(node)
		print(node.name, " triangles ", count, " surfaces ", node.mesh.get_surface_count(), " box ", node.mesh.get_aabb())
