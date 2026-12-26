extends RefCounted
## What the player sees in the first pictures of a flight. Functions called test_drawn_... run with a window.
## A fault of the engine's first use of a shader shows only once in a program, so nothing may be drawn with the
## sky before this. Each such function has a process of its own.

## A picture may hold ink lines and dark rock, but no black sky. The fault of 2026-12-25 made 7%.
const MOST_BLACK := 0.03


## Values that shaders share must exist in every scene, also in one without the usual sky. Otherwise what uses them
## is drawn wrong, and the engine writes a warning for each of them in every picture.
func test_shared_shader_values_are_declared(t: Check) -> void:
	var word := RegEx.create_from_string("(?m)^\\s*global\\s+uniform\\s+\\w+\\s+(\\w+)")
	var used: Dictionary[String, String] = {}
	_search("res://", word, used)
	t.ok(not used.is_empty(), "no shader with shared values was found: this check looks in the wrong place")
	for called: String in used:
		t.ok(ProjectSettings.has_setting("shader_globals/" + called), "%s uses the shared value %s, which project.godot does not declare" % [used[called], called])


func _search(folder: String, word: RegEx, used: Dictionary[String, String]) -> void:
	for entry in ResourceLoader.list_directory(folder):
		var path := folder.path_join(entry)
		if entry.ends_with("/"):
			_search(path.trim_suffix("/"), word, used)
		elif entry.get_extension() in ["gdshader", "gdshaderinc"]:
			for found in word.search_all(load(path).get(&"code")):
				used[found.get_string(1)] = path


## The practice flight as the first flight of a program: no other sky has made the shared values before it.
## The watch for warnings fails this if they are missing.
func test_drawn_practice_first(t: Check) -> void:
	Game.start_flight("first_flight", 1)
	await _look(t, "first_flight", 3)
	Game.to_harbour()


## From the title into a flight, as a player does it: drawing never stops. Then a restart, and the practice flight.
func test_drawn_first_pictures(t: Check) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	Game.start_flight("the_letter", 1)
	await _look(t, "the_letter", 3)
	Game.restart()
	await _look(t, "the_letter again", 2)
	Game.to_harbour()
	await RenderingServer.frame_post_draw
	Game.start_flight("first_flight", 1)
	await _look(t, "first_flight", 2)
	Game.to_harbour()


func _look(t: Check, what: String, pictures: int) -> void:
	for i in pictures:
		await RenderingServer.frame_post_draw
		var picture := (Engine.get_main_loop() as SceneTree).root.get_texture().get_image()
		picture.resize(160, 90, Image.INTERPOLATE_NEAREST)
		var black := 0
		for x in 160:
			for y in 90:
				var seen := picture.get_pixel(x, y)
				black += int(maxf(seen.r, maxf(seen.g, seen.b)) < 0.04)
		var share := black / 14400.0
		print("PICTURE %s, %d: %.1f%% black" % [what, i + 1, share * 100.0])
		t.ok(share < MOST_BLACK, "%s: picture %d is %.0f%% black" % [what, i + 1, share * 100.0])
