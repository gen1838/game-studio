extends RefCounted
## Flight 11, Wrong Note: several people fight Fergus, by refusing his bell and by going to it.

const Pilots := preload("res://tests/flights_pilots.gd")


func test_wrong_note(t: Check) -> void:
	for who: String in ["clumsy", "beginner", "expert"]:
		var won := 0
		for number in 2:
			var how := await _fly(t, who, "refuses", number + 1, 600.0)
			_tell("%s %d" % [who, number + 1], how)
			won += int(how["ended"])
			for key: String in ["a2_f11_100", "a2_f11_120", "a2_f11_220", "a2_f11_230", "a2_f11_210"]:
				t.ok(key in how["spoken"] or not how["ended"], "%s %d: %s is said" % [who, number + 1, key])
		t.ok(won >= 1, "%s wins at least once in ten minutes" % who)


## The trap: whoever goes to the bell is hit more often than whoever keeps away. Time to half his hull, and falls.
func test_his_bell_is_a_trap(t: Check) -> void:
	var took := {}
	for plan: String in ["refuses", "goes"]:
		took[plan] = []
		for number in 4:
			var how := await _fly(t, "beginner", plan, number + 1, 300.0, 1)
			_tell("only the trap, beginner %s %d" % [plan, number + 1], how)
			took[plan].append((how["steps"][0] if not how["steps"].is_empty() else 300.0) + 20.0 * how["falls"])
		took[plan].sort()
	print("FLOWN Wrong Note, the trap: %s" % took)
	t.ok(took["goes"][1] + took["goes"][2] > took["refuses"][1] + took["refuses"][2] + 40.0, "going to the bell is worse")


func _fly(t: Check, who: String, plan: String, number: int, most: float, stop_at := 1000) -> Dictionary:
	return await Pilots.fly(t, "unfinished/wrong_note", func(map: LaneMap, _step: int) -> Object: return Reader.new(map, who, plan, number), most, stop_at)


func _tell(who: String, how: Dictionary) -> void:
	print("FLOWN Wrong Note, %s: %.0f s, ended %s, steps at %s, falls %d, knocks %d, stalls %d, spoken %s" % [who, how["seconds"], how["ended"],
			how["steps"].map(func(at: float) -> float: return snappedf(at, 0.1)), how["falls"], how["facts"].bumps, how["facts"].stalls,
			how["spoken"].map(func(key: String) -> String: return key.trim_prefix("a2_f11_"))])


func hands() -> Object:
	return Reader.new(Game.world.runner.get(&"facts").map, "beginner", "refuses", 1)


## Fights as the others do. While he hides: "refuses" stays in the clear lane between the banks, "goes" flies to his bell.
## When he is silent, rings after five seconds.
class Reader:
	extends Pilots.Fighter
	var _plan := ""
	var _silent := 0.0

	func _init(map: LaneMap, who: String, plan: String, seed_value: int) -> void:
		super(map, who, false, seed_value * 1000 + 7)
		_plan = plan

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var him: Fergus = facts.pilots.get("fergus")
		var asked := super(kite, delta)
		if him == null:
			return asked
		if him.state == Fergus.HIDE:
			if _plan == "goes" and him.bell_at.is_finite():
				asked = Steering.ask(kite, Steering.toward(kite, him.bell_at))
			else:
				var south := Steering.heading(kite).z > 0.0
				if kite.position.z > 950.0:
					south = false
				elif kite.position.z < 300.0:
					south = true
				asked = Steering.ask(kite, Steering.toward(kite, Vector3(20.0, 250.0, kite.position.z + (150.0 if south else -150.0))))
		_silent = _silent + delta if him.state == Rival.WAIT else 0.0
		if _silent > 5.0:
			_silent = 0.0
			asked.bell = true
		return asked
