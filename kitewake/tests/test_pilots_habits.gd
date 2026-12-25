extends RefCounted
## What a flight can switch on for a rival: waits_above, comes_to_bell, guards. See `habit` in rival.gd.

const Duel := preload("res://tests/pilots_duel.gd")
## Enough that one missed whistle does not decide it.
const FIGHTS := 20


## Flies level and turns as hard as it is told, -1 to 1. Does nothing about a pennant.
class Turning:
	extends RefCounted
	var turn := 0.0

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var asked := KiteInput.new()
		var model: FlightModel = kite.get(&"model")
		asked.steer = Vector2(turn, -model.pitch * 3.0 - (0.1 if model.speed < 22.0 else 0.0))
		return asked


## Nobody may get rid of him by turning steadily, as people do in warm air.
func test_circling_is_no_hiding_place(t: Check) -> void:
	for turn: float in [0.05, 0.1, 0.15, 0.2, 0.27, 0.35, 0.5, 0.7, 0.9]:
		var longest := 0.0
		var attacks := 0
		for i in 4:
			var duel := _duel({}, "beginner", Duel.WAIT, i + 1)
			var you := Turning.new()
			you.turn = turn
			duel.you.pilot = you
			# High up: in the tightest turns he sinks, and below the cloud nobody follows.
			duel.you.put(Vector3(0.0, 500.0, 0.0), i * 1.5, 34.0)
			while duel.time < 150.0:
				duel.you.hull = 100.0
				duel.tick()
			attacks += duel.attacks.size()
			longest = maxf(longest, maxf(duel.quiet, duel.time - (duel.attacks[-1] if not duel.attacks.is_empty() else 0.0)))
			duel.done()
		print("TURN %.2f: %.1f attacks in 150 s, longest silence %.0f s" % [turn, attacks / 4.0, longest])
		t.ok(longest < 60.0, "turning by %.2f: silent for %.0f s" % [turn, longest])


func test_waits_above_you(t: Check) -> void:
	var duel := _duel({"habit": "waits_above"})
	var lowest := INF
	while duel.attacks.is_empty() and duel.time < 60.0:
		duel.tick()
		if duel.rival.state == Rival.WAIT and duel.time > 15.0:
			lowest = minf(lowest, duel.him.position.y - duel.you.position.y)
	t.ok(lowest > 65.0, "he waits high: at least %.0f m above" % lowest)
	t.ok(duel.time > duel.rival.number(&"wait_time") and duel.time < 50.0, "the first pennant after %.0f s" % duel.time)
	duel.done()


## With warm air in the flight he shows where to climb, and never waits above the end of the lift.
func test_waits_over_warm_air(t: Check) -> void:
	var middle := Vector3(Duel.WarmSky.MIDDLE.x, 0.0, Duel.WarmSky.MIDDLE.z)
	var under := Duel.WarmSky.TOP - Rules.num("first_rival.wait_under_top")
	for up: float in [0.0, 100.0]:
		var duel := _duel({"habit": "waits_above"})
		duel.rival.warm_air = Duel.WarmSky.AIR
		# Round the column at a distance, at one height.
		var you := Turning.new()
		you.turn = 0.35
		duel.you.pilot = you
		duel.you.put(Vector3(0.0, 150.0 + up, 0.0), 0.0, 34.0)
		duel.tick()
		var why := [""]
		duel.rival.state_changed.connect(func(from: StringName, _to: StringName, reason: String) -> void:
			if from == Rival.WAIT and why[0] == "":
				why[0] = reason)
		if up > 0.0:
			_run(duel, 0.5)
			t.equal(why[0], "you came up to him", "a player who is already as high as the air allows is not left waiting")
		else:
			_run(duel, 14.0)
			var off := duel.him.position - middle
			t.equal(duel.rival.state, Rival.WAIT, "he waits")
			t.ok(Vector2(off.x, off.z).length() < 100.0, "over the nearest warm air, not the sinking or the far one: %.0f m off" % Vector2(off.x, off.z).length())
			t.ok(duel.him.position.y > 200.0 and duel.him.position.y < under + 15.0, "high, but below its top: %.0f m" % duel.him.position.y)
		duel.done()


## Who climbs is done sooner than who does as he did at first. 20 s was the design limit; measured about 11 s on the
## new model. Design decides again before any flight uses this habit.
func test_climbing_is_rewarded(t: Check) -> void:
	var before := Air.source
	var sky := Duel.WarmSky.new()
	Air.source = sky
	var times := {}
	var why := [0]
	for plan: StringName in [Duel.WAIT, Duel.WARM]:
		var all: Array[float] = []
		for i in FIGHTS:
			var duel := _duel({"habit": "waits_above", "start_hull": 0.5}, "beginner", plan, i + 1)
			duel.rival.warm_air = Duel.WarmSky.AIR
			duel.rival.state_changed.connect(func(from: StringName, _to: StringName, reason: String) -> void:
				why[0] += int(plan == Duel.WARM and from == Rival.WAIT and reason == "you came up to him"))
			duel.fight()
			all.append(duel.time)
			duel.done()
		all.sort()
		times[plan] = all[FIGHTS / 2]
	Air.source = before
	sky.free()
	t.ok(why[0] >= FIGHTS, "he came because the player had climbed: %d times" % why[0])
	t.ok(times[Duel.WARM] < times[Duel.WAIT] - 5.0, "a beginner who climbs takes %.0f s, one who waits %.0f s" % [times[Duel.WARM], times[Duel.WAIT]])


## He has no dive left for somebody who climbed to him, so he is open even after a volley that hit.
func test_open_after_an_attack_without_a_dive(t: Check) -> void:
	for climbs: bool in [true, false]:
		var duel := _duel({"habit": "waits_above"})
		duel.person.slips = false
		duel.person.skill = duel.person.skill.duplicate()
		duel.person.skill["wander"] = 0.0
		var open_for := 0.0
		var moved := false
		while duel.time < 90.0 and (duel.attacks.is_empty() or duel.rival.state != Rival.GAIN):
			if climbs and not moved and duel.time > 12.0 and duel.rival.state == Rival.WAIT:
				moved = true
				duel.you.put(duel.you.position + Vector3.UP * 60.0, 0.0, 34.0)
			duel.tick()
			open_for += Duel.DT * int(duel.rival.open)
		t.ok(duel.lost[0] > duel.rival.bolt_damage(), "his volley hit: %.0f" % duel.lost[0])
		if climbs:
			t.ok(open_for >= duel.rival.number(&"no_dive_open_time") - 0.1, "open for %.1f s although he hit" % open_for)
		else:
			t.equal(open_for, 0.0, "no opening when his time ran out and he hit")
		duel.done()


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


## One good opening must not skip his second turn.
func test_second_turn_ends_the_opening(t: Check) -> void:
	for habit: String in ["waits_above", "comes_to_bell"]:
		var duel := _duel({"habit": habit, "habit_at": 0.5, "place": [250, 220, -100]}, "expert")
		var half := duel.rival.number(&"hull") * 0.5
		while duel.time < 60.0 and not duel.rival.open:
			duel.tick()
		duel.him.hull = half + 1.0
		duel.you.shots = 0.0
		var before := duel.him.hull
		# What Kite does with a bolt.
		duel.him.hull = maxf(duel.him.hull - 40.0, minf(duel.him.hull, duel.rival.hull_floor))
		t.ok(before > half and is_equal_approx(duel.him.hull, half), "%s: his hull stops at half, at %.0f" % [habit, duel.him.hull])
		duel.you.pilot = Turning.new()
		duel.tick()
		t.ok(not duel.rival.open, "the opening is over")
		t.ok(duel.you.shots >= Rules.num("dodge.clean_dodge_refill") - 0.01, "you get shots back: %.1f" % duel.you.shots)
		var height := duel.him.position.y
		_run(duel, 1.0)
		t.near(duel.rival.hull_floor, half, 0.01, "bolts in the air do nothing")
		_run(duel, 3.0)
		t.equal(duel.rival.hull_floor, 0.0, "but not for long")
		t.ok(duel.him.position.y > height + 5.0, "he climbs away: %.0f m" % (duel.him.position.y - height))
		_run(duel, 2.0)
		t.equal(duel.rival.state, Rival.WAIT, "and his habit begins")
		duel.done()


## The same with the real kite, as bolts do it.
func test_second_turn_in_the_game(t: Check) -> void:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.put(world.player, {"position": [0, 1500, 0]})
	var pilot := Rival.new()
	pilot.introduces_himself = false
	pilot.setup({"habit": "waits_above", "habit_at": 0.5})
	var rival := world.add_kite(&"rival", pilot, {"position": [40, 1580, -120]})
	await t.ticks(3)
	var half := pilot.number(&"hull") * 0.5
	var hulls: Array[float] = []
	var changed := func(kite: Node3D, hull: float) -> void:
		if kite == rival:
			hulls.append(hull)
	Events.hull_changed.connect(changed)
	pilot._open_up(4.0)
	world.player.shots = 0.0
	for i in 12:
		rival.lose_hull(20.0, "bolt")
	t.ok(not hulls.is_empty() and is_equal_approx(hulls.min(), half), "nobody hears of less than half: %s" % [hulls])
	await t.ticks(2)
	t.ok(not pilot.open and pilot.state == Rival.GAIN, "he breaks off: %s" % pilot.state)
	t.ok(world.player.shots >= Rules.num("dodge.clean_dodge_refill") - 0.01, "shots back: %.1f" % world.player.shots)
	await t.ticks(ceili((pilot.number(&"turn_safe") + 0.2) * 60.0))
	rival.lose_hull(20.0, "bolt")
	t.near(rival.hull, half - 20.0, 0.01, "afterwards bolts count again")
	Events.hull_changed.disconnect(changed)
	Game.to_title()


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
