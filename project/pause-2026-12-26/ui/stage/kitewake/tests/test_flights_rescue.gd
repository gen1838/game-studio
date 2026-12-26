extends RefCounted
## Flight 7: a race to a bank of cloud, a raider who wants only Barnaby, and Barnaby lost in white.

const Pilots := preload("res://tests/flights_pilots.gd")
## Beside Barnaby's way round the east side.
const BESIDE := [{"fly": [40, 262, 0], "within": 60}, {"fly": [405, 260, 205], "within": 70}, {"fly": [790, 262, 415], "within": 70},
		{"fly": [900, 262, 700], "within": 60}, {"fly": [880, 262, 1100], "within": 60}, {"fly": [640, 262, 1500], "within": 60}]


func test_the_raider(t: Check) -> void:
	var seen := {"warned": [], "hits": 0, "sunk_at": Vector3.ZERO, "far": 0.0, "states": [], "last": ""}
	var on_warned := func(_rival: Node3D, target: Node3D) -> void: seen["warned"].append([str(target.name), snappedf(Game.seconds(), 0.1)])
	var on_hit := func(kite: Node3D, _by: Node3D, _damage: float, _place: Vector3) -> void: seen["hits"] += int(kite.name == &"barnaby")
	Events.attack_warned.connect(on_warned)
	Events.bolt_hit.connect(on_hit)
	var watch := func() -> void:
		var there: Variant = Game.world.runner.get(&"facts").kites.get("barnaby") if Game.world != null and Game.world.runner != null else null
		if is_instance_valid(there):
			seen["sunk_at"] = there.position
			seen["far"] = maxf(seen["far"], there.position.distance_to(Game.world.player.position))
		var raider: Variant = Game.world.runner.get(&"facts").kites.get("raider") if Game.world != null and Game.world.runner != null else null
		if is_instance_valid(raider) and raider.get(&"pilot") is Rival and str(raider.get(&"pilot").state) != seen["last"]:
			seen["last"] = str(raider.get(&"pilot").state)
			seen["states"].append("%.0f %s %.0f m, he %s" % [Game.seconds(), seen["last"], raider.position.distance_to(there.position), Vector3i(there.position)])
	var rough := OS.get_environment("KITEWAKE_LONG") == "rough"
	var how := await Pilots.fly(t, "nine_to_me", _hands(1, true) if rough else Pilots.good(BESIDE), 200.0, 4, watch)
	Events.attack_warned.disconnect(on_warned)
	Events.bolt_hit.disconnect(on_hit)
	var facts: FlightFacts = how["facts"]
	print("FLOWN %s to the raider: steps at %s, falls %d, warned %s, hits on Barnaby %d, his hull %.2f, he is at %s, at most %.0f m away, where %s, spoken %s" % [facts.map.flight["title"],
			how["steps"], how["falls"], seen["warned"], seen["hits"], facts.bout.hull("barnaby"), Vector3i(seen["sunk_at"]), seen["far"], how["where"], how["spoken"]])
	print("NOTE raider: %s" % ["; ".join(seen["states"])])
	t.equal(how["steps"].size(), 4, "Barnaby sinks into the bank")
	t.ok(not seen["warned"].is_empty() and seen["warned"].all(func(one: Array) -> bool: return one[0] == "barnaby"), "the raider wants only Barnaby")
	t.ok(seen["hits"] > 0, "and hits him")
	t.ok(LaneMap.amount(facts.map.air_called("bank"), seen["sunk_at"]) > 0.5, "Barnaby is in white")


## The whole flight: he races beside Barnaby, finds him by ear and leads him out, weaving.
func test_the_rescue(t: Check) -> void:
	for number in 2:
		var paths := {"race": BESIDE, "wide": BESIDE.slice(1), "raider": BESIDE.slice(2), "sink": BESIDE.slice(3)}
		var how := await Pilots.fly(t, "nine_to_me", Pilots.by_step(paths, func(_map: LaneMap, _step: int) -> Object: return Rescuer.new(number + 1)), 600.0)
		var facts: FlightFacts = how["facts"]
		print("FLOWN %s, by ear %d: %.0f s, steps at %s, falls %d, knocks %d, stalls %d, where %s, spoken %s" % [facts.map.flight["title"], number + 1,
				how["seconds"], how["steps"], how["falls"], facts.bumps, facts.stalls, how["where"], how["spoken"]])
		t.ok(how["ended"], "both come home, but stopped in step \"%s\"" % facts.step)
		for key: String in ["a2_f7_070", "a2_f7_080", "a2_f7_090", "a2_f7_100", "a2_f7_110", "a2_f7_130", "a2_f7_140", "a2_f7_170", "a2_f7_180", "a2_f7_190", "a2_f7_220", "a2_f7_230"]:
			t.ok(key in how["spoken"], "%s is said" % key)


## One fall in the middle of every step: each time the flight goes on from its checkpoint and can still be won.
func test_a_fall_in_every_step(t: Check) -> void:
	var all := ["race", "wide", "raider", "sink", "call", "search", "lead"]
	for at: String in all if OS.has_environment("KITEWAKE_LONG") else ["wide", "lead"]:
		var seen := {"fell": false, "back": "", "seconds": 0.0}
		var watch := func() -> void:
			var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
			if facts == null or Game.phase != Game.FLYING:
				return
			if not seen["fell"] and facts.step == at and facts.in_step > 1.5:
				seen["fell"] = true
				(Game.world.player as Kite).lose_hull(1000.0, "rock")
			elif seen["fell"] and seen["back"].is_empty() and not (Game.world.player as Kite).fallen:
				seen["back"] = facts.step
		var how := await Pilots.fly(t, "nine_to_me", _hands(3, false), 600.0, 1000, watch)
		print("FLOWN Nine to Me, falling in %s: %.0f s, back in %s, ended %s, falls %d, steps at %s" % [at, how["seconds"], seen["back"], how["ended"], how["falls"],
				how["steps"].map(func(second: float) -> float: return roundf(second))])
		t.ok(seen["fell"], "%s lasts long enough to fall in it" % at)
		t.ok(how["ended"], "after a fall in %s the flight can still be won" % at)


## Whole flights by late, rough hands, which do fall. For the report, and nobody may be stuck.
func test_rough_hands(t: Check) -> void:
	for number in 6 if OS.has_environment("KITEWAKE_LONG") else 1:
		var how := await Pilots.fly(t, "nine_to_me", _hands(number + 1, true), 900.0)
		var facts: FlightFacts = how["facts"]
		print("FLOWN Nine to Me, rough hands %d: %.2f s, ended %s, falls %d, knocks %d, stalls %d, steps at %s, where %s" % [number + 1, how["seconds"], how["ended"], how["falls"],
				facts.bumps, facts.stalls, how["steps"].map(func(second: float) -> float: return roundf(second)), how["where"]])
		t.ok(how["ended"], "rough hands %d come home, but stopped in \"%s\"" % [number + 1, facts.step])


func _hands(number: int, rough: bool) -> Callable:
	var ways := {"race": BESIDE, "wide": BESIDE.slice(1), "raider": BESIDE.slice(2), "sink": BESIDE.slice(3)}
	var steady := Pilots.by_step(ways, func(_map: LaneMap, _step: int) -> Object: return Rescuer.new(number))
	if not rough:
		return steady
	# Another try after every fall, but the same ones every time the check runs.
	return func(map: LaneMap, step: int) -> Object: return Rough.new(steady.call(map, step), hash("rough %d %d" % [number, Game.world.runner.get(&"facts").falls]))


## Leading him out straight and fast, without a look back, does not count.
func test_leaving_him_behind(t: Check) -> void:
	var seen := {"next": 0.0, "notes": []}
	var watch := func() -> void:
		var there: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
		if there != null and there.seconds >= seen["next"] and there.is_here("barnaby"):
			seen["next"] = there.seconds + 6.0
			seen["notes"].append("%.0f %s %s %.0f m, he %s, I %s" % [there.seconds, there.step, there.pilots["barnaby"].get(&"state"), there.kites["barnaby"].position.distance_to(there.player.position),
					Vector3i(there.kites["barnaby"].position), Vector3i(there.player.position)])
	var how := await Pilots.fly(t, "nine_to_me", func(_map: LaneMap, _step: int) -> Object: return Rescuer.new(1, true), 120.0, 1000, watch, "search")
	print("NOTE hurry: ", "; ".join(seen["notes"]))
	var facts: FlightFacts = how["facts"]
	print("FLOWN %s, in a hurry: steps at %s, falls %d, he is %s, spoken %s" % [facts.map.flight["title"], how["steps"], how["falls"], facts.pilots["barnaby"].get(&"state"), how["spoken"]])
	t.ok("a2_f7_130" in how["spoken"], "he found him first")
	t.ok(not how["ended"], "arriving alone is not enough")


## Hears roughly where the answer came from, the better the nearer, and never looks where Barnaby is.
class Rescuer:
	extends RefCounted
	var _chance := RandomNumberGenerator.new()
	var _hurry := false
	var _heard := 0
	var _seems := Vector3.INF
	var _wait := 0.0
	var _time := 0.0

	func _init(seed_value: int, hurry := false) -> void:
		_chance.seed = seed_value
		_hurry = hurry

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		_time += delta
		_wait -= delta
		if facts.step in ["call", "search"]:
			return _search(kite, facts)
		var place: Vector3 = facts.map.place("sunlight")
		if facts.step == "lead" and not _hurry and facts.is_true({"kite": "barnaby", "state": "lost"}):
			place = facts.kites["barnaby"].position
		var wish := Steering.toward(kite, place)
		if facts.step == "lead" and not _hurry:
			# Weaving costs way, so the one behind keeps up.
			var way := (place - kite.position).rotated(Vector3.UP, 0.6 * sin(_time * 0.9))
			wish = Steering.toward(kite, kite.position + way)
			wish.z = 0.5 if float(kite.get(&"speed")) > 25.0 else 0.0
		return Steering.ask(kite, wish)

	func _search(kite: Node3D, facts: FlightFacts) -> KiteInput:
		var answers: int = facts.bells.answers.get("barnaby", 0)
		if answers != _heard and facts.is_here("barnaby"):
			_heard = answers
			var at: Vector3 = facts.kites["barnaby"].position
			_seems = at + Vector3(_chance.randfn(), 0.0, _chance.randfn()) * kite.position.distance_to(at) * 0.12
		var goal := _seems if _seems.is_finite() else facts.map.place("bank") + Vector3(300.0, -90.0, -100.0)
		var wish := Steering.toward(kite, goal)
		if kite.position.distance_to(goal) < 50.0:
			wish = Steering.circle(kite, goal, 45.0)
		if float(kite.get(&"speed")) > 26.0:
			wish.z = maxf(wish.z, 0.6)
		var asked := Steering.ask(kite, wish)
		if _wait <= 0.0 and facts.step == "search":
			_wait = 3.5
			asked.bell = true
		return asked


## Many searches by ear alone, from the edge of the cloud: nobody may go on ringing for ever.
func test_everybody_finds_him(t: Check) -> void:
	var took: Array = []
	for number in 8:
		var how := await Pilots.fly(t, "nine_to_me", func(_map: LaneMap, _step: int) -> Object: return Rescuer.new(number + 1), 120.0, 1, Callable(), "search")
		took.append(how["steps"][0] if not how["steps"].is_empty() else INF)
		await t.ticks(5) # The last flight's Effects still listen until they are freed, see effects.gd
	print("FLOWN Nine to Me, search alone: %s" % [took])
	t.ok(took.max() < 90.0, "found within 90 s, every time")


## Somebody else's flying, a third of a second late, wrong by up to a third, and now and then frozen.
class Rough:
	extends RefCounted
	const LATE := 18
	var _inner: Object
	var _chance := RandomNumberGenerator.new()
	var _seen: Array[KiteInput] = []
	var _now := KiteInput.new()
	var _tick := 0
	var _frozen := 0

	func _init(inner: Object, seed_value: int) -> void:
		_inner = inner
		_chance.seed = seed_value

	func think(kite: Node3D, delta: float) -> KiteInput:
		_seen.append(_inner.call(&"think", kite, delta))
		_tick += 1
		_frozen = maxi(_frozen - 1, 0)
		var late: KiteInput = _seen.pop_front() if _seen.size() > LATE else KiteInput.new()
		var asked := KiteInput.new()
		if _tick % 15 == 0 and _frozen == 0:
			_now = late
			_now.steer = _now.steer * 0.7 * _chance.randf_range(0.65, 1.35) + Vector2(_chance.randf_range(-0.12, 0.12), _chance.randf_range(-0.3, 0.3))
			if _chance.randf() < 0.02:
				_frozen = 60
		asked.steer = _now.steer.limit_length(1.0)
		asked.spread = _now.spread
		asked.bell = late.bell
		return asked
