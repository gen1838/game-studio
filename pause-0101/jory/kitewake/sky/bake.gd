extends SceneTree
## Makes sky/baked/: node kitewake/sky/make/bake.mjs starts it in a copy of the project.
## Every island of flights/map.json, and of a flight's own "new_islands", whose place, size or style has changed, the same islands in another state
## where a flight's "changes" ask for one, and four cloud shapes.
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
	for file: String in DirAccess.get_files_at("res://flights"): # islands that one flight brings along
		if file.ends_with(".json") and file != "map.json":
			islands.merge(IslandMaker.read("res://flights/" + file).get("new_islands", {}))
	for file: String in DirAccess.get_files_at("res://flights/unfinished"): # theirs only by name, or to renew them
		var theirs: Dictionary = IslandMaker.read("res://flights/unfinished/" + file).get("new_islands", {}) if file.ends_with(".json") else {}
		for id: String in theirs:
			if not islands.has(id) and (id in only or ResourceLoader.exists(IslandMaker.file(id, theirs[id]))):
				islands[id] = theirs[id]
	var wanted := [] # [name, place], one for each file
	for id: String in islands:
		wanted.append([id, islands[id]])
	for file: String in DirAccess.get_files_at("res://flights"):
		var changes: Dictionary = IslandMaker.read("res://flights/" + file).get("changes", {}) if file.ends_with(".json") and file != "map.json" else {}
		for id: String in changes:
			if islands.has(id) and changes[id].has("state"):
				var place: Dictionary = islands[id].duplicate()
				place.merge(changes[id], true)
				wanted.append([id, place])
	var done := {}
	var fresh := {} # what this run has shaped: load() still finds the file from before
	for one: Array in wanted:
		var id: String = one[0]
		var place: Dictionary = one[1]
		var path := IslandMaker.file(id, place)
		if done.has(path):
			continue
		done[path] = true
		var before: BakedIsland = load(path) if ResourceLoader.exists(path) else null
		if IslandMaker.is_fresh(before, id, place) and id not in only and not all:
			continue
		if not only.is_empty() and id not in only:
			continue
		var start := Time.get_ticks_msec()
		var made := IslandMaker.new().make(id, place, false, before)
		if not place.has("state"):
			fresh[id] = made
		var saved := ResourceSaver.save(made, out.path_join(path.get_file()), ResourceSaver.FLAG_COMPRESS)
		var built := 0
		for called: String in made.pieces:
			built += made.pieces[called].size()
		print("BAKED %s%s: rock %d and %d triangles, things %d, cloth %d, %d built things, %d boxes, %.1f s%s" % [id, " " + str(place["state"]) if place.has("state") else "", _count(made.near_rock), _count(made.far_rock),
				_count(made.things), _count(made.cloth), built, made.solids.size(), (Time.get_ticks_msec() - start) / 1000.0, "" if saved == OK else ", NOT SAVED"])
	for id: String in islands: # what each has besides for the new look
		var path := "res://sky/baked/soft_%s.res" % id
		var whole: BakedIsland = fresh[id] if fresh.has(id) else load(IslandMaker.file(id, islands[id]))
		var old: SoftIsland = load(path) if ResourceLoader.exists(path) else null
		if whole == null or old != null and old.key == IslandMaker.soft_key(whole) and not fresh.has(id) or not only.is_empty() and id not in only: # an island shaped again gets both, whatever its key says
			continue
		var start := Time.get_ticks_msec()
		var made := IslandMaker.new().make_soft(id, islands[id], whole)
		ResourceSaver.save(made, out.path_join(path.get_file()), ResourceSaver.FLAG_COMPRESS)
		var tufts := 0
		for field in made.grass:
			tufts += made.grass[field].size() / SkyGrass.NUMBERS
		print("BAKED soft %s: rock %d and %d triangles, things %d, cloth %d, %d tufts in %d fields, %.1f s" % [id, _count(made.near_rock), _count(made.far_rock), _count(made.things), _count(made.cloth), tufts, made.grass.size(), (Time.get_ticks_msec() - start) / 1000.0])
	for shape in SkyCloud.SHAPES.size():
		for one: Array in [[SkyCloud.FILE, 72.0], [SkyCloud.FILE_FAR, 42.0], [SkyCloud.FILE_MIRROR, 22.0]]:
			var path: String = one[0] % shape
			if ResourceLoader.exists(path) and not all:
				continue
			var mesh := SkyCloud.make(shape, one[1])
			ResourceSaver.save(mesh, out.path_join(path.get_file()), ResourceSaver.FLAG_COMPRESS)
			print("BAKED cloud %d: %d triangles" % [shape, _count(mesh)])


## Ends in the first frame, also when an error has stopped _init half way.
func _process(_delta: float) -> bool:
	return true


func _count(mesh: Mesh) -> int:
	return 0 if mesh == null else mesh.get_faces().size() / 3
