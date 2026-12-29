extends RefCounted
## Flight 22, Her Mother's Tune: everybody gets through it, and at an ordinary pace the tune simply comes out right.

const Pilots := preload("res://tests/flights_pilots.gd")
const FLIGHT := "her_mothers_tune"


func test_tune_expert(t: Check) -> void:
	await _everybody_home(t, "expert")


func test_tune_beginner(t: Check) -> void:
	await _everybody_home(t, "beginner")


func test_tune_clumsy(t: Check) -> void:
	await _everybody_home(t, "clumsy")


func _everybody_home(t: Check, who: String) -> void:
	for number in _tries():
		var how := await _fly(t, Bells.new(who, number + 1), 420.0)
		_tell("Tune, %s %d" % [who, number + 1], how)
		t.ok(how["ended"], "tune, %s: ends" % who)
		t.ok("a2_f22_130" in how["spoken"] and "a2_f22_140" in how["spoken"], "tune, %s: both lines after the first run" % who)
		t.equal(how["spoken"].filter(func(key: String) -> bool: return key.begins_with("a2_f22_")).back(), "a2_f22_140", "nobody speaks after \"Do that again.\"")


## Keeps level speed and is never corrected.
func test_out_of_time_even(t: Check) -> void:
	await _out_of_time(t, "even")


## Brakes all the way.
func test_out_of_time_dawdler(t: Check) -> void:
	await _out_of_time(t, "dawdler")


## Begins 120 m above the first bell, dives through it and on to the second. "Too quick" is rare on purpose (the designer's decision),
## and this shows that it works. Nobody gets so high here by himself: there is no warm air.
func test_out_of_time_diver(t: Check) -> void:
	await _out_of_time(t, "diver")


func _out_of_time(t: Check, who: String) -> void:
	var notes: Array[String] = []
	var last := [-INF]
	var watch := func() -> void:
		var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
		if facts != null and facts.note_at != last[0] and is_finite(facts.note_at):
			last[0] = facts.note_at
			var piece: Object = Game.world.runner.get(&"piece")
			if piece != null and &"lateness" in piece:
				notes.append("%.1f at %.0f m/s" % [piece.get(&"lateness"), facts.player.get(&"speed")])
	var how := await _fly(t, Bells.new(who, 1), 200.0, watch)
	_tell("Tune, %s" % who, how)
	Pilots.tell("NOTES %s, seconds late: %s" % [who, "; ".join(notes)])
	t.ok(how["ended"], "tune, %s: ends" % who)
	t.equal("a2_f22_110" in how["spoken"], who == "diver", "%s: \"too quick\"" % who)
	if who != "diver":
		t.equal("a2_f22_120" in how["spoken"], who == "dawdler", "%s: \"too slow\"" % who)


func test_nobody_flies(t: Check) -> void:
	var how := await _fly(t, Pilots.Idle.new(), 60.0)
	_tell("Tune, never touches the stick", how)
	t.ok(not how["ended"], "it is not won by itself")


func _tries() -> int:
	return 5 if OS.has_environment("KITEWAKE_LONG") else 1


func _fly(t: Check, pilot: Object, most: float, watch := Callable()) -> Dictionary:
	return await Pilots.fly(t, FLIGHT, func(_map: LaneMap, _step: int) -> Object: return pilot, most, 1000, watch)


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
	## The diver: metres above the first bell, and metres before it, where he begins.
	const ABOVE := 120.0
	const BEFORE := 155.0
	var _placed := false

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
		elif who == "diver" and not _placed:
			_placed = true
			var first := piece.target()
			var on: Vector3 = piece.call(&"_way", 1)
			on = Vector3(on.x, 0.0, on.z).normalized()
			var at := first - on * BEFORE + Vector3.UP * ABOVE
			Game.world.put(kite, {"position": [at.x, at.y, at.z], "yaw": rad_to_deg(atan2(on.x, -on.z)), "pitch": -35.0, "speed": 34.0})
			return KiteInput.new()
		elif who == "even":
			# High on the way there, then down to the bell: as much speed as the rim allows.
			wish = Steering.toward(kite, piece.target() + Vector3.UP * clampf((away_from(kite, piece.target()) - 60.0) * 0.4, 0.0, 30.0))
		return Steering.ask(kite, wish)
