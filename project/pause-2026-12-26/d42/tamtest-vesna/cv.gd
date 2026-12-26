extends Node3D
# One person of the crew with the game's own ink and light. --shots=<folder>
func _ready() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): out = a.trim_prefix("--shots=")
	var sky := SkyLight.new(); add_child(sky); sky.dress(); sky.set_hour(7.5)
	if sky._sea != null: sky._sea.visible = false
	sky._look.background_mode = Environment.BG_COLOR; sky._look.background_color = Color("#e3e3e3")
	var cam := Camera3D.new(); add_child(cam); cam.current = true
	var roots := []
	for f: String in ["p_still", "p_pilot", "p_lost"]:
		var root := (load("res://tamtest/%s.glb" % f) as PackedScene).instantiate() as Node3D; add_child(root); root.position = Vector3(0, 60, 0); roots.append(root)
		for n: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
			if n.name.begins_with("far"): n.visible = false; continue
			n.layers = 1 << (SkyLight.LAND_LAYER - 1); n.mesh = AnimeLook.painted(n.mesh); AnimeLook.dress(n)
	var top := 1.6
	for n: MeshInstance3D in roots[0].find_children("head", "MeshInstance3D", true, false): top = n.get_aabb().get_center().y
	for s: Array in [["K_draw", 23, 0, 0.89, 1.9584, 0], ["K_bust", 23, 0, 1.235, 0.80, 0], ["K_front", 0, 2, 1.235, 0.80, 0], ["K_right", -40, 2, 0.89, 1.9584, 0], ["K_side", 80, 2, 0.89, 1.9584, 0], ["K_back", 180, 4, 0.89, 1.9584, 0], ["K_lost", 10, 2, 1.25, 0.85, 2], ["K_lost2", -50, 8, 1.25, 0.95, 2], ["K_fly", 15, 5, 0.25, 1.2, 1], ["K_fly2", 200, 25, 0.1, 2.0, 1]]:
		var a := deg_to_rad(float(s[1])); var e := deg_to_rad(float(s[2])); var d := 6.0
		cam.fov = rad_to_deg(2.0 * atan(float(s[4]) * 0.5 / d)); roots[0].visible = s[5] == 0; roots[1].visible = s[5] == 1; roots[2].visible = s[5] == 2
		var at := Vector3(0, 60.0 + (top if s[3] < 0.0 else float(s[3])), 0)
		cam.position = at + Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e)) * d; cam.look_at(at)
		var way := cam.basis * Vector3(-0.42, 0.62, 0.80)
		sky._land_sun.look_at_from_position(Vector3.ZERO, -way, Vector3.UP); sky._sun.look_at_from_position(Vector3.ZERO, -way, Vector3.UP)
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join(s[0] + ".png"))
	get_tree().quit()
