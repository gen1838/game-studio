extends RefCounted
## The empty cache files that spare the first start most of its compiling (core/lean_shaders.gd).


## A changed shader has another name. Without its name in the list it costs four needless programs again.
func test_drawn_lean_shaders(t: Check) -> void:
	# tools/shaders.mjs --day <number>: the names for a measurement of a first day.
	var watch: Node = load("res://core/driver/frame_watch.gd").new()
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--day="):
			watch.call(&"as_on_the_first_day", "res://", int(argument.trim_prefix("--day=")))
	Preparing.on = true
	Preparing._done.clear()
	for file in ResourceLoader.list_directory("res://flights"):
		if file.get_extension() != "json" or not Parts.data("res://flights/" + file).has("start"):
			continue
		Game.start_flight(file.get_basename(), 1)
		while Game.preparing:
			await RenderingServer.frame_post_draw
	Game.to_harbour()
	Preparing.on = false
	var names: Variant = JSON.parse_string(FileAccess.get_file_as_string(LeanShaders.NAMES)) if FileAccess.file_exists(LeanShaders.NAMES) else []
	var used := 0
	var programs := 0
	for folder in DirAccess.get_directories_at(LeanShaders.CACHE):
		for file in DirAccess.get_files_at(LeanShaders.CACHE.path_join(folder)):
			var many := _programs(LeanShaders.CACHE.path_join(folder).path_join(file))
			used += int(many > 0)
			programs += many
			t.ok(file.get_basename() in names, "the list does not know %s: run node kitewake/tools/shaders.mjs" % file)
	watch.free()
	print("PICTURE %d programs in %d shaders of the world" % [programs, used])
	t.ok(used > 10 and programs < used * 4, "%d programs in %d shaders: the engine compiles all variants again" % [programs, used])


## The game can only lay out files if the engine still writes them as it did.
func test_empty_file(t: Check) -> void:
	var folder := "user://lean_check"
	DirAccess.make_dir_recursive_absolute(folder)
	t.equal(LeanShaders._fill(folder, ["one"]), 0, "nothing to copy the head from")
	var head := "GLSC".to_ascii_buffer()
	head.resize(12)
	head.encode_u32(4, LeanShaders.VERSION)
	head.encode_u32(8, 4)
	_write(folder.path_join("engine.cache"), head + PackedByteArray([1, 2, 3]))
	_write(folder.path_join("kept.cache"), head + PackedByteArray([7]))
	t.equal(LeanShaders._fill(folder, ["one", "kept"]), 1, "files laid out")
	var made := FileAccess.get_file_as_bytes(folder.path_join("one.cache"))
	t.equal(made.size(), 28, "head and four empty variants")
	t.equal(made.slice(0, 12), head, "the head")
	t.equal(made.slice(12).count(0), 16, "no programs")
	t.equal(FileAccess.get_file_as_bytes(folder.path_join("kept.cache")).size(), 13, "what the engine stored stays")
	head.encode_u32(4, LeanShaders.VERSION + 1)
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	_write(folder.path_join("engine.cache"), head)
	t.equal(LeanShaders._fill(folder, ["one"]), 0, "another format is left alone")
	DirAccess.remove_absolute(folder.path_join("engine.cache"))
	DirAccess.remove_absolute(folder)


func _write(path: String, bytes: PackedByteArray) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer(bytes)
	file.close()


func _programs(path: String) -> int:
	var file := FileAccess.open(path, FileAccess.READ)
	file.seek(8)
	var sum := 0
	for i in file.get_32():
		for j in file.get_32():
			file.get_64()
			var size := file.get_32()
			if size > 0:
				file.get_32()
				file.seek(file.get_position() + size)
				sum += 1
	return sum
