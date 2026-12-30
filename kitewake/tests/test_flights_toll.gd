extends RefCounted
## Flight 15, The Toll: from the start to the landing, and the wind that turns.

const Pilots := preload("res://tests/flights_pilots.gd")
const Goose := preload("res://tests/test_flights_goose.gd")
## Where one flies past the rocks: north or south of both, or straight between them.
const LINES := {"north": 2590.0, "south": 3110.0, "straight": 2850.0}
var _lowest := {}


func test_the_toll(t: Check) -> void:
	for ways: Array in [["north", "south"], ["straight", "south"], ["straight", "straight"]]:
		var how := await _fly(t, ways, 1, 400.0)
		_tell("%s then %s" % ways, how)
		t.ok(how["ended"], "%s then %s lands" % ways)
		for key: String in ["a2_f15_110", "a2_f15_200", "a2_f15_220", "a2_f15_230", "a2_f15_180"]:
			t.ok(key in how["spoken"], "%s is said" % key)


## The usual people, on the way the hint shows: past the sinking air on the side the wind comes from.
func test_other_hands(t: Check) -> void:
	for who: String in ["careful", "beginner", "clumsy"]:
		for number in 3:
			var how := await Pilots.fly(t, "unfinished/the_toll", func(_map: LaneMap, _step: int) -> Object: return Carter.new(["north", "south"], number + 1, who), 400.0)
			_tell("%s %d" % [who, number + 1], how)
			t.ok(how["ended"], "%s %d lands" % [who, number + 1])
			for key: String in ["110", "200", "220", "230", "180"]:
				t.ok("a2_f15_" + key in how["spoken"], "%s %d: %s is said" % [who, number + 1, key])


## The second turn: the side that was right before is wrong now, and so is the middle: whoever sinks there has to
## climb up to Runa's deck again. A price and no trap: nobody comes lower than 60 m above the cloud. Until he stands there.
func test_the_same_side_again_costs_time(t: Check) -> void:
	var took := {}
	for second: String in ["south", "north", "straight"]:
		took[second] = []
		for number in 5:
			var how := await _fly(t, ["north", second], number + 1, 300.0, 2, "second")
			_tell("only the second, %s %d" % [second, number + 1], how)
			t.ok("a2_f15_220" in how["spoken"], "%s %d: the letter is delivered" % [second, number + 1])
			took[second].append(how["steps"][1] if how["steps"].size() > 1 else 300.0)
		took[second].sort()
	print("FLOWN The Toll, second turn, seconds until Runa's deck: %s" % took)
	print("FLOWN The Toll, second turn, lowest: %s" % _lowest)
	for wrong: String in ["north", "straight"]:
		t.ok(took[wrong][2] > took["south"][2] + 20.0, "%s costs 20 s" % wrong)
		t.ok(_lowest[wrong] > 100.0, "%s stays 60 m above the cloud" % wrong)


func _fly(t: Check, ways: Array, number: int, most: float, stop_at := 1000, from := "") -> Dictionary:
	var watch := func() -> void:
		if Game.phase == Game.FLYING and Game.world != null and Game.world.runner != null:
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			if facts.step in ["second", "runa"]:
				_lowest[ways[1]] = minf(_lowest.get(ways[1], INF), facts.player.position.y)
	return await Pilots.fly(t, "unfinished/the_toll", func(_map: LaneMap, _step: int) -> Object: return Carter.new(ways, number), most, stop_at, watch, from)


func _tell(who: String, how: Dictionary) -> void:
	print("FLOWN The Toll, %s: %.0f s, ended %s, steps at %s, falls %d, knocks %d, stalls %d, where %s, posted %s, spoken %s" % [who, how["seconds"], how["ended"],
			how["steps"].map(func(at: float) -> float: return snappedf(at, 0.1)), how["falls"], how["facts"].bumps, how["facts"].stalls, how["where"], how["facts"].posted,
			how["spoken"].map(func(key: String) -> String: return key.trim_prefix("a2_f15_"))])


func hands() -> Object:
	return Carter.new(["north", "south"], 1)


## Flies past each pair of rocks on the side he is told, a little beside it. Too low for the deck, he climbs in warm air.
class Carter:
	extends Goose.Catcher
	var _ways: Array = []
	var _aside := 0.0
	var _climbing := false
	var _late := 0.0
	var _off_deck := 0.0
	var _old: Array[KiteInput] = []

	func _init(ways: Array, number: int, who := "") -> void:
		super(number * 13 + who.length())
		_ways = ways
		var wide: float = {"beginner": 30.0, "clumsy": 45.0}.get(who, 15.0)
		_aside = _chance.randf_range(-wide, wide)
		_late = {"careful": 0.1, "beginner": 0.3, "clumsy": 0.5}.get(who, 0.0)
		_off_deck = _chance.randf_range(-1.0, 1.0) * float({"careful": 1.5, "beginner": 3.5, "clumsy": 5.5}.get(who, 0.0))

	## What he does now is his answer to what was so a moment ago.
	func think(kite: Node3D, delta: float) -> KiteInput:
		_old.append(_wish(kite, delta))
		while _old.size() > int(_late * 60.0) + 1:
			_old.pop_front()
		return _old[0]

	func _wish(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var piece: FlightPiece = Game.world.runner.get(&"piece")
		if piece == null or "landed" in kite.call(&"flags"):
			return super.think(kite, delta)
		if facts.step in ["first", "second"]:
			var second := facts.step == "second"
			var rocks := -150.0 if second else 400.0
			var way: String = _ways[1 if second else 0]
			var to := piece.target()
			if kite.position.x > rocks - 60.0:
				to = Vector3(rocks - 80.0, 0.0, float(LINES[way]) + _aside)
				if kite.position.x > rocks + 100.0:
					to.x = rocks + 60.0
			to.y = maxf(kite.position.y, 225.0)
			return Steering.ask(kite, Steering.toward(kite, to))
		var deck: Dictionary = facts.decks[piece.step["on"]].duplicate()
		deck["at"] += (deck["way"] as Vector3).cross(Vector3.UP) * _off_deck
		if not _final and kite.position.y < deck["at"].y + 18.0:
			_climbing = true
		if _climbing:
			_climbing = kite.position.y < deck["at"].y + 50.0
			return Steering.ask(kite, Steering.circle(kite, Vector3(-330.0, kite.position.y, 3120.0), 40.0))
		return Steering.ask(kite, _land(kite, deck))
