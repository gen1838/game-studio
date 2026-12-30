extends RefCounted
## Flight 11, Wrong Note: several people fight Fergus, by refusing his bell and by going to it.

const Pilots := preload("res://tests/flights_pilots.gd")
const FLIGHT := "wrong_note"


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


## How often and how much belongs into the series: 20 fights a line decide it, one or five do not. Here only what must
## always hold, one fight each.

func test_expert_finishes(t: Check) -> void:
	var how := await _fly(t, "expert", "refuses", 1, 600.0)
	_tell("expert", how)
	t.ok(how["ended"], "the expert brings him down in ten minutes")
	for key: String in ["a2_f11_100", "a2_f11_120", "a2_f11_220", "a2_f11_230", "a2_f11_210"]:
		t.ok(key in how["spoken"], "%s is said" % key)


## "A false bell is somebody waiting for you": his whistle and his attack come before anybody can hit him.
func test_he_strikes_first_at_his_bell(t: Check) -> void:
	var seen := {"was": &"", "went": false, "order": []}
	var on_whistle := func(kite: Node3D, target: Node3D) -> void:
		if seen["went"] and kite.name == &"fergus" and target == Game.world.player:
			seen["order"].append("whistle")
	var on_shot := func(kite: Node3D, _at: Vector3, _way: Vector3) -> void:
		if seen["went"] and kite.name == &"fergus":
			seen["order"].append("bolt")
	var on_hit := func(kite: Node3D, _by: Node3D, _damage: float, _at: Vector3) -> void:
		if seen["went"] and kite.name == &"fergus":
			seen["order"].append("hit on him")
	var watch := func() -> void:
		var him := _him()
		if him == null:
			return
		if seen["was"] == Fergus.HIDE and him.state == Rival.GET_BEHIND:
			seen["went"] = true
		seen["was"] = him.state
	Events.attack_warned.connect(on_whistle)
	Events.bolt_fired.connect(on_shot)
	Events.bolt_hit.connect(on_hit)
	var how := await _fly(t, "beginner", "goes", 1, 150.0, 1, watch)
	Events.attack_warned.disconnect(on_whistle)
	Events.bolt_fired.disconnect(on_shot)
	Events.bolt_hit.disconnect(on_hit)
	_tell("goes to the bell", how)
	t.ok(seen["went"], "he comes out behind whoever goes to his bell")
	t.equal(seen["order"].slice(0, 2), ["whistle", "bolt"], "then his whistle and his attack, before anybody hits him")


func test_he_comes_out_by_himself(t: Check) -> void:
	var seen := {"was": &"", "out": false}
	var watch := func() -> void:
		var him := _him()
		if him != null:
			seen["out"] = seen["out"] or seen["was"] == Fergus.HIDE and him.state == Fergus.COMES_OUT
			seen["was"] = him.state
	var how := await _fly(t, "beginner", "refuses", 1, 150.0, 1, watch)
	_tell("refuses the bell", how)
	t.ok(seen["out"], "nobody goes to his bell, and he comes out")


func test_after_a_fall_the_fight_goes_on(t: Check) -> void:
	var seen := {"clock": 0, "fell": false, "whistles": 0}
	var on_whistle := func(kite: Node3D, _target: Node3D) -> void:
		seen["whistles"] += int(seen["fell"] and kite.name == &"fergus")
	var watch := func() -> void:
		seen["clock"] += 1
		if seen["clock"] == 60 * 20:
			seen["fell"] = true
			Game.world.player.lose_hull(1000.0, "rock")
	Events.attack_warned.connect(on_whistle)
	var how := await _fly(t, "beginner", "refuses", 1, 110.0, 1, watch)
	Events.attack_warned.disconnect(on_whistle)
	_tell("falls after 20 s", how)
	t.ok(how["falls"] >= 1 and "a2_f11_190" in how["spoken"], "he falls, and Fergus says so")
	t.ok(seen["whistles"] > 0, "and attacks again")


func _him() -> Fergus:
	var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
	return facts.pilots.get("fergus") as Fergus if facts != null else null


func _fly(t: Check, who: String, plan: String, number: int, most: float, stop_at := 1000, watch := Callable()) -> Dictionary:
	var hits := {"lost": 0.0}
	var on_hit := func(kite: Node3D, _by: Node3D, damage: float, _at: Vector3) -> void:
		if Game.world != null and kite == Game.world.player:
			hits["lost"] += damage
	Events.bolt_hit.connect(on_hit)
	var how := await Pilots.fly(t, FLIGHT, func(map: LaneMap, _step: int) -> Object: return Reader.new(map, who, plan, number), most, stop_at, watch)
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
