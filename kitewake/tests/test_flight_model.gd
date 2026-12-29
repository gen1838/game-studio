extends RefCounted
## The flight rules without a scene, against the arithmetic in game-design.md and rules/numbers.json.

const TICK := 1.0 / 60.0

var _still := Air.new()


func test_dive(t: Check) -> void:
	var m := FlightModel.new(Vector3(0.0, 500.0, 0.0), 0.0, deg_to_rad(-45.0), 34.0)
	var seconds := _fly(m, KiteInput.new(), 20.0, func() -> bool: return m.position.y <= 400.0)
	t.near(m.speed, 52.0, 0.5, "speed after 100 m at 45 degrees")
	t.near(seconds, 3.2, 0.1, "seconds for it")


## The owner: "when steering up, the game pushes you down hard." Up is never answered with a fall.
func test_holding_up_climbs(t: Check) -> void:
	for speed: float in [16.0, 22.0, 34.0, 50.0]:
		var m := FlightModel.new(Vector3.ZERO, 0.0, 0.0, speed)
		var lowest := 0.0
		var highest := 0.0
		var lost := 0.0
		var quickest := 0.0
		var stalls := 0
		for i in 60 * 40:
			var before := m.pitch
			m.step(_ask(Vector2(0.0, 1.0)), _still, TICK)
			lowest = minf(lowest, m.pitch)
			quickest = maxf(quickest, (before - m.pitch) / TICK)
			highest = maxf(highest, m.position.y)
			lost = maxf(lost, highest - m.position.y)
			stalls += int(m.stalled)
		t.ok(stalls == 0 and lowest > -0.01, "from %.0f m/s: no stall, lowest nose %.0f" % [speed, rad_to_deg(lowest)])
		t.ok(lost < 0.5, "from %.0f m/s: %.1f m lost on the way up" % [speed, lost])
		t.ok(quickest <= deg_to_rad(Rules.num("flight.nose_ease")) + 0.001, "from %.0f m/s: the nose eases down with %.0f degrees/s at most" % [speed, rad_to_deg(quickest)])
		t.near(m.velocity.y, 2.9, 0.1, "from %.0f m/s: ends in the best steady climb" % speed)


## Out of a dive the kite still shoots up: most of the speed becomes height again.
func test_a_dive_is_still_worth_a_jump(t: Check) -> void:
	var m := FlightModel.new(Vector3.ZERO, 0.0, 0.0, 52.0)
	var steepest := 0.0
	var seconds := _fly(m, _ask(Vector2(0.0, 1.0)), 20.0, func() -> bool:
		steepest = maxf(steepest, m.pitch)
		return m.position.y >= 60.0)
	t.ok(seconds < 4.0, "60 m up from 52 m/s in %.1f s" % seconds)


func test_turning(t: Check) -> void:
	var m := FlightModel.new()
	t.near(30.0 / m.turn_rate(30.0), 21.0, 0.6, "radius at 30 m/s")
	t.near(52.0 / m.turn_rate(52.0), 65.0, 0.6, "radius at 52 m/s")
	t.near(rad_to_deg(m.turn_rate(14.0)), 30.0, 0.01, "slowest turn")
	var full := _ask(Vector2.RIGHT)
	_fly(m, full, 3.0)
	t.near(m.position.y, 0.0, 0.01, "a level turn stays level while the speed lasts")
	_fly(m, full, 27.0)
	t.ok(m.position.y < -60.0 and not m.stalled, "nobody circles hard for ever: after 30 s %.0f m lower, at %.1f m/s" % [-m.position.y, m.speed])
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


## Up in a turn costs height or speed, never the steering.
func test_up_in_a_turn(t: Check) -> void:
	for turn: float in [0.5, 1.0]:
		var m := FlightModel.new()
		var stalls := 0
		var lowest := 0.0
		for i in 60 * 60:
			m.step(_ask(Vector2(turn, 1.0).limit_length(1.0) if turn < 1.0 else Vector2(1.0, 1.0)), _still, TICK)
			stalls += int(m.stalled)
			lowest = minf(lowest, m.pitch)
		t.ok(stalls == 0 and rad_to_deg(lowest) > -20.0, "turn %.1f with up: stalled %d ticks, lowest nose %.0f, ends at %.1f m/s with %.1f m/s up" % [turn, stalls, rad_to_deg(lowest), m.speed, m.velocity.y])
		t.ok(absf(m.yaw_rate) > 0.2, "and still turns by %.0f degrees/s" % rad_to_deg(absf(m.yaw_rate)))


## With Fergus or a bell on the line, or with crates: less pull, the same line.
func test_a_loaded_kite_climbs(t: Check) -> void:
	for case: Array in [[FlightModel.LIGHT, 1.9, 30.0, 32.0], [FlightModel.HEAVY, 1.2, 26.0, 28.0]]:
		var m := FlightModel.new()
		m.weight = case[0]
		var stalls := 0
		for i in 60 * 60:
			m.step(_ask(Vector2(0.0, 1.0)), _still, TICK)
			stalls += int(m.stalled)
		t.equal(stalls, 0, "%s: no stall" % case[0])
		t.ok(m.velocity.y > case[1], "%s: climbs %.1f m/s at %.1f m/s" % [case[0], m.velocity.y, m.speed])
		m = FlightModel.new()
		m.weight = case[0]
		_fly(m, KiteInput.new(), 60.0)
		t.ok(m.speed > case[2] and m.speed < case[3], "%s: flies level at %.1f m/s" % [case[0], m.speed])


## "Up" must not mean down with a load either: it climbs in half a turn, and out of a long full turn soon after the
## hand asks for less turn.
func test_up_in_a_turn_with_a_load(t: Check) -> void:
	for load_name: StringName in [FlightModel.NOTHING, FlightModel.LIGHT, FlightModel.HEAVY]:
		var m := FlightModel.new()
		m.weight = load_name
		_fly(m, _ask(Vector2(0.5, 1.0)), 60.0)
		t.ok(m.velocity.y > 0.2, "%s: half a turn and up: %.2f m/s up" % [load_name, m.velocity.y])
		m = FlightModel.new()
		m.weight = load_name
		_fly(m, _ask(Vector2(1.0, 1.0)), 45.0)
		var from := m.position.y
		_fly(m, _ask(Vector2(0.5, 1.0)), 3.0)
		t.ok(m.velocity.y > 0.0 and from - m.position.y < 4.0, "%s: eased to half after a long full turn: %.2f m/s up after 3 s, %.1f m lost" % [load_name, m.velocity.y, from - m.position.y])


## A heavy load turns wide and does not slip. A light one turns and slips as always.
func test_what_a_load_takes(t: Check) -> void:
	var free := FlightModel.new()
	for load_name: StringName in [FlightModel.LIGHT, FlightModel.HEAVY]:
		var m := FlightModel.new()
		m.weight = load_name
		var heavy := load_name == FlightModel.HEAVY
		t.near(m.turn_rate(27.0) / free.turn_rate(27.0), Rules.num("carry.heavy_turn") if heavy else 1.0, 0.001, "%s: share of the turn" % load_name)
		m.step(_slip(Vector2.LEFT), _still, TICK)
		t.equal(m.happened.has(FlightModel.SLIPPED), not heavy, "%s: slips" % load_name)
		t.equal(m.slipping(), not heavy, "%s: and moves aside" % load_name)
		if heavy:
			t.ok(m.speed > 33.5 and m.slip_wait == 0.0, "a slip refused costs nothing")


## Picked up or dropped in flight: speed and nose change by themselves, without a jerk.
func test_a_load_comes_and_goes_smoothly(t: Check) -> void:
	for case: Array in [[Vector2.ZERO, 0.0], [Vector2(0.0, 1.0), 0.0], [Vector2(0.7, 0.7), 0.0], [Vector2.ZERO, 1.0]]:
		var m := FlightModel.new()
		_fly(m, _ask(case[0], case[1]), 6.0)
		for load_name: StringName in [FlightModel.HEAVY, FlightModel.NOTHING, FlightModel.LIGHT, FlightModel.NOTHING]:
			var twin := FlightModel.new(m.position, m.yaw, m.pitch, m.speed)
			twin.weight = m.weight
			twin.steer = m.steer
			m.weight = load_name
			var asked := _ask(case[0], case[1])
			var before := m.speed
			m.step(asked, _still, TICK)
			twin.step(asked, _still, TICK)
			t.ok(absf(m.speed - twin.speed) < 0.02 and absf(m.pitch - twin.pitch) < 0.002 and absf(m.bank - twin.bank) < 0.001 and m.position.distance_to(twin.position) < 0.01, "%s to %s: speed %.3f to %.3f, %.3f with the old load" % [case, load_name, before, m.speed, twin.speed])
			_fly(m, asked, 6.0)


## Whoever has let go of the load flies exactly as if he had never had one.
func test_a_load_leaves_nothing_behind(t: Check) -> void:
	var free := FlightModel.new()
	var was := FlightModel.new()
	was.weight = FlightModel.HEAVY
	was.weight = FlightModel.LIGHT
	was.weight = FlightModel.NOTHING
	for i in 60 * 30:
		var asked := _ask(Vector2(sin(i * 0.01), cos(i * 0.017)))
		if i % 400 == 0:
			asked.slip = Vector2.RIGHT
		free.step(asked, _still, TICK)
		was.step(asked, _still, TICK)
	t.ok(free.position == was.position and free.speed == was.speed, "the same to the last digit")


## A slip up is paid with speed; what the speed cannot pay for is not gained.
func test_a_slow_slip_up_gains_little(t: Check) -> void:
	var m := FlightModel.new(Vector3.ZERO, 0.0, 0.0, 17.0)
	var plain := FlightModel.new(Vector3.ZERO, 0.0, 0.0, 17.0)
	m.step(_slip(Vector2.UP * -1.0), _still, TICK)
	t.ok(m.happened.has(FlightModel.SLIPPED), "it slips")
	t.near(m._slip_way.y, (17.0 * 17.0 - 14.0 * 14.0) / 19.62, 0.01, "metres up at 17 m/s")
	t.ok(plain.after_slip(17.0, m._slip_way.y) <= 14.01, "and it takes all speed above the stall")


## Only something that takes speed at once, like a slip when slow, stalls a kite. It is short, soft, and the stick
## goes on steering.
func test_a_stall_is_soft(t: Check) -> void:
	for up: float in [0.0, 1.0]:
		var m := FlightModel.new(Vector3.ZERO, 0.0, 0.0, 12.0)
		var lowest := 0.0
		var asked := _ask(Vector2(0.5, up))
		m.step(asked, _still, TICK)
		t.ok(m.stalled, "12 m/s is a stall")
		var from := m.yaw
		var seconds := _fly(m, asked, 20.0, func() -> bool:
			lowest = minf(lowest, m.pitch)
			return not m.stalled)
		t.ok(seconds < 2.5, "over after %.1f s" % seconds)
		t.ok(-m.position.y < 12.0, "costs %.0f m" % -m.position.y)
		t.ok(absf(m.yaw - from) > 0.15, "and turns by %.0f degrees meanwhile" % rad_to_deg(absf(m.yaw - from)))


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
