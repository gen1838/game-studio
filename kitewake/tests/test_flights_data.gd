extends RefCounted
## Finds slips of the pen in every flight's file: names that do not exist, unknown fields and conditions,
## starts and checkpoints inside rock, words that are too long. Anyone who edits a flight can run it:
## node kitewake/tools/test.mjs flights_data

const FIELDS := ["order", "title", "about", "about_file", "story", "before", "after", "next", "sea_level", "time_of_day", "islands", "changes", "changes_if", "cover",
		"start", "air", "places", "race_to", "race_from", "kites", "steps", "linger", "cuts_words", "lines", "failed", "lost", "crossbow", "sky", "signs", "weather", "choice", "bells", "harbour", "new_islands", "load", "only_with", "roll", "high_cloud"]


func test_every_flight(t: Check) -> void:
	var files := 0
	for file: String in DirAccess.get_files_at("res://flights"):
		if not file.ends_with(".json") or file == "map.json":
			continue
		var flight: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://flights/" + file))
		t.ok(flight is Dictionary, "%s is JSON" % file)
		if flight is Dictionary and flight.has("steps"):
			files += 1
			_flight(t, flight, file.get_basename())
	t.ok(files >= 2, "found %d flights with steps" % files)


func _flight(t: Check, flight: Dictionary, called: String) -> void:
	for field: String in flight:
		t.ok(field in FIELDS, "%s: no field is called \"%s\"" % [called, field])
	var map := LaneMap.new(flight)
	map.islands()
	var ids: Array[String] = []
	for step: Dictionary in flight["steps"]:
		var where := "%s, step \"%s\"" % [called, step.get("id", "?")]
		t.ok(not str(step.get("id", "")).is_empty() and step["id"] not in ids, "%s has a name of its own" % where)
		ids.append(step["id"])
		var piece: Dictionary = FlightPiece.ALL.get(step.get("piece", ""), {})
		t.ok(not piece.get("script", "").is_empty(), "%s: the piece \"%s\" exists" % [where, step.get("piece", "")])
		for need: String in piece.get("needs", []):
			t.ok(step.has(need), "%s needs \"%s\"" % [where, need])
		for field: String in ["place", "on", "from", "lights"]:
			t.ok(not step.has(field) or map.has_place(step[field]), "%s: there is a place \"%s\"" % [where, step.get(field, "")])
		for id: String in step.get("beat", {}):
			t.equal(map.air_called(id).get("kind", ""), "puff", "%s changes the beat of a puff" % where)
		for field: String in ["goal", "hint"]:
			t.ok(not step.has(field) or Words.has(step[field]), "%s: there is a line \"%s\"" % [where, step.get(field, "")])
		var button: String = step.get("button", "steer")
		t.ok(button == "steer" or InputMap.has_action(button), "%s: there is a button \"%s\"" % [where, button])
	for one: Dictionary in flight.get("changes_if", []):
		t.ok(one.get("island", "") in flight["islands"] and not one.get("flag", {}).is_empty() and one.get("change") is Dictionary,
				"%s: \"changes_if\" names one of its islands, an answer and a change" % called)
	for who: String in flight.get("signs", []):
		t.ok(Words.fill("{%s}" % who) != "{%s}" % who, "%s: \"%s\" has a name to sign with" % [called, who])
	for air: Dictionary in flight.get("air", []):
		for field: String in ["after", "until"]:
			t.ok(not air.has(field) or air[field] in ids, "%s, %s: there is a step \"%s\"" % [called, air["id"], air.get(field, "")])
	t.ok(not flight.has("harbour") or flight["harbour"] in map.islands(), "%s: its harbour is one of its islands" % called)
	t.ok(flight.has("harbour") or ".harbour" in str(flight["steps"].back().get("on", "")) or called == "first_flight",
			"%s: ends at a harbour, or names one as \"harbour\"" % called)
	for bell: Dictionary in flight.get("bells", []):
		t.ok(bell.has("id") and bell.get("place", []).size() == 3, "%s: a bell has an id and a place" % called)
	for step: Dictionary in flight["steps"]:
		t.ok(not step.has("bell") or flight.get("bells", []).any(func(bell: Dictionary) -> bool: return bell["id"] == step["bell"]),
				"%s: there is a bell \"%s\"" % [called, step.get("bell", "")])
	t.ok(flight["steps"][0].has("goal"), "%s: the first step shows a goal" % called)
	var kites: Array[String] = ["player"]
	var reached: Array[String] = []
	for kite: Dictionary in flight.get("kites", []):
		kites.append(kite["id"])
		t.ok(not kite.has("from") or flight["steps"].any(func(one: Dictionary) -> bool: return one["id"] == kite["from"] and one.has("checkpoint")),
				"%s: %s joins at a step with a checkpoint" % [called, kite["id"]])
		# Round and round is no race: a thief over the roofs.
		t.ok(kite.get("pilot", "racer") != "racer" or kite.get("loop", false) or flight.has("race_to"), "%s: a race needs \"race_to\"" % called)
		# A patrol's path is bare places, [x, y, z].
		for point: Dictionary in kite.get("path", []).filter(func(one: Variant) -> bool: return one is Dictionary):
			reached.append(point.get("name", ""))
			t.ok(not point.has("circle") or map.has_place(point["circle"]), "%s: %s circles a column that exists" % [called, kite["id"]])
			t.ok(not point.has("land") or map.decks().has(point["land"]), "%s: %s lands on a deck that exists" % [called, kite["id"]])
		_pilot(t, kite, "%s: %s" % [called, kite["id"]])
	for step: Dictionary in flight["steps"]:
		var where := "%s, step \"%s\"" % [called, step["id"]]
		t.ok(not step.has("kite") or step["kite"] in kites, "%s: there is a kite \"%s\"" % [where, step.get("kite", "")])
		t.ok(not step.has("rings") or flight.get("bells", []).any(func(bell: Dictionary) -> bool: return bell["id"] == step["rings"]),
				"%s: there is a bell \"%s\"" % [where, step.get("rings", "")])
		for who: String in step.get("others", {}):
			t.ok(who in kites, "%s: there is a kite \"%s\"" % [where, who])
			_pilot(t, step["others"][who], "%s: %s" % [where, who])
			for point: Dictionary in step["others"][who].get("path", []).filter(func(one: Variant) -> bool: return one is Dictionary):
				reached.append(point.get("name", ""))
	var said: Array[String] = []
	for line: Dictionary in flight.get("lines", []):
		said.append(line.get("say", ""))
	for line: Dictionary in flight.get("lines", []):
		var key: String = line.get("say", line.get("words", ""))
		t.ok(not line.has("say") or Words.has(key), "%s: there is a line \"%s\"" % [called, key])
		var text: String = Words.text(key) if line.has("say") else Words.fill(key)
		t.ok(line.has("say") or text.length() <= 38, "%s: \"%s\" has at most 38 letters" % [called, text])
		var any: Array = line["when"] if line["when"] is Array else [line["when"]]
		for when: Dictionary in any:
			for field: String in when:
				t.ok(field in FlightFacts.known(), "%s, %s: no condition is called \"%s\"" % [called, key, field])
			for field: String in ["near", "passed", "in", "left", "been_in", "never_in"]:
				t.ok(not when.has(field) or map.has_place(when[field]), "%s, %s: there is a place \"%s\"" % [called, key, when.get(field, "")])
			for field: String in ["step", "done", "not_done"]:
				t.ok(not when.has(field) or when[field] in ids, "%s, %s: there is a step \"%s\"" % [called, key, when.get(field, "")])
			t.ok(not when.has("unsaid") or when["unsaid"] in said, "%s, %s: no line \"%s\" is ever said" % [called, key, when.get("unsaid", "")])
			t.ok(not when.has("after") or when["after"] in said, "%s, %s waits for a line that is never said" % [called, key])
			t.ok(not when.has("reached") or when["reached"] in reached, "%s, %s: nobody reaches \"%s\"" % [called, key, when.get("reached", "")])
			for field: String in ["struck", "hull_below", "higher", "not_higher", "reached", "close", "far", "state", "answers"]:
				t.ok(not when.has(field) or when.has("kite"), "%s, %s: \"%s\" needs \"kite\"" % [called, key, field])
			for field: String in ["kite", "landed", "first_down", "open", "in_front", "fallen", "sunny"]:
				t.ok(not when.has(field) or when[field] in kites, "%s, %s: no kite is called \"%s\"" % [called, key, when.get(field, "")])
	t.equal(map.missing, [] as Array[String], "%s: names that do not exist" % called)
	for key: String in Words.keys():
		var entry := Words.line(key)
		if key.begins_with(str(flight["story"]) + "_") and entry.get("where", "") == "air" and str(entry.get("note", "")).contains("must, once") \
				and not str(entry.get("note", "")).contains("Use ") and key not in said:
			t.ok(false, "%s: the story needs \"%s\", and nothing says it" % [called, key])


func _pilot(t: Check, data: Dictionary, who: String) -> void:
	var pilot: String = data.get("pilot", "racer")
	t.ok(pilot == "racer" or ResourceLoader.exists("res://pilots/%s.gd" % pilot), "%s: there is a pilot \"%s\"" % [who, pilot])


## What the story says the cloud has taken is under it, and what it says is there stands clear of it.
func test_the_cloud_takes_what_the_story_says(t: Check) -> void:
	var map: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://flights/map.json"))
	var tops: Array = map["cloud_tops"]
	for id: String in map["islands"]:
		var island: Dictionary = map["islands"][id]
		if not island.has("centre"):
			continue
		var ground: float = island["centre"][1]
		if island.has("gone_at"):
			var rise := tops.find(island["gone_at"])
			t.ok(rise > 0, "%s goes at one of the cloud's heights" % id)
			t.ok(ground <= float(island["gone_at"]) - 8.0, "%s, at %d m, lies under a cloud of %d m" % [id, ground, island["gone_at"]])
			t.ok(rise > 0 and ground >= float(tops[rise - 1]) + 15.0, "%s is still there one rise earlier" % id)
		else:
			t.ok(ground >= float(tops.back()) + 20.0, "%s, at %d m, stands over the last cloud" % [id, ground])
	for file: String in DirAccess.get_files_at("res://flights"):
		var flight: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://flights/" + file)) if file.ends_with(".json") else null
		if flight is Dictionary and flight.has("steps"):
			t.ok(float(flight.get("sea_level", 0.0)) in tops.map(func(top: Variant) -> float: return top), "%s: the cloud has one of its four heights" % file)
			t.ok("doorstep" not in flight["islands"] or "doorstep_low" in flight["islands"], "%s: Doorstep comes with its lower street" % file)


## A start or a checkpoint gives five seconds of level flight without rock.
func test_starts_and_checkpoints_are_safe(t: Check) -> void:
	for file: String in DirAccess.get_files_at("res://flights"):
		var flight: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://flights/" + file)) if file.ends_with(".json") else null
		if not flight is Dictionary or not flight.has("steps"):
			continue
		var called := file.get_basename()
		Game.load_progress("")
		Game.start_flight(called, 1)
		Game.world.runner.set_physics_process(false)
		var places: Array[Dictionary] = [flight["start"]]
		for step: Dictionary in flight["steps"]:
			if step.has("checkpoint"):
				places.append(step["checkpoint"])
		var knocks := [0]
		var count := func(kite: Node3D, _hull: float) -> void: knocks[0] += int(kite == Game.world.player)
		Events.hull_changed.connect(count)
		for place: Dictionary in places:
			var kite := Game.world.player
			kite.set(&"pilot", null)
			Game.world.put(kite, place)
			knocks[0] = 0
			await t.ticks(300)
			t.equal(knocks[0], 0, "%s: five safe seconds from %s" % [called, place["position"]])
			t.ok(kite.position.y > 60.0, "%s: well above the cloud after %s" % [called, place["position"]])
		Events.hull_changed.disconnect(count)
		Game.to_harbour()
