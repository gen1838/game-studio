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
	var how := await Pilots.fly(t, "nine_to_me", Pilots.good(BESIDE), 200.0, 4, watch)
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
