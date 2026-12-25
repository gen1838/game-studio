extends RefCounted
## What a flight can switch on for a rival: waits_above, comes_to_bell, guards. See `habit` in rival.gd.

const Duel := preload("res://tests/pilots_duel.gd")


## Flies level and turns as hard as it is told, -1 to 1. Does nothing about a pennant.
class Turning:
	extends RefCounted
	var turn := 0.0

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var asked := KiteInput.new()
		var model: FlightModel = kite.get(&"model")
		asked.steer = Vector2(turn, -model.pitch * 3.0 - (0.1 if model.speed < 22.0 else 0.0))
		return asked


func test_waits_above_you(t: Check) -> void:
	var duel := _duel({"habit": "waits_above"})
	var lowest := INF
	while duel.attacks.is_empty() and duel.time < 60.0:
		duel.tick()
		if duel.rival.state == Rival.WAIT and duel.time > 15.0:
			lowest = minf(lowest, duel.him.position.y - duel.you.position.y)
	t.ok(lowest > 80.0, "he waits high: at least %.0f m above" % lowest)
	t.ok(duel.time > duel.rival.number(&"wait_time") and duel.time < 50.0, "the first pennant after %.0f s" % duel.time)
	duel.done()


## Flight 3's second turn: who climbs is done at least 20 s before who does as he did at first.
func test_climbing_is_rewarded(t: Check) -> void:
	var before := Air.source
	var sky := Duel.WarmSky.new()
	Air.source = sky
	var times := {}
	var why := [0]
	for plan: StringName in [Duel.WAIT, Duel.WARM]:
		times[plan] = 0.0
		for i in 6:
			var duel := _duel({"habit": "waits_above", "start_hull": 0.5}, "beginner", plan, i + 1)
			duel.rival.state_changed.connect(func(from: StringName, _to: StringName, reason: String) -> void:
				why[0] += int(plan == Duel.WARM and from == Rival.WAIT and reason == "you came up to him"))
			duel.fight()
			times[plan] += duel.time / 6.0
			duel.done()
	Air.source = before
	sky.free()
	t.ok(why[0] >= 6, "he came because the player had climbed: %d times" % why[0])
	t.ok(times[Duel.WARM] < times[Duel.WAIT] - 20.0, "climbing takes %.0f s, waiting %.0f s" % [times[Duel.WARM], times[Duel.WAIT]])


func test_habit_from_half_hull(t: Check) -> void:
	var duel := _duel({"habit": "waits_above", "habit_at": 0.5})
	var waited := [0]
	duel.rival.state_changed.connect(func(_from: StringName, to: StringName, _why: String) -> void: waited[0] += int(to == Rival.WAIT))
	while duel.attacks.size() < 1:
		duel.tick()
	t.equal(waited[0], 0, "not before half hull")
	duel.him.hull = duel.rival.number(&"hull") * 0.5
	_run(duel, 25.0)
	t.equal(waited[0], 1, "from half hull on")
	duel.done()
	duel = _duel({"start_hull": 0.5})
	duel.tick()
	t.near(duel.him.hull, 75.0, 0.01, "half a hull after a checkpoint")
	duel.done()


func test_comes_to_your_bell(t: Check) -> void:
	var duel := _duel({"habit": "comes_to_bell", "place": [250, 220, -100]})
	var you := Turning.new()
	duel.you.pilot = you
	you.turn = 0.45
	t.ok(Events.bell_rung.is_connected(duel.rival._on_bell_rung), "he hears bells")
	_run(duel, 40.0)
	t.equal(duel.rival.state, Rival.WAIT, "silent while nobody rings")
	t.ok(duel.him.position.distance_to(duel.rival.place) < 160.0, "at his place")
	duel.rival._on_bell_rung(duel.him, duel.you.position)
	_run(duel, 1.0)
	t.equal(duel.rival.state, Rival.WAIT, "another kite's bell is not yours")
	duel.rival._on_bell_rung(duel.you, duel.rival.place + Vector3(900.0, 0.0, 0.0))
	_run(duel, 1.0)
	t.equal(duel.rival.state, Rival.WAIT, "too far to hear")
	duel.rival._on_bell_rung(duel.you, duel.you.position)
	_run(duel, 1.0)
	t.ok(duel.rival.state != Rival.WAIT, "he comes when you ring")
	you.turn = 0.0
	_run(duel, 40.0)
	t.ok(duel.attacks.size() > 0, "and attacks")
	duel.done()


func test_guards_a_place(t: Check) -> void:
	var duel := _duel({"habit": "guards", "place": [0, 200, -700]})
	var you := Turning.new()
	duel.you.pilot = you
	you.turn = 0.45
	_run(duel, 50.0)
	t.equal(duel.attacks.size(), 0, "you are far from what he guards")
	t.ok(duel.him.position.distance_to(duel.rival.place) < 160.0, "he is %.0f m from it" % duel.him.position.distance_to(duel.rival.place))

	# A bell draws him off, although you are out of his reach.
	var bell := Vector3(0.0, 180.0, -380.0)
	duel.rival._on_bell_rung(duel.you, bell)
	var nearest := INF
	for i in 60 * 14:
		duel.tick()
		nearest = minf(nearest, duel.him.position.distance_to(bell))
	t.ok(nearest < 130.0, "the bell drew him to %.0f m from it" % nearest)
	_run(duel, 25.0)
	t.ok(duel.him.position.distance_to(duel.rival.place) < 160.0, "then he goes back")

	# Now straight through the place.
	duel.you.put(Vector3(0.0, 180.0, -300.0), 0.0, 34.0)
	you.turn = 0.0
	var chased := false
	for i in 60 * 12:
		duel.tick()
		chased = chased or duel.rival.state == Rival.GET_BEHIND
	t.ok(chased, "you came near: he turns on you")
	duel.you.put(Vector3(0.0, 180.0, 600.0), 0.0, 34.0)
	you.turn = 0.45
	_run(duel, 40.0)
	t.equal(duel.rival.state, Rival.WAIT, "you left: he lets you go")
	t.ok(duel.him.position.distance_to(duel.rival.place) < 160.0, "and is back")
	duel.done()


func test_wrong_words_are_refused(t: Check) -> void:
	var pilot := Rival.new()
	pilot.setup({"habit": "sleeps"})
	t.equal(t.errors().size(), 1, "an unknown habit is an error")
	t.equal(pilot.habit, &"", "and is not used")
	pilot.setup({"habit": "guards"})
	t.equal(t.errors().size(), 1, "guarding nothing is an error")


func _duel(entry: Dictionary, who := "beginner", plan := Duel.WAIT, seed_value := 1) -> Duel:
	var pilot := Rival.new()
	pilot.introduces_himself = false
	pilot.setup(entry)
	return Duel.new(who, plan, true, seed_value, pilot)


func _run(duel: Duel, seconds: float) -> void:
	for i in roundi(seconds / Duel.DT):
		duel.tick()
