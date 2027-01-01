extends RefCounted
## Vesna's long shots: against the player as in flight 18, and for him as in 16.

const Duel := preload("res://tests/pilots_duel.gd")
const HIGH := 1500.0


## Flies evenly, or weaves, or flies at her, and answers a whistle after `react` seconds.
class Even:
	extends RefCounted
	var turn := 0.0
	var answer := ""
	var weave := 0.0
	var at_her := false
	var react := 0.7
	var rival: Rival
	var _side := 1.0
	var _answered := -INF
	var _time := 0.0

	func think(kite: Node3D, delta: float) -> KiteInput:
		_time += delta
		var asked := KiteInput.new()
		var model: FlightModel = kite.get(&"model")
		if rival.state == Rival.WARN and rival._warned_at != _answered and rival._time - rival._warned_at >= react:
			_answered = rival._warned_at
			if answer == "slip":
				asked.slip = Vector2(1.0, 0.0)
			elif answer == "turn":
				_side = -_side
		var x := turn * _side
		if weave > 0.0:
			x = turn * signf(sin(_time * TAU / weave))
		if at_her and rival._kite != null:
			x = Steering.toward(kite, rival._kite.position).x
		asked.steer = Vector2(x, (clampf((300.0 - kite.position.y) * 0.01, -0.2, 0.12 if model.speed > 24.0 else -0.05) - model.pitch) * 3.0)
		return asked


func _vesna() -> Vesna:
	var vesna := Vesna.new()
	vesna.setup({"long_shots": true})
	return vesna


## Flight 18: whoever goes on evenly is hit, whoever slips or turns the other way is not.
func test_against_you(t: Check) -> void:
	for case: Array in [["straight on", {}, 10.0, INF], ["at her", {"at_her": true}, 10.0, INF], ["circle", {"turn": 0.25}, 10.0, INF],
			["tight circle", {"turn": 0.45}, 10.0, INF], ["weaves, 6 s", {"turn": 0.3, "weave": 6.0}, 0.0, INF], ["weaves, 3 s", {"turn": 0.3, "weave": 3.0}, 0.0, INF],
			["circle, turns the other way", {"turn": 0.35, "answer": "turn"}, 0.0, 3.0], ["circle, slips", {"turn": 0.35, "answer": "slip"}, 0.0, 3.0],
			["straight on, slips", {"answer": "slip"}, 0.0, 3.0]]:
		var lost := 0.0
		var attacks := 0
		var quiet := 0.0
		var soonest := INF
		var near := INF
		var far := 0.0
		for k in 6:
			var vesna := _vesna()
			var duel := Duel.new("beginner", Duel.WAIT, false, k + 1, vesna)
			var you := Even.new()
			for key: String in case[1]:
				you.set(key, case[1][key])
			you.react = 0.4 + 0.1 * k
			you.rival = vesna
			duel.you.pilot = you
			duel.you.put(Vector3(0.0, 300.0, 0.0), k * 1.1, 34.0)
			while duel.time < 90.0:
				duel.you.hull = 1000.0
				duel.tick()
				if duel.time > 20.0:
					near = minf(near, vesna._distance)
					far = maxf(far, vesna._distance)
			attacks += duel.attacks.size()
			quiet = maxf(quiet, duel.quiet)
			soonest = minf(soonest, duel.first_hit)
			for one: float in duel.lost:
				lost += one
			t.equal(duel.trouble, [] as Array[String], "no trouble")
			duel.done()
		var each := lost / maxf(attacks, 1.0)
		print("VESNA long shots against %s: %.1f hull per shot, %d shots, quiet %.0f s, soonest %.1f s, %.0f to %.0f m away" % [case[0], each, attacks, quiet, soonest, near, far])
		t.ok(attacks > 20 and each >= case[2] and each <= case[3], "%s: %.1f hull per shot in %d" % [case[0], each, attacks])
		t.ok(quiet < 60.0, "%s: silent for %.0f s" % [case[0], quiet])


## Whole fights in open sky, without a rock: harder than flight 18, where rocks help.
func test_fights(t: Check) -> void:
	var fights := maxi(int(OS.get_environment("KITEWAKE_DUELS")), 6)
	for who: String in ["clumsy", "beginner", "expert"]:
		for case: Array in [[false, Duel.CHASE], [true, Duel.CHASE], [true, Duel.FROM_ABOVE]]:
			var slips: bool = case[0]
			var away := 0.0
			var dealt := 0.0
			var won := 0
			var fell := 0
			var quiet := 0.0
			var shots := 0
			var lost := 0.0
			var open := 0.0
			var times: Array[float] = []
			for k in fights:
				var vesna := _vesna()
				var duel := Duel.new(who, case[1], slips, k + 1, vesna)
				var was_open := false
				while duel.time < 240.0 and duel.you.hull > 0.0 and duel.him.hull > 0.0:
					duel.tick()
					if vesna.open and not was_open:
						away += vesna._distance
						open += 1.0
					was_open = vesna.open
				for one: float in duel.dealt:
					dealt += one
				won += int(duel.won())
				fell += int(duel.you.hull <= 0.0)
				times.append(duel.time)
				quiet = maxf(quiet, duel.quiet)
				shots += duel.attacks.size()
				for one: float in duel.lost:
					lost += one
				t.equal(duel.trouble, [] as Array[String], "no trouble")
				duel.done()
			times.sort()
			print("VESNA 18 %-8s %-16s won %d fell %d of %d, median %.0f s, shots %.1f, lost %.1f a shot, dealt %.1f, %.0f m away when she apologises, quiet %.0f s" % [who, "%s %s" % ["slips" if slips else "no slip", case[1]], won, fell, fights, times[times.size() / 2], shots / float(fights), lost / maxi(shots, 1), dealt / maxi(shots, 1), away / maxf(open, 1.0), quiet])
			t.ok(quiet < 60.0, "%s: silent for %.0f s" % [who, quiet])
			if case == [true, Duel.CHASE] and who != "clumsy":
				t.ok(won >= fights * 0.8, "%s slips and wins %d of %d" % [who, won, fights])
			elif not slips:
				t.ok(won < fights * 0.7, "%s does not slip and wins %d of %d" % [who, won, fights])


## From half her hull: two whistles, two shots as far apart as the rules say, and open only if both missed.
func test_second_half(t: Check) -> void:
	for slips: bool in [false, true]:
		var vesna := _vesna()
		var duel := Duel.new("beginner", Duel.WAIT, false, 3, vesna)
		var you := Even.new()
		you.answer = "slip" if slips else ""
		you.rival = vesna
		duel.you.pilot = you
		duel.you.put(Vector3(0.0, 300.0, 0.0), 0.0, 34.0)
		duel.tick()
		duel.him.hull = Rules.num("vesna.hull") * 0.5
		var shots: Array[float] = []
		var opened := 0
		var was_open := false
		while duel.time < 60.0:
			duel.you.hull = 1000.0
			duel.tick()
			if duel.him.asked.fire:
				shots.append(duel.time)
			opened += int(vesna.open and not was_open)
			was_open = vesna.open
		t.ok(shots.size() >= 6 and shots.size() % 2 == 0, "shots by twos: %d" % shots.size())
		for i in range(1, shots.size(), 2):
			t.near(shots[i] - shots[i - 1], Rules.num("vesna.half_hull_gap"), 0.06, "the second shot")
		if slips:
			t.ok(opened >= 2, "open after two dodges: %d times" % opened)
		else:
			t.equal(opened, 0, "no apology")
		duel.done()


## Flight 16: a raider in front of her is hit, one behind her is spared, and the player never.
func test_for_you(t: Check) -> void:
	var shots := 0
	var hit := 0
	var on_hit := [0, 0]
	for bird: String in ["gannet", "heron", "wren"]:
		for lead: bool in ([true, false] if bird == "gannet" else [true]):
			Game.start_flight("first_flight", 1)
			var world := Game.world
			var you := Leads.new()
			world.player.pilot = you
			world.put(world.player, {"position": [0, HIGH, 0], "yaw": 0, "speed": 32})
			var vesna := Vesna.new()
			vesna.setup({"friend": true, "long_shots": true})
			var her := world.add_kite(&"vesna", vesna, {"position": [30, HIGH, 10], "yaw": 0, "speed": 32})
			var raider := Raider.new()
			raider.setup({"bird": bird})
			var his := world.add_kite(&"raider", raider, {"position": [40 if bird == "gannet" else -150, HIGH + 60, 200], "yaw": 0, "speed": 34})
			you.him = his if lead else null
			var count := [0, 0, 0]
			var warned := func(kite: Node3D, _target: Node3D) -> void: count[0] += int(kite == her)
			var struck := func(kite: Node3D, by: Node3D, _damage: float, _at: Vector3) -> void:
				if by == her:
					count[1 if kite == his else 2] += 1
			var fired := [0]
			var about: Array[String] = []
			var bolt := [Vector3.ZERO, Vector3.ZERO, -1, INF]
			var on_state := func(_from: StringName, to: StringName, _why: String) -> void:
				if to == Rival.PASS:
					fired[0] += 1
					bolt[0] = her.position
					bolt[1] = vesna.aim
					bolt[2] = 0
					bolt[3] = INF
					about.append("%s turn %.2f, %.0f m" % [raider.state, vesna._your_turn, vesna._distance])
			vesna.state_changed.connect(on_state)
			Events.attack_warned.connect(warned)
			Events.bolt_hit.connect(struck)
			var far := 0.0
			for i in 60 * 70:
				world.player.hull = 100.0
				his.hull = Rules.num("raider.%s_hull" % bird)
				await t.tree.physics_frame
				if bolt[2] >= 0:
					bolt[0] += bolt[1] * 2.5
					bolt[2] += 1
					bolt[3] = minf(bolt[3], bolt[0].distance_to(his.position))
					if bolt[2] > 114:
						bolt[2] = -1
						about[-1] += ", missed by %.1f, then %s" % [bolt[3], raider.state]
				far = maxf(far, her.position.distance_to(world.player.position))
			vesna.state_changed.disconnect(on_state)
			Events.attack_warned.disconnect(warned)
			Events.bolt_hit.disconnect(struck)
			print("VESNA 16 %s, %s: %d whistles, %d shots, %d hits, at most %.0f m from you" % [bird, "you lead him to her" if lead else "you fly on", count[0], fired[0], count[1], far])
			for one: String in about:
				print("VESNA    ", one)
			t.equal(count[2], 0, "she never hits you")
			if not lead:
				t.equal(count[0], 0, "nobody comes before her nose by himself")
			else:
				shots += fired[0]
				hit += count[1]
			Game.to_title()
	print("VESNA 16: %d of %d shots hit" % [hit, shots])
	t.ok(shots >= 5 and hit >= shots * 0.75, "%d of %d shots hit" % [hit, shots])


## Turns until the raider is ahead, and so ahead of her too.
class Leads:
	extends RefCounted
	var him: Node3D = null

	func think(kite: Node3D, _delta: float) -> KiteInput:
		if him == null:
			return Steering.ask(kite, Vector3(0.0, clampf((1500.0 - kite.position.y) * 0.2, -5.0, 5.0), 0.0))
		var wish := Steering.toward(kite, him.position)
		wish.x = clampf(wish.x, -0.6, 0.6)
		wish.y = clampf((1500.0 - kite.position.y) * 0.2, -5.0, 5.0)
		return Steering.ask(kite, wish)
