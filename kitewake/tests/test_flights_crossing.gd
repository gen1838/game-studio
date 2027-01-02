extends RefCounted
## Flight 27: lead twelve kites through the white, from bell to bell, and out into the sun.

const Pilots := preload("res://tests/flights_pilots.gd")
const FLIGHT := "worst_pilots_pace"


func test_crossing_expert(t: Check) -> void:
	await _gently(t, "expert")


func test_crossing_beginner(t: Check) -> void:
	await _gently(t, "beginner")


func test_crossing_clumsy(t: Check) -> void:
	await _gently(t, "clumsy")


## Whoever flies on as if he were alone loses people, meets them again at a ringer, and still arrives.
func test_crossing_rushing(t: Check) -> void:
	var how := await _whole(t, "rushes")
	t.ok(how["most"] >= 5, "he loses people on the way (%d)" % how["most"])
	t.ok(how["came"] > 0, "and the missing find a ringer by themselves")


func test_crossing_falls(t: Check) -> void:
	var seen := {"fell": false, "all": false, "then": []}
	var watch := func() -> void:
		if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		if not seen["fell"] and facts.step == "vesna" and facts.in_step > 4.0:
			seen["fell"] = true
			Game.world.player.lose_hull(1000.0, "rock")
		elif seen["fell"] and facts.falls >= 1 and facts.step == "vesna" and facts.in_step > 10.0:
			seen["all"] = facts.missing().is_empty() and facts.step == "vesna"
			seen["then"] = [facts.step, facts.missing()]
	var how := await _fly(t, Leader.new("expert", 1), 45.0, "vesna", watch)
	Pilots.tell("FLOWN Crossing, falls: %s, falls %d %s, step %s, in it %.1f, missing %s; %s; spoken %s" % [seen, how["falls"], how["where"], how["facts"].step, how["facts"].in_step, how["facts"].missing(), "; ".join(how["notes"]), how["spoken"]])
	t.ok(seen["fell"] and seen["all"], "after a fall all twelve are behind him again")
	t.ok("a3_f27_420" in how["spoken"], "and Pasco says so")


## Whoever climbs gently and flies slowly keeps his people: he waits a minute for the missing at one ringer at most.
func _gently(t: Check, who: String) -> void:
	var how := await _whole(t, who)
	t.ok(how["came"] <= 1, "%s keeps his line (%d times too few were left)" % [who, how["came"]])


func _whole(t: Check, who: String) -> Dictionary:
	var how := await _fly(t, Leader.new(who, 1), 600.0)
	Pilots.tell("FLOWN Crossing, %s: %.0f s, ended %s, steps at %s, falls %d %s, most missing %d, came by themselves %d times; %s; spoken %s" % [who, how["seconds"], how["ended"], how["steps"],
			how["falls"], how["where"], how["most"], how["came"], "; ".join(how["notes"]), how["spoken"].map(func(key: String) -> String: return key.trim_prefix("a3_f27_"))])
	t.ok(how["ended"], "%s brings everyone home" % who)
	if how["ended"]:
		t.equal((how["facts"] as FlightFacts).landed.size(), 14, "%s: twelve, Barnaby and Maud have landed" % who)
		for key: String in ["200", "210", "220", "230", "240", "250", "290", "300", "310", "340", "360", "380", "400", "410"]:
			t.ok("a3_f27_" + key in how["spoken"], "%s: %s is said" % [who, key])
	return how


func _fly(t: Check, pilot: Object, most: float, from := "", also := Callable()) -> Dictionary:
	var notes: Array[String] = []
	var seen := {"most": 0, "came": 0, "last": 0, "found": -INF, "tick": 0, "who": []}
	var watch := func() -> void:
		if also.is_valid():
			also.call()
		seen["tick"] += 1
		var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
		if facts == null or facts.step == "launch":
			return
		var missing := facts.missing().size()
		if missing > seen["last"] and notes.size() < 14:
			for id: String in facts.missing():
				if id not in seen["who"]:
					var he: Follower = facts.pilots[id]
					notes.append("LOSES %s: gap %.0f behind %s (says %s), %.0f m below, his speed %.0f, yours %.0f nose %.0f, near rock %s" % [id, he.gap, he._leader().name, he.behind, he._leader().position.y - facts.kites[id].position.y,
							facts.kites[id].get(&"speed"), facts.player.get(&"speed"), rad_to_deg(asin(Steering.heading(facts.player).y)), Vector3i(facts.kites[id].position)])
		seen["who"] = facts.missing()
		if missing != seen["last"]:
			notes.append("%d missing at %d s in %s, z %d" % [missing, seen["tick"] / 60, facts.step, facts.player.position.z])
		seen["last"] = missing
		seen["most"] = maxi(seen["most"], missing)
		if facts.found_him_at > seen["found"]:
			seen["found"] = facts.found_him_at
			seen["came"] += 1
	var how := await Pilots.fly(t, FLIGHT, func(_map: LaneMap, _step: int) -> Object: return pilot, most, 1000, watch, from)
	how["notes"] = notes
	how["most"] = seen["most"]
	how["came"] = seen["came"]
	return how


## Climbs gently towards what the flight points at and rings now and then. "fetches" flies back for one who is lost and near,
## "rushes" flies as fast as he can and looks at nobody. "watches" is only for the pictures of the landing.
class Leader:
	extends RefCounted
	var _who := ""
	var _chance := RandomNumberGenerator.new()
	var _off := Vector3.ZERO
	var _new_off := 0.0
	var _time := 0.0
	var _next_ring := 6.0
	var _turns_away := false

	func _init(who: String, number: int) -> void:
		_who = who
		_chance.seed = number * 71

	func think(kite: Node3D, delta: float) -> KiteInput:
		_time += delta
		_new_off -= delta
		if _new_off <= 0.0:
			_new_off = 1.3
			var wide: float = {"clumsy": 16.0, "beginner": 8.0}.get(_who, 1.0)
			_off = Vector3(_chance.randf_range(-wide, wide), _chance.randf_range(-wide, wide) * 0.5, _chance.randf_range(-wide, wide))
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var asked := _way(kite, facts)
		if _time > _next_ring:
			_next_ring = _time + {"clumsy": 5.0}.get(_who, 8.0)
			asked.bell = true
		return asked

	func _way(kite: Node3D, facts: FlightFacts) -> KiteInput:
		var piece: FlightPiece = Game.world.runner.get(&"piece")
		var speed: float = kite.get(&"speed")
		if _who == "watches" and facts.step == "home":
			# For the pictures: to and fro before the harbour, so that he sees them land.
			var deck := facts.map.place("long_breath.harbour") + Vector3.UP * 35.0
			var off := Vector2(kite.position.x - deck.x, kite.position.z - deck.z).length()
			_turns_away = off < 330.0 if _turns_away else off < 110.0
			return _brake(Steering.toward(kite, deck + Vector3(0.0, 30.0, -450.0) if _turns_away else deck), kite, speed, 26.0)
		if piece == null or facts.step in ["home", "counted"]:
			return _brake(Steering.circle(kite, Vector3(260.0, kite.position.y, 3760.0), 100.0), kite, speed, 28.0)
		var fades := facts.pilots.values().any(func(pilot: Object) -> bool: return pilot is Follower and not pilot is Lost and pilot.state == Follower.FADING)
		var to := piece.target()
		if facts.step in ["wait_sunday", "wait_vesna", "wait_barnaby", "somebody_came"] and to.distance_to(kite.position) < 160.0 and not to in facts.missing().map(func(id: String) -> Vector3: return facts.kites[id].position):
			return _brake(Steering.circle(kite, Vector3(to.x, kite.position.y, to.z), 90.0), kite, speed, 28.0)
		if _who == "fetches" and facts.step in ["white", "shrug", "sunday", "vesna", "gap"]:
			for id: String in facts.missing():
				if facts.kites[id].position.distance_to(kite.position) < 250.0:
					return _brake(Steering.toward(kite, facts.kites[id].position), kite, speed, 34.0)
		var wish := Steering.toward(kite, to + _off * 2.0)
		if _who == "rushes":
			return Steering.ask(kite, wish)
		wish.x += sin(_time * 0.9) * 0.2
		if facts.step != "barnaby":
			# Well below the way he climbs as anybody would.
			wish.y = clampf(wish.y, 0.0, 7.0 if to.y - kite.position.y > 35.0 else (4.0 if fades else 3.0))
		return _brake(wish, kite, speed, 27.0 if fades else 31.0)

	func _brake(wish: Vector3, _kite: Node3D, speed: float, most: float) -> KiteInput:
		wish.z = clampf((speed - most) * 0.4, 0.0, 1.0)
		var asked := Steering.ask(_kite, wish)
		asked.steer += Vector2(_off.x, _off.y) * 0.004
		return asked


## Only asked for by name: KITEWAKE_TRACE=<who>, for example "rushes". Every 3 s your speed, and for each of the twelve
## his state, his speed, his gap and the seconds of strong wind he has left.
func test_trace(t: Check) -> void:
	if not OS.has_environment("KITEWAKE_TRACE"):
		t.ok(true, "only when asked")
		return
	var clock := [0]
	var watch := func() -> void:
		clock[0] += 1
		if clock[0] % 180 != 0 or Game.world == null or Game.world.runner == null:
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var row := "FLOWN %d s %s you y%.0f v%.0f |" % [clock[0] / 60, facts.step, facts.player.position.y, facts.player.get(&"speed")]
		for id: String in facts.roll:
			var he: Follower = facts.pilots[id] as Follower
			if he != null:
				row += " %s%s v%.0f g%.0f h%.0f |" % [id.right(2), str(he.state)[0], facts.kites[id].get(&"speed"), he.gap, maxf(he._hurry_until - he._time, 0.0)]
		print(row)
	await _fly(t, Leader.new(OS.get_environment("KITEWAKE_TRACE"), 1), 140.0, "", watch)
	t.ok(true, "traced")
