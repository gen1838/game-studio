extends RefCounted
## Flight 20: three waves of thieves drop back to Ilka, who notices nothing. The hands are npc's Defender, simulated guesses.

const Pilots := preload("res://tests/flights_pilots.gd")
const Metal := preload("res://tests/test_pilots_metal.gd")
const FLIGHT := "everyone_wants_metal"
## The whole flight with its restarts, at most: the designer's 9 minutes. s.
const MOST := 540.0

var _seen: Dictionary = {}


## For test_flights_pictures.gd.
func hands() -> Object:
	return Guard.new("beginner", 1)


func test_metal_expert(t: Check) -> void:
	await _whole(t, "expert")


func test_metal_beginner(t: Check) -> void:
	await _whole(t, "beginner")


func test_metal_clumsy(t: Check) -> void:
	await _whole(t, "clumsy")


## Somebody who only flies along beside her and never shoots loses the first wave again and again.
func test_metal_only_watches(t: Check) -> void:
	var how := await _fly(t, Guard.new("beginner", 1, false), 200.0)
	_tell("only watches", how)
	t.ok(not how["ended"] and _seen["lost"] >= 1 and how["steps"].is_empty(), "nobody helps her: the first wave is lost, and it begins again")


## After a fall in the second wave he begins with the second wave, behind her and above.
func test_metal_fall(t: Check) -> void:
	var one := {"fell": false, "back": []}
	var watch := func() -> void:
		var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
		if facts == null or Game.world.player == null:
			return
		if facts.step == "second" and facts.in_step > 10.0 and not one["fell"]:
			one["fell"] = true
			(Game.world.player as Kite).lose_hull(1000.0, "rock")
		elif one["fell"] and one["back"].is_empty() and facts.falls == 1 and facts.in_step > 0.1:
			var her: Node3D = facts.kites["ilka"]
			var off: Vector3 = (Game.world.player as Node3D).position - her.position
			one["back"] = [facts.step, roundi(off.dot(Steering.heading(her))), roundi(off.y), roundi(off.dot(Steering.heading(her).cross(Vector3.UP))), facts.kites.size()]
	var how := await _fly(t, Guard.new("expert", 1), MOST, watch)
	_tell("falls in the second wave, back at %s" % [one["back"]], how)
	t.ok(how["ended"], "and he gets her home")
	t.ok(one["back"].size() == 5 and one["back"][0] == "second" and absi(one["back"][1] + 60) <= 8 and absi(one["back"][2] - 5) <= 5 and absi(one["back"][3] + 15) <= 5 and one["back"][4] == 5,
			"back in the second wave, 60 m behind her, 15 m to the left, 5 m above, she and four thieves are there: %s" % [one["back"]])


## 20 on the PC with KITEWAKE_LONG, each home without a lost wave counted: clumsy 8, beginner 14, expert 19 (the designer).
func _whole(t: Check, who: String) -> void:
	var tries := 20 if OS.has_environment("KITEWAKE_LONG") else 1
	var first := int(OS.get_environment("KITEWAKE_FROM"))
	var many := int(OS.get_environment("KITEWAKE_MANY")) if OS.has_environment("KITEWAKE_MANY") else tries
	var home := 0
	var clean := 0
	for number in range(first, first + many):
		var how := await _fly(t, Guard.new(who, number + 1), MOST)
		_tell("%s %d" % [who, number + 1], how)
		home += int(how["ended"])
		clean += int(how["ended"] and _seen["lost"] == 0 and how["falls"] == 0)
		if how["ended"]:
			for key: String in ["100", "110", "120", "130", "210"]:
				t.ok("a2_f20_" + key in how["spoken"], "%s: %s is said" % [who, key])
	Pilots.tell("METAL %s: home %d, without a lost wave %d, of %d" % [who, home, clean, many])
	if many < 20:
		t.ok(home == many, "%s: home %d of %d" % [who, home, many])
	else:
		var least: int = {"clumsy": 8, "beginner": 14, "expert": 19}[who]
		t.ok(clean >= least, "%s: home without a lost wave %d of %d, wanted %d" % [who, clean, many, least])


func _fly(t: Check, pilot: Object, most: float, watch := Callable()) -> Dictionary:
	_seen = {"lost": 0, "stolen": 0, "off": 0, "low": INF, "ilka": Vector3.ZERO}
	var look := func() -> void:
		if watch.is_valid():
			watch.call()
		var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
		if facts == null or Game.world.player == null:
			return
		_seen["lost"] = maxi(_seen["lost"], facts.spilt)
		_seen["stolen"] = facts.stolen_in_all
		_seen["off"] = facts.thieves_over - facts.stolen_in_all
		_seen["low"] = minf(_seen["low"], Game.world.player.position.y)
		if facts.is_here("ilka"):
			_seen["ilka"] = facts.kites["ilka"].position
			if OS.has_environment("KITEWAKE_TRACE") and Engine.get_physics_frames() % 300 == 0:
				var off: Vector3 = Game.world.player.position - _seen["ilka"]
				Pilots.tell("  %s %.0f ilka %s v %.0f, you %.0f ahead %.0f up, %s" % [facts.step, facts.seconds, Vector3i(_seen["ilka"]), facts.kites["ilka"].get(&"speed"), off.dot(Steering.heading(facts.kites["ilka"])), off.y,
						facts.pilots.keys().map(func(id: String) -> String: return "%s %s" % [id, facts.pilots[id].get(&"state")])])
	return await Pilots.fly(t, FLIGHT, func(_map: LaneMap, _step: int) -> Object: return pilot, most, 1000, look)


func _tell(who: String, how: Dictionary) -> void:
	Pilots.tell("FLOWN Metal, %s:%.0f s, ended %s, steps at %s, waves lost %d, stolen %d, driven off %d, lowest %.0f, Ilka last at %s, falls %d %s, spoken %s" % [who, how["seconds"], how["ended"], how["steps"],
			_seen["lost"], _seen["stolen"], _seen["off"], _seen["low"], Vector3i(_seen["ilka"]), how["falls"], how["where"], how["spoken"].map(func(key: String) -> String: return key.get_slice("_", key.get_slice_count("_") - 1))])


## npc's defender, but he keeps to her left, where the flight puts him.
class Beside:
	extends Metal.Defender
	const LEFT := 15.0

	func _keep_near(kite: Node3D) -> KiteInput:
		# As far off as he may be from that place, and not from her own way.
		var hers: Vector3 = ilka.get(&"velocity")
		var across := Vector3(hers.x, 0.0, hers.z).normalized().cross(Vector3.UP)
		var there := Moved.new()
		there.position = ilka.position - across * LEFT
		there.velocity = hers
		var her := ilka
		ilka = there
		var asked := super(kite)
		ilka = her
		there.free()
		return asked


class Moved:
	extends Node3D
	var velocity := Vector3.ZERO


## Keeps behind her and above, and goes at whoever whistles. On the way home he circles over Ladle.
class Guard:
	extends RefCounted
	var _hands: Beside
	var _shoots := true

	func _init(who: String, number: int, shoots := true) -> void:
		_hands = Beside.new(who)
		_hands.place = -60.0
		_hands._height = 5.0
		_hands.chance.seed = number * 7919
		_shoots = shoots

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		if facts.step in ["home", ""] or not facts.is_here("ilka"):
			return Steering.ask(kite, Steering.circle(kite, Vector3(1000.0, 350.0, 1200.0), 200.0))
		_hands.ilka = facts.kites["ilka"]
		_hands.raiders.clear()
		for id: String in facts.pilots:
			if facts.pilots[id] is Raider and facts.pilots[id]._kite != null:
				_hands.raiders.append(facts.pilots[id])
		var asked := _hands.think(kite, delta)
		if not _shoots:
			asked.fire = false
		return asked
