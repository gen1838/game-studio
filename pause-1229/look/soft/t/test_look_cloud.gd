extends RefCounted
const TO := "/tmp/claude-0/s/599889995537/scratchpad/look/soft/pass/"
func test_drawn_exit(t: Check) -> void:
	Game.load_progress("")
	WorldSky.always_visible = true
	Game.start_flight("the_letter", 1)
	await t.ticks(3)
	for layer: Node in t.tree.root.find_children("*", "CanvasLayer", true, false): (layer as CanvasLayer).visible = false
	var tag := "o" if not SoftLook.on else "n"
	var camera := Camera3D.new(); camera.fov = 70.0; camera.far = 20000.0; camera.cull_mask &= ~4; Game.world.add_child(camera); camera.make_current()
	var before: Image = null; var here := Air.new()
	Game.world.put(Game.world.player, {"position": [-17, 1209, 650], "yaw": 0}); await t.ticks(2)
	for i in 34:
		var z := 520.0 - i * 3.0
		Game.world.put(Game.world.player, {"position": [-17, 206, z - 8.0], "yaw": 0, "speed": 37})
		camera.position = Vector3(-17, 209, z)
		await t.ticks(1); await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
		var now: Image = Game.get_viewport().get_texture().get_image(); now.resize(96, 54, Image.INTERPOLATE_BILINEAR); now.convert(Image.FORMAT_RGB8)
		Game.world.sky.sample_air(camera.position, here)
		if before != null:
			var a := before.get_data(); var b := now.get_data(); var sum := 0
			for k in a.size(): sum += absi(a[k] - b[k])
			print("SAY z %d cloud %.3f change %.2f" % [z, here.cloud, sum / float(a.size())])
		before = now
		if i % 3 == 0: Game.get_viewport().get_texture().get_image().save_png(TO + "x%s%03d.png" % [tag, i])
	t.ok(true, "seen")
