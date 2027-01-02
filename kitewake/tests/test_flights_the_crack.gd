extends RefCounted
## Flight 23, The Crack: the whole way through The Gorge, out into the sun, Jory's silence and the search by ear.

const Pilots := preload("res://tests/flights_pilots.gd")
const FLIGHT := "the_crack"
## name: speed he keeps, degrees by which he mistakes a direction, seconds until he turns towards it, share of strokes he misses
const PEOPLE := {"expert": [22.0, 6.0, 0.4, 0.0], "beginner": [23.0, 18.0, 0.9, 0.1], "clumsy": [25.0, 30.0, 1.6, 0.25]}
## "under": he brakes when Tam says so. The safe way through the rock (project/levels/crack-gorge/lines.json), and out over the harbour.
const WAY := [{"fly": [-385, 282, -8], "within": 25}, {"fly": [-309, 243, -27], "within": 18}, {"fly": [-260, 217, -39], "within": 18}, {"fly": [-234, 202, -46], "within": 15},
		{"fly": [-204, 190, -49], "within": 15}, {"fly": [-171, 178, -63], "within": 15}, {"fly": [-150, 169, -95], "within": 15, "under": 32}, {"fly": [-133, 166, -114], "within": 12, "under": 32},
		{"fly": [-105, 164, -109], "within": 12, "under": 32}, {"fly": [-81, 168, -90], "within": 15}, {"fly": [-20, 176, -60], "within": 25}]


## From the first second to Jory's ledge. The expert knows the way, the clumsy one has rough hands on it, the beginner brakes
## and knows only the arrow.
func test_whole_expert(t: Check) -> void:
	await _whole(t, "expert")


func test_whole_beginner(t: Check) -> void:
	await _whole(t, "beginner")


func test_whole_clumsy(t: Check) -> void:
	await _whole(t, "clumsy")


func _whole(t: Check, who: String) -> void:
	for number in 3:
		var how := await _fly(t, who, number + 1, 500.0, "")
		_tell("whole way, %s %d" % [who, number + 1], how)
		t.ok(how["ended"], "%s %d flies it to the end" % [who, number + 1])
		t.equal(how["falls"], 0, "%s %d does not fall" % [who, number + 1])
		for key: String in ["100", "110", "120", "130", "140", "150", "180", "200"]:
			t.ok("a2_f23_" + key in how["spoken"], "%s %d: %s is said" % [who, number + 1, key])


func test_search_expert(t: Check) -> void:
	await _all_of(t, "expert")


func test_search_beginner(t: Check) -> void:
	await _all_of(t, "beginner")


func test_search_clumsy(t: Check) -> void:
	await _all_of(t, "clumsy")


func _all_of(t: Check, who: String) -> void:
	for number in 5:
		var how := await _fly(t, who, number + 1, 400.0, "search")
		_tell("%s %d" % [who, number + 1], how)
		t.ok(how["ended"], "%s %d finds him" % [who, number + 1])
		for key: String in ["150", "180", "200"]:
			t.ok("a2_f23_" + key in how["spoken"], "%s: %s is said" % [who, key])


## Always fast, or always ringing: his bell is covered, and he is told why.
func test_covered(t: Check) -> void:
	for case: Array in [["fast", "170"], ["rings", "160"]]:
		var how := await _fly(t, case[0], 1, 100.0, "search")
		_tell(case[0], how)
		t.ok(not how["ended"], "%s: nobody finds him so" % case[0])
		t.ok("a2_f23_" + case[1] in how["spoken"], "%s: %s is said" % case)


## From the cheers to the cloud: Jory goes in and does not come out.
func test_he_does_not_come_out(t: Check) -> void:
	var how := await _fly(t, "beginner", 1, 60.0, "behind")
	_tell("from behind", how)
	for key: String in ["130", "140"]:
		t.ok("a2_f23_" + key in how["spoken"], "%s is said" % key)
	t.ok(not how["facts"].is_here("jory"), "he is gone")


func _fly(t: Check, who: String, number: int, most: float, from: String) -> Dictionary:
	var seen := {"low": INF, "falls": 0}
	var watch := func() -> void:
		if Game.phase == Game.FLYING and Game.world != null and is_instance_valid(Game.world.player):
			seen["low"] = minf(seen["low"], Game.world.player.position.y)
	var how := await Pilots.fly(t, FLIGHT, func(map: LaneMap, _step: int) -> Object: return Listener.new(map, who, number), most, 1000, watch, from)
	how["low"] = seen["low"]
	return how


func _tell(who: String, how: Dictionary) -> void:
	Pilots.tell("FLOWN Crack, %s: %.0f s, ended %s, steps at %s, falls %d %s, lowest %.0f, spoken %s" % [who, how["seconds"], how["ended"], how["steps"], how["falls"], how["where"], how["low"],
			how["spoken"].map(func(key: String) -> String: return key.right(3))])


## Goes slowly through the white from place to place. When he hears the bell he turns to where he thinks it was.
## After a while without it he goes back to where he heard it last.
class Listener:
	extends RefCounted
	const PLACES: Array[Vector3] = [Vector3(-150, 165, -460), Vector3(-150, 165, -590), Vector3(-280, 165, -460), Vector3(-150, 165, -330), Vector3(-20, 165, -460)]
	var _who := ""
	var _skill: Array = []
	var _chance := RandomNumberGenerator.new()
	var _time := 0.0
	var _goal := Vector3.INF
	var _turn_at := INF
	var _next_goal := Vector3.INF
	var _heard_at := -INF
	var _heard_from := Vector3.INF
	var _place := 0
	var _first := 1
	var _ring := 0.0
	## Who flies until the cloud: a racer on the safe way, or after the arrow.
	var _hands: Racer = null

	func _init(map: LaneMap, who: String, number: int) -> void:
		_who = who
		_skill = PEOPLE.get(who, [34.0 if who == "fast" else 22.0, 10.0, 0.5, 0.0])
		_chance.seed = number * 7919 + hash(who)
		# Nobody knows where to look first: each begins somewhere else, after the middle.
		_first = 1 + number % 4
		_hands = Pilots.clumsy(WAY, number).call(map, 0) if who == "clumsy" else Pilots.slow([]).call(map, 0) if who == "beginner" else Pilots.good(WAY).call(map, 0)
		Events.bell_answered.connect(_hear)

	func _hear(_kite: Node3D, at: Vector3, _false_bell: bool) -> void:
		if Game.world == null or not is_instance_valid(Game.world.player) or _chance.randf() < _skill[3]:
			return
		var me: Vector3 = Game.world.player.position
		var way := (at - me).rotated(Vector3.UP, deg_to_rad(_chance.randfn(0.0, _skill[1])))
		# How far, he only guesses: nearer things sound louder.
		_next_goal = me + way.normalized() * maxf(way.length() * _chance.randf_range(0.7, 1.4), 25.0)
		_turn_at = _time + _skill[2]
		_heard_at = _time
		_heard_from = _next_goal

	func think(kite: Node3D, delta: float) -> KiteInput:
		_time += delta
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var piece: FlightPiece = Game.world.runner.get(&"piece")
		if piece == null:
			return Steering.ask(kite, Vector3.ZERO)
		if facts.step in ["dive", "deep", "bend", "through", "out"]:
			if _who == "beginner":
				var at := piece.target()
				_hands.path = [{"fly": [at.x, at.y, at.z], "within": 1}]
				_hands.index = 0
			return _hands.think(kite, delta)
		if facts.step in ["cheer", "behind", "silence"]:
			# Out over the harbour, and round above it, to look back for him.
			return Steering.ask(kite, Steering.circle(kite, Vector3(60, 195, -40), 55.0))
		if facts.step != "search":
			return Steering.ask(kite, Steering.toward(kite, piece.target()) if facts.step == "to_the_white" else Vector3(0.3, 0.0, 0.0))
		if _time >= _turn_at:
			_turn_at = INF
			_goal = _next_goal
		if _goal.is_finite() and _time - _heard_at > 14.0:
			_goal = Vector3.INF
		if piece.leads():
			var home := Steering.toward(kite, piece.target())
			home.z = 1.0 if kite.get(&"speed") > 20.0 else 0.0
			return Steering.ask(kite, home)
		var to := _goal if _goal.is_finite() else PLACES[_place]
		if not _goal.is_finite() and kite.position.distance_to(to) < 45.0:
			_place = _first if _place == 0 else 1 + _place % 4
		var wish := Steering.toward(kite, to)
		# Past it: round to it again, not away from it.
		if _goal.is_finite() and kite.position.distance_to(to) < 30.0:
			wish = Steering.circle(kite, to, 25.0)
		var speed: float = kite.get(&"speed")
		if speed > _skill[0]:
			wish.z = clampf((speed - _skill[0]) * 0.4, 0.0, 1.0)
		if kite.position.y < 112.0:
			wish.y = maxf(wish.y, 6.0)
		var asked := Steering.ask(kite, wish)
		_ring -= delta
		if _who == "rings" and _ring <= 0.0:
			_ring = 2.5
			asked.bell = true
		return asked
