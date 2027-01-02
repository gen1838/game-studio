extends RefCounted
## Flight 14, Lamp at Sunday: up the one column in a night of sinking air, past two raiders who take turns.

const Pilots := preload("res://tests/flights_pilots.gd")


func test_the_way_up(t: Check) -> void:
	for plan: String in ["straight", "round"]:
		var most := {"y": 0.0}
		var watch := func() -> void:
			if Game.phase == Game.FLYING and Game.world != null and Game.world.player != null:
				most["y"] = maxf(most["y"], Game.world.player.position.y)
				_no_raiders()
		var how := await Pilots.fly(t, "lamp_at_sunday", func(_map: LaneMap, _step: int) -> Object: return Lighter.new(_map, "beginner", plan, 1), 150.0, 1000, watch)
		print("FLOWN Lamp, never in the column, %s: highest %.0f m in 150 s, steps %s, falls %d %s" % [plan, most["y"], how["steps"], how["falls"], how["where"].slice(0, 4)])
		t.ok(most["y"] < 260.0, "nobody gets up without the chimney")
	var alone := await Pilots.fly(t, "lamp_at_sunday", func(map: LaneMap, _step: int) -> Object: return Lighter.new(map, "beginner", "circles", 1), 150.0, 1000, _no_raiders)
	_tell("circles, no raiders", alone)
	t.ok(alone["ended"] and alone["steps"][1] < 50.0, "the column carries him up")


## Limits of the designer, five runs a line: 29 December, two herons.
func test_lamp_at_sunday(t: Check) -> void:
	for who: String in ["beginner", "clumsy", "expert"]:
		var took: Array = []
		var won := 0
		for number in 5:
			var how := await _fly(t, who, "circles", number + 1, 480.0)
			_tell("%s %d" % [who, number + 1], how)
			took.append(how["seconds"])
			won += int(how["ended"])
			t.ok(how["whistles"].size() >= 2, "%s %d: two attacks at least" % [who, number + 1])
			t.equal(how["by"].size(), 2, "%s %d: each raider attacks" % [who, number + 1])
			for key: String in ["100", "110", "180"]:
				t.ok("a2_f14_" + key in how["spoken"] or not how["ended"], "%s %d: %s is said" % [who, number + 1, key])
		took.sort()
		print("FLOWN Lamp at Sunday, %s: median %.0f s, lit %d of 5" % [who, took[2], won])
		t.ok(won >= (4 if who == "clumsy" else 5), "%s lights the lamp" % who)
		if who == "beginner":
			t.ok(took[2] >= 65.0 and took[2] <= 150.0, "beginner in 65 to 150 s")


## Whoever climbs on and never slips: the price, without a limit.
func test_never_slipping(t: Check) -> void:
	for number in 5:
		var how := await _fly(t, "beginner", "stays", number + 1, 240.0)
		_tell("never slips %d" % (number + 1), how)
		t.ok(how["lost"] > 0.0, "never slipping %d costs hull" % (number + 1))


## The lamp on the mast is dark until the flight says that it is lit, and then it burns.
func test_the_lamp_burns(t: Check) -> void:
	Pilots.start("lamp_at_sunday")
	await t.ticks(3)
	var light: LaneLight = Game.world.find_children("*", "LaneLight", true, false)[0]
	t.ok(not light.visible, "dark at the start")
	Game.world.runner.skip_to("high")
	await t.ticks(3)
	t.ok(not light.visible, "dark on the way up")
	Game.world.put(Game.world.player, {"position": [113, 262, 2045], "yaw": 0, "pitch": 0, "speed": 27})
	await t.ticks(90)
	t.ok(light.is_visible_in_tree(), "it burns")
	t.ok(light.global_position.distance_to(Vector3(100.0, 258.65, 1997.5)) < 0.1, "in the glass on the mast")
	Game.to_harbour()


func _no_raiders() -> void:
	if Game.phase == Game.FLYING and Game.world != null:
		for other: Node3D in Game.world.kites():
			if other != Game.world.player and not (other as Kite).fallen:
				(other as Kite).lose_hull(1000.0, "bolt")


func _fly(t: Check, who: String, plan: String, number: int, most: float, stop_at := 1000, from := "") -> Dictionary:
	var times: Array = []
	var seen := {"attacks": 0, "by": {}}
	var on_warned := func(kite: Node3D, target: Node3D) -> void:
		if Game.world != null and target == Game.world.player:
			times.append(snappedf(Game.seconds(), 0.1))
			for other: Node3D in Game.world.kites():
				if other == kite:
					seen["by"][str(kite.name)] = seen["by"].get(str(kite.name), 0) + 1
	var hits := {"lost": 0.0, "count": 0}
	var on_hit := func(kite: Node3D, _by: Node3D, damage: float, _at: Vector3) -> void:
		if Game.world != null and kite == Game.world.player:
			hits["lost"] += damage
			hits["count"] += 1
	Events.bolt_hit.connect(on_hit)
	Events.attack_warned.connect(on_warned)
	var how := await Pilots.fly(t, "lamp_at_sunday", func(map: LaneMap, _step: int) -> Object: return Lighter.new(map, who, plan, number), most, stop_at, Callable(), from)
	Events.attack_warned.disconnect(on_warned)
	Events.bolt_hit.disconnect(on_hit)
	how["lost"] = hits["lost"]
	how["hits"] = hits["count"]
	how["whistles"] = times
	how["by"] = seen["by"]
	return how


func _tell(who: String, how: Dictionary) -> void:
	print("FLOWN Lamp at Sunday, %s: %.0f s, ended %s, steps at %s, falls %d, hull lost to bolts %.0f in %d hits, knocks %d, whistles at %s, by %s, where %s, fallen %s, spoken %s" % [who, how["seconds"], how["ended"],
			how["steps"], how["falls"], how.get("lost", 0.0), how.get("hits", 0), how["facts"].bumps, how.get("whistles"), how.get("by"), how["where"].filter(func(one: Array) -> bool: return one[0] != "hull"), how["facts"].bout.fallen,
			how["spoken"].map(func(key: String) -> String: return key.trim_prefix("a2_f14_"))])


func hands() -> Object:
	return Lighter.new(Game.world.runner.get(&"facts").map, "beginner", "circles", 1)


## Meets every attack as the other people do, and climbs in the column between them. "straight" and "round" hold the
## nose up and never go near the column. "stays" climbs on and never slips.
class Lighter:
	extends Pilots.Fighter
	var _plan := ""
	var _crosses := false

	func _init(map: LaneMap, who: String, plan: String, seed_value: int) -> void:
		super(map, who, false, seed_value * 1000 + 14)
		_plan = plan

	func think(kite: Node3D, delta: float) -> KiteInput:
		if _plan in ["straight", "round"]:
			var up := KiteInput.new()
			up.steer = Vector2(0.35 if _plan == "round" else 0.0, 1.0)
			return up
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var asked := super(kite, delta)
		var pressed := false
		for id: String in facts.pilots:
			var he: Rival = facts.pilots[id] as Rival
			pressed = pressed or he != null and id not in facts.bout.fallen and he.state in [Rival.WARN, Rival.VOLLEY] and (he.target == null or he.target == kite)
		if pressed and _plan != "stays" or facts.step == "lit":
			return asked
		var lamp := facts.map.place("lamp")
		_crosses = facts.step == "high" and kite.position.y > lamp.y + (-25.0 if _crosses else 6.0)
		if _crosses:
			return Steering.ask(kite, Steering.toward(kite, lamp))
		return Steering.ask(kite, Steering.circle(kite, Vector3(10.0, kite.position.y, 2060.0), 40.0))
