extends RefCounted
## What an answer from an earlier flight changes in the sky ("changes_if"), and puffs of warm air whose beat a
## step changes ("beat").

const Pilots := preload("res://tests/flights_pilots.gd")


func test_an_answer_changes_an_island(t: Check) -> void:
	var before: Dictionary = Game.progress.duplicate(true)
	var flight := {"islands": ["sunday", "doorstep"], "changes": {"sunday": {"state": "closed"}},
			"changes_if": [{"island": "sunday", "flag": {"bell_at": "sunday"}, "change": {"state": "alive"}}]}
	for answer: String in ["", "doorstep", "sunday"]:
		Game.progress["flags"] = {} if answer == "" else {"bell_at": answer}
		var map := LaneMap.new(flight)
		t.equal(map.islands()["sunday"]["state"], "alive" if answer == "sunday" else "closed", "the bell went to \"%s\"" % answer)
		t.ok(map.islands()["doorstep"].get("state", "") != "alive", "and no other island changes")
	t.equal(flight["changes"]["sunday"]["state"], "closed", "the flight itself stays as it was written")
	Game.progress = before


func test_a_step_changes_the_beat(t: Check) -> void:
	var air := {"id": "kettle", "kind": "puff", "at": [0, 0], "top": 200, "radius": 40, "first": 2, "every": 7}
	air["clock"] = AirPuff.new(2.0, 7.0)
	Pilots.start("the_letter")
	await t.ticks(2)
	var runner: Node = Game.world.runner
	var facts: FlightFacts = runner.get(&"facts")
	for map: Variant in [facts.map, Game.world.sky.get(&"map")]:
		if map is LaneMap:
			map._air["kettle"] = air
			map._airs.append(air)
	var steps: Array = runner.get(&"flight")["steps"]
	var later := -1
	for i in range(1, steps.size()):
		if steps[i].has("checkpoint"):
			later = i
			break
	steps[later]["beat"] = {"kettle": 11}
	var clock := facts.map.puff("kettle")
	clock.beat(9.0, 0.0)
	runner.call(&"back_to_checkpoint")
	t.near(clock.every, 7.0, 0.001, "back at the start it blows as written")
	runner.call(&"skip_to", steps[later]["id"])
	t.near(clock.every, 11.0, 0.001, "the step brings the new beat")
	await t.ticks(5)
	runner.call(&"back_to_checkpoint")
	t.near(clock.every, 11.0, 0.001, "put back to the step, it keeps that beat")
	steps[later].erase("beat")
	Game.to_harbour()
