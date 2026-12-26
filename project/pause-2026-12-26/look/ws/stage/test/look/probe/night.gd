extends Node3D
## A rival at 81, 148 and 245 m by day, dusk and night: from behind and from below, before the sky and a dark wall.
func _ready() -> void:
	RenderingServer.global_shader_parameter_set(&"kite_at", Vector4(0, -100000, 0, 0))
	var light := SkyLight.new(); add_child(light); light.dress(); light.set_sea(0.0)
	var to := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): to = a.trim_prefix("--shots=")
	var eye := Camera3D.new(); add_child(eye); eye.fov = 65; eye.far = 9000; eye.near = 0.25; eye.cull_mask &= ~4; eye.make_current()
	var kite := KiteModel.new(); add_child(kite); kite.setup("raider"); kite.position = Vector3(0, 400, 0)
	for hour: float in [18.45, 18.0]:
		light.set_hour(hour)
		for i in 120: kite.pose(34.0, 0.0, 1.0, false, 0.0, 1.0 / 60.0)
		for v: Array in [["behind", Vector3(0.12, 0.05, 1)], ["side", Vector3(1, 0.05, 0.15)], ["sunset", Vector3.ZERO], ["sunside", Vector3.ZERO], ["cloud", Vector3(0.1, 0.45, 1)]]:
			var sun: Vector3 = light._sun.basis.z
			var flat := Vector3(sun.x, 0, sun.z).normalized()
			kite.rotation.y = 0.0 if String(v[0])[0] != "s" or v[0] == "side" else atan2(-flat.x, -flat.z) + (1.4 if v[0] == "sunside" else 0.1)
			if v[1] == Vector3.ZERO: v[1] = -flat + Vector3(0, -0.06, 0)
			for d: float in [81.0, 148.0, 245.0]:
				eye.position = kite.position + (v[1] as Vector3).normalized() * d; eye.look_at(kite.position); light.follow(eye.position)
				for i in 2: await get_tree().process_frame
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().get_region(Rect2i(920, 510, 80, 60)).save_png("%s/%s_%s_%d.png" % [to, str(hour), v[0], int(d)])
	get_tree().quit()
