extends RefCounted
## Flight 8, catching crates: from the start to the landing by several hands, the letter flown past, the
## goose's crate with the first answer repeated, and a crate that is left to sink.

const Pilots := preload("res://tests/flights_pilots.gd")


func test_the_goose(t: Check) -> void:
	for number in 3:
		var how := await _fly(t, func() -> Catcher: return Catcher.new(number + 1), 600.0)
		_tell("by careful hands %d" % (number + 1), how)
		t.ok(how["ended"], "careful %d ends the flight" % (number + 1))
		t.ok("sten" in Game.progress["flags"].get("post_sent", []), "the letter was delivered")
		for key: String in ["a2_f8_100", "a2_f8_130", "a2_f8_140", "a2_f8_160", "a2_f8_170", "a2_f8_180", "a2_f8_230", "a2_f8_240"]:
			t.ok(key in how["spoken"], "%s is said" % key)


func test_flying_past_the_letter(t: Check) -> void:
	var how := await _fly(t, func() -> Catcher: return Catcher.new(1, 22.0, true), 600.0)
	_tell("past the letter", how)
	t.ok(how["ended"], "nobody has to deliver it")
	t.ok(not Game.progress["flags"].has("post_sent"), "and nothing is written")
	t.ok("a2_f8_230" not in how["spoken"], "nobody speaks of it")


## The second turn: whoever comes as fast as the first two crates allow must fail or need 20 s longer.
func test_coming_fast_does_not_do_for_the_goose(t: Check) -> void:
	var took: Array = []
	for pace: float in [22.0, 28.0]:
		for number in 3:
			var how := await _fly(t, func() -> Catcher: return Catcher.new(number + 1, pace), 240.0, 1, "goose")
			took.append(how["steps"][0] if not how["steps"].is_empty() else 240.0)
	print("FLOWN The Goose, only the goose: slowly %s, fast %s" % [took.slice(0, 3), took.slice(3)])
	var slow: Array = took.slice(0, 3)
	var fast: Array = took.slice(3)
	slow.sort()
	fast.sort()
	t.ok(slow[2] < 120.0, "slow hands catch it")
	t.ok(fast[1] > slow[1] + 20.0, "fast hands need 20 s longer: %.0f against %.0f" % [fast[1], slow[1]])


func test_a_crate_left_alone_is_lost(t: Check) -> void:
	var how := await _fly(t, func() -> Idler: return Idler.new(), 330.0, 1, "shoes")
	_tell("circling and watching", how)
	t.ok("a2_f8_150" in how["spoken"], "somebody warns")
	t.ok(how["facts"].spilt > 0, "it is lost, and the crates are back")


func _fly(t: Check, pilot: Callable, most: float, stop_at := 1000, from := "") -> Dictionary:
	return await Pilots.fly(t, "unfinished/the_goose", func(_map: LaneMap, _step: int) -> Object: return pilot.call(), most, stop_at, Callable(), from)


func _tell(who: String, how: Dictionary) -> void:
	print("FLOWN The Goose, %s: %.0f s, steps at %s, falls %d, knocks %d, stalls %d, where %s, spoken %s" % [who, how["seconds"],
			how["steps"].map(func(at: float) -> float: return snappedf(at, 0.1)), how["falls"], how["facts"].bumps, how["facts"].stalls, how["where"], how["spoken"]])


## Rough hands: aims beside the crate by up to 5 m, throws up to 6 m too early or late, and holds a pace.
class Catcher:
	extends RefCounted
	var _pace := 22.0
	var _past := false
	var _chance := RandomNumberGenerator.new()
	var _off := Vector3.ZERO
	var _early := 0.0
	var _wait := 0.0
	var _going_away := 0.0
	var _final := false

	func _init(number: int, pace := 22.0, past := false) -> void:
		_chance.seed = number
		_pace = pace
		_past = past
		_guess()

	func _guess() -> void:
		_off = Vector3(_chance.randf_range(-5, 5), _chance.randf_range(-4, 4), _chance.randf_range(-5, 5))
		_early = _chance.randf_range(-6.0, 6.0)

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var piece: FlightPiece = Game.world.runner.get(&"piece")
		var speed: float = kite.get(&"speed")
		_wait = maxf(_wait - delta, 0.0)
		if piece == null:
			return Steering.ask(kite, Vector3(0.0, 0.0, 1.0))
		if "landed" in kite.call(&"flags"):
			# Listens, then lifts the nose and runs off the deck.
			var up := KiteInput.new()
			up.steer.y = 1.0 if facts.step != "letter" and facts.step != "home" else 0.0
			return up
		if facts.step == "letter" and _past:
			return Steering.ask(kite, Steering.toward(kite, Vector3(1300.0, 240.0, 2300.0)))
		if facts.step in ["letter", "home"]:
			return Steering.ask(kite, _land(kite, facts.decks[piece.step["on"]]))
		var to := piece.target() - kite.position
		var far := to.length()
		var wish := Steering.toward(kite, piece.target() + _off)
		# Passed it: straight on for a while, then round again.
		if far < 70.0 and to.dot(Steering.heading(kite)) < 0.0:
			_going_away = 4.0
			_guess()
		if _going_away > 0.0:
			_going_away -= delta
			wish = Vector3(0.0, 3.0, 0.0)
		if far < 160.0 and speed > _pace:
			wish.z = clampf((speed - _pace) / 3.0, 0.0, 1.0)
		var asked := Steering.ask(kite, wish)
		if far < 14.0 + _early and _wait <= 0.0:
			asked.line = true
			_wait = 1.2
		return asked

	func _land(kite: Node3D, deck: Dictionary) -> Vector3:
		if not _final and Steering.lined_up(kite, deck):
			_final = true
		elif _final and (deck["at"] - kite.position).dot(deck["way"]) < -deck["length"] * 0.5:
			_final = false
		return Steering.land(kite, deck) if _final else Steering.toward(kite, Steering.gate(deck))


## Circles beside the crates, stays up and does nothing.
class Idler:
	extends RefCounted

	func think(kite: Node3D, _delta: float) -> KiteInput:
		return Steering.ask(kite, Steering.circle(kite, Game.world.runner.get(&"facts").map.place("crate_air"), 40.0))
