extends RefCounted
## Flight 19: a letter for Inga, then charcoal for the furnace, whose puffs of hot air carry the player up again.

const Pilots := preload("res://tests/flights_pilots.gd")
const FLIGHT := "unfinished/furnace_breath"
const DECK := "ladle.inga"


func test_ingas_deck(t: Check) -> void:
	for who: String in ["expert", "beginner", "clumsy"]:
		var good := 0
		for number in _tries():
			var seen := {"stops": INF, "beside": INF}
			var watch := func() -> void:
				if Game.world == null or Game.world.runner == null or Game.world.player == null:
					return
				var facts: FlightFacts = Game.world.runner.get(&"facts")
				var kite: Node3D = Game.world.player
				if facts != null and facts.step == "inga" and "landed" in kite.call(&"flags"):
					var deck: Dictionary = facts.decks[DECK]
					var from: Vector3 = kite.position - deck["at"]
					seen["stops"] = from.dot(deck["way"])
					seen["beside"] = from.dot(deck["way"].cross(Vector3.UP))
			var pilot := Caller.new(who, number + 1)
			var how := await Pilots.fly(t, FLIGHT, func(_map: LaneMap, _step: int) -> Object: return pilot, 180.0, 2, watch)
			Pilots.tell("FLOWN Inga, %s %d:%.0f s, steps at %s, stops %.0f m past the middle (the end is at 20), %.0f m beside it (the edge is at 8), falls %d %s, spoken %s" % [who, number + 1,
					how["seconds"], how["steps"], seen["stops"], seen["beside"], how["falls"], how["where"], how["spoken"]])
			good += int(is_finite(seen["stops"]) and how["falls"] == 0 and how["steps"].size() >= 2)
		t.ok(good >= _tries() - int(who == "clumsy" and _tries() > 1), "%s: lands at Inga's and gets away without a fall, %d of %d" % [who, good, _tries()])


## Whoever does not want to land flies past, and the flight goes on.
func test_flies_past(t: Check) -> void:
	var pilot := Caller.new("past", 1)
	var how := await Pilots.fly(t, FLIGHT, func(_map: LaneMap, _step: int) -> Object: return pilot, 180.0, 2)
	Pilots.tell("FLOWN Inga, flies past:%.0f s, steps at %s, falls %d %s" % [how["seconds"], how["steps"], how["falls"], how["where"]])
	t.ok(how["steps"].size() >= 2 and how["falls"] == 0, "past Inga's deck and on")
	t.ok("a2_f19_220" not in how["spoken"], "Inga says nothing to somebody who is not there")


## Whole flights. Two sacks at once is the natural way for experts, one at a time for the rest here.
func test_furnace_expert(t: Check) -> void:
	await _whole(t, "expert")


func test_furnace_beginner(t: Check) -> void:
	await _whole(t, "beginner")


func test_furnace_clumsy(t: Check) -> void:
	await _whole(t, "clumsy")


func _whole(t: Check, who: String) -> void:
	var good := 0
	for number in _tries():
		var how := await _fly(t, Stoker.new(who, number + 1, who == "expert"), 420.0)
		_tell("%s %d" % [who, number + 1], how)
		good += int(how["ended"])
		if how["ended"]:
			for key: String in ["100", "110", "150", "190", "200", "220", "230", "240"]:
				t.ok("a2_f19_" + key in how["spoken"], "%s: %s is said" % [who, key])
	t.ok(good >= _tries() - int(who == "clumsy" and _tries() > 1), "%s: home %d of %d" % [who, good, _tries()])


## Is it a choice? The same hands with both sacks in one trip and with one at a time, always five flights each. Only measured, the
## designer judges: beginners' medians less than about 15% apart, or one trip quicker but riskier for clumsy hands.
func test_trips_expert_both(t: Check) -> void:
	await _trips(t, "expert", true)


func test_trips_expert_single(t: Check) -> void:
	await _trips(t, "expert", false)


func test_trips_beginner_both(t: Check) -> void:
	await _trips(t, "beginner", true)


func test_trips_beginner_single(t: Check) -> void:
	await _trips(t, "beginner", false)


func test_trips_clumsy_both(t: Check) -> void:
	await _trips(t, "clumsy", true)


func test_trips_clumsy_single(t: Check) -> void:
	await _trips(t, "clumsy", false)


func _trips(t: Check, who: String, both: bool) -> void:
	var called := "%s, %s" % [who, "both in one trip" if both else "one at a time"]
	var times: Array[float] = []
	var falls := 0
	var too_high := 0
	var missed_deck := 0
	var home := 0
	for number in 5:
		# Passes over the furnace with a sack on the line that were too high to deliver.
		var seen := {"over": false, "missed": 0}
		var watch := func() -> void:
			if Game.world == null or Game.world.runner == null or Game.world.player == null:
				return
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			if facts == null:
				return
			var from: Vector3 = Game.world.player.position - facts.map.place("furnace")
			var carries: bool = facts.loads.values().any(func(load: Dictionary) -> bool: return load["hooked"])
			var is_over: bool = facts.step == "rest" and carries and Vector2(from.x, from.z).length() <= 40.0
			if seen["over"] and not is_over and carries:
				seen["missed"] += 1
			seen["over"] = is_over
		var how := await _fly(t, Stoker.new(who, number + 1, both), 420.0, "rest", 1000, watch)
		_tell("%s %d" % [called, number + 1], how)
		if not how["steps"].is_empty():
			times.append(how["steps"][0])
		falls += how["falls"]
		too_high += seen["missed"]
		missed_deck += how["facts"].overshot
		home += int(how["ended"])
	times.sort()
	Pilots.tell("TRIPS %s: all delivered %d of 5, median %s s, all %s; falls %d, passes over the furnace too high %d, harbour deck missed %d, home %d of 5" % [called,
			times.size(), times[times.size() / 2] if times.size() == 5 else "none", times, falls, too_high, missed_deck, home])
	t.equal(times.size(), 5, "%s: all delivered" % called)


## The beat really quickens, and a fall with one sack delivered does not cost it.
func test_beat_and_fall(t: Check) -> void:
	var seen := {"beats": [], "fell": false, "back": []}
	var watch := func() -> void:
		if Game.world == null or Game.world.runner == null or Game.world.player == null:
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		if facts == null:
			return
		var every: float = facts.map.puff("breath").every
		if seen["beats"].is_empty() or not is_equal_approx(seen["beats"].back(), every):
			seen["beats"].append(every)
		var delivered: int = ["sack_b", "sack_c"].filter(func(id: String) -> bool: return id in facts.visited).size()
		if facts.step == "rest" and delivered == 1 and facts.in_step > 1.0 and not seen["fell"]:
			seen["fell"] = true
			(Game.world.player as Kite).lose_hull(1000.0, "rock")
		elif seen["fell"] and seen["back"].is_empty() and facts.step == "rest" and facts.falls == 1 and facts.in_step > 0.5:
			seen["back"] = [delivered, every, facts.loads.values().filter(func(load: Dictionary) -> bool: return load["hooked"]).size()]
	var how := await _fly(t, Stoker.new("beginner", 1, false), 420.0, "", 1000, watch)
	_tell("falls after the second sack", how)
	Pilots.tell("BEATS %s, back after the fall with [delivered, beat, on the line] %s" % [seen["beats"], seen["back"]])
	t.ok(seen["beats"].size() >= 3 and is_equal_approx(seen["beats"][0], 6.0) and 4.8 in seen["beats"] and 3.8 in seen["beats"], "6, 4.8 and 3.8 s")
	t.equal(seen["back"], [1, 3.8, 0], "after the fall one sack is still delivered, the beat is still quick, the line is empty")
	t.ok(how["ended"], "and the flight can be won")


func test_nobody_flies(t: Check) -> void:
	var how := await _fly(t, Pilots.Idle.new(), 60.0)
	_tell("never touches the stick", how)
	t.ok(not how["ended"], "it is not won by itself")


func _fly(t: Check, pilot: Object, most: float, from := "", stop_at := 1000, watch := Callable()) -> Dictionary:
	return await Pilots.fly(t, FLIGHT, func(_map: LaneMap, _step: int) -> Object: return pilot, most, stop_at, watch, from)


func _tell(who: String, how: Dictionary) -> void:
	Pilots.tell("FLOWN Furnace, %s:%.0f s, ended %s, steps at %s, falls %d %s, spoken %s" % [who, how["seconds"], how["ended"], how["steps"], how["falls"], how["where"],
			how["spoken"].map(func(key: String) -> String: return key.get_slice("_", key.get_slice_count("_") - 1))])


func _tries() -> int:
	return 5 if OS.has_environment("KITEWAKE_LONG") else 1


## Hands: an expert's are true, a beginner's are off by up to 8 m, a clumsy one's by 16, anew every 1.3 s.
class Hands:
	extends RefCounted
	var who := ""
	var chance := RandomNumberGenerator.new()
	var _off := Vector3.ZERO
	var _new_off := 0.0
	var _final := ""

	func _init(called: String, number: int) -> void:
		who = called
		chance.seed = number * 53

	func off(delta: float) -> Vector3:
		_new_off -= delta
		if _new_off <= 0.0:
			_new_off = 1.3
			var wide: float = {"clumsy": 16.0, "beginner": 8.0}.get(who, 1.0)
			_off = Vector3(chance.randf_range(-wide, wide), chance.randf_range(-wide, wide) * 0.5, chance.randf_range(-wide, wide))
		return _off

	func facts() -> FlightFacts:
		return Game.world.runner.get(&"facts")

	func away_from(kite: Node3D, at: Vector3) -> float:
		return kite.position.distance_to(at)

	func land(kite: Node3D, deck_name: String) -> KiteInput:
		if "landed" in kite.call(&"flags"):
			return KiteInput.new()
		var deck: Dictionary = facts().decks[deck_name]
		if _final != deck_name and Steering.lined_up(kite, deck):
			_final = deck_name
		elif _final == deck_name and (deck["at"] - kite.position).dot(deck["way"]) < -deck["length"] * 0.5:
			_final = ""
		return Steering.ask(kite, Steering.land(kite, deck) if _final == deck_name else rock(kite, Steering.toward(kite, Steering.gate(deck))))

	## People see rock.
	func rock(kite: Node3D, wish: Vector3) -> Vector3:
		var ray := PhysicsRayQueryParameters3D.create(kite.position, kite.position + Steering.heading(kite) * 80.0, 1)
		if not kite.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			wish.y = 25.0
			var right := PhysicsRayQueryParameters3D.create(kite.position, kite.position + Steering.heading(kite).rotated(Vector3.UP, -0.7) * 80.0, 1)
			wish.x = 1.0 if kite.get_world_3d().direct_space_state.intersect_ray(right).is_empty() else -1.0
		return wish


## Lands at Inga's, stands until the step is over, leaves nose up and circles up in the warm air outside. "past" does not land.
class Caller:
	extends Hands
	var _leaving := 0.0

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts := facts()
		if "landed" in kite.call(&"flags"):
			var up := KiteInput.new()
			if facts.step == "up":
				up.steer = Vector2(0.0, 1.0)
				_leaving = 3.0
			return up
		_leaving -= delta
		if _leaving > 0.0:
			return Steering.ask(kite, rock(kite, Vector3(0.0, 4.0, 0.0)))
		var hands := off(delta)
		if facts.step == "inga" and who != "past":
			var asked := land(kite, DECK)
			asked.steer += Vector2(hands.x, hands.y) * 0.01
			return asked
		if facts.step == "inga":
			return Steering.ask(kite, rock(kite, Steering.toward(kite, Vector3(990.0, 262.0, 1545.0) + hands)))
		var warm := Vector3(990.0, kite.position.y, 1545.0)
		return Steering.ask(kite, rock(kite, Steering.toward(kite, warm + Vector3.UP * 20.0) if away_from(kite, warm) > 110.0 else Steering.circle(kite, warm + hands * 0.5, 38.0)))


## The whole flight. `both`: takes the last two sacks in one trip, else one at a time.
class Stoker:
	extends Caller
	const FURNACE := Vector3(1036.0, 190.0, 1144.0)
	var _both := false
	var _rises := false

	func _init(called: String, number: int, both: bool) -> void:
		super(called, number)
		_both = both

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts := facts()
		if facts.step in ["inga", "up"] or "landed" in kite.call(&"flags") or _leaving > 0.0:
			return super(kite, delta)
		var hands := off(delta)
		match facts.step:
			"first", "rest":
				return Steering.ask(kite, rock(kite, _fetch(kite, facts, hands)))
		return _land_in_bowl(kite, facts)

	func _fetch(kite: Node3D, facts: FlightFacts, hands: Vector3) -> Vector3:
		var hanging := 0
		var next := Vector3.INF
		for id: String in facts.loads:
			var load: Dictionary = facts.loads[id]
			hanging += int(load["hooked"])
			if not load["hooked"] and (not next.is_finite() or away_from(kite, load["at"]) < away_from(kite, next)):
				next = load["at"]
		if next.is_finite():
			# Over it, not at it: it hangs only 10 m above the hill.
			next += Vector3.UP * 11.0
		if hanging > 0 and not (_both and next.is_finite() and kite.position.y > next.y - 30.0):
			_rises = false
			var over := Vector3(FURNACE.x, 203.0, FURNACE.z)
			var flat := Vector2(over.x - kite.position.x, over.z - kite.position.z).length()
			# Too steep: once round while sinking.
			if kite.position.y - over.y > flat * 0.7 + 15.0:
				var wish := Steering.circle(kite, over, 75.0)
				wish.y = -12.0
				return wish
			return Steering.toward(kite, over + hands * 0.5)
		if not next.is_finite():
			return Steering.circle(kite, FURNACE, 42.0)
		# Up in the puffs until he is over the sacks, then there.
		_rises = next.y - kite.position.y > (-12.0 if _rises else 12.0)
		if _rises:
			var middle := Vector3(FURNACE.x, kite.position.y, FURNACE.z)
			return Steering.toward(kite, middle + Vector3.UP * 12.0) if away_from(kite, middle) > 120.0 else Steering.circle(kite, middle + hands * 0.4, 36.0)
		return Steering.toward(kite, next + hands * 0.6)

	## Over the deck, past it, round and back, down only inside the ring (as in flight 22).
	func _land_in_bowl(kite: Node3D, facts: FlightFacts) -> KiteInput:
		var deck: Dictionary = facts.decks["ladle.harbour"]
		var past: Vector3 = deck["at"] - deck["way"] * 135.0 + Vector3.UP * 45.0
		if _final == "" and kite.position.distance_to(past) < 45.0:
			_final = "down"
		elif _final == "down" and (deck["at"] - kite.position).dot(deck["way"]) < -25.0:
			_final = ""
		var from_middle := Vector2(kite.position.x - deck["at"].x, kite.position.z - deck["at"].z).length()
		if _final == "" and from_middle > 165.0 and kite.position.y > 240.0:
			return Steering.ask(kite, rock(kite, Steering.toward(kite, Vector3(past.x, 300.0, past.z))))
		return Steering.ask(kite, Steering.land(kite, deck) if _final == "down" else rock(kite, Steering.toward(kite, past)))
