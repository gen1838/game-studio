extends Node3D
# near and far version of one person, the same views
func _ready() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): out = a.trim_prefix("--shots=")
	var sky := SkyLight.new(); add_child(sky); sky.dress(); sky.set_hour(7.5)
	if sky._sea != null: sky._sea.visible = false
	sky._look.background_mode = Environment.BG_COLOR; sky._look.background_color = Color("#bcd0de")
	var cam := Camera3D.new(); add_child(cam); cam.current = true
	var root := (load("res://tamtest/p_pilot.glb") as PackedScene).instantiate() as Node3D; add_child(root); root.position = Vector3(0, 60, 0)
	var all := root.find_children("*", "MeshInstance3D", true, false)
	for n: MeshInstance3D in all:
		n.layers = 1 << (SkyLight.LAND_LAYER - 1); n.mesh = AnimeLook.painted(n.mesh); AnimeLook.dress(n)
	for s: Array in [["a", 25, 8], ["b", -40, 10], ["c", 90, 5], ["d", 180, 25], ["e", 180, -20], ["f", 215, 5]]:
		var a := deg_to_rad(float(s[1])); var e := deg_to_rad(float(s[2])); var d := 40.0
		cam.fov = rad_to_deg(2.0 * atan(1.5 * 0.5 / d))
		var at := Vector3(0, 60.05, 0)
		cam.position = at + Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e)) * d; cam.look_at(at)
		var way := cam.basis * Vector3(-0.42, 0.62, 0.80)
		sky._land_sun.look_at_from_position(Vector3.ZERO, -way, Vector3.UP); sky._sun.look_at_from_position(Vector3.ZERO, -way, Vector3.UP)
		for far in 2:
			for n: MeshInstance3D in all: n.visible = n.name.begins_with("far") == (far == 1)
			for i in 3: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(out.path_join("F_%s%d.png" % [s[0], far]))
	get_tree().quit()
