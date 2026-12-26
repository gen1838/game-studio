class_name Feel
extends RefCounted
## Numbers for feel that the design does not hold yet: `Feel.num("pilot.dead_zone")`.
## An entry of the same name in rules/numbers.json wins, so the designer can take any of them over.

const FILE := "res://flight/feel.json"

static var _values: Dictionary[String, float] = {}


static func num(key: String) -> float:
	if Rules.has(key):
		return Rules.num(key)
	if _values.is_empty():
		_load()
	if not _values.has(key):
		push_error("Feel: no number called %s" % key)
		return 0.0
	return _values[key]


static func _load() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	if not data is Dictionary:
		push_error("Feel: %s is missing or is not JSON" % FILE)
		return
	for group: String in data:
		if data[group] is Dictionary:
			for key: String in data[group]:
				_values["%s.%s" % [group, key]] = float(data[group][key]["value"])
