extends RefCounted
## Flight 15, The Toll: from the start to the landing, and the wind that turns.

const Pilots := preload("res://tests/flights_pilots.gd")
const Goose := preload("res://tests/test_flights_goose.gd")
## Where one flies past the rocks: north or south of both, or straight between them.
const LINES := {"north": 2590.0, "south": 3110.0, "straight": 2850.0}


func test_the_toll(t: Check) -> void:
	for ways: Array in [["north", "south"], ["straight", "south"], ["straight", "straight"]]:
		var how := await _fly(t, ways, 1, 400.0)
		_tell("%s then %s" % ways, how)
		t.ok(how["ended"], "%s then %s lands" % ways)
		for key: String in ["a2_f15_110", "a2_f15_200", "a2_f15_220", "a2_f15_230", "a2_f15_180"]:
			t.ok(key in how["spoken"], "%s is said" % key)


## The second turn: the side that was right before is wrong now. Until he stands at Runa's.
func test_the_same_side_again_costs_time(t: Check) -> void:
	var took := {}
	for second: String in ["south", "north", "straight"]:
		took[second] = []
		for number in 3:
			var how := await _fly(t, ["north", second], number + 1, 300.0, 2, "second")
			_tell("only the second, %s %d" % [second, number + 1], how)
			took[second].append(how["steps"][1] if how["steps"].size() > 1 else 300.0)
		took[second].sort()
	print("FLOWN The Toll, second turn, seconds until Runa's deck: %s" % took)
	t.ok(took["north"][1] > took["south"][1] + 20.0, "the same side again costs 20 s")


func _fly(t: Check, ways: Array, number: int, most: float, stop_at := 1000, from := "") -> Dictionary:
	return await Pilots.fly(t, "unfinished/the_toll", func(_map: LaneMap, _step: int) -> Object: return Carter.new(ways, number), most, stop_at, Callable(), from)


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

	func _init(ways: Array, number: int) -> void:
		super(number * 13)
		_ways = ways
		_aside = _chance.randf_range(-15.0, 15.0)

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var piece: FlightPiece = Game.world.runner.get(&"piece")
		if piece == null or "landed" in kite.call(&"flags"):
			return super(kite, delta)
		if facts.step in ["first", "second"]:
			var second := facts.step == "second"
			var rocks := -150.0 if second else 250.0
			var way: String = _ways[1 if second else 0]
			var to := piece.target()
			if kite.position.x > rocks - 60.0:
				to = Vector3(rocks - 80.0, 0.0, float(LINES[way]) + _aside)
				if kite.position.x > rocks + 100.0:
					to.x = rocks + 60.0
			to.y = maxf(kite.position.y, 225.0)
			return Steering.ask(kite, Steering.toward(kite, to))
		var deck: Dictionary = facts.decks[piece.step["on"]]
		if not _final and kite.position.y < deck["at"].y + 18.0:
			_climbing = true
		if _climbing:
			_climbing = kite.position.y < deck["at"].y + 50.0
			return Steering.ask(kite, Steering.circle(kite, Vector3(-330.0, kite.position.y, 3120.0), 40.0))
		return Steering.ask(kite, _land(kite, deck))
