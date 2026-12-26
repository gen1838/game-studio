extends Node3D
## Barnaby's body over time, seen from behind like the player and from the side.
func _ready() -> void:
	RenderingServer.global_shader_parameter_set(&"kite_at", Vector4(0, -100000, 0, 0))
	var light := SkyLight.new(); add_child(light); light.dress(); light.set_sea(0.0); light.set_hour(8.0)
	var to := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): to = a.trim_prefix("--shots=")
	var eye := Camera3D.new(); add_child(eye); eye.far = 9000; eye.near = 0.1; eye.cull_mask &= ~4; eye.make_current()
	var kite := KiteModel.new(); add_child(kite); kite.setup("barnaby"); kite.position = Vector3(0, 300, 0)
	var row := 0
	# speed, bank, load, stalled, spread, on deck, where the eye is
	for v: Array in [[34.0, 1.05, 2.4, false, 0.0, false, Vector3(1.0, 1.6, 6.0)], [15.0, 0.0, 0.4, true, 0.0, false, Vector3(4.0, 1.2, 4.0)], [60.0, 0.0, 0.6, false, 0.0, false, Vector3(4.0, 1.2, 4.0)], [21.0, 0.0, 1.0, false, 1.0, true, Vector3(5.0, 0.4, 2.5)]]:
		kite.on_deck = false
		for i in 200: kite.pose(34.0, 0.0, 1.0, false, 0.0, 1.0 / 60.0)
		kite.on_deck = v[5]
		for shot in 5:
			for i in 8:
				kite.pose(v[0], v[1], v[2], v[3], v[4], 1.0 / 60.0)
			kite.rotation.z = -v[1] * minf((shot + 1) / 3.0, 1.0)
			eye.fov = 32; eye.position = kite.position + v[6]; eye.look_at(kite.position + Vector3(0, -0.2, 0.4)); light.follow(eye.position)
			for i in 2: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/m%d%d.png" % [to, row, shot])
		row += 1
	get_tree().quit()
