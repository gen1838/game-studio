extends RefCounted
## Gannet, heron and wren alone, and several of them taking turns.

const Duel := preload("res://tests/pilots_duel.gd")
const HIGH := 1500.0


## Flies on, turns a little now and then, slips after a whistle, and never shoots.
class Dodges:
	extends RefCounted
	var slip_at := INF
	var _time := 0.0

	func think(kite: Node3D, delta: float) -> KiteInput:
		_time += delta
		var asked := KiteInput.new()
		var model: FlightModel = kite.get(&"model")
		asked.steer = Vector2(0.25 * signf(sin(_time * TAU / 40.0)), -model.pitch * 3.0)
		if _time >= slip_at:
			slip_at = INF
			asked.slip = Vector2(1.0, 0.0)
		return asked


func test_numbers(t: Check) -> void:
	for case: Array in [["gannet", "hull", "gannet_hull"], ["heron", "hull", "heron_hull"], ["heron", "bolt_damage", "heron_damage"],
			["heron", "warning_time", "heron_warning"], ["heron", "volley_size", "heron_volley"], ["wren", "hull", "wren_hull"], ["wren", "volley_size", "wren_volley"], ["wren", "attack_distance_max", "wren_distance"]]:
		var raider := Raider.new()
		raider.setup({"bird": case[0]})
		t.equal(raider.number(StringName(case[1])), Rules.num("raider." + case[2]), "%s %s" % [case[0], case[1]])
	var gannet := Raider.new()
	gannet.setup({})
	t.equal(gannet.number(&"volley_size"), Rules.num("first_rival.volley_size"), "a gannet shoots like the first rival")
	t.equal(gannet._forgiven(), 1, "one graze of five")
	gannet._known[&"volley_size"] = 1.0
	t.equal(gannet._forgiven(), 0, "but not the only bolt")


## KITEWAKE_DUELS fights for each line.
func test_fights(t: Check) -> void:
	var fights := maxi(int(OS.get_environment("KITEWAKE_DUELS")), 4)
	for bird: String in Raider.PLACES:
		for who: String in ["clumsy", "beginner", "expert"]:
			for slips: bool in [false, true]:
				var won := 0
				var fell := 0
				var quiet := 0.0
				var times: Array[float] = []
				var attacks := 0
				var fronts := 0
				var lost := 0.0
				var dealt := 0.0
				var soonest := INF
				for k in fights:
					var raider := Raider.new()
					raider.setup({"bird": bird})
					var duel := Duel.new(who, Duel.WAIT, slips, k + 1, raider)
					duel.fight(180.0)
					won += int(duel.won())
					fell += int(duel.you.hull <= 0.0)
					times.append(duel.time)
					quiet = maxf(quiet, duel.quiet)
					attacks += duel.attacks.size()
					fronts += duel.head_on
					soonest = minf(soonest, duel.first_hit)
					for one: float in duel.lost:
						lost += one
					for one: float in duel.dealt:
						dealt += one
					t.equal(duel.trouble, [] as Array[String], "no trouble")
					duel.done()
				times.sort()
				print("RAID %-6s %-8s %-7s won %d fell %d of %d, median %.0f s, attacks %.1f, head-on %.0f%%, per attack lost %.1f dealt %.0f, first hit %.1f s, quiet %.0f s" % [bird, who, "slips" if slips else "no slip", won, fell, fights, times[times.size() / 2], attacks / float(fights), 100.0 * fronts / maxi(attacks, 1), lost / maxi(attacks, 1), dealt / maxi(attacks, 1), soonest, quiet])
				t.ok(quiet < 60.0, "%s, %s: %.0f s without a pennant" % [bird, who, quiet])
				t.ok(soonest > 1.6, "%s: a bolt hits %.1f s after the pennant" % [bird, soonest])


## Flies evenly, `turn` as the stick's share, and answers a pennant after `react` seconds.
class Even:
	extends RefCounted
	var turn := 0.0
	var answer := ""
	var react := 0.7
	var rival: Rival
	var _side := 1.0
	var _answered := -INF

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var asked := KiteInput.new()
		var model: FlightModel = kite.get(&"model")
		if rival.state == Rival.WARN and rival._warned_at != _answered and rival._time - rival._warned_at >= react:
			_answered = rival._warned_at
			if answer == "slip":
				asked.slip = Vector2(1.0, 0.0)
			elif answer == "turn":
				_side = -_side
		asked.steer = Vector2(turn * _side, (clampf((300.0 - kite.position.y) * 0.01, -0.2, 0.12 if model.speed > 24.0 else -0.05) - model.pitch) * 3.0)
		return asked


## The heron punishes whoever goes on evenly. A slip or another turn answers him.
func test_heron_shoots_circles(t: Check) -> void:
	for case: Array in [["straight on", 0.0, "", 6.0, INF], ["circle", 0.25, "", 6.0, INF], ["tight circle", 0.45, "", 6.0, INF],
			["circle, turns the other way", 0.35, "turn", 0.0, 2.0], ["circle, slips", 0.35, "slip", 0.0, 2.0], ["straight on, slips", 0.0, "slip", 0.0, 2.0]]:
		var lost := 0.0
		var attacks := 0
		var quiet := 0.0
		for k in 6:
			var heron := Raider.new()
			heron.setup({"bird": "heron"})
			var duel := Duel.new("beginner", Duel.WAIT, false, k + 1, heron)
			var you := Even.new()
			you.turn = case[1]
			you.answer = case[2]
			you.react = 0.4 + 0.1 * k
			you.rival = heron
			duel.you.pilot = you
			duel.you.put(Vector3(0.0, 300.0, 0.0), k * 1.1, 34.0)
			while duel.time < 120.0:
				duel.you.hull = 1000.0
				duel.tick()
			attacks += duel.attacks.size()
			quiet = maxf(quiet, duel.quiet)
			for one: float in duel.lost:
				lost += one
			duel.done()
		var each := lost / maxf(attacks, 1.0)
		print("RAID heron against %s: %.1f hull per attack, %d attacks, quiet %.0f s" % [case[0], each, attacks, quiet])
		t.ok(attacks > 10 and each >= case[3] and each <= case[4], "%s: %.1f hull per attack in %d" % [case[0], each, attacks])
		t.ok(quiet < 60.0, "%s: silent for %.0f s" % [case[0], quiet])


## In the real game: one pennant at a time, room after each volley, and nobody disturbs an opening.
func test_taking_turns(t: Check) -> void:
	for birds: Array in [["gannet", "heron"], ["gannet", "heron", "wren"], ["gannet", "gannet", "gannet"]]:
		Game.start_flight("first_flight", 1)
		var world := Game.world
		var you := Dodges.new()
		world.player.pilot = you
		world.put(world.player, {"position": [0, HIGH, 0], "yaw": 0, "speed": 34})
		var raiders: Array[Raider] = []
		for i in birds.size():
			var raider := Raider.new()
			raider.setup({"bird": birds[i]})
			world.add_kite("raider%d" % i, raider, {"position": [80 * i - 80, HIGH + 60, 150 - 300 * (i % 2)], "yaw": 0, "speed": 34})
			raiders.append(raider)
		var up := {}
		var clock := [0.0]
		var ended := [-INF]
		var counts := {}
		var trouble: Array[String] = []
		var on_warn := func(kite: Node3D, _target: Node3D) -> void:
			if not up.is_empty():
				trouble.append("two pennants at %.0f s" % clock[0])
			for other: Raider in raiders:
				if other.open:
					trouble.append("a pennant in an opening at %.0f s" % clock[0])
				if other._kite != kite and other.rested() < Rules.num("fight.next_warning"):
					trouble.append("too soon at %.0f s" % clock[0])
			up[kite] = true
			counts[str(kite.name)] = counts.get(str(kite.name), 0) + 1
			you.slip_at = you._time + 0.6
		var on_end := func(kite: Node3D) -> void: up.erase(kite)
		Events.attack_warned.connect(on_warn)
		Events.attack_ended.connect(on_end)
		var last := 0.0
		var quiet := 0.0
		var before := 0
		for i in 60 * 150:
			clock[0] = i / 60.0
			world.player.hull = 100.0
			await t.tree.physics_frame
			var now := 0
			for name: String in counts:
				now += counts[name]
			if now > before:
				before = now
				last = clock[0]
			quiet = maxf(quiet, clock[0] - last)
		Events.attack_warned.disconnect(on_warn)
		Events.attack_ended.disconnect(on_end)
		print("RAID turns %s: %s in 150 s, longest silence %.0f s" % [birds, counts, quiet])
		t.equal(trouble, [] as Array[String], "%s take turns" % [birds])
		t.equal(counts.size(), birds.size(), "everybody attacks: %s" % counts)
		t.ok(quiet < 60.0, "silent for %.0f s" % quiet)
		Game.to_title()


## Flight 14, second half: two circle the chimney. Whoever stays away has peace, whoever comes is attacked by turns,
## and a bell draws both away.
func test_two_guards(t: Check) -> void:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	var chimney := Vector3(0.0, HIGH, -600.0)
	var raiders: Array[Raider] = []
	for i in 2:
		var raider := Raider.new()
		raider.setup({"bird": ["gannet", "heron"][i], "habit": "guards", "place": [chimney.x, chimney.y, chimney.z]})
		world.add_kite("raider%d" % i, raider, {"position": [80 * i - 40, HIGH, -640], "yaw": 180 * i, "speed": 34})
		raiders.append(raider)
	var warned := {}
	var on_warn := func(kite: Node3D, _target: Node3D) -> void: warned[str(kite.name)] = warned.get(str(kite.name), 0) + 1
	Events.attack_warned.connect(on_warn)
	var circles := Circles.new()
	circles.middle = Vector3(0.0, HIGH, 200.0)
	world.player.pilot = circles
	world.put(world.player, {"position": [60, HIGH, 200], "yaw": 0, "speed": 30})
	await t.ticks(60 * 30)
	t.equal(warned.size(), 0, "far away nobody attacks: %s" % warned)
	for raider: Raider in raiders:
		t.ok(raider._at.distance_to(chimney) < 200.0, "they circle the chimney, %.0f m from it" % raider._at.distance_to(chimney))
	Events.bell_rung.emit(world.player, Vector3(0.0, HIGH, -250.0))
	var away := [INF, INF]
	for i in 60 * 14:
		await t.tree.physics_frame
		for k in 2:
			away[k] = minf(away[k], raiders[k]._at.distance_to(Vector3(0.0, HIGH, -250.0)))
	t.ok(away.max() < 150.0, "both come to look where it rang: %.0f and %.0f m" % away)
	circles.middle = chimney
	world.put(world.player, {"position": [60, HIGH, -560], "yaw": 0, "speed": 30})
	for i in 60 * 90:
		world.player.hull = 100.0
		await t.tree.physics_frame
	print("RAID two guards: %s in 90 s at the chimney" % warned)
	t.equal(warned.size(), 2, "in the chimney's air both attack: %s" % warned)
	Events.attack_warned.disconnect(on_warn)
	Game.to_title()


class Circles:
	extends RefCounted
	var middle := Vector3.ZERO

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var wish := Steering.circle(kite, middle, 60.0)
		wish.y = clampf((middle.y - kite.position.y) * 0.3, -8.0, 8.0) if kite.get(&"speed") > 21.0 else -5.0
		return Steering.ask(kite, wish)
