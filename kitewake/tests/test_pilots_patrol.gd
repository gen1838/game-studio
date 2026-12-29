extends RefCounted
## Maud's patrol: whom its lamps find, and whom not.

const HIGH := 1500.0


## Flies straight and level where he points, and rings when told.
class Straight:
	extends RefCounted
	var bell := false
	var dive := 0.0

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var asked := KiteInput.new()
		var model: FlightModel = kite.get(&"model")
		asked.steer = Vector2(0.0, (-dive - model.pitch) * 3.0)
		asked.bell = bell
		bell = false
		return asked


class Behind:
	extends RefCounted
	var leader: Node3D
	var back := 60.0

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var wish := Steering.toward(kite, leader.position - leader.basis.z * 40.0)
		wish.z = 1.0 if kite.position.distance_to(leader.position) < back + 10.0 and kite.get(&"speed") > 18.0 else 0.0
		return Steering.ask(kite, wish)


class White:
	extends Node

	func sample_air(at: Vector3, out: Air) -> void:
		out.cloud = 1.0 if at.z < -120.0 and at.z > -400.0 else 0.0


func test_flies_its_path(t: Check) -> void:
	var him := _start({"path": [[0, HIGH, -400], [300, HIGH, -700], [0, HIGH, -1000]]}, Vector3(0.0, HIGH - 700.0, 900.0))
	var kite := Game.world.kites()[1]
	var nearest := [INF, INF, INF]
	var fastest := 0.0
	for i in 60 * 50:
		await t.tree.physics_frame
		for k in 3:
			nearest[k] = minf(nearest[k], kite.position.distance_to(him.path[k]))
		if i > 300:
			fastest = maxf(fastest, kite.speed)
	t.ok(nearest.max() < 60.0, "past every point of his path: %s" % [nearest])
	t.near(fastest, Rules.num("follow.patrol_speed"), 2.0, "speed")
	t.equal(him.state, Patrol.FLYING, "nobody there")
	Game.to_title()


## In the light in front: caught after seen_time. Beside, behind, far off or in cloud: never.
func test_who_is_seen(t: Check) -> void:
	for case: Array in [["in front", Vector3(0, 0, -150), false, true], ["behind", Vector3(0, 0, 80), false, false],
			["beside", Vector3(150, 0, 0), false, false], ["far off", Vector3(0, 0, -320), false, false], ["in cloud", Vector3(0, 0, -200), true, false]]:
		var him := _start({}, Vector3(0.0, HIGH, 0.0) + case[1])
		var white: Node = null
		if case[2]:
			white = White.new()
			Air.source = white
		var caught := INF
		var looked := INF
		for i in 60 * 3:
			await t.tree.physics_frame
			# Both hang still, so that only the lamp decides.
			_hold(Vector3(0.0, HIGH, 0.0), Game.world.kites()[1])
			_hold(Vector3(0.0, HIGH, 0.0) + case[1], Game.world.player)
			him._turned = 0.0
			if him.state == Patrol.LOOKING:
				looked = minf(looked, i / 60.0)
			if him.state == Patrol.CAUGHT:
				caught = minf(caught, i / 60.0)
		if case[3]:
			t.near(caught, Rules.num("follow.seen_time"), 0.2, "%s: caught" % case[0])
			t.ok(looked < 0.2, "and he hesitates before: %.1f s" % looked)
		else:
			t.ok(him.sees == 0.0, "%s: seen %.2f" % [case[0], him.sees])
		if white != null:
			Air.source = null
			white.free()
		Game.to_title()


## "Lamps shine forward. Stay behind the last one."
func test_behind_the_last(t: Check) -> void:
	var him := _start({"path": [[0, HIGH, -500], [250, HIGH, -900], [0, HIGH, -1400]], "loop": false}, Vector3(0.0, HIGH, 70.0))
	var you := Behind.new()
	you.leader = Game.world.kites()[1]
	Game.world.player.pilot = you
	var most := 0.0
	var farthest := 0.0
	for i in 60 * 40:
		await t.tree.physics_frame
		most = maxf(most, him.sees)
		farthest = maxf(farthest, Game.world.player.position.distance_to(you.leader.position))
	t.equal(most, 0.0, "never seen behind him, at most %.0f m away" % farthest)
	Game.to_title()


## The lamp sweeps, turns no faster than it may, and goes to where a bell rang.
func test_lamp(t: Check) -> void:
	var him := _start({}, Vector3(250.0, HIGH, 100.0))
	var widest := 0.0
	var fastest := 0.0
	var before := him.lamp_way
	for i in 60 * 14:
		await t.tree.physics_frame
		_hold(Vector3(0.0, HIGH, 0.0), Game.world.kites()[1])
		_hold(Vector3(250.0, HIGH, 100.0), Game.world.player)
		fastest = maxf(fastest, rad_to_deg(before.angle_to(him.lamp_way)) * 60.0)
		before = him.lamp_way
		widest = maxf(widest, absf(him._turned))
	t.near(widest, 45.0, 2.0, "sweeps to both sides")
	t.ok(fastest < Rules.num("follow.lamp_turn") * 1.3 + 1.0, "turns by %.0f degrees a second" % fastest)
	t.equal(him.sees, 0.0, "beside him you are not seen")
	Events.bell_rung.emit(Game.world.player, Game.world.player.position)
	var nearest := INF
	for i in 60 * 8:
		await t.tree.physics_frame
		_hold(Vector3(0.0, HIGH, 0.0), Game.world.kites()[1])
		_hold(Vector3(250.0, HIGH, 100.0), Game.world.player)
		nearest = minf(nearest, rad_to_deg(him.lamp_way.angle_to(Game.world.player.position - Vector3(0.0, HIGH, 0.0))))
	t.ok(nearest < 15.0, "your bell draws the lamp to %.0f degrees from you" % nearest)
	Game.to_title()


## Vesna looks back, her lamp crosses you, and she says nothing.
func test_kind_to_you(t: Check) -> void:
	var him := _start({"kind": true, "looks": "back"}, Vector3(0.0, HIGH, 80.0))
	var lit := 0
	for i in 60 * 20:
		await t.tree.physics_frame
		_hold(Vector3(0.0, HIGH, 0.0), Game.world.kites()[1])
		_hold(Vector3(0.0, HIGH, 80.0), Game.world.player)
		lit += int(him.is_lit(Game.world.player.position))
	t.ok(lit > 60, "her lamp crosses you for %.1f s" % (lit / 60.0))
	t.ok(him.sees == 0.0 and him.state == Patrol.FLYING, "and nothing happens")
	Game.to_title()


## Vesna's mirror: behind her you are seen only while she looks, and a glint says when.
func test_mirror(t: Check) -> void:
	var him := _start({"looks": "back", "lamp": false}, Vector3(0.0, HIGH, 100.0))
	var glints: Array[float] = []
	var clock := [0.0]
	him.mirror_glints.connect(func() -> void: glints.append(clock[0]))
	var begins := INF
	var looked := 0
	for i in 60 * 16:
		clock[0] = i / 60.0
		await t.tree.physics_frame
		him.sees = minf(him.sees, 0.5)
		_hold(Vector3(0.0, HIGH, 0.0), Game.world.kites()[1])
		_hold(Vector3(0.0, HIGH, 100.0), Game.world.player)
		if him.sees > 0.0 and begins == INF:
			begins = clock[0]
		looked += int(him.looking_now)
	t.equal(glints.size(), 2, "one glint for each look")
	t.near(begins - glints[0], Rules.num("follow.mirror_warning"), 0.15, "seconds from the glint to the look")
	t.near(looked / 60.0, 2.0 * Rules.num("follow.mirror_look"), 0.2, "seconds of looking in two turns")
	Game.to_title()


## "around" finds you behind him too, in one turn of the lamp. A step may change it.
func test_around(t: Check) -> void:
	var him := _start({"looks": "around"}, Vector3(0.0, HIGH, 100.0))
	var found := INF
	for i in 60 * 26:
		await t.tree.physics_frame
		_hold(Vector3(0.0, HIGH, 0.0), Game.world.kites()[1])
		_hold(Vector3(0.0, HIGH, 100.0), Game.world.player)
		if him.sees > 0.0:
			found = minf(found, i / 60.0)
	t.ok(found < 24.0, "found behind him after %.0f s" % found)
	Game.to_title()


func _start(entry: Dictionary, you: Vector3) -> Patrol:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.player.pilot = Straight.new()
	world.put(world.player, {"position": [you.x, you.y, you.z], "yaw": 0, "speed": 30})
	var him := Patrol.new()
	him.setup(entry)
	world.add_kite(&"lamp", him, {"position": [0, HIGH, 0], "yaw": 0, "speed": 26})
	return him


func _hold(at: Vector3, kite: Node3D) -> void:
	kite.model.position = at
	kite.position = at
	kite.model.speed = 26.0


## Rock hides you as cloud does, and only while it is between. The light ends where the rock begins.
func test_rock(t: Check) -> void:
	for case: Array in [["rock between", -75.0, 0.0, false], ["rock beside", -75.0, 60.0, true], ["rock behind you", -200.0, 0.0, true]]:
		var you := Vector3(0.0, HIGH, -150.0)
		var him := _start({}, you)
		var rock := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		(shape.shape as BoxShape3D).size = Vector3(40.0, 40.0, 10.0)
		rock.add_child(shape)
		rock.collision_layer = Patrol.LAND
		Game.world.add_child(rock)
		rock.global_position = Vector3(case[2], HIGH, case[1])
		var kite := Game.world.kites()[1]
		for i in 60 * 2:
			await t.tree.physics_frame
			_hold(Vector3(0.0, HIGH, 0.0), kite)
			_hold(you, Game.world.player)
			him._turned = 0.0
		t.equal(him.state == Patrol.CAUGHT or him.sees > 0.5, case[3], "%s: seen %.2f, %s" % [case[0], him.sees, him.state])
		var reach := him.reach_along(Vector3.FORWARD)
		t.near(reach, -case[1] - 5.0 if case[2] == 0.0 else him.lamp_reach, 1.0, "%s: how far the light goes" % case[0])
		Game.to_title()


## A small cloud hides you wherever it is between the two, and the light ends at its edge.
func test_small_cloud(t: Check) -> void:
	var him := _start({}, Vector3(0.0, HIGH, -200.0))
	await t.ticks(2)
	var kite := Game.world.kites()[1]
	_hold(Vector3(0.0, HIGH, 0.0), kite)
	him.lamp_way = Vector3.FORWARD
	var puff := Puff.new()
	Air.source = puff
	var missed: Array[float] = []
	for from in range(10, 185, 7):
		puff.from = from
		if him.is_lit(Vector3(0.0, HIGH, -200.0)) or absf(him.reach_along(Vector3.FORWARD) - from) > 1.0:
			missed.append(from)
	t.equal(missed, [] as Array[float], "12 m of cloud hides, wherever it begins")
	var before := Time.get_ticks_usec()
	for i in 170:
		him.reach_along(Vector3.FORWARD.rotated(Vector3.UP, i * 0.001))
	print("NOTE 170 looks along the light, one second of drawing: %.1f ms" % ((Time.get_ticks_usec() - before) / 1000.0))
	Air.source = null
	puff.free()
	Game.to_title()


class Puff:
	extends Node
	var from := 0.0

	func sample_air(at: Vector3, out: Air) -> void:
		out.cloud = 1.0 if -at.z >= from and -at.z <= from + 12.0 else 0.0


## The picture of the light may ask before his first tick, and after his kite has gone.
func test_asked_at_any_time(t: Check) -> void:
	var you := Vector3(0.0, HIGH, -100.0)
	var alone := Patrol.new()
	t.ok(not alone.is_lit(you) and alone.reach_along(Vector3.FORWARD) == 0.0, "without a kite no light")
	var him := _start({}, you)
	t.equal(him._kite, null, "his first tick is still to come")
	t.ok(not him.is_lit(you) and him.reach_along(Vector3.FORWARD) == 0.0, "before it no light")
	await t.ticks(3)
	t.ok(him.reach_along(Vector3.FORWARD) > 0.0 and him.is_lit(Game.world.player.position), "after it he shines")
	Game.world.remove_kite(Game.world.kites()[1])
	him.is_lit(you)
	him.reach_along(Vector3.FORWARD)
	await t.ticks(3)
	t.ok(not is_instance_valid(him._kite), "the kite is gone")
	t.ok(not him.is_lit(you) and him.reach_along(Vector3.FORWARD) == 0.0, "and its light with it")
	Game.to_title()
