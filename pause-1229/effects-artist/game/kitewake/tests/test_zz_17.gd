extends RefCounted
## Private. The mirror's ring and the small lamp at 19:00.
const OUT := "/tmp/claude-0/s/599889995537/scratchpad/effects-artist/out/f17/"
class Level:
	extends RefCounted
	func think(_kite: Node3D, _delta: float) -> KiteInput:
		return KiteInput.new()
func _pic(called: String) -> void:
	RenderingServer.render_loop_enabled = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	Game.get_viewport().get_texture().get_image().save_png(OUT + called + ".png")
	RenderingServer.render_loop_enabled = false
func test_17(t: Check) -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	Game.load_progress("")
	Game.start_flight("first_whistle", 1)
	RenderingServer.render_loop_enabled = false
	var sky: Node = Game.world.sky
	sky.set_process(true)
	sky.get(&"light").call(&"set_hour", 19.0, 0.0)
	sky.set(&"_hour_from", 19.0)
	var me: Node3D = Game.world.player
	me.set(&"pilot", Level.new())
	for other: Node3D in Game.world.kites():
		if other != me:
			Game.world.put(other, {"position": [5000, 400, 5000]})
	var her := Game.world.add_kite(&"her", null, {"position": [0, 300, -120]})
	var patrol := Patrol.new()
	patrol.lamp = false
	her.set(&"pilot", patrol)
	her.set_meta(&"light", true)
	var spots := {"cloud": Vector3(1500, 260, 1500), "sky": Vector3(1500, 200, 1500), "rock": Vector3(40, 170, 1640), "pale": Vector3(1500, 200, 1500)}
	for ground: String in spots:
		var at: Vector3 = spots[ground]
		for far: float in [70.0, 250.0]:
			Game.world.put(me, {"position": [at.x, at.y, at.z], "yaw": 0, "speed": 28})
			Game.world.put(her, {"position": [at.x + far * 0.1, at.y + (far * float({"sky": 0.22, "pale": 0.113}.get(ground, 0.0)) + 3.0 * float(ground in ["cloud", "rock"])), at.z - far], "yaw": 0, "speed": 28})
			her.set_physics_process(true)
			await t.ticks(20)
			her.set_physics_process(false)
			for lit: bool in [true, false]:
				her.set_meta(&"light", lit)
				patrol.sees = 0.0
				await t.ticks(1)
				await _pic("%s_%d_%s" % [ground, int(far), "light" if lit else "none"])
			her.set_meta(&"light", true)
			if ground in ["cloud", "rock", "sky"]:
				patrol.sees = 0.0
				patrol.looking_now = true
				patrol.lamp_angle = 15.0
				for aside: float in [0.0, 0.2, 0.36]:
					Game.world.put(me, {"position": [at.x + far * (0.1 + aside), at.y, at.z], "yaw": 0, "speed": 28})
					patrol.lamp_way = Vector3(0.0, 0.0, 1.0)
					await t.ticks(14)
					patrol.sees = 0.0
					patrol.looking_now = true
					await _pic("%s_beam_%d_%02d" % [ground, int(far), int(aside * 100)])
				Game.world.put(me, {"position": [at.x, at.y, at.z], "yaw": 0, "speed": 28})
				patrol.looking_now = false
				await t.ticks(20)
			if far < 100.0:
				for sees: float in [0.1, 0.5, 0.95]:
					patrol.sees = sees
					await t.ticks(1)
					await _pic("%s_ring_%02d" % [ground, int(sees * 100)])
	RenderingServer.render_loop_enabled = true
	Game.to_harbour()
	t.ok(true, "")
