class_name UiFlights
extends RefCounted
## The flights in the order of the story, read from flights/*.json. The fields the ui uses:
## "order" (number; without it a flight is not offered), "title" (words or a line's key), "about" (one
## sentence, words or key), "story" (start of its lines' keys, such as "a1_f3"). Talk before a flight is
## every harbour or letter line in front of its first air line, and talk after it every one behind.
## "before" and "after" (lists of keys) replace that.
## "choice": a scene after this flight that ends in a question; see `question`.
## "only_with": {"post_sent": ["nell", "bea"]}: offered only once one of these names stands in that list of the
## saved flags. Until then the story goes on without it.
## "harbour": the island where it ends, an id of map.json; only needed if the last step names no harbour.

const FOLDER := "res://flights"
## The flight without a goal, for trying things out. Belongs to gameplay.
const PRACTICE := "first_flight"


## Read once: the end of a flight asks several times, and every reading cost as much as the rest of the harbour.
static var _flights: Array[Dictionary] = []


## Every flight that is offered.
static func all() -> Array[Dictionary]:
	return _read().filter(is_offered)


static func _read() -> Array[Dictionary]:
	if not _flights.is_empty():
		return _flights
	var found: Array[Dictionary] = []
	if DirAccess.dir_exists_absolute(FOLDER):
		for file: String in DirAccess.get_files_at(FOLDER):
			if file.ends_with(".json"):
				var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("%s/%s" % [FOLDER, file]))
				if data is Dictionary and data.has("order"):
					data["name"] = file.get_basename()
					found.append(data)
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["order"] < b["order"])
	if found.is_empty():
		found.append({"name": "first_flight", "order": 1, "title": "First flight", "story": "a1_f1"})
	_flights = found
	return found


## False while nothing in the player's story asks for this flight. One that has been won stays.
static func is_offered(flight: Dictionary) -> bool:
	var wanted: Variant = flight.get("only_with")
	if not wanted is Dictionary or won(flight):
		return true
	for flag: String in wanted:
		var there: Variant = Game.progress.get("flags", {}).get(flag)
		if there is Array and there.any(func(one: Variant) -> bool: return one in wanted[flag]):
			return true
	return false


static func has_practice() -> bool:
	return FileAccess.file_exists("%s/%s.json" % [FOLDER, PRACTICE])


static func won(flight: Dictionary) -> bool:
	return Game.progress.get("flights", {}).get(flight["name"], {}).get("won", false)


## The first flight that is not won yet, or the last one. The story never goes back for one that was offered late.
static func next(among := all()) -> Dictionary:
	for flight: Dictionary in among:
		if not won(flight) and not is_late(flight, among):
			return flight
	return among[-1]


## Offered only after the story had gone past it: whoever replays an old flight may send a letter then.
static func is_late(flight: Dictionary, among := all()) -> bool:
	return flight.has("only_with") and not won(flight) and among.any(func(other: Dictionary) -> bool: return other["order"] > flight["order"] and won(other))


## By its name, whether it is offered or not.
static func called(name: String) -> Dictionary:
	for flight: Dictionary in _read():
		if flight["name"] == name:
			return flight
	return {}


## The island in whose harbour this flight ends. Empty if its file does not say.
static func island(flight: Dictionary) -> String:
	if flight.has("harbour"):
		return str(flight["harbour"])
	var steps: Array = flight.get("steps", [])
	var last: Dictionary = steps[-1] if not steps.is_empty() else {}
	var place := str(last.get("on", last.get("place", "")))
	return place.get_slice(".", 0) if place.ends_with(".harbour") else ""


## The island where the story stands: the end of the last flight won whose file says so.
static func island_now(among := all()) -> String:
	var found := ""
	for flight: Dictionary in among:
		if won(flight) and not island(flight).is_empty():
			found = island(flight)
	return found


static func words(flight: Dictionary, field: String) -> String:
	var text := str(flight.get(field, ""))
	if text.is_empty() and field == "title":
		text = str(flight["name"]).capitalize()
	return Words.text(text) if Words.has(text) else Words.fill(text)


## The question that has to be answered before this flight: one from an earlier flight that is won, whose
## answer is still missing, because the player left the game in between. Empty if there is none.
static func open_question(flight: Dictionary, among := all()) -> Dictionary:
	for earlier: Dictionary in among:
		if earlier["order"] < flight["order"] and won(earlier) and not question(earlier).is_empty():
			if not Game.progress.get("flags", {}).has(question(earlier)["flag"]):
				return question(earlier)
	return {}


## {"story": start of its lines' keys, "flag": where the answer is saved, "asks": key of the question over the
## buttons (may be missing), "answers": [{"value": what is saved, "button": key, "then": start of the lines that follow}]}.
## The words under a button have the button's key and "_hint".
static func question(flight: Dictionary) -> Dictionary:
	var found: Variant = flight.get("choice", {})
	return found if found is Dictionary else {}


## The lines of a scene that is no flight.
static func scene(start: String) -> Array[String]:
	var keys: Array[String] = []
	for key: String in Words.keys():
		if key.begins_with(start + "_") and str(Words.line(key).get("where", "")) in ["harbour", "letter"]:
			keys.append(key)
	return keys


static func talk(flight: Dictionary, after: bool) -> Array[String]:
	var keys: Array[String] = []
	var own: Variant = flight.get("after" if after else "before")
	if own is Array:
		keys.assign(own)
		return keys
	var start := str(flight.get("story", ""))
	if start.is_empty():
		return keys
	var aired := false
	for key: String in Words.keys():
		if not key.begins_with(start + "_"):
			continue
		var where := str(Words.line(key).get("where", ""))
		if where == "air":
			aired = true
		elif where in ["harbour", "letter"] and aired == after:
			keys.append(key)
	return keys
