extends RefCounted
## Pictures: shots.json [[name, "eye", [x,y,z],[look at], fov] or [name, "kite", [x,y,z], yaw, pitch]]
const S := "/tmp/claude-0/s/599889995537/scratchpad/"
func test_look(t: Check) -> void:
	Game.load_progress("")
	WorldSky.always_visible = true
	Game.start_flight("the_letter", 1)
	await t.ticks(3)
	SoftLook.turn(true)
	Game.get_node("/root/LookSwitch").call("refresh")
	for layer: Node in t.tree.root.find_children("*", "CanvasLayer", true, false): (layer as CanvasLayer).visible = false
	var camera := Camera3D.new()
	camera.far = 20000.0; camera.cull_mask &= ~4
	Game.world.add_child(camera)
	var tag := OS.get_environment("SHOT_TAG")
	for shot: Array in JSON.parse_string(FileAccess.get_file_as_string(S + "" + OS.get_environment("SHOT_LIST") + "")):
		if shot[1] == "kite":
			Game.world.put(Game.world.player, {"position": [shot[2][0], shot[2][1] + 500, shot[2][2]], "yaw": shot[3], "pitch": shot[4]})
			await t.ticks(2)
			Game.world.put(Game.world.player, {"position": shot[2], "yaw": shot[3], "pitch": shot[4]})
			Game.world.camera.make_current()
			await t.ticks(3)
		else:
			camera.fov = shot[4]
			camera.look_at_from_position(Vector3(shot[2][0], shot[2][1], shot[2][2]), Vector3(shot[3][0], shot[3][1], shot[3][2]))
			camera.make_current()
			await t.ticks(3)
		for i in 2: await RenderingServer.frame_post_draw
		Game.get_viewport().get_texture().get_image().save_png(S + "cams/%s_%s.png" % [tag, shot[0]])
	t.ok(true, "done")
