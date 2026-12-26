extends Node3D
# Tam by herself in the anime look under the game's own sky light. --shots=<folder>
func _ready() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): out = a.trim_prefix("--shots=")
	var sky := SkyLight.new(); add_child(sky); sky.dress(); sky.set_hour(10.0)
	if sky._sea != null: sky._sea.visible = false
	var cam := Camera3D.new(); cam.fov = 30.0; add_child(cam); cam.current = true
	var root := (load("res://look/models/tam_pilot.glb") as PackedScene).instantiate() as Node3D; add_child(root); root.position = Vector3(0, 60, 0)
	var far: Array[Node3D] = []; var near: Array[Node3D] = []
	for n: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		n.mesh = AnimeLook.painted(n.mesh)
		if String(n.name).begins_with("far_"): far.append(n); n.visible = false
		else: near.append(n); AnimeLook.dress(n)
	var rig := (load("res://tamtest/tam.glb") as PackedScene).instantiate() as Node3D; add_child(rig); rig.position = Vector3(40, 59.2, 0); var player := rig.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	print("animations ", player.get_animation_list())
	for n: MeshInstance3D in rig.find_children("*", "MeshInstance3D", true, false):
		n.mesh = AnimeLook.painted(n.mesh)
		if n.name == "scarf": n.visible = false
	for s: Array in [["front", 0, 3, 5.4], ["three", 35, 5, 5.4], ["side_", 90, 3, 5.4], ["back", 180, 18, 5.4], ["back34", 215, 22, 5.4], ["face", 12, 0, 1.7], ["hair", 190, 14, 1.9], ["far8", 180, 15, 14.0], ["farA", 180, 15, 5.4], ["farB", 35, 5, 5.4], ["R_stand", 12, 3, 4.4], ["R_afraid", 20, 3, 4.4], ["R_hang", 40, 3, 5.4], ["R_afraidb", 190, 8, 4.4]]:
		var a := deg_to_rad(float(s[1])); var e := deg_to_rad(float(s[2])); var d: float = s[3]
		var at := Vector3(0, 60.2, -0.05) if d > 2.0 else Vector3(0, 60.50, 0.38)
		if String(s[0]).begins_with("R_"):
			player.play(String(s[0]).trim_prefix("R_").trim_suffix("b") if s[0] != "R_afraidb" else "afraid"); player.seek(0.0, true); at = Vector3(40, 60.05, 0)
		for n in far: n.visible = String(s[0]).begins_with("farA") or s[0] == "farB"
		for n in near: n.visible = not (String(s[0]).begins_with("farA") or s[0] == "farB")
		cam.position = at + Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e)) * d; cam.look_at(at)
		var way := cam.basis * Vector3(-0.42, 0.62, 0.80)
		sky._sun.look_at_from_position(Vector3.ZERO, -way, Vector3.UP if absf(way.normalized().y) < 0.99 else Vector3.RIGHT)
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join(s[0] + ".png"))
	get_tree().quit()
