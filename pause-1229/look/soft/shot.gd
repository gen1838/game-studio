extends Node3D
## --look=0|1 --lines=0|1 --hour=9 --v=1234
var rival: KiteModel = null
var flat: ImageTexture = null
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
	if arg("v", "").length() > 0 and "789".contains(arg("v", "")[0]): _handed(Vector3(-143, 98, 156))
	if arg("flat", "0") == "1":
		var grey := Image.create(8, 8, true, Image.FORMAT_RGBA8); grey.fill(Color(0.5, 0.5, 0.5, 0.5)); flat = ImageTexture.create_from_image(grey)
		RenderingServer.global_shader_parameter_set(&"soft_strokes", flat)
	if arg("then", "") != "":
		for i in 5: await get_tree().process_frame
		SoftLook.turn(arg("then", "") == "1"); get_node("/root/LookSwitch").call("refresh")
		soft = arg("then", "") == "1"
	if arg("far", "") != "": await _far(eye, light, to); get_tree().quit(); return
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
		elif v == "7":
			kite.visible = false; eye.fov = 45; eye.position = Vector3(-143, 398, 156) + Vector3(-5.5, 2.6, 9.5); eye.look_at(Vector3(-143, 398, 156) + Vector3(0.6, 2.9, 0))
		elif v == "8":
			kite.visible = false; eye.fov = 38; eye.position = Vector3(-143, 398, 156) + Vector3(-5.5, 11.5, 8.5); eye.look_at(Vector3(-143, 398, 156) + Vector3(0, 7.2, 0))
		elif v == "9":
			kite.visible = false; eye.fov = 40; eye.position = Vector3(-143, 398, 156) + Vector3(-0.8, 1.7, 10.5); eye.look_at(Vector3(-143, 398, 156) + Vector3(-0.5, 0.6, 5.0))
		elif v == "1":
			eye.fov = 58; eye.position = Vector3(20, 214, 235); eye.look_at(Vector3(-62, 180, 20))
			kite.visible = true; kite.on_deck = false; kite.transform = Transform3D(Basis(Vector3.UP, eye.rotation.y - 0.15), eye.position); kite.position += eye.basis * Vector3(1.35, -1.0, -6.2); kite.rotate_object_local(Vector3.BACK, 0.22)
		else:
			kite.visible = true; kite.on_deck = true; kite.position = ground + Vector3(0, 1.5, 0); kite.rotation = Vector3(0, PI + 0.12, 0)
			eye.fov = 42 if v == "2" else 24; eye.position = ground + Vector3(-1.0, 1.3, 3.9); eye.look_at(ground + (Vector3(-0.7, 1.5, 0) if v == "2" else Vector3(-0.05, 1.0, 0)))
		if soft: light._land_sun.directional_shadow_max_distance = 70.0 if v in "256789" else 420.0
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

func _handed(at: Vector3) -> void: # the newest models of the others, on a lawn of their own above the island
	at.y += 300.0
	var S := "/home/user/game-studio/project/"
	for one: Array in [["environment/kitewake/harbour-house/new-look/house_tall.glb", Vector3(0, 0, 0), 0.0], ["props/kitewake/new-look/models/hive.glb", Vector3(-3.6, 0, 5.2), 0.3], ["props/kitewake/new-look/models/barrel.glb", Vector3(-5.0, 0, 5.0), 0.0],
			["props/kitewake/new-look/models/heather.glb", Vector3(-2.4, 0, 5.6), 0.0], ["props/kitewake/new-look/models/bush.glb", Vector3(1.8, 0, 5.0), 0.0], ["props/kitewake/new-look/models/heather.glb", Vector3(-1.4, 0, 5.2), 1.0], ["props/kitewake/new-look/models/woodpile.glb", Vector3(4.2, 0, 5.0), 0.0]]:
		var doc := GLTFDocument.new(); var state := GLTFState.new(); doc.append_from_file(S + one[0], state)
		var node := doc.generate_scene(state) as Node3D; node.position = at + one[1]; node.rotation.y = one[2]; add_child(node)
		for part: Node in node.find_children("*", "", true, false):
			print("SAY ", one[0].get_file(), " ", part.name, " ", part.get_class())
			if "far" in String(part.name).to_lower() and part is Node3D: part.visible = false
			var part_mesh: Mesh = part.mesh if part is MeshInstance3D else null
			if part_mesh == null: continue
			part.layers = SkyLight.LAND_LAYER
			for i in part_mesh.get_surface_count():
				var called := part_mesh.surface_get_material(i).resource_name; var paint := ShaderMaterial.new()
				paint.shader = load("res://look/soft/soft_plant.gdshader" if called == "plant" else "res://look/soft/soft_piece.gdshader")
				if called != "plant": paint.set_shader_parameter("kind", -1 if called == "kinds" else 4)
				part.set_surface_override_material(i, paint); print("SAY  material ", called)
	var lawn := MeshInstance3D.new(); var plane := PlaneMesh.new(); plane.size = Vector2(60, 60); lawn.mesh = plane; lawn.position = at; lawn.layers = SkyLight.LAND_LAYER
	var green := ShaderMaterial.new(); green.shader = load("res://look/soft/soft_piece.gdshader"); green.set_shader_parameter("kind", 11); green.set_shader_parameter("tint", Color(0.63, 0.73, 0.35)); lawn.material_override = green; add_child(lawn)

func _far(eye: Camera3D, light: SkyLight, to: String) -> void: # how well a kite reads: with and without it
	for node: Node in get_children(): if node is KiteModel: node.visible = false
	var tag := arg("tag", ""); var out := FileAccess.open(to + "/far%s.txt" % tag, FileAccess.WRITE); var sheet := Image.create(9 * 160, 6 * 100, false, Image.FORMAT_RGB8); var n := 0
	var kites := {}
	for person: String in arg("who", "barnaby").split(","):
		var made := KiteModel.new(); add_child(made); made.setup(person); kites[person] = made; made.visible = false
	get_node("/root/LookSwitch").call("refresh")
	var lum := func(c: Color) -> float: return c.srgb_to_linear().get_luminance()
	for i: int in [0, 2, 4, 6, 8, 10, 12, 14, 16, 18]:
		var rock := i >= 16; eye.fov = 65; eye.position = Vector3(250, 205, 520) if rock else Vector3(60, 205, 260)
		var way := Vector3(sin(TAU * (i % 8) / 8.0), 0.07 if i < 8 else 0.42, -cos(TAU * (i % 8) / 8.0)).normalized()
		if rock: way = (Vector3(-95 + (i - 17) * 26, 190 + (i - 17) * 14, 20) - eye.position).normalized()
		eye.look_at(eye.position + way); light.follow(eye.position); await get_tree().process_frame
		var bare := await _cut()
		for person: String in kites:
			var one: KiteModel = kites[person]; one.visible = true
			for k in 60: one.pose(34.0, 0.25, 1.1, false, 0.0, 1.0 / 60.0)
			for away: float in [150.0, 200.0, 300.0]:
				one.transform = Transform3D(Basis(Vector3.UP, eye.rotation.y - 0.3), eye.position + way * away); one.rotate_object_local(Vector3.BACK, float(arg("bank", "0.25")))
				var pic := await _cut()
				var ratios: Array[float] = []; var sum := 0.0; var ground := 0.0; var blue := 0.0
				for y in 50: for x in 80:
					var a := pic.get_pixel(x, y); var b := bare.get_pixel(x, y); var la: float = lum.call(a); var lb: float = lum.call(b)
					ground += lb / 4000.0; blue += (b.b - b.r) / 4000.0; sum += absf(a.get_luminance() - b.get_luminance()); ratios.append((maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05))
				ratios.sort(); ratios.reverse(); var best := 0.0
				for k in 30: best += ratios[k] / 30.0
				out.store_line("%s %d %d %s %.3f %.3f %.2f %.2f" % [person, away, i, "rock" if rock else "cloud" if blue < 0.10 else "sky", ground, blue, best, sum]); out.flush()
				if n < 54 and person == "barnaby":
					var big := pic; big.resize(160, 100, Image.INTERPOLATE_NEAREST); sheet.blit_rect(big, Rect2i(0, 0, 160, 100), Vector2i((n % 9) * 160, (n / 9) * 100)); n += 1
			one.visible = false
	sheet.save_png(to + "/far%s.png" % tag); print("SAY far done")

func _cut() -> Image:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var pic := get_viewport().get_texture().get_image(); pic.convert(Image.FORMAT_RGB8)
	return pic.get_region(Rect2i(pic.get_width() / 2 - 40, pic.get_height() / 2 - 25, 80, 50))
