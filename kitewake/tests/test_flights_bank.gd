extends RefCounted
## Flight 18, Please Bank Left: rocks against long shots. Without KITEWAKE_WHO one fight of each kind of player, and
## each must win it. KITEWAKE_FIGHTS says how many each.

const Pilots := preload("res://tests/flights_pilots.gd")


func test_trying(t: Check) -> void:
	var people := OS.get_environment("KITEWAKE_WHO").split(",", false)
	var only := int(OS.get_environment("KITEWAKE_ONLY"))
	for who: String in people if not people.is_empty() else PackedStringArray(["rocks clumsy", "rocks beginner", "rocks expert"]):
		for number in maxi(int(OS.get_environment("KITEWAKE_FIGHTS")), 1):
			if only > 0 and number + 1 != only:
				continue
			var how := await _fly(t, who, number + 1, 240.0)
			_tell("%s %d" % [who, number + 1], how)
			t.ok(how["ended"] or not people.is_empty(), "%s: over within 240 s" % who)
			if how["ended"] and people.is_empty():
				for key: String in ["100", "110", "130", "140", "180", "190", "200", "210", "220"]:
					t.ok("a2_f18_" + key in how["spoken"], "%s: %s is said" % [who, key])


func _fly(t: Check, who: String, number: int, most: float, from := "", watch := Callable()) -> Dictionary:
	var how := {"shots": 0, "covered": 0, "longest": 0.0}
	var seen := [-INF]
	var both := func() -> void:
		if Game.phase == Game.FLYING and Game.world != null and Game.world.runner != null:
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			if facts.sheltered_at > seen[0]:
				how["covered"] += 1
			seen[0] = maxf(facts.sheltered_at, -INF)
			how["longest"] = maxf(how["longest"], facts.hidden)
			if OS.has_environment("KITEWAKE_TRACE") and facts.is_here("vesna") and Engine.get_physics_frames() % 45 == 0:
				var her: Node3D = facts.kites["vesna"]
				var she: Rival = facts.pilots["vesna"]
				print("NOTE %4.0f s, me x %.0f z %.0f y %.0f %.0f m/s hull %.0f shots %.0f; she %.0f m, %.0f m/s, %s%s, place %.0f m from her, hull %.2f, hidden %.1f, off his nose %.0f, wind %.0f" % [facts.seconds, facts.player.position.x, facts.player.position.z, facts.player.position.y, facts.player.get(&"speed"), facts.player.get(&"hull"), facts.player.get(&"shots"), her.position.distance_to(facts.player.position), her.get(&"speed"), she.state, " OPEN" if she.open else "", she.place.distance_to(her.position), facts.bout.hull("vesna"), facts.hidden, rad_to_deg((-facts.player.basis.z).angle_to(her.position - facts.player.position)), her.position.y - facts.player.position.y])
		if watch.is_valid():
			watch.call()
	var warned := func(_kite: Node3D, _target: Node3D) -> void: how["shots"] += 1
	Events.attack_warned.connect(warned)
	how.merge(await Pilots.fly(t, "unfinished/please_bank_left", func(map: LaneMap, _step: int) -> Object: return Closer.new(map, who, number), most, 1000, both, from))
	Events.attack_warned.disconnect(warned)
	return how


func _tell(who: String, how: Dictionary) -> void:
	var facts: FlightFacts = how["facts"]
	print("FLOWN Please Bank Left, %s: %.0f s, ended %s, steps at %s, falls %d %s, whistles %d, stopped by rock %d, hidden at most %.0f s, her hull %.2f, my hits %s, spoken %s" % [who, how["seconds"], how["ended"], how["steps"], how["falls"],
			how["where"].filter(func(one: Array) -> bool: return one[0] != "hull"), how["shots"], how["covered"], how["longest"], facts.bout.hull("vesna"), facts.bout.struck, how["spoken"].map(func(key: String) -> String: return key.right(3))])


## npc's simulated people, "clumsy", "beginner" or "expert", who see late, aim with a wandering hand and miss whistles.
## "open": chases her and looks at no rock. "slips": the same, and slips at a whistle. "rocks": never slips; behind the
## nearest rock at a whistle, on to the next one after the shot, and shoots when he sees her open.
## "both": the way of "rocks", and he slips at a whistle as well. "waits": stays behind the first rock. "up": holds up.
class Closer:
	extends RefCounted
	const Duel := preload("res://tests/pilots_duel.gd")
	var _who := ""
	var _person := Duel.Person.new()
	var _rocks: Array[Vector3] = []
	var _late := 0.6
	var _whistled := -INF
	var _time := 0.0
	var _side := 1.0
	var _turning := 0.0

	func _init(map: LaneMap, who: String, number: int) -> void:
		_who = who.get_slice(" ", 0)
		Pilots.tries += 1
		_person.skill = Duel.PEOPLE[who.get_slice(" ", 1) if " " in who else "beginner"]
		_person.plan = Duel.CHASE
		_person.slips = _who in ["slips", "both"]
		_person.chance.seed = hash("person %d" % (number * 1000 + Pilots.tries))
		_late = maxf(0.3, _person.chance.randfn(_person.skill["react"], _person.skill["spread"]))
		for i in 5:
			_rocks.append(LaneMap.point(map.islands()["five_rocks_%d" % (i + 1)]["centre"]))

	func think(kite: Node3D, delta: float) -> KiteInput:
		_time += delta
		var asked := KiteInput.new()
		if _who == "up":
			asked.steer = Vector2(0.0, 1.0)
			return asked
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var her: Node3D = facts.kites.get("vesna")
		if not is_instance_valid(her) or "vesna" in facts.bout.fallen:
			return asked
		var pilot: Rival = her.get(&"pilot")
		if pilot._kite == null:
			return asked
		_person.rival = pilot
		var model: FlightModel = kite.get(&"model")
		asked = _person.think(kite, delta)
		# Steering.ask below begins with empty hands: the slip must not be lost.
		var slip := asked.slip
		var danger: bool = pilot.state in [Rival.WARN, Rival.VOLLEY] or not pilot.get(&"_out").is_empty()
		if danger and _whistled < 0.0:
			_whistled = _time
		elif not danger:
			_whistled = -INF
		var height := clampf((235.0 - kite.position.y) * 0.4, -10.0, 8.0)
		var gap := her.position.distance_to(kite.position)
		if _who in ["rocks", "both", "waits"]:
			var rock := _rocks[0] if _who == "waits" else _next(kite)
			if _who != "waits" and not rock.is_finite():
				rock = _another(kite.position, pilot.get(&"_looked_at"))
			# He shoots from there as well, else waiting could not win in any case.
			if _who == "waits" and not (pilot.open and facts.hidden == 0.0 and gap < 150.0):
				var shade := _shade(rock, her.position, kite.position.y)
				var wish := Steering.circle(kite, shade, 40.0) if shade.distance_to(kite.position) < 80.0 else Steering.toward(kite, shade)
				asked = Steering.ask(kite, Vector3(wish.x, height, 0.0))
			elif _who == "waits":
				pass
			elif _whistled > 0.0 and _time - _whistled >= _late and _nearest(kite.position).distance_to(kite.position) < 170.0:
				var wish := Steering.toward(kite, _shade(_nearest(kite.position), her.position, kite.position.y))
				asked = Steering.ask(kite, Vector3(wish.x, height, 0.0))
			elif rock.is_finite() and not (pilot.open and facts.hidden == 0.0 and gap < 260.0):
				var wish := Steering.toward(kite, _shade(rock, her.position, kite.position.y))
				asked = Steering.ask(kite, Vector3(wish.x, height, 0.0))
		asked.slip = slip
		# Also on the way to a rock.
		if not (pilot.open and gap < 150.0 and facts.hidden == 0.0):
			_person._ease(model, asked)
		# People see rock, and cloud below them.
		_turning = maxf(_turning - delta, 0.0)
		var ahead := Steering.heading(kite)
		if _turning <= 0.0 and _blocked(kite, ahead):
			_turning = 0.5
			_side = -1.0 if _blocked(kite, ahead.rotated(Vector3.UP, -0.6)) else 1.0
		if _turning > 0.0:
			asked.steer.x = _side
		if kite.position.y < 125.0:
			asked.steer.y = 0.8
		return asked

	func _shade(rock: Vector3, her: Vector3, height: float) -> Vector3:
		var away := (rock - her) * Vector3(1, 0, 1)
		var at := rock + away.normalized() * 78.0
		return Vector3(at.x, height, at.z)

	## The first rock he has not passed yet; none is left behind the last.
	func _next(kite: Node3D) -> Vector3:
		for rock: Vector3 in _rocks:
			if kite.position.x > rock.x + 70.0:
				return rock
		return Vector3.INF

	## Among the last rocks: the nearest behind which she has not just looked.
	func _another(at: Vector3, looked: Vector3) -> Vector3:
		var best := Vector3.INF
		for rock: Vector3 in _rocks:
			if looked.is_finite() and rock.distance_to(looked) < 130.0:
				continue
			if not best.is_finite() or rock.distance_to(at) < best.distance_to(at):
				best = rock
		return best

	func _nearest(at: Vector3) -> Vector3:
		var best := _rocks[0]
		for rock: Vector3 in _rocks:
			if rock.distance_to(at) < best.distance_to(at):
				best = rock
		return best

	func _blocked(kite: Node3D, way: Vector3) -> bool:
		var ray := PhysicsRayQueryParameters3D.create(kite.position, kite.position + way * 75.0, 1)
		var wide := way.cross(Vector3.UP).normalized() * 9.0
		var space := kite.get_world_3d().direct_space_state
		for side: Vector3 in [Vector3.ZERO, wide, -wide]:
			ray.from = kite.position + side
			ray.to = ray.from + way * 75.0
			if not space.intersect_ray(ray).is_empty():
				return true
		return false
