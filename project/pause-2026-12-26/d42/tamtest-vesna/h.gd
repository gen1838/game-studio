extends Node3D
func _ready() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): out = a.trim_prefix("--shots=")
	var sky := SkyLight.new(); add_child(sky); sky.dress(); sky.set_hour(7.5)
	if sky._sea != null: sky._sea.visible = false
	sky._look.background_mode = Environment.BG_COLOR; sky._look.background_color = Color("#e3e3e3")
	var cam := Camera3D.new(); add_child(cam); cam.current = true
	var roots := []
	for f: String in ["p_turn", "p_turnlost"]:
		var root := (load("res://tamtest/%s.glb" % f) as PackedScene).instantiate() as Node3D; add_child(root); root.position = Vector3(0, 60, 0); roots.append(root)
		for n: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
			n.layers = 1 << (SkyLight.LAND_LAYER - 1); n.mesh = AnimeLook.painted(n.mesh); AnimeLook.dress(n)
	for s: Array in [["D",Vector3(0.01716,1.58997,-0.01709),Vector3(-0.40095,-0.04205,-0.91513),Vector3(0.02405,0.99812,-0.05640),0.3920,0],["L",Vector3(0.01716,1.58997,-0.01709),Vector3(-0.40095,-0.04205,-0.91513),Vector3(0.02405,0.99812,-0.05640),0.3920,1],["A0",Vector3(0.00000,1.59200,-0.03300),Vector3(-0.00000,-0.00000,-1.00000),Vector3(0,1,0),0.4400,0],["A1",Vector3(0.00000,1.59200,-0.03300),Vector3(-0.70711,-0.00000,-0.70711),Vector3(0,1,0),0.4400,0],["A2",Vector3(0.00000,1.59200,-0.03300),Vector3(-1.00000,-0.00000,-0.00000),Vector3(0,1,0),0.4400,0],["A3",Vector3(0.00000,1.59200,-0.03300),Vector3(-0.70442,-0.08716,0.70442),Vector3(0,1,0),0.4400,0],["A4",Vector3(0.00000,1.59200,-0.03300),Vector3(-0.00000,-0.08716,0.99619),Vector3(0,1,0),0.4400,0],["A5",Vector3(0.00000,1.59200,-0.03300),Vector3(0.70442,-0.08716,0.70442),Vector3(0,1,0),0.4400,0],["A6",Vector3(0.00000,1.59200,-0.03300),Vector3(1.00000,-0.00000,-0.00000),Vector3(0,1,0),0.4400,0],["A7",Vector3(0.00000,1.59200,-0.03300),Vector3(0.70711,-0.00000,-0.70711),Vector3(0,1,0),0.4400,0],["A8",Vector3(0.00000,1.59200,-0.03300),Vector3(-0.26200,-0.64279,-0.71985),Vector3(0,1,0),0.4400,0],["A9",Vector3(0.00000,1.59200,-0.03300),Vector3(-0.00000,-0.64279,0.76604),Vector3(0,1,0),0.4400,0]]:
		var d := 6.0; cam.fov = rad_to_deg(2.0 * atan(float(s[4]) * 0.5 / d)); roots[0].visible = s[5] == 0; roots[1].visible = s[5] == 1
		var at: Vector3 = s[1] + Vector3(0, 60, 0); cam.position = at - (s[2] as Vector3) * d; cam.look_at(at, s[3])
		var way := cam.basis * Vector3(-0.42, 0.62, 0.80)
		sky._land_sun.look_at_from_position(Vector3.ZERO, -way, Vector3.UP); sky._sun.look_at_from_position(Vector3.ZERO, -way, Vector3.UP)
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("H_" + s[0] + ".png"))
	get_tree().quit()
