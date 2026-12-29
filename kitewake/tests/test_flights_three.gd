extends RefCounted
## Flight 25: lead three kites over the lane, then bring them down one by one.

const Pilots := preload("res://tests/flights_pilots.gd")
const FLIGHT := "unfinished/three_behind"
const ALL := ["nell", "gran", "sten"]

var _answered: Array = []


func test_three_expert(t: Check) -> void:
	await _all_of(t, "expert")


func test_three_beginner(t: Check) -> void:
	await _all_of(t, "beginner")


func test_three_clumsy(t: Check) -> void:
	await _all_of(t, "clumsy")


func _all_of(t: Check, who: String) -> void:
	var home := 0
	var runs := 3 if OS.has_environment("KITEWAKE_LONG") else 1
	for number in runs:
		var how := await _fly(t, Leader.new(who, number + 1), 480.0)
		_tell("%s %d" % [who, number + 1], how)
		home += int(how["ended"])
		if how["ended"]:
			for key: String in ["100", "110", "120", "130", "190", "200", "210", "220", "230", "260", "270"]:
				t.ok("a3_f25_" + key in how["spoken"], "%s: %s is said" % [who, key])
	t.equal(home, runs, "%s brings all three down" % who)


## The second turn's own test: whoever simply leads on and lands, as if all would come down behind him, does not get through.
func test_one_pass_is_not_enough(t: Check) -> void:
	var how := await _fly(t, Leader.new("once", 1), 120.0, "bring")
	_tell("one pass, then lands", how)
	t.ok(not how["ended"], "it does not end with two still in the air")
	t.equal(ALL.filter(func(id: String) -> bool: return id in how["facts"].landed).size(), 1, "exactly one has landed")


## A fall after the first landing does not cost it.
func test_a_fall_after_one_is_down(t: Check) -> void:
	var seen := {"fell": false, "kept": false}
	var watch := func() -> void:
		if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var kite: Kite = Game.world.player
		if not seen["fell"] and _down(facts) == 1 and not kite.fallen:
			seen["fell"] = true
			kite.lose_hull(1000.0, "rock")
		elif seen["fell"] and facts.falls == 1 and facts.in_step > 6.0:
			seen["kept"] = seen["kept"] or _down(facts) >= 1 and "landed" in facts.kites[ALL.filter(func(id: String) -> bool: return id in facts.landed)[0]].call(&"flags")
	var how := await _fly(t, Leader.new("beginner", 1), 300.0, "bring", watch)
	_tell("falls after one is down", how)
	t.ok(seen["fell"] and seen["kept"], "the first one still stands on the deck")
	t.ok(how["ended"], "and the others come down too")


## With the answers from the post, lamps hang on the kites and the wake holds them longer.
func test_lamps(t: Check) -> void:
	_answered = ["nell", "gran", "sten"]
	var reach := {}
	var watch := func() -> void:
		var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
		if facts != null and facts.pilots.get("nell") is Follower:
			reach["nell"] = facts.pilots["nell"].wake_reach
			reach["light"] = facts.kites["nell"].has_meta(&"light")
	var start := func() -> void:
		Game.load_progress("")
		Game.progress["flags"]["post_answered"] = _answered
	# Its own start: the lamps are given when the kites come, before the first tick.
	start.call()
	Game.start_flight(FLIGHT, 1)
	Game.world.sky.set_process(false)
	await t.ticks(2)
	watch.call()
	t.equal(reach.get("nell", 0.0), Rules.num("lead.answered_reach"), "the wake holds her longer")
	t.ok(reach.get("light", false), "and a lamp hangs on her kite")
	_answered = []
	Game.to_harbour()


func test_nobody_leads(t: Check) -> void:
	var how := await _fly(t, Pilots.Idle.new(), 90.0)
	_tell("never touches the stick", how)
	t.ok(not how["ended"], "it is not won by itself")


static func _down(facts: FlightFacts) -> int:
	return ALL.filter(func(id: String) -> bool: return id in facts.landed).size()


func _fly(t: Check, pilot: Object, most: float, from := "", also := Callable()) -> Dictionary:
	var notes: Array[String] = []
	var clock := [0]
	var landed := [0]
	var lost := {}
	var watch := func() -> void:
		if also.is_valid():
			also.call()
		clock[0] += 1
		var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
		if facts == null:
			return
		if _down(facts) > landed[0]:
			landed[0] = _down(facts)
			notes.append("%d down at %d s" % [landed[0], clock[0] / 60])
		for id: String in ALL:
			var gone: bool = facts.pilots.get(id) is Follower and facts.pilots[id].state == Follower.LOST
			if gone and not lost.get(id, false):
				notes.append("%s lost at %d s, he %s, she %s" % [id, clock[0] / 60, Vector3i(facts.player.position), Vector3i(facts.kites[id].position)])
			lost[id] = gone
		if facts.is_here("sten"):
			lost["low"] = minf(lost.get("low", INF), facts.kites["sten"].position.y)
	var how := await Pilots.fly(t, FLIGHT, func(_map: LaneMap, _step: int) -> Object: return pilot, most, 1000, watch, from)
	how["notes"] = notes
	how["low"] = lost.get("low", 0.0)
	return how


func _tell(who: String, how: Dictionary) -> void:
	Pilots.tell("FLOWN Three, %s: %.0f s, ended %s, steps at %s, falls %d %s, put back %d, sten's lowest %.0f; %s; spoken %s" % [who, how["seconds"], how["ended"], how["steps"], how["falls"],
			how["where"], how["facts"].spilt, how["low"], "; ".join(how["notes"]), how["spoken"].map(func(key: String) -> String: return key.get_slice("_", key.get_slice_count("_") - 1))])


## Climbs gently, weaves, looks back, and fetches whoever is lost. "once" lands himself on the first approach, whoever is lost.
class Leader:
	extends RefCounted
	const GATE := Vector3(118.0, 280.0, 3560.0)
	const AIR := Vector3(300.0, 0.0, 3740.0)
	var _who := ""
	var _chance := RandomNumberGenerator.new()
	var _off := Vector3.ZERO
	var _new_off := 0.0
	var _time := 0.0
	var _way := "gate"

	func _init(who: String, number: int) -> void:
		_who = who
		_chance.seed = number * 53

	func think(kite: Node3D, delta: float) -> KiteInput:
		if "landed" in kite.call(&"flags"):
			return KiteInput.new()
		_time += delta
		_new_off -= delta
		if _new_off <= 0.0:
			_new_off = 1.3
			var wide: float = {"clumsy": 16.0, "beginner": 8.0}.get(_who, 1.0)
			_off = Vector3(_chance.randf_range(-wide, wide), _chance.randf_range(-wide, wide) * 0.5, _chance.randf_range(-wide, wide))
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var speed: float = kite.get(&"speed")
		var lost: Node3D = null
		var fades := false
		for id: String in ALL:
			var pilot: Variant = facts.pilots.get(id)
			if pilot is Follower and pilot.state == Follower.LOST and lost == null:
				lost = facts.kites[id]
			fades = fades or pilot is Follower and pilot.state == Follower.FADING
		if lost != null and not (facts.step == "bring" and _way in ["in", "land"]):
			_way = "gate"
			return _brake(Steering.toward(kite, lost.position + _off * 0.5), kite, speed, 36.0)
		if facts.step == "bring":
			return _bring(kite, speed, fades)
		if facts.step in ["counted", ""]:
			return Steering.ask(kite, Steering.circle(kite, Vector3(260.0, kite.position.y, 4150.0), 60.0))
		var wish := Steering.toward(kite, (Game.world.runner.get(&"piece") as FlightPiece).target() + _off * 2.0)
		wish.x += sin(_time * 0.9) * 0.2
		wish.y = clampf(wish.y, 0.0, 4.0 if fades else 3.0)
		return _brake(wish, kite, speed, 27.0 if fades else 31.0)

	func _bring(kite: Node3D, speed: float, fades: bool) -> KiteInput:
		var at := kite.position
		match _way:
			"gate":
				if at.distance_to(GATE) < 75.0 or absf(at.x - GATE.x) < 40.0 and at.z > 3480.0 and at.z < 3700.0 and Steering.heading(kite).z > 0.7:
					_way = "land" if _who == "once" else "in"
				return _brake(Steering.toward(kite, GATE + _off), kite, speed, 28.0 if fades else 32.0)
			"in":
				if at.z > 4025.0:
					_way = "round"
				# Down along the line, then level over the deck.
				var line := 236.0 + clampf((3860.0 - at.z) * 0.15, 0.0, 60.0)
				return _brake(Steering.toward(kite, Vector3(118.0 + _off.x * 0.5, line + _off.y * 0.5, at.z + 80.0)), kite, speed, 32.0)
			"land":
				var deck: Dictionary = (Game.world.runner.get(&"facts") as FlightFacts).decks["long_breath.harbour"]
				if at.z > 4020.0 or absf(at.x - 118.0) > 60.0 and at.z > 3700.0:
					return Steering.ask(kite, Steering.toward(kite, Vector3(240.0, 270.0, 3640.0) if at.x > 170.0 else Vector3(230.0, 250.0, 4080.0)))
				return Steering.ask(kite, Steering.land(kite, deck))
			"round":
				if at.x > 225.0:
					_way = "climb"
				return _brake(Steering.toward(kite, Vector3(260.0, at.y + 8.0, 4110.0) + _off), kite, speed, 30.0)
		# Round and round in the warm air, wide enough for those behind.
		if at.y > 295.0:
			_way = "gate"
		return _brake(Steering.circle(kite, Vector3(AIR.x, at.y, AIR.z), 70.0), kite, speed, 28.0)

	func _brake(wish: Vector3, kite: Node3D, speed: float, most: float) -> KiteInput:
		wish.z = clampf((speed - most) * 0.4, 0.0, 1.0)
		var asked := Steering.ask(kite, wish)
		asked.steer += Vector2(_off.x, _off.y) * 0.004
		return asked
