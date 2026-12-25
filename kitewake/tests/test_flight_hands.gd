extends RefCounted
## From gamepad, keys and mouse to a KiteInput.

const TICK := 1.0 / 60.0

var _still := Air.new()


func test_stick_shape(t: Check) -> void:
	t.equal(PlayerPilot.shape_stick(Vector2(0.08, -0.08)), Vector2.ZERO, "a worn stick at rest")
	t.near(PlayerPilot.shape_stick(Vector2(0.96, 0.0)).x, 1.0, 0.001, "the rim is a full turn")
	t.ok(PlayerPilot.shape_stick(Vector2(0.13, 0.0)).x < 0.01, "nothing jumps at the edge of the dead zone")
	var last := 0.0
	for i in range(12, 96):
		var now := PlayerPilot.shape_stick(Vector2(-i * 0.01, 0.0)).x
		t.ok(now <= last, "more stick never means less turn (%d)" % i)
		last = now
	t.near(PlayerPilot.shape_stick(Vector2(0.98, 0.10)).y, 0.0, 0.001, "a thumb 6 degrees off does not climb")
	var both := PlayerPilot.shape_stick(Vector2(0.7, 0.7))
	t.ok(both.x > 0.6 and both.y > 0.6, "a diagonal is still one: %s" % both)
	t.near(PlayerPilot.shape_stick(Vector2(1.0, 1.0)).length(), 1.0, 0.16, "never more than the rim")


func test_answers_at_once(t: Check) -> void:
	# From a full stick to half of the full turn, counted in ticks.
	var m := FlightModel.new()
	var pilot := PlayerPilot.new()
	var ticks := 0
	while m.steer.x < 0.5:
		var asked := KiteInput.new()
		asked.steer = pilot.steer(Vector2.RIGHT, Vector2.ZERO, m, TICK)
		m.step(asked, _still, TICK)
		ticks += 1
		if ticks == 1:
			t.ok(m.yaw < 0.0, "turns in the first tick")
	t.ok(ticks <= 5, "half the turn after %d ticks" % ticks)
	pilot.free()


func test_stick_let_go_levels(t: Check) -> void:
	var m := FlightModel.new(Vector3.ZERO, 0.0, deg_to_rad(-45.0))
	var pilot := PlayerPilot.new()
	_fly(pilot, m, 1.0)
	t.ok(rad_to_deg(m.pitch) < -20.0, "after 1 s a dive is still a dive: %.0f" % rad_to_deg(m.pitch))
	_fly(pilot, m, 3.0)
	t.near(rad_to_deg(m.pitch), 0.0, 6.0, "after 4 s about level")
	pilot.free()


func test_mouse_does_not_run_away(t: Check) -> void:
	var m := FlightModel.new()
	var pilot := PlayerPilot.new()
	# Pushed far to the right, then the same way back only once over the full lean.
	_fly(pilot, m, 0.5, Vector2(100.0, 0.0))
	t.near(pilot.lean, 1.0, 0.001, "lean ends at a full turn")
	_fly(pilot, m, TICK, Vector2(-260.0, 0.0))
	t.near(pilot.lean, 0.0, 0.01, "one lean back is straight again")
	# A still hand keeps a circle.
	_fly(pilot, m, TICK, Vector2(130.0, 0.0))
	_fly(pilot, m, 5.0)
	t.near(pilot.lean, 0.5, 0.001, "half a lean is held")
	# A small leftover straightens.
	_fly(pilot, m, TICK, Vector2(-100.0, 0.0))
	_fly(pilot, m, 1.0)
	t.equal(pilot.lean, 0.0, "a small lean straightens by itself")
	# The nose goes where it is put, and stays.
	m = FlightModel.new()
	_fly(pilot, m, 0.4, Vector2(0.0, 350.0 / 24.0))
	_fly(pilot, m, 1.0)
	t.near(rad_to_deg(m.pitch), -45.0, 3.0, "350 counts down is a 45 degree dive")
	_fly(pilot, m, 1.0, Vector2(0.0, 500.0))
	var lowest := m.pitch
	_fly(pilot, m, 0.1, Vector2(0.0, -40.0))
	t.ok(m.pitch > lowest, "however far it was pushed, the nose rises 0.1 s after turning back")
	pilot.free()


func test_mouse_after_a_stall(t: Check) -> void:
	var m := FlightModel.new()
	var pilot := PlayerPilot.new()
	_fly(pilot, m, 0.5, Vector2(0.0, -30.0))
	var stalls := 0
	for i in 60 * 12:
		_fly(pilot, m, TICK)
		stalls += int(m.happened.has(FlightModel.STALLED))
	t.equal(stalls, 1, "a nose left high stalls once, then flies level")
	t.near(rad_to_deg(m.pitch), 0.0, 5.0, "nose at the end")
	pilot.free()


func test_real_actions_arrive(t: Check) -> void:
	Game.progress["settings"] = {}
	Game.start_flight("first_flight", 1)
	Game.world.put(Game.world.player, {"position": [0, 900, 0]})
	var kite: Kite = Game.world.player
	var slips := {"count": 0, "way": Vector2.ZERO}
	var listen := func(_kite: Node3D, way: Vector2) -> void:
		slips["count"] += 1
		slips["way"] = way
	Events.kite_slipped.connect(listen)
	await t.ticks(2)
	_send(&"steer_up", 1.0)
	await t.ticks(20)
	t.ok(kite.model.pitch > 0.1, "stick up is nose up")
	Game.progress["settings"] = {"invert_y": true}
	await t.ticks(40)
	t.ok(kite.model.pitch < 0.0, "inverted, the same stick is nose down")
	Game.progress["settings"] = {}
	_send(&"steer_up", 0.0)
	# Pressed and released between two ticks: still one slip.
	_send(&"slip_left", 1.0)
	_send(&"slip", 1.0)
	_send(&"slip", 0.0)
	await t.ticks(100)
	t.equal(slips["count"], 1, "one short press, one slip")
	t.equal(slips["way"], Vector2.LEFT, "to the left")
	_send(&"slip", 1.0)
	await t.ticks(120)
	t.equal(slips["count"], 2, "held for two seconds, still one more")
	_send(&"slip", 0.0)
	_send(&"slip_left", 0.0)
	# The direction may come just after the button.
	await t.ticks(5)
	_send(&"slip", 1.0)
	await t.ticks(4)
	_send(&"slip_up", 1.0)
	await t.ticks(4)
	t.equal(slips["count"], 3, "button first, direction 4 ticks later")
	_send(&"slip", 0.0)
	_send(&"slip_up", 0.0)
	Events.kite_slipped.disconnect(listen)


## The events a real mouse and a real gamepad send, all the way to the kite's path.
func test_real_mouse_and_gamepad_steer(t: Check) -> void:
	Game.progress["settings"] = {}
	Game.start_flight("first_flight", 1)
	var kite: Kite = Game.world.player
	Game.world.put(kite, {"position": [0, 900, 0]})
	await t.ticks(2)
	_mouse(Vector2(200.0, 0.0))
	await t.ticks(30)
	t.ok(kite.model.yaw < -0.1 and kite.position.x > 0.2, "mouse to the right turns right")
	_mouse(Vector2(-200.0, -150.0))
	await t.ticks(60)
	t.near(kite.model.steer.x, 0.0, 0.02, "the same way back flies straight")
	t.near(rad_to_deg(kite.model.pitch), 19.5, 2.0, "150 counts up: nose up 19.5 degrees, and it stays")
	Game.world.put(kite, {"position": [0, 900, 0]})
	_stick(JOY_AXIS_LEFT_X, -1.0)
	await t.ticks(30)
	t.ok(kite.model.yaw > 0.4 and kite.model.steer.x < -0.95, "left stick to the left turns left at once")
	_stick(JOY_AXIS_LEFT_X, 0.04)
	await t.ticks(30)
	t.near(kite.model.steer.x, 0.0, 0.02, "stick let go flies straight")


func test_restart_is_at_once_and_clean(t: Check) -> void:
	Game.start_flight("first_flight", 1)
	var kite: Kite = Game.world.player
	Game.world.put(kite, {"position": [40, 500, 40], "yaw": 130, "pitch": -30.0, "speed": 50.0})
	_mouse(Vector2(400.0, 300.0))
	kite.lose_hull(60.0, "test")
	await t.ticks(20)
	_send(&"restart", 1.0)
	await t.ticks(3)
	_send(&"restart", 0.0)
	var fresh: Kite = Game.world.player
	t.ok(fresh != kite and fresh.hull == Rules.num("player_kite.hull"), "a new kite 3 ticks after the button")
	await t.ticks(60)
	t.near(fresh.model.yaw, 0.0, 0.001, "nothing of the old steering is left")
	t.near(fresh.position.y, Game.world.sea_level + Rules.num("sky.start_height"), 0.1, "flying level from the start")


func test_settings(t: Check) -> void:
	var push := Vector2(0.5, 0.0)
	t.ok(PlayerPilot.shape_stick(push, 2.0).x > PlayerPilot.shape_stick(push).x * 1.5, "strong stick turns harder")
	t.ok(PlayerPilot.shape_stick(push, 0.5).x < PlayerPilot.shape_stick(push).x * 0.7, "soft stick turns softer")
	t.near(PlayerPilot.shape_stick(Vector2.RIGHT, 0.5).x, 1.0, 0.001, "the rim is a full turn on a soft stick too")
	Game.progress["settings"] = {"hold_spread": "press"}
	Game.start_flight("first_flight", 1)
	var kite: Kite = Game.world.player
	Game.world.put(kite, {"position": [0, 900, 0]})
	await t.ticks(2)
	for wanted: float in [1.0, 0.0]:
		_send(&"spread", 1.0)
		await t.ticks(4)
		_send(&"spread", 0.0)
		await t.ticks(30)
		t.equal(kite.asked.spread, wanted, "one press each")
	Game.progress["settings"] = {}


func _mouse(by: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.relative = by
	event.screen_relative = by
	Input.parse_input_event(event)


func _stick(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)


func _fly(pilot: PlayerPilot, m: FlightModel, seconds: float, each_tick: Vector2 = Vector2.ZERO) -> void:
	for i in roundi(seconds * 60.0):
		var asked := KiteInput.new()
		asked.steer = pilot.steer(Vector2.ZERO, each_tick, m, TICK)
		m.step(asked, _still, TICK)


func _send(action: StringName, strength: float) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = strength > 0.0
	event.strength = strength
	Input.parse_input_event(event)
