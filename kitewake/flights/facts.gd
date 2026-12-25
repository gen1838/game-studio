class_name FlightFacts
extends RefCounted
## What has happened in this flight, and the answer to "is this condition true now?".
## Lines, steps and failures in a flight's file all use these conditions. Every field of one must hold:
##
##   at: seconds since the start            after: a line is said and read       wait: seconds more than that
##   near / within: closer to a place       passed / within: was that near, now moving away
##   in, left: inside a column or cloud, or fallen out of it      been_in, never_in: has been, or not
##   above, below: metres above the cloud   faster, slower: m/s
##   step: is under way                     done: is finished
##   kite / reached: a pilot got to that name in his path
##   landed: "player" or a kite's name      first_down: who landed first
##   overshot, bumps, stalls: at least so many missed landings, knocks on rock, stalls
##   missed: a landing was missed in the last so many seconds
##   back: was put back at a checkpoint, after a fall or for getting lost, in the last so many seconds
##   spilling: at least this share of what you carry is spoilt, 0 to 1
##   spilt: all of it was, and you were put back, in the last so many seconds
##   since: seconds since the step began     fell: the player falls now, "bolt", "rock" or "cloud_sea"
## In a fight, `kite` names the rival:
##   attacks: pennants since the step began  attacks_over: attacks ended since the start      quiet: none under way
##   dodge: how he met the last one, "clean", "early", "late" or "stayed", for a moment after it
##   open, in_front, fallen: a rival's name  kite / struck: hits on him   kite / hull_below: share of his hull
##   kite / higher, not_higher: he is at least, or at most, so many metres above the player
##   stalled: the player stalled in the last so many seconds
## A list of conditions means: any one of them.

const PLAYER := "player"

var map: LaneMap
var decks: Dictionary = {}
var seconds := 0.0
var step := ""
var done: Array[String] = []
## Seconds at which a line will have been read.
var said: Dictionary[String, float] = {}
var landed: Array[String] = []
var overshot := 0
var missed_at := -INF
var back_at := -INF
## Loads spoilt so far, the last one's moment, and how badly the present one has suffered.
var spilt := 0
var spilt_at := -INF
var spilling := 0.0
var bumps := 0
## The fight, and seconds since the step began.
var bout: FlightBout = null
var in_step := 0.0
var fell := ""
var stalls := 0
## Seconds spent in each column and cloud.
var time_in: Dictionary[String, float] = {}
var player: Node3D = null
## The other kites and their pilots, by name. A pilot with a path also has `path` and `index`.
var kites: Dictionary = {}
var pilots: Dictionary = {}

var _nearest: Dictionary[String, float] = {}
var _inside: Dictionary[String, bool] = {}
var _before_deck: Dictionary[String, bool] = {}
var _sea := 0.0


func _init(of_map: LaneMap) -> void:
	map = of_map
	decks = map.decks()
	_sea = map.flight.get("sea_level", 0.0)


## Once a tick, before anything is asked.
func update(delta: float) -> void:
	seconds += delta
	in_step += delta
	if bout != null:
		bout.update(delta)
	for air: Dictionary in map.air():
		var id: String = air["id"]
		_inside[id] = map.touches(id, player.position)
		if _inside[id]:
			time_in[id] = time_in.get(id, 0.0) + delta
	for id: String in _nearest:
		_nearest[id] = minf(_nearest[id], _flat(id))
	for id: String in decks:
		_watch_deck(id)


func is_true(when: Variant) -> bool:
	if when is Array:
		return when.any(is_true)
	for field: String in when:
		if not _holds(field, when[field], when):
			return false
	return true


func height(kite: Node3D) -> float:
	return kite.position.y - _sea


func inside(id: String) -> bool:
	return _inside.get(id, false)


## Everything a restart from a checkpoint must know.
func remember() -> Dictionary:
	return {"seconds": seconds, "done": done.duplicate(), "said": said.duplicate(), "landed": landed.duplicate(),
			"overshot": overshot, "bumps": bumps, "stalls": stalls, "time_in": time_in.duplicate()}


func recall(kept: Dictionary) -> void:
	for field: String in kept:
		set(field, kept[field].duplicate() if kept[field] is Array or kept[field] is Dictionary else kept[field])


## Fields a condition may have, for the check that finds slips of the pen.
static func known() -> Array[String]:
	return ["at", "after", "wait", "near", "within", "passed", "in", "left", "been_in", "never_in", "above", "below",
			"faster", "slower", "step", "done", "kite", "reached", "landed", "first_down", "overshot", "missed", "back", "spilling", "spilt", "bumps", "stalls",
			"since", "fell", "attacks", "attacks_over", "quiet", "dodge", "open", "in_front", "fallen", "struck", "hull_below", "higher", "not_higher", "stalled"]


func _holds(field: String, value: Variant, when: Dictionary) -> bool:
	match field:
		"at":
			return seconds >= value
		"after":
			return said.has(value) and seconds >= said[value] + float(when.get("wait", 0.0))
		"near":
			return player.position.distance_to(map.place(value)) <= float(when.get("within", 60.0))
		"passed":
			_nearest[value] = minf(_nearest.get(value, INF), _flat(value))
			return _nearest[value] <= float(when.get("within", 200.0)) and _flat(value) > _nearest[value] + 40.0
		"in":
			return inside(value)
		"left":
			return time_in.get(value, 0.0) > 1.0 and not inside(value) and player.position.y < map.air_called(value)["top"] - LaneMap.FADE
		"been_in":
			return time_in.has(value)
		"never_in":
			return not time_in.has(value)
		"above":
			return height(player) >= value
		"below":
			return height(player) <= value
		"faster":
			return player.get(&"speed") > value
		"slower":
			return player.get(&"speed") < value
		"step":
			return step == value
		"done":
			return value in done
		"reached":
			return _reached(when.get("kite", ""), value)
		"landed":
			return value in landed
		"first_down":
			return not landed.is_empty() and landed[0] == value
		"overshot":
			return overshot >= value
		"missed":
			return seconds - missed_at <= value
		"back":
			return seconds - back_at <= value
		"spilling":
			return spilling >= value
		"spilt":
			return seconds - spilt_at <= value
		"bumps":
			return bumps >= value
		"stalls":
			return stalls >= value
		"since":
			return in_step >= value
		"fell":
			return fell == value
		"attacks":
			return bout.in_step >= value
		"attacks_over":
			return bout.over >= value
		"quiet":
			return bout.under_way != value
		"dodge":
			return bout.answered(value)
		"open":
			return kites[value].call(&"is_open")
		"in_front":
			return rad_to_deg(Steering.heading(player).angle_to(kites[value].position - player.position)) < 45.0
		"fallen":
			return value in bout.fallen
		"struck":
			return bout.struck.get(when["kite"], 0) >= value
		"hull_below":
			return bout.hull(when["kite"]) < value
		"higher":
			return kites[when["kite"]].position.y - player.position.y >= value
		"not_higher":
			return kites[when["kite"]].position.y - player.position.y <= value
		"stalled":
			return bout.stalled_within(value)
		"wait", "within", "kite":
			return true
	push_error("Flight: no condition is called \"%s\"" % field)
	return false


func _reached(kite: String, called: String) -> bool:
	var pilot: Object = pilots.get(kite)
	if pilot == null:
		return false
	var path: Array = pilot.get(&"path")
	for i in mini(pilot.get(&"index"), path.size()):
		if path[i].get("name", "") == called:
			return true
	return false


func _flat(id: String) -> float:
	var at := map.place(id)
	return Vector2(at.x - player.position.x, at.z - player.position.z).length()


## Counts a landing that was tried and missed: low over the deck's near end, then past its far end.
func _watch_deck(id: String) -> void:
	var deck: Dictionary = decks[id]
	var from: Vector3 = player.position - deck["at"]
	var along := from.dot(deck["way"])
	var lined: bool = absf(from.dot((deck["way"] as Vector3).cross(Vector3.UP))) < deck["width"] and from.y > -12.0 and from.y < 35.0
	if lined and along > -70.0 and along < 0.0 and Steering.heading(player).dot(deck["way"]) > 0.5:
		_before_deck[id] = true
	elif _before_deck.get(id, false) and along > deck["length"] * 0.5 + 12.0:
		_before_deck[id] = false
		if not "landed" in player.call(&"flags"):
			overshot += 1
			missed_at = seconds
