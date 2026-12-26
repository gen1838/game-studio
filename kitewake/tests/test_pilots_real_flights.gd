extends RefCounted
## Flights 3 and 6 in the real sky, many times, only when asked:
## KITEWAKE_REAL="first_whistle beginner climbs 1 20" (who, how, first and last seed; "keys" at the end: with arrow keys). As levels' table in
## test_flights_fight.gd, but after each fall the simulated person has another hand, as people do.
## "ended" includes new tries after a fall: it says that the flight was finished, not that it was won at once.

const Pilots := preload("res://tests/flights_pilots.gd")
const Fight := preload("res://tests/test_flights_fight.gd")


func test_table(t: Check) -> void:
	t.ok(true, "")
	var asked := OS.get_environment("KITEWAKE_REAL").split(" ", false)
	if asked.size() < 5:
		return
	for number in range(int(asked[3]), int(asked[4]) + 1):
		var trace := Fight.Trace.new()
		trace.listen(true)
		var tries := [0]
		var make := Pilots.fighter(asked[1], asked[2] == "climbs", number)
		var again := func(map: LaneMap, step: int) -> Object:
			var fighter: Object = make.call(map, step)
			tries[0] += 1
			(fighter.get(&"_person").chance as RandomNumberGenerator).seed = hash("person %d try %d" % [number, tries[0]])
			return Keys.new(fighter) if asked.size() > 5 and asked[5] == "keys" else fighter
		var how := await Pilots.fly(t, asked[0], again, 600.0, 1000, trace.look)
		trace.listen(false)
		print("TABLE ", JSON.stringify({"who": " ".join(asked.slice(0, 3) + asked.slice(5)), "seed": number, "ended": how["ended"], "seconds": roundf(how["seconds"]),
				"falls": how["falls"], "whistle": trace.first_whistle, "openings": trace.openings, "fell": trace.fell, "second": {"seconds": roundf(trace.seconds), "silences": trace.silences}}))


## The same person with arrow keys: down or up, nothing between, and no key changes sooner than a finger can.
## What the keys become is PlayerPilot's, as in the game.
class Keys:
	extends RefCounted
	const FINGER := 0.09
	var _fighter: Object
	var _hands := PlayerPilot.new()
	var _keys := Vector2.ZERO
	var _held := Vector2(1.0, 1.0)

	func _init(fighter: Object) -> void:
		_fighter = fighter
		_hands.device = PlayerPilot.KEYS

	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			_hands.free()

	func think(kite: Node3D, delta: float) -> KiteInput:
		var asked: KiteInput = _fighter.call(&"think", kite, delta)
		_held += Vector2(delta, delta)
		for axis in 2:
			var wish := asked.steer[axis]
			var key := signf(wish) if absf(wish) > (0.2 if signf(wish) == _keys[axis] else 0.4) else 0.0
			if key != _keys[axis] and _held[axis] > FINGER:
				_keys[axis] = key
				_held[axis] = 0.0
		asked.steer = _hands.steer(_keys, Vector2.ZERO, kite.get(&"model"), delta)
		return asked
