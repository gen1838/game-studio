extends RefCounted
## Flight 11, Wrong Note: several people fight Fergus, by refusing his bell and by going to it.

const Pilots := preload("res://tests/flights_pilots.gd")


## One test for each kind of player: a process may take 300 s.
func test_wrong_note_expert(t: Check) -> void:
	await _wins(t, "expert")


func test_wrong_note_beginner(t: Check) -> void:
	await _wins(t, "beginner")


func test_wrong_note_clumsy(t: Check) -> void:
	await _wins(t, "clumsy")


## "Go to his bell and he strikes first." A gamble, says the designer: whoever can dodge is quicker that way, the clumsy
## pays with hull and falls. Up to half his hull.
func test_his_bell_is_quicker_for_a_beginner(t: Check) -> void:
	var refuses := await _at_the_bell(t, "beginner", "refuses")
	var goes := await _at_the_bell(t, "beginner", "goes")
	t.ok(goes["took"][2] < refuses["took"][2], "who can dodge is quicker at the bell")


func test_his_bell_costs_the_clumsy(t: Check) -> void:
	var refuses := await _at_the_bell(t, "clumsy", "refuses")
	var goes := await _at_the_bell(t, "clumsy", "goes")
	t.ok(goes["lost"][2] > refuses["lost"][2] and goes["falls"] > refuses["falls"], "the clumsy pays with hull and falls")


func _wins(t: Check, who: String) -> void:
	var began := Time.get_ticks_msec()
	var won := 0
	for number in 5:
		var how := await _fly(t, who, "refuses", number + 1, 600.0)
		_tell("%s %d" % [who, number + 1], how)
		won += int(how["ended"])
		for key: String in ["a2_f11_100", "a2_f11_120", "a2_f11_220", "a2_f11_230", "a2_f11_210"]:
			t.ok(key in how["spoken"] or not how["ended"], "%s %d: %s is said" % [who, number + 1, key])
	print("NOTE Wrong Note, %s: the check took %.0f s" % [who, (Time.get_ticks_msec() - began) / 1000.0])
	t.ok(won >= 4, "%s wins 4 of 5 in ten minutes, not %d" % [who, won])


## Five fights up to half his hull, or 300 s: seconds and hull lost, each from the least to the most, and all falls.
func _at_the_bell(t: Check, who: String, plan: String) -> Dictionary:
	var began := Time.get_ticks_msec()
	var all := {"took": [], "lost": [], "falls": 0}
	for number in 5:
		var how := await _fly(t, who, plan, number + 1, 300.0, 1)
		_tell("only the bell, %s %s %d" % [who, plan, number + 1], how)
		all["took"].append(how["steps"][0] if not how["steps"].is_empty() else 300.0)
		all["lost"].append(how["lost"])
		all["falls"] += how["falls"]
	all["took"].sort()
	all["lost"].sort()
	print("NOTE Wrong Note, the bell, %s %s: %s, the check took %.0f s" % [who, plan, all, (Time.get_ticks_msec() - began) / 1000.0])
	return all


func _fly(t: Check, who: String, plan: String, number: int, most: float, stop_at := 1000) -> Dictionary:
	var hits := {"lost": 0.0}
	var on_hit := func(kite: Node3D, _by: Node3D, damage: float, _at: Vector3) -> void:
		if Game.world != null and kite == Game.world.player:
			hits["lost"] += damage
	Events.bolt_hit.connect(on_hit)
	var how := await Pilots.fly(t, "unfinished/wrong_note", func(map: LaneMap, _step: int) -> Object: return Reader.new(map, who, plan, number), most, stop_at)
	Events.bolt_hit.disconnect(on_hit)
	how["lost"] = hits["lost"]
	return how


func _tell(who: String, how: Dictionary) -> void:
	print("FLOWN Wrong Note, %s: %.0f s, ended %s, steps at %s, falls %d, hull lost to bolts %.0f, knocks %d, stalls %d, spoken %s" % [who, how["seconds"], how["ended"],
			how["steps"].map(func(at: float) -> float: return snappedf(at, 0.1)), how["falls"], how["lost"], how["facts"].bumps, how["facts"].stalls,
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
