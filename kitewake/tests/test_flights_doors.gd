extends RefCounted
## Flights 22b, The Last Answers, and 24, Seven Doors: small decks on Doorstep in any order, without a clock.

const Pilots := preload("res://tests/flights_pilots.gd")
const SEVEN := ["gran", "bea", "hob", "nell", "sten", "ada", "pasco"]

var _answered: Array = []


# 22b, The Last Answers

## One test for each kind of player: a process may take 300 s.
func test_answers_expert(t: Check) -> void:
	await _answers(t, "expert")


func test_answers_beginner(t: Check) -> void:
	await _answers(t, "beginner")


func test_answers_clumsy(t: Check) -> void:
	await _answers(t, "clumsy")


func _answers(t: Check, who: String) -> void:
	for number in _tries():
		var how := await _measured(t, "last_answers", Doors.new(who, number + 1, ["nell", "bea", "ada"]), 420.0, "Answers, %s %d" % [who, number + 1])
		t.ok(how["ended"], "answers, %s: ends" % who)
		t.equal((how["flags"].get("post_answered", []) as Array).size(), 3, "answers, %s: three doors are written down" % who)
		for key: String in ["100", "110", "120", "130", "140", "150", "160"]:
			t.ok("a2_f22b_" + key in how["spoken"], "%s: %s is said" % [who, key])


# 24, Seven Doors

## One test each: together they are longer than a run may take.
func test_seven_expert(t: Check) -> void:
	await _seven(t, "expert")


func test_seven_beginner(t: Check) -> void:
	await _seven(t, "beginner")


func test_seven_clumsy(t: Check) -> void:
	await _seven(t, "clumsy")


func _seven(t: Check, who: String) -> void:
	# Two each: once from the lowest door up, once from the highest down.
	for number in 2:
		var pilot := Doors.new(who, number + 1, SEVEN)
		pilot.stay = 30.0
		_answered = ["gran", "bea", "hob", "nell", "sten", "ada"]
		var how := await _measured(t, "seven_doors", pilot, 600.0, "Seven, %s %d" % [who, number + 1])
		_answered = []
		t.ok(how["ended"], "seven doors, %s: ends" % who)
		t.equal(how["facts"].visited.size(), 7, "seven doors, %s: been everywhere" % who)
		for key: String in ["a2_f9_310", "a3_post_bea", "a3_post_hob", "a3_post_nell", "a3_post_sten", "a3_post_ada", "a3_f24_380"]:
			t.ok(key in how["spoken"], "%s: %s comes" % [who, key])


## Flies, and tells where on the decks he touches down and stops: metres past the middle, and metres beside it.
func _measured(t: Check, flight: String, pilot: Object, most: float, called: String) -> Dictionary:
	var marks: Array[String] = []
	var on_touch := func(kite: Node3D, speed: float) -> void:
		if kite == Game.world.player:
			marks.append("down %s at %.1f m/s" % [_on_deck(kite), speed])
	var was := [0.0]
	var on_tick := func() -> void:
		var kite: Node3D = Game.world.player if Game.world != null else null
		if kite == null or not "landed" in kite.call(&"flags"):
			was[0] = 0.0
			return
		var now: float = kite.get(&"speed")
		if was[0] > 0.0 and now <= 0.0:
			marks.append("stops %s" % _on_deck(kite))
		was[0] = now
	Events.landed.connect(on_touch)
	var how := await _fly(t, flight, pilot, most, ["nell", "bea", "ada"], on_tick)
	Events.landed.disconnect(on_touch)
	_tell(called, how)
	Pilots.tell("DECKS %s: missed %s times; %s" % [called, how["facts"].overshot, "; ".join(marks)])
	return how


func _on_deck(kite: Node3D) -> String:
	var facts: FlightFacts = Game.world.runner.get(&"facts")
	var nearest: Dictionary = {}
	var called := ""
	for id: String in facts.decks:
		if nearest.is_empty() or kite.position.distance_to(facts.decks[id]["at"]) < kite.position.distance_to(nearest["at"]):
			nearest = facts.decks[id]
			called = id
	var from: Vector3 = kite.position - nearest["at"]
	return "%s %.0f along %.0f beside" % [called.get_slice(".", 1), from.dot(nearest["way"]), from.dot((nearest["way"] as Vector3).cross(Vector3.UP))]


func test_one_answer(t: Check) -> void:
	var how := await _fly(t, "last_answers", Doors.new("beginner", 3, ["ada"]), 200.0, ["ada"])
	_tell("Answers, one letter", how)
	t.ok(how["ended"], "with one letter it ends after one door")
	t.ok("a2_f22b_140" not in how["spoken"], "and nobody else speaks")


## A door is a checkpoint: a fall after the first one does not cost it.
func test_a_fall_after_a_door(t: Check) -> void:
	var seen := {"fell": false, "kept": false}
	var watch := func() -> void:
		if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var kite: Kite = Game.world.player
		if not seen["fell"] and facts.visited.size() == 1 and facts.door == "" and not kite.fallen:
			seen["fell"] = true
			kite.lose_hull(1000.0, "rock")
		elif seen["fell"] and facts.falls == 1 and facts.in_step > 1.0:
			seen["kept"] = seen["kept"] or facts.visited.size() >= 1
	var how := await _fly(t, "last_answers", Doors.new("beginner", 1, ["nell", "bea", "ada"]), 420.0, ["nell", "bea", "ada"], watch)
	_tell("Answers, a fall", how)
	t.ok(seen["fell"] and seen["kept"] and how["ended"], "the first door still counts, and it ends")


func test_nobody_flies(t: Check) -> void:
	for flight: String in ["last_answers", "seven_doors"]:
		var how := await _fly(t, flight, Pilots.Idle.new(), 60.0, ["nell"])
		_tell("%s, never touches the stick" % flight, how)
		t.ok(not how["ended"], "%s is not won by itself" % flight)


func _tries() -> int:
	return 5 if OS.has_environment("KITEWAKE_LONG") else 1


func _fly(t: Check, flight: String, pilot: Object, most: float, sent := [], watch := Callable()) -> Dictionary:
	var how := {}
	var start := func() -> void:
		if Game.world != null and Game.world.player != null and Game.progress["flags"].get("post_sent", []) != sent:
			Game.progress["flags"]["post_sent"] = sent
		if watch.is_valid():
			watch.call()
	how = await Pilots.fly(t, flight, func(_map: LaneMap, _step: int) -> Object:
		# The letters went out before this flight begins to ask for them.
		Game.progress["flags"]["post_sent"] = sent
		if not _answered.is_empty():
			Game.progress["flags"]["post_answered"] = _answered
		return pilot, most, 1000, start)
	how["flags"] = Game.progress["flags"].duplicate(true)
	return how


func _tell(who: String, how: Dictionary) -> void:
	Pilots.tell("FLOWN %s:%.0f s, ended %s, steps at %s, falls %d %s, spoken %s" % [who, how["seconds"], how["ended"], how["steps"], how["falls"], how["where"], how["spoken"].map(func(key: String) -> String: return key.get_slice("_", key.get_slice_count("_") - 1))])


## Takes the doors in his own order, stands until nobody speaks, and leaves nose up.
class Doors:
	extends "res://tests/test_flights_jory.gd".Hands
	var stay := 14.5
	var _left: Array = []
	var _stood := 0.0
	var _leaving := 0.0
	var _climbs := false

	## Straight and level to the nearest column, then round in it, as people do from flight 2 on.
	func _to_warm_air(kite: Node3D) -> Vector3:
		var nearest := Vector3.INF
		for air: Dictionary in Game.world.flight["air"]:
			var at := Vector3(air["at"][0], kite.position.y, air["at"][1])
			if air["kind"] == "warm" and (not nearest.is_finite() or away_from(kite, at) < away_from(kite, nearest)):
				nearest = at
		# Nose a little up: aiming at his own height he would sink with every small error.
		return Steering.toward(kite, nearest + Vector3.UP * 20.0) if away_from(kite, nearest) > 120.0 else Steering.circle(kite, nearest, 40.0)

	func _init(called: String, number: int, doors: Array) -> void:
		super(called, number)
		_left = doors.duplicate()
		if number % 2 == 0:
			_left.reverse()
		# His door counts only when all others are done.
		if "pasco" in _left:
			_left.erase("pasco")
			_left.append("pasco")

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts := facts()
		_left = _left.filter(func(id: String) -> bool: return id not in facts.visited)
		if "landed" in kite.call(&"flags"):
			_stood += delta
			# The next door is a new approach.
			_final = ""
			var up := KiteInput.new()
			if _stood > stay and not _left.is_empty():
				up.steer = Vector2(0.0, 1.0)
				_leaving = 3.0
			return up
		_stood = 0.0
		_leaving -= delta
		if _leaving > 0.0 or _left.is_empty():
			return Steering.ask(kite, rock(kite, Vector3(0.0, 4.0, 0.0)))
		var gate := Steering.gate(facts.decks["doorstep." + _left[0]])
		# Pasco's gate lies higher than the warm air reaches; from 300 m everybody gets down to every deck.
		var height := minf(gate.y, 300.0)
		_climbs = _final == "" and height - kite.position.y > (0.0 if _climbs else 20.0)
		if _climbs:
			return Steering.ask(kite, rock(kite, _to_warm_air(kite)))
		var asked := land(kite, "doorstep." + _left[0])
		var hands := off(delta)
		asked.steer += Vector2(hands.x, hands.y) * 0.01
		return asked
