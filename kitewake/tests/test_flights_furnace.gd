extends RefCounted
## Flight 19, so far only its beginning: Inga's small deck on Ladle's rim. Everybody can land there and leave again.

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
	var how := await Pilots.fly(t, FLIGHT, func(_map: LaneMap, _step: int) -> Object: return pilot, 120.0, 2)
	Pilots.tell("FLOWN Inga, flies past:%.0f s, steps at %s, falls %d %s" % [how["seconds"], how["steps"], how["falls"], how["where"]])
	t.ok(how["steps"].size() >= 2 and how["falls"] == 0, "past Inga's deck and on")
	t.ok("a2_f19_220" not in how["spoken"], "Inga says nothing to somebody who is not there")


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


## Lands at Inga's, stands until the step is over, leaves nose up and flies out. "past" does not land.
class Caller:
	extends Hands
	var _leaving := 0.0

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts := facts()
		if "landed" in kite.call(&"flags"):
			var up := KiteInput.new()
			if facts.step != "inga":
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
		return Steering.ask(kite, rock(kite, Steering.toward(kite, Vector3(1005.0, 262.0, 1540.0) + hands)))
