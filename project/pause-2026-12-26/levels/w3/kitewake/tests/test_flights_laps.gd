extends RefCounted
## Flight 4: the warm air moves with the sun, so each lap has another quickest road.

const Pilots := preload("res://tests/flights_pilots.gd")
const HOME := {"fly": [0, 175, 0], "within": 30}
const KILNS := {"fly": [40, 108, 1130], "within": 35}
const RIM := {"fly": [40, 248, 965], "within": 25}
const EAST := {"fly": [215, 225, 560], "within": 45}
## Follows the seeds and goes round the leaves.
const SEES := {
	"out1": [RIM, KILNS], "lap1": [{"circle": "noon_air", "to": 226}, RIM, HOME],
	"out2": [RIM, KILNS], "lap2": [{"circle": "later_air", "to": 226}, RIM, HOME],
	"out3": [{"fly": [260, 225, 560], "within": 45}, RIM, KILNS],
	"lap3": [{"circle": "west_air", "to": 226}, {"fly": [90, 246, 930], "within": 45}, {"fly": [260, 190, 560], "within": 60}, HOME],
	"out4": [{"circle": "roof_air", "to": 290}, {"fly": [40, 262, 880], "within": 50}, KILNS],
	"lap4": [{"fly": [90, 130, 1330], "within": 40}, {"fly": [330, 170, 1250], "within": 50}, {"fly": [260, 190, 560], "within": 60}, HOME],
}
## Looks in every lap where the air rose in the first, finds nothing, and takes the long way round outside.
const OUTSIDE := [{"fly": [115, 115, 1095], "within": 40}, {"fly": [90, 120, 1330], "within": 40}, {"fly": [310, 140, 1300], "within": 50},
		{"fly": [330, 150, 900], "within": 60}, HOME]
const REPEATS := {
	"out1": [RIM, KILNS], "lap1": [{"circle": "noon_air", "to": 226}, RIM, HOME],
	"out2": [RIM, KILNS], "lap2": OUTSIDE, "out3": [RIM, KILNS], "lap3": OUTSIDE, "out4": [RIM, KILNS], "lap4": OUTSIDE,
}


static var _seen: Array = []


func test_following_the_seeds(t: Check) -> void:
	var how := await _laps(t, SEES, "follows the seeds")
	_seen = how["steps"]
	t.ok(_seen.size() == 8 and how["falls"] == 0, "whoever follows the seeds flies four laps without a fall")
	for key: String in ["a1_f4_100", "a1_f4_110", "a1_f4_120", "a1_f4_130", "a1_f4_140", "a1_f4_150"]:
		t.ok(key in how["spoken"], "%s is said" % key)


## He may also end up at the foot of Shrug's wall: the falling leaves carry him below its rim.
func test_repeating_lap_1(t: Check) -> void:
	var how := await _laps(t, REPEATS, "repeats lap 1", _seen[5] + 25.0 if _seen.size() == 8 else 300.0, 6)
	t.ok(how["steps"].size() < 6 or how["steps"][5] > _seen[5] + 20.0, "repeating the first lap costs more than 20 s in three laps")


func test_vesna(t: Check) -> void:
	var paths := {"out5": [RIM, {"circle": "kiln_air", "to": 300}], "lap5": [RIM, HOME]}
	var how := await Pilots.fly(t, "five_in_a_day", Pilots.by_step(paths, Pilots.fighter("beginner", false, 1)), 500.0, 1000, Callable(), "out5")
	print("FLOWN Five in a Day, beginner, from lap 5: %.0f s, steps at %s, falls %d, spoken %s" % [how["seconds"], how["steps"], how["falls"], how["spoken"]])
	t.ok(how["ended"], "the flight ends")
	for key: String in ["a1_f4_180", "a1_f4_190", "a1_f4_200", "a1_f4_240"]:
		t.ok(key in how["spoken"], "%s is said" % key)


func _laps(t: Check, paths: Dictionary, called: String, most := 500.0, stop_at := 8) -> Dictionary:
	var how := await Pilots.fly(t, "five_in_a_day", Pilots.by_step(paths, Callable()), most, stop_at)
	var facts: FlightFacts = how["facts"]
	print("FLOWN %s %s: steps at %s, falls %d, knocks %d, stalls %d, where %s" % [facts.map.flight["title"], called, how["steps"], how["falls"], facts.bumps, facts.stalls, how["where"]])
	return how
