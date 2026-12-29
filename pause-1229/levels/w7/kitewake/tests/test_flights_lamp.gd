extends RefCounted
## Flight 14, Lamp at Sunday: up the one column, past two raiders who take turns and then sit on it.

const Pilots := preload("res://tests/flights_pilots.gd")


func test_lamp_at_sunday(t: Check) -> void:
	for who: String in ["clumsy", "beginner", "expert"]:
		var won := 0
		for number in 2:
			var how := await _fly(t, who, "rings", number + 1, 480.0)
			_tell("%s, rings %d" % [who, number + 1], how)
			won += int(how["ended"])
			for key: String in ["100", "110", "190", "180"]:
				t.ok("a2_f14_" + key in how["spoken"] or not how["ended"], "%s: %s is said" % [who, key])
		t.ok(won >= 1, "%s lights the lamp at least once" % who)


## The second turn: climbing on as before into those who sit on the column costs more than drawing them off.
func test_ringing_draws_them_off(t: Check) -> void:
	var took := {}
	for plan: String in ["rings", "climbs"]:
		took[plan] = []
		for number in 4:
			var how := await _fly(t, "beginner", plan, number + 1, 200.0, 1, "high")
			_tell("only the second half, %s %d" % [plan, number + 1], how)
			took[plan].append(how["steps"][0] if not how["steps"].is_empty() else 200.0)
		took[plan].sort()
	print("FLOWN Lamp at Sunday, second half: %s" % took)
	t.ok(took["climbs"][1] + took["climbs"][2] > took["rings"][1] + took["rings"][2] + 40.0, "climbing on costs 20 s more")


func _fly(t: Check, who: String, plan: String, number: int, most: float, stop_at := 1000, from := "") -> Dictionary:
	return await Pilots.fly(t, "unfinished/lamp_at_sunday", func(map: LaneMap, _step: int) -> Object: return Lighter.new(map, who, plan, number), most, stop_at, Callable(), from)


func _tell(who: String, how: Dictionary) -> void:
	print("FLOWN Lamp at Sunday, %s: %.0f s, ended %s, steps at %s, falls %d, knocks %d, where %s, fallen %s, spoken %s" % [who, how["seconds"], how["ended"],
			how["steps"], how["falls"], how["facts"].bumps, how["where"].filter(func(one: Array) -> bool: return one[0] != "hull"), how["facts"].bout.fallen,
			how["spoken"].map(func(key: String) -> String: return key.trim_prefix("a2_f14_"))])


func hands() -> Object:
	return Lighter.new(Game.world.runner.get(&"facts").map, "beginner", "rings", 1)


## Meets every attack as the other people do, and climbs in the column between them. "rings": at the second half flies
## 260 m off, rings, and goes round to the column while they look.
class Lighter:
	extends Pilots.Fighter
	var _plan := ""
	var _rang := false
	var _until := 0.0

	func _init(map: LaneMap, who: String, plan: String, seed_value: int) -> void:
		super(map, who, false, seed_value * 1000 + 14)
		_plan = plan

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var asked := super(kite, delta)
		var pressed := false
		for id: String in facts.pilots:
			var he: Rival = facts.pilots[id] as Rival
			pressed = pressed or he != null and id not in facts.bout.fallen and he.state in [Rival.WARN, Rival.VOLLEY] and (he.target == null or he.target == kite)
		if pressed or facts.step == "lit":
			return asked
		var column := Vector3(10.0, kite.position.y, 2060.0)
		var wish := Steering.circle(kite, column, 40.0)
		if facts.step == "high":
			var lamp := facts.map.place("lamp")
			if _plan == "rings" and not _rang:
				var off := Vector3(-210.0, kite.position.y, 2060.0)
				if off.distance_to(kite.position) < 50.0:
					_rang = true
					asked = Steering.ask(kite, wish)
					asked.bell = true
					return asked
				wish = Steering.toward(kite, off)
			elif kite.position.y > lamp.y - 6.0:
				wish = Steering.toward(kite, lamp)
		return Steering.ask(kite, wish)
