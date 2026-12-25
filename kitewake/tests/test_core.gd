extends RefCounted
## The shared parts: rules, words, saving, chance, air, and every file of every owner loads.

const SAVE := "user://check/save.json"


func test_every_file_loads(t: Check) -> void:
	var count := _load_all("res://", t)
	t.ok(count > 20, "found only %d files" % count)


func _load_all(folder: String, t: Check) -> int:
	var count := 0
	for entry: String in ResourceLoader.list_directory(folder):
		var path := folder + entry
		if entry.ends_with("/"):
			count += _load_all(path, t)
			continue
		count += 1
		match entry.get_extension():
			"gd":
				var script: GDScript = load(path)
				t.ok(script != null and script.can_instantiate(), "%s does not compile" % path)
			"tscn", "tres", "gdshader":
				t.ok(load(path) != null, "%s does not load" % path)
			"json":
				t.ok(JSON.parse_string(FileAccess.get_file_as_string(path)) != null, "%s is not JSON" % path)
	return count


func test_rules(t: Check) -> void:
	t.equal(Rules.num("flight.level_speed"), 34.0, "level speed")
	t.equal(Rules.num("player_arms.spring_size"), 12.0, "a whole number arrives as float")
	t.equal(Rules.list("later.wake_side"), [5.0, 15.0] as Array[float], "a list")
	t.equal(t.errors().size(), 0, "errors so far")
	t.equal(Rules.num("flight.no_such_number"), 0.0, "unknown key")
	t.equal(Rules.num("flight.turn_rate_above_best"), 0.0, "a formula is not a number")
	t.equal(t.errors().size(), 2, "both are reported")
	t.equal(Rules.load_file("res://rules/none.json"), false, "missing file")
	t.equal(t.errors().size(), 1, "missing file is reported")
	t.equal(Rules.num("flight.level_speed"), 34.0, "old numbers stay after a failed load")


func test_words(t: Check) -> void:
	Words.use({"a": "To {doorstep}, {tam}. {doorstep}!", "b": {"who": "maud", "text": "Nineteen."}, "c": "{nobody}"}, {"doorstep": "Doorstep", "tam": "Tam"})
	t.equal(Words.text("a"), "To Doorstep, Tam. Doorstep!", "names are filled in")
	t.equal(Words.line("a")["who"], "", "plain text has no speaker")
	t.equal(Words.line("b")["who"], "maud", "speaker")
	t.equal(t.errors().size(), 0, "errors so far")
	t.equal(Words.text("c"), "{nobody}", "unknown name stays visible")
	t.equal(Words.text("z"), "[z]", "unknown line shows its key")
	t.equal(t.errors().size(), 2, "both are reported")
	Words.reload()


func test_story_has_every_name(t: Check) -> void:
	for key: String in Words.keys():
		Words.line(key)
	t.equal(t.errors(), [] as Array[String], "story/lines.json uses unknown names")


func test_save_comes_back(t: Check) -> void:
	_empty_save()
	var file := SaveFile.new(SAVE)
	var data := file.read()
	t.equal(data, SaveFile.fresh(), "no file gives a fresh save")
	data["flags"]["letter_read"] = true
	data["later"] = "a field from nowhere"
	t.equal(file.write(data), "", "writing")
	t.equal(SaveFile.new(SAVE).read(), data, "reading it again, unknown fields too")


func test_save_never_destroys(t: Check) -> void:
	for kind: String in ["damaged", "newer"]:
		_empty_save()
		var text := "{\"version\": 1, \"flags\": {\"a\"" if kind == "damaged" else "{\"version\": 99, \"flags\": {\"a\": 1}}"
		_put(SAVE, text)
		var file := SaveFile.new(SAVE)
		t.equal(file.read(), SaveFile.fresh(), "%s: starts fresh" % kind)
		t.equal(file.problem, kind, "the reason")
		t.equal(file.write(SaveFile.fresh()), "", "%s: can still save" % kind)
		var kept := 0
		for name: String in DirAccess.get_files_at(SAVE.get_base_dir()):
			if ".kept-" in name and FileAccess.get_file_as_string(SAVE.get_base_dir().path_join(name)) == text:
				kept += 1
		t.equal(kept, 1, "%s: the original is kept" % kind)


func test_save_falls_back_to_the_one_before(t: Check) -> void:
	_empty_save()
	var file := SaveFile.new(SAVE)
	var data := file.read()
	data["flags"]["first"] = true
	file.write(data)
	data["flags"]["second"] = true
	file.write(data)
	_put(SAVE, "")
	var back := SaveFile.new(SAVE).read()
	t.equal(back["flags"], {"first": true}, "the save before the damaged one")


func test_save_repairs_wrong_kinds(t: Check) -> void:
	_empty_save()
	_put(SAVE, "{\"version\": 1, \"flights\": [], \"flags\": {\"a\": true}}")
	var data := SaveFile.new(SAVE).read()
	t.equal(data["flights"], {}, "a list becomes an empty object")
	t.equal(data["flags"], {"a": true}, "the rest stays")


func test_chance_repeats(t: Check) -> void:
	t.equal(Game.random("sky").randi(), Game.random("sky").randi(), "same part, same numbers")
	t.ok(Game.random("sky").randi() != Game.random("rival").randi(), "each part has its own numbers")


func test_air_without_a_sky_is_still(t: Check) -> void:
	var before := Air.source
	Air.source = null
	var air := Air.sample(Vector3.ZERO)
	t.equal([air.lift, air.wind, air.cloud], [0.0, Vector3.ZERO, 0.0], "still air")
	Air.source = before


func test_asking_too_much_is_cut_back(t: Check) -> void:
	var asked := KiteInput.new()
	asked.steer = Vector2(3.0, 4.0)
	asked.spread = 7.0
	t.near(asked.clamped().steer.length(), 1.0, 0.0001, "steer")
	t.equal(asked.clamped().spread, 1.0, "spread")


func test_a_fall_restarts_the_flight(t: Check) -> void:
	Game.start_flight("first_flight", 7)
	await t.ticks(30)
	t.equal(Game.phase, Game.FLYING, "phase")
	var before := Game.world.player
	var numbers := Game.random("check").randi()
	Events.kite_fell.emit(before, "check")
	await t.ticks(3)
	t.equal(Game.phase, Game.DOWN, "phase after the fall")
	await t.ticks(int(Rules.num("sky.restart_time") * 60.0) + 2)
	t.equal(Game.phase, Game.FLYING, "phase after the wait")
	t.ok(is_instance_valid(Game.world.player) and Game.world.player != before, "a new kite")
	t.equal(Game.world.kites()[0], Game.world.player, "the player is the first kite")
	t.ok(Game.tick < 10, "the clock begins again, found tick %d" % Game.tick)
	t.equal(Game.random("check").randi(), numbers, "the same chance as before")


func test_a_won_flight_is_remembered(t: Check) -> void:
	Game.load_progress("")
	Game.start_flight("first_flight", 7)
	await t.ticks(30)
	Game.finish_flight(true)
	t.equal(Game.phase, Game.HARBOUR, "phase")
	t.equal(Game.world.kites().size(), 0, "no kite is left in the air")
	t.equal(Game.progress["flights"]["first_flight"]["won"], true, "won")
	t.ok(Game.progress["flights"]["first_flight"]["best_seconds"] < 1.0, "best time")


func test_a_flight_names_its_sky(t: Check) -> void:
	Game.start_flight("first_flight", 7)
	await t.ticks(2)
	var wanted: String = Game.world.flight.get("sky", World.SKY)
	if ResourceLoader.exists(wanted):
		t.equal(Game.world.sky.scene_file_path, wanted, "the sky of this flight")
	else:
		t.ok(Game.world.sky != null, "a stand-in")
	Game.to_harbour()


## The ui writes menu_deep once a frame, so this check stops it for a moment.
func test_pause_goes_back_one_level_in_deep_menus(t: Check) -> void:
	var ui := Game.world.get_parent().get_node("Ui")
	Game.start_flight("first_flight", 7)
	await t.ticks(2)
	ui.process_mode = Node.PROCESS_MODE_DISABLED
	await _press_pause(t)
	t.equal(Game.phase, Game.PAUSED, "the first press pauses")
	Game.menu_deep = true
	await t.ticks(2)
	await _press_pause(t)
	t.equal(Game.phase, Game.PAUSED, "a press in a deep menu does not resume")
	# As with many pictures a second: the press, then the ui closes its menu at the end of this tick, and
	# only the next tick sees the press.
	_send_pause(true)
	Game.set_deferred(&"menu_deep", false)
	await t.ticks(2)
	_send_pause(false)
	await t.ticks(2)
	t.equal(Game.phase, Game.PAUSED, "nor when the ui closed that menu just before the tick")
	await _press_pause(t)
	t.equal(Game.phase, Game.FLYING, "the next press resumes")
	ui.process_mode = Node.PROCESS_MODE_ALWAYS
	Game.to_harbour()


func _press_pause(t: Check) -> void:
	for pressed: bool in [true, false]:
		_send_pause(pressed)
		await t.ticks(2)


func _send_pause(pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = &"pause"
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func test_kites_come_and_go(t: Check) -> void:
	Game.start_flight("first_flight", 7)
	var count := Game.world.kites().size()
	var rival := Game.world.add_kite(&"check_rival", null, {"position": [0, 300, 0], "yaw": 90})
	t.equal(Game.world.kites().size(), count + 1, "one more")
	t.near(-rival.global_basis.z.x, 1.0, 0.001, "yaw 90 looks along +X")
	Game.world.remove_kite(rival)
	t.equal(Game.world.kites().size(), count, "and gone")
	await t.ticks(2)
	t.ok(not is_instance_valid(rival), "and freed")


## An attacker who is taken out of the air cannot end his attack himself.
func test_a_removed_attacker_ends_his_attack(t: Check) -> void:
	Game.start_flight("first_flight", 7)
	var heard: Array[String] = []
	var ended := func(kite: Node3D) -> void: heard.append("ended " + kite.name)
	var removed := func(kite: Node3D) -> void: heard.append("removed " + kite.name)
	Events.attack_ended.connect(ended)
	Events.kite_removed.connect(removed)
	var there := {"position": [0, 300, 0]}
	var one := Game.world.add_kite(&"one", null, there)
	Events.attack_warned.emit(one, Game.world.player)
	Game.world.remove_kite(one)
	t.equal(heard, ["ended one", "removed one"] as Array[String], "removed during his attack")
	heard.clear()
	var two := Game.world.add_kite(&"two", null, there)
	Events.attack_warned.emit(two, Game.world.player)
	Events.attack_ended.emit(two)
	Game.world.remove_kite(two)
	t.equal(heard, ["ended two", "removed two"] as Array[String], "his pilot had ended it: only once")
	heard.clear()
	Events.attack_warned.emit(Game.world.add_kite(&"three", null, there), Game.world.player)
	Game.restart()
	t.equal(heard, [] as Array[String], "a restart clears without a word")
	Events.attack_ended.disconnect(ended)
	Events.kite_removed.disconnect(removed)
	Game.to_harbour()


## A part that does not load is an error, and the game goes on with the stand-in.
func test_a_broken_part_is_reported(t: Check) -> void:
	var made: Variant = Parts.make("res://rules/numbers.json", "res://core/standin/camera.gd")
	t.ok(made is Camera3D, "the stand-in takes over")
	t.equal(t.errors().size(), 1, "reported")
	made.free()


func test_actions_have_pad_and_keyboard(t: Check) -> void:
	for action: StringName in InputMap.get_actions():
		if action.begins_with("ui_") or action.begins_with("spatial_editor"):
			continue
		var pad := false
		var desk := false
		for event: InputEvent in InputMap.action_get_events(action):
			pad = pad or event is InputEventJoypadButton or event is InputEventJoypadMotion
			desk = desk or event is InputEventKey or event is InputEventMouseButton
		t.ok(pad and desk, "%s: gamepad %s, keyboard or mouse %s" % [action, pad, desk])


func test_real_keys_and_buttons_reach_the_actions(t: Check) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_Q
	key.pressed = true
	t.ok(key.is_action(&"bell"), "Q rings the bell")
	var button := InputEventJoypadButton.new()
	button.device = 3
	button.button_index = JOY_BUTTON_A
	button.pressed = true
	t.ok(button.is_action(&"slip"), "A slips, on any gamepad")
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_Y
	stick.axis_value = -1.0
	t.equal(stick.get_action_strength(&"steer_up"), 1.0, "stick up is nose up")
	t.equal(stick.get_action_strength(&"steer_down"), 0.0, "and not nose down")


func _empty_save() -> void:
	var folder := SAVE.get_base_dir()
	DirAccess.make_dir_recursive_absolute(folder)
	for name: String in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(name))


func _put(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()
