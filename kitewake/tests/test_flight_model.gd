extends RefCounted
## The flight rules without a scene, against the arithmetic in game-design.md and rules/numbers.json.

const TICK := 1.0 / 60.0

var _still := Air.new()


func test_dive(t: Check) -> void:
	var m := FlightModel.new(Vector3(0.0, 500.0, 0.0), 0.0, deg_to_rad(-45.0), 34.0)
	var seconds := _fly(m, KiteInput.new(), 20.0, func() -> bool: return m.position.y <= 400.0)
	t.near(m.speed, 52.0, 0.5, "speed after 100 m at 45 degrees")
	t.near(seconds, 3.2, 0.1, "seconds for it")


func test_climb_stalls(t: Check) -> void:
	var m := FlightModel.new(Vector3.ZERO, 0.0, deg_to_rad(45.0), 34.0)
	var seconds := _fly(m, KiteInput.new(), 20.0, func() -> bool: return m.stalled)
	t.near(m.position.y, 57.0, 1.0, "height of a 45 degree climb")
	t.near(seconds, 3.4, 0.1, "seconds for it")


func test_turning(t: Check) -> void:
	var m := FlightModel.new()
	t.near(30.0 / m.turn_rate(30.0), 21.0, 0.6, "radius at 30 m/s")
	t.near(52.0 / m.turn_rate(52.0), 65.0, 0.6, "radius at 52 m/s")
	t.near(rad_to_deg(m.turn_rate(14.0)), 30.0, 0.01, "slowest turn")
	var full := _ask(Vector2.RIGHT)
	t.near(_fly(m, full, 20.0, func() -> bool: return m.stalled), 7.0, 0.3, "full turn from level stalls")
	t.near(m.position.y, 0.0, 0.01, "a level turn stays level")
	# The path itself, not only the formula: a circle at a speed held by hand.
	m = FlightModel.new(Vector3.ZERO, 0.0, 0.0, 30.0)
	var far := 0.0
	for i in 60 * 6:
		m.speed = 30.0
		m.step(full, _still, TICK)
		far = maxf(far, m.position.x)
	t.near(far, 43.0, 3.0, "a real full circle at 30 m/s is this wide")
	m = FlightModel.new(Vector3.ZERO, 0.0, 0.0, 52.0)
	_fly(m, full, 20.0, func() -> bool: return absf(m.yaw) > 3.12)
	t.near((52.0 * 52.0 - m.speed * m.speed) / 19.62, 75.0, 3.0, "metres of height a half turn at 52 m/s costs")


func test_turns_both_ways_alike(t: Check) -> void:
	var right := FlightModel.new()
	var left := FlightModel.new()
	_fly(right, _ask(Vector2(0.7, 0.2)), 3.0)
	_fly(left, _ask(Vector2(-0.7, 0.2)), 3.0)
	t.near(right.position.x, -left.position.x, 0.001, "mirror in x")
	t.ok(right.position.x > 5.0, "stick right turns right, to +X")
	t.ok(right.basis.x.y < -0.3, "and banks right: the right wing is low")


func test_best_steady_climb(t: Check) -> void:
	var best := 0.0
	for tenths in range(60, 100):
		var m := FlightModel.new(Vector3.ZERO, 0.0, deg_to_rad(tenths * 0.1), 25.0)
		_fly(m, KiteInput.new(), 60.0)
		var from := m.position.y
		_fly(m, KiteInput.new(), 10.0)
		if not m.stalled:
			best = maxf(best, (m.position.y - from) / 10.0)
	t.near(best, 2.9, 0.1, "best steady climb in m/s")


func test_level_speed_holds(t: Check) -> void:
	var m := FlightModel.new()
	_fly(m, KiteInput.new(), 60.0)
	t.near(m.speed, 34.0, 0.1, "speed after a minute")
	t.near(m.position.y, 0.0, 0.01, "height after a minute")


func test_stall_and_recovery(t: Check) -> void:
	var m := FlightModel.new(Vector3.ZERO, 0.0, 0.0, 14.0)
	var seconds := _fly(m, KiteInput.new(), 20.0, func() -> bool: return m.happened.has(FlightModel.RECOVERED))
	t.near(seconds, 0.9, 0.1, "seconds of a stall from level flight")
	t.near(-m.position.y, 8.0, 1.0, "metres it costs")
	# Holding the stick back must not trap anyone: it stalls again and again but always gets out.
	m = FlightModel.new()
	var longest := 0.0
	var now := 0.0
	for i in 60 * 60:
		m.step(_ask(Vector2(0.0, 1.0)), _still, TICK)
		now = now + TICK if m.stalled else 0.0
		longest = maxf(longest, now)
	t.ok(longest < 3.0, "stick held back for a minute: longest stall %.1f s" % longest)


func test_spread_wings(t: Check) -> void:
	var m := FlightModel.new()
	var open := _ask(Vector2.ZERO, 1.0)
	t.near(_fly(m, open, 20.0, func() -> bool: return m.speed <= 22.0), 1.3, 0.1, "34 to 22 m/s")
	_fly(m, open, 20.0)
	t.ok(not m.stalled and m.speed < 18.0, "spread and level it floats at %.1f m/s and does not stall" % m.speed)


func test_air_carries(t: Check) -> void:
	var m := FlightModel.new()
	var air := Air.new()
	air.lift = 8.0
	air.wind = Vector3(3.0, 0.0, 0.0)
	_fly(m, KiteInput.new(), 15.0, Callable(), air)
	t.near(m.position.y, 120.0, 0.5, "15 s of warm air")
	t.near(m.position.x, 45.0, 0.5, "15 s of side wind")
	t.near(m.speed, 34.0, 0.1, "air speed does not change")
	# A steady circle must fit into the column.
	m = FlightModel.new()
	_fly(m, _ask(Vector2(0.45, 0.0)), 15.0)
	var radius := m.speed / absf(m.yaw_rate)
	t.ok(not m.stalled and radius < Rules.num("sky.column_radius") * 0.85, "a held circle has a radius of %.0f m" % radius)


func test_slip(t: Check) -> void:
	# Up costs what 20 m of height are worth: 34 squared less 2 x 9.81 x 20 is 27.63 squared.
	for slip: Array in [[Vector2(1.0, 0.0), 29.0], [Vector2(-1.0, 0.0), 29.0], [Vector2(0.0, 1.0), 27.63], [Vector2(0.6, -0.8), 29.0]]:
		var way: Vector2 = slip[0]
		var m := FlightModel.new()
		var plain := FlightModel.new(Vector3.ZERO, 0.0, 0.0, slip[1])
		m.step(_slip(way), _still, TICK)
		plain.step(KiteInput.new(), _still, TICK)
		t.ok(m.happened.has(FlightModel.SLIPPED), "slips on the tick of the press")
		t.near(m.speed, plain.speed, 0.01, "what a slip to %s costs" % way)
		for i in 29:
			m.step(KiteInput.new(), _still, TICK)
			plain.step(KiteInput.new(), _still, TICK)
		var off := m.position - plain.position
		t.near(off.length(), 20.0, 0.01, "20 m in half a second")
		t.near(off.normalized().dot(Vector3(way.x, way.y, 0.0).normalized()), 1.0, 0.001, "to the asked side")
		t.ok(not m.slipping(), "and over")


## Height is the only money, so no slip may print it: whoever slips up again and again, at whatever speed
## and with whatever nose, climbs no faster than the best honest climb.
func test_slipping_up_is_no_lift(t: Check) -> void:
	var honest := 2.95
	var worst := -INF
	var how := ""
	for speed: float in [15.0, 20.0, 25.0, 30.0, 34.0, 45.0]:
		for nose: float in [0.0, 5.0, 8.0, 15.0]:
			for from_speed: float in [16.0, 20.0, 24.5, 28.0]:
				var m := FlightModel.new(Vector3.ZERO, 0.0, deg_to_rad(nose), speed)
				var slips := 0
				for i in 60 * 60:
					# Holds the nose, and slips as soon as the wait is over and the speed is there.
					var asked := _ask(Vector2(0.0, clampf((deg_to_rad(nose) - m.pitch) * 6.0, -1.0, 1.0)))
					if m.slip_wait <= 0.0 and m.speed >= from_speed and not m.stalled:
						asked.slip = Vector2(0.0, 1.0)
					m.step(asked, _still, TICK)
					slips += int(m.happened.has(FlightModel.SLIPPED))
				# What is left as speed counts too: height that is only borrowed is no climb.
				var gained := m.position.y + (m.speed * m.speed - speed * speed) / 19.62
				if slips >= 3 and gained / 60.0 > worst:
					worst = gained / 60.0
					how = "from %d m/s, nose %d, slip above %.1f: %d slips" % [speed, nose, from_speed, slips]
	t.ok(worst < honest, "slipping up climbs %.2f m/s (%s)" % [worst, how])
	t.ok(worst > 0.0, "somebody slipped at all: %.2f" % worst)


func test_slip_waits(t: Check) -> void:
	var m := FlightModel.new()
	var slips := 0
	var first := -1
	var second := -1
	for i in 150:
		m.step(_slip(Vector2.RIGHT), _still, TICK)
		if m.happened.has(FlightModel.SLIPPED):
			slips += 1
			if first < 0:
				first = i
			elif second < 0:
				second = i
	t.equal(second - first, 72, "ticks between two slips when asked in every tick")
	t.equal(slips, 3, "slips in 2.5 s")
	m = FlightModel.new(Vector3.ZERO, 0.0, 0.0, 19.0)
	m.step(_slip(Vector2.RIGHT), _still, TICK)
	for i in 3:
		m.step(KiteInput.new(), _still, TICK)
	t.ok(not m.stalled or m.speed < 15.0, "a slip at 19 m/s leaves about 14")
	m = FlightModel.new(Vector3.ZERO, 0.0, 0.0, 18.5)
	m.step(_slip(Vector2.RIGHT), _still, TICK)
	t.ok(m.stalled, "a slip below 19 m/s stalls")


func test_landing(t: Check) -> void:
	var m := FlightModel.new(Vector3.ZERO, 0.0, deg_to_rad(-5.0), 22.0)
	m.velocity = m.heading() * 22.0
	t.ok(m.can_land(), "22 m/s is slow enough")
	m.touch_down()
	_fly(m, KiteInput.new(), 10.0, func() -> bool: return m.speed <= 0.0)
	t.near(m.position.length(), 24.0, 0.5, "metres to a stop")
	t.near(m.position.y, 0.0, 0.001, "on the level")
	_fly(m, _ask(Vector2(1.0, 0.0)), 3.0)
	t.near(absf(rad_to_deg(m.yaw)), 90.0, 1.0, "turns while standing")
	m.speed = 22.5
	t.ok(not m.can_land(), "22.5 m/s is too fast")
	m.speed = 0.0
	_fly(m, _ask(Vector2(0.0, 1.0)), 2.0, func() -> bool: return not m.landed)
	t.ok(not m.landed and m.speed > 25.0, "nose up leaves the deck")


func test_no_input_can_break_it(t: Check) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = 4
	for run in 40:
		var m := FlightModel.new(Vector3.ZERO, chance.randf() * TAU, chance.randf_range(-3.0, 3.0), chance.randf_range(0.0, 90.0))
		var air := Air.new()
		var asked := KiteInput.new()
		for i in 1200:
			if i % 20 == 0:
				asked.steer = Vector2(chance.randf_range(-1.0, 1.0), chance.randf_range(-1.0, 1.0)).limit_length(1.0)
				asked.spread = chance.randf()
				asked.slip = Vector2(chance.randf_range(-1.0, 1.0), chance.randf_range(-1.0, 1.0)) if chance.randf() < 0.3 else Vector2.ZERO
				air.lift = chance.randf_range(-8.0, 12.0)
			var before := m.position
			m.step(asked, air, TICK)
			if not m.position.is_finite() or m.position.distance_to(before) > 4.0 or m.speed > 95.0 or absf(m.pitch) > 1.23:
				t.ok(false, "run %d tick %d: %s speed %s pitch %s" % [run, i, m.position, m.speed, m.pitch])
				return
	t.ok(true, "")


func test_is_quick(t: Check) -> void:
	var m := FlightModel.new()
	var asked := _ask(Vector2(0.3, 0.1))
	var from := Time.get_ticks_usec()
	for i in 20000:
		m.step(asked, _still, TICK)
	var each := 20000.0 * 1.0e6 / (Time.get_ticks_usec() - from)
	t.ok(each > 20000.0, "%d steps a second" % each)


func _fly(m: FlightModel, asked: KiteInput, seconds: float, until: Callable = Callable(), air: Air = null) -> float:
	var ticks := 0
	while ticks < seconds * 60.0:
		m.step(asked, _still if air == null else air, TICK)
		ticks += 1
		if until.is_valid() and until.call():
			break
	return ticks * TICK


func _ask(steer: Vector2, spread: float = 0.0) -> KiteInput:
	var asked := KiteInput.new()
	asked.steer = steer
	asked.spread = spread
	return asked


func _slip(way: Vector2) -> KiteInput:
	var asked := KiteInput.new()
	asked.slip = way
	return asked
