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


## The owner, with the mouse: "when steering up, the game pushes you down hard." Somebody who only asks for up is
## never thrown down: mouse pushed on and on, mouse pushed once and left, keys, gamepad. In still and in sinking air.
func test_only_up_never_falls(t: Check) -> void:
	for case: Array in [["mouse", &""], ["mouse, one push", &""], ["keys", &""], ["gamepad", &""], ["mouse", &"light"], ["keys", &"light"], ["gamepad", &"light"], ["mouse", &"heavy"], ["keys", &"heavy"], ["gamepad", &"heavy"]]:
		var device: String = case[0]
		var load_name: StringName = case[1]
		for speed: float in [22.0, 34.0, 50.0]:
			for lift: float in [0.0, -6.0]:
				var m := FlightModel.new(Vector3.ZERO, 0.0, 0.0, speed)
				m.weight = load_name
				var air := Air.new()
				air.lift = lift
				var pilot := PlayerPilot.new()
				pilot.device = PlayerPilot.KEYS if device == "keys" else PlayerPilot.STICK
				var stalls := 0
				var lowest := 0.0
				var highest := 0.0
				var lost := 0.0
				for i in 60 * (30 if load_name == &"" else 60):
					var hand := Vector2.ZERO
					var moved := Vector2.ZERO
					if device.begins_with("mouse"):
						moved.y = -12.0 if device == "mouse" or i < 30 else 0.0
					else:
						hand.y = 1.0
					var asked := KiteInput.new()
					asked.steer = pilot.steer(hand, moved, m, TICK)
					m.step(asked, air, TICK)
					stalls += int(m.stalled)
					lowest = minf(lowest, m.pitch)
					# The kite's own climb, without what the air takes.
					var own := m.position.y - lift * TICK * (i + 1)
					highest = maxf(highest, own)
					lost = maxf(lost, highest - own)
				t.ok(stalls == 0 and lowest > -0.01 and lost < 0.5, "%s %s, from %.0f m/s, air %.0f: stalled %d ticks, lowest nose %.0f, lost %.0f m of its climb" % [device, load_name, speed, lift, stalls, rad_to_deg(lowest), lost])
				t.ok(rad_to_deg(m.pitch) > (6.0 if load_name == &"" else 3.0), "%s %s: still climbing in the end, nose %.0f" % [device, load_name, rad_to_deg(m.pitch)])
				pilot.free()


## After a long push up the hand has not wound anything up: a small way back is felt at once.
func test_mouse_and_nose_agree_after_a_climb(t: Check) -> void:
	var m := FlightModel.new()
	var pilot := PlayerPilot.new()
	_fly(pilot, m, 10.0, Vector2(0.0, -30.0))
	t.ok(rad_to_deg(pilot.aim_pitch - m.pitch) < 4.0, "wanted nose %.0f, nose %.0f" % [rad_to_deg(pilot.aim_pitch), rad_to_deg(m.pitch)])
	var before := m.pitch
	_fly(pilot, m, TICK, Vector2(0.0, 60.0))
	_fly(pilot, m, 0.5)
	t.ok(rad_to_deg(before - m.pitch) > 3.0, "60 counts back lower the nose by %.0f degrees in half a second" % rad_to_deg(before - m.pitch))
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
	_send_now(&"steer_up", 1.0)
	await t.ticks(20)
	t.ok(kite.model.pitch > 0.1, "stick up is nose up")
	Game.progress["settings"] = {"invert_y": true}
	await t.ticks(40)
	t.ok(kite.model.pitch < 0.0, "inverted, the same stick is nose down")
	Game.progress["settings"] = {}
	_send_now(&"steer_up", 0.0)
	# Pressed and released between two ticks: still one slip.
	_send_now(&"slip_left", 1.0)
	_send_now(&"slip", 1.0)
	_send_now(&"slip", 0.0)
	await t.ticks(100)
	t.equal(slips["count"], 1, "one short press, one slip")
	t.equal(slips["way"], Vector2.LEFT, "to the left")
	_send_now(&"slip", 1.0)
	await t.ticks(120)
	t.equal(slips["count"], 2, "held for two seconds, still one more")
	_send_now(&"slip", 0.0)
	_send_now(&"slip_left", 0.0)
	# The direction may come just after the button.
	await t.ticks(5)
	_send_now(&"slip", 1.0)
	await t.ticks(4)
	_send_now(&"slip_up", 1.0)
	await t.ticks(4)
	t.equal(slips["count"], 3, "button first, direction 4 ticks later")
	_send_now(&"slip", 0.0)
	await t.ticks(120)
	# The slip button also chooses "Resume", while the stick may be anywhere.
	Game.pause()
	_send_now(&"slip", 1.0)
	Game.resume()
	await t.ticks(20)
	t.equal(slips["count"], 3, "the button that ends the pause is no slip")
	_send_now(&"slip", 0.0)
	await t.ticks(2)
	_send_now(&"slip", 1.0)
	await t.ticks(4)
	t.equal(slips["count"], 4, "the next press is one")
	_send_now(&"slip", 0.0)
	_send_now(&"slip_up", 0.0)
	Events.kite_slipped.disconnect(listen)


## A slow computer hands over all events of a long frame at once, then runs several ticks. A quick one has
## frames without any tick. Either way every press counts, and counts once.
func test_no_press_is_lost(t: Check) -> void:
	Game.progress["settings"] = {}
	var before := [Engine.physics_ticks_per_second, Engine.max_physics_steps_per_frame]
	# The checks run at a fixed number of pictures a second, so these give about 8 ticks a frame, 4, and 1 in 3 frames.
	for rate: int in [120, 60, 5]:
		Engine.physics_ticks_per_second = rate
		Engine.max_physics_steps_per_frame = 8
		Game.start_flight("first_flight", 1)
		var world := Game.world
		var kite: Kite = world.player
		world.put(kite, {"position": [0, 900, 0]})
		# Somebody to shoot at, far away: without him there is no crossbow.
		world.add_kite(&"other", Quiet.new(), {"position": [0, 900, 3000]})
		var told := {"slip": 0, "fire": 0, "bell": 0, "start": 0, "way": Vector2.ZERO, "most": 0, "none": 0, "ticks": 0}
		var slipped := func(_kite: Node3D, way: Vector2) -> void:
			told["slip"] += 1
			told["way"] = way
		var fired := func(_kite: Node3D, _at: Vector3, _velocity: Vector3) -> void: told["fire"] += 1
		var rang := func(_kite: Node3D, _at: Vector3) -> void: told["bell"] += 1
		var started := func(_flight: String, _seed_value: int) -> void: told["start"] += 1
		var tick := func() -> void: told["ticks"] += 1
		var frame := func() -> void:
			told["most"] = maxi(told["most"], told["ticks"])
			told["none"] += int(told["ticks"] == 0)
			told["ticks"] = 0
		var links := [[Events.kite_slipped, slipped], [Events.bolt_fired, fired], [Events.bell_rung, rang], [Events.flight_started, started], [t.tree.physics_frame, tick], [t.tree.process_frame, frame]]
		for link: Array in links:
			link[0].connect(link[1])
		var how := "%d ticks a second" % rate
		await _frames(t, rate)
		# Everything pressed and let go inside one frame.
		for action: StringName in [&"slip", &"slip_right", &"fire", &"bell"]:
			_send(action, 1.0)
		for action: StringName in [&"slip", &"slip_right", &"fire", &"bell"]:
			_send(action, 0.0)
		await _frames(t, rate)
		t.equal(told["slip"], 1, how + ": a short slip")
		t.equal(told["way"], Vector2.RIGHT, how + ": and its direction")
		t.equal(told["fire"], 1, how + ": a short click is one bolt")
		t.equal(told["bell"], 1, how + ": a short ring")
		t.ok(not kite.asked.fire, how + ": and the trigger is not stuck")
		# The button in one frame, its direction in the next.
		while kite.model.slip_wait > 0.0:
			await t.ticks(1)
		await t.tree.process_frame
		_send(&"slip", 1.0)
		await t.tree.process_frame
		_send(&"slip_up", 1.0)
		await _frames(t, rate)
		t.equal(told["slip"], 2, how + ": direction one frame after the button")
		_send(&"slip", 0.0)
		_send(&"slip_up", 0.0)
		await _frames(t, rate)
		_send(&"restart", 1.0)
		_send(&"restart", 0.0)
		await _frames(t, rate)
		t.equal(told["start"], 0, how + ": a short tap in flight does nothing")
		_send(&"restart", 1.0)
		await t.ticks(ceili(UiDisplay.HOLD_AGAIN * 2.0 * rate) + 2)
		t.equal(told["start"], 1, how + ": held long enough it is one restart, also if it is held on")
		_send(&"restart", 0.0)
		await _frames(t, rate)
		t.equal(told["start"], 1, how + ": and letting go is none")
		for link: Array in links:
			link[0].disconnect(link[1])
		if rate == 5:
			t.ok(told["none"] > 0, "there were frames without a tick")
		else:
			t.ok(told["most"] >= rate / 30, "%s: at most %d ticks in one frame, so this proves little" % [how, told["most"]])
	Engine.physics_ticks_per_second = before[0]
	Engine.max_physics_steps_per_frame = before[1]


## Does nothing, but he is a rival.
class Quiet:
	extends RefCounted

	func think(_kite: Node3D, _delta: float) -> KiteInput:
		return KiteInput.new()

	func bolt_damage() -> float:
		return 0.0


## Enough frames for at least two ticks.
func _frames(t: Check, rate: int) -> void:
	for i in 12 if rate < 30 else 4:
		await t.tree.process_frame


## The events a real mouse and a real gamepad send, all the way to the kite's path.
## Arrow keys: a tap is a small step, a key held down is the full stick, slow flight softens the up key only,
## and with open wings and no key the kite settles into a landing glide without a stall.
func test_keys_have_gentle_steps(t: Check) -> void:
	var pilot := PlayerPilot.new()
	pilot.device = PlayerPilot.KEYS
	var m := FlightModel.new()
	m.speed = Rules.num("flight.best_turn_speed")
	var up := Vector2(0.0, 1.0)
	var most := 0.0
	for i in 6:
		most = maxf(most, pilot.steer(up, Vector2.ZERO, m, 1.0 / 60.0).y)
	t.ok(most > 0.0 and most < 0.3, "a tap of 0.1 s pulls %.2f of the stick" % most)
	for i in 60:
		most = pilot.steer(up, Vector2.ZERO, m, 1.0 / 60.0).y
	t.near(most, 1.0, 0.001, "held for a second it is all of it")
	m.speed = Rules.num("flight.landing_speed_max")
	t.near(pilot.steer(up, Vector2.ZERO, m, 1.0 / 60.0).y, Feel.num("pilot.key_slow_up"), 0.001, "less when slow")
	for i in 90:
		most = pilot.steer(-up, Vector2.ZERO, m, 1.0 / 60.0).y
	t.near(most, -1.0, 0.001, "down is never held back")
	pilot.free()

	pilot = PlayerPilot.new()
	pilot.device = PlayerPilot.KEYS
	m = FlightModel.new()
	m.speed = 30.0
	var asked := KiteInput.new()
	asked.spread = 1.0
	var stalled := false
	for i in 60 * 10:
		asked.steer = pilot.steer(Vector2.ZERO, Vector2.ZERO, m, 1.0 / 60.0)
		m.step(asked, Air.new(), 1.0 / 60.0)
		stalled = stalled or m.stalled
	t.ok(not stalled and m.speed < Rules.num("flight.landing_speed_max"), "hands off, wings open: %.1f m/s, nose %.0f" % [m.speed, rad_to_deg(m.pitch)])
	pilot.free()


func test_real_mouse_and_gamepad_steer(t: Check) -> void:
	Game.progress["settings"] = {}
	Game.start_flight("first_flight", 1)
	var kite: Kite = Game.world.player
	Game.world.put(kite, {"position": [0, 900, 0]})
	await t.ticks(2)
	_mouse(Vector2(200.0, 0.0))
	Input.flush_buffered_events()
	await t.ticks(30)
	t.ok(kite.model.yaw < -0.1 and kite.position.x > 0.2, "mouse to the right turns right")
	_mouse(Vector2(-200.0, -150.0))
	Input.flush_buffered_events()
	await t.ticks(60)
	t.near(kite.model.steer.x, 0.0, 0.02, "the same way back flies straight")
	t.near(rad_to_deg(kite.model.pitch), 19.5, 2.0, "150 counts up: nose up 19.5 degrees, and it stays")
	Game.world.put(kite, {"position": [0, 900, 0]})
	_stick(JOY_AXIS_LEFT_X, -1.0)
	Input.flush_buffered_events()
	await t.ticks(30)
	t.ok(kite.model.yaw > 0.4 and kite.model.steer.x < -0.95, "left stick to the left turns left at once")
	_stick(JOY_AXIS_LEFT_X, 0.04)
	Input.flush_buffered_events()
	await t.ticks(30)
	t.near(kite.model.steer.x, 0.0, 0.02, "stick let go flies straight")


func test_restart_is_clean(t: Check) -> void:
	Game.start_flight("first_flight", 1)
	var kite: Kite = Game.world.player
	Game.world.put(kite, {"position": [40, 500, 40], "yaw": 130, "pitch": -30.0, "speed": 50.0})
	_mouse(Vector2(400.0, 300.0))
	kite.lose_hull(60.0, "test")
	await t.ticks(20)
	_send_now(&"restart", 1.0)
	await t.ticks(ceili(UiDisplay.HOLD_AGAIN * Engine.physics_ticks_per_second) + 3)
	_send_now(&"restart", 0.0)
	var fresh: Kite = Game.world.player
	t.ok(fresh != kite and fresh.hull == Rules.num("player_kite.hull"), "a new kite once the button has been held")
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
		_send_now(&"spread", 1.0)
		await t.ticks(4)
		_send_now(&"spread", 0.0)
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


## In time for the next tick, however many ticks this computer puts into one frame.
func _send_now(action: StringName, strength: float) -> void:
	_send(action, strength)
	Input.flush_buffered_events()


## Arrives with the next frame, as real events do.
func _send(action: StringName, strength: float) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = strength > 0.0
	event.strength = strength
	Input.parse_input_event(event)
