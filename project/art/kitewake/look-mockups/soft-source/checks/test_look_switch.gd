extends RefCounted
const TO := "/tmp/claude-0/s/599889995537/scratchpad/look/soft/pass/"
func _key(t: Check) -> void:
	for down: bool in [true, false]:
		var key := InputEventKey.new(); key.keycode = KEY_F2; key.physical_keycode = KEY_F2; key.pressed = down
		Input.parse_input_event(key)
	await t.ticks(2)
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	Game.get_viewport().get_texture().get_image().save_png(TO + name + ".png")
func test_drawn_switch(t: Check) -> void:
	Game.load_progress("")
	WorldSky.always_visible = true
	Game.start_flight("the_letter", 1)
	await t.ticks(3)
	print("SAY look at the start ", SoftLook.on)
	Game.world.put(Game.world.player, {"position": [-150, 630, 150], "yaw": 0}); await t.ticks(2)
	Game.world.put(Game.world.player, {"position": [-150, 122, 260], "yaw": 0, "speed": 25}); await t.ticks(20)
	await _shot("f2_a")
	await _key(t); t.ok(not SoftLook.on, "F2 turns the new look off"); await _shot("f2_b")
	await _key(t); t.ok(SoftLook.on, "F2 turns it on again"); await _shot("f2_c")
	for id in 4: await _key(t)
	t.ok(SoftLook.on, "still on after four more")
	# the change at 55 m: a camera of its own, straight towards the harbour street
	var camera := Camera3D.new(); camera.fov = 62.0; camera.far = 20000.0; camera.cull_mask &= ~4; Game.world.add_child(camera)
	for layer: Node in t.tree.root.find_children("*", "CanvasLayer", true, false): (layer as CanvasLayer).visible = false
	for i in 26:
		camera.position = Vector3(-150, 116, 265 - i * 2.0); camera.rotation = Vector3(-0.12, 0.0, 0.0); camera.make_current()
		await t.ticks(1); await _shot("m%02d" % i)
	camera.queue_free()
