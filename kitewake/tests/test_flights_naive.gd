extends RefCounted
## People who do not do as they are told. Found by QA before the build of 27 December: a flight must never wait for
## something that it does not say.

const Pilots := preload("res://tests/flights_pilots.gd")
const Steps := preload("res://tests/test_flights_first_steps.gd")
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
	t.ok("any_astray_1" not in how["spoken"], "and nobody says \"wrong way\"")
	t.ok(seen["arrow"] < 3.0, "nor is he sent back: arrow for %.1f s" % seen["arrow"])


## Only holds the nose up: straight on, or turning to the column, or to the arrow once there is one. He gets to the
## height without warm air, and then has to find out where to go.
func test_flight_2_only_up(t: Check) -> void:
	for who: String in ["straight on", "to the arrow", "to the column"] as Array[String]:
		var seen := {"high": {}, "warm": {}, "arrow": -1.0, "words": []}
		var on_line := func(_who: String, key: String) -> void:
			var piece: Object = Game.world.runner.get(&"piece")
			if key.begins_with("any_astray") and piece != null and piece.has_method(&"is_high") and piece.call(&"is_high"):
				seen["words"].append(snappedf(Game.seconds(), 0.1))
		var watch := func() -> void:
			if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
				return
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			for line: int in [172, 234, 283]:
				if facts.falls == 0 and not seen["high"].has(line) and facts.player.position.y >= line:
					seen["high"][line] = snappedf(facts.seconds, 0.1)
					seen["warm"][line] = facts.lifted_at == facts.seconds
			if seen["arrow"] < 0.0 and (Game.world.runner.get(&"way") as Vector3).is_finite():
				seen["arrow"] = snappedf(facts.seconds, 0.1)
		Events.line_spoken.connect(on_line)
		var how := await Pilots.fly(t, "pascos_stairs", func(_map: LaneMap, _step: int) -> Object: return UpStairs.new(who), 150.0, 3, watch)
		Events.line_spoken.disconnect(on_line)
		print("FLOWN Pasco's Stairs, only up, %s: stairs done at %s, high at %s, in warm air %s, first arrow %.1f s, wrong way at %s, falls %d" % [who, how["steps"], seen["high"], seen["warm"], seen["arrow"], seen["words"], how["falls"]])
		t.ok(how["steps"].size() == 3 if who != "straight on" else seen["arrow"] > 0.0, "%s: gets there or is shown where to go" % who)
		t.equal(seen["words"], [], "%s: nobody calls it the wrong way once he is high enough" % who)


class UpStairs:
	extends "res://tests/test_flights_first_steps.gd".HoldsUp
	var _who := ""

	func _init(who: String) -> void:
		super(PlayerPilot.STICK)
		_who = who

	func think(kite: Node3D, delta: float) -> KiteInput:
		var runner: Node = Game.world.runner
		var at: Vector3 = runner.get(&"way")
		if _who == "to the column" and runner.get(&"piece") != null:
			at = runner.get(&"piece").call(&"target")
		if _who == "straight on" or not at.is_finite():
			return hold(kite, Vector2(0.0, 1.0), delta)
		var ahead := Steering.heading(kite)
		var to := at - kite.position
		return hold(kite, Vector2(clampf(Vector2(ahead.x, ahead.z).angle_to(Vector2(to.x, to.z)) / 0.5, -1.0, 1.0), 1.0), delta)


## The advice must come while it can still be followed: "Now up!" within 1.5 s of the sign, and well before the climb is
## done. Late newcomers with mouse, keys and stick, and good hands, in the whole lesson.
func test_flight_1_up_is_said_at_once(t: Check) -> void:
	for who: String in ["mouse", "keys", "stick", "good"]:
		var at := {}
		var on_line := func(_who: String, key: String) -> void:
			# A line may wait until the one before has been read: this is when it shows.
			var runner: Node = Game.world.runner
			at[key] = runner.get(&"_voice_free") - runner.call(&"reading_seconds", Words.text(key))
		var watch := func() -> void:
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			if not at.has(facts.step):
				at[facts.step] = facts.seconds
		Events.line_spoken.connect(on_line)
		var hands := Pilots.good(Play.LETTER_GOOD) if who == "good" else func(_map: LaneMap, _step: int) -> Object: return Steps.Late.new(StringName(who), 1)
		await Pilots.fly(t, "the_letter", hands, 90.0, 3, watch)
		Events.line_spoken.disconnect(on_line)
		var from: float = at.get("learn_climb", INF)
		var done: float = at.get("learn_seeds", INF)
		print("NOTE \"Now up!\", %s: %.1f s after the sign, %.1f s before the climb is done; dive done at %.1f s; %s" % [who, at.get("a1_f1_007", INF) - from, done - at.get("a1_f1_007", INF), from, at])
		t.ok(at.get("a1_f1_007", INF) - from <= 1.5, "%s: Barnaby says it at once" % who)
		t.ok(done - at.get("a1_f1_007", INF) >= 2.0, "%s: and there is time to do it" % who)
		t.ok(at.has("a1_f1_008") and (at.has("a1_f1_060") or who == "good"), "%s: the other two are said as well" % who)
		print("NOTE \"Up for free!\", %s: %.2f s after the climb is done" % [who, at.get("a1_f1_008", INF) - done])
		t.ok(at.get("a1_f1_008", INF) - done <= 1.0, "%s: and the seeds are called at once" % who)
