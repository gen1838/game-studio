extends RefCounted
## TEMPORARY, never saved: what a first start compiles, picture by picture.

var _known: Dictionary[String, int] = {}
var _programs := 0


func test_drawn_probe(t: Check) -> void:
	Preparing.on = true
	Preparing._done.clear()
	print("SAY at the title: %s" % _news())
	Game.to_title()
	for i in 20:
		await RenderingServer.frame_post_draw
	print("SAY title shown: %s" % _news())
	var begun := Time.get_ticks_usec()
	var last := begun
	Game.open_flight("the_letter", 1)
	var number := 0
	var after := 0
	while after < 30:
		var way := Preparing.drawing
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		way = Preparing.drawing if way.is_empty() else way
		var news := _news()
		if (now - last) > 150000 or not news.is_empty():
			print("SAY %s %3d %6.0f ms | %s | %s" % ["cover" if Game.preparing else "FLIGHT", number, (now - last) / 1000.0, way, news])
		last = Time.get_ticks_usec()
		number += 1
		after += int(not Game.preparing)
		if after == 1:
			print("SAY behind the cover: %.1f s, %d pictures, %d programs in %d shaders" % [(now - begun) / 1000000.0, number, _programs, _known.size()])
	t.ok(true, "")
	Game.to_harbour()
	Preparing.on = false


## Compiled since the last call: file, programs in it now.
func _news(folder := "user://shader_cache") -> String:
	var found := PackedStringArray()
	for inside in DirAccess.get_directories_at(folder):
		var deeper := _news(folder.path_join(inside))
		if not deeper.is_empty():
			found.append(deeper)
	for file in DirAccess.get_files_at(folder):
		var path := folder.path_join(file)
		var many := _count(path)
		if many != _known.get(path, 0):
			_programs += many - _known.get(path, 0)
			found.append("%s/%s %d->%d" % [path.trim_prefix("user://shader_cache/").get_slice("/", 0), file.left(5), _known.get(path, 0), many])
			_known[path] = many
	return "; ".join(found)


## The engine's own format: "GLSC", version, variants; for each its programs: key, length, kind, bytes.
func _count(path: String) -> int:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() < 12:
		return 0
	file.seek(8)
	var variants := file.get_32()
	var sum := 0
	for i in variants:
		var many := file.get_32()
		if many > 1000:
			return -1
		for j in many:
			file.get_64()
			var size := file.get_32()
			if size > 0:
				file.get_32()
				file.seek(file.get_position() + size)
			sum += 1
	return sum
