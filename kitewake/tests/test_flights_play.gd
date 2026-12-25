extends RefCounted
## Whole flights, flown from the first tick to the harbour by good, slow and clumsy scripted players.
## They prove that a flight can be finished and how long it takes them. They do not prove that it is fun.

const Pilots := preload("res://tests/flights_pilots.gd")

## Down through the arch, and the dive's speed carries over Shrug's rim. Straight through the cloud.
const LETTER_GOOD := [{"fly": [5, 278, 1880]}, {"fly": [0, 95, 1540], "within": 20}, {"fly": [40, 226, 1090], "within": 60},
		{"circle": "shrug_air", "to": 214}, {"fly": [40, 230, 950], "within": 50}, {"land": "doorstep.harbour", "side": -5}]
## Down through the arch, then all the way up in the warm air, and round the cloud.
const LETTER_WARM := [{"fly": [5, 278, 1880]}, {"fly": [0, 95, 1540], "within": 20}, {"circle": "shrug_air", "to": 270},
		{"fly": [40, 260, 950], "within": 60}, {"fly": [250, 235, 610], "within": 40}, {"fly": [200, 225, 400], "within": 50},
		{"land": "doorstep.harbour", "side": -5}]
## Stays high: never dives, never climbs.
const LETTER_HIGH := [{"fly": [20, 278, 950], "within": 60}, {"land": "doorstep.harbour", "side": -5}]
## Down, and round Shrug outside without warm air.
const LETTER_LOW := [{"fly": [5, 278, 1880]}, {"fly": [0, 95, 1540], "within": 20}, {"fly": [440, 110, 1130], "within": 60},
		{"fly": [240, 140, 700], "within": 60}, {"land": "doorstep.harbour", "side": -5}]
const STAIRS_GOOD := [{"circle": "first_air", "to": 173}, {"circle": "washing_air", "to": 235}, {"circle": "dark_air", "to": 284},
		{"fly": [-150, 294, 0], "within": 24}, {"land": "doorstep.harbour", "under": 31}]
## No warm air at all: long, gentle climbs round the island.
const STAIRS_LOW := [{"fly": [300, 200, -300]}, {"fly": [300, 235, 300]}, {"fly": [-450, 260, 300]}, {"fly": [-450, 290, -300]},
		{"fly": [-150, 296, 0], "within": 24}, {"land": "doorstep.harbour", "under": 31}]


func test_letter_good(t: Check) -> void:
	var how := await Pilots.fly(t, "the_letter", Pilots.good(LETTER_GOOD))
	_finished(t, how, "good")
	t.equal(how["facts"].landed[0], "player", "a good line beats Barnaby")
	t.ok("a1_f1_170" in how["spoken"] and "a1_f1_180" not in how["spoken"], "Jory says so, and only that")
	t.ok("a1_f1_181" in how["spoken"], "Barnaby names what won it: %s" % [how["spoken"]])


func test_letter_slow(t: Check) -> void:
	var how := await Pilots.fly(t, "the_letter", Pilots.slow(LETTER_WARM))
	_finished(t, how, "slow")
	t.equal(how["facts"].landed[0], "barnaby", "a slow line loses")
	t.ok("a1_f1_187" in how["spoken"], "Barnaby names what lost it: %s" % [how["spoken"]])


func test_letter_clumsy(t: Check) -> void:
	_finished(t, await Pilots.fly(t, "the_letter", Pilots.clumsy(LETTER_GOOD, 1)), "clumsy")


func test_letter_clumsy_in_warm_air(t: Check) -> void:
	_finished(t, await Pilots.fly(t, "the_letter", Pilots.clumsy(LETTER_WARM, 3)), "clumsy, all the way up")


func test_letter_never_diving(t: Check) -> void:
	var how := await Pilots.fly(t, "the_letter", Pilots.good(LETTER_HIGH))
	_finished(t, how, "high")
	t.ok(how["steps"].size() > 1 and how["steps"][1] > 73.0, "it is not the quickest way: over Shrug at %s" % [how["steps"]])


func test_letter_without_warm_air(t: Check) -> void:
	_finished(t, await Pilots.fly(t, "the_letter", Pilots.good(LETTER_LOW)), "low")


func test_stairs_good(t: Check) -> void:
	var how := await Pilots.fly(t, "pascos_stairs", Pilots.good(STAIRS_GOOD))
	_finished(t, how, "good")
	for key: String in ["a1_f2_100", "a1_f2_130", "a1_f2_160", "a1_f2_170", "a1_f2_180", "a1_f2_190", "a1_f2_220", "a1_f2_240"]:
		t.ok(key in how["spoken"], "%s is said" % key)


## Whoever brings the full boxes down as he carried the empty ones up spills them. Later tries are easier.
func test_stairs_in_a_hurry(t: Check) -> void:
	var hurry := STAIRS_GOOD.duplicate(true)
	hurry.back().erase("under")
	var how := await Pilots.fly(t, "pascos_stairs", Pilots.good(hurry))
	_finished(t, how, "in a hurry")
	t.ok(how["facts"].spilt >= 2, "the honey runs, and not only once: %d" % how["facts"].spilt)
	t.ok("a1_f2_250" in how["spoken"] and "a1_f2_210" not in how["spoken"], "Pasco says so: %s" % [how["spoken"]])


func test_stairs_without_warm_air(t: Check) -> void:
	_finished(t, await Pilots.fly(t, "pascos_stairs", Pilots.good(STAIRS_LOW)), "low")


func test_stairs_slow(t: Check) -> void:
	_finished(t, await Pilots.fly(t, "pascos_stairs", Pilots.slow(STAIRS_GOOD)), "slow")


func test_stairs_clumsy(t: Check) -> void:
	_finished(t, await Pilots.fly(t, "pascos_stairs", Pilots.clumsy(STAIRS_GOOD, 1)), "clumsy")


func _finished(t: Check, how: Dictionary, called: String) -> void:
	var facts: FlightFacts = how["facts"]
	print("FLOWN %s %s: %.0f s, steps at %s, landed %s, rival waited %.0f, falls %d, spilt %d, missed decks %d, knocks %d, stalls %d" % [
			facts.map.flight["title"], called, how["seconds"], how["steps"], facts.landed, how["waited"], how["falls"], facts.spilt, facts.overshot, facts.bumps, facts.stalls])
	t.ok(how["ended"], "%s finishes, but stopped after %.0f s in step \"%s\"" % [called, how["seconds"], facts.step])


## The save file notes how long the flight took, also when somebody fell on the way.
func test_the_time_is_noted(t: Check) -> void:
	var fell := [false]
	var watch := func() -> void:
		if not fell[0] and Game.phase == Game.FLYING and Game.seconds() > 20.0:
			fell[0] = true
			(Game.world.player as Kite).lose_hull(1000.0, "rock")
	var how := await Pilots.fly(t, "first_whistle", Pilots.fighter("beginner", true, 1), 600.0, 1000, watch)
	var flown: Array = Game.progress["flags"].get("flown", [])
	t.ok(how["ended"] and flown.size() == 1, "one flight, one note")
	if flown.size() == 1:
		t.equal([flown[0]["flight"], int(flown[0]["falls"])], ["first_whistle", how["falls"]], "which, and how many falls")
		t.ok(absf(flown[0]["seconds"] - how["seconds"]) < 5.0, "all of it: %.0f s noted, %.0f flown" % [flown[0]["seconds"], how["seconds"]])
