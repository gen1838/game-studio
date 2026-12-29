extends Node3D
func _ready() -> void:
	SoftLook.turn(true)
	var light := SkyLight.new(); add_child(light); light.dress(); light.set_sea(0.0); light.set_hour(9.0)
	var map: Dictionary = IslandMaker.read(IslandMaker.MAP)["islands"]
	for id: String in ["doorstep", "doorstep_low"]: add_child(SkyIsland.make(id, map[id], true, 0.0, []))
	for i in 5: await get_tree().physics_frame
	var eye := Camera3D.new(); add_child(eye); eye.far = 9000; eye.fov = 65; eye.make_current(); eye.cull_mask &= ~4
	add_child(SoftLook.new()); SkyNearFar.most = float(OS.get_environment("MOST")); light._land_sun.directional_shadow_max_distance = 420.0
	var spots: Array[Vector3] = []
	for n: SkyNearFar in find_children("*", "SkyNearFar", true, false):
		if "house_small" in String(n.get_parent().name):
			for i in range(0, n.places.size(), 13): spots.append(((n.get_parent() as Node3D).global_transform * n.places[i]).origin + Vector3(7, 3, 7))
	for spot in spots:
		eye.position = spot; light.follow(spot); var line := ""
		for i in 3: await get_tree().process_frame
		for yaw in 4:
			eye.rotation = Vector3(0, yaw * TAU / 4.0, 0)
			for i in 2: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			line += " %d/%d" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)]
		print("M", line)
	get_tree().quit()
