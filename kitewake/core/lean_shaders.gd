class_name LeanShaders
## Saves most of the shader compiling on a first start. When a shader is first used, the engine compiles all its
## variants with every kind of light, and then once more the one that is really drawn: four of five are never used.
## It leaves them out for a shader that has a file in its cache, even one in which nothing is stored yet. So such
## empty files are laid out here before the first shader of the world is used, and only what is drawn is compiled.
##
## The files are named after the shaders' text as the engine puts it together, the same on every graphics card.
## NAMES holds those names; tools/shaders.mjs writes it. A name that does not fit does no harm: that shader is then
## compiled as the engine does it by itself. Fits Godot 4.8 (drivers/gles3/shader_gles3.cpp, _load_from_cache).

const NAMES := "res://core/shaders.json"
const CACHE := "user://shader_cache/SceneShaderGLES3"
## The format this was written for: "GLSC", version 3, number of variants. After it, for each variant, the number of
## programs stored.
const HEAD := 12
const VERSION := 3


## Gives the number of files laid out.
static func lay_out(list := NAMES) -> int:
	if not FileAccess.file_exists(list) or not DirAccess.dir_exists_absolute(CACHE):
		return 0
	var names: Variant = JSON.parse_string(FileAccess.get_file_as_string(list))
	var made := 0
	if names is Array:
		# One folder for each graphics driver this computer has had.
		for folder in DirAccess.get_directories_at(CACHE):
			made += _fill(CACHE.path_join(folder), names)
	return made


static func _fill(folder: String, names: Array) -> int:
	var there := DirAccess.get_files_at(folder)
	var empty := _empty_like(folder, there)
	if empty.is_empty():
		return 0
	var made := 0
	for called: String in names:
		var file := called + ".cache"
		if file in there:
			continue
		var out := FileAccess.open(folder.path_join(file), FileAccess.WRITE)
		if out == null:
			return made
		out.store_buffer(empty)
		out.close()
		made += 1
	return made


## A file without programs, with the head of one the engine has just written itself. Empty if its format is another.
static func _empty_like(folder: String, there: PackedStringArray) -> PackedByteArray:
	for file in there:
		var found := FileAccess.open(folder.path_join(file), FileAccess.READ)
		if found == null or found.get_length() < HEAD:
			continue
		var head := found.get_buffer(HEAD)
		var variants := head.decode_u32(8)
		if head.slice(0, 4).get_string_from_ascii() == "GLSC" and head.decode_u32(4) == VERSION and variants > 0 and variants < 64:
			head.resize(HEAD + variants * 4) # filled with zeros
			return head
	return PackedByteArray()
