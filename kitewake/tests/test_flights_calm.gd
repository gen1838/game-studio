extends RefCounted
## The flights without an enemy: 18b, 22, 22b and 28. Everybody gets through them, in good time.

const Pilots := preload("res://tests/flights_pilots.gd")
const PEOPLE := ["expert", "beginner", "clumsy"]

var _bell_at := ""
var _answered: Array = []


# 22, Her Mother's Tune

func test_tune(t: Check) -> void:
	for who: String in PEOPLE:
		for number in _tries():
			var how := await _fly(t, "unfinished/her_mothers_tune", Bells.new(who, number + 1), 420.0)
			_tell("Tune, %s %d" % [who, number + 1], how)
			t.ok(how["ended"], "tune, %s: ends" % who)
			t.ok("a2_f22_130" in how["spoken"] and "a2_f22_140" in how["spoken"], "tune, %s: both lines after the first run" % who)
			t.equal(how["spoken"].filter(func(key: String) -> bool: return key.begins_with("a2_f22_")).back(), "a2_f22_140", "nobody speaks after \"Do that again.\"")


## Whoever plays it badly is told so, and gets home all the same.
func test_tune_out_of_time(t: Check) -> void:
	for who: String in ["dawdler", "hurrier"]:
		var notes: Array[String] = []
		var last := [-INF]
		var watch := func() -> void:
			var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
			if facts != null and facts.note_at != last[0] and is_finite(facts.note_at):
				last[0] = facts.note_at
				var piece: Object = Game.world.runner.get(&"piece")
				if piece != null and &"lateness" in piece:
					notes.append("%.1f at %.0f m/s" % [piece.get(&"lateness"), facts.player.get(&"speed")])
		var how := await _fly(t, "unfinished/her_mothers_tune", Bells.new(who, 1), 420.0, [], watch)
		_tell("Tune, %s" % who, how)
		Pilots.tell("NOTES %s, seconds late: %s" % [who, "; ".join(notes)])
		t.ok(how["ended"], "tune, %s: ends" % who)
		var line := "a2_f22_120" if who == "dawdler" else "a2_f22_110"
		t.ok(line in how["spoken"], "%s hears %s" % [who, line])


# 22b, The Last Answers

func test_answers(t: Check) -> void:
	for who: String in PEOPLE:
		for number in _tries():
			var how := await _measured(t, "unfinished/last_answers", Doors.new(who, number + 1, ["nell", "bea", "ada"]), 420.0, "Answers, %s %d" % [who, number + 1])
			t.ok(how["ended"], "answers, %s: ends" % who)
			t.equal((how["flags"].get("post_answered", []) as Array).size(), 3, "answers, %s: three doors are written down" % who)
			for key: String in ["100", "110", "120", "130", "140", "150", "160"]:
				t.ok("a2_f22b_" + key in how["spoken"], "%s: %s is said" % [who, key])


# 24, Seven Doors

const SEVEN := ["gran", "bea", "hob", "nell", "sten", "ada", "pasco"]

## One test each: together they are longer than a run may take.
func test_seven_expert(t: Check) -> void:
	await _seven(t, "expert")


func test_seven_beginner(t: Check) -> void:
	await _seven(t, "beginner")


func test_seven_clumsy(t: Check) -> void:
	await _seven(t, "clumsy")


func _seven(t: Check, who: String) -> void:
	# Two each: once from the lowest door up, once from the highest down.
	for number in 2:
		var pilot := Doors.new(who, number + 1, SEVEN)
		pilot.stay = 30.0
		_answered = ["gran", "bea", "hob", "nell", "sten", "ada"]
		var how := await _measured(t, "unfinished/seven_doors", pilot, 600.0, "Seven, %s %d" % [who, number + 1])
		_answered = []
		t.ok(how["ended"], "seven doors, %s: ends" % who)
		t.equal(how["facts"].visited.size(), 7, "seven doors, %s: been everywhere" % who)
		for key: String in ["a2_f9_310", "a3_post_bea", "a3_post_hob", "a3_post_nell", "a3_post_sten", "a3_post_ada", "a3_f24_380"]:
			t.ok(key in how["spoken"], "%s: %s comes" % [who, key])


## Flies, and tells where on the decks he touches down and stops: metres past the middle, and metres beside it.
func _measured(t: Check, flight: String, pilot: Object, most: float, called: String) -> Dictionary:
	var marks: Array[String] = []
	var on_touch := func(kite: Node3D, speed: float) -> void:
		if kite == Game.world.player:
			marks.append("down %s at %.1f m/s" % [_on_deck(kite), speed])
	var was := [0.0]
	var on_tick := func() -> void:
		var kite: Node3D = Game.world.player if Game.world != null else null
		if kite == null or not "landed" in kite.call(&"flags"):
			was[0] = 0.0
			return
		var now: float = kite.get(&"speed")
		if was[0] > 0.0 and now <= 0.0:
			marks.append("stops %s" % _on_deck(kite))
		was[0] = now
	Events.landed.connect(on_touch)
	var how := await _fly(t, flight, pilot, most, ["nell", "bea", "ada"], on_tick)
	Events.landed.disconnect(on_touch)
	_tell(called, how)
	Pilots.tell("DECKS %s: missed %s times; %s" % [called, how["facts"].overshot, "; ".join(marks)])
	return how


func _on_deck(kite: Node3D) -> String:
	var facts: FlightFacts = Game.world.runner.get(&"facts")
	var nearest: Dictionary = {}
	var called := ""
	for id: String in facts.decks:
		if nearest.is_empty() or kite.position.distance_to(facts.decks[id]["at"]) < kite.position.distance_to(nearest["at"]):
			nearest = facts.decks[id]
			called = id
	var from: Vector3 = kite.position - nearest["at"]
	return "%s %.0f along %.0f beside" % [called.get_slice(".", 1), from.dot(nearest["way"]), from.dot((nearest["way"] as Vector3).cross(Vector3.UP))]


func test_one_answer(t: Check) -> void:
	var how := await _fly(t, "unfinished/last_answers", Doors.new("beginner", 3, ["ada"]), 200.0, ["ada"])
	_tell("Answers, one letter", how)
	t.ok(how["ended"], "with one letter it ends after one door")
	t.ok("a2_f22b_140" not in how["spoken"], "and nobody else speaks")


## A door is a checkpoint: a fall after the first one does not cost it.
func test_a_fall_after_a_door(t: Check) -> void:
	var seen := {"fell": false, "kept": false}
	var watch := func() -> void:
		if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var kite: Kite = Game.world.player
		if not seen["fell"] and facts.visited.size() == 1 and facts.door == "" and not kite.fallen:
			seen["fell"] = true
			kite.lose_hull(1000.0, "rock")
		elif seen["fell"] and facts.falls == 1 and facts.in_step > 1.0:
			seen["kept"] = seen["kept"] or facts.visited.size() >= 1
	var how := await _fly(t, "unfinished/last_answers", Doors.new("beginner", 1, ["nell", "bea", "ada"]), 420.0, ["nell", "bea", "ada"], watch)
	_tell("Answers, a fall", how)
	t.ok(seen["fell"] and seen["kept"] and how["ended"], "the first door still counts, and it ends")


# 18b, Show Jory Round

func test_jory(t: Check) -> void:
	for who: String in PEOPLE:
		for number in _tries():
			var how := await _fly(t, "show_jory_round", Guide.new(who, number + 1), 400.0)
			_tell("Jory, %s %d" % [who, number + 1], how)
			t.ok(how["ended"], "jory, %s: ends" % who)
			t.ok("any_astray_1" not in how["spoken"], "%s: nobody says \"wrong way\" on the right way" % who)
			for key: String in ["100", "110", "120", "130", "140", "150", "190", "200", "210", "220", "230", "240", "250", "260"]:
				t.ok("a2_f18b_" + key in how["spoken"], "%s: %s is said" % [who, key])


## Whoever hurries has to come back for him.
func test_hurry(t: Check) -> void:
	var how := await _fly(t, "show_jory_round", Guide.new("hurry", 1), 200.0)
	_tell("Jory, hurry", how)
	t.ok("a2_f18b_170" in how["spoken"], "he calls after you")


# 28, Spring

func test_spring(t: Check) -> void:
	for who: String in PEOPLE:
		for number in _tries():
			var how := await _fly(t, "unfinished/spring", Guide.new(who, number + 1, "jory"), 500.0)
			_tell("Spring, %s %d" % [who, number + 1], how)
			t.ok(how["ended"], "spring, %s: ends" % who)
			for key: String in ["100", "110", "120", "130", "180", "190", "200", "210", "240", "250", "260", "270"]:
				t.ok("a3_f28_" + key in how["spoken"], "%s: %s is said" % [who, key])


## Over Sunday it depends on where the bell went, in the question after an earlier flight.
func test_where_the_bell_went(t: Check) -> void:
	for place: String in ["doorstep", "sunday"]:
		_bell_at = place
		var how := await _fly(t, "unfinished/spring", Guide.new("beginner", 1, "jory"), 500.0)
		_bell_at = ""
		_tell("Spring, bell at %s" % place, how)
		for key: String in ["140", "150", "160", "170"]:
			t.equal("a3_f28_" + key in how["spoken"], (key in ["140", "150"]) == (place == "doorstep"), "bell at %s: %s" % [place, key])


func test_nobody_flies(t: Check) -> void:
	for flight: String in ["her_mothers_tune", "last_answers", "show_jory_round", "spring"]:
		var how := await _fly(t, "unfinished/" + flight, Pilots.Idle.new(), 60.0, ["nell"])
		_tell("%s, never touches the stick" % flight, how)
		t.ok(not how["ended"], "%s is not won by itself" % flight)


func _tries() -> int:
	return 5 if OS.has_environment("KITEWAKE_LONG") else 1


func _fly(t: Check, flight: String, pilot: Object, most: float, sent := [], watch := Callable()) -> Dictionary:
	var how := {}
	var start := func() -> void:
		if Game.world != null and Game.world.player != null and Game.progress["flags"].get("post_sent", []) != sent:
			Game.progress["flags"]["post_sent"] = sent
		if watch.is_valid():
			watch.call()
	how = await Pilots.fly(t, flight, func(_map: LaneMap, _step: int) -> Object:
		# The letters went out before this flight begins to ask for them.
		Game.progress["flags"]["post_sent"] = sent
		if not _answered.is_empty():
			Game.progress["flags"]["post_answered"] = _answered
		if not _bell_at.is_empty():
			Game.progress["flags"]["bell_at"] = _bell_at
		return pilot, most, 1000, start)
	how["flags"] = Game.progress["flags"].duplicate(true)
	return how


func _tell(who: String, how: Dictionary) -> void:
	Pilots.tell("FLOWN %s:%.0f s, ended %s, steps at %s, falls %d %s, spoken %s" % [who, how["seconds"], how["ended"], how["steps"], how["falls"], how["where"], how["spoken"].map(func(key: String) -> String: return key.get_slice("_", key.get_slice_count("_") - 1))])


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


class Bells:
	extends Hands

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts := facts()
		var piece: FlightPiece = Game.world.runner.get(&"piece")
		if facts.step == "home":
			# As in flight 5: over the deck, past it, round and back.
			var deck: Dictionary = facts.decks["ladle.harbour"]
			var past: Vector3 = deck["at"] - deck["way"] * 135.0 + Vector3.UP * 45.0
			if _final == "" and kite.position.distance_to(past) < 45.0:
				_final = "down"
			elif _final == "down" and (deck["at"] - kite.position).dot(deck["way"]) < -25.0:
				_final = ""
			# The deck lies in a bowl: first over the rim, 280 m, and down only inside.
			var from_middle := Vector2(kite.position.x - deck["at"].x, kite.position.z - deck["at"].z).length()
			if _final == "" and from_middle > 165.0 and kite.position.y > 240.0:
				return Steering.ask(kite, rock(kite, Steering.toward(kite, Vector3(past.x, 300.0, past.z))))
			return Steering.ask(kite, Steering.land(kite, deck) if _final == "down" else rock(kite, Steering.toward(kite, past)))
		if piece == null:
			return KiteInput.new()
		var wish := Steering.toward(kite, piece.target() + off(delta) * 0.7)
		if who == "dawdler":
			wish.z = clampf((float(kite.get(&"speed")) - 23.0) * 0.4, 0.0, 1.0)
		elif who == "hurrier":
			# High on the way there, then down to the bell: as much speed as the rim allows.
			wish = Steering.toward(kite, piece.target() + Vector3.UP * clampf((away_from(kite, piece.target()) - 60.0) * 0.4, 0.0, 30.0))
		return Steering.ask(kite, wish)


## Takes the doors in his own order, stands until nobody speaks, and leaves nose up.
class Doors:
	extends Hands
	var stay := 14.5
	var _left: Array = []
	var _stood := 0.0
	var _leaving := 0.0
	var _climbs := false

	## Straight and level to the nearest column, then round in it, as people do from flight 2 on.
	func _to_warm_air(kite: Node3D) -> Vector3:
		var nearest := Vector3.INF
		for air: Dictionary in Game.world.flight["air"]:
			var at := Vector3(air["at"][0], kite.position.y, air["at"][1])
			if air["kind"] == "warm" and (not nearest.is_finite() or away_from(kite, at) < away_from(kite, nearest)):
				nearest = at
		# Nose a little up: aiming at his own height he would sink with every small error.
		return Steering.toward(kite, nearest + Vector3.UP * 20.0) if away_from(kite, nearest) > 120.0 else Steering.circle(kite, nearest, 40.0)

	func _init(called: String, number: int, doors: Array) -> void:
		super(called, number)
		_left = doors.duplicate()
		if number % 2 == 0:
			_left.reverse()
		# His door counts only when all others are done.
		if "pasco" in _left:
			_left.erase("pasco")
			_left.append("pasco")

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts := facts()
		_left = _left.filter(func(id: String) -> bool: return id not in facts.visited)
		if "landed" in kite.call(&"flags"):
			_stood += delta
			# The next door is a new approach.
			_final = ""
			var up := KiteInput.new()
			if _stood > stay and not _left.is_empty():
				up.steer = Vector2(0.0, 1.0)
				_leaving = 3.0
			return up
		_stood = 0.0
		_leaving -= delta
		if _leaving > 0.0 or _left.is_empty():
			return Steering.ask(kite, rock(kite, Vector3(0.0, 4.0, 0.0)))
		var gate := Steering.gate(facts.decks["doorstep." + _left[0]])
		# Pasco's gate lies higher than the warm air reaches; from 300 m everybody gets down to every deck.
		var height := minf(gate.y, 300.0)
		_climbs = _final == "" and height - kite.position.y > (0.0 if _climbs else 20.0)
		if _climbs:
			return Steering.ask(kite, rock(kite, _to_warm_air(kite)))
		var asked := land(kite, "doorstep." + _left[0])
		var hands := off(delta)
		asked.steer += Vector2(hands.x, hands.y) * 0.01
		return asked


## Flies from place to place, or behind `after`, at a pace that a boy can follow. "hurry" does not care.
class Guide:
	extends Hands
	var _after := ""

	func _init(called: String, number: int, after := "") -> void:
		super(called, number)
		_after = after

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts := facts()
		if "landed" in kite.call(&"flags"):
			return KiteInput.new()
		var step: Dictionary = {}
		var runner: Node = Game.world.runner
		var number: int = runner.get(&"step")
		if number < Game.world.flight["steps"].size():
			step = Game.world.flight["steps"][number]
		if step.is_empty() or step["piece"] == "land" or step["id"] == "both":
			return land(kite, "doorstep.harbour")
		if _after != "" and facts.is_here(_after):
			var him: Node3D = facts.kites[_after]
			var wish := Steering.toward(kite, him.position + him.basis.z * 5.0 + him.basis.x * 10.0 + off(delta))
			if him.position.distance_to(kite.position) < 30.0:
				wish.z = 0.4
			return Steering.ask(kite, rock(kite, wish))
		var wish := Steering.toward(kite, (runner.get(&"piece") as FlightPiece).target() + off(delta) * 2.0)
		if who != "hurry":
			# A little nose up now and then, and never faster than he can.
			wish.y = clampf(wish.y, -5.0, 6.0)
			wish.z = clampf((float(kite.get(&"speed")) - 30.0) * 0.4, 0.0, 1.0)
		return Steering.ask(kite, rock(kite, wish))
