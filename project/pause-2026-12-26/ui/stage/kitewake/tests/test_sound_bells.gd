extends RefCounted
## Every harbour rings its own bell, every pilot theirs, and everybody else a stranger's note.

const HARBOURS: Array[String] = ["doorstep", "shrug", "sunday", "ladle", "halfloaf", "long_breath", "goat_island"]


## What sound/ plays when a node with this name and "who" answers: [file, pitch].
func _heard(sound: Sound, called: String, who: Variant) -> Array:
	var node := Node3D.new()
	node.name = called
	if who != null:
		node.set_meta(&"who", who)
	sound.add_child(node)
	var before: int = sound._coming.size()
	Events.bell_answered.emit(node, Vector3(0, 0, 300), false)
	var bell: Array = [] if sound._coming.size() != before + 1 else [sound._coming[-1]["file"], sound._coming[-1]["pitch"]]
	node.free()
	return bell


func _sound(t: Check) -> Sound:
	if Sound._it == null:
		t.tree.root.add_child((load("res://sound/sound.tscn") as PackedScene).instantiate())
		await t.ticks(2)
	return Sound._it


func test_names(t: Check) -> void:
	var sound: Sound = await _sound(t)
	var names: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://story/names.json"))
	for id: String in names:
		var bell := _heard(sound, "bell_" + id, id)
		print("NAME %s -> %s" % [id, bell])
		if id in HARBOURS:
			t.equal(bell, ["harbour_%s.ogg" % id, 1.0], id)
			t.equal(_heard(sound, "bell_" + id, null), bell, id + " by the node's name")
		elif id.trim_prefix("kite_") in Sound.PILOTS:
			t.equal(bell, ["pilot_%s.ogg" % id.trim_prefix("kite_"), 1.0], id)
		else:
			t.ok(not bell.is_empty() and not str(bell[0]).begins_with("harbour_"), "%s has no harbour's bell: %s" % [id, bell])
	for id: String in HARBOURS:
		t.ok(names.has(id), "%s is in names.json" % id)


func test_flights(t: Check) -> void:
	var sound: Sound = await _sound(t)
	var found := 0
	for file: String in DirAccess.get_files_at("res://flights"):
		if file.get_extension() != "json":
			continue
		var flight: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://flights/" + file))
		for data: Dictionary in flight.get("bells", []):
			found += 1
			var who: String = data.get("who", data["id"])
			var bell := _heard(sound, "bell_" + str(data["id"]), who)
			print("FLIGHT %s %s -> %s" % [file, who, bell])
			t.ok(bell == ["harbour_%s.ogg" % who, 1.0] or bell == ["pilot_%s.ogg" % who, 1.0], "%s: %s has its own bell: %s" % [file, who, bell])
	t.ok(found > 0, "a flight has bells")
	var islands: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://flights/map.json")) as Dictionary)["islands"]
	for id: String in islands:
		print("ISLAND %s -> %s" % [id, _heard(sound, "bell_" + id, id)])


func test_no_wind_for_a_bell(t: Check) -> void:
	var sound: Sound = await _sound(t)
	t.ok(str(_heard(sound, "bell_air", "air")[0]).begins_with("pilot_"), "harbour_air is not a bell")
