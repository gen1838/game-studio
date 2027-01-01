extends RefCounted
## The high cloud of flight 26 (sky/high_cloud.gd): three heights, no jumps, then closed.

## The same rule in a sixth of the time.
func test_high_cloud_short(t: Check) -> void:
	await _comes_down(t, 2.0, 1.0)


func test_high_cloud_comes_down_in_steps(t: Check) -> void:
	await _comes_down(t, 12.0, 8.0)


func _comes_down(t: Check, takes: float, closes: float) -> void:
	Game.load_progress("")
	Game.start_flight("the_letter", 1)
	await t.ticks(30)
	var high := SkyHighCloud.new({"at": [300, 260, 220], "takes": takes, "closes": closes}, 120.0)
	var rooms := []
	var most := 1.5 * 40.0 / takes # m/s in the middle of a step
	for step in 3:
		if step > 0:
			high.lower(step)
			var start := Game.seconds()
			var before := high.under()
			var fastest := 0.0
			for i in roundi((takes + 0.5) * 60.0):
				await t.ticks(1)
				fastest = maxf(fastest, (before - high.under()) * 60.0)
				before = high.under()
			t.ok(Game.seconds() - start > takes, "the flight went on for the whole step: %.2f s" % (Game.seconds() - start))
			t.ok(fastest > most * 0.9 and fastest < most * 1.05, "step %d: at most %.1f m/s of %.1f, so that everybody gets out below it" % [step, fastest, most])
		rooms.append(roundi(high.under() - 120.0))
		t.equal(high.speed(), 0.0, "it stands still")
		t.equal(high.white(high.under() - 7.0), 0.0, "clear 7 m below it")
		t.equal(high.white(high.under() + 4.0), 1.0, "white 4 m above it")
	t.equal(rooms, [180, 140, 100], "free metres above the sea")
	high.lower(3)
	await t.ticks(roundi((closes + 0.5) * 60.0))
	t.ok(high.closed(), "closed")
	t.equal([high.white(121.0), high.white(200.0)], [1.0, 1.0], "white from the sea upwards")
	high.free()
	Game.to_harbour()
