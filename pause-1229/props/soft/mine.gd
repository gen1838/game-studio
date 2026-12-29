extends Node3D
const KIND := {"wood": 4, "metal": 9, "cloth": 0}
func arg(n: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % n): return a.get_slice("=", 1)
	return d
func put(called: String, at: Vector3, yaw := 0.0, size := 1.0, far := false) -> void:
	var from: Vector3 = at + Vector3.UP * 6
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, at + Vector3.DOWN * 6))
	if hit: at = hit["position"]
	var it: Node3D = (load("res://look/probe/nl_%s.glb" % called) as PackedScene).instantiate()
	add_child(it); it.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size), at)
	for m: MeshInstance3D in it.find_children("*", "MeshInstance3D", true, false):
		m.visible = m.name.begins_with("far_") == far
		for i in m.mesh.get_surface_count():
			var called_: String = m.mesh.surface_get_material(i).resource_name
			var paint := ShaderMaterial.new()
			paint.shader = load("res://look/soft/soft_%s.gdshader" % ("plant" if called_ == "plant" else "piece"))
			if called_ != "plant": paint.set_shader_parameter("kind", KIND.get(called_, 4))
			m.set_surface_override_material(i, paint)
func _ready() -> void:
	SoftLook.turn(true)
	RenderingServer.global_shader_parameter_set(&"kite_at", Vector4(0, -100000, 0, 0))
	var light := SkyLight.new(); add_child(light); light.dress(); light.set_sea(0.0); light.set_hour(9.0)
	var map: Dictionary = IslandMaker.read(IslandMaker.MAP)["islands"]
	for id: String in ["doorstep", "doorstep_low"]: add_child(SkyIsland.make(id, map[id], true, 0.0, []))
	var eye := Camera3D.new(); add_child(eye); eye.near = 0.25; eye.far = 9000; eye.make_current(); eye.cull_mask &= ~4
	for i in 3: await get_tree().physics_frame
	add_child(SoftLook.new())
	var g := Vector3(-143.0, 98.0, 156.0)
	var r := RandomNumberGenerator.new(); r.seed = 4
	put("heather", g + Vector3(-2.6, 0, -.4)); put("bush", g + Vector3(.1, 0, -.6), .6); put("heather", g + Vector3(-1.2, 0, -3.4), 2.0, 1.4); put("bush", g + Vector3(2.6, 0, -3.6), 2.2, 1.5)
	put("hive", g + Vector3(2.9, 0, -.5), -.3); put("barrel", g + Vector3(4.3, 0, -.9))
	for kind: Array in [["flower_cream", -1.0, 1.0, 11], ["flower_yellow", .7, .9, 9], ["flower_coral", 1.9, 1.0, 6]]:
		for i in kind[3]:
			var q := .6 * sqrt(i / float(kind[3]))
			put(kind[0], g + Vector3(kind[1] + cos(2.4 * i) * q * 1.3, 0, kind[2] + sin(2.4 * i) * q), r.randf() * TAU, r.randf_range(.8, 1.15))
	for k in 2: # near and far side by side, 40 m off
		put("heather", g + Vector3(-4.6 + k * 2.6, 0, -4.6), 0, 1, k == 1); put("bush", g + Vector3(.6 + k * 2.6, 0, -6.4), .6, 1, k == 1)
	light._land_sun.directional_shadow_max_distance = 70.0
	for v in 2:
		eye.fov = 42 if v == 0 else 26
		eye.position = g + (Vector3(.4, 2.0, 6.2) if v == 0 else Vector3(9.0, 5.0, 24.0)); eye.look_at(g + (Vector3(.6, .35, -.5) if v == 0 else Vector3(-.6, .3, -4)))
		light.follow(eye.position)
		for i in 6: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/m%d.png" % [arg("shots", ""), v])
	get_tree().quit()
