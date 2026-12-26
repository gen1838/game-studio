class_name SaveFile
extends RefCounted
## Reads and writes the player's progress. It never destroys what it cannot read: a damaged or newer
## file is first copied, byte for byte, to "<file>.kept-<hash>". If that copy fails, nothing is written.

## Raise by one when the meaning of a field changes, and add a step to `_upgrade`.
const VERSION := 1

var path: String
## Why the last read or write went wrong, for the ui. Empty when all is well.
var problem := ""

var _may_write := true


## An empty path keeps everything in memory.
func _init(at: String) -> void:
	path = at


static func fresh() -> Dictionary:
	return {"version": VERSION, "flights": {}, "flags": {}, "settings": {}}


func read() -> Dictionary:
	problem = ""
	_may_write = true
	if path.is_empty() or not FileAccess.file_exists(path):
		return _read_older()
	var bytes := FileAccess.get_file_as_bytes(path)
	var data: Variant = _parse(bytes)
	if data is Dictionary and int(data["version"]) <= VERSION:
		return _upgrade(data)
	problem = "newer" if data is Dictionary else "damaged"
	_may_write = _keep(bytes)
	return _read_older()


## Returns why it failed, or an empty text.
func write(data: Dictionary) -> String:
	if path.is_empty():
		return ""
	if not _may_write:
		return problem
	var next := path + ".new"
	var file := FileAccess.open(next, FileAccess.WRITE)
	if file == null:
		return "cannot write"
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if file.get_error() != OK or not _parse(FileAccess.get_file_as_bytes(next)) is Dictionary:
		return "cannot write"
	# The last good save stays as ".old" until the new one is in place.
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(path, path + ".old")
	return "" if DirAccess.rename_absolute(next, path) == OK else "cannot write"


func _read_older() -> Dictionary:
	var older := path + ".old"
	if not path.is_empty() and FileAccess.file_exists(older):
		var data: Variant = _parse(FileAccess.get_file_as_bytes(older))
		if data is Dictionary and int(data["version"]) <= VERSION:
			return _upgrade(data)
	return fresh()


## A Dictionary with a version number, or null. Checks only what it needs to know that it is a save.
func _parse(bytes: PackedByteArray) -> Variant:
	var json := JSON.new()
	if json.parse(bytes.get_string_from_utf8()) != OK or not json.data is Dictionary:
		return null
	var version: Variant = json.data.get("version")
	return json.data if version is float and version >= 1.0 else null


func _keep(bytes: PackedByteArray) -> bool:
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	if not bytes.is_empty():
		hashing.update(bytes)
	var copy := "%s.kept-%s" % [path, hashing.finish().hex_encode().left(8)]
	if FileAccess.file_exists(copy):
		return true
	var file := FileAccess.open(copy, FileAccess.WRITE)
	if file == null:
		return false
	file.store_buffer(bytes)
	file.close()
	return FileAccess.get_file_as_bytes(copy) == bytes


## Brings older data to this version. Unknown fields stay. Fields of the wrong kind are replaced.
func _upgrade(data: Dictionary) -> Dictionary:
	# Version 1 is the first. Later: if int(data["version"]) < 2: ... data["version"] = 2
	var full := fresh()
	for key: String in data:
		if not full.has(key) or typeof(full[key]) == typeof(data[key]):
			full[key] = data[key]
	full["version"] = VERSION
	return full
