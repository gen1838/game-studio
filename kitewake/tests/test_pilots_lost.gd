extends RefCounted
## Barnaby lost in cloud: how he calls, answers, bolts once, is found, and is a follower afterwards.

const HIGH := 1500.0
const PLACE := Vector3(0.0, HIGH, -700.0)


class White:
	extends Node

	func sample_air(at: Vector3, out: Air) -> void:
		out.cloud = 1.0 if at.distance_to(PLACE) < 260.0 else 0.0


## Flies to where he heard the last bell, and rings every few seconds. He does not look.
class Searcher:
	extends RefCounted
	var towards := Vector3.INF
	var rings := true
	var _time := 0.0

	func think(kite: Node3D, delta: float) -> KiteInput:
		_time += delta
		var asked := KiteInput.new()
		var model: FlightModel = kite.get(&"model")
		var to := (towards if towards.is_finite() else PLACE) - kite.position
		var ahead := -kite.basis.z
		asked.steer = Vector2(Vector2(ahead.x, ahead.z).angle_to(Vector2(to.x, to.z)) * 2.0,
				(clampf(to.y * 0.02, -0.3, 0.15 if model.speed > 24.0 else 0.0) - model.pitch) * 3.0).limit_length(1.0)
		asked.spread = 0.5 if model.speed > 28.0 else 0.0
		asked.bell = rings and fmod(_time, 5.0) < delta
		return asked


func test_calls_and_answers(t: Check) -> void:
	var you := Searcher.new()
	var lost := _start(you)
	you.rings = false
	var him: Node3D = Game.world.kites()[1]
	Game.world.put(Game.world.player, {"position": [0, HIGH, -380]})
	Game.world.player.pilot = Still.new()
	var rung: Array[int] = []
	var answered: Array[int] = []
	var clock := [0]
	var on_ring := func(kite: Node3D, _at: Vector3) -> void:
		if kite == him:
			rung.append(clock[0])
	var on_answer := func(kite: Node3D, _at: Vector3, lies: bool) -> void:
		if kite == him and not lies:
			answered.append(clock[0])
	Events.bell_rung.connect(on_ring)
	Events.bell_answered.connect(on_answer)
	for i in 300:
		clock[0] = i
		await t.tree.physics_frame
	t.ok(rung.size() >= 4 and rung.size() <= 7, "alone he rings much too fast: %d times in 5 s" % rung.size())
	t.ok(rung.size() < 2 or rung[1] - rung[0] >= 30, "never more than two flashes a second")
	var waits: Array[float] = []
	for k in 3:
		rung.clear()
		answered.clear()
		Events.bell_rung.emit(Game.world.player, him.position + Vector3(300.0, 0.0, 0.0))
		for i in 200:
			clock[0] = i
			await t.tree.physics_frame
		t.equal(answered.size(), 1, "one answer to one ring (%s, %s, %.0f m away)" % [lost.state, Game.phase, him.position.distance_to(Game.world.player.position)])
		waits.append(answered[0] / 60.0 if not answered.is_empty() else -1.0)
		t.ok(rung.is_empty(), "and no other bell meanwhile")
	for k in 3:
		t.near(waits[k], 2.0 - k, 0.1, "answer %d" % (k + 1))
	t.equal(lost.answers, 3, "he counts them")
	Events.bell_rung.disconnect(on_ring)
	Events.bell_answered.disconnect(on_answer)
	_stop()


## A searcher who follows only the sound finds him, after one bolt, and brings him out in his wake.
func test_found_by_ear(t: Check) -> void:
	for k in 4:
		var you := Searcher.new()
		var lost := _start(you, k * 1.6)
		var him: Node3D = Game.world.kites()[1]
		var states: Array[StringName] = []
		lost.state_changed.connect(func(_from: StringName, to: StringName, _why: String) -> void: states.append(to))
		var hear := func(kite: Node3D, at: Vector3, _lies := false) -> void:
			if kite == him:
				you.towards = at
		Events.bell_rung.connect(hear)
		Events.bell_answered.connect(hear)
		var seconds := 0.0
		var farthest := 0.0
		while lost.state != Lost.FOUND and seconds < 120.0:
			await t.tree.physics_frame
			seconds += 1.0 / 60.0
			farthest = maxf(farthest, him.position.distance_to(PLACE))
		print("LOST found by ear after %.0f s, answers %d, at most %.0f m from his place" % [seconds, lost.answers, farthest])
		t.equal(states, [Lost.BOLTING, Lost.CALLING, Lost.FOUND] as Array[StringName], "he bolts once and is found")
		t.ok(farthest < 262.0, "and never leaves the cloud: %.0f m" % farthest)
		Events.bell_rung.disconnect(hear)
		Events.bell_answered.disconnect(hear)

		# What the flight does then.
		var follower := Follower.new()
		follower.setup({"behind": "player", "torn": true})
		him.pilot = follower
		you.rings = false
		# Out of the cloud, level: his torn wing cannot climb.
		you.towards = him.position + (-Game.world.player.basis.z * Vector3(1.0, 0.0, 1.0)).normalized() * 3000.0
		for i in 60 * 24:
			await t.tree.physics_frame
			if i % 120 == 0 and OS.get_environment("KITEWAKE_V") != "":
				print("LOST %d %d s %s gap %.0f v %.0f you %.0f y %.0f" % [k, i / 60, follower.state, follower.gap, him.speed, Game.world.player.speed, Game.world.player.position.y - him.position.y])
		t.ok(follower.state == Follower.WITH, "he comes with you: %s, gap %.0f m" % [follower.state, follower.gap])
		_stop()


## Levels saw it: somebody who only circles and rings, and does not look for him. He comes in the end.
func test_ringing_brings_him(t: Check) -> void:
	for off: Vector3 in [Vector3(90.0, 0.0, 80.0), Vector3(-140.0, -60.0, 0.0), Vector3(0.0, 40.0, 150.0)]:
		var lost := _start(Still.new())
		var world := Game.world
		lost._bolted = true
		world.put(world.player, {"position": [PLACE.x + off.x, PLACE.y + off.y, PLACE.z + off.z], "yaw": 0, "speed": 30})
		var seconds := 0.0
		while lost.state != Lost.FOUND and seconds < 120.0:
			await t.tree.physics_frame
			seconds += 1.0 / 60.0
			if fmod(seconds, 4.0) < 1.0 / 60.0:
				Events.bell_rung.emit(world.player, world.player.position)
		t.ok(seconds < 60.0, "from %s away he is found after %.0f s" % [off, seconds])
		_stop()


## Circles where he is.
class Still:
	extends RefCounted
	func think(_kite: Node3D, _delta: float) -> KiteInput:
		var asked := KiteInput.new()
		asked.steer = Vector2(0.6, 0.0)
		return asked


var _white: Node = null


func _start(you: Object, yaw := 0.0) -> Lost:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.flight["wake"] = true
	_white = White.new()
	Air.source = _white
	world.put(world.player, {"position": [350.0 * sin(yaw), HIGH, PLACE.z + 350.0 * cos(yaw)], "yaw": 0, "speed": 30})
	world.player.pilot = you
	var lost := Lost.new()
	lost.setup({"place": [PLACE.x, PLACE.y, PLACE.z]})
	world.add_kite(&"barnaby", lost, {"position": [PLACE.x, PLACE.y, PLACE.z + 40.0], "yaw": 90, "speed": 26})
	return lost


func _stop() -> void:
	Air.source = null
	_white.free()
	Game.to_title()
