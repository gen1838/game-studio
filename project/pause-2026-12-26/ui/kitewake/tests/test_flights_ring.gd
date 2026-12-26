extends RefCounted
## Flight 5: a harbour in cloud, found by ear.

const Pilots := preload("res://tests/flights_pilots.gd")


func test_ladle_by_ear(t: Check) -> void:
	for number in 2:
		var how := await Pilots.fly(t, "ring_for_ladle", Pilots.by_ear("ladle.harbour", number + 1), 400.0)
		var facts: FlightFacts = how["facts"]
		print("FLOWN %s, by ear %d: %.0f s, steps at %s, falls %d, missed decks %d, knocks %d, stalls %d, where %s, spoken %s" % [facts.map.flight["title"], number + 1,
				how["seconds"], how["steps"], how["falls"], facts.overshot, facts.bumps, facts.stalls, how["where"], how["spoken"]])
		t.ok(how["ended"], "he lands, but stopped in step \"%s\"" % facts.step)
		for key: String in ["a2_f5_100", "a2_f5_110", "a2_f5_120", "a2_f5_180"]:
			t.ok(key in how["spoken"], "%s is said" % key)


## A bell answers after the sound has gone there and back, and only within its reach.
func test_a_bell_answers(t: Check) -> void:
	Pilots.start("ring_for_ladle")
	var facts: FlightFacts = Game.world.runner.get(&"facts")
	var player := Game.world.player
	var struck: Array = []
	var on_answer := func(kite: Node3D, _place: Vector3, false_bell: bool) -> void: struck.append([kite.get_meta(&"who"), false_bell, Game.seconds()])
	Events.bell_answered.connect(on_answer)
	await t.ticks(2)
	Events.bell_rung.emit(player, player.position)
	t.ok(not facts.bells.waiting(), "too far away: no answer")
	Game.world.put(player, {"position": [1020, 350, 1000], "yaw": 180, "speed": 20})
	var far := player.position.distance_to(facts.bells.place("ladle"))
	var from := Game.seconds()
	Events.bell_rung.emit(player, player.position)
	await t.ticks(150)
	Events.bell_answered.disconnect(on_answer)
	t.equal(struck.size(), 1, "one answer")
	t.ok(struck.size() == 1 and struck[0][0] == "ladle" and not struck[0][1], "from Ladle")
	t.ok(struck.size() == 1 and absf(struck[0][2] - from - far / 340.0) < 0.1, "struck when the sound arrives")
	t.ok(absf(facts.bells.took - 2.0 * far / 340.0) < 0.3, "heard after both ways: %.2f s for %.0f m" % [facts.bells.took, far])
	Game.to_harbour()
