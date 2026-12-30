extends RefCounted
## Flight 28, Spring: behind Jory from the school to Doorstep, with everybody awake on the way.

const Pilots := preload("res://tests/flights_pilots.gd")
const Jory := preload("res://tests/test_flights_jory.gd")
const FLIGHT := "spring"

var _bell_at := ""


## One test for each kind of player: a process may take 300 s.
func test_spring_expert(t: Check) -> void:
	await _all_of(t, "expert")


func test_spring_beginner(t: Check) -> void:
	await _all_of(t, "beginner")


func test_spring_clumsy(t: Check) -> void:
	await _all_of(t, "clumsy")


func _all_of(t: Check, who: String) -> void:
	for number in 5 if OS.has_environment("KITEWAKE_LONG") else 1:
		var how := await _fly(t, Jory.Guide.new(who, number + 1, "jory"), 500.0)
		_tell("Spring, %s %d" % [who, number + 1], how)
		t.ok(how["ended"], "spring, %s: ends" % who)
		for key: String in ["100", "110", "120", "130", "180", "190", "200", "210", "240", "250", "260", "270"]:
			t.ok("a3_f28_" + key in how["spoken"], "%s: %s is said" % [who, key])


## Over Sunday it depends on where the bell went, in the question after an earlier flight.
func test_where_the_bell_went(t: Check) -> void:
	for place: String in ["doorstep", "sunday"]:
		_bell_at = place
		var how := await _fly(t, Jory.Guide.new("beginner", 1, "jory"), 500.0)
		_bell_at = ""
		_tell("Spring, bell at %s" % place, how)
		for key: String in ["140", "150", "160", "170"]:
			t.equal("a3_f28_" + key in how["spoken"], (key in ["140", "150"]) == (place == "doorstep"), "bell at %s: %s" % [place, key])


func test_nobody_flies(t: Check) -> void:
	var how := await _fly(t, Pilots.Idle.new(), 60.0)
	_tell("Spring, never touches the stick", how)
	t.ok(not how["ended"], "it is not won by itself")


func _fly(t: Check, pilot: Object, most: float) -> Dictionary:
	return await Pilots.fly(t, FLIGHT, func(_map: LaneMap, _step: int) -> Object:
		if not _bell_at.is_empty():
			Game.progress["flags"]["bell_at"] = _bell_at
		return pilot, most)


func _tell(who: String, how: Dictionary) -> void:
	Pilots.tell("FLOWN %s:%.0f s, ended %s, steps at %s, falls %d %s, spoken %s" % [who, how["seconds"], how["ended"], how["steps"], how["falls"], how["where"], how["spoken"].map(func(key: String) -> String: return key.get_slice("_", key.get_slice_count("_") - 1))])
