class_name UiFlights
extends RefCounted
## The flights in the order of the story, read from flights/*.json. The fields the ui uses:
## "order" (number; without it a flight is not offered), "title" (words or a line's key), "about" (one
## sentence, words or key), "story" (start of its lines' keys, such as "a1_f3"). Talk before a flight is
## every harbour or letter line in front of its first air line, and talk after it every one behind.
## "before" and "after" (lists of keys) replace that.

const FOLDER := "res://flights"
## The flight without a goal, for trying things out. Belongs to gameplay.
const PRACTICE := "first_flight"


static func all() -> Array[Dictionary]:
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
	return found


static func has_practice() -> bool:
	return FileAccess.file_exists("%s/%s.json" % [FOLDER, PRACTICE])


static func won(flight: Dictionary) -> bool:
	return Game.progress.get("flights", {}).get(flight["name"], {}).get("won", false)


## The first flight that is not won yet, or the last one.
static func next() -> Dictionary:
	var flights := all()
	for flight: Dictionary in flights:
		if not won(flight):
			return flight
	return flights[-1]


static func called(name: String) -> Dictionary:
	for flight: Dictionary in all():
		if flight["name"] == name:
			return flight
	return {}


static func words(flight: Dictionary, field: String) -> String:
	var text := str(flight.get(field, ""))
	if text.is_empty() and field == "title":
		text = str(flight["name"]).capitalize()
	return Words.text(text) if Words.has(text) else Words.fill(text)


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
