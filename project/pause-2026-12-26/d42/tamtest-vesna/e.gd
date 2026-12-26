extends Node3D
# Standing Tam with the game's own ink and light. --shots=<folder>
func _ready() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): out = a.trim_prefix("--shots=")
	var sky := SkyLight.new(); add_child(sky); sky.dress(); sky.set_hour(7.5)
	if sky._sea != null: sky._sea.visible = false
	sky._look.background_mode = Environment.BG_COLOR; sky._look.background_color = Color("#e3e3e3"); sky._look.tonemap_mode = sky._look.tonemap_mode
	var cam := Camera3D.new(); add_child(cam); cam.current = true
	var roots := []; var scarves := []
	for f: String in ["e_calm", "e_grin", "e_afraid", "e_blink"]:
		var root := (load("res://tamtest/%s.glb" % f) as PackedScene).instantiate() as Node3D; add_child(root); root.position = Vector3(0, 60, 0); roots.append(root)
		for n: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
			n.layers = 1 << (SkyLight.LAND_LAYER - 1); n.mesh = AnimeLook.painted(n.mesh); AnimeLook.dress(n)
			if n.name.begins_with("scarf"): scarves.append(n)
	for s: Array in [["E0_front", 0, 0, 1.545, 0.44, 0], ["E1_front", 0, 0, 1.545, 0.44, 1], ["E2_front", 0, 0, 1.545, 0.44, 2], ["E3_front", 0, 0, 1.545, 0.44, 3], ["E1_three", 25, 0, 1.545, 0.44, 1], ["E2_afraid", -19.5, -5.5, 1.545, 0.44, 2], ["E3_three", -25, 0, 1.545, 0.44, 3]]:
		var a := deg_to_rad(float(s[1])); var e := deg_to_rad(float(s[2])); var d := 6.0 if s[4] > 1.0 else 3.0
		cam.fov = rad_to_deg(2.0 * atan(float(s[4]) * 0.5 / d))
		for i in 4: roots[i].visible = i == s[5]
		for v in scarves: v.visible = false
		var right := Vector3(cos(a), 0, -sin(a))
		var at := Vector3(0, 60.0 + float(s[3]), 0) + (right * 0.95 if s[0] == "S_three" else right * 0.1 if s[0] == "S_back" else Vector3.ZERO)
		cam.position = at + Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e)) * d; cam.look_at(at); cam.rotate_object_local(Vector3.BACK, deg_to_rad(-1.2 if s[0] == "E2_afraid" else -3.5 if s[0] == "C_three" else 0.0))
		var way := cam.basis * Vector3(0.42 if s[0] == "C_side" else -0.42, 0.62, 0.80)
		sky._land_sun.look_at_from_position(Vector3.ZERO, -way, Vector3.UP)
		sky._sun.look_at_from_position(Vector3.ZERO, -way, Vector3.UP)
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join(s[0] + ".png"))
	get_tree().quit()
