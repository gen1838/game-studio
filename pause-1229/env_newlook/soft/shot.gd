extends Node3D
## --look=0|1 --lines=0|1 --hour=9 --v=1234
var rival: KiteModel = null
func arg(n: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % n): return a.get_slice("=", 1)
	return d
func _ready() -> void:
	var to := arg("shots", ""); var soft := arg("look", "1") == "1"; var hour := float(arg("hour", "9"))
	SoftLook.turn(soft)
	RenderingServer.global_shader_parameter_set(&"kite_at", Vector4(0, -100000, 0, 0))
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_ULTRA)
	var light := SkyLight.new(); add_child(light); light.dress(); light.set_sea(0.0); light.set_hour(hour)
	var map: Dictionary = IslandMaker.read(IslandMaker.MAP)["islands"]
	for id: String in ["doorstep", "doorstep_low"]: add_child(SkyIsland.make(id, map[id], true, 0.0, []))
	var eye := Camera3D.new(); add_child(eye); eye.near = 0.25; eye.far = 9000; eye.make_current(); eye.cull_mask &= ~4
	var kite := KiteModel.new(); add_child(kite); kite.setup("tam")

	for i in 3: await get_tree().physics_frame

	if soft and arg("tufts", "0") == "1": _tufts(Vector3(-143, 98, 156))
	get_node("/root/LookSwitch").call("refresh")
	if soft and arg("rock", "new") == "old":
		await get_tree().process_frame
		await get_tree().process_frame
		for node: Node in get_tree().get_nodes_in_group(&"look_new") + get_tree().get_nodes_in_group(&"look_old"):
			if node is MeshInstance3D and (node as MeshInstance3D).material_override != null and ((node as MeshInstance3D).material_override as ShaderMaterial).shader.resource_path.contains("land"): node.visible = node.is_in_group(&"look_old")
	if arg("then", "") != "":
		for i in 5: await get_tree().process_frame
		SoftLook.turn(arg("then", "") == "1"); get_node("/root/LookSwitch").call("refresh")
		soft = arg("then", "") == "1"
	for v in arg("v", "1234"):
		pass
		var ground := Vector3(-143.0, 98.0, 156.0)
		if v == "3" or v == "4":
			if rival == null:
				rival = KiteModel.new(); add_child(rival); rival.setup("raider")
			kite.visible = false; eye.fov = 65; eye.position = Vector3(60, 205, 260)
			eye.look_at(Vector3(-95, 200, 20) if v == "3" else eye.position + Vector3(0.9, 0.10, -0.6))
			rival.visible = arg("rival", "1") == "1"; rival.transform = Transform3D(Basis(Vector3.UP, eye.rotation.y - 0.3), eye.position - eye.basis.z * 150.0); rival.rotate_object_local(Vector3.BACK, 0.25)
			for i in 160: rival.pose(34.0, 0.25, 1.1, false, 0.0, 1.0 / 60.0)
		elif v == "1":
			eye.fov = 58; eye.position = Vector3(20, 214, 235); eye.look_at(Vector3(-62, 180, 20))
			kite.visible = true; kite.on_deck = false; kite.transform = Transform3D(Basis(Vector3.UP, eye.rotation.y - 0.15), eye.position); kite.position += eye.basis * Vector3(1.35, -1.0, -6.2); kite.rotate_object_local(Vector3.BACK, 0.22)
		else:
			kite.visible = true; kite.on_deck = true; kite.position = ground + Vector3(0, 1.5, 0); kite.rotation = Vector3(0, PI + 0.12, 0)
			eye.fov = 42 if v == "2" else 24; eye.position = ground + Vector3(-1.0, 1.3, 3.9); eye.look_at(ground + (Vector3(-0.7, 1.5, 0) if v == "2" else Vector3(-0.05, 1.0, 0)))
		if soft: light._land_sun.directional_shadow_max_distance = 70.0 if v in "256" else 420.0
		for i in 420: kite.pose(34.0 if v == "1" else 21.0, 0.2 if v == "1" else 0.0, 1.1, false, 0.0 if v == "1" else 1.0, 1.0 / 60.0)
		light.follow(eye.position)
		for i in 5: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		print("SAY view %s draws %d triangles %d" % [v, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
		get_viewport().get_texture().get_image().save_png("%s/v%s%s.png" % [to, v, arg("tag", "")])
	get_tree().quit()

func _tufts(mid_: Vector3) -> void: # a stand-in for environment's grass
	var points := PackedVector3Array(); var uvs := PackedVector2Array(); var colors := PackedColorArray(); var rnd := RandomNumberGenerator.new(); rnd.seed = 5
	for b in 7:
		var a := TAU * b / 7.0 + rnd.randf() * 0.6; var out := Vector3(cos(a), 0, sin(a)); var side := Vector3(-out.z, 0, out.x) * 0.013; var h := rnd.randf_range(0.12, 0.26)
		var foot := out * 0.05; var mid := out * 0.09 + Vector3.UP * h * 0.6; var tip := out * rnd.randf_range(0.13, 0.20) + Vector3.UP * h
		for p: Array in [[foot - side, 0.0], [foot + side, 0.0], [mid + side * 0.9, 0.6], [foot - side, 0.0], [mid + side * 0.9, 0.6], [mid - side * 0.9, 0.6], [mid - side * 0.9, 0.6], [mid + side * 0.9, 0.6], [tip, 1.0]]:
			points.append(p[0]); uvs.append(Vector2(0, p[1])); colors.append(Color.WHITE)
	var data := []; data.resize(Mesh.ARRAY_MAX); data[Mesh.ARRAY_VERTEX] = points; data[Mesh.ARRAY_TEX_UV] = uvs; data[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	var at: Array[Transform3D] = []; var space := get_world_3d().direct_space_state; var noise := FastNoiseLite.new(); noise.frequency = 0.22
	for i in 9000:
		if at.size() >= 2800: break
		var far := 1.0 + 34.0 * pow(rnd.randf(), 1.3); var a := rnd.randf_range(-0.9, 0.9); var x := mid_.x - 0.7 - sin(a) * far; var z := mid_.z + 5.0 - cos(a) * far
		if noise.get_noise_2d(x, z) < rnd.randf_range(-0.15, 0.30): continue
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 99.4, z), Vector3(x, 97.0, z)))
		if hit and hit["normal"].y > 0.9 and absf(hit["position"].y - 98.0) < 0.4: at.append(Transform3D(Basis(Vector3.UP, rnd.randf() * TAU).scaled(Vector3.ONE * rnd.randf_range(0.7, 1.3)), hit["position"]))
	var many := MultiMesh.new(); many.transform_format = MultiMesh.TRANSFORM_3D; many.use_custom_data = true; many.mesh = mesh; many.instance_count = at.size()
	for i in at.size(): many.set_instance_transform(i, at[i]); many.set_instance_custom_data(i, Color(60.0, rnd.randf(), 0, 0))
	var node := MultiMeshInstance3D.new(); node.multimesh = many; node.layers = SkyLight.LAND_LAYER; node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; node.add_to_group("look_new")
	var paint := ShaderMaterial.new(); paint.shader = load("res://look/soft/soft_plant.gdshader"); node.material_override = paint; add_child(node); print("SAY tufts %d" % at.size())
