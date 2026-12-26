## Flight 2: goes on to the next rock as soon as the height is reached, without another circle.
func test_flight_2_height_is_enough(t: Check) -> void:
	var path: Array = Play.STAIRS_GOOD.duplicate(true)
	for one: Dictionary in path:
		one.erase("until")
	var seen := {"arrow": 0.0}
	var watch := func() -> void:
		if Game.phase == Game.FLYING and Game.world != null and Game.world.runner != null:
			seen["arrow"] += 1.0 / 60.0 if (Game.world.runner.get(&"way") as Vector3).is_finite() else 0.0
	var how := await Pilots.fly(t, "pascos_stairs", Pilots.good(path), 240.0, 1000, watch)
	print("FLOWN Pasco's Stairs, on as soon as he is high enough: %.0f s, ended %s, steps at %s, arrow for %.1f s" % [how["seconds"], how["ended"], how["steps"], seen["arrow"]])
	t.ok(how["ended"], "whoever has the height has done the stair")
	t.equal(seen["arrow"], 0.0, "and is not sent back")
