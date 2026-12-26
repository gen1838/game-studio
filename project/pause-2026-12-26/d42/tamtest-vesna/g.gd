extends Node3D
# Tam from behind at the size the player sees: 133 pixels to the metre. --shots=<folder>
func _ready() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): out = a.trim_prefix("--shots=")
	var sky := SkyLight.new(); add_child(sky); sky.dress(); sky.set_hour(7.5)
	if sky._sea != null: sky._sea.visible = false
	sky._look.background_mode = Environment.BG_COLOR; sky._look.background_color = Color("#a9c4de")
	var cam := Camera3D.new(); add_child(cam); cam.current = true
	var root := (load("res://tamtest/p_pilot.glb") as PackedScene).instantiate() as Node3D; add_child(root); root.position = Vector3(0, 60, 0)
	var head: Node3D = null
	for n: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if n.name.begins_with("far"): n.visible = false; continue
		if n.name == "head": head = n
		n.layers = 1 << (SkyLight.LAND_LAYER - 1); n.mesh = AnimeLook.painted(n.mesh); AnimeLook.dress(n)
	var rest := head.transform.basis
	# name, camera height angle, body nose up, body roll, head: nod, turn, lean
	for s: Array in [["G_level", 8, 0, 0, 0, 0, 0], ["G_above", 22, 0, 0, 0, 0, 0], ["G_dive", 8, -30, 0, 0, 0, 0], ["G_climb", 8, 25, 0, 0, 0, 0], ["G_bank", 8, 0, 40, 0, 0, 0], ["G_nod", 8, 0, 0, 20, 0, 0], ["G_turn", 8, 0, 0, 0, 30, 0], ["G_lean", 8, 0, 0, 0, 0, 20]]:
		var e := deg_to_rad(float(s[1])); var d := 9.0
		root.rotation_degrees = Vector3(-float(s[2]), 0, float(s[3]))
		head.transform.basis = Basis.from_euler(Vector3(deg_to_rad(float(s[4])), deg_to_rad(float(s[5])), deg_to_rad(float(s[6])))) * rest
		cam.fov = rad_to_deg(2.0 * atan(1080.0 / 133.0 * 0.5 / d))
		cam.position = Vector3(0, 60, 0) + Vector3(0, sin(e), -cos(e)) * d; cam.look_at(Vector3(0, 60, 0))
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join(s[0] + ".png"))
	get_tree().quit()
