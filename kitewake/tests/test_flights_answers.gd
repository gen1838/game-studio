extends RefCounted
## Flight 10b, Answers Home: three small decks on Doorstep, by several hands.

const Pilots := preload("res://tests/flights_pilots.gd")
const Goose := preload("res://tests/test_flights_goose.gd")


func test_answers_home(t: Check) -> void:
	for who: String in ["careful", "beginner", "clumsy"]:
		for order: Array in [["gran", "hob", "sten"], ["sten", "gran", "hob"]]:
			var how := await _fly(t, who, order, 1, 600.0, ["sten", "hob"])
			_tell("%s %s" % [who, order], how)
			t.ok(how["ended"], "%s lands everywhere" % who)
			t.equal((Game.progress["flags"].get("post_answered", []) as Array).size(), 3, "three answers written")
			for key: String in ["100", "110", "120", "130", "140", "150", "160"]:
				t.ok("a2_f10b_" + key in how["spoken"], "%s: %s is said" % [who, key])
			t.equal("a2_f10b_170" in how["spoken"], order[0] == "gran", "Hob shows the way out only if Sten is still to come")
			t.equal(how["facts"].bumps, 0, "%s touches nothing" % who)


## Sten first, straight to his deck past the foot of the mountain: nobody touches it. The clumsy may brush the harbour later.
func test_sten_first(t: Check) -> void:
	for who: String in ["careful", "beginner", "clumsy"]:
		for number: int in [2, 3, 4]:
			var how := await _fly(t, who, ["sten", "gran", "hob"], number, 600.0, ["sten", "hob"])
			_tell("sten first, %s %d" % [who, number], how)
			t.ok(how["ended"], "%s %d lands everywhere" % [who, number])
			var early: Array = how["where"].filter(func(knock: Array) -> bool: return who != "clumsy" or float(knock[2]) < 90.0)
			t.equal(early.size(), 0, "%s %d touches nothing" % [who, number])


## Whoever sent no letters has only Gran.
func test_no_letters_sent(t: Check) -> void:
	var how := await _fly(t, "careful", ["gran"], 1, 300.0, [])
	_tell("only gran", how)
	t.ok(how["ended"], "only Gran, then home")
	t.ok("a2_f10b_130" not in how["spoken"] and "a2_f10b_160" not in how["spoken"], "nobody else speaks")


func _fly(t: Check, who: String, order: Array, number: int, most: float, sent: Array) -> Dictionary:
	Pilots.sent = sent
	var how := await Pilots.fly(t, "answers_home", func(_map: LaneMap, _step: int) -> Object: return Postman.new(who, order, number), most)
	Pilots.sent = []
	return how


func _tell(who: String, how: Dictionary) -> void:
	print("FLOWN Answers Home, %s: %.0f s, ended %s, steps at %s, missed decks %d, falls %d, knocks %d, stalls %d, where %s, visited %s, spoken %s" % [who, how["seconds"], how["ended"],
			how["steps"], how["facts"].overshot, how["falls"], how["facts"].bumps, how["facts"].stalls, how["where"], how["facts"].visited,
			how["spoken"].map(func(key: String) -> String: return key.trim_prefix("a2_f10b_"))])


func hands() -> Object:
	return Postman.new("careful", ["gran", "hob", "sten"], 1)


## Listens to Hob and leaves him straight out. Lands with an error that grows with his clumsiness: aims beside the middle and too high or low, and sees himself late.
class Postman:
	extends Goose.Catcher
	var _order: Array = []
	var _size := 0.0
	var _aside := 0.0
	var _above := 0.0
	var _change := 0.0
	var _late: Array[KiteInput] = []
	var _delay := 0
	var _aim := ""
	var _stood := 0.0
	var _out := 0.0
	var _climbs := false
	var _seen_sten := false

	func _init(who: String, order: Array, number: int) -> void:
		super(number * 41 + who.length())
		_order = order
		_size = {"careful": 1.5, "beginner": 3.5, "clumsy": 5.5}[who]
		_delay = {"careful": 6, "beginner": 12, "clumsy": 18}[who]

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		_change -= delta
		if _change <= 0.0:
			_change = 2.0
			_aside = _chance.randf_range(-_size, _size)
			_above = _chance.randf_range(-_size, _size) * 0.4
		if "landed" in kite.call(&"flags"):
			_stood += delta
			var up := KiteInput.new()
			# He leaves every small deck again, also the last one, where the step may already have changed under him.
			var at_home: bool = kite.position.distance_to(facts.decks["doorstep.harbour"]["at"]) < 40.0
			up.steer.y = 1.0 if _stood > 11.0 and not at_home else 0.0
			_final = false
			return up
		_stood = 0.0
		# Hob's words: straight out first.
		if _aim == "hob" and "hob" in facts.visited and _out < 3.0:
			_out += delta
			return KiteInput.new()
		var door := "harbour"
		if facts.step == "doors":
			for id: String in _order:
				if id not in facts.visited:
					door = id
					break
		if door != _aim:
			_aim = door
			_final = false
		var deck: Dictionary = facts.decks["doorstep." + door].duplicate()
		# Too low for that door: first up where the seeds rise, as the arrow says.
		if not _final and kite.position.y < deck["at"].y + (45.0 if _climbs else 10.0):
			_climbs = true
			return Steering.ask(kite, Steering.circle(kite, Vector3(30.0, kite.position.y, 200.0), 40.0))
		_climbs = false
		# Coming from the south-east, Sten's way in lies behind the mountain. Whoever sees his deck flies straight to it,
		# past the mountain's foot, and goes round there. (The arrow leads to the door he points at: from the start, Hob's.)
		if door == "sten" and "hob" not in facts.visited and not _seen_sten:
			var to: Vector3 = deck["at"]
			_seen_sten = Vector2(to.x - kite.position.x, to.z - kite.position.z).length() < 130.0
			to.y = maxf(to.y + 45.0, kite.position.y)
			return _eyes(kite, Steering.ask(kite, Steering.toward(kite, to)))
		# From Hob the arrow leads round the outside of The Gorge: he follows it, late and with his error, until it shows the deck.
		var shown: Vector3 = Game.world.runner.get(&"piece").target() if facts.step == "doors" else deck["at"]
		if door == "sten" and "hob" in facts.visited and not _final and shown.distance_to(deck["at"]) > 1.0:
			var led := _eyes(kite, Steering.ask(kite, Steering.toward(kite, shown + Vector3(_aside, _above, _aside) * 2.0)))
			_late.append(led)
			return _late.pop_front() if _late.size() > _delay else KiteInput.new()
		deck["at"] += (deck["way"] as Vector3).cross(Vector3.UP) * _aside + Vector3.UP * _above
		var asked := Steering.ask(kite, _land(kite, deck))
		if not _final:
			asked = _eyes(kite, asked)
		_late.append(asked)
		return _late.pop_front() if _late.size() > _delay else KiteInput.new()

	func _eyes(kite: Node3D, asked: KiteInput) -> KiteInput:
		var ahead := Steering.heading(kite)
		var space := kite.get_world_3d().direct_space_state
		# A whole mountain in the way is seen from afar, a house or a strut from near.
		var far := 220.0 if kite.position.distance_to(Vector3(-150.0, 200.0, 0.0)) > 170.0 else 70.0
		if not space.intersect_ray(PhysicsRayQueryParameters3D.create(kite.position, kite.position + ahead * far, 1)).is_empty():
			var left := space.intersect_ray(PhysicsRayQueryParameters3D.create(kite.position, kite.position + ahead.rotated(Vector3.UP, 0.8) * 90.0, 1)).is_empty()
			asked.steer = Vector2(-1.0 if left else 1.0, maxf(asked.steer.y, 0.3))
		return asked
