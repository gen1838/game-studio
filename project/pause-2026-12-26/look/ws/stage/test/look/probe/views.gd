extends Node3D
## The brightness step: the same views before and after.
var light := SkyLight.new()
func _ready() -> void:
	RenderingServer.global_shader_parameter_set(&"kite_at", Vector4(0, -100000, 0, 0))
	add_child(light); light.dress(); light.set_sea(0.0); light.set_hour(8.0)
	var to := ""
	var only: PackedStringArray = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--views="): only = a.trim_prefix("--views=").split(",")
		if a.begins_with("--shots="): to = a.trim_prefix("--shots=")
	var map: Dictionary = IslandMaker.read(IslandMaker.MAP)["islands"]
	for id: String in ["doorstep", "doorstep_low"]: add_child(SkyIsland.make(id, map[id], true, 0.0, []))
	var eye := Camera3D.new(); add_child(eye); eye.near = 0.25; eye.far = 9000; eye.fov = 63; eye.make_current(); eye.cull_mask &= ~4
	var kite := KiteModel.new(); add_child(kite); kite.setup("tam"); 
	# name, eye, yaw, pitch, hour, inside cloud, kite?
	for v: Array in [["street", Vector3(-150, 130, 150), 0, 0, 8, 0, false], ["deck", Vector3(45, 203, 260), -10, -8, 8, 0, true], ["to_sun", Vector3(0, 300, 700), 0, 6, 8, 0, true], ["from_sun", Vector3(0, 300, 700), 180, 0, 8, 0, true], ["far", Vector3(0, 230, 1000), 5, 0, 8, 0, false], ["cloud", Vector3(-20, 160, 60), 60, 0, 8, 1, true], ["lane_east", Vector3(-150, 108, 150), 90, 0, 8, 0, false], ["lane_south", Vector3(-150, 108, 150), 180, 0, 8, 0, false], ["lane_west", Vector3(-150, 108, 150), 270, 0, 8, 0, false], ["street_dusk", Vector3(-150, 130, 150), 0, 0, 19, 0, false]]:
		if not only.is_empty() and not v[0] in only: continue
		light.set_hour(v[4])
		var yaw: float = deg_to_rad(v[2])
		if v[0] == "to_sun": yaw = atan2(-light._sun.basis.z.x, -light._sun.basis.z.z)
		if v[0] == "from_sun": yaw = atan2(light._sun.basis.z.x, light._sun.basis.z.z)
		if v[5] > 0: light.set_inside_cloud(1.0, 25.0, 12.0)
		eye.transform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(v[3]), yaw, 0)), v[1])
		kite.visible = v[6]; kite.basis = Basis(Vector3.UP, yaw); kite.position = eye.position + kite.basis * Vector3(0.5, -1.4, -6.5)
		kite._tick = 0; kite._clock = 0.0; kite._ripple_clock = 0.0; kite._fresh = true
		for i in 60: kite.pose(34.0, 0.0, 1.0, false, 0.0, 1.0 / 60.0)
		kite._tick = 0; kite.pose(34.0, 0.0, 1.0, false, 0.0, 0.0)
		light.follow(eye.position)
		for i in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [to, v[0]])
	if only.is_empty() or "face" in only: # Tam's face in the morning sun
		light.set_hour(8.0)
		var sun: Vector3 = light._sun.basis.z
		var ahead := atan2(-sun.x, -sun.z)
		kite.visible = true; kite.basis = Basis(Vector3.UP, ahead + 0.35); kite.position = Vector3(0, 300, 700)
		for i in 60: kite.pose(34.0, 0.0, 1.0, false, 0.0, 1.0 / 60.0)
		eye.fov = 15
		eye.position = kite.position + sun * 5.0 + Vector3.DOWN * 1.8; eye.look_at(kite.position + Vector3(0, -0.05, 0) + sun * Vector3(0.6, 0, 0.6))
		for i in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(to + "/face.png")
	print("white %.1f" % light._look.tonemap_white)
	get_tree().quit()
