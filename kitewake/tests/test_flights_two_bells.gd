extends RefCounted
## Flight 10, Two Bells: from the start to the landing by several ears, and the second turn.

const Pilots := preload("res://tests/flights_pilots.gd")
const Goose := preload("res://tests/test_flights_goose.gd")
const NEEDED := ["a2_f10_100", "a2_f10_180", "a2_f10_190", "a2_f10_200", "a2_f10_210"]


func test_two_bells(t: Check) -> void:
	for number in 3:
		var how := await _fly(t, "compares", number + 1)
		_tell("compares %d" % (number + 1), how)
		t.ok(how["ended"], "compares %d lands" % (number + 1))
		for key: String in NEEDED:
			t.ok(key in how["spoken"], "compares %d: %s is said" % [number + 1, key])


## The second turn: whoever goes at once, as at the near pairs, needs 20 s longer.
func test_going_at_once_costs_time(t: Check) -> void:
	var took: Dictionary = {"compares": [], "goes": []}
	for who: String in took:
		for number in 3:
			var how := await _fly(t, who, number + 4, 200.0, 2, "pair_3")
			_tell("the far pairs, %s %d" % [who, number + 4], how)
			took[who].append(how["steps"][1] if how["steps"].size() > 1 else 200.0)
		took[who].sort()
	print("FLOWN Two Bells, far pairs: %s" % took)
	t.ok(took["goes"][1] > took["compares"][1] + 20.0, "going at once costs 20 s")


## Weaker ears: they hear up to 15 or 25 degrees wrong and act later. They may guess wrong, but are never stuck.
func test_weaker_ears(t: Check) -> void:
	for who: String in ["beginner", "clumsy"]:
		for number in 2:
			var how := await _fly(t, who, number + 1)
			_tell("%s %d" % [who, number + 1], how)
			t.ok(how["ended"], "%s %d lands" % [who, number + 1])


## Whoever falls begins the same pair again and can still win.
func test_a_fall_in_every_step(t: Check) -> void:
	for at: String in ["pair_1", "pair_2", "pair_3", "pair_4", "arne", "home"]:
		var seen := {"for": 0.0, "fell": false, "back": ""}
		var watch := func() -> void:
			if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
				return
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			if facts.step == at and not seen["fell"]:
				seen["for"] += 1.0 / 60.0
				if seen["for"] > 3.0:
					seen["fell"] = true
					facts.player.position.y = -30.0
			elif seen["fell"] and seen["back"] == "" and facts.player.position.y > 60.0:
				seen["back"] = facts.step
		var how := await _fly(t, "compares", 1, 420.0, 1000, "", watch)
		_tell("falling in %s, back in %s" % [at, seen["back"]], how)
		t.ok(seen["fell"] and how["falls"] == 1, "falls once in %s" % at)
		t.equal(seen["back"], at, "begins the step again")
		t.ok(how["ended"], "after a fall in %s the flight can still be won" % at)


func _fly(t: Check, who: String, number: int, most := 420.0, stop_at := 1000, from := "", watch := Callable()) -> Dictionary:
	var way: Array = []
	var both := func() -> void:
		if watch.is_valid():
			watch.call()
		if Game.phase == Game.FLYING and Game.world != null and Game.world.runner != null and Engine.get_physics_frames() % 60 == 0 and way.size() < 90:
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			if facts.step in ["arne", "home"] and facts.player.position.distance_to(facts.decks["ladle.arne"]["at"]) < 450.0:
				way.append("%s%s" % [Vector3i(facts.player.position), "v" if "landed" in facts.player.call(&"flags") else ""])
	var how := await Pilots.fly(t, "unfinished/two_bells", func(_map: LaneMap, _step: int) -> Object: return Ears.new(who, number), most, stop_at, both, from)
	print("NOTE %s %d near Arne's deck, every second: %s" % [who, number, " ".join(way)])
	return how


func _tell(who: String, how: Dictionary) -> void:
	print("FLOWN Two Bells, %s: %.0f s, ended %s, steps at %s, wrong %d, falls %d, knocks %d, stalls %d, where %s, spoken %s" % [who, how["seconds"], how["ended"],
			how["steps"].map(func(at: float) -> float: return snappedf(at, 0.1)), how["facts"].wrong_bells, how["falls"], how["facts"].bumps, how["facts"].stalls, how["where"],
			how["spoken"].map(func(key: String) -> String: return key.trim_prefix("a2_f10_"))])


func hands() -> Object:
	return Ears.new("compares", 1)


## Rings every 3 s in cloud and hears where from, up to 6 degrees wrong. "compares": if both sound whole, he rings again
## and takes the one that stayed. "goes": takes the nearer one at once.
class Ears:
	extends Goose.Catcher
	var _who := ""
	var _wrong := 6.0
	var _every := 3.0
	var _heard: Dictionary = {}
	var _in_step := ""
	var _to := Vector3.INF
	var _ring_in := 1.0
	var _turning := 0.0
	var _side := 0.0
	var _down: Pilots.ByEar = null

	func _init(who: String, number: int) -> void:
		super(number * 17)
		_who = who
		_wrong = {"beginner": 15.0, "clumsy": 25.0}.get(who, 6.0)
		_every = {"beginner": 4.0, "clumsy": 5.0}.get(who, 3.0)
		Events.bell_answered.connect(_on_answer)

	func _on_answer(bell: Node3D, at: Vector3, cracked: bool) -> void:
		if bell is Kite or not is_instance_valid(Game.world) or Game.world.runner == null:
			return
		var id := str(bell.name)
		# An answer still on its way from the last pair: he knows that he has been there.
		var step: Dictionary = Game.world.runner.get(&"piece").step if Game.world.runner.get(&"piece") != null else {}
		if step.get("piece") == "choose" and id not in ["bell_" + str(step["true"]), "bell_" + str(step["false"])]:
			return
		var from := at - Game.world.player.position
		var one: Dictionary = _heard.get(id, {"moved": 0.0, "times": 0, "cracked": false})
		if one["times"] > 0:
			one["moved"] = maxf(one["moved"], at.distance_to(one["at"]) + _chance.randf_range(-20.0, 20.0))
		one["at"] = at
		one["seems"] = Game.world.player.position + from.rotated(Vector3.UP, deg_to_rad(_chance.randf_range(-_wrong, _wrong)))
		one["times"] += 1
		one["cracked"] = one["cracked"] or cracked
		_heard[id] = one

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var piece: FlightPiece = Game.world.runner.get(&"piece")
		if piece == null or "landed" in kite.call(&"flags"):
			return super(kite, delta)
		var wish := Vector3.ZERO
		_ring_in -= delta
		var rings := false
		if piece.step["piece"] == "choose":
			if _in_step != facts.step:
				_in_step = facts.step
				_heard.clear()
				_to = Vector3.INF
				_ring_in = minf(_ring_in, 0.5)
			if facts.seconds - facts.wrong_at < 0.1:
				for id: String in _heard:
					_heard[id]["cracked"] = _heard[id]["cracked"] or id.begins_with("bell_cracked")
			_decide(kite)
			wish = Steering.toward(kite, _to) if _to.is_finite() else _wait_here(kite)
			if _to.is_finite() and _to.distance_to(kite.position) > 60.0:
				wish.y = clampf(wish.y, -6.0, 3.0)
			if _ring_in <= 0.0 and not facts.bells.waiting():
				rings = true
				_ring_in = _every
		else:
			var sees := facts.step == "home"
			if sees:
				# Arne's deck looks at the harbour: straight down to it, and only who misses goes round, as in flight 5.
				var harbour: Dictionary = facts.decks["ladle.harbour"]
				if _down == null and (harbour["at"] - kite.position).dot(harbour["way"]) > -harbour["length"] * 0.4:
					return _later(Steering.ask(kite, Steering.land(kite, harbour, _aside())))
				if _down == null:
					_down = Pilots.ByEar.new(facts.map, "ladle.harbour", 1)
				_down._way = maxi(_down._way, 1)
				return _down.think(kite, delta)
			wish = _land(kite, facts.decks[piece.step["on"]])
		var asked := Steering.ask(kite, wish)
		if not _final:
			asked = _eyes(kite, asked, delta)
		asked.bell = rings
		return asked

	var _old: Array[KiteInput] = []
	var _off_by := INF

	## Weaker hands are late and not in the middle.
	func _later(asked: KiteInput) -> KiteInput:
		_old.append(asked)
		return _old.pop_front() if _old.size() > int({"beginner": 0.25, "clumsy": 0.45}.get(_who, 0.1) * 60.0) else KiteInput.new()

	func _aside() -> float:
		if is_inf(_off_by):
			_off_by = _chance.randf_range(-1.0, 1.0) * {"beginner": 5.0, "clumsy": 8.0}.get(_who, 2.0)
		return _off_by

	## Slowly and level towards what he has heard, until he knows.
	func _wait_here(kite: Node3D) -> Vector3:
		if _heard.is_empty():
			return Vector3(0.0, 0.0, 0.3 if float(kite.get(&"speed")) > 26.0 else 0.0)
		var middle := Vector3.ZERO
		for one: Dictionary in _heard.values():
			middle += one["seems"] / _heard.size()
		var wish := Steering.toward(kite, middle)
		wish.y = clampf(wish.y, -4.0, 3.0)
		wish.z = 0.5 if float(kite.get(&"speed")) > 26.0 else 0.0
		return wish

	func _decide(kite: Node3D) -> void:
		if _heard.size() < 2:
			return
		var whole := _heard.values().filter(func(one: Dictionary) -> bool: return not one["cracked"])
		if whole.size() == 2 and _who != "goes":
			if whole[0]["times"] < 2 or whole[1]["times"] < 2:
				return
			whole = [whole[0] if whole[0]["moved"] < whole[1]["moved"] else whole[1]]
		if whole.is_empty():
			return
		whole.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["at"].distance_to(kite.position) < b["at"].distance_to(kite.position))
		_to = whole[0]["seems"] if whole[0]["seems"].distance_to(kite.position) > 90.0 else whole[0]["at"]

	func _eyes(kite: Node3D, asked: KiteInput, delta: float) -> KiteInput:
		_turning -= delta
		var ahead := Steering.heading(kite)
		if _turning <= 0.0 and _blocked(kite, ahead):
			_turning = 0.7
			_side = -1.0 if _blocked(kite, ahead.rotated(Vector3.UP, -0.7)) else 1.0
		if _turning > 0.0:
			asked.steer = Vector2(_side, maxf(asked.steer.y, 0.5))
		return asked

	func _blocked(kite: Node3D, way: Vector3) -> bool:
		var ray := PhysicsRayQueryParameters3D.create(kite.position, kite.position + way * 60.0, 1)
		return not kite.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
