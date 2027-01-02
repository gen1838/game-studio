extends RefCounted
## Flight 12: heavy, through weak warm air, then down through cloud to a dark harbour that only an echo announces.

const Pilots := preload("res://tests/flights_pilots.gd")
const FLIGHT := "both_of_us"


func test_with_ears(t: Check) -> void:
	for who: String in ["expert", "beginner", "clumsy"]:
		for number in _tries():
			var how := await _fly(t, Home.new(who, number + 1, true), 400.0)
			_tell("Fergus, %s %d" % [who, number + 1], how)
			t.ok(how["ended"], "%s gets home" % who)
			for key: String in ["100", "110", "120", "170", "180", "190", "200", "240", "250", "230"]:
				t.ok("a2_f12_" + key in how["spoken"], "%s: %s is said" % [who, key])
			_was_quiet(t, who, how)


## The echo helps, but nobody needs it: who never rings, or plays without sound, gets home too, and no line waits for it.
## (The designer, 29 December. It took nobody longer without it, so it does not count as a second turn.)
func test_never_rings(t: Check) -> void:
	for number in _tries():
		var how := await _fly(t, Home.new("beginner", number + 1, false), 200.0, "home")
		_tell("Fergus, never rings %d" % number, how)
		t.ok(how["ended"], "gets home without the echo")
		t.ok("a2_f12_250" not in how["spoken"], "nobody speaks of an echo that did not come")
		t.ok("a2_f12_230" in how["spoken"], "the last line comes all the same")
		_was_quiet(t, "never rings", how)


## At touchdown the wind goes and Sunday's clock is alone for three and a half seconds. Then Fergus speaks.
func _was_quiet(t: Check, who: String, how: Dictionary) -> void:
	t.ok(how["words"].is_empty(), "%s: nothing is said or written in the quiet moment, but: %s" % [who, how["words"]])
	t.near(how["quiet"], 3.5, 0.1, "%s: so long it lasts" % who)
	t.ok(how["still"], "%s: and no wind blows in it" % who)


## Behind the deck stands the cliff, with a cleft in it straight ahead. Whoever comes in at full speed and does not brake loses at most
## 30 s, and nothing before the last checkpoint, whichever of the two he flies into. (The lead, 30 December.)
## The cleft cost 31 to 33 s, until there was warm air in it ("cleft_air", 2 January).
func test_into_the_cliff(t: Check) -> void:
	var usual := await _fly(t, Home.new("beginner", 1, true), 200.0, "home")
	for aim: String in ["rock face", "cleft"]:
		var how := await _fly(t, Past.new("beginner", 1, true) if aim == "rock face" else Cleft.new("beginner", 1, true), 200.0, "home")
		_tell("Fergus, into the cliff, %s" % aim, how)
		Pilots.tell("CLIFF %s: usual %.1f s, with the overshoot %.1f s" % [aim, usual["seconds"], how["seconds"]])
		t.equal(how["falls"], 1, "%s: he falls once" % aim)
		t.ok(how["ended"], "%s: and gets home afterwards" % aim)
		t.ok(how["seconds"] - usual["seconds"] <= 30.0, "%s: it costs %.1f s, at most 30" % [aim, how["seconds"] - usual["seconds"]])
		t.equal(how["back_in"], ["home"], "%s: he begins again at the last checkpoint" % aim)


## Whoever flies past the deck at full speed and turns as soon as he sees that he has missed it gets round before the cliff, and lands.
func test_goes_round_again(t: Check) -> void:
	for who: String in ["expert", "beginner", "clumsy"]:
		var how := await _fly(t, Again.new(who, 1, true), 200.0, "home")
		_tell("Fergus, goes round again, %s" % who, how)
		t.ok(how["ended"], "%s gets home" % who)
		t.equal(how["where"], [], "%s does not touch the rock" % who)


func hands() -> Object:
	return Home.new("beginner", 1, true)


func test_nobody_flies(t: Check) -> void:
	var how := await _fly(t, Pilots.Idle.new(), 60.0)
	t.ok(not how["ended"], "not won by itself")


func _tries() -> int:
	return 5 if OS.has_environment("KITEWAKE_LONG") else 1


func _fly(t: Check, pilot: Object, most: float, from := "") -> Dictionary:
	var seen := {"quiet": 0.0, "words": [], "still": true}
	var in_it := func() -> bool: return Game.world != null and Game.world.runner != null and Game.world.runner.get(&"facts").step == "quiet"
	var on_words := func(_who: String, key: String) -> void:
		if in_it.call():
			seen["words"].append(key)
	var on_goal := func(text: String) -> void: on_words.call("", text) if not text.is_empty() else null
	var back_in := []
	var watch := func() -> void:
		var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
		if facts != null and facts.falls > back_in.size() and facts.step != "" and not Game.world.player.fallen:
			back_in.append(facts.step)
		if in_it.call():
			seen["quiet"] += 1.0 / 60.0
			seen["still"] = seen["still"] and Sound._it != null and Sound._it._still
	Events.line_spoken.connect(on_words)
	Events.goal_changed.connect(on_goal)
	var how := await Pilots.fly(t, FLIGHT, func(_map: LaneMap, _step: int) -> Object: return pilot, most, 1000, watch, from)
	Events.line_spoken.disconnect(on_words)
	Events.goal_changed.disconnect(on_goal)
	how.merge(seen)
	how["back_in"] = back_in
	return how


func _tell(who: String, how: Dictionary) -> void:
	Pilots.tell("FLOWN %s: %.0f s, ended %s, steps at %s, falls %d %s, missed %d, quiet %.1f s, spoken %s" % [who, how["seconds"], how["ended"], how["steps"], how["falls"], how["where"], how["facts"].overshot, how["quiet"], how["spoken"].map(func(key: String) -> String: return key.get_slice("_", key.get_slice_count("_") - 1))])


## Rings every two seconds and brakes when the echo says that the cliff is near. Without ears he never rings, and brakes when he sees the deck.
class Home:
	extends RefCounted
	## Metres to the cliff at which he spreads his wings: 100 m before the deck.
	const BRAKE_AT := 217.0
	const REACTS := 0.4
	var who := ""
	var ears := true
	var chance := RandomNumberGenerator.new()
	var _off := Vector3.ZERO
	var _new_off := 0.0
	var _ring_in := 0.0
	var _seen := 0.0
	var _away := INF
	var _heard_at := -INF
	var _round := false

	func _init(called: String, number: int, hears: bool) -> void:
		who = called
		ears = hears
		chance.seed = number * 53

	func think(kite: Node3D, delta: float) -> KiteInput:
		if "landed" in kite.call(&"flags"):
			return KiteInput.new()
		_new_off -= delta
		if _new_off <= 0.0:
			_new_off = 1.3
			var wide: float = {"clumsy": 16.0, "beginner": 8.0}.get(who, 1.0)
			_off = Vector3(chance.randf_range(-wide, wide), chance.randf_range(-wide, wide) * 0.5, chance.randf_range(-wide, wide))
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		match facts.step:
			"first", "second":
				var middle := facts.map.place(facts.step + "_air")
				middle.y = kite.position.y
				if kite.position.distance_to(middle) > 110.0:
					return Steering.ask(kite, Steering.toward(kite, middle + Vector3.UP * 12.0 + _off))
				return Steering.ask(kite, Steering.circle(kite, middle, 40.0, {"clumsy": 0.85, "beginner": 0.93}.get(who, 1.0)))
			"school":
				return Steering.ask(kite, Steering.toward(kite, facts.map.place("before_sunday") + _off))
			"home":
				return _come_in(kite, facts, delta)
		return Steering.ask(kite, Vector3.ZERO)

	func _come_in(kite: Node3D, facts: FlightFacts, delta: float) -> KiteInput:
		var deck: Dictionary = facts.decks["sunday.harbour"]
		var before: float = (deck["at"] - kite.position).dot(deck["way"])
		if before < -deck["length"] * 0.5 - 5.0:
			_round = true
		elif _round and before > 330.0:
			_round = false
			_away = INF
			_seen = 0.0
		if _round:
			# Up and away from the wall, then once more from the front.
			var out: Vector3 = Steering.gate(deck) - deck["way"] * 60.0
			return Steering.ask(kite, Steering.toward(kite, out))
		var wish := Steering.land(kite, deck, _off.x * 0.3)
		_ring_in -= delta
		if facts.bells.heard_at != _heard_at:
			_heard_at = facts.bells.heard_at
			_away = facts.bells.took * Rules.num("later.bell_sound_speed") * 0.5
		_away -= float(kite.get(&"speed")) * delta
		_seen += delta if Air.sample(kite.position).cloud < 0.5 and before < 130.0 else 0.0
		var brakes := _away < BRAKE_AT + _off.z if ears else _seen > REACTS
		wish.z = clampf((float(kite.get(&"speed")) - 19.5) / 3.0, 0.0, 1.0) if brakes else 0.0
		var asked := Steering.ask(kite, wish)
		if ears and _ring_in <= 0.0:
			asked.bell = true
			_ring_in = 2.2
		return asked


## Flies over the deck at full speed the first time, into the cliff behind it, to the right of its cleft. After that as he should.
class Past:
	extends Home

	func think(kite: Node3D, delta: float) -> KiteInput:
		if Game.world.runner.get(&"facts").falls > 0:
			return super(kite, delta)
		# Beyond the deck he aims into the rock, well behind its face at z 2018: aimed at the face itself he would circle before it.
		return Steering.ask(kite, Steering.toward(kite, Vector3(74.0, 159.0, 1940.0) if kite.position.z > 2074.0 else Vector3(104.0, 159.0, 1970.0)))


## The same, but on dead straight into the cleft, and he never gives up.
class Cleft:
	extends Home

	func think(kite: Node3D, delta: float) -> KiteInput:
		if Game.world.runner.get(&"facts").falls > 0:
			return super(kite, delta)
		return Steering.ask(kite, Steering.toward(kite, Vector3(74.0, 159.0, 1940.0)))


## Straight on over the deck without a brake the first time, then round and in once more.
class Again:
	extends Home
	var _past := false

	func think(kite: Node3D, delta: float) -> KiteInput:
		var deck: Dictionary = Game.world.runner.get(&"facts").decks["sunday.harbour"]
		_past = _past or (deck["at"] - kite.position).dot(deck["way"]) < -deck["length"] * 0.5
		if _past:
			_round = _round or not _began_round
			_began_round = true
			return super(kite, delta)
		return Steering.ask(kite, Steering.toward(kite, deck["at"] + deck["way"] * 20.0 + Vector3.UP * 9.0))

	var _began_round := false
