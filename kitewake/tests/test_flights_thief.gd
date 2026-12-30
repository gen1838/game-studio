extends RefCounted
## Flight 9, Stop, Thief: from the start to the landing by several hands, and by those who do not stay close.

const Pilots := preload("res://tests/flights_pilots.gd")
const Goose := preload("res://tests/test_flights_goose.gd")
const NEEDED := ["a2_f9_010", "a2_f9_020", "a2_f9_030", "a2_f9_040", "a2_f9_050", "a2_f9_130", "a2_f9_140", "a2_f9_150"]


func test_stop_thief(t: Check) -> void:
	var delivered := 0
	for who: String in ["careful", "beginner", "clumsy"]:
		for number in (5 if who == "clumsy" else 3):
			var how := await _fly(t, who, number + 1, 420.0)
			_tell("%s %d" % [who, number + 1], how)
			t.ok(how["ended"], "%s %d gets the post back" % [who, number + 1])
			if who != "clumsy":
				t.equal(how["facts"].bumps, 0, "%s %d touches nothing" % [who, number + 1])
			# The letter to Pim is nobody's duty: whoever misses his deck flies on. The clumsy may miss it now and then.
			delivered += int(who == "clumsy" and "a2_f9_150" in how["spoken"])
			for key: String in NEEDED.slice(0, 6 if who == "clumsy" else 8):
				t.ok(key in how["spoken"], "%s %d: %s is said" % [who, number + 1, key])
	t.ok(delivered >= 3, "the clumsy deliver Pim's letter in 3 of 5, not %d" % delivered)


## Whoever never slows down for a letter gets none: he sends them on, and nobody is stuck or falls.
func test_never_braking(t: Check) -> void:
	var how := await _fly(t, "races", 1, 120.0)
	_tell("never braking", how)
	t.ok(how["steps"].is_empty(), "no letter without the brake")
	t.ok("a2_f9_080" in how["spoken"], "he sends it on")


## Slow and far behind: he waits, so the flight can still be won.
func test_a_dawdler_loses_nobody(t: Check) -> void:
	var how := await _fly(t, "dawdles", 1, 480.0)
	_tell("dawdling", how)
	t.ok(how["ended"], "slow hands get there too")


## Whoever falls gets the step again and can still win. A letter already caught is not asked for again.
func test_a_fall_in_every_step(t: Check) -> void:
	for at: String in ["first", "roofs", "two", "slippers", "home"]:
		var seen := {"for": 0.0, "fell": false, "back": ""}
		var watch := func() -> void:
			if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
				return
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			if facts.step == at and not seen["fell"]:
				seen["for"] += 1.0 / 60.0
				if seen["for"] > 4.0:
					seen["fell"] = true
					facts.player.position.y = -30.0
			elif seen["fell"] and seen["back"] == "" and facts.player.position.y > 60.0:
				seen["back"] = facts.step
		var how := await _fly(t, "careful", 1, 400.0, "", watch)
		_tell("falling in %s, back in %s" % [at, seen["back"]], how)
		t.ok(seen["fell"] and how["falls"] == 1, "falls once in %s" % at)
		t.equal(seen["back"], at, "begins the step again")
		t.ok(how["ended"], "after a fall in %s the flight can still be won" % at)
		t.ok("a2_f9_140" in how["spoken"], "and the letter is delivered")


func _fly(t: Check, who: String, number: int, most: float, from := "", watch := Callable()) -> Dictionary:
	return await Pilots.fly(t, "unfinished/stop_thief", func(_map: LaneMap, _step: int) -> Object: return Chaser.new(who, number), most, 1000, watch, from)


func _tell(who: String, how: Dictionary) -> void:
	print("FLOWN Stop, Thief, %s: %.0f s, ended %s, steps at %s, falls %d, knocks %d, stalls %d, where %s, spoken %s" % [who, how["seconds"], how["ended"], how["steps"],
			how["falls"], how["facts"].bumps, how["facts"].stalls, how["where"], how["spoken"].map(func(key: String) -> String: return key.trim_prefix("a2_f9_"))])


func hands() -> Object:
	return Chaser.new("careful", 1)


## Behind the thief until he lets go, then the hands of the goose's catcher. The beginner aims wide of him and brakes
## late, the clumsy one also sees everything 0.6 s late. "races" never brakes for a letter. "dawdles" keeps 24 m/s.
class Chaser:
	extends Goose.Catcher
	var _who := ""
	var _wide := 0.0
	var _late := 0.0
	var _seen: Array[Vector3] = []
	var _side := 0.0
	var _turning := 0.0
	var _turn := 0.0
	var _past_gate := false
	var _seen_home := false

	func _init(who: String, number: int) -> void:
		super(number * 31 + who.length(), {"careful": 22.0, "beginner": 25.0, "clumsy": 27.0, "races": 99.0, "dawdles": 22.0}[who])
		_who = who
		_wide = {"careful": 6.0, "beginner": 14.0, "clumsy": 22.0}.get(who, 8.0)
		_late = {"careful": 0.2, "beginner": 0.4, "clumsy": 0.6}.get(who, 0.3)

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var piece: FlightPiece = Game.world.runner.get(&"piece")
		if piece == null or "landed" in kite.call(&"flags"):
			return super(kite, delta)
		# From Pim the way in lies behind the hill. He flies to the deck he sees, past the hill, and goes round over the bay.
		if facts.step == "home" and not _seen_home:
			var deck: Vector3 = facts.decks["halfloaf.harbour"]["at"]
			_seen_home = Vector2(deck.x - kite.position.x, deck.z - kite.position.z).length() < 130.0
			return _eyes(kite, Steering.ask(kite, Steering.toward(kite, Vector3(deck.x, maxf(deck.y + 45.0, kite.position.y), deck.z))), delta)
		if facts.step == "home":
			return _eyes(kite, super(kite, delta), delta)
		if facts.step == "slippers":
			return _eyes(kite, Steering.ask(kite, _land(kite, facts.decks[piece.step["on"]])), delta)
		var asked: KiteInput
		if piece.step["piece"] == "chase" and not piece.step["crates"].is_empty() and _who != "races":
			asked = super(kite, delta)
		else:
			_side += _chance.randf_range(-1.0, 1.0) * _wide * delta * 2.0
			_side = clampf(_side, -_wide, _wide)
			var thief: Node3D = facts.kites.get("fergus")
			var at: Vector3 = thief.position if thief != null else facts.map.place("halfloaf.pim") + Vector3(-60, 60, 250)
			_seen.append(at)
			while _seen.size() > int(_late * 60.0) + 1:
				_seen.pop_front()
			var wish := Steering.toward(kite, _seen[0] + Vector3(_side, 4.0 + _side * 0.2, _side))
			if _who == "dawdles" and float(kite.get(&"speed")) > 24.0:
				wish.z = 0.8
			asked = Steering.ask(kite, wish)
		return _eyes(kite, asked, delta)

	## Once near the turning point he goes for the deck, as Goose.Rough does. Else he circles a point in the air until he sinks.
	func _land(kite: Node3D, deck: Dictionary) -> Vector3:
		if deck["at"].distance_to(_deck) > 20.0:
			_deck = deck["at"]
			_final = false
			_past_gate = false
		var before: float = (deck["at"] - kite.position).dot(deck["way"])
		var gate := Steering.gate(deck)
		if Vector2(gate.x - kite.position.x, gate.z - kite.position.z).length() < 110.0:
			_past_gate = true
		elif before < 0.0:
			_past_gate = false
		if _past_gate and not _final and not Steering.lined_up(kite, deck):
			return Steering.toward(kite, deck["at"] - deck["way"] * maxf(before - 80.0, 60.0) + Vector3.UP * 45.0)
		return super(kite, deck)

	## People see rock in front of them. On the last stretch it is the deck they want.
	func _eyes(kite: Node3D, asked: KiteInput, delta: float) -> KiteInput:
		if _final:
			return asked
		_turning -= delta
		var ahead := Steering.heading(kite)
		if _turning <= 0.0 and _blocked(kite, ahead):
			_turning = 0.5
			_turn = -1.0 if _blocked(kite, ahead.rotated(Vector3.UP, -0.6)) else 1.0
		if _turning > 0.0:
			asked.steer = Vector2(_turn, maxf(asked.steer.y, 0.5))
		return asked

	func _blocked(kite: Node3D, way: Vector3) -> bool:
		var ray := PhysicsRayQueryParameters3D.create(kite.position, kite.position + way * 60.0, 1)
		return not kite.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
