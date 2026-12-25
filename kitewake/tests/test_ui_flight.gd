extends "res://tests/test_ui_hands.gd"
## What shows in flight: lines from the air, warnings, prompts and the mirror.


func test_air_line_gives_way_to_a_warning(check: Check) -> void:
	await begin(check)
	use_own_words()
	await fly_high()
	var line := display().air_line
	var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, 100]})
	Events.line_spoken.emit("barnaby", "must")
	await wait(3)
	t.ok(line.visible, "a line shows")
	Events.attack_warned.emit(rival, Game.world.player)
	await wait(3)
	t.ok(not line.visible, "the whistle takes it away")
	t.ok(display().mirror.in_danger(), "and hangs out the pennant")
	Events.line_spoken.emit("barnaby", "plain")
	await wait(3)
	Events.attack_ended.emit(rival)
	await wait(4)
	t.ok(line.visible and line._now["text"] == WORDS["must"]["text"], "a line that must be heard comes back: %s" % line._now)
	await wait(300)
	t.ok(not line.visible, "it goes, and chatter from the attack is dropped: %s" % line._now)
	Events.attack_warned.emit(rival, Game.world.player)
	await wait(3)
	t.ok(display().mirror.in_danger(), "warned again")
	await wait(600)
	t.ok(display().mirror.in_danger(), "a warning lasts as long as the attack, however long that is")
	Game.pause()
	await wait(3)
	Game.resume()
	t.ok(display().mirror.in_danger(), "a pause does not end it")
	Events.attack_ended.emit(rival)
	t.ok(not display().mirror.in_danger(), "the end of the attack does")
	await finish()


func test_no_warning_is_left_behind(check: Check) -> void:
	await begin(check)
	for leave: Callable in [Game.restart, Game.to_harbour, Game.to_title]:
		await fly_high()
		var mirror := display().mirror
		var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, 100]})
		var other := Game.world.add_kite(&"rival_2", null, {"position": [50, 900, 100]})
		var friend := Game.world.add_kite(&"jory", null, {"position": [50, 900, 0]})
		Events.attack_warned.emit(rival, Game.world.player)
		Events.attack_warned.emit(other, friend)
		t.ok(mirror.in_danger() and mirror.others.size() == 1, "two attacks")
		leave.call()
		t.ok(not mirror.in_danger() and mirror.others.is_empty(), "%s forgets both" % leave.get_method())
		await wait(3)
	await finish()


func test_prompts_come_and_go(check: Check) -> void:
	await begin(check)
	use_own_words()
	await fly_high()
	var prompt := display().prompt
	Events.goal_changed.emit("goal")
	await wait(3)
	t.ok(prompt.visible, "a goal shows")
	await wait(400)
	t.ok(not prompt.visible, "a goal without a button goes after a while")
	prompt.show_line("Spread your wings", &"spread")
	await wait(400)
	t.ok(prompt.visible, "a button that is being taught stays")
	await stick(JOY_AXIS_RIGHT_Y, 0.9)
	t.equal(prompt._glyph.spoken(), "LT", "named for the gamepad")
	await stick(JOY_AXIS_RIGHT_Y, 0.0)
	await key(KEY_F9)
	t.equal(prompt._glyph.spoken(), "Space", "named for the keys as soon as one is used")
	Events.goal_changed.emit("")
	await wait(3)
	t.ok(prompt._done and prompt.visible, "a tick when it is done")
	await wait(60)
	t.ok(not prompt.visible, "then it is gone")
	await finish()


func test_prompt_ends_when_it_is_done(check: Check) -> void:
	await begin(check)
	await fly_high()
	var prompt := display().prompt
	prompt.show_line("[slip] when he whistles", &"")
	await wait(80)
	t.equal([prompt.action, prompt.words], [&"slip", "When he whistles"], "words can name their button")
	# Only a real kite says what its pilot asks for; the stand-in in core/standin/ does not.
	if &"asked" not in Game.world.player:
		await finish()
		return
	Input.action_press(&"slip")
	Input.action_press(&"slip_left")
	await wait(4)
	t.ok(prompt._done, "slipping ends it")
	Input.action_release(&"slip")
	Input.action_release(&"slip_left")
	await wait(60)
	t.ok(not prompt.visible, "gone after the tick")
	await finish()


func test_pause_keeps_the_goal(check: Check) -> void:
	await begin(check)
	use_own_words()
	await fly_high()
	Events.goal_changed.emit("goal")
	Events.goal_changed.emit("[spread] Slow down first")
	await wait(2)
	t.equal(display().prompt.goal, WORDS["goal"]["text"], "a hint about a button does not replace the goal")
	Game.pause()
	await wait(2)
	t.equal((top() as UiPause).goal, WORDS["goal"]["text"], "the pause menu says the goal")
	Game.resume()
	await fly_high()
	t.ok(display().prompt.goal != WORDS["goal"]["text"], "a new flight starts without the old goal, with its own or none")
	await finish()


func test_mirror_only_with_somebody_behind(check: Check) -> void:
	await begin(check)
	await fly_high()
	var mirror := display().mirror
	var me := Game.world.player
	t.ok(not mirror.is_out(), "alone: no mirror")
	var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, -300]})
	await _hold(rival, Vector3(0, 0, -150), 70)
	t.ok(not mirror.is_out(), "somebody ahead: the way ahead stays free")
	await _hold(rival, Vector3(10, 0, 100), 5)
	t.ok(mirror.is_out(), "somebody behind: it comes out")
	await _hold(rival, Vector3(0, 0, -150), 20)
	t.ok(mirror.is_out(), "it stays for a moment, so that it does not flicker")
	await _hold(rival, Vector3(0, 0, -150), 60)
	t.ok(not mirror.is_out(), "then it goes")
	await _hold(rival, Vector3(0, 0, 900), 5)
	t.ok(not mirror.is_out(), "too far behind to matter")
	Events.attack_warned.emit(rival, me)
	await _hold(rival, Vector3(0, 0, 900), 5)
	t.ok(mirror.is_out(), "a whistle always brings it out")
	Events.attack_ended.emit(rival)
	await _hold(rival, Vector3(0, 0, -150), 70)
	t.ok(not mirror.is_out(), "gone again")
	Options.put("mirror", "off")
	await _hold(rival, Vector3(0, 0, 100), 5)
	t.ok(not mirror.is_out(), "switched off it stays away")
	Events.bell_answered.emit(rival, me.global_position + me.global_basis.z * 200.0, false)
	await wait(50)
	t.ok(mirror.is_out(), "but a bell behind has no other place")
	await finish()


## Keeps a kite at a place as the player sees it, for some ticks.
func _hold(kite: Node3D, away: Vector3, ticks: int) -> void:
	for i: int in ticks:
		var at := Game.world.player.global_transform * away
		Game.world.put(kite, {"position": [at.x, at.y, at.z]})
		await t.ticks(1)
	await t.tree.process_frame


func test_names_without_a_portrait(check: Check) -> void:
	await begin(check)
	use_own_words()
	await fly_high()
	var line := display().air_line
	var faces := UiFaces.new()
	t.ok(faces.picture("otto") == null and faces.picture("barnaby") != null, "who has a portrait")
	t.equal(faces.name_of("otto"), "Otto", "a name without an entry in names.json")
	t.equal(faces.name_of("book"), "", "the lane book is a page and has no name")
	line.say("otto", "Mind the goat.")
	await wait(3)
	var narrow := line.size.x
	t.ok(line.visible and line._face_room() < 10.0, "no room is kept for a portrait that does not exist")
	line.clear()
	line.say("barnaby", "Mind the goat.")
	await wait(3)
	t.ok(line._face_room() > 60.0 and line.size.x > narrow + 50.0, "and it is kept for one that does")
	await finish()


## Goal, talk, mirror, warnings, plates and names never cover each other: every size of text, screens from
## 4:3 to 21:9, with the longest goal, hint and line that the story has.
func test_nothing_covers_anything(check: Check) -> void:
	await begin(check)
	var longest := {"goal": "", "hint": "", "air": ""}
	for each: String in Words.keys():
		var where := str(Words.line(each).get("where", ""))
		if where in longest and (longest[where].is_empty() or Words.text(each).length() > Words.text(longest[where]).length()):
			longest[where] = each
	t.ok(not "" in longest.values(), "the story has all three: %s" % longest)
	var window := t.tree.root.size
	Options.put("help_slip", "always")
	for screen_size: Vector2i in [Vector2i(1280, 720), Vector2i(1024, 768), Vector2i(2560, 1080)]:
		t.tree.root.size = screen_size
		for text_size: float in [1.0, 1.25, 1.5]:
			Options.put("text_size", text_size)
			Options.apply(t.tree)
			var where := "%s, text %s" % [screen_size, text_size]
			await fly_high()
			t.near(display().size.x / display().size.y, float(screen_size.x) / screen_size.y, 0.02, "%s: the screen has that shape" % where)
			var me := Game.world.player
			var behind := Game.world.add_kite(&"barnaby", null, {})
			var hunter := Game.world.add_kite(&"rival", null, {})
			var hunter_behind := Game.world.add_kite(&"rival_2", null, {})
			var friend := Game.world.add_kite(&"jory", null, {})
			var ahead := Game.world.add_kite(&"vesna", null, {})
			var places := {behind: Vector3(6, 6, 60), hunter: Vector3(2, 40, -90), hunter_behind: Vector3(-5, 5, 80), friend: Vector3(30, 20, -120), ahead: Vector3(0, 60, -170)}
			Events.goal_changed.emit(longest["goal"])
			Events.line_spoken.emit("barnaby", longest["air"])
			for kite: Node3D in [behind, ahead, friend]:
				Events.bell_answered.emit(kite, me.global_transform * places[kite], false)
			await _hold_all(places, 40)
			_nothing_covered(where + ", goal and talk", ["goal", "talk", "mirror", "speed", "kite"])
			Events.goal_changed.emit("[slip] " + Words.text(longest["hint"]))
			await _hold_all(places, 5)
			_nothing_covered(where + ", hint and talk", ["goal", "talk", "mirror"])
			Events.attack_warned.emit(hunter, friend)
			Events.attack_warned.emit(hunter_behind, friend)
			Events.attack_warned.emit(behind, me)
			for kite: Node3D in [behind, ahead, friend]:
				Events.bell_answered.emit(kite, me.global_transform * places[kite], false)
			await _hold_all(places, 40)
			_nothing_covered(where + ", warned", ["goal", "mirror", "warning"])
			Events.kite_stalled.emit(me)
			await _hold_all(places, 5)
			_nothing_covered(where + ", stalled", ["banner", "warning"])
			Events.kite_recovered.emit(me)
			Events.kite_fell.emit(me, "test")
			await _hold_all(places, 5)
			_nothing_covered(where + ", fallen", ["banner"])
	t.tree.root.size = window
	await finish()


func _hold_all(places: Dictionary, ticks: int) -> void:
	for i: int in ticks:
		for kite: Node3D in places:
			var at: Vector3 = Game.world.player.global_transform * places[kite]
			Game.world.put(kite, {"position": [at.x, at.y, at.z]})
		await t.ticks(1)
	await t.tree.process_frame
	await t.tree.process_frame


func _nothing_covered(where: String, wanted: Array) -> void:
	var parts := display().parts
	var screen_box := Rect2(Vector2.ZERO, display().size)
	for part: String in wanted:
		t.ok(parts.has(part), "%s: no %s, only %s" % [where, part, parts.keys()])
	for one: String in parts:
		t.ok(screen_box.encloses(parts[one]), "%s: %s leaves the screen: %s" % [where, one, parts[one]])
		for other: String in parts:
			# The warning hangs from the mirror.
			if one < other and not (one == "mirror" and other == "warning"):
				t.ok(not parts[one].intersects(parts[other]), "%s: %s %s and %s %s" % [where, one, parts[one], other, parts[other]])


class Hold:
	extends RefCounted
	var pitch := 0.0
	var turn := 0.0

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var input := KiteInput.new()
		input.steer = Vector2(turn, clampf((deg_to_rad(pitch) - kite.global_rotation.x) * 4.0, -1.0, 1.0))
		return input


## Goal and speech keep off Tam, her wings and the aim, however she flies. A kite that passes behind the words
## stays in sight.
func test_words_keep_off_the_kite(check: Check) -> void:
	await begin(check)
	var window := t.tree.root.size
	for screen_size: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(1024, 768)]:
		t.tree.root.size = screen_size
		for text_size: float in [1.0, 1.5]:
			Options.put("text_size", text_size)
			Options.apply(t.tree)
			for way: Array in [["level", 0, 0], ["climbing", 60, 0], ["left", 0, -1], ["right", 0, 1], ["diving", -45, 0], ["steep", -65, 0]]:
				await fly_high()
				var me := Game.world.player
				var hold := Hold.new()
				hold.pitch = way[1]
				hold.turn = way[2]
				me.set(&"pilot", hold)
				Game.world.put(me, {"position": [0, 900, 0], "pitch": way[1], "speed": 45})
				Events.goal_changed.emit("[slip] Red pennant, whistle, then slip aside, and wait for the end.")
				Events.line_spoken.emit("barnaby", "Stay beside my wingtip and do not follow straight behind me, or you will feel every beat.")
				await wait(45)
				await wait(1)
				var camera := me.get_viewport().get_camera_3d()
				# Wing tips, mast, Tam from hands to feet, and the aim.
				var points: Array[Vector3] = [UiDisplay.aim_point(me)]
				for at: Vector3 in [Vector3(-3.55, 0.4, 0), Vector3(3.55, 0.4, 0), Vector3(0, 1.5, 0), Vector3(0, 0, -1.3), Vector3(-0.5, -0.6, 0), Vector3(0.5, -0.6, 0), Vector3(0, -1.33, 1.3)]:
					points.append(me.global_transform * at)
				for part: String in ["goal", "talk"]:
					t.ok(display().parts.has(part), "%s: %s shows" % [way[0], part])
					for point: Vector3 in points:
						t.ok(not display().parts.get(part, Rect2()).has_point(camera.unproject_position(point)), "%s, text %s, %s: %s covers %s" % [screen_size, text_size, way[0], part, me.to_local(point)])
	t.tree.root.size = window
	await finish()


## "Open" stands clear of Tam, her wings, the aim and the strokes round him, wherever he flies.
func test_the_word_over_an_open_rival(check: Check) -> void:
	await begin(check)
	var window := t.tree.root.size
	for screen_size: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		t.tree.root.size = screen_size
		for text_size: float in [1.0, 1.5]:
			Options.put("text_size", text_size)
			Options.apply(t.tree)
			for way: Array in [["level", 0, 0], ["climbing", 60, 0], ["left", 0, -1], ["right", 0, 1], ["diving", -45, 0]]:
				await fly_high()
				var me := Game.world.player
				var hold := Hold.new()
				hold.pitch = way[1]
				hold.turn = way[2]
				me.set(&"pilot", hold)
				Game.world.put(me, {"position": [0, 900, 0], "pitch": way[1], "speed": 45})
				var rival := Game.world.add_kite(&"rival", null, {})
				rival.set_physics_process(false)
				await wait(45)
				Events.kite_opened.emit(rival, 60.0)
				for away: Vector3 in [Vector3(0, 0, -90), Vector3(12, 0, -90), Vector3(-6, -4, -60), Vector3(0, 8, -25), Vector3(30, 10, -200)]:
					await _hold_all({rival: away}, 3)
					var where := "%s, text %s, %s, he is at %s" % [screen_size, text_size, way[0], away]
					# All places as they are when the picture is drawn: a moment later a dive has moved them by 14 pixels.
					await display().draw
					var camera := me.get_viewport().get_camera_3d()
					var there := rival.get_global_transform_interpolated().origin
					var at := camera.unproject_position(there)
					var seen := not camera.is_position_behind(there) and Rect2(Vector2.ZERO, display().size).has_point(at)
					var strokes := display()._strokes(camera, there)
					var pose := me.get_global_transform_interpolated()
					var own: Array[Vector2] = [camera.unproject_position(UiDisplay.aim_point(me))]
					for i: int in 9:
						own.append(camera.unproject_position(pose * Vector3(lerpf(-3.55, 3.55, i / 8.0), 0.4, 0)))
					for body: Vector3 in [Vector3(0, 1.5, 0), Vector3(0, 0, 0), Vector3(0, -0.6, 0), Vector3(0, -1.33, 1.3)]:
						own.append(camera.unproject_position(pose * body))
					await t.tree.process_frame
					var word := Rect2()
					for part: String in display().parts:
						if part.begins_with("sky"):
							word = display().parts[part]
					if not seen:
						t.ok(not word.has_area(), "%s: no word for somebody out of the picture" % where)
						continue
					t.ok(word.has_area(), "%s: the word is there" % where)
					t.ok(at.distance_to(at.clamp(word.position, word.end)) > strokes, "%s: %s covers him or his strokes, %s round %s" % [where, word, strokes, at])
					t.ok(word.get_center().distance_to(at) < display().size.y * 0.5, "%s: it stays near him, not at %s" % [where, word])
					for point: Vector2 in own:
						t.ok(not word.has_point(point), "%s: %s covers her kite or the aim at %s" % [where, word, point])
	t.tree.root.size = window
	await finish()


func test_words_thin_out_before_a_kite(check: Check) -> void:
	await begin(check)
	use_own_words()
	await fly_high()
	var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, -100]})
	Events.line_spoken.emit("barnaby", "must")
	await _hold_all({rival: Vector3(0, 0, -100)}, 20)
	var line := display().air_line
	t.near(line.modulate.a, 1.0, 0.01, "words are solid")
	var camera := Game.world.player.get_viewport().get_camera_3d()
	var under := Game.world.player.to_local(camera.project_position(line.get_rect().get_center(), 100.0))
	await _hold_all({rival: under}, 25)
	t.near(line.modulate.a, UiDisplay.THIN, 0.01, "a kite behind them shows through")
	await _hold_all({rival: Vector3(0, 0, -100)}, 25)
	t.near(line.modulate.a, 1.0, 0.01, "and they come back")
	await finish()


class Shaky:
	extends Node3D

	func aim_way() -> Vector3:
		return Vector3.FORWARD.rotated(Vector3.UP, 0.1)


func test_the_aim_ring_follows_the_shake(check: Check) -> void:
	await begin(check)
	for kite: Node3D in [Node3D.new(), Shaky.new()]:
		Game.world.add_child(kite)
		kite.rotation.y = 0.5
		await wait(3)
		var way := kite.global_basis * (Vector3.FORWARD.rotated(Vector3.UP, 0.1) if kite is Shaky else Vector3.FORWARD)
		t.near(UiDisplay.aim_point(kite).distance_to(way * 150.0), 0.0, 0.1, "the ring stands where the bolt goes")
		kite.free()
	await finish()


func test_a_line_that_cuts_in(check: Check) -> void:
	await begin(check)
	var words := WORDS.duplicate()
	words["must_2"] = {"who": "barnaby", "text": "Mind the second rock.", "must": true}
	words["cut"] = {"who": "barnaby", "text": "Half my cloth is gone!", "cuts": true}
	Words.use(words, JSON.parse_string(FileAccess.get_file_as_string(Words.NAMES)))
	await fly_high()
	var line := display().air_line
	for each: String in ["must", "must_2", "plain"]:
		Events.line_spoken.emit("barnaby", each)
	await wait(6)
	t.equal(line._now.get("text"), WORDS["must"]["text"], "a line shows and others wait")
	Events.line_spoken.emit("barnaby", "cut")
	await wait(6)
	t.ok(line.visible and line._now.get("text") == words["cut"]["text"], "it cuts in at once: %s" % line._now)
	await wait(300)
	t.ok(not line.visible, "those it removed do not come back: %s" % line._now)
	var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, 100]})
	Events.line_spoken.emit("barnaby", "must")
	await wait(4)
	Events.attack_warned.emit(rival, Game.world.player)
	await wait(4)
	Events.line_spoken.emit("barnaby", "cut")
	await wait(4)
	t.ok(not line.visible, "under a whistle it waits")
	Events.attack_ended.emit(rival)
	await wait(6)
	t.ok(line.visible and line._now.get("text") == words["cut"]["text"], "then it is the first: %s" % line._now)
	t.ok(line._waiting.is_empty(), "and the only one")
	await finish()
