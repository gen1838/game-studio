extends Node3D
func _ready() -> void:
	RenderingServer.global_shader_parameter_set(&"kite_at", Vector4(0, -100000, 0, 0))
	var light := SkyLight.new(); add_child(light); light.dress(); light.set_sea(0.0); light.set_hour(8.0)
	var to := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): to = a.trim_prefix("--shots=")
	var eye := Camera3D.new(); add_child(eye); eye.fov = 65; eye.far = 9000; eye.near = 0.1; eye.cull_mask &= ~4; eye.make_current()
	for least: float in [0.08, 0.12]:
		KiteMesh.try_least = least; KiteMesh._made.clear()
		var kite := KiteModel.new(); add_child(kite); kite.setup("barnaby"); kite.position = Vector3(0, 300, 0)
		var count := func(m: ArrayMesh) -> int:
			var n := 0
			for s in m.get_surface_count(): n += m.surface_get_array_index_len(s) / 3
			return n
		print("RIM %.4f mesh %d outline %d lines %d" % [least, count.call(kite.kite.mesh), count.call(kite.kite.outline), count.call(kite.kite.lines)])
		for i in 200: kite.pose(34.0, 0.0, 1.0, false, 0.0, 1.0 / 60.0)
		for d: float in [4.0, 8.0, 12.0, 20.0]:
			var n := 0
			for way: Vector3 in [Vector3(0.5, 0.25, -1), Vector3(0.3, 0.3, 1), Vector3(-1, 0.3, 0.2)]:
				eye.position = kite.position + way.normalized() * d; eye.look_at(kite.position + Vector3(0, 0.3, 0)); light.follow(eye.position)
				for i in 2: await get_tree().process_frame
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().get_region(Rect2i(660, 240, 600, 600)).save_png("%s/%s_%d_%d.png" % [to, str(least), int(d), n])
				n += 1
		kite.free()
	get_tree().quit()
