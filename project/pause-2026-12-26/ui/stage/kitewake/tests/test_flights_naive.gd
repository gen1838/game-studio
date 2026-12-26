extends RefCounted
## People who do not do as they are told. Found by QA before the build of 27 December: a flight must never wait for
## something that it does not say.

const Pilots := preload("res://tests/flights_pilots.gd")
const Play := preload("res://tests/test_flights_play.gd")
## No warm-up: over Shrug, and onto the deck.
const STRAIGHT_HOME := [{"fly": [20, 235, 950], "within": 60}, {"land": "doorstep.harbour", "side": -5}]


## Flight 1: ignores the lesson and flies the race. It must end like any other race, and nobody calls him back.
func test_flight_1_without_the_lesson(t: Check) -> void:
	for who: String in ["good", "clumsy"]:
		var seen := {"arrow": 0.0, "card": false}
		var watch := func() -> void:
			if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
				return
			seen["arrow"] += 1.0 / 60.0 if (Game.world.runner.get(&"way") as Vector3).is_finite() else 0.0
			seen["card"] = not (Game.world.runner.get(&"lesson") as Dictionary).is_empty()
		var how := await Pilots.fly(t, "the_letter", Pilots.good(STRAIGHT_HOME) if who == "good" else Pilots.clumsy(STRAIGHT_HOME, 2), 240.0, 1000, watch)
		var facts: FlightFacts = how["facts"]
		print("FLOWN The Letter without the lesson, %s: %.0f s, ended %s, landed %s, falls %d, arrow for %.1f s, spoken %s" % [who, how["seconds"], how["ended"], facts.landed, how["falls"], seen["arrow"], how["spoken"]])
		t.ok(how["ended"], "%s: whoever lands on Doorstep has finished the flight" % who)
		t.ok(not seen["card"], "%s: the lesson's card is gone" % who)
		t.equal(seen["arrow"], 0.0, "%s: no arrow back on the way to Doorstep" % who)
		t.ok("a1_f1_010" in how["spoken"], "%s: Barnaby starts the race" % who)
		t.ok("a1_f1_008" not in how["spoken"], "%s: and says nothing more about the lesson" % who)


## Barnaby says "Now up!" while the sign asks for it, or not at all.
func test_flight_1_words_in_time(t: Check) -> void:
	var late: Array[String] = []
	var on_line := func(_who: String, key: String) -> void:
		var step: String = {"a1_f1_006": "learn_dive", "a1_f1_060": "learn_climb", "a1_f1_007": "learn_climb", "a1_f1_008": "learn_seeds"}.get(key, "")
		var now: String = Game.world.runner.get(&"facts").step
		if step != "" and step != now:
			late.append("%s in %s" % [key, now])
	Events.line_spoken.connect(on_line)
	for path: Array in [Play.LETTER_GOOD, Play.LETTER_WARM]:
		var how := await Pilots.fly(t, "the_letter", Pilots.good(path), 90.0, 4)
		t.ok("a1_f1_010" in how["spoken"], "and the race is called: %s" % [how["spoken"]])
	Events.line_spoken.disconnect(on_line)
	t.equal(late, [] as Array[String], "no word about something that is over")


## Whoever has been in the warm air has been there, also after a fall: "You flew past it!" would be wrong.
func test_been_is_been(t: Check) -> void:
	var seen := {"fell": false, "after": null}
	var watch := func() -> void:
		if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		if not seen["fell"] and facts.time_in.get("shrug_air", 0.0) > 5.0:
			seen["fell"] = true
			(Game.world.player as Kite).lose_hull(1000.0, "rock")
		elif seen["fell"] and seen["after"] == null and facts.seconds - facts.back_at < 1.0:
			seen["after"] = facts.is_true({"been_in": "shrug_air"}) and not facts.is_true({"never_in": "shrug_air"})
	await Pilots.fly(t, "the_letter", Pilots.good(Play.LETTER_WARM.slice(3)), 90.0, 1000, watch, "dive")
	t.ok(seen["fell"], "he was in Shrug's warm air and fell")
	t.equal(seen["after"], true, "and the flight remembers it")
