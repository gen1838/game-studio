extends RefCounted
## Flight 18b, Show Jory Round: he follows you round the island. Whoever hurries has to come back for him.

const Pilots := preload("res://tests/flights_pilots.gd")
const FLIGHT := "show_jory_round"
const PEOPLE := ["expert", "beginner", "clumsy"]


func test_jory(t: Check) -> void:
	for who: String in PEOPLE:
		for number in _tries():
			var how := await _fly(t, FLIGHT, Guide.new(who, number + 1), 400.0)
			_tell("Jory, %s %d" % [who, number + 1], how)
			t.ok(how["ended"], "jory, %s: ends" % who)
			t.ok("any_astray_1" not in how["spoken"], "%s: nobody says \"wrong way\" on the right way" % who)
			for key: String in ["100", "110", "120", "130", "140", "150", "190", "200", "210", "220", "230", "240", "250", "260"]:
				t.ok("a2_f18b_" + key in how["spoken"], "%s: %s is said" % [who, key])


## Whoever hurries has to come back for him.
func test_hurry(t: Check) -> void:
	var how := await _fly(t, FLIGHT, Guide.new("hurry", 1), 200.0)
	_tell("Jory, hurry", how)
	t.ok("a2_f18b_170" in how["spoken"], "he calls after you")


func test_nobody_flies(t: Check) -> void:
	var how := await _fly(t, FLIGHT, Pilots.Idle.new(), 60.0)
	_tell("never touches the stick", how)
	t.ok(not how["ended"], "it is not won by itself")


func _tries() -> int:
	return 5 if OS.has_environment("KITEWAKE_LONG") else 1


func _fly(t: Check, flight: String, pilot: Object, most: float) -> Dictionary:
	return await Pilots.fly(t, flight, func(_map: LaneMap, _step: int) -> Object: return pilot, most)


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
