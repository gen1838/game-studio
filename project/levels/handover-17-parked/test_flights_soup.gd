extends RefCounted
## Flight 17, following Vesna unseen: whoever gets out of her mirror at the glint comes through, whoever only flies behind her does not.

const Pilots := preload("res://tests/flights_pilots.gd")


## Limits by the designer: a beginner gets home every time and is caught three times at most, a clumsy one gets home in four of five.
func test_soup(t: Check) -> void:
	var runs := _runs()
	for who: String in ["expert", "beginner", "clumsy"]:
		var home := 0
		for number in runs:
			var how := await _fly(t, who, number + 1, 400.0)
			_tell("%s %d" % [who, number + 1], how)
			home += int(how["ended"])
			if who == "beginner":
				t.ok(_caught(how) <= 3, "beginner %d: caught three times at most, was %d" % [number + 1, _caught(how)])
			if how["ended"]:
				for key: String in ["100", "110", "150", "160", "190", "200", "210"]:
					t.ok("a2_f17_" + key in how["spoken"], "%s: %s is said" % [who, key])
		t.ok(home >= runs - int(who == "clumsy" and runs >= 5), "%s: home in %d of %d" % [who, home, runs])


## Only to tell which change did the work: near her, but with the old warning of 1 s. Asks nothing.
func test_old_warning(t: Check) -> void:
	if not OS.has_environment("KITEWAKE_LONG"):
		t.ok(true, "only in long runs")
		return
	var kept: float = Rules.num("follow.mirror_warning")
	Rules._values["follow.mirror_warning"] = 1.0
	for who: String in ["expert", "beginner"]:
		_tell("old warning, %s" % who, await _fly(t, who, 1, 400.0))
	Rules._values["follow.mirror_warning"] = kept
	t.equal(Rules.num("follow.mirror_warning"), kept, "the number is put back")


## The idea: straight behind her, without a care for the glint, nobody gets past the second look.
func test_only_behind(t: Check) -> void:
	var how := await _fly(t, "straight", 1, 60.0)
	_tell("only behind her", how)
	t.ok(how["steps"].is_empty() and "a2_f17_170" in how["spoken"], "caught, and not past the first step")


## The second turn. Behind the rock or in the cloud a beginner comes through unnoticed in four of five. Staying on her tail, or
## waiting in the open, wherever it is, does not do: caught in four of five (the designer's decision).
func test_round_the_rock(t: Check) -> void:
	var runs := _runs()
	for who: String in ["expert, with", "beginner, with", "beginner, cloud", "clumsy, with", "clumsy, cloud", "beginner, straight", "beginner, aside",
			"beginner, east", "beginner, north", "beginner, south", "beginner, west", "beginner, stays"]:
		var through := 0
		for number in runs:
			var how := await _fly(t, who, number + 1, 45.0, "rock", 1)
			_tell("at the rock, %s %d" % [who, number + 1], how)
			through += int(how["steps"].size() > 0 and _caught(how) == 0)
		Pilots.tell("ROCK %s: through unseen in %d of %d" % [who, through, runs])
		if who in ["beginner, with", "beginner, cloud"]:
			t.ok(through >= runs - int(runs >= 5), "%s: comes through, %d of %d" % [who, through, runs])
		elif who.begins_with("beginner"):
			t.ok(through <= int(runs >= 5), "%s: does not come through, %d of %d" % [who, through, runs])


## The row with the old script, which cuts the corner at 85 m, so that nobody takes the script's gain for the lamp's. Only those
## who go round the rock use the ring. Asks nothing: the verdict counts at 100 m.
func test_old_ring(t: Check) -> void:
	t.ok(true, "looks only")
	if not OS.has_environment("KITEWAKE_LONG"):
		return
	Shadow.ring = 85.0
	for who: String in ["expert, with", "beginner, with", "clumsy, with"]:
		var through := 0
		for number in _runs():
			var how := await _fly(t, who, number + 1, 45.0, "rock", 1)
			_tell("at the rock, ring 85, %s %d" % [who, number + 1], how)
			through += int(how["steps"].size() > 0 and _caught(how) == 0)
		Pilots.tell("ROCK ring 85, %s: through unseen in %d of %d" % [who, through, _runs()])
	Shadow.ring = 100.0


## For looking into single flights: KITEWAKE_LOOK="beginner, cloud/1/rock;beginner/3/between". Asks nothing.
func test_look(t: Check) -> void:
	t.ok(true, "looks only")
	for each: String in OS.get_environment("KITEWAKE_LOOK").split(";", false):
		var parts := each.split("/")
		_tell(each, await _fly(t, parts[0], int(parts[1]), 45.0, parts[2], 1))


func _runs() -> int:
	return 5 if OS.has_environment("KITEWAKE_LONG") else 1


func _caught(how: Dictionary) -> int:
	return how["spoken"].count("a2_f17_170") + how["spoken"].count("a2_f17_180")


## Somebody who does not follow is put back and not left alone.
func test_waiting(t: Check) -> void:
	var how := await _fly(t, "idle", 1, 80.0)
	_tell("never touches the stick", how)
	t.ok(not how["ended"], "nobody wins by waiting")


func _fly(t: Check, who: String, number: int, most: float, from := "", steps := 1000) -> Dictionary:
	var trace: Array[String] = []
	var clock := [0]
	# Every second, for looking into a flight that went wrong: step, distance, degrees off her mirror's middle, noticed.
	var watch := func() -> void:
		clock[0] += 1
		if clock[0] % 60 != 0 or Game.world == null or Game.world.runner == null:
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		if facts != null and facts.is_here("vesna") and facts.pilots["vesna"] is Patrol:
			var her: Node3D = facts.kites["vesna"]
			var to := facts.player.position - her.position
			# In the step for so long, he at x z, she at x z, metres apart, degrees off her tail, noticed, * in her light.
			trace.append("%d: he %d %d she %d %d, %d m %d deg %.1f%s" % [facts.in_step, facts.player.position.x, facts.player.position.z, her.position.x, her.position.z,
				to.length(), rad_to_deg(her.basis.z.angle_to(to)), facts.pilots["vesna"].sees, "*" if facts.pilots["vesna"].is_lit(facts.player.position) else ""])
	Shadow.tries = 0
	var how := await Pilots.fly(t, "unfinished/soup", func(_map: LaneMap, _step: int) -> Object: return Pilots.Idle.new() if who == "idle" else Shadow.new(who, number), most, steps, watch, from)
	if OS.has_environment("KITEWAKE_TRACE"):
		Pilots.tell("TRACE %s: %s" % [who, " | ".join(trace.slice(0, 90))])
	return how


func _tell(who: String, how: Dictionary) -> void:
	Pilots.tell("FLOWN Soup, %s: %.0f s, ended %s, steps at %s, caught %d, falls %d %s" % [who, how["seconds"], how["ended"], how["steps"], _caught(how), how["falls"], how["where"]])


## Keeps a place behind her and leaves her mirror when it glints.
## "straight" never does. "expert" does at once, and stays aside between sinking air. "beginner" 0.6 s later, "clumsy" 1.1 s
## later, badly aimed, and one glint in five he misses. At the rock, after a comma: "with" (else he does so too) keeps the rock
## between them, "cloud" waits in the cloud, "aside" flies on beside her old line, "straight" stays on her tail, and those in
## WAITS circle in the open there, 240 m from the rock or at the checkpoint, and do not mind the lamp.
class Shadow:
	extends RefCounted
	const LATE := {"expert": 0.2, "beginner": 0.6, "clumsy": 1.1}
	const WAITS := {"east": Vector3(90.0, 235.0, 3060.0), "north": Vector3(-150.0, 235.0, 2820.0), "south": Vector3(-150.0, 235.0, 3300.0),
		"west": Vector3(-390.0, 235.0, 3060.0), "stays": Vector3(200.0, 235.0, 3208.0)}
	static var tries := 0
	## Metres from the rock's middle at which all of them alike go round it. It was 85, and nearly every one scraped the north
	## side; the designer allowed 100, a change of the script and not of the flight.
	static var ring := 100.0
	var _who := ""
	var _way := "with"
	var _chance := RandomNumberGenerator.new()
	var _glint := -INF
	var _missed := false
	var _final := false
	var _side := 1.0
	var _off := Vector3.ZERO
	var _new_off := 0.0
	var _home := Vector3.INF

	func _init(who: String, number: int) -> void:
		_who = who.get_slice(", ", 0)
		if ", " in who:
			_way = who.get_slice(", ", 1)
		elif who == "straight":
			_way = who
		# A new pilot sits in the kite after every restart: he must not repeat the very same slips.
		tries += 1
		_chance.seed = number * 91 + tries * 1009

	func think(kite: Node3D, delta: float) -> KiteInput:
		if "landed" in kite.call(&"flags"):
			return KiteInput.new()
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		_new_off -= delta
		if _new_off <= 0.0:
			_new_off = 1.2
			var wide: float = {"clumsy": 14.0, "beginner": 7.0}.get(_who, 2.0)
			_off = Vector3(_chance.randf_range(-wide, wide), _chance.randf_range(-wide, wide) * 0.6, _chance.randf_range(-wide, wide))
		if facts.step == "home":
			var deck: Dictionary = facts.decks["goat_island.harbour"]
			if not _final and Steering.lined_up(kite, deck):
				_final = true
			elif _final and (deck["at"] - kite.position).dot(deck["way"]) < -deck["length"] * 0.5:
				_final = false
			return Steering.ask(kite, Steering.land(kite, deck) if _final else Steering.toward(kite, Steering.gate(deck)))
		if not facts.is_here("vesna"):
			return KiteInput.new()
		var her: Node3D = facts.kites["vesna"]
		if facts.step == "rock" and _way not in ["with", "straight"]:
			return _at_the_rock(kite, facts, her)
		if facts.step == "rock" and _way == "with":
			# The rock stays between them: across from her, as soon as she goes round it.
			var rock := Vector3(-150.0, 235.0, 3060.0)
			var from := her.position - rock
			from.y = 0.0
			if from.length() < 140.0:
				# Round it, not through it: at most 50 degrees further on than he is.
				var mine := kite.position - rock
				mine.y = 0.0
				var turn := clampf(mine.signed_angle_to(-from, Vector3.UP), -0.87, 0.87)
				return _keep(kite, her, rock + mine.normalized().rotated(Vector3.UP, turn) * ring + _off * 0.5, false)
		if facts.glinted_at != _glint:
			_glint = facts.glinted_at
			_missed = _who == "clumsy" and _chance.randf() < 0.2
			# To the side on which he already is.
			_side = 1.0 if (kite.position - her.position).dot(her.basis.x) >= 0.0 else -1.0
		var ago := facts.seconds - _glint
		var hides: bool = LATE.has(_who) and not _missed and ago > float(LATE.get(_who, 0.0)) and ago < 4.2
		var back := 95.0
		var aside := 0.0
		if hides:
			aside = 55.0
			back = 85.0
		elif _who == "expert":
			aside = 25.0
		var place := her.position + her.basis.z * back + her.basis.x * aside * _side + _off
		return _keep(kite, her, place)

	func _at_the_rock(kite: Node3D, facts: FlightFacts, her: Node3D) -> KiteInput:
		if not _home.is_finite():
			# Where each one waits differs a little from run to run.
			_home = Vector3(_chance.randf_range(-15.0, 15.0), 0.0, _chance.randf_range(-15.0, 15.0))
		if _way == "aside":
			return Steering.ask(kite, _past_rock(kite, Steering.toward(kite, Vector3(-600.0, 240.0, 3230.0))))
		var gone := facts.in_step > (23.0 if _way == "cloud" else 25.0)
		if gone:
			return _keep(kite, her, her.position + her.basis.z * 95.0)
		var at: Vector3 = facts.map.place("cloud_rock") + _off if _way == "cloud" else WAITS[_way] + _home
		return Steering.ask(kite, _past_rock(kite, Steering.circle(kite, at, 28.0 if _way == "cloud" else 45.0)))

	## People see rock.
	func _past_rock(kite: Node3D, wish: Vector3) -> Vector3:
		var ray := PhysicsRayQueryParameters3D.create(kite.position, kite.position + Steering.heading(kite) * 60.0, 1)
		if not kite.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			wish.x = 1.0 if (kite.position - Vector3(-150.0, 0.0, 3060.0)).dot(kite.basis.x) > 0.0 else -1.0
		return wish

	## Slower and faster by wings and nose, so that the place is held.
	func _keep(kite: Node3D, her: Node3D, place: Vector3, behind := true) -> KiteInput:
		var ahead := Steering.heading(her) if behind else Steering.heading(kite)
		var wish := Steering.toward(kite, place + (ahead * 45.0 if behind else Vector3.ZERO))
		var short := (place - kite.position).dot(ahead)
		var speed: float = kite.get(&"speed")
		var wanted := clampf(30.0 + short * 0.25, 20.0, 40.0)
		wish.z = clampf((speed - wanted) * 0.4, 0.0, 1.0)
		return Steering.ask(kite, _past_rock(kite, wish))
