extends RefCounted
## Flight 21: the great bell between two kites, a cloud that one of them fears, and the tower.

const Pilots := preload("res://tests/flights_pilots.gd")
const Furnace := preload("res://tests/test_flights_furnace.gd")
const FLIGHT := "two_kites"


## For test_flights_pictures.gd.
func hands() -> Object:
	return Bearer.new("beginner", 1, "through")


func test_bell_expert(t: Check) -> void:
	await _whole(t, "expert", "through")


func test_bell_beginner(t: Check) -> void:
	await _whole(t, "beginner", "through")


func test_bell_clumsy(t: Check) -> void:
	await _whole(t, "clumsy", "through")


func test_bell_round_expert(t: Check) -> void:
	await _whole(t, "expert", "round")


func test_bell_round_beginner(t: Check) -> void:
	await _whole(t, "beginner", "round")


func test_bell_round_clumsy(t: Check) -> void:
	await _whole(t, "clumsy", "round")


## The second turn's test: whoever goes on as before, by eye and without ringing, does not get through the cloud.
func test_does_not_ring(t: Check) -> void:
	var how := await _fly(t, Bearer.new("expert", 1, "silent"), 150.0)
	_tell("does not ring", how)
	t.ok(not how["ended"] and "a2_f21_210" in how["spoken"], "without ringing the bell is lost at the cloud")


## Whoever never looks at Barnaby loses the bell in a strong gust.
func test_does_not_look(t: Check) -> void:
	var how := await _fly(t, Bearer.new("blind", 1, "through"), 150.0)
	_tell("does not look at him", how)
	t.ok("a2_f21_210" in how["spoken"], "without looking the bell slips at least once")


func test_from_the_checkpoints(t: Check) -> void:
	for step: String in ["white", "down"]:
		var how := await _fly(t, Bearer.new("beginner", 1, "through"), 120.0, step)
		_tell("from the checkpoint \"%s\"" % step, how)
		t.ok(how["ended"], "home from \"%s\"" % step)


## The last picture: one camera that stands still, the same after a fall, four to six seconds, and no key but a fresh press ends it.
func test_closing_view(t: Check) -> void:
	var first := Vector3.INF
	for what: String in ["alone", "falls", "stick", "held", "skips"]:
		var seen := {"barnaby": Vector3.INF, "said": false, "cameras": {}, "fell": what != "falls"}
		var watch := func() -> void:
			if Game.world == null or Game.world.runner == null or Game.world.player == null or Game.phase != Game.FLYING:
				return
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			if facts == null:
				return
			if facts.step == "down" and facts.in_step > 1.0:
				if not seen["fell"]:
					seen["fell"] = true
					(Game.world.player as Kite).lose_hull(1000.0, "rock")
				elif what == "held":
					Input.action_press(&"bell")
				elif what == "stick":
					Input.action_press(&"steer_right")
			elif facts.step == "hangs":
				var camera := Game.world.get_viewport().get_camera_3d()
				seen["cameras"][[camera.name, camera.global_transform]] = true
				if facts.in_step >= 2.0 and not seen["barnaby"].is_finite():
					seen["barnaby"] = facts.kites["barnaby"].position
				seen["said"] = facts.is_true({"after": "a2_f21_200"})
				if what == "skips" and facts.in_step >= 1.0:
					Input.action_press(&"bell")
		var how := await _fly(t, Bearer.new("beginner", 1, "through"), 120.0, "down", watch)
		for action: StringName in [&"bell", &"steer_right"]:
			Input.action_release(action)
		# The last step's own time: the clock goes back after a fall.
		var took: float = how["steps"][-1] - how["steps"][-2] if how["steps"].size() > 1 else 0.0
		_tell("closing view, %s, %.1f s of it" % [what, took], how)
		t.ok(how["ended"] and how["falls"] == int(what == "falls"), "%s: home, and nobody falls in the last picture" % what)
		t.equal(seen["cameras"].size(), 1, "%s: one camera, and it stands still" % what)
		t.ok(took > 0.9 and took < 1.6 if what == "skips" else took >= 4.0 and took <= 6.0, "%s: %.1f s" % [what, took])
		if what != "skips":
			t.ok("a2_f21_200" in how["spoken"] and seen["said"], "%s: \"We're level\" is over before the end" % what)
			if not first.is_finite():
				first = seen["barnaby"]
			t.ok(first.distance_to(seen["barnaby"]) < 1.0, "%s: Barnaby is where he always is" % what)


## A fall: the bell is taken anew, and nobody is left with two of them.
func test_fall(t: Check) -> void:
	var seen := {"fell": false, "bells": 0, "loads": 0}
	var watch := func() -> void:
		if Game.world == null or Game.world.runner == null or Game.world.player == null:
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		if facts == null:
			return
		if facts.step == "white" and facts.in_step > 3.0 and not seen["fell"]:
			seen["fell"] = true
			(Game.world.player as Kite).lose_hull(1000.0, "rock")
		elif facts.falls == 1 and facts.in_step > 1.0:
			seen["bells"] = Game.world.get_children().filter(func(node: Node) -> bool: return node is FlightSharedBell).size()
			seen["loads"] = maxi(seen["loads"], Game.world.get_children().filter(func(node: Node) -> bool: return node is SharedLoad).size())
	var how := await _fly(t, Bearer.new("beginner", 1, "through"), 200.0, "", watch)
	_tell("falls before the cloud", how)
	t.ok(how["ended"] and seen["bells"] == 1 and seen["loads"] == 1, "after a fall one bell and one line, and home: %s" % seen)


## Slower, but he gets there too.
func test_fussy(t: Check) -> void:
	var how := await _fly(t, Bearer.new("fussy", 1, "through"), 200.0)
	_tell("corrects every metre", how)
	t.ok(how["ended"], "home, whatever it takes")


func test_nobody_flies(t: Check) -> void:
	var how := await _fly(t, Pilots.Idle.new(), 90.0)
	_tell("never touches the stick", how)
	t.ok(not how["ended"], "it is not won by itself")


func _whole(t: Check, who: String, way: String) -> void:
	var good := 0
	for number in _tries():
		var how := await _fly(t, Bearer.new(who, number + 1, way), 280.0)
		_tell("%s %s %d" % [who, way, number + 1], how)
		good += int(how["ended"])
		if how["ended"]:
			for key: String in ["100", "130", "140", "160", "170", "180", "190", "200", "230"] + (["240", "260"] if way == "through" else []):
				t.ok("a2_f21_" + key in how["spoken"], "%s, %s: %s is said" % [who, way, key])
	t.ok(good >= _tries() - int(who == "clumsy" and _tries() > 1), "%s, %s: home %d of %d" % [who, way, good, _tries()])


var _most := 0.0
var _slips := 0

func _fly(t: Check, pilot: Object, most: float, from := "", watch := Callable()) -> Dictionary:
	_most = 0.0
	_slips = 0
	var look := func() -> void:
		if watch.is_valid():
			watch.call()
		if Game.world != null and Game.world.runner != null and Game.world.runner.get(&"facts") != null:
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			_most = maxf(_most, facts.shared.get("strain", 0.0))
			_slips = maxi(_slips, facts.spilt)
			if OS.has_environment("KITEWAKE_TRACE") and Engine.get_physics_frames() % 120 == 0 and facts.kites.has("barnaby"):
				var you: Node3D = Game.world.player
				var he: Node3D = facts.kites["barnaby"]
				Pilots.tell("  %s %.0f %s v %.0f, he %s v %.0f, ahead %.0f, strain %.2f, %s" % [facts.step, facts.seconds, Vector3i(you.position), you.get(&"speed"), Vector3i(he.position), he.get(&"speed"), facts.shared.get("ahead", 0.0), facts.shared.get("strain", 0.0), facts.pilots["barnaby"].get(&"state")])
	return await Pilots.fly(t, FLIGHT, func(_map: LaneMap, _step: int) -> Object: return pilot, most, 1000, look, from)


func _tell(who: String, how: Dictionary) -> void:
	Pilots.tell("FLOWN Bell, %s:%.0f s, ended %s, steps at %s, slipped %d, worst strain %.2f, falls %d %s, spoken %s" % [who, how["seconds"], how["ended"], how["steps"], _slips, _most, how["falls"], how["where"],
			how["spoken"].map(func(key: String) -> String: return key.get_slice("_", key.get_slice_count("_") - 1))])


func _tries() -> int:
	return 5 if OS.has_environment("KITEWAKE_LONG") else 1


## Flies to the next place, looks at Barnaby as people do (an expert at once, the others late and only when he is well off),
## and rings in cloud. Barnaby comes down one to two metres after the player, and the line allows four: so they mind it from two on.
## "fussy" corrects every metre: then the two hold each other up, and he needs another circle at the tower. "round" goes round it on the east side, "silent" never rings. "blind" never looks at him.
class Bearer:
	extends Furnace.Hands
	var way := ""
	var _seen: Array[Vector2] = []
	var _ring_in := 0.0

	func _init(called: String, number: int, by: String) -> void:
		super(called, number)
		way = by

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts := facts()
		var at := Vector3(1010.0, 275.0, 1610.0)
		match facts.step:
			"white":
				at = Vector3(1055.0, 212.0, 2230.0)
				if way == "round" and kite.position.z < 2080.0:
					at = Vector3(1330.0, 265.0, 1800.0) if kite.position.z < 1780.0 else Vector3(1330.0, 232.0, 2110.0)
			"down", "hangs", "":
				at = Vector3(1070.0, 200.0, 2520.0 if facts.step == "down" else 2700.0)
		var wish := Steering.toward(kite, at + off(delta) * 0.6)
		wish.x = clampf(wish.x, -0.6, 0.6)
		var barnaby: Node3D = facts.kites.get("barnaby")
		if barnaby != null and facts.step in ["away", "white", "down"]:
			var to := barnaby.position - kite.position
			_seen.append(Vector2(to.y, -to.dot(Steering.heading(kite))))
			var late: int = {"expert": 12, "fussy": 12, "beginner": 25, "clumsy": 40}.get(who, 0)
			var saw: Vector2 = _seen.pop_front() if _seen.size() > late else Vector2.ZERO
			var from: float = {"expert": 2.0, "beginner": 2.0, "clumsy": 2.5, "fussy": 1.0}.get(who, INF)
			if absf(saw.x) > from:
				wish.y = clampf(saw.x * 3.0, -22.0, 18.0)
			if saw.y > 6.0 and who != "blind":
				wish.z = 0.6
		var asked := Steering.ask(kite, wish)
		_ring_in -= delta
		if way != "silent" and facts.step == "white" and _ring_in <= 0.0 and (way == "through" or facts.is_true({"cloud": true})):
			_ring_in = {"expert": 2.5, "fussy": 2.5, "beginner": 3.5}.get(who, 5.0)
			asked.bell = true
		return asked
