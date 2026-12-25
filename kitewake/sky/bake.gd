extends SceneTree
## Makes sky/baked/: node kitewake/sky/make/bake.mjs starts it in a copy of the project.
## Every island of flights/map.json whose place, size or style has changed, and four cloud shapes.
## Arguments after "--": out=<folder>, only=<name>,<name> to force some, all to force every one.

func _init() -> void:
	var out := "res://sky/baked"
	var only: PackedStringArray = []
	var all := false
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("out="):
			out = argument.trim_prefix("out=")
		elif argument.begins_with("only="):
			only = argument.trim_prefix("only=").split(",")
		all = all or argument == "all"
	var islands: Dictionary = IslandMaker.read(IslandMaker.MAP).get("islands", {})
	for id: String in islands:
		var path := IslandMaker.file(id, islands[id])
		var before: BakedIsland = load(path) if ResourceLoader.exists(path) else null
		if before != null and before.key == IslandMaker.key(id, islands[id]) and id not in only and not all:
			continue
		if not only.is_empty() and id not in only:
			continue
		var start := Time.get_ticks_msec()
		var made := IslandMaker.new().make(id, islands[id])
		var saved := ResourceSaver.save(made, out.path_join(path.get_file()), ResourceSaver.FLAG_COMPRESS)
		var built := 0
		for called: String in made.pieces:
			built += made.pieces[called].size()
		print("BAKED %s: rock %d and %d triangles, things %d, cloth %d, %d built things, %d boxes, %.1f s%s" % [id, _count(made.near_rock), _count(made.far_rock),
				_count(made.things), _count(made.cloth), built, made.solids.size(), (Time.get_ticks_msec() - start) / 1000.0, "" if saved == OK else ", NOT SAVED"])
	for shape in SkyCloud.SHAPES.size():
		for far: bool in [false, true]:
			var path := (SkyCloud.FILE_FAR if far else SkyCloud.FILE) % shape
			if ResourceLoader.exists(path) and not all:
				continue
			var mesh := SkyCloud.make(shape, 42.0 if far else 72.0)
			ResourceSaver.save(mesh, out.path_join(path.get_file()), ResourceSaver.FLAG_COMPRESS)
			print("BAKED cloud %d: %d triangles" % [shape, _count(mesh)])
	quit()


func _count(mesh: Mesh) -> int:
	return 0 if mesh == null else mesh.get_faces().size() / 3
