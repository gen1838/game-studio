extends RefCounted
## Faults that qa found in flights 1 to 3, so that they stay repaired. The numbers are those of
## tests/kitewake/reports/flights-1-to-3.md.

const Pilots := preload("res://tests/flights_pilots.gd")
const Laps := preload("res://tests/test_flights_laps.gd")


## Fault 3. "Whistle first" binds both: whoever holds the trigger from the start hits nothing before it.
## Straight on, turning round, or in circles: nobody is unarmed for long.
func test_nobody_shoots_before_the_whistle(t: Check) -> void:
	for one: Array in [["straight on", 0.0], ["back", 180.0], ["to the east", 90.0], ["in circles", INF]]:
		var seen := {"early": 0, "late": 0, "whistle": -1.0, "hull": 0.0}
		var on_bolt := func(kite: Node3D, _at: Vector3, _way: Vector3) -> void:
			if kite == Game.world.player:
				seen["early" if seen["whistle"] < 0.0 else "late"] += 1
		var on_warned := func(rival: Node3D, _target: Node3D) -> void:
			if seen["whistle"] < 0.0:
				seen["whistle"] = Game.seconds()
				seen["hull"] = rival.get(&"hull")
		Events.bolt_fired.connect(on_bolt)
		Events.attack_warned.connect(on_warned)
		await Pilots.fly(t, "first_whistle", func(_map: LaneMap, _step: int) -> Object: return Straight.new(one[1], true), 50.0)
		Events.bolt_fired.disconnect(on_bolt)
		Events.attack_warned.disconnect(on_warned)
		print("NOTE %s: first whistle after %.1f s, bolts before %d, after %d, his hull then %.0f" % [one[0], seen["whistle"], seen["early"], seen["late"], seen["hull"]])
		t.equal(seen["early"], 0, "%s: no bolt before the first whistle" % one[0])
		t.near(seen["hull"], Rules.num("first_rival.hull"), 0.1, "%s: he is whole when he whistles" % one[0])
		t.ok(seen["late"] > 0, "%s: after it the crossbow works" % one[0])
		# The designer: within about 25 s.
		t.ok(seen["whistle"] > 0.0 and seen["whistle"] < 30.0, "%s: nobody is unarmed for long: %.1f s" % [one[0], seen["whistle"]])


## Fault 4. Flying off, in flight 1, is answered within ten seconds by a line and by the way back.
func test_nobody_is_left_alone(t: Check) -> void:
	for one: Array in [["past the deck", "land", 0.0], ["east from the start", "", 90.0], ["east in the race", "dive", 90.0]]:
		var seen := {"went": -1.0, "way": -1.0, "line": -1.0, "key": "", "moved": -1.0}
		var on_line := func(_who: String, key: String) -> void:
			if seen["line"] < 0.0 and (key.begins_with("any_astray") or key == "a1_f1_190"):
				seen["line"] = Game.seconds()
				seen["key"] = key
			if key == "any_moved_1":
				seen["moved"] = Game.seconds()
		var watch := func() -> void:
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			var to: Vector3 = facts.map.place("doorstep.harbour") - facts.player.position
			if seen["went"] < 0.0 and rad_to_deg(Steering.heading(facts.player).angle_to(to)) > 80.0:
				seen["went"] = Game.seconds()
			var way: Variant = Game.world.runner.get(&"way")
			if seen["way"] < 0.0 and way is Vector3 and way.is_finite():
				seen["way"] = Game.seconds()
		Events.line_spoken.connect(on_line)
		await Pilots.fly(t, "the_letter", func(_map: LaneMap, _step: int) -> Object: return Straight.new(one[2], false), 110.0, 1000, watch, one[1])
		Events.line_spoken.disconnect(on_line)
		print("NOTE %s: wrong way from %.1f s, pointer at %.1f, %s at %.1f, put back with a word at %.1f" % [one[0], seen["went"], seen["way"], seen["key"], seen["line"], seen["moved"]])
		t.ok(seen["way"] >= 0.0 and seen["way"] - seen["went"] <= 10.0, "%s: the way is shown within 10 s" % one[0])
		# In the first seconds of the flight, and when he calls the race, Barnaby is still talking, and she lets him finish.
		var most := 15.0 if one[1] == "dive" else 12.0
		t.ok(seen["line"] >= 0.0 and seen["line"] - seen["went"] <= most, "%s: somebody says so within %.0f s" % [one[0], most])
		t.ok(seen["moved"] > 0.0, "%s: being put back comes with a word" % one[0])


## Fault 5. Barnaby has landed and said so; being put back does not change who won.
func test_who_landed_first_has_won(t: Check) -> void:
	var here := [false]
	var hands := func(_map: LaneMap, _step: int) -> Object: return Latecomer.new(here)
	var how := await Pilots.fly(t, "the_letter", hands, 330.0, 1000, Callable(), "dive")
	print("FLOWN The Letter, late: %.0f s, ended %s, spoken %s" % [how["seconds"], how["ended"], how["spoken"]])
	t.ok(how["ended"], "the flight ends")
	t.ok("a1_f1_180" in how["spoken"], "he said that he was first")
	t.ok("a1_f1_170" not in how["spoken"], "so nobody says that Tam won")


## A fall after he has landed does not either.
func test_a_fall_does_not_wake_him(t: Check) -> void:
	var fell := [false]
	var watch := func() -> void:
		var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world.runner != null else null
		if facts != null and not fell[0] and "barnaby" in facts.landed and facts.seconds > 1.0:
			fell[0] = true
			(Game.world.player as Kite).lose_hull(1000.0, "rock")
	var how := await Pilots.fly(t, "the_letter", func(_map: LaneMap, _step: int) -> Object: return Latecomer.new(fell), 330.0, 1000, watch, "dive")
	t.ok(fell[0] and how["ended"], "fell, came back and landed")
	t.ok("a1_f1_170" not in how["spoken"], "nobody says that Tam won")


## Flight 2: a nose held up is no way past the warm air.
func test_the_stairs_need_warm_air(t: Check) -> void:
	var how := await Pilots.fly(t, "pascos_stairs", func(_map: LaneMap, _step: int) -> Object: return NoseUp.new(), 60.0)
	print("FLOWN {pasco}'s Stairs with the nose up: steps at %s" % [how["steps"]])
	t.equal(how["steps"].size(), 0, "no step is done without a circle in warm air")


## Fault 14. He cannot ask who told you before he has.
func test_he_gives_it_away_first(t: Check) -> void:
	for told: bool in [false, true]:
		Pilots.start("first_whistle")
		await t.ticks(3)
		Game.world.runner.call(&"skip_to", "high")
		await t.ticks(3)
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var words: Array = []
		var on_line := func(_who: String, key: String) -> void: words.append(key)
		if told:
			facts.said["a1_f3_250"] = facts.seconds
		facts.said["a1_f3_230"] = facts.seconds
		facts.said["a1_f3_240"] = facts.seconds
		Events.line_spoken.connect(on_line)
		var at := facts.map.place("bowl_air")
		for i in 900:
			Game.world.put(facts.player, {"position": [at.x, 230.0, at.z], "yaw": 0, "speed": 30})
			facts.kites["barnaby"].position = Vector3(at.x + 200.0, 275.0, at.z)
			await t.ticks(1)
			if "a1_f3_255" in words or "a1_f3_260" in words:
				break
		Events.line_spoken.disconnect(on_line)
		t.ok(("a1_f3_260" if told else "a1_f3_255") in words, "the right one is said: %s" % [words])
		t.ok(("a1_f3_255" if told else "a1_f3_260") not in words, "and not the other")
		Game.to_harbour()
		await t.ticks(3)


## Flight 4, lap five: whoever flies off is shown the kilns like in the laps before. Who flies there sees nothing new.
func test_lap_five_points_to_the_kilns(t: Check) -> void:
	for off: bool in [true, false]:
		var seen := {"way": -1.0, "line": -1.0, "attack": -1.0}
		var on_line := func(_who: String, key: String) -> void:
			if key == "any_astray_1" and seen["line"] < 0.0:
				seen["line"] = Game.seconds()
		var on_warned := func(_rival: Node3D, _target: Node3D) -> void:
			if seen["attack"] < 0.0:
				seen["attack"] = Game.seconds()
		var watch := func() -> void:
			if Game.world.runner != null and seen["way"] < 0.0 and Game.world.runner.get(&"way").is_finite():
				seen["way"] = Game.seconds()
		Events.line_spoken.connect(on_line)
		Events.attack_warned.connect(on_warned)
		var how := await Pilots.fly(t, "five_in_a_day", func(_map: LaneMap, _step: int) -> Object: return Strays.new(off), 90.0, 1, watch, "out5")
		Events.line_spoken.disconnect(on_line)
		Events.attack_warned.disconnect(on_warned)
		print("NOTE lap five, %s: arrow at %.1f s, words at %.1f, first attack at %.1f, steps %s" % ["flies off" if off else "as meant", seen["way"], seen["line"], seen["attack"], how["steps"]])
		t.ok(how["steps"].size() == 1 and seen["attack"] > 0.0, "she attacks and the flight goes on")
		if off:
			t.ok(seen["way"] > 0.0 and seen["way"] < 9.0, "the arrow shows")
			t.ok(seen["line"] > 0.0 and seen["line"] < 20.0, "and somebody says so, once nobody else is talking")
		else:
			t.ok(seen["way"] < 0.0 and seen["line"] < 0.0, "neither shows")


## Level and straight on, after turning once by so many degrees. May hold the trigger.
class Straight:
	extends RefCounted
	var _turn := 0.0
	var _fire := false
	var _way := Vector3.ZERO

	func _init(turn: float, fire: bool) -> void:
		_turn = turn
		_fire = fire

	func think(kite: Node3D, _delta: float) -> KiteInput:
		if is_inf(_turn):
			var round := Steering.ask(kite, Vector3(0.6, 2.0, 0.0))
			round.fire = _fire
			return round
		if _way == Vector3.ZERO:
			_way = Steering.heading(kite)
			_way = Vector3(_way.x, 0.0, _way.z).normalized().rotated(Vector3.UP, -deg_to_rad(_turn))
		var asked := Steering.ask(kite, Steering.toward(kite, kite.position + _way * 200.0))
		asked.fire = _fire
		return asked


## Flies on past the deck until he has been put back, or has fallen, after Barnaby landed; then lands.
class Latecomer:
	extends Racer
	var _back: Array

	func _init(back: Array) -> void:
		var map := LaneMap.new(Game.world.flight)
		super({"path": [{"land": "doorstep.harbour"}], "patience": 0.0}, map)
		_back = back

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		if "barnaby" in facts.landed or facts.said.has("a1_f1_180"):
			if facts.back_at > -INF or facts.falls > 0:
				_back[0] = true
		if _back[0] and (facts.back_at > -INF or facts.falls > 0):
			return super(kite, delta)
		return Steering.ask(kite, Steering.toward(kite, kite.position + Vector3(0.0, 0.0, -200.0)))


## To the kilns; `off`: first 20 seconds the other way.
class Strays:
	extends Racer
	var _off := 0.0

	func _init(off: bool) -> void:
		var map := LaneMap.new(Game.world.flight)
		super({"path": [Laps.RIM, {"circle": "kiln_air", "to": 300}], "patience": 0.0}, map)
		_off = 20.0 if off else 0.0

	func plan(kite: Node3D, delta: float) -> Vector3:
		_off -= delta
		if _off > 0.0:
			return Steering.toward(kite, Vector3(-100.0, 190.0, -2000.0))
		return super(kite, delta)


class NoseUp:
	extends RefCounted

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var asked := KiteInput.new()
		var speed: float = kite.get(&"speed")
		asked.steer.y = 1.0 if speed > 24.0 else (-1.0 if speed < 18.0 else 0.0)
		return asked
