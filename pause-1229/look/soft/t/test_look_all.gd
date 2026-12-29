extends RefCounted
## Every flight there is, and every hour and weather, once: --part=flights1, flights2, hours, weather
const TO := "/tmp/claude-0/s/599889995537/scratchpad/look/soft/all/"
var _t: Check
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	Game.get_viewport().get_texture().get_image().save_png(TO + name + ".png")
	print("SAY ", name)
func _stand(at: Array, yaw: float) -> void:
	Game.world.put(Game.world.player, {"position": [at[0], at[1] + 500, at[2]], "yaw": yaw}); await _t.ticks(2)
	Game.world.put(Game.world.player, {"position": at, "yaw": yaw, "speed": 30}); await _t.ticks(4)
func test_drawn_all(t: Check) -> void:
	_t = t
	var part := "flights1"
	for a in OS.get_cmdline_user_args(): if a.begins_with("--part="): part = a.get_slice("=", 1)
	Game.load_progress(""); WorldSky.always_visible = true
	if part.begins_with("flights"):
		var all := [["the_letter", [[20, 222, 940, 0]]], ["pascos_stairs", [[-135, 112, 235, 0]]], ["first_whistle", [[40, 200, 1330, 0]]], ["ring_for_ladle", [[760, 220, 1420, -60]]], ["five_in_a_day", [[0, 200, -500, 180]]],
			["out_of_the_sun", [[-130, 250, 740, 122]]], ["nine_to_me", [[-20, 255, -900, 180]]], ["unfinished/kind_regards", [[-440, 215, 2880, 80]]], ["unfinished/the_goose", [[60, 215, 2320, 0]]], ["first_flight", []]]
		for one: Array in all.slice(0, 5) if part == "flights1" else all.slice(5):
			Game.start_flight(one[0], 1); await t.ticks(8)
			await _shot("fl_%s_start" % String(one[0]).get_file())
			for place: Array in one[1]:
				await _stand([place[0], place[1], place[2]], place[3]); await _shot("fl_%s_place" % String(one[0]).get_file())
	else:
		Game.start_flight("the_letter", 1); await t.ticks(3)
		var sky: Node = Game.world.sky; var light: SkyLight = sky.light
		var list := [[5.6, 0.0, ""], [12.5, 0.0, ""], [17.3, 0.0, ""], [19.2, 0.0, ""], [22.5, 0.0, ""]] if part == "hours" else [[10.0, 1.0, "snow"], [10.0, 1.0, "rain"], [17.5, 0.6, "snow"]]
		for one: Array in list:
			light.set_hour(one[0], one[1]); light.set_falling(one[2])
			await _stand([20, 226, 420], -18.0); await _shot("h_%s_%s_far" % [one[0], one[2]])
			await _stand([-150, 118, 232], 0.0); await _shot("h_%s_%s_near" % [one[0], one[2]])
			await _stand([10, 205, 600], 0.0); await _shot("h_%s_%s_cloud" % [one[0], one[2]])
	t.ok(true, "seen")
