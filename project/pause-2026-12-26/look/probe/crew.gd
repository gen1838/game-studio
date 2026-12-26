extends Node3D
## One rival from all sides, in flight and on a deck.
func _ready() -> void:
	RenderingServer.global_shader_parameter_set(&"kite_at", Vector4(0, -100000, 0, 0))
	var light := SkyLight.new(); add_child(light); light.dress(); light.set_sea(0.0); light.set_hour(8.0)
	var to := ""; var who := "barnaby"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): to = a.trim_prefix("--shots=")
		if a.begins_with("--who="): who = a.trim_prefix("--who=")
	var eye := Camera3D.new(); add_child(eye); eye.far = 9000; eye.near = 0.1; eye.cull_mask &= ~4; eye.make_current()
	var kite := KiteModel.new(); add_child(kite); kite.setup(who); kite.position = Vector3(0, 300, 0)
	var sun: Vector3 = light._sun.basis.z
	kite.rotation.y = atan2(-sun.x, -sun.z) + 0.6
	print("KITE triangles %d surfaces %d problems %s stands %.2f lies %.2f" % [kite.kite.triangles, kite.kite.textures.size(), kite.kite.problems, kite.kite.stands, kite.kite.lies])
	var deck := MeshInstance3D.new(); add_child(deck); var box := BoxMesh.new(); box.size = Vector3(14, 0.2, 14); deck.mesh = box; deck.position = Vector3(0, 298.4, 0); deck.visible = false
	var wood := StandardMaterial3D.new(); wood.albedo_color = Color("9a7350"); wood.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; deck.material_override = wood
	for v: Array in [["behind", Vector3(1.5, 2.0, 9.0), 45, 0.0, false], ["front", Vector3(1.0, -0.4, -5.0), 34, 0.0, false], ["side", Vector3(-7, 0, 0), 40, 0.0, false], ["hands", Vector3(1.2, 0.6, -2.6), 40, 0.0, false], ["below", Vector3(-3, -4, -4), 40, 0.0, false], ["open", Vector3(-6, 0.5, 4), 45, 1.0, false], ["deck_side", Vector3(-6, 0.3, 0), 42, 0.0, true], ["deck_front", Vector3(1.6, 0.3, -5.5), 40, 0.0, true], ["deck_back", Vector3(-1.5, 0.8, 6), 40, 0.0, true], ["feet", Vector3(-2.6, -0.7, -1.2), 34, 0.0, true]]:
		kite.on_deck = v[4]; deck.visible = v[4]
		for i in 150: kite.pose(21.0 if v[4] else 34.0, 0.0, 1.0, false, 1.0 if v[4] else v[3], 1.0 / 60.0)
		eye.fov = v[2]; eye.position = kite.position + kite.basis * v[1]; eye.look_at(kite.position + Vector3(0, -0.9 if v[0] == "feet" else -0.3, 0))
		light.follow(eye.position)
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [to, v[0]])
	kite.on_deck = false; deck.visible = false
	for far: Array in [["near_39", 39.0], ["far_41", 41.0], ["far_80", 80.0]]:
		for i in 60: kite.pose(34.0, 0.0, 1.0, false, 0.0, 1.0 / 60.0)
		eye.position = kite.position + kite.basis * Vector3(0.3, 0.12, -1).normalized() * float(far[1]); eye.look_at(kite.position); eye.fov = 11.0 * 40.0 / float(far[1])
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [to, far[0]])
	get_tree().quit()
