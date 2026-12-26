class_name Words
extends RefCounted
## The story's words. Names are written `{doorstep}` in a line and come from story/names.json.
## story/lines.json: {"key": "text"} or {"key": {"who": "maud", "text": "..."}}; more fields are free.

const LINES := "res://story/lines.json"
const NAMES := "res://story/names.json"

static var _lines: Dictionary = {}
static var _names: Dictionary = {}
static var _loaded := false


## The finished text of one line.
static func text(key: String) -> String:
	return line(key)["text"]


## The whole entry, with "who" and "text" always present and every name filled in.
static func line(key: String) -> Dictionary:
	_load()
	if not _lines.has(key):
		push_error("Words: no line called %s" % key)
		return {"who": "", "text": "[%s]" % key}
	var entry: Dictionary = _lines[key].duplicate() if _lines[key] is Dictionary else {"text": str(_lines[key])}
	entry["who"] = entry.get("who", "")
	entry["text"] = fill(str(entry.get("text", "")))
	return entry


static func has(key: String) -> bool:
	_load()
	return _lines.has(key)


static func keys() -> Array:
	_load()
	return _lines.keys()


## Replaces every `{name}`. An unknown one stays visible and is an error.
static func fill(raw: String) -> String:
	_load()
	var pattern := RegEx.create_from_string("\\{([a-z0-9_]+)\\}")
	var done := raw
	for found: RegExMatch in pattern.search_all(raw):
		var key := found.get_string(1)
		if _names.has(key):
			done = done.replace("{%s}" % key, str(_names[key]))
		else:
			push_error("Words: no name called {%s}" % key)
	return done


static func _load() -> void:
	if not _loaded:
		_loaded = true
		use(_read(LINES), _read(NAMES))


## For checks: other words instead of the files.
static func use(lines: Dictionary, names: Dictionary) -> void:
	_loaded = true
	_lines = lines
	_names = names


## For checks: back to the files.
static func reload() -> void:
	_loaded = false


static func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary:
		return data
	push_error("Words: %s is not a JSON object" % path)
	return {}
