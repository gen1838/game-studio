extends RefCounted
## Flight 13, Nobody Saw: from cloud to cloud between the lamps, then behind the last one.

const Pilots := preload("res://tests/flights_pilots.gd")


func test_nobody_saw(t: Check) -> void:
	for who: String in ["careful", "beginner", "clumsy"]:
		var how := await _fly(t, who, 1, 500.0)
		_tell(who, how)
		t.ok(how["ended"], "%s gets there" % who)
		t.equal(how["caught"], 0, "%s, who waits, is not caught" % who)
		t.ok(not "any_astray_1" in how["spoken"], "%s: nobody says \"wrong way\" to one who waits in a cloud" % who)
		for key: String in ["100", "110", "120", "210", "220", "160", "190", "200"]:
			t.ok("a2_f13_" + key in how["spoken"], "%s: %s is said" % [who, key])


## Whoever flies straight on without cloud or patience is caught: at the first lamp and from every hiding place.
## Behind the last lamp there is no cloud, and who comes near is heard.
func test_rushing_is_seen(t: Check) -> void:
	# From the start four times, each a second later: her lamp must not depend on luck.
	var seen := 0
	for number in 4:
		var how := await _fly(t, "rushes", number + 1, 45.0)
		_tell("rushes from the start, %d s later" % number, how)
		seen += int(how["caught"] > 0)
	t.ok(seen >= 3, "rushing from the start is seen in 3 of 4, not %d" % seen)
	for from: String in ["cloud_2", "cloud_3", "cloud_4"]:
		var how := await _fly(t, "rushes", 1, 14.0, 1000, from)
		_tell("rushes from the %s" % from, how)
		t.ok(how["caught"] > 0, "rushing from %s is seen" % from)
	var near := await _fly(t, "nears", 1, 40.0, 1, "behind")
	_tell("nears", near)
	t.ok(near["caught"] > 0, "whoever flies up to her is heard")


func _fly(t: Check, who: String, number: int, most: float, stop_at := 1000, from := "") -> Dictionary:
	var seen := {}
	var caught := {"times": 0, "now": false}
	var watch := func() -> void:
		if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var now := facts.pilots.values().any(func(he: Object) -> bool: return he is Patrol and he.state == Patrol.CAUGHT)
		caught["times"] += int(now and not caught["now"])
		caught["now"] = now
		for id: String in facts.pilots:
			if facts.pilots[id] is Patrol:
				var old: Dictionary = seen.get_or_add(facts.step, {"most": 0.0, "caught": 0, "by": ""})
				if facts.pilots[id].sees > old["most"]:
					old["most"] = snappedf(facts.pilots[id].sees, 0.01)
					old["by"] = id
				if facts.pilots[id].sees >= 1.0 and Engine.get_physics_frames() % 30 == 0:
					old["caught"] += 1
	var how := await Pilots.fly(t, "unfinished/nobody_saw", func(_map: LaneMap, _step: int) -> Object: return Shadow.new(who, number), most, stop_at, watch, from)
	print("NOTE %s, how nearly seen in each step: %s" % [who, seen])
	how["caught"] = caught["times"]
	return how


func _tell(who: String, how: Dictionary) -> void:
	print("FLOWN Nobody Saw, %s: %.0f s, ended %s, caught %d, steps at %s, falls %d, knocks %d, where %s, spoken %s" % [who, how["seconds"], how["ended"], how["caught"],
			how["steps"].map(func(at: float) -> float: return snappedf(at, 0.1)), how["falls"], how["facts"].bumps, how["where"],
			how["spoken"].map(func(key: String) -> String: return key.trim_prefix("a2_f13_"))])


func hands() -> Object:
	return Shadow.new("careful", 1)


## In cloud he circles and looks at the lamps, as one sees them glow; he crosses when the light has just gone by.
## "careful" makes up his mind in half a second, "clumsy" in two. "rushes" never waits.
## Behind the last lamp he keeps 120 m; "nears" flies up to her.
class Shadow:
	extends RefCounted
	var _who := ""
	var _chance := RandomNumberGenerator.new()
	var _go := false
	var _look := 0.0
	var _step := ""
	var _slow := 0.0
	var _time := 0.0
	var _lit_at := -1.0

	func _init(who: String, number: int) -> void:
		_who = who
		_chance.seed = number * 5
		_slow = (number - 1) * 4.0 if who == "rushes" else 0.0

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var piece: FlightPiece = Game.world.runner.get(&"piece")
		if piece == null:
			return Steering.ask(kite, Vector3.ZERO)
		if _step != facts.step:
			_step = facts.step
			_go = _step == "cloud_1"
			_lit_at = -1.0
		var speed: float = kite.get(&"speed")
		_time += delta
		# Slower for a while: four seconds with the brake cost about one.
		_slow -= delta
		if _slow > 0.0 and speed > 24.0:
			var wish := Steering.toward(kite, piece.target())
			wish.z = 0.7
			return Steering.ask(kite, wish)
		if _step.begins_with("cloud_"):
			var to := piece.target()
			_look -= delta
			if not _go and _look <= 0.0:
				_look = 0.2
				_go = _who == "rushes" or _is_dark(facts, kite.position, to)
			if _go:
				return Steering.ask(kite, Steering.toward(kite, to))
			var last := facts.map.place("bank_%d" % (int(_step.right(1)) - 1))
			return Steering.ask(kite, Steering.circle(kite, last, 40.0))
		if _step == "wait":
			return Steering.ask(kite, Steering.circle(kite, facts.map.place("bank_4"), 40.0))
		if _step in ["behind", "weather"]:
			var her: Node3D = facts.kites["vesna"]
			var gap := her.position.distance_to(kite.position)
			var wish := Steering.toward(kite, her.position)
			var keep := 20.0 if _who == "nears" else 120.0
			# First down for speed, or he never comes near her.
			if _who == "nears" and gap > 60.0 and kite.position.y > her.position.y - 45.0:
				wish.y = -8.0
			if gap < keep and speed > 21.0:
				wish.z = 0.7
			return Steering.ask(kite, wish)
		return Steering.ask(kite, Steering.toward(kite, piece.target()))

	## The light has just gone by: a lamp was on the way, and now none is. Then a moment to make up one's mind.
	func _is_dark(facts: FlightFacts, from: Vector3, to: Vector3) -> bool:
		for id: String in facts.pilots:
			var he: Patrol = facts.pilots[id] as Patrol
			if he == null or not facts.is_here(id):
				continue
			for part: float in [0.3, 0.4, 0.5, 0.6, 0.7]:
				if he.is_lit(from.lerp(to, part)):
					_lit_at = _time
					return false
		return _lit_at >= 0.0 and _time - _lit_at > float({"careful": 0.5, "beginner": 1.0, "clumsy": 2.0}.get(_who, 1.0))
