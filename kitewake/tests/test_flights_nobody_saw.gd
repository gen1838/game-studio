extends RefCounted
## Flight 13, Nobody Saw: from cloud to cloud between the lamps, then behind the last one.

const Pilots := preload("res://tests/flights_pilots.gd")


func test_nobody_saw(t: Check) -> void:
	for who: String in ["careful", "beginner", "clumsy"]:
		var how := await _fly(t, who, 1, 500.0)
		_tell(who, how)
		t.ok(how["ended"], "%s gets there" % who)
		for key: String in ["100", "110", "120", "210", "220", "160", "190", "200"]:
			t.ok("a2_f13_" + key in how["spoken"], "%s: %s is said" % [who, key])


## Whoever flies straight on without cloud or patience is caught: at the first lamp and from every hiding place.
## Behind the last lamp there is no cloud, and who comes near is heard.
func test_rushing_is_seen(t: Check) -> void:
	for from: String in ["", "cloud_2", "cloud_3", "cloud_4"]:
		var how := await _fly(t, "rushes", 1, 45.0 if from == "" else 14.0, 1000, from)
		_tell("rushes from the %s" % ("start" if from == "" else from), how)
		t.ok(how["caught"] > 0, "rushing from %s is seen" % ("the start" if from == "" else from))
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


## In cloud he circles and looks at the lamps, as one sees them glow; he crosses when no lamp points at the gap.
## "careful" also waits until none turns towards it, "clumsy" looks only every two seconds. "rushes" never waits.
## Behind the last lamp he keeps 120 m; "nears" flies up to her.
class Shadow:
	extends RefCounted
	var _who := ""
	var _chance := RandomNumberGenerator.new()
	var _go := false
	var _look := 0.0
	var _step := ""

	func _init(who: String, number: int) -> void:
		_who = who
		_chance.seed = number * 5

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var piece: FlightPiece = Game.world.runner.get(&"piece")
		if piece == null:
			return Steering.ask(kite, Vector3.ZERO)
		if _step != facts.step:
			_step = facts.step
			_go = _step == "cloud_1"
		var speed: float = kite.get(&"speed")
		if _step.begins_with("cloud_"):
			var to := piece.target()
			_look -= delta
			if not _go and _look <= 0.0:
				_look = {"careful": 0.3, "beginner": 0.8, "clumsy": 2.0}.get(_who, 0.1)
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

	## Points on the way that some lamp reaches now or, by its turn, in the next seconds.
	func _is_dark(facts: FlightFacts, from: Vector3, to: Vector3) -> bool:
		for id: String in facts.pilots:
			var he: Patrol = facts.pilots[id] as Patrol
			if he == null or not facts.is_here(id):
				continue
			for part: float in [0.35, 0.5, 0.65]:
				var at := from.lerp(to, part)
				var off: Vector3 = at - facts.kites[id].position
				if off.length() < he.lamp_reach + 20.0 and rad_to_deg(he.lamp_way.angle_to(off)) < he.lamp_angle + (45.0 if _who == "careful" else 25.0):
					return false
		return true
