extends Node3D
# one or more people in the new toon look. --list=file: lines  "shot name|glb|mode|yaw|pitch|aim height|height of view|bank|only"   mode: stand, fly, far
var light: SkyLight
func arg(n: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % n): return a.get_slice("=", 1)
	return d
func read(path: String) -> Node3D:
	var doc := GLTFDocument.new(); var state := GLTFState.new()
	if doc.append_from_file(path, state) != OK: print("ERROR ", path)
	return doc.generate_scene(state) as Node3D
func see(paint: ShaderMaterial) -> void:
	var bones := PackedVector4Array()
	for i in 4: bones.append_array([Vector4(1, 0, 0, 0), Vector4(0, 1, 0, 0), Vector4(0, 0, 1, 0)])
	var links := PackedVector4Array(); links.resize(48)
	paint.set_shader_parameter(&"bones", bones); paint.set_shader_parameter(&"chain", links)
	var scene := get_world_3d().environment
	paint.set_shader_parameter(&"white", scene.tonemap_white if scene.tonemap_mode == Environment.TONE_MAPPER_FILMIC else 0.0)
	paint.set_shader_parameter(&"day", Vector3.ONE); paint.set_shader_parameter(&"shadowed", true)
func sewn(at: PackedVector3Array, n: PackedVector3Array, uv: PackedVector2Array, color: PackedColorArray, index: PackedInt32Array, bone: float) -> ArrayMesh:
	var data := []; data.resize(Mesh.ARRAY_MAX); var own := PackedFloat32Array(); var up := PackedFloat32Array(); var two := PackedVector2Array(); two.resize(at.size())
	up.resize(at.size() * 4)
	for i in at.size(): own.append_array([bone, bone, 0.0, 0.0])
	data[Mesh.ARRAY_VERTEX] = at; data[Mesh.ARRAY_NORMAL] = n; data[Mesh.ARRAY_TEX_UV] = uv; data[Mesh.ARRAY_TEX_UV2] = two; data[Mesh.ARRAY_COLOR] = color; data[Mesh.ARRAY_INDEX] = index; data[Mesh.ARRAY_CUSTOM0] = own; data[Mesh.ARRAY_CUSTOM1] = up
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	return mesh
func show_mesh(to: Node3D, mesh: Mesh, shader: String, picture: Texture2D, shadow: bool) -> void:
	var paint := ShaderMaterial.new(); paint.shader = load(shader)
	if shader.ends_with("/kite.gdshader"):
		if picture == null:
			var im := Image.create(4, 4, false, Image.FORMAT_RGBA8); im.fill(Color.WHITE); picture = ImageTexture.create_from_image(im)
		paint.set_shader_parameter(&"paint", picture)
	see(paint)
	var node := MeshInstance3D.new(); node.mesh = mesh; node.material_override = paint; node.layers = SkyLight.LAND_LAYER
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	to.add_child(node)
func stand(path: String, far: bool, only: String) -> Node3D:
	var root := read(path); var to := Node3D.new(); add_child(to); var tris := 0
	for part: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if String(part.name).begins_with("far") != far: continue
		if only != "" and not String(part.name).contains(only): continue
		var place := Transform3D.IDENTITY; var up: Node = part
		while up != null and up is Node3D: place = (up as Node3D).transform * place; up = up.get_parent()
		var bone := 2.0 if String(part.name).contains("head") else 1.0
		var points := PackedVector3Array(); var normals := PackedVector3Array(); var tones := PackedColorArray(); var index := PackedInt32Array()
		for s in part.mesh.get_surface_count():
			var from := part.mesh.surface_get_arrays(s); var mat := part.mesh.surface_get_material(s) as BaseMaterial3D
			var at := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray(); var uv: PackedVector2Array = from[Mesh.ARRAY_TEX_UV] if from[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
			for i in from[Mesh.ARRAY_VERTEX].size():
				at.append(place * from[Mesh.ARRAY_VERTEX][i]); n.append((place.basis * from[Mesh.ARRAY_NORMAL][i]).normalized())
				var k: Color = from[Mesh.ARRAY_COLOR][i] if from[Mesh.ARRAY_COLOR] != null else Color.WHITE
				c.append(Color(k.linear_to_srgb(), k.a))
			if uv.is_empty(): uv.resize(at.size())
			show_mesh(to, sewn(at, n, uv, c, from[Mesh.ARRAY_INDEX], bone), "res://look/kite.gdshader", mat.albedo_texture, true)
			for i: int in from[Mesh.ARRAY_INDEX]: index.append(points.size() + i)
			points.append_array(at); normals.append_array(n); tones.append_array(c)
		tris += index.size() / 3
		var fine := KiteMesh.FINE_HEAD if bone > 1.5 else KiteMesh.FINE
		var ink := AnimeLook.trace(points, normals, tones, index); var hc := PackedColorArray(); var empty := PackedVector2Array(); empty.resize(points.size())
		for t: Color in ink["color"]: hc.append(Color(t, t.a * fine))
		if not ink["hull"].is_empty(): show_mesh(to, sewn(points, ink["out"], empty, hc, ink["hull"], bone), "res://look/kite_ink.gdshader", null, false)
		var lp := PackedVector3Array(); var lc := PackedColorArray()
		for i: int in ink["line_from"]: lp.append(points[i])
		for t: Color in ink["line_color"]: lc.append(Color(t, t.a * fine))
		if not lp.is_empty(): show_mesh(to, sewn(lp, ink["line_way"], ink["line_corner"], lc, ink["line_index"], bone), "res://look/kite_line.gdshader", null, false)
	root.free(); print("SAY ", path.get_file(), " far " if far else " ", tris); return to
func fly(path: String) -> KiteModel:
	var base := "res://look/models/stand_in.glb"; var pilot := read(path); var kite := load(base) as PackedScene
	KiteMesh._made[base] = KiteMesh.new(kite.instantiate(), pilot, false, path.get_file().get_basename())
	KiteMesh._made[base + "res://look/models/nobody_pilot.glbfar"] = KiteMesh.new(kite.instantiate(), pilot, true, path.get_file().get_basename())
	var model := KiteModel.new(); add_child(model); model.setup("nobody"); model.person = arg("as", "tam"); return model
func _ready() -> void:
	SoftLook.turn(arg("look", "1") == "1")
	RenderingServer.global_shader_parameter_set(&"kite_at", Vector4(0, -100000, 0, 0))
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	light = SkyLight.new(); add_child(light); light.dress(); light.set_sea(0.0); light.set_hour(float(arg("hour", "9")))
	for sea in light._seas: sea.queue_free()
	light._seas.clear(); light.set_process(false); light.set_physics_process(false)
	light._look.background_mode = Environment.BG_COLOR; light._look.background_color = Color("#cfdfe4"); light._look.fog_enabled = false
	light._land_sun.directional_shadow_max_distance = 30.0
	var eye := Camera3D.new(); add_child(eye); eye.near = 0.2; eye.make_current()
	get_node("/root/LookSwitch").call("refresh")
	if arg("post", "0") == "0": get_node("/root/LookSwitch")._screen.visible = false
	var made: Dictionary = {}; var last: Node3D = null
	for line in FileAccess.get_file_as_string(arg("list", "")).split("\n", false):
		var s := line.split("|"); var key := "|".join([s[1], s[2], s[8]])
		if not made.has(key): made[key] = fly(s[1]) if s[2] == "fly" else stand(s[1], s[2] == "far", s[8]); get_node("/root/LookSwitch").call("refresh"); get_node("/root/LookSwitch")._screen.visible = arg("post", "0") == "1"
		for k in made: (made[k] as Node3D).visible = k == key
		var who: Node3D = made[key]; who.position = Vector3(0, 200, 0)
		var a := deg_to_rad(float(s[3])); var e := deg_to_rad(float(s[4])); var d := float(s[9]) if s.size() > 9 else 9.0
		if s[2] == "fly":
			var model := who as KiteModel; who.rotation = Vector3(0, PI, float(s[7])); model.on_deck = false
			var turn := int(s[10]) if s.size() > 10 else 0
			for node: GeometryInstance3D in model.find_children("*", "GeometryInstance3D", true, false):      # lit like the player's own kite
				node.layers = SkyLight.LAND_LAYER
				if node is MeshInstance3D and node.mesh != null:
					for k in node.mesh.get_surface_count():
						var p := node.get_surface_override_material(k) as ShaderMaterial
						if p != null: p.set_shader_parameter(&"shadowed", true)
			for i in 260: model.pose(34.0, 0.0 if turn > 0 else float(s[7]), 1.1, false, 0.0, 1.0 / 60.0)
			for i in turn: model.pose(34.0, float(s[7]), 1.1, false, 0.0, 1.0 / 60.0)
		eye.fov = rad_to_deg(2.0 * atan(float(s[6]) * 0.5 / d))
		var at := Vector3(0, 200.0 + float(s[5]), 0)
		eye.position = at + Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e)) * d; eye.look_at(at)
		light.follow(eye.position)
		var way := eye.basis * Vector3(-0.50, 0.62, 0.62)
		light._land_sun.look_at_from_position(Vector3.ZERO, -way, Vector3.UP); light._sun.look_at_from_position(Vector3.ZERO, -way, Vector3.UP)
		if s[2] == "fly": print("SAY sun ", light._sun.light_energy, " ", light._sun.visible, " ", light._sun.light_cull_mask, " land ", light._land_sun.light_energy, " amb ", light._look.ambient_light_energy, " layers ", (who.find_children("*", "GeometryInstance3D", true, false)[0] as GeometryInstance3D).layers)
		for i in 2: await get_tree().process_frame
		var t := Time.get_ticks_msec(); await RenderingServer.frame_post_draw; print("SAY t ", Time.get_ticks_msec() - t)
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [arg("shots", ""), s[0]])
	get_tree().quit()
