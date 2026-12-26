extends RefCounted
class Level:
	extends RefCounted
	func think(_kite: Node3D, _delta: float) -> KiteInput:
		return KiteInput.new()
class Turn:
	extends RefCounted
	func think(_kite: Node3D, _delta: float) -> KiteInput:
		var i := KiteInput.new()
		i.steer = Vector2(0.55, 0.0)
		return i
func test_cross(t: Check) -> void:
	var out := "/tmp/claude-0/s/599889995537/scratchpad/effects-artist/out/cross/"
	DirAccess.make_dir_recursive_absolute(out)
	Game.load_progress("")
	Game.start_flight("the_letter", 1)
	RenderingServer.render_loop_enabled = false
	var sky: Node = Game.world.sky
	sky.set_process(true)
	sky.get(&"light").call(&"set_hour", 22.5, 0.0)
	sky.set(&"_hour_from", 22.5)
	var me: Node3D = Game.world.player
	me.set(&"pilot", Level.new())
	for other: Node3D in Game.world.kites():
		if other != me:
			Game.world.put(other, {"position": [4000, 400, 4000]})
	var foe := Game.world.add_kite(&"check_foe", null, {"position": [0, 262, 100]})
	foe.set(&"pilot", Turn.new())
	for rock: bool in [false, true]:
		var at := Vector3(70, 90, 2420) if rock else Vector3(900, 250, 1500)
		Game.world.put(me, {"position": [at.x, at.y, at.z], "yaw": 0, "speed": 26})
		Game.world.put(foe, {"position": [at.x - 40.0, at.y + 25.0, at.z - 170.0], "yaw": 0, "speed": 28})
		await t.ticks(35)
		for k in 10:
			RenderingServer.render_loop_enabled = true
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			Game.get_viewport().get_texture().get_image().save_png(out + "%s_%02d.png" % ["rock" if rock else "sky", k])
			RenderingServer.render_loop_enabled = false
			var cam := Game.get_viewport().get_camera_3d()
			print("FILM %s %d %.0f m" % [rock, k, cam.global_position.distance_to(foe.global_position)])
			await t.ticks(16)
	RenderingServer.render_loop_enabled = true
	Game.to_harbour()
	t.ok(true, "")
