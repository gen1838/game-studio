extends RefCounted
## Whole fights, flown by npc's simulated people in the real sky. They prove that a fight can be won and
## compare times. They are guesses about people, not people.

const Pilots := preload("res://tests/flights_pilots.gd")


func test_first_whistle_climbing(t: Check) -> void:
	_won(t, await Pilots.fly(t, "first_whistle", Pilots.fighter("beginner", true, 1), 900.0), "beginner, climbs")


func test_first_whistle_not_climbing(t: Check) -> void:
	_won(t, await Pilots.fly(t, "first_whistle", Pilots.fighter("beginner", false, 1), 900.0), "beginner, does not climb")


func test_out_of_the_sun(t: Check) -> void:
	_won(t, await Pilots.fly(t, "out_of_the_sun", Pilots.fighter("beginner", false, 1), 900.0), "beginner", "a2_f6_170")


## Many fights for the report, only when asked: KITEWAKE_FIGHTS="first_whistle beginner climbs 1 20" (who, how,
## first and last seed). "gentle" at the end: the settings that come nearest to the design's Gentle.
func test_table(t: Check) -> void:
	t.ok(true, "")
	var asked := OS.get_environment("KITEWAKE_FIGHTS").split(" ", false)
	if asked.size() < 5:
		return
	for number in range(int(asked[3]), int(asked[4]) + 1):
		var trace := Trace.new()
		trace.gentle = asked.size() > 5
		trace.listen(true)
		var how := await Pilots.fly(t, asked[0], Pilots.fighter(asked[1], asked[2] == "climbs", number), 600.0, 1000, trace.look)
		trace.listen(false)
		print("TABLE ", JSON.stringify({"who": " ".join(asked.slice(0, 3) + asked.slice(5)), "seed": number, "ended": how["ended"], "seconds": roundf(how["seconds"]),
				"steps": how["steps"], "falls": how["falls"], "whistle": trace.first_whistle, "openings": trace.openings, "stop": trace.stop, "fell": trace.fell, "second": trace.tell()}))


## Where the time of the second half goes.
class Trace:
	extends RefCounted
	const DT := 1.0 / 60.0
	var gentle := false
	var states: Dictionary = {}
	var in_air := 0.0
	var tops := 0.0
	var away := 0.0
	var height := 0.0
	## Every line said, for whoever wonders whether one can be.
	var spoken: Array = []
	var below := 0.0
	var avoids := 0.0
	var attacks := 0
	var seconds := 0.0
	## Metres from the player to the middle of the nearest warm column, each time a wait begins.
	var to_warm_air: Array[float] = []
	## Where the player was then, [east, along the lane].
	var waits_at: Array = []
	var _waiting := false
	## Seconds before each whistle: since the one before, or since the second half began or began again.
	var silences: Array[float] = []
	var _quiet := 0.0
	var _set := false
	var _was := 0
	## The moment of the stop at half hull, first time only: seconds until line 200, until he is no longer open,
	## the player's shots after a tick, and bolts of the player that hit him within 3 s and took nothing.
	var stop: Dictionary = {}
	var _stopped_for := -1.0
	var _hull_was := 0.0
	## Each fall of the player: [step, seconds in the step, reason, whether he was stalled in the 4 s before,
	## hits by the rival in this attempt].
	var fell: Array = []
	var _stalled_ago := INF
	var _hits := 0
	## Seconds until the first whistle, and each opening after a pass: [how long, how much of it in view].
	var first_whistle := -1.0
	var openings: Array = []
	var _opened := 0.0
	var _in_view := 0.0
	var _in_step := 0.0
	var _step := ""

	func listen(on: bool) -> void:
		for pair: Array in [[Events.kite_fell, _on_fell], [Events.bolt_hit, _on_hit], [Events.kite_stalled, _on_stalled], [Events.attack_warned, _on_warned]]:
			if on:
				(pair[0] as Signal).connect(pair[1])
			else:
				(pair[0] as Signal).disconnect(pair[1])

	func _on_warned(_rival: Node3D, _target: Node3D) -> void:
		if first_whistle < 0.0:
			first_whistle = snappedf(Game.seconds(), 0.1)

	func _look_at_opening(facts: FlightFacts) -> void:
		if facts.is_true({"open": "barnaby"}):
			_opened += DT
			var off := rad_to_deg(Steering.heading(facts.player).angle_to(facts.kites["barnaby"].position - facts.player.position))
			_in_view += DT if off < Rules.num("first_rival.opening_view_angle") else 0.0
		elif _opened > 0.0:
			openings.append([snappedf(_opened, 0.1), snappedf(_in_view, 0.1)])
			_opened = 0.0
			_in_view = 0.0

	func _on_stalled(kite: Node3D) -> void:
		if kite == Game.world.player:
			_stalled_ago = 0.0

	func _on_fell(kite: Node3D, reason: String) -> void:
		if kite == Game.world.player:
			fell.append([_step, roundf(_in_step), reason, _stalled_ago < 4.0, _hits])
			_hits = 0
			_in_step = 0.0

	func _on_hit(kite: Node3D, _by: Node3D, _damage: float, _at: Vector3) -> void:
		if kite == Game.world.player:
			_hits += 1
		elif _stopped_for >= 0.0 and _stopped_for < 3.0 and float(kite.get(&"hull")) >= _hull_was:
			stop["useless_hits"] = stop.get("useless_hits", 0) + 1

	func _look_at_stop(facts: FlightFacts) -> void:
		_look_at_opening(facts)
		_stalled_ago += DT
		_in_step = _in_step + DT if facts.step == _step else 0.0
		_step = facts.step
		var he: Node3D = facts.kites["barnaby"]
		if _stopped_for < 0.0:
			if facts.step != "high":
				return
			_stopped_for = 0.0
			_hull_was = float(he.get(&"hull"))
			stop = {"hull": _hull_was, "shots": facts.player.get(&"shots"), "state": facts.pilots["barnaby"].state}
		_stopped_for += DT
		if not stop.has("line") and facts.said.has("a1_f3_200"):
			stop["line"] = snappedf(_stopped_for, 0.1)
		if not stop.has("closed") and not facts.is_true({"open": "barnaby"}):
			stop["closed"] = snappedf(_stopped_for, 0.1)

	func look() -> void:
		if gentle and not _set:
			_set = true
			Options.put("help_warning", 1.5)
			Options.put("help_damage", 0.5)
			Options.put("help_aim", true)
		var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
		if facts != null and Game.phase == Game.FLYING:
			_look_at_stop(facts)
		if facts == null or facts.step != "high" or Game.phase != Game.FLYING:
			return
		var pilot: Rival = facts.pilots["barnaby"]
		seconds += DT
		states[pilot.state] = states.get(pilot.state, 0.0) + DT
		if pilot.state == Rival.WAIT and not _waiting:
			var nearest := INF
			for air: Dictionary in facts.map.air():
				if air["kind"] == "warm":
					nearest = minf(nearest, Vector2(facts.player.position.x - air["at"][0], facts.player.position.z - air["at"][1]).length())
			to_warm_air.append(roundf(nearest))
			waits_at.append([roundf(facts.player.position.x), roundf(facts.player.position.z)])
		_waiting = pilot.state == Rival.WAIT
		in_air += DT if facts.lifted_at == facts.seconds else 0.0
		var middle := facts.map.place("bowl_air")
		var flat := Vector2(facts.player.position.x - middle.x, facts.player.position.z - middle.z).length()
		away += flat * DT
		height += facts.player.position.y * DT
		spoken = facts.said.keys()
		below += (facts.kites["barnaby"].position.y - facts.player.position.y) * DT
		avoids += DT if pilot.avoiding else 0.0
		tops = maxf(tops, facts.player.position.y)
		if facts.bout.in_step < _was:
			_was = 0
			_quiet = 0.0
		attacks += facts.bout.in_step - _was
		_quiet += DT
		if facts.bout.in_step > _was:
			silences.append(roundf(_quiet))
			_quiet = 0.0
		_was = facts.bout.in_step

	func tell() -> Dictionary:
		var whole := maxf(seconds, 0.01)
		var shares := {}
		for state: StringName in states:
			shares[state] = roundf(states[state])
		return {"seconds": roundf(seconds), "attacks": attacks, "in_warm_air": roundf(in_air), "avoids_rock": roundf(avoids), "states": shares,
				"from_bowl": roundf(away / whole), "he_is_above": roundf(below / whole), "highest": roundf(tops), "height": roundf(height / whole), "spoken": spoken, "to_warm_air": to_warm_air, "waits_at": waits_at, "silences": silences}


func _won(t: Check, how: Dictionary, called: String, falls_with := "a1_f3_210") -> void:
	var facts: FlightFacts = how["facts"]
	print("FLOWN %s %s: %.0f s, steps at %s, falls %d, attacks since %d, knocks %d, stalls %d, where %s, spoken %s" % [
			facts.map.flight["title"], called, how["seconds"], how["steps"], how["falls"], facts.bout.attacks, facts.bumps, facts.stalls, how["where"], how["spoken"]])
	t.ok(how["ended"], "%s wins in the end, but after %.0f s is in step \"%s\"" % [called, how["seconds"], facts.step])
	t.ok(falls_with in how["spoken"], "he falls with a word")


## ui/gentle.gd asks after two losses in one fight. It reads the step and its rival from this flight.
func test_two_losses_earn_the_offer(t: Check) -> void:
	Pilots.start("first_whistle")
	var focus := Game.pause_without_focus
	# Off in checks, because nobody is there to answer. Here somebody counts.
	Game.pause_without_focus = true
	var counts := UiGentle.new()
	for loss in 2:
		t.ok(not counts.due, "not yet after %d" % loss)
		var lost: Kite = Game.world.player
		await t.ticks(30)
		lost.lose_hull(1000.0, "bolt")
		for tick in 400:
			await t.ticks(1)
			if Game.world.player != lost and Game.phase == Game.FLYING:
				break
		await t.ticks(5)
	t.ok(counts.due, "the second loss earns the offer")
	Game.pause_without_focus = focus
	Game.to_harbour()


## Simulated players hardly ever slip too early or too late, so nobody heard these two lines in 40 fights.
func test_early_and_late_have_a_word(t: Check) -> void:
	for early: bool in [true, false]:
		Pilots.start("first_whistle")
		await t.ticks(5)
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var player := Game.world.player
		var rival: Node3D = facts.kites["barnaby"]
		for key: String in ["a1_f3_110", "a1_f3_120"]:
			facts.said[key] = 0.0
		if early:
			Events.kite_slipped.emit(player, Vector2.RIGHT)
			await t.ticks(20)
		Events.attack_warned.emit(rival, player)
		await t.ticks(5)
		if not early:
			Events.kite_slipped.emit(player, Vector2.RIGHT)
		for hit in 4:
			Events.bolt_hit.emit(player, rival, 0.0, player.position)
		Events.attack_ended.emit(rival)
		await t.ticks(3)
		var word := "a1_f3_160" if early else "a1_f3_170"
		t.ok(facts.said.has(word), "%s is said" % word)
	Game.to_harbour()
