extends RefCounted
const Pilots := preload("res://tests/flights_pilots.gd")
const Crack := preload("res://tests/test_flights_the_crack.gd")
var spots := [["1-above", Vector3(-385, 280, -8), 40.0], ["2-mouth", Vector3(-285, 230, -33), 20.0], ["3-squeeze", Vector3(-225, 198, -47), 15.0], ["4-hall", Vector3(-155, 171, -88), 15.0],
		["5-out", Vector3(-100, 165, -106), 14.0], ["6-behind", Vector3.INF, 0.0], ["7-ledge", Vector3(-300, 134, -320), 90.0], ["8-cloth", Vector3(-300, 134, -320), 45.0]]

func test_shots(t: Check) -> void:
	t.ok(true, "")
	var folder := OS.get_environment("CRACK_SHOTS")
	if folder.is_empty():
		return
	var s := {"wait": -1, "name": "", "since": 0}
	RenderingServer.render_loop_enabled = false
	var watch := func() -> void:
		if Game.phase != Game.FLYING or Game.world == null or not is_instance_valid(Game.world.player):
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		if s["wait"] >= 0:
			s["wait"] -= 1
			if s["wait"] < 0:
				(Engine.get_main_loop() as SceneTree).root.get_texture().get_image().save_png("%s/%s.png" % [folder, s["name"]])
				print("SHOT %s %s %s" % [s["name"], facts.step, Vector3i(Game.world.player.position)])
				RenderingServer.render_loop_enabled = false
			return
		if spots.is_empty():
			return
		var one: Array = spots[0]
		s["since"] = s["since"] + 1 if facts.step == "behind" else 0
		var now: bool = s["since"] > 420 if not (one[1] as Vector3).is_finite() else Game.world.player.position.distance_to(one[1]) < one[2]
		if now:
			spots.pop_front()
			s["name"] = one[0]
			s["wait"] = 50 if (one[0] as String)[0] in "78" else 10
			RenderingServer.render_loop_enabled = true
	await Pilots.fly(t, "the_crack", func(map: LaneMap, _step: int) -> Object: return Crack.Listener.new(map, "expert", 1), 400.0, 1000, watch)
	RenderingServer.render_loop_enabled = true
