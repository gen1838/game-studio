extends RefCounted
## Flight 11, Wrong Note: several people fight Fergus, by refusing his bell and by going to it.

const Pilots := preload("res://tests/flights_pilots.gd")


## The series, one process a fight: KITEWAKE_WHO "clumsy win", "clumsy refuses" or "clumsy goes", KITEWAKE_ONLY the number.
func test_trying(t: Check) -> void:
	var asked := OS.get_environment("KITEWAKE_WHO")
	if asked.is_empty():
		t.ok(true, "only for the series")
		return
	var who := asked.get_slice(" ", 0)
	var what := asked.get_slice(" ", 1)
	var number := int(OS.get_environment("KITEWAKE_ONLY"))
	var how := await _fly(t, who, "refuses" if what == "win" else what, number, 600.0 if what == "win" else 300.0, 1000 if what == "win" else 1)
	_tell("%s %d" % [asked, number], how)
	print("SERIES %s %d %.1f %d %d %.0f" % [asked, number, how["steps"][0] if what != "win" and not how["steps"].is_empty() else how["seconds"], int(how["ended"] or what != "win" and not how["steps"].is_empty()), how["falls"], how["lost"]])
	t.ok(true, "table")


## The limits speak of five fights together, but all five take too long for one process on a busy machine. So each is cut in two
## parts that together say at least as much: if both pass, the limit holds. If one fails, look at all five before you judge.

## Every kind of player wins 4 of 5 in ten minutes.
func test_expert_wins(t: Check) -> void:
	await _wins(t, "expert", [1, 2, 3, 4, 5], 4)


func test_beginner_wins_first_three(t: Check) -> void:
	await _wins(t, "beginner", [1, 2, 3], 3)


func test_beginner_wins_last_two(t: Check) -> void:
	await _wins(t, "beginner", [4, 5], 1)


func test_clumsy_wins_first_two(t: Check) -> void:
	await _wins(t, "clumsy", [1, 2], 1)


func test_clumsy_wins_last_three(t: Check) -> void:
	await _wins(t, "clumsy", [3, 4, 5], 3)


## "Go to his bell and he strikes first." A gamble, says the designer: whoever can dodge is quicker that way, the clumsy
## pays with hull and falls. Up to half his hull. The limit: the middle one of five who go is quicker than the middle one
## of five who refuse, or for the clumsy has lost more hull, and they fall more often. Each part is held against
## a line between the two, BELL_SECONDS and BELL_HULL.
const BELL_SECONDS := 130.0
const BELL_HULL := 75.0


func test_bell_beginner_refuses(t: Check) -> void:
	var all := await _at_the_bell(t, "beginner", "refuses")
	t.ok(all["took"][2] >= BELL_SECONDS, "who can dodge and refuses needs longer than %.0f s" % BELL_SECONDS)


func test_bell_beginner_goes(t: Check) -> void:
	var all := await _at_the_bell(t, "beginner", "goes")
	t.ok(all["took"][2] < BELL_SECONDS, "who can dodge is quicker at the bell")


func test_bell_clumsy_refuses(t: Check) -> void:
	var all := await _at_the_bell(t, "clumsy", "refuses")
	t.ok(all["lost"][2] <= BELL_HULL and all["falls"] <= 1, "the clumsy who refuses loses little")


func test_bell_clumsy_goes(t: Check) -> void:
	var all := await _at_the_bell(t, "clumsy", "goes")
	t.ok(all["lost"][2] > BELL_HULL and all["falls"] >= 2, "the clumsy pays with hull and falls")


func _wins(t: Check, who: String, numbers: Array, least: int) -> void:
	var began := Time.get_ticks_msec()
	var won := 0
	for number: int in numbers:
		var how := await _fly(t, who, "refuses", number, 600.0)
		_tell("%s %d" % [who, number], how)
		won += int(how["ended"])
		for key: String in ["a2_f11_100", "a2_f11_120", "a2_f11_220", "a2_f11_230", "a2_f11_210"]:
			t.ok(key in how["spoken"] or not how["ended"], "%s %d: %s is said" % [who, number, key])
	print("NOTE Wrong Note, %s %s: the check took %.0f s" % [who, numbers, (Time.get_ticks_msec() - began) / 1000.0])
	t.ok(won >= least, "%s wins %d of the fights %s in ten minutes, not %d" % [who, least, numbers, won])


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
