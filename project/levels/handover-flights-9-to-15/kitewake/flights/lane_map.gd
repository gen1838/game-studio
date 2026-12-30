class_name LaneMap
extends RefCounted
## Answers "where is it?" for one flight: islands, decks, warm air, clouds and named places, from
## flights/map.json and the flight's own file. The sky may use it too: `LaneMap.new(flight).islands()`.
## Positions are world metres. Everything here is read only.

const FILE := "res://flights/map.json"
## The edge of a warm column fades from this share of its radius, and its top over this many metres.
const EDGE := 0.8
const FADE := 15.0

static var _shared: Dictionary = {}

var flight: Dictionary = {}
## Names that were asked for and do not exist. The checks want this empty.
var missing: Array[String] = []

var _air: Dictionary[String, Dictionary] = {}
var _airs: Array = []
var _islands: Dictionary = {}
var _decks: Dictionary = {}


func _init(of_flight: Dictionary, shared: Dictionary = {}) -> void:
	flight = of_flight
	if not shared.is_empty():
		_shared = shared
	elif _shared.is_empty():
		var found: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
		if found is Dictionary:
			_shared = found
		else:
			push_error("LaneMap: %s is missing or is not JSON" % FILE)
	for air: Dictionary in flight.get("air", []):
		_air[air.get("id", "")] = air
		# One clock for each, kept with the air, so that all maps of a flight and the look have the same.
		if air["kind"] == "puff" and not air.has("clock"):
			air["clock"] = AirPuff.new(air.get("first", 0.0), air.get("every", 0.0))
	_airs = _air.values()
	_find_islands()
	_find_decks()


## The flight's islands by name. A flight may change any field of one under "changes".
func islands() -> Dictionary:
	return _islands


func _find_islands() -> void:
	# An unfinished flight keeps its new islands to itself, until they are baked and move to map.json.
	var known: Dictionary = _shared.get("islands", {}).merged(flight.get("new_islands", {}))
	for id: String in flight.get("islands", []):
		if not known.has(id):
			_miss(id)
			continue
		var island: Dictionary = known[id].duplicate(true)
		island.merge(flight.get("changes", {}).get(id, {}), true)
		# What an answer changed, chosen in an earlier flight. The sky is built before any piece runs.
		for one: Dictionary in flight.get("changes_if", []):
			if one["island"] == id and answered(one["flag"]):
				island.merge(one["change"], true)
		_islands[id] = island


## {"bell_at": "sunday"}: has the player's story these answers? Without an answer it has not.
static func answered(flags: Dictionary) -> bool:
	for flag: String in flags:
		if str(Game.progress.get("flags", {}).get(flag, "")) != str(flags[flag]):
			return false
	return true


## Warm columns ("warm"), warm air in puffs ("puff"), sinking air ("sink") and clouds ("cloud"), as written in the flight.
func air() -> Array:
	return _airs


func air_called(id: String) -> Dictionary:
	if not _air.has(id):
		_miss(id)
	return _air.get(id, {})


## Every deck of this flight by "island.deck": {"at": Vector3, "way": direction a kite lands in, "length", "width"}.
func decks() -> Dictionary:
	return _decks


func deck(id: String) -> Dictionary:
	if not _decks.has(id):
		_miss(id)
	return _decks.get(id, {})


func _find_decks() -> void:
	for island: String in _islands:
		var own: Dictionary = _islands[island].get("decks", {})
		for called: String in own:
			var yaw := deg_to_rad(own[called].get("yaw", 0.0))
			_decks["%s.%s" % [island, called]] = {"at": point(own[called]["at"]), "way": Vector3(sin(yaw), 0.0, -cos(yaw)),
					"length": float(own[called]["length"]), "width": float(own[called]["width"])}


func has_place(id: String) -> bool:
	return flight.get("places", {}).has(id) or _shared.get("places", {}).has(id) or _air.has(id) or _decks.has(id)


## Where something is: a named place, a deck, or the middle of a column or cloud.
func place(id: String) -> Vector3:
	if flight.get("places", {}).has(id):
		return point(flight["places"][id])
	if _shared.get("places", {}).has(id):
		return point(_shared["places"][id])
	if _air.has(id):
		var at: Array = _air[id]["at"]
		return point(at) if at.size() == 3 else Vector3(at[0], _air[id].get("top", 0.0) * 0.5, at[1])
	if _decks.has(id):
		return _decks[id]["at"]
	_miss(id)
	return Vector3.ZERO


## The clock of an air of kind "puff": when it blows and when next. Ask it with Game.seconds().
func puff(id: String) -> AirPuff:
	return air_called(id).get("clock")


## A flight begins, also again: its puffs come as the file says. The sky outlives a restart, so tell its map too.
func begin_puffs() -> void:
	for air: Dictionary in _airs:
		if air["kind"] == "puff":
			(air["clock"] as AirPuff).begin(air.get("first", 0.0), air.get("every", 0.0))


## How much of a column or cloud there is at a point: 0 outside, 1 well inside.
func inside(id: String, at: Vector3) -> float:
	return amount(air_called(id), at)


## Where a kite counts as "in" it. A column's rim counts, so that the words fit what the player feels.
func touches(id: String, at: Vector3) -> bool:
	return inside(id, at) > 0.1


## Air may begin or end at a step: "after" or "until" in the flight's file. The runner tells every map of it.
func turn(id: String, on: bool) -> void:
	air_called(id)["off"] = not on


static func amount(air: Dictionary, at: Vector3) -> float:
	if air.is_empty() or air.get("off", false):
		return 0.0
	var where: Array = air["at"]
	if air["kind"] == "warm" or air["kind"] == "puff":
		var away := Vector2(at.x - where[0], at.z - where[1]).length() / warm_radius(air)
		var top: float = air["top"]
		return smoothstep(1.0, EDGE, away) * smoothstep(top, top - FADE, at.y)
	if air.has("hole"):
		return _egg(air, at) * (1.0 - _egg(air["hole"], at))
	if air["kind"] == "cloud":
		return _egg(air, at)
	# Sinking air may spare the warm column in its middle: "spares": {"at": [x, z], "radius": 65}.
	var spared: Dictionary = air.get("spares", {})
	if spared.is_empty():
		return _box(air, at)
	var from := Vector2(at.x - spared["at"][0], at.z - spared["at"][1]).length() / float(spared["radius"])
	return _box(air, at) * (1.0 - smoothstep(1.0, EDGE, from))


## A cloud. It may have a "hole", an egg without cloud: {"at": [x, y, z], "size": [x, y, z]}.
static func _egg(air: Dictionary, at: Vector3) -> float:
	var size: Array = air["size"]
	return smoothstep(1.0, 0.8, ((at - point(air["at"])) / (Vector3(size[0], size[1], size[2]) * 0.5)).length())


static func _box(air: Dictionary, at: Vector3) -> float:
	var size: Array = air["size"]
	var off := (at - point(air["at"])) / (Vector3(size[0], size[1], size[2]) * 0.5)
	return smoothstep(1.0, 0.7, absf(off.x)) * smoothstep(1.0, 0.7, absf(off.y)) * smoothstep(1.0, 0.7, absf(off.z))


static func warm_radius(air: Dictionary) -> float:
	return air.get("radius", Rules.num("sky.column_radius"))


## m/s, upwards. Without "lift" in the file the design's number counts. A puff's is that of this moment.
static func lift(air: Dictionary) -> float:
	if air["kind"] == "puff":
		return (air["clock"] as AirPuff).lift(Game.seconds())
	if air["kind"] == "sink":
		return -float(air.get("sink", Rules.num("sky.lee_sink")))
	return air.get("lift", Rules.num("sky.column_lift")) if air["kind"] == "warm" else 0.0


static func point(numbers: Array) -> Vector3:
	return Vector3(numbers[0], numbers[1], numbers[2])


func _miss(id: String) -> void:
	if id not in missing:
		missing.append(id)
		push_error("LaneMap: nothing is called \"%s\"" % id)
