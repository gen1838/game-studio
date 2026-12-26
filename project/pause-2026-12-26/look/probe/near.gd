extends Node3D
func _ready() -> void:
	RenderingServer.global_shader_parameter_set(&"kite_at", Vector4(0, -100000, 0, 0))
	var light := SkyLight.new(); add_child(light); light.dress(); light.set_sea(0.0)
	var to := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): to = a.trim_prefix("--shots=")
	var eye := Camera3D.new(); add_child(eye); eye.fov = 65; eye.far = 9000; eye.near = 0.25; eye.cull_mask &= ~4; eye.make_current(); eye.position = Vector3(0, 400, 0); light.follow(eye.position)
	var all: Array[KiteModel] = []
	for v: Array in [["raider", -4.5, 0.5, -11.0], ["tam", 4.5, -1.5, -10.0], ["raider", -14.0, 9.0, -35.0], ["raider", 12.0, 9.0, -35.0], ["raider", 1.0, 4.5, -30.0]]:
		var kite := KiteModel.new(); add_child(kite); kite.setup(v[0]); kite.position = eye.position + Vector3(v[1], v[2], v[3]); all.append(kite)
	all[3].set_pennant(true); all[4].lamp = true
	for hour: float in [19.2, 22.5]:
		light.set_hour(hour)
		for i in 120:
			for kite in all: kite.pose(34.0, 0.0, 1.0, false, 0.0, 1.0 / 60.0)
		for i in 2: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/n%s.png" % [to, str(hour)])
	get_tree().quit()
