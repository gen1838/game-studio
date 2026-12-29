extends RefCounted
## Flight 16, a heavy bell and a guard: whoever keeps raiders in Vesna's sight gets through, whoever only flies on does not.

const Pilots := preload("res://tests/flights_pilots.gd")


## Whole flights: raiders kept in her sight, then whoever dives at her is shot at in passing. Two falls at most.
func test_kind_regards(t: Check) -> void:
	for number in 4 if OS.has_environment("KITEWAKE_LONG") else 2:
		var how := await _fly(t, "helps", number + 1, 600.0)
		_tell("shown to her, then helping %d" % (number + 1), how)
		t.ok(how["ended"], "home")
		t.ok(how["falls"] <= 2, "falls %d" % how["falls"])
		for key: String in ["100", "110", "130", "140", "210", "220", "230", "240", "270"]:
			t.ok("a2_f16_" + key in how["spoken"], "%s is said" % key)


## The first turn: whoever only flies on, with raiders behind him where she cannot see them, needs much longer or falls.
func test_only_flying_on(t: Check) -> void:
	var how := await _fly(t, "straight", 1, 240.0)
	_tell("only flying on", how)
	t.ok(how["steps"].size() < 4 or how["steps"][3] > 150.0, "past the second raider at least 20 s later than whoever shows them to her")


## The second: they go for her. Showing them to her is no answer any more; flying on is, and so is shooting at whoever is busy with her.
func test_they_go_for_her(t: Check) -> void:
	for who: String in ["straight", "slow", "helps", "shows"]:
		for number in 3 if OS.has_environment("KITEWAKE_LONG") else 1:
			var how := await _fly(t, who, number + 1, 120.0, "home")
			_tell("they go for her, %s %d" % [who, number + 1], how)
			t.equal(how["ended"], who != "shows", "%s: %s" % [who, "home in two minutes" if who != "shows" else "not in two minutes"])


func test_only_up(t: Check) -> void:
	var how := await _fly(t, "up", 1, 150.0)
	_tell("only up", how)
	t.ok(not how["where"].any(func(one: Array) -> bool: return one[0] == "cloud_sea"), "the bell pulls nobody into the cloud")


func test_a_fall_in_every_step(t: Check) -> void:
	for at: String in ["calm", "first", "between", "second", "home"]:
		var seen := {"for": 0.0, "fell": false, "back": "", "ghosts": []}
		var watch := func() -> void:
			if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
				return
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			if facts.step == at and not seen["fell"]:
				seen["for"] += 1.0 / 60.0
				if seen["for"] > 2.0:
					seen["fell"] = true
					(Game.world.player as Kite).lose_hull(1000.0, "rock")
			elif seen["fell"] and seen["back"] == "" and not (Game.world.player as Kite).fallen:
				seen["back"] = facts.step
				seen["ghosts"] = facts.kites.keys().filter(func(id: String) -> bool: return facts.bout.hull(id) <= 0.0)
		var how := await _fly(t, "helps", 1, 600.0, "", watch)
		_tell("falling in %s, back in %s" % [at, seen["back"]], how)
		t.ok(seen["fell"] and seen["back"] != "", "falls in %s" % at)
		t.equal(seen["ghosts"], [], "nobody who had fallen is back")
		t.ok(how["ended"], "after a fall in %s the flight can still be won" % at)


## For the pictures.
func hands() -> Object:
	return Laden.new("helps", 1)


func _fly(t: Check, who: String, number: int, most: float, from := "", watch := Callable()) -> Dictionary:
	return await Pilots.fly(t, "unfinished/kind_regards", func(_map: LaneMap, _step: int) -> Object: return Laden.new(who, number), most, 1000, watch, from)


func _tell(who: String, how: Dictionary) -> void:
	var facts: FlightFacts = how["facts"]
	print("FLOWN Kind Regards, %s: %.0f s, ended %s, steps at %s, falls %d %s, her hull %.2f, fallen %s, struck %s, spoken %s" % [who, how["seconds"], how["ended"], how["steps"], how["falls"],
			how["where"].filter(func(one: Array) -> bool: return one[0] != "hull"), facts.bout.hull("vesna"), facts.bout.fallen, facts.bout.struck, how["spoken"].map(func(key: String) -> String: return key.right(3))])


## The kite itself knows the weight of the bell. He never slips.
## "straight" only flies on, "slow" circles once before that. "shows" turns towards whoever attacks, so that he comes before Vesna's nose. "helps" does the same and also shoots.
class Laden:
	extends RefCounted
	var _who := ""
	var _chance := RandomNumberGenerator.new()
	var _final := false
	var _off := Vector3.ZERO
	var _new_off := 0.0

	func _init(who: String, number: int) -> void:
		_who = who
		_chance.seed = number * 77

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		_new_off -= delta
		if _new_off <= 0.0:
			_new_off = 1.5
			_off = Vector3(_chance.randf_range(-6, 6), _chance.randf_range(-5, 5), _chance.randf_range(-6, 6))
		if _who == "up":
			var asked := KiteInput.new()
			asked.steer = Vector2(0.0, 1.0)
			return asked
		var raider := _nearest(facts, kite)
		if raider != null and facts.step == "home" and _who == "helps" and facts.in_step < 45.0:
			# Flies on slowly beside her, turns only to somebody who is busy with her and comes into view, and shoots.
			var best := Vector3.INF
			for id: String in facts.kites:
				var he: Node3D = facts.kites[id]
				if not id.begins_with("raider") or not is_instance_valid(he) or id in facts.bout.fallen or not he.call(&"is_open"):
					continue
				var gap := he.position.distance_to(kite.position)
				var lead := he.position + Steering.heading(he) * float(he.get(&"speed")) * gap / 177.0 + _off * 0.5
				if gap < 220.0 and rad_to_deg(Steering.heading(kite).angle_to(lead - kite.position)) < 80.0 and (not best.is_finite() or gap < best.distance_to(kite.position)):
					best = lead
			if best.is_finite():
				var ask := Steering.ask(kite, Steering.toward(kite, best))
				ask.fire = rad_to_deg(Steering.heading(kite).angle_to(best - kite.position)) < 4.0
				return ask
			var there: Vector3 = facts.decks["halfloaf.harbour"]["at"]
			var up := Vector3(there.x, 235.0, there.z)
			return Steering.ask(kite, Steering.toward(kite, up) if up.distance_to(kite.position) > 350.0 else Steering.circle(kite, up, 250.0))
		if raider != null and _who != "straight" and (facts.step != "home" or _who == "shows"):
			var far := raider.position.distance_to(kite.position)
			var at := raider.position + (-raider.basis.z) * float(raider.get(&"speed")) * far / 190.0
			var asked := Steering.ask(kite, Steering.toward(kite, at + _off))
			var off := rad_to_deg(Steering.heading(kite).angle_to(at - kite.position))
			asked.fire = _who == "helps" and off < 6.0 and far < 190.0
			if kite.position.y < 130.0:
				asked.steer.y = 0.8
			return asked
		var deck: Dictionary = facts.decks["halfloaf.harbour"]
		if facts.step == "home" and _who == "slow" and facts.in_step < 14.0:
			return Steering.ask(kite, Steering.circle(kite, kite.position + kite.basis.x * 60.0, 60.0))
		if facts.step == "home":
			if not _final and Steering.lined_up(kite, deck):
				_final = true
			elif _final and (deck["at"] - kite.position).dot(deck["way"]) < -deck["length"] * 0.5:
				_final = false
			return Steering.ask(kite, Steering.land(kite, deck) if _final else Steering.toward(kite, Steering.gate(deck)))
		var over := Vector3(deck["at"].x, 240.0, deck["at"].z)
		return Steering.ask(kite, Steering.toward(kite, over) if over.distance_to(kite.position) > 300.0 else Steering.circle(kite, over, 220.0))

	func _nearest(facts: FlightFacts, from: Node3D) -> Node3D:
		var best: Node3D = null
		for id: String in facts.kites:
			var kite: Node3D = facts.kites[id]
			if id.begins_with("raider") and is_instance_valid(kite) and id not in facts.bout.fallen \
					and (best == null or kite.position.distance_to(from.position) < best.position.distance_to(from.position)):
				best = kite
		return best

