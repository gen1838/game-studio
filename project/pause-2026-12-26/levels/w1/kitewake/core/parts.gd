class_name Parts
extends RefCounted
## Loads one part from its owner's folder, or the stand-in when the owner has not made it yet.
## A part that exists but does not load is an error, and the stand-in lets everybody else go on.

## Parts whose stand-in is in use, for the log and the build report.
static var stand_ins: Array[String] = []


## A new node (or plain object) from a scene or script. Null only when both are missing.
static func make(path: String, stand_in: String) -> Variant:
	if ResourceLoader.exists(path):
		var made: Variant = _new(path)
		if made != null:
			return made
		push_error("Parts: %s exists but does not load" % path)
	if path not in stand_ins:
		stand_ins.append(path)
	return null if stand_in.is_empty() else _new(stand_in)


## A JSON object, or an empty one when the file is missing.
static func data(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		# While flights/ is empty any name flies. After that a wrong name is a mistake.
		if not ResourceLoader.list_directory(path.get_base_dir()).is_empty():
			push_error("Parts: %s does not exist" % path)
		return {}
	var found: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if found is Dictionary:
		return found
	push_error("Parts: %s is not a JSON object" % path)
	return {}


static func _new(path: String) -> Variant:
	var resource := load(path)
	if resource is PackedScene:
		return resource.instantiate()
	if resource is GDScript and resource.can_instantiate():
		return resource.new()
	return null
