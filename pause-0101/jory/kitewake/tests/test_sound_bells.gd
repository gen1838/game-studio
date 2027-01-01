extends RefCounted
## Every harbour rings its own bell, every pilot theirs, and everybody else a stranger's note.

const HARBOURS: Array[String] = ["doorstep", "shrug", "sunday", "ladle", "halfloaf", "long_breath", "goat_island"]


## What sound/ plays when a node with this name and "who" answers: [file, pitch].
func _heard(sound: Sound, called: String, who: Variant, false_bell := false) -> Array:
	var node := Node3D.new()
	node.name = called
	if who != null:
		node.set_meta(&"who", who)
	sound.add_child(node)
	var before: int = sound._coming.size()
	Events.bell_answered.emit(node, Vector3(0, 0, 300), false_bell)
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


## Every bell in a flight has its own sound or is one of a named kind, as it is heard near and, with "tells", far away.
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
			var cracked: bool = data.get("false", false)
			var bell := _heard(sound, "bell_" + str(data["id"]), who, cracked)
			print("FLIGHT %s %s -> %s" % [file, who, bell])
			var right: Array = ["harbour_%s.ogg" % who, "pilot_%s.ogg" % who]
			if cracked:
				right = ["bell_false.ogg"] if who == "cracked" else ["reef_cracked_low.ogg", "reef_cracked_high.ogg"]
			elif who.begins_with("whole_"):
				right = ["reef_whole_low.ogg", "reef_whole_high.ogg"]
			t.ok(bell.size() == 2 and bell[0] in right and bell[1] == 1.0, "%s: %s has its own bell or its kind's: %s" % [file, who, bell])
			if data.has("tells"):
				var far := _heard(sound, "bell_" + str(data["id"]), who, false)
				t.equal(far, [str(bell[0]).replace("cracked", "whole"), 1.0], "%s: %s, too far to tell, sounds whole on its own note" % [file, who])
	t.ok(found > 0, "a flight has bells")
	var islands: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://flights/map.json")) as Dictionary)["islands"]
	for id: String in islands:
		print("ISLAND %s -> %s" % [id, _heard(sound, "bell_" + id, id)])


## Where the player must choose, the ear can follow each of the two, and only the crack tells which is which:
## the whole one is sometimes the higher, sometimes the lower.
func test_choices(t: Check) -> void:
	var sound: Sound = await _sound(t)
	var pairs := 0
	for file: String in DirAccess.get_files_at("res://flights"):
		if file.get_extension() != "json":
			continue
		var flight: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://flights/" + file))
		var notes: Array[String] = []
		for step: Dictionary in flight.get("steps", []):
			if step.get("piece") != "choose":
				continue
			pairs += 1
			var whole: String = _heard(sound, "bell_" + str(step["true"]), step["true"])[0]
			var cracked: String = _heard(sound, "bell_" + str(step["false"]), step["false"], true)[0]
			var far: String = _heard(sound, "bell_" + str(step["false"]), step["false"], false)[0]
			t.ok("_whole_" in whole and "_cracked_" in cracked, "%s %s: one is whole, one cracked: %s, %s" % [file, step["id"], whole, cracked])
			t.ok(whole != far, "%s %s: both sound whole, on two notes: %s, %s" % [file, step["id"], whole, far])
			notes.append(whole)
		t.ok(notes.size() < 2 or notes.count(notes[0]) < notes.size(), "%s: the note does not tell which is whole: %s" % [file, notes])
	t.ok(pairs > 0, "a flight lets the player choose")


func test_no_wind_for_a_bell(t: Check) -> void:
	var sound: Sound = await _sound(t)
	t.ok(str(_heard(sound, "bell_air", "air")[0]).begins_with("pilot_"), "harbour_air is not a bell")
