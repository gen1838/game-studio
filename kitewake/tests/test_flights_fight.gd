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
		var how := await Pilots.fly(t, asked[0], Pilots.fighter(asked[1], asked[2] == "climbs", number), 600.0, 1000, trace.look)
		print("TABLE ", JSON.stringify({"who": " ".join(asked.slice(0, 3) + asked.slice(5)), "seed": number, "ended": how["ended"], "seconds": roundf(how["seconds"]),
				"steps": how["steps"], "falls": how["falls"], "second": trace.tell()}))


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

	func look() -> void:
		if gentle and not _set:
			_set = true
			Options.put("help_warning", 1.5)
			Options.put("help_damage", 0.5)
			Options.put("help_aim", true)
		var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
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
