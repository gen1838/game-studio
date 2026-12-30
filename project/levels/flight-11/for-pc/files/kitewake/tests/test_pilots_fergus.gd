extends RefCounted
## Fergus: hides with a false bell, strikes whoever goes to it, comes out for whoever does not, and from half his
## hull on comes to your bell.

const Duel := preload("res://tests/pilots_duel.gd")


## Clouds on both sides of a way north, as banks 300 m apart, and nothing between them.
class Banks:
	extends Node
	static var AIR: Array = _banks()

	static func _banks() -> Array:
		var all := []
		for i in range(-3, 40):
			all.append({"kind": "cloud", "at": [230 if i % 2 == 0 else -230, 190, -300 * i], "size": [220, 160, 220]})
		return all

	func sample_air(at: Vector3, out: Air) -> void:
		for air: Dictionary in AIR:
			out.cloud = maxf(out.cloud, LaneMap.amount(air, at))


## Holds a height and turns all the time: the stick's share.
class Turning:
	extends RefCounted
	var turn := 0.2

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var asked := KiteInput.new()
		var model: FlightModel = kite.get(&"model")
		asked.steer = Vector2(turn, ((150.0 - kite.position.y) * 0.01 - model.pitch) * 3.0 if model.speed > 22.0 else -0.2 - model.pitch)
		return asked


## Flies to a point.
class Goes:
	extends RefCounted
	var to := Vector3.ZERO

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var asked := KiteInput.new()
		var model: FlightModel = kite.get(&"model")
		var off := to - kite.position
		var ahead := -kite.basis.z
		asked.steer = Vector2(Vector2(ahead.x, ahead.z).angle_to(Vector2(off.x, off.z)) * 2.0, -model.pitch * 3.0).limit_length(1.0)
		return asked


## Goes to a point and slips once in every attack.
class GoesAndSlips:
	extends Goes
	var him: Fergus
	var _answered := -INF

	func think(kite: Node3D, delta: float) -> KiteInput:
		var asked := super(kite, delta)
		if him.state == Rival.WARN and him._warned_at != _answered and him._time - him._warned_at > 0.6:
			_answered = him._warned_at
			asked.slip = Vector2.RIGHT
		return asked


func test_numbers(t: Check) -> void:
	var him := Fergus.new()
	for key: String in ["hull", "warning_time", "volley_size", "bolt_damage", "dive_speed"]:
		t.equal(him.number(StringName(key)), Rules.num("fergus." + key), key)
	t.equal(him.number(&"attack_distance_max"), Rules.list("fergus.distance")[1], "distance")


func test_lure(t: Check) -> void:
	# Goes to the bell: struck soon. Keeps away: he comes out, in sight for a while before the whistle.
	for goes: bool in [true, false]:
		var duel := _duel("beginner", Duel.WAIT, true, 1)
		var him: Fergus = duel.rival
		var you := Goes.new()
		you.to = Vector3(0.0, 150.0, 0.0)
		duel.you.pilot = you
		var strokes: Array[Vector3] = []
		var on_stroke := func(kite: Node3D, at: Vector3, lies: bool) -> void:
			if kite == duel.him and lies:
				strokes.append(at)
		Events.bell_answered.connect(on_stroke)
		var out_at := INF
		while duel.time < 90.0 and duel.attacks.is_empty():
			duel.you.hull = 1000.0
			if goes and him.state == Fergus.HIDE:
				you.to = him.bell_at
			duel.tick()
			if him.state == Fergus.COMES_OUT:
				out_at = minf(out_at, duel.time)
		Events.bell_answered.disconnect(on_stroke)
		t.ok(not strokes.is_empty(), "his cracked bell rings: %d" % strokes.size())
		if not strokes.is_empty():
			t.ok(LaneMap.amount(him.cloud, strokes[0]) > 0.9, "from the middle of a cloud")
		t.ok(not duel.attacks.is_empty(), "he attacks")
		if goes:
			t.ok(out_at == INF, "whoever goes there is struck without seeing him")
		else:
			t.ok(duel.time - out_at > 3.0, "he is seen %.1f s before he whistles" % (duel.time - out_at))
		_stop(duel)


## He hides in the nearest cloud that is at least `hide_away` from you. If all are nearer, in the nearest.
func test_does_not_hide_beside_you(t: Check) -> void:
	var him := Fergus.new()
	him._at = Vector3(0.0, 190.0, 0.0)
	him._you = Vector3(60.0, 190.0, 0.0)
	him.warm_air = [100, 400, 300, 350].map(func(x: int) -> Dictionary: return {"kind": "cloud", "at": [x, 190, 0], "size": [220, 160, 220]})
	him._go_home(him.number(&"hide_away"))
	t.equal(him.bell_at.x, 350.0, "the nearest of those far enough from you")
	him._go_home()
	t.equal(him.bell_at.x, 100.0, "on his way home simply the nearest")
	him.warm_air = [200, 100, 150].map(func(x: int) -> Dictionary: return {"kind": "cloud", "at": [x, 190, 0], "size": [220, 160, 220]})
	him._go_home(him.number(&"hide_away"))
	t.equal(him.bell_at.x, 100.0, "none is far enough: the nearest")


## Whoever goes to the bell and slips cleanly keeps his hull and gets shots, but no opening, and Fergus is back in the white.
## The next attack comes without hiding, and the same slip opens him. After that he hides again.
func test_no_opening_out_of_the_trap(t: Check) -> void:
	var ordinary := 0
	for k in 6:
		var duel := _duel("beginner", Duel.WAIT, true, k + 1)
		var him: Fergus = duel.rival
		var you := GoesAndSlips.new()
		you.him = him
		you.to = Vector3(0.0, 150.0, -4000.0)
		duel.you.pilot = you
		var states: Array[StringName] = []
		var on_state := func(_from: StringName, to: StringName, _why: String) -> void: states.append(to)
		var open_after: Array[bool] = [false, false, false]
		var white := false
		var clean := false
		var went := false
		while duel.time < 200.0 and duel.attacks.size() < 3:
			duel.you.hull = 1000.0
			duel.him.hull = him.number(&"hull")
			if him.state == Fergus.HIDE and not went:
				you.to = him.bell_at
			elif him.state != Fergus.HIDE and him._trap and not went:
				went = true
				him.state_changed.connect(on_state)
			elif went and not duel.attacks.is_empty():
				you.to = Vector3(0.0, 150.0, duel.you.position.z - 1000.0)
			if him.state == Fergus.GOES_HOME:
				clean = clean or him._clean
			duel.tick()
			open_after[duel.attacks.size() - 1] = open_after[duel.attacks.size() - 1] or him.open and not duel.attacks.is_empty()
			white = white or states.has(Fergus.GOES_HOME) and Air.sample(duel.him.position).cloud > 0.5
		t.ok(went and clean, "run %d: he went, and slipped cleanly" % k)
		t.ok(not open_after[0], "run %d: no opening out of the trap" % k)
		t.equal(states.count(Fergus.GOES_HOME), 1, "run %d: once on his way home" % k)
		t.ok(white, "run %d: into the white" % k)
		var second := states.find(Rival.WARN, states.find(Fergus.GOES_HOME))
		var hidden := states.find(Fergus.HIDE)
		t.ok(second > 0 and (hidden < 0 or hidden > second), "run %d: the next attack comes without hiding" % k)
		ordinary += int(open_after[1])
		if duel.attacks.size() > 2:
			t.ok(hidden > second, "run %d: before the third he hides again" % k)
		_stop(duel)
	t.ok(ordinary >= 5, "the next attack opens him: %d of 6" % ordinary)


## The answer to your ring is the cracked bell, as late as the sound needs.
func test_false_answer(t: Check) -> void:
	var duel := _duel("beginner", Duel.WAIT, true, 1)
	var him: Fergus = duel.rival
	var you := Goes.new()
	you.to = Vector3(0.0, 150.0, 0.0)
	duel.you.pilot = you
	while duel.time < 30.0 and him.state != Fergus.HIDE:
		duel.tick()
	him._next_stroke = duel.time + 100.0
	var far := duel.you.position.distance_to(him.bell_at)
	him._on_bell_rung(duel.you, duel.you.position)
	t.near(him._next_stroke - him._time, 2.0 * far / Rules.num("later.bell_sound_speed"), 0.05, "seconds until the answer")
	_stop(duel)


## Whoever earned an opening has him in clear view until it is over. Then he makes for a cloud.
func test_flees_into_cloud(t: Check) -> void:
	var fled := 0
	var trips := 0
	var open_in_cloud := 0
	var open_for := 0
	for k in 4:
		var duel := _duel("beginner", Duel.WAIT, true, k + 1)
		duel.person.slip_at = 0.6
		var him: Fergus = duel.rival
		var left := INF
		while duel.time < 120.0:
			duel.you.hull = 1000.0
			duel.him.hull = him.number(&"hull")
			var before := him.state
			duel.tick()
			var white := Air.sample(duel.him.position).cloud > 0.5
			open_for += int(him.open)
			open_in_cloud += int(him.open and white)
			if him.state == Rival.LEAVE and before != Rival.LEAVE:
				left = duel.time
				trips += 1
			if left < INF and white:
				fled += 1
				left = INF
		_stop(duel)
	t.ok(trips >= 4 and fled >= trips - 4, "%d of %d times he fled into a cloud" % [fled, trips])
	t.ok(open_in_cloud * 10 < open_for, "open for %.0f s, of which %.1f in cloud" % [open_for * Duel.DT, open_in_cloud * Duel.DT])


## Half hull: silent, and he comes when you ring.
func test_second_half(t: Check) -> void:
	var duel := _duel("beginner", Duel.WAIT, true, 2)
	var him: Fergus = duel.rival
	duel.you.pilot = Turning.new()
	while duel.time < 30.0 and him.state != Fergus.HIDE:
		duel.tick()
	t.near(him.hull_floor, him.number(&"hull") * 0.5, 0.01, "his hull stops at half")
	duel.him.hull = him.hull_floor
	var strokes := [0]
	var on_stroke := func(_kite: Node3D, _at: Vector3, _lies: bool) -> void: strokes[0] += 1
	Events.bell_answered.connect(on_stroke)
	for i in 60 * 30:
		duel.tick()
	t.equal(strokes[0], 0, "his bell is silent")
	t.equal(him.state, Rival.WAIT, "he listens")
	t.ok(duel.attacks.is_empty(), "and does not attack")
	him._on_bell_rung(duel.you, duel.you.position)
	var rung := duel.time
	while duel.time < rung + 50.0 and duel.attacks.is_empty():
		duel.you.hull = 1000.0
		duel.tick()
	t.ok(not duel.attacks.is_empty() and duel.time - rung > 3.0, "you ring, and he attacks after %.0f s" % (duel.time - rung))
	Events.bell_answered.disconnect(on_stroke)
	_stop(duel)


## In both halves, however you turn. In the second you ring whenever he waits.
func test_circling_is_no_hiding_place(t: Check) -> void:
	for low: bool in [false, true]:
		for turn: float in [0.0, 0.1, 0.2, 0.3, 0.45, 0.6]:
			var duel := _duel("beginner", Duel.WAIT, false, 1)
			var him: Fergus = duel.rival
			var you := Turning.new()
			you.turn = turn
			duel.you.pilot = you
			while duel.time < 180.0:
				duel.you.hull = 1000.0
				duel.him.hull = him.number(&"hull") * (0.5 if low else 1.0)
				if him.state == Rival.WAIT and him._since > 5.0 and him._time > him._bell_until:
					him._on_bell_rung(duel.you, him._at)
				duel.tick()
			t.ok(duel.quiet < 60.0, "%s half, turning by %.2f: silent for %.0f s" % ["second" if low else "first", turn, duel.quiet])
			_stop(duel)


## KITEWAKE_DUELS fights for each line; without it a few, to see that nobody waits for ever.
func test_fights(t: Check) -> void:
	var fights := maxi(int(OS.get_environment("KITEWAKE_DUELS")), 3)
	for who: String in ["clumsy", "beginner", "expert"]:
		for slips: bool in [false, true]:
			var won := 0
			var fell := 0
			var quiet := 0.0
			var times: Array[float] = []
			var attacks := 0.0
			var dealt := 0.0
			var lost := 0.0
			var rings := 0.0
			for k in fights:
				var duel := _duel(who, Duel.WAIT, slips, k + 1)
				var him: Fergus = duel.rival
				while duel.time < 300.0 and duel.you.hull > 0.0 and duel.him.hull > 0.0:
					# In the second half he rings when he has waited five seconds.
					if him.state == Rival.WAIT and him._since > 5.0 and him._time > him._bell_until:
						him._on_bell_rung(duel.you, duel.you.position)
						rings += 1.0
					duel.tick()
				won += int(duel.won())
				fell += int(duel.you.hull <= 0.0)
				quiet = maxf(quiet, duel.quiet)
				times.append(duel.time)
				attacks += duel.attacks.size()
				for one: float in duel.dealt:
					dealt += one
				for one: float in duel.lost:
					lost += one
				t.equal(duel.trouble, [] as Array[String], "no trouble")
				_stop(duel)
			times.sort()
			print("FERGUS %-8s %-7s won %d fell %d of %d, median %.0f s, attacks %.1f, per attack lost %.0f dealt %.0f, rings %.1f, quiet %.0f s at most" % [who, "slips" if slips else "no slip", won, fell, fights, times[times.size() / 2], attacks / fights, lost / maxf(attacks, 1.0), dealt / maxf(attacks, 1.0), rings / fights, quiet])
			t.ok(quiet < 60.0, "%s: %.0f s without a pennant" % [who, quiet])


func _duel(who: String, plan: StringName, slips: bool, seed_value: int) -> Duel:
	var sky := Banks.new()
	Air.source = sky
	var him := Fergus.new()
	him.setup({})
	him.warm_air = Banks.AIR
	return Duel.new(who, plan, slips, seed_value, him)


func _stop(duel: Duel) -> void:
	duel.done()
	Air.source.free()
	Air.source = null
