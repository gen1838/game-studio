extends RefCounted
## Private. Every effect of flights 1 to 3 at the game's own camera in the new look, with the present and the painted effects.
const OUT := "/tmp/claude-0/s/599889995537/scratchpad/effects-artist/out/all/"
class Level:
	extends RefCounted
	var open := false
	func think(_kite: Node3D, _delta: float) -> KiteInput:
		return KiteInput.new()
	func bolt_damage() -> float:
		return 1.0
var only: PackedStringArray
func _pic(called: String) -> void:
	RenderingServer.render_loop_enabled = true
	await RenderingServer.frame_post_draw
	Game.get_viewport().get_texture().get_image().save_png(OUT + called + ".png")
	RenderingServer.render_loop_enabled = false
func _two(called: String) -> void:
	SoftLook.fx(false)
	await _pic(called + "_a")
	SoftLook.fx(true)
	await _pic(called + "_b")
	print("FILM %s" % called)
func _is(what: String) -> bool:
	return only.is_empty() or only[0] == "" or what in only
func test_all(t: Check) -> void:
	only = OS.get_environment("ONLY").split(",")
	DirAccess.make_dir_recursive_absolute(OUT)
	Game.load_progress("")
	Game.start_flight(OS.get_environment("FLIGHT") if OS.has_environment("FLIGHT") else "first_whistle", 1)
	RenderingServer.render_loop_enabled = false
	var sky: Node = Game.world.sky
	sky.set_process(true)
	var me: Node3D = Game.world.player
	me.set(&"pilot", Level.new())
	for other: Node3D in Game.world.kites():
		if other != me:
			Game.world.put(other, {"position": [5000, 400, 5000]})
	var him := Game.world.add_kite(&"him", Level.new(), {"position": [0, 300, -120]})
	var fx := Game.world.get_node(^"Effects")
	var bolts: Node3D = fx.get(&"bolts")
	var marks: Node3D = fx.get(&"marks")
	# Before rock (Shrug from the south) and before sky and cloud.
	for ground: String in ["rock", "cloud"]:
		var at := Vector3(40, 170, 1620) if ground == "rock" else Vector3(1500, 260, 1500)
		if _is("open"):
			Game.world.put(me, {"position": [at.x, at.y, at.z], "yaw": 0, "speed": 28})
			Game.world.put(him, {"position": [at.x + 12, at.y + 4, at.z - 75], "yaw": 25, "speed": 28})
			await t.ticks(20)
			marks.call(&"open", him)
			await t.ticks(25)
			await _two(ground + "_open")
			marks.call(&"burst", him.position, him.get(&"velocity"))
			await t.ticks(4)
			await _two(ground + "_star")
			marks.call(&"close", him)
			marks.call(&"fall", him, 0.0)
			await t.ticks(50)
			await _two(ground + "_fall")
			marks.call(&"clear")
		if _is("bolts"):
			Game.world.put(me, {"position": [at.x, at.y, at.z], "yaw": 0, "speed": 28})
			Game.world.put(him, {"position": [at.x + 14, at.y + 6, at.z - 170], "yaw": 180, "speed": 28})
			await t.ticks(20)
			var way: Vector3 = (me.position + Vector3(3, 2, -20) - him.position).normalized()
			bolts.call(&"fire", him.position, way * 150.0, true)
			bolts.call(&"fire", me.position + Vector3(0, 0, -4), Vector3(0.06, 0.03, -1).normalized() * 150.0, false)
			await t.ticks(18)
			await _two(ground + "_bolts_1")
			await t.ticks(24)
			await _two(ground + "_bolts_2")
			bolts.call(&"clear")
		if _is("slip"):
			Game.world.put(him, {"position": [5200, 400, 5000]})
			Game.world.put(me, {"position": [at.x, at.y, at.z], "yaw": 0, "speed": 30})
			await t.ticks(20)
			(fx.get(&"streaks") as Node).call(&"start", me)
			for k in 14:
				Game.world.put(me, {"position": [me.position.x + 0.8, me.position.y, me.position.z - 0.5], "yaw": 0, "speed": 30})
				await t.ticks(1)
			await _two(ground + "_slip")
		if _is("speed"):
			Game.world.put(me, {"position": [at.x, at.y + 60, at.z], "yaw": 0, "pitch": -12, "speed": 58})
			await t.ticks(14)
			for k in 3:
				await _pic("%s_speed_%d" % [ground, k])
				await t.ticks(6)
		if _is("wake"):
			Game.world.put(him, {"position": [at.x + 3, at.y + 2, at.z - 40], "yaw": 0, "speed": 30})
			Game.world.put(me, {"position": [at.x, at.y, at.z], "yaw": 0, "speed": 30})
			await t.ticks(240)
			await _two(ground + "_wake")
			Game.world.put(him, {"position": [5200, 400, 5000]})
		if _is("bell"):
			Game.world.put(me, {"position": [at.x, at.y, at.z], "yaw": 0, "speed": 28})
			await t.ticks(20)
			(fx.get(&"bells") as Node).call(&"ring", me.position + Vector3(25, 12, -110), false)
			await t.ticks(30)
			await _two(ground + "_bell")
			(fx.get(&"bells") as Node).call(&"clear")
	if _is("splash"):
		Game.world.put(me, {"position": [1500, 60, 1500], "yaw": 0, "speed": 28})
		await t.ticks(20)
		marks.call(&"splash", Vector3(me.position.x + 10, 26, me.position.z - 90))
		await t.ticks(14)
		await _two("splash_1")
		await t.ticks(24)
		await _two("splash_2")
	if _is("sweep"):
		for kind: String in ["snow", "rain"]:
			sky.get(&"light").call(&"set_falling", kind)
			SkyLight.keep_out_of_mirror(sky.get(&"light").get(&"_falling"))
			Game.world.put(me, {"position": [40, 170, 1620], "yaw": 0, "speed": 28})
			await t.ticks(20)
			await _two(kind + "_rock")
			Game.world.put(me, {"position": [1500, 260, 1500], "yaw": 0, "speed": 28})
			await t.ticks(20)
			await _two(kind + "_cloud")
		sky.get(&"light").call(&"set_falling", "")
	if _is("mist"):
		var cloud: Array = [330, 95, 700]
		Game.world.put(me, {"position": [cloud[0], cloud[1], cloud[2] + 60], "yaw": 0, "speed": 28})
		await t.ticks(45)
		await _two("mist")
	if _is("dust"):
		Game.world.put(me, {"position": [40, 172, 1500], "yaw": 0, "speed": 28})
		await t.ticks(20)
		marks.call(&"dust", me, 1.0)
		await t.ticks(20)
		await _two("dust")
	if _is("warm"):
		Game.world.put(me, {"position": [40, 190, 1500], "yaw": 0, "speed": 28})
		await t.ticks(20)
		await _two("warm_rock")
		Game.world.put(me, {"position": [40, 330, 1190], "yaw": 0, "speed": 28})
		await t.ticks(40)
		await _two("warm_inside")
	RenderingServer.render_loop_enabled = true
	Game.to_harbour()
	t.ok(true, "")
