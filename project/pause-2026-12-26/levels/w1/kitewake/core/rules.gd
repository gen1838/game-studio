extends Node
## Autoload `Rules`. Reads rules/numbers.json, the only place for tuning numbers.
## `Rules.num("flight.level_speed")` gives the "value" of that entry.

const FILE := "res://rules/numbers.json"

var _values: Dictionary[String, Variant] = {}


func _init() -> void:
	load_file(FILE)


## Reads a rules file. Returns false, and keeps what was there, when it cannot be read.
func load_file(path: String) -> bool:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not data is Dictionary:
		push_error("Rules: %s is missing or is not JSON" % path)
		return false
	var values: Dictionary[String, Variant] = {}
	for group: String in data:
		if not data[group] is Dictionary:
			continue
		for key: String in data[group]:
			var entry: Variant = data[group][key]
			if entry is Dictionary and entry.has("value"):
				values["%s.%s" % [group, key]] = entry["value"]
	_values = values
	return true


## True when the key exists, whatever its kind.
func has(key: String) -> bool:
	return _values.has(key)


## Every key, for checks and sweeps.
func keys() -> Array[String]:
	return _values.keys()


## One number. An unknown key, or an entry that holds a formula or a list, is an error and gives 0.
func num(key: String) -> float:
	var value: Variant = _values.get(key)
	if value is float or value is int:
		return float(value)
	push_error("Rules: no number called %s%s" % [key, "" if value == null else " (it holds: %s)" % value])
	return 0.0


## A list of numbers, such as later.wake_side. An error gives an empty list.
func list(key: String) -> Array[float]:
	var numbers: Array[float] = []
	var value: Variant = _values.get(key)
	if value is Array:
		for item: Variant in value:
			numbers.append(float(item))
	else:
		push_error("Rules: no list called %s" % key)
	return numbers
