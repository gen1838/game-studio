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
				for key: String in ["100", "110", "150", "160", "190"]:
					t.ok("a2_f17_" + key in how["spoken"], "%s: %s is said" % [who, key])
		t.ok(home >= runs - int(who == "clumsy" and runs >= 5), "%s: home in %d of %d" % [who, home, runs])


## The idea: straight behind her, without a care for the glint, nobody gets past the second look.
func test_only_behind(t: Check) -> void:
	var how := await _fly(t, "straight", 1, 60.0)
	_tell("only behind her", how)
	t.ok(how["steps"].is_empty() and "a2_f17_170" in how["spoken"], "caught, and not past the first step")
	for from: String in ["between", "last"]:
		var later := await _fly(t, "straight", 1, 45.0, from, 1)
		_tell("only behind her, from %s" % from, later)
		t.ok(_caught(later) > 0, "%s: caught there too" % from)


## What looks like cover must be cover. A beginner who goes into the nearest cloud at the glint, and only aside where there is none.
## Of every look of hers it is told whether he was in cloud, how far he was noticed, and whether the cloud did it: he was in the
## mirror's angle and she did not see him. Outside that angle he would have been safe without a cloud.
func test_clouds(t: Check) -> void:
	var sums := {}
	# Always five: one run alone often has no look that the cloud and nothing else saves, so there is nothing to count.
	for number in 5:
		var looks: Array[Dictionary] = []
		var now := {}
		var watch := func() -> void:
			var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
			if facts == null or not facts.is_here("vesna") or not facts.pilots.get("vesna") is Patrol:
				now.clear()
				return
			var pilot: Patrol = facts.pilots["vesna"]
			if not pilot.looking_now:
				now.clear()
				return
			if now.is_empty():
				now.merge({"step": facts.step, "ticks": 0, "cloud": 0, "angle": 0, "lit": 0, "saved": 0, "most": 0.0})
				looks.append(now.duplicate())
			var to := facts.player.position - (facts.kites["vesna"] as Node3D).position
			var inside: bool = Air.sample(facts.player.position).cloud > 0.5
			var in_angle: bool = to.length() <= pilot.lamp_reach and rad_to_deg(pilot.lamp_way.angle_to(to)) <= pilot.lamp_angle
			var lit: bool = pilot.is_lit(facts.player.position)
			now["ticks"] += 1
			now["cloud"] += int(inside)
			now["angle"] += int(in_angle)
			now["lit"] += int(lit)
			now["saved"] += int(in_angle and not lit)
			now["most"] = maxf(now["most"], pilot.sees)
			looks[-1] = now.duplicate()
		var how := await _fly(t, "clouds", number + 1, 400.0, "", 1000, watch)
		_tell("hides in the clouds %d" % [number + 1], how)
		t.ok(how["ended"] and _caught(how) <= 3, "clouds %d: home, caught three times at most, was %d" % [number + 1, _caught(how)])
		for look: Dictionary in looks:
			if look["ticks"] < 30:
				continue
			var kind := "in cloud" if look["cloud"] * 2 > look["ticks"] else "not in cloud"
			var sum: Dictionary = sums.get_or_add("%s, %s" % [look["step"], kind], {"looks": 0, "noticed": 0, "caught": 0, "saved": 0})
			sum["looks"] += 1
			sum["noticed"] += int(look["lit"] > 0)
			# The moment at 1 itself may be gone: the runner puts him back in the same tick.
			sum["caught"] += int(look["most"] >= 0.95)
			sum["saved"] += int(look["saved"] > look["ticks"] / 4)
	for which: String in sums:
		Pilots.tell("CLOUDS %s: %s" % [which, sums[which]])
	for step: String in ["behind", "between", "last"]:
		var sum: Dictionary = sums.get(step + ", in cloud", {"looks": 0, "caught": 0, "saved": 0})
		t.ok(sum["looks"] > 0, "%s: a beginner gets into a cloud there before she looks" % step)
		t.equal(sum["caught"], 0, "%s: nobody is caught in a cloud" % step)
		t.ok(sum["saved"] > 0, "%s: and it is the cloud that hides him" % step)


## For looking into single flights: KITEWAKE_LOOK="beginner/1/last;beginner/3/between". Asks nothing.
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


func _fly(t: Check, who: String, number: int, most: float, from := "", steps := 1000, also := Callable()) -> Dictionary:
	var trace: Array[String] = []
	var clock := [0]
	# Every second, for looking into a flight that went wrong: step, distance, degrees off her mirror's middle, noticed.
	var watch := func() -> void:
		if also.is_valid():
			also.call()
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
	var how := await Pilots.fly(t, "soup", func(_map: LaneMap, _step: int) -> Object: return Pilots.Idle.new() if who == "idle" else Shadow.new(who, number), most, steps, watch, from)
	if OS.has_environment("KITEWAKE_TRACE"):
		Pilots.tell("TRACE %s: %s" % [who, " | ".join(trace.slice(0, 90))])
	return how


func _tell(who: String, how: Dictionary) -> void:
	Pilots.tell("FLOWN Soup, %s: %.0f s, ended %s, steps at %s, caught %d, falls %d %s" % [who, how["seconds"], how["ended"], how["steps"], _caught(how), how["falls"], how["where"]])


## Keeps a place behind her and leaves her mirror when it glints.
## "straight" never does. "expert" does at once, and stays aside between sinking air. "beginner" 0.6 s later, "clumsy" 1.1 s
## later, badly aimed, and one glint in five he misses. None of them uses the clouds: they only fly aside.
## "clouds" is a beginner who goes into the nearest cloud instead, if he sees one within REACH, and stays there until she has looked.
class Shadow:
	extends RefCounted
	const LATE := {"expert": 0.2, "beginner": 0.6, "clumsy": 1.1, "clouds": 0.6}
	const REACH := 90.0
	## From the glint to the end of her look.
	const LOOKED := 4.8
	static var tries := 0
	var _who := ""
	var _chance := RandomNumberGenerator.new()
	var _glint := -INF
	var _missed := false
	var _final := false
	var _side := 1.0
	var _off := Vector3.ZERO
	var _new_off := 0.0

	func _init(who: String, number: int) -> void:
		_who = who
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
			var wide: float = {"clumsy": 14.0, "beginner": 7.0, "clouds": 7.0}.get(_who, 2.0)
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
		if facts.glinted_at != _glint:
			_glint = facts.glinted_at
			_missed = _who == "clumsy" and _chance.randf() < 0.2
			# To the side on which he already is.
			_side = 1.0 if (kite.position - her.position).dot(her.basis.x) >= 0.0 else -1.0
		var ago := facts.seconds - _glint
		var hides: bool = LATE.has(_who) and not _missed and ago > float(LATE.get(_who, 0.0)) and ago < 4.2
		if _who == "clouds" and ago > float(LATE[_who]) and ago < LOOKED:
			var cover := _cover(facts, her.position + her.basis.z * 95.0)
			if cover.is_finite() and cover.distance_to(kite.position) < REACH:
				return _keep(kite, her, cover + _off)
		var back := 95.0
		var aside := 0.0
		if hides:
			aside = 55.0
			back = 85.0
		elif _who == "expert":
			aside = 25.0
		var place := her.position + her.basis.z * back + her.basis.x * aside * _side + _off
		return _keep(kite, her, place)

	## The place well inside a cloud that is nearest to where he would be behind her.
	func _cover(facts: FlightFacts, from: Vector3) -> Vector3:
		var best := Vector3.INF
		for air: Dictionary in facts.map.air():
			if air["kind"] != "cloud":
				continue
			var middle := LaneMap.point(air["at"])
			var half := LaneMap.point(air["size"]) * 0.5
			var place := middle + ((from - middle) / half).limit_length(0.6) * half
			if not best.is_finite() or place.distance_to(from) < best.distance_to(from):
				best = place
		return best

	## Slower and faster by wings and nose, so that the place is held.
	func _keep(kite: Node3D, her: Node3D, place: Vector3) -> KiteInput:
		var ahead := Steering.heading(her)
		var wish := Steering.toward(kite, place + ahead * 45.0)
		var short := (place - kite.position).dot(ahead)
		var speed: float = kite.get(&"speed")
		var wanted := clampf(30.0 + short * 0.25, 20.0, 40.0)
		wish.z = clampf((speed - wanted) * 0.4, 0.0, 1.0)
		return Steering.ask(kite, wish)
