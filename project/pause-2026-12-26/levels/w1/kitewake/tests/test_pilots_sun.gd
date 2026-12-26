extends RefCounted
## Whoever hits a rival out of the sun dazzles him: open for later.surprise_open_time. From flight 6 on.

const Duel := preload("res://tests/pilots_duel.gd")
const HIGH := 1500.0
## The low sun of flight 6, in the south.
const SUN := Vector3(0.0, 0.2, 1.0)


func test_dazzled(t: Check) -> void:
	var seconds := Rules.num("later.surprise_open_time")
	for off: float in [0.0, 8.0, 20.0, 180.0]:
		var duel := _duel()
		var him := duel.rival
		_run_to(duel, Rival.GET_BEHIND)
		_strike_from(duel, off)
		duel.tick()
		if off > Rules.num("later.sun_angle"):
			t.ok(not him.open and him.state != Rival.DAZZLED, "%.0f degrees beside the sun he sees you" % off)
			duel.done()
			continue
		t.equal(him.state, Rival.DAZZLED, "%.0f degrees from the sun" % off)
		var open_for := 0
		while him.open and open_for < 600:
			open_for += 1
			_strike_from(duel, off)
			duel.tick()
		t.near(open_for * Duel.DT, seconds, 0.1, "seconds open, however often he is hit")
		t.equal(him.state, Rival.GAIN, "then he fights on")
		var again := 0
		while not him.open and again < 60 * 20:
			again += 1
			if him.state in Rival.REPOSITIONING:
				_strike_from(duel, off)
			duel.tick()
			if him.state in Rival.ATTACKING:
				break
		t.ok(again * Duel.DT > 5.0, "not again at once: after %.1f s" % (again * Duel.DT))
		duel.done()


## An attack with its pennant up goes on: the player gets no opening that he did not earn by a dodge.
func test_not_during_his_attack(t: Check) -> void:
	for state: StringName in [Rival.WARN, Rival.VOLLEY]:
		var duel := _duel()
		_run_to(duel, state)
		_strike_from(duel, 0.0)
		duel.tick()
		t.ok(duel.rival.state in Rival.ATTACKING and not duel.rival.open, "%s goes on: %s" % [state, duel.rival.state])
		duel.done()


func test_who_knows_the_rule(t: Check) -> void:
	for case: Array in [[3, {}, false], [6, {}, true], [16, {}, true], [16, {"surprise": false}, false], [3, {"surprise": true}, true]]:
		Game.start_flight("first_flight", 1)
		Game.world.flight.erase("surprise")
		Game.world.flight["order"] = case[0]
		var rival := Rival.new()
		rival.setup(case[1])
		t.equal(rival._can_be_dazzled, case[2], "flight %d, %s" % [case[0], case[1]])
		Game.to_title()
	var friend := Rival.new()
	friend.setup({"friend": true, "surprise": true})
	var duel := _duel(friend)
	for i in 30:
		duel.tick()
	_strike_from(duel, 0.0)
	duel.tick()
	t.ok(friend.state != Rival.DAZZLED, "a friend is not dazzled")
	duel.done()


## Flight 6: however well he is hit, his hull stops at half once, and what he does next is his low fight.
func test_half_hull_stops_it(t: Check) -> void:
	for rolls: bool in [false, true]:
		var him := Barnaby.new()
		him.setup({"habit_at": 0.5, "introduces_himself": false, "surprise": true})
		var duel := _duel(him)
		if rolls:
			while duel.time < 90.0 and him.roll <= 0.0:
				duel.you.hull = 1000.0
				duel.tick()
		else:
			_run_to(duel, Rival.GET_BEHIND)
			_strike_from(duel, 0.0)
			duel.him.hull = him.number(&"hull")
			duel.tick()
		t.ok(him.open, "open (roll %s): %s after %.0f s, roll %.2f, hull %.0f" % [rolls, him.state, duel.time, him.roll, duel.him.hull])
		var half := him.number(&"hull") * 0.5
		duel.you.shots = 0.0
		# As Kite does it with a hail of bolts.
		duel.him.hull = maxf(duel.him.hull - 1000.0, him.hull_floor)
		t.near(duel.him.hull, half, 0.01, "his hull stops at half")
		duel.tick()
		t.ok(not him.open and him.state == Rival.GAIN, "the opening ends: %s" % him.state)
		t.equal(him.roll, 0.0, "and so does his roll")
		t.near(duel.you.shots, Rules.num("dodge.clean_dodge_refill"), 0.5, "shots back")
		t.ok(him._is_low(), "from here he fights low")
		for i in roundi((him.number(&"turn_safe") + 0.2) / Duel.DT):
			duel.tick()
		t.equal(him.hull_floor, 0.0, "after that nothing stops his hull")
		duel.done()


## With the real crossbow: the bolt that surprises him counts once, the next ones more, and one pair of events.
func test_in_the_game(t: Check) -> void:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.flight["order"] = 6
	var rival := Barnaby.new()
	rival.setup({"introduces_himself": false})
	rival.sun = SUN.normalized()
	var him := world.add_kite(&"barnaby", rival, {"position": [0, HIGH, -60], "yaw": 0, "speed": 30})
	var shooter := Shooter.new()
	shooter.mark = him
	world.player.pilot = shooter
	world.put(world.player, {"position": [0, HIGH + 12.0, 0], "yaw": 0, "speed": 32})
	var hits: Array[float] = []
	var opened := [0, 0]
	var on_hit := func(kite: Node3D, by: Node3D, damage: float, _at: Vector3) -> void:
		if kite == him and by == world.player:
			hits.append(damage)
	var on_open := func(_kite: Node3D, _seconds: float) -> void: opened[0] += 1
	var on_close := func(_kite: Node3D) -> void: opened[1] += 1
	Events.bolt_hit.connect(on_hit)
	Events.kite_opened.connect(on_open)
	Events.kite_closed.connect(on_close)
	# The sun stays behind the shooter, as if he had taken care of it.
	for i in 150:
		var to := world.player.position - him.position
		rival.sun = Vector3(to.x, maxf(to.y, 2.0), to.z).normalized()
		await t.tree.physics_frame
	t.ok(hits.size() >= 3, "%d hits" % hits.size())
	if hits.size() >= 3:
		t.ok(hits[-1] > hits[0] * 2.0, "the first counts once, %.1f, the last more, %.1f" % [hits[0], hits[-1]])
	t.equal(opened[0], 1, "opened once")
	await t.ticks(120)
	t.equal(opened[1], 1, "closed once")
	Events.bolt_hit.disconnect(on_hit)
	Events.kite_opened.disconnect(on_open)
	Events.kite_closed.disconnect(on_close)
	Game.to_title()


## Points at the mark and shoots.
class Shooter:
	extends RefCounted
	var mark: Node3D

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var asked := KiteInput.new()
		var model: FlightModel = kite.get(&"model")
		var far := kite.position.distance_to(mark.position)
		var to: Vector3 = mark.position + mark.velocity * far / Rules.num("player_arms.bolt_speed") - kite.position
		var ahead := -kite.basis.z
		asked.steer = Vector2(Vector2(ahead.x, ahead.z).angle_to(Vector2(to.x, to.z)),
				asin(clampf(to.normalized().y, -1.0, 1.0)) - model.pitch) * 5.0
		asked.fire = ahead.angle_to(to) < 0.1
		return asked


func _duel(rival: Rival = null) -> Duel:
	if rival == null:
		rival = Rival.new()
		rival.introduces_himself = false
	rival.sun = SUN.normalized()
	return Duel.new("beginner", Duel.WAIT, false, 2, rival)


## As if a bolt had come from 100 m away, so many degrees beside the sun.
func _strike_from(duel: Duel, off: float) -> void:
	duel.him.hull = 1000.0
	duel.you.hull = 1000.0
	duel.rival.struck_from(duel.him.position + SUN.normalized().rotated(Vector3.UP, deg_to_rad(off)) * 100.0)


func _run_to(duel: Duel, state: StringName) -> void:
	while duel.time < 90.0 and duel.rival.state != state:
		duel.you.hull = 1000.0
		duel.tick()
