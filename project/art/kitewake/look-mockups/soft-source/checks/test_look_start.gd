extends RefCounted
const TO := "/tmp/claude-0/s/599889995537/scratchpad/look/soft/pass/"
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	Game.get_viewport().get_texture().get_image().save_png(TO + name + ".png")
func test_drawn_start(t: Check) -> void:
	Game.load_progress("")
	WorldSky.always_visible = true
	Game.start_flight("the_letter", 1)
	await t.ticks(10); await _shot("s0")
	await t.ticks(20); await _shot("s1")
	for one: Array in [["s2", 0, 230, 1420, 0], ["s3", 20, 222, 640, 0], ["s4", 10, 212, 330, -5], ["s5", -150, 104, 215, 0]]:
		Game.world.put(Game.world.player, {"position": [one[1], one[2] + 500, one[3]], "yaw": one[4]}); await t.ticks(2)
		Game.world.put(Game.world.player, {"position": [one[1], one[2], one[3]], "yaw": one[4], "speed": 25}); await t.ticks(5)
		await _shot(one[0])
	t.ok(true, "seen")
