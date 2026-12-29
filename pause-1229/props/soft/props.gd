extends Node3D
## views: a json file res://look/probe/views.json: [{"name","fov","eye":[..],"to":[..],"put":[[called,x,y,z,degrees,far?]]}]
func arg(n: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % n): return a.get_slice("=", 1)
	return d
func v3(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
func _ready() -> void:
	SoftLook.turn(true)
	RenderingServer.global_shader_parameter_set(&"kite_at", Vector4(0, -100000, 0, 0))
	var light := SkyLight.new(); add_child(light); light.dress(); light.set_sea(-300.0); light.set_hour(9.0)
	var eye := Camera3D.new(); add_child(eye); eye.near = 0.25; eye.far = 9000; eye.make_current(); eye.cull_mask &= ~4
	add_child(SoftLook.new())
	var ground := MeshInstance3D.new(); var plane := PlaneMesh.new(); plane.size = Vector2(400, 400); ground.mesh = plane; add_child(ground)
	var grass := ShaderMaterial.new(); grass.shader = load("res://look/soft/soft_piece.gdshader"); grass.set_shader_parameter("kind", 0); grass.set_shader_parameter("tint", Color("#a9c267")); ground.material_override = grass; ground.position.y = 100
	light._land_sun.directional_shadow_max_distance = 120.0
	for view: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://look/probe/views.json")):
		var all := Node3D.new(); add_child(all); all.position.y = 100
		for p: Array in view["put"]:
			var it: Node3D = (load("res://look/probe/nl_%s.glb" % p[0]) as PackedScene).instantiate()
			all.add_child(it); it.position = Vector3(p[1], p[2], p[3]); it.rotation.y = deg_to_rad(p[4]); if p[0] == "tree": it.scale = Vector3.ONE * 8
			var far: bool = p.size() > 5
			for m: MeshInstance3D in it.find_children("*", "MeshInstance3D", true, false):
				m.visible = m.name.begins_with("far_") == far
				for i in m.mesh.get_surface_count():
					var paint := ShaderMaterial.new(); paint.shader = load("res://look/soft/soft_piece.gdshader")
					if m.mesh.surface_get_material(i).resource_name == "plant": paint.shader = load("res://look/soft/soft_plant.gdshader")
					elif m.mesh.surface_get_material(i).resource_name == "lamp": paint.set_shader_parameter("glow", 0.95)
					else: paint.set_shader_parameter("kind", -1)
					m.set_surface_override_material(i, paint)
		eye.fov = view["fov"]; eye.position = v3(view["eye"]) + Vector3.UP * 100; eye.look_at(v3(view["to"]) + Vector3.UP * 100)
		light.follow(eye.position)
		for i in 5: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [arg("shots", ""), view["name"]])
		all.queue_free()
	get_tree().quit()
