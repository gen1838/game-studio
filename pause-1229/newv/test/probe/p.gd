extends Node3D
## -- a.glb[@x@y@z@deg],... out.png x,y,z,tx,ty,tz,fov near|far hour
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	SoftLook.turn(true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	var light := SkyLight.new(); add_child(light); light.dress(); light.set_sea(-300.0); light.set_hour(float(a[4]))
	light._land_sun.shadow_blur = 2.2; light._land_sun.directional_shadow_max_distance = 90.0
	if OS.get_environment("SUN"):
		var s := Array(OS.get_environment("SUN").split(",")).map(func(t: String) -> float: return float(t))
		for sun: DirectionalLight3D in [light._land_sun, light._sun]: sun.look_at_from_position(Vector3.ZERO, Vector3(s[0], s[1], s[2]))
	var q := Array(a[2].split(",")).map(func(t: String) -> float: return float(t))
	var eye := Camera3D.new(); add_child(eye); eye.far = 3000; eye.near = 0.25; eye.look_at_from_position(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5])); eye.fov = q[6]; eye.make_current(); eye.cull_mask &= ~4
	var far := a[3] == "far"
	for one in a[0].split(","):
		var w := one.split("@"); var state := GLTFState.new(); var doc := GLTFDocument.new(); doc.append_from_file(w[0], state); var root := doc.generate_scene(state); add_child(root)
		if w.size() > 4: root.position = Vector3(float(w[1]), float(w[2]), float(w[3])); root.rotation_degrees.y = float(w[4])
		for node: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
			node.visible = String(node.name).begins_with("far_") == far
			if not node.visible: continue
			node.layers = 2
			if node.mesh.surface_get_material(0).resource_name == "kinds":
				node.material_override = _paint(-1, Color.WHITE)
			else:
				node.mesh = AnimeLook.painted(node.mesh, {"wall": Color("#f7f4e8"), "roof": Color("#dfc387"), "trim": Color("#7ea4b8")})
	var ground := MeshInstance3D.new(); var disc := BoxMesh.new(); disc.size = Vector3(160, 2, 160); ground.mesh = disc; ground.position.y = -1.0; ground.layers = 2; ground.material_override = _paint(11, Color("#a9bb70")); add_child(ground)
	add_child(SoftLook.new())
	light.follow(eye.position)
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(a[1])
	get_tree().quit()
func _paint(kind: int, tint: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://look/anime.gdshader"); m.set_shader_parameter("kind", kind); m.set_shader_parameter("tint", tint); return m
