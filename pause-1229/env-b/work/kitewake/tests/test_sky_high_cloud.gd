extends RefCounted
## The high cloud of flight 26 (sky/high_cloud.gd): three heights, no jumps, then closed.

func test_high_cloud_comes_down_in_steps(t: Check) -> void:
	Game.load_progress("")
	Game.start_flight("the_letter", 1)
	await t.ticks(30)
	var high := SkyHighCloud.new({"at": [300, 260, 220], "takes": 12, "closes": 8}, 120.0)
	var rooms := []
	for step in 3:
		if step > 0:
			high.lower(step)
			var before := high.under()
			var fastest := 0.0
			for i in 13 * 60:
				await t.ticks(1)
				fastest = maxf(fastest, (before - high.under()) * 60.0)
				before = high.under()
			t.ok(fastest > 3.0 and fastest < 5.5, "step %d: at most %.1f m/s, so that everybody gets out below it" % [step, fastest])
		rooms.append(roundi(high.under() - 120.0))
		t.equal(high.speed(), 0.0, "it stands still")
		t.equal(high.white(high.under() - 7.0), 0.0, "clear 7 m below it")
		t.equal(high.white(high.under() + 4.0), 1.0, "white 4 m above it")
	t.equal(rooms, [180, 140, 100], "free metres above the sea")
	high.lower(3)
	await t.ticks(9 * 60)
	t.ok(high.closed(), "closed")
	t.equal([high.white(121.0), high.white(200.0)], [1.0, 1.0], "white from the sea upwards")
	high.free()
	Game.to_harbour()
