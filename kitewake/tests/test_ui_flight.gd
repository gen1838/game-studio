extends "res://tests/test_ui_hands.gd"
## What shows in flight: lines from the air, warnings, prompts and the mirror.

## Ticks in which paint has been wiped away for certain: UiStroke.SECONDS, and two.
const GONE := 12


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
	t.ok(line._now.is_empty(), "the whistle takes it away")
	await wait(GONE)
	t.ok(not line.visible, "and its paint with it, at once")
	t.ok(display().mirror.in_danger(), "and hangs out the pennant")
	Events.line_spoken.emit("barnaby", "plain")
	await wait(3)
	Events.attack_ended.emit(rival)
	await wait(4)
	t.ok(line.visible and line._now["text"] == WORDS["must"]["text"], "a line that must be heard comes back: %s" % line._now)
	await wait(300 + GONE)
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


## The still picture at the end of flight 21: nothing but the spoken line, and the next flight is as always.
func test_only_the_spoken_line(check: Check) -> void:
	await begin(check)
	use_own_words()
	await fly_high()
	var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, 100]})
	Game.world.player.set(&"hull", Rules.num("player_kite.hull") * 0.5)
	Events.goal_changed.emit("goal")
	Events.line_spoken.emit("barnaby", "must")
	Events.kite_opened.emit(rival, 60.0)
	await _hold(rival, Vector3(0, 0, -60), 3)
	var ahead := display().parts.keys()
	t.ok(ahead.any(func(part: String) -> bool: return part.begins_with("sky")), "the word over an open rival is there: %s" % [ahead])
	await _hold(rival, Vector3(10, 0, 100), 20)
	var before := display().parts.keys()
	for part: String in ["speed", "kite", "goal", "talk", "mirror"]:
		t.ok(display().parts.has(part), "before, %s is there: %s" % [part, before])
	display().set(&"only_words", true)
	await _hold(rival, Vector3(10, 0, 100), 3)
	t.equal(display().parts.keys(), ["talk"], "only the spoken line has a place")
	await _hold(rival, Vector3(10, 0, 100), GONE)
	t.ok(display().air_line.visible and display().air_line.is_visible_in_tree(), "and it shows")
	for part: Control in [display().numbers, display().wing_sign, display().slip_sign._stroke, display().mirror, display().lesson, display().air_sign, display().sheet]:
		t.ok(not part.is_visible_in_tree(), "%s is away" % part.get_script().get_global_name())
	t.equal(display().prompt.modulate.a, 0.0, "the goal is away")
	Events.goal_changed.emit("[spread] Slow down first")
	await _hold(rival, Vector3(0, 0, -60), 3)
	t.equal(display().parts.keys(), ["talk"], "nothing new comes in: no hint, no word over a rival")
	Game.restart()
	t.ok(not display().only_words, "a new start takes it back")
	await fly_high()
	Events.goal_changed.emit("goal")
	await wait(20)
	t.ok(display().parts.has("speed") and display().parts.has("goal"), "speed and goal are back: %s" % [display().parts.keys()])
	t.ok(display().prompt.modulate.a > 0.0, "and the goal can be read")
	display().only_words = true
	Game.to_harbour()
	t.ok(not display().only_words, "the harbour takes it back too")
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
	var low := line.size.y
	t.ok(line.visible and line._face_room() < 10.0, "no room is kept for a portrait that does not exist")
	line.clear()
	line.say("barnaby", "Mind the goat.")
	await wait(3)
	t.ok(line._face_room() > 60.0 and line.size.y > low + 100.0, "and it is kept for one that does")
	await finish()


## The mirror is as smooth as the main picture at every quality, so that nothing is compiled twice.
func test_the_mirror_is_as_smooth(check: Check) -> void:
	await begin(check)
	await fly_high()
	var mirror := display().mirror
	Options.put("mirror", "picture")
	for quality: String in ["low", "high", "normal"]:
		Options.put("quality", quality)
		Options.apply(t.tree)
		var kite := Game.world.add_kite(&"barnaby", null, {})
		await _hold_all({kite: Vector3(0, 0, 60)}, 20)
		t.ok(mirror.is_out(), "%s: it is out" % quality)
		t.equal(mirror._view.msaa_3d, t.tree.root.msaa_3d, "%s: as smooth as the main picture" % quality)
		Game.world.remove_kite(kite)
		await wait(3)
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
	for screen_size: Vector2i in [Vector2i(1280, 720), Vector2i(1280, 800), Vector2i(1024, 768), Vector2i(2560, 1080)]:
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
			var before := Game.world.runner
			var teacher := Teacher.new()
			Game.world.runner = teacher
			me.set(&"hull", Rules.num("player_kite.hull") * 0.5)
			Events.goal_changed.emit(longest["goal"])
			Events.line_spoken.emit("barnaby", longest["air"])
			for kite: Node3D in [behind, ahead, friend]:
				Events.bell_answered.emit(kite, me.global_transform * places[kite], false)
			await _hold_all(places, 40)
			_nothing_covered(where + ", goal and talk", ["goal", "talk", "mirror", "speed", "kite"])
			Events.goal_changed.emit("[slip] " + Words.text(longest["hint"]))
			await _hold_all(places, 5)
			_nothing_covered(where + ", hint and talk", ["goal", "talk", "mirror"])
			teacher.lesson = {"move": "climb", "goal": "a1_f1_goal_climb", "hint": "a1_f1_hint_climb", "share": 0.4, "gained": 23.0}
			await _hold_all(places, 5)
			_nothing_covered(where + ", a step", ["lesson", "talk", "mirror", "kite"])
			Events.attack_warned.emit(hunter, friend)
			Events.attack_warned.emit(hunter_behind, friend)
			Events.attack_warned.emit(behind, me)
			for kite: Node3D in [behind, ahead, friend]:
				Events.bell_answered.emit(kite, me.global_transform * places[kite], false)
			await _hold_all(places, 40)
			_nothing_covered(where + ", warned", ["mirror", "warning", "speed", "kite"])
			t.ok(not _part("goal") and not _part("talk"), "%s: the red stroke is the only message and names the button itself" % where)
			Events.kite_stalled.emit(me)
			await _hold_all(places, 5)
			_nothing_covered(where + ", warned and slow", ["warning"])
			t.ok(not _part("sign") and not _part("lesson"), "%s: under a whistle there is only the whistle" % where)
			for kite: Node3D in [hunter, hunter_behind, behind]:
				Events.attack_ended.emit(kite)
			await _hold_all(places, 5)
			_nothing_covered(where + ", a step again", ["lesson"])
			t.ok(not _part("goal") and not _part("sign"), "%s: the step comes before the goal and the nose" % where)
			teacher.lesson = {}
			display().air_sign.clear()
			Game.world.flight["order"] = 1
			Events.kite_stalled.emit(me)
			await _hold_all(places, 5)
			_nothing_covered(where + ", slow", ["sign"])
			t.ok(not _part("goal"), "%s: the nose comes before the goal" % where)
			display().air_sign.clear()
			display().air_sign._air = "sink"
			display().air_sign._air_since = Game.seconds() + 60.0
			Events.goal_changed.emit("[slip] " + Words.text(longest["hint"]))
			await _hold_all(places, 5)
			_nothing_covered(where + ", sinking air", ["sign", "goal", "mirror"])
			Events.kite_fell.emit(me, "test")
			await _hold_all(places, 5)
			_nothing_covered(where + ", fallen", ["banner"])
			Game.world.runner = before
			teacher.free()
	t.tree.root.size = window
	await finish()


## A flight's runner with a step of the warm-up.
class Teacher:
	extends Node
	var lesson := {}
	var way := Vector3.INF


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
			if one < other:
				t.ok(not parts[one].intersects(parts[other]), "%s: %s %s and %s %s" % [where, one, parts[one], other, parts[other]])


class Hold:
	extends RefCounted
	var pitch := 0.0
	var turn := 0.0
	var spread := 0.0

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var input := KiteInput.new()
		input.steer = Vector2(turn, clampf((deg_to_rad(pitch) - kite.global_rotation.x) * 4.0, -1.0, 1.0))
		input.spread = spread
		return input


## Goal and speech keep off Tam, her wings and the aim, however she flies. A kite that passes behind the words
## stays in sight.
func test_words_keep_off_the_kite(check: Check) -> void:
	await begin(check)
	var wing := UiDisplay.kite_size()
	var window := t.tree.root.size
	for screen_size: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(1024, 768)]:
		t.tree.root.size = screen_size
		for text_size: float in [1.0, 1.5]:
			Options.put("text_size", text_size)
			Options.apply(t.tree)
			for way: Array in [["level", 0, 0], ["climbing", 60, 0], ["left", 0, -1], ["right", 0, 1], ["diving", -45, 0], ["steep", -65, 0], ["open", 0, 0, 1], ["open, diving", -45, 0, 1]]:
				await fly_high()
				var me := Game.world.player
				var hold := Hold.new()
				hold.pitch = way[1]
				hold.turn = way[2]
				hold.spread = 1.0 if way.size() > 3 else 0.0
				me.set(&"pilot", hold)
				Game.world.put(me, {"position": [0, 900, 0], "pitch": way[1], "speed": 45})
				Events.goal_changed.emit("[slip] Red pennant, whistle, then slip aside, and wait for the end.")
				var before := Game.world.runner
				var teacher := Teacher.new()
				teacher.lesson = {"move": "circle", "goal": "a1_f1_goal_seeds", "hint": "a1_f1_hint_seeds", "share": 0.4}
				Game.world.runner = teacher
				Events.line_spoken.emit("barnaby", "Stay beside my wingtip and do not follow straight behind me, or you will feel every beat.")
				await wait(45)
				await wait(1)
				var camera := me.get_viewport().get_camera_3d()
				# Wing tips, mast, Tam from hands to feet, and the aim.
				var points := func() -> Array[Vector3]:
					var found: Array[Vector3] = [UiDisplay.aim_point(me)]
					for at: Vector3 in [Vector3(-3.55, 0.4, 0) * wing, Vector3(3.55, 0.4, 0) * wing, Vector3(0, 1.5, 0) * wing, Vector3(0, 0, -1.3) * wing, Vector3(-0.5, -0.6, 0), Vector3(0.5, -0.6, 0), Vector3(0, -0.5, 0.8), Vector3(-0.35, -0.6 - 0.58 * hold.spread, 1.55), Vector3(0.35, -0.6 - 0.58 * hold.spread, 1.55)]:
						found.append(me.global_transform * at)
					return found
				for part: String in ["lesson", "talk"]:
					t.ok(display().parts.has(part), "%s: %s shows" % [way[0], part])
					for point: Vector3 in points.call():
						t.ok(not display().parts.get(part, Rect2()).has_point(camera.unproject_position(point)), "%s, text %s, %s: %s covers %s" % [screen_size, text_size, way[0], part, [me.to_local(point), camera.unproject_position(point), display().parts.get(part)]])
				Game.world.runner = before
				teacher.free()
				await wait(3)
				t.ok(display().parts.has("goal"), "%s: goal shows" % way[0])
				for point: Vector3 in points.call():
					t.ok(not display().parts.get("goal", Rect2()).has_point(camera.unproject_position(point)), "%s, text %s, %s: goal covers %s" % [screen_size, text_size, way[0], me.to_local(point)])
				display().air_sign._ease_since = Game.seconds()
				display().air_sign._ease_until = Game.seconds() + 5.0
				await wait(3)
				var box: Rect2 = display().parts.get("sign", Rect2())
				t.ok(box.has_area(), "%s: the sentence about the nose shows" % way[0])
				for line: String in display().air_sign.lines() + PackedStringArray([UiText.of("turn_less")]):
					t.ok(UiAirSign.hand().get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, UiLook.size(UiAirSign.HIGH)).x + display().air_sign._icon() + 12.0 < box.size.x - display().edge(), "text %s: %s fits its sign" % [text_size, line])
				for point: Vector3 in points.call():
					t.ok(not box.has_point(camera.unproject_position(point)), "%s, text %s, %s: the sentence covers %s" % [screen_size, text_size, way[0], me.to_local(point)])
	t.tree.root.size = window
	await finish()


## "Open" stands clear of Tam, her wings, the aim and the strokes round him, wherever he flies.
func test_the_word_over_an_open_rival(check: Check) -> void:
	await begin(check)
	var wing := UiDisplay.kite_size()
	var window := t.tree.root.size
	for screen_size: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		t.tree.root.size = screen_size
		for text_size: float in [1.0, 1.5]:
			Options.put("text_size", text_size)
			Options.apply(t.tree)
			for way: Array in [["level", 0, 0], ["climbing", 60, 0], ["left", 0, -1], ["right", 0, 1], ["diving", -45, 0], ["open", 0, 0, 1], ["open, diving", -45, 0, 1]]:
				await fly_high()
				var me := Game.world.player
				var hold := Hold.new()
				hold.pitch = way[1]
				hold.turn = way[2]
				hold.spread = 1.0 if way.size() > 3 else 0.0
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
						own.append(camera.unproject_position(pose * (Vector3(lerpf(-3.55, 3.55, i / 8.0), 0.4, 0) * wing)))
					for body: Vector3 in [Vector3(0, 1.5, 0) * wing, Vector3(0, 0, 0), Vector3(-0.5, -0.6, 0), Vector3(0.5, -0.6, 0), Vector3(0, -0.5, 0.8), Vector3(-0.35, -0.6 - 0.58 * hold.spread, 1.55), Vector3(0.35, -0.6 - 0.58 * hold.spread, 1.55)]:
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
	var covered := 0
	# He crosses the words from the right in half a second: they are thin before he is there.
	for i: int in 30:
		var crossing := Game.world.player.get_viewport().get_camera_3d()
		var way := line.get_rect().get_center() + Vector2(lerpf(500.0, 0.0, i / 29.0), 0.0)
		await _hold_all({rival: Game.world.player.to_local(crossing.project_position(way, 100.0))}, 1)
		covered += int(line.get_rect().has_point(crossing.unproject_position(rival.global_position)) and line.modulate.a > 0.5)
	t.equal(covered, 0, "a quick kite is never behind solid words")
	await _hold_all({rival: Vector3(0, 0, -100)}, 25)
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
	await wait(300 + GONE)
	t.ok(not line.visible, "those it removed do not come back: %s" % line._now)
	var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, 100]})
	Events.line_spoken.emit("barnaby", "must")
	await wait(4)
	Events.attack_warned.emit(rival, Game.world.player)
	await wait(4)
	Events.line_spoken.emit("barnaby", "cut")
	await wait(4)
	t.ok(line._now.is_empty(), "under a whistle it waits")
	await wait(GONE)
	t.ok(not line.visible, "and nothing is left on the screen")
	Events.attack_ended.emit(rival)
	await wait(6)
	t.ok(line.visible and line._now.get("text") == words["cut"]["text"], "then it is the first: %s" % line._now)
	t.ok(line._waiting.is_empty(), "and the only one")
	await finish()


class Friend:
	extends RefCounted
	var friend := true

	func think(_kite: Node3D, _delta: float) -> KiteInput:
		return KiteInput.new()


func _part(start: String) -> bool:
	return display().parts.keys().any(func(part: String) -> bool: return part.begins_with(start))


## A friend who aims for you is no danger: a disc of her own, no pennant. An attack on you is still the only message.
func test_a_friend_who_aims(check: Check) -> void:
	await begin(check)
	Options.put("sound_signs", true)
	await fly_high()
	var me := Game.world.player
	var mirror := display().mirror
	var friend := Game.world.add_kite(&"vesna", Friend.new(), {})
	var raider := Game.world.add_kite(&"raider", null, {})
	var jory := Game.world.add_kite(&"jory", null, {})
	for side: float in [-1.0, 1.0]:
		var where := "ahead" if side < 0.0 else "behind"
		var places := {friend: Vector3(25, 10, 100 * side), raider: Vector3(-15, 5, 120 * side), jory: Vector3(60, 0, 150 * side)}
		await _hold_all(places, 5)
		Events.attack_warned.emit(friend, raider)
		await _hold_all(places, 5)
		t.ok(mirror.others.is_empty() and not mirror.in_danger(), "%s: she is no attacker" % where)
		t.equal(mirror.helpers.get(friend, ""), "Vesna is helping", "%s: her words" % where)
		t.ok(_part("helper") if side < 0.0 else mirror.is_out() and mirror.parts.has("name 2"), "%s: her mark, in %s and %s" % [where, display().parts.keys(), mirror.parts.keys()])
		t.ok(not _part("pennant") and not _part("warning"), "%s: no pennant" % where)

		Events.attack_warned.emit(raider, jory)
		await _hold_all(places, 5)
		t.equal([mirror.others.keys(), mirror.helpers.keys()], [[raider], [friend]], "%s: a raider at Jory keeps his own mark" % where)
		Events.attack_ended.emit(raider)

		Events.attack_warned.emit(raider, me)
		await _hold_all(places, 5)
		t.ok(mirror.in_danger() and _part("warning"), "%s: the attack on you shows" % where)
		t.ok(not _part("sky") and not _part("name"), "%s: and no words beside it, only %s" % [where, display().parts.keys()])
		for one: String in display().parts:
			for other: String in display().parts:
				if one < other:
					t.ok(not display().parts[one].intersects(display().parts[other]), "%s: %s and %s" % [where, one, other])
		Events.attack_ended.emit(friend)
		await _hold_all(places, 3)
		t.ok(mirror.in_danger() and mirror.helpers.is_empty(), "%s: her end does not end his attack" % where)
		Events.attack_ended.emit(raider)
		await _hold_all(places, 3)
		t.ok(not mirror.in_danger(), "%s: all over" % where)
	Options.put("sound_signs", false)
	Events.attack_warned.emit(friend, raider)
	t.ok(mirror.helpers.is_empty() and not mirror.in_danger(), "without sound signs there is nothing")
	Events.attack_ended.emit(friend)
	await finish()


## Every hint, goal and line of the air, at every size of text, with keys and with a gamepad: no word is wider
## than its place, the box is as tall as its words, it stays short, and it leaves no room for a cut letter.
func test_every_word_fits(check: Check) -> void:
	await begin(check)
	await fly_high()
	var shown := display()
	var window := t.tree.root.size
	var tallest := {"words": "", "lines": 0}
	var keys := Words.keys().filter(func(key: String) -> bool: return Words.line(key).get("where", "") in ["hint", "goal", "air"])
	t.ok(keys.size() > 100, "%d lines" % keys.size())
	for screen_size: Vector2i in [Vector2i(1280, 720), Vector2i(1280, 800), Vector2i(1024, 768), Vector2i(2560, 1080)]:
		t.tree.root.size = screen_size
		for text_size: float in [1.0, 1.25, 1.5]:
			Options.put("text_size", text_size)
			Options.apply(t.tree)
			await wait(2)
			var air_room := shown.size.x * 0.5 - shown.edge() - UiDisplay.MIDDLE
			var goal_room := clampf(shown.size.x * 0.5 - shown.size.y * UiDisplay.WING - shown.edge(), UiDisplay.GOAL_LEAST, UiDisplay.GOAL_MOST)
			for key: String in keys:
				var text := Words.text(key)
				var where := "%s, text %s, %s" % [screen_size, text_size, key]
				if Words.line(key)["where"] == "air":
					var line := shown.air_line
					line.clear()
					line.say("barnaby", key)
					line.place(Vector2.ZERO, air_room, shown.size.y * 0.6)
					_fits(where, line._now["text"], line._words.x + 2.0, line.size.y - line._bust.y - line._name_tall() - 13.0, UiAirLine._high(), 6, UiStroke.font(true))
					t.ok(line._start + line._words.x <= line._stroke.box.position.x + line._stroke.box.size.x * UiStroke.CLOSED, "%s: the words end on closed paint" % where)
					continue
				var prompt := shown.prompt
				for button: String in [""] if Words.line(key)["where"] == "goal" else ["", "[slip] ", "[spread] ", "[steer] ", "[fire] ", "[bell] ", "[line] "]:
					for pad: bool in [false, true]:
						UiDevice.pad = pad
						prompt.show_line(button + text, &"")
						prompt._glyph.refresh()
						prompt.place(Vector2(shown.edge(), 0.0), goal_room, 1.0 / 60.0)
						_fits(where + " " + button, prompt.words, prompt._words_wide, prompt.size.y - prompt._words_at.y, UiLook.size(UiPrompt.HIGH), 5, UiStroke.font())
						t.ok(prompt.size.x <= shown.edge() + goal_room + 11.0, "%s: %.0f wide" % [where, prompt.size.x])
						t.ok(prompt._words_at.x + prompt._words_wide <= prompt.size.x, "%s: the words end in the box" % where)
	UiDevice.pad = false
	t.tree.root.size = window
	await finish()


## `lines`: more than so many are a tower and no hint.
func _fits(where: String, text: String, wide: float, tall: float, high: int, lines: int, font: Font) -> void:
	for word: String in text.split(" "):
		var needs := font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, high).x
		t.ok(needs <= wide, "%s: \"%s\" needs %.0f and has %.0f" % [where, word, needs, wide])
	var whole := TextParagraph.new()
	whole.width = wide
	whole.add_string(text, font, high)
	t.ok(whole.get_size().y <= tall, "%s: %.0f tall in %.0f" % [where, whole.get_size().y, tall])
	t.ok(whole.get_line_count() <= lines, "%s: %d lines" % [where, whole.get_line_count()])


## A picture of a button alone does not say what it does.
func test_a_button_has_words(check: Check) -> void:
	await begin(check)
	await fly_high()
	var prompt := display().prompt
	for action: StringName in [&"fire", &"slip", &"spread", &"steer", &"bell", &"line"]:
		Events.goal_changed.emit("[%s]" % action)
		await wait(2)
		t.ok(prompt.visible and prompt.action == action and prompt.words.length() > 3, "%s says \"%s\"" % [action, prompt.words])
	await finish()


## Before the story has a crossbow or a line, nothing speaks of them, also after a bump.
func test_no_shots_without_a_crossbow(check: Check) -> void:
	await begin(check)
	for flight: String in ["the_letter", "pascos_stairs"]:
		Game.start_flight(flight, 1)
		await wait(3)
		Game.world.player.call(&"lose_hull", 10.0, "test")
		await wait(3)
		var calm := display().numbers.size
		# A flight may hand out the crossbow on the way, as flight 3 does with the first whistle.
		for armed: bool in [false, true]:
			if armed:
				Game.world.flight["crossbow"] = true
			await wait(3)
			var where := "%s, crossbow %s" % [flight, armed]
			t.ok(display().parts.has("kite"), "%s: the damage shows" % where)
			t.equal(display().numbers.size.x > calm.x + 60.0 or display().numbers.size.y > calm.y + 30.0, armed, "%s: room for the bolts" % where)
			Game.pause()
			await wait(3)
			var said: Array = top().find_children("*", "Label", true, false).map(func(each: Label) -> String: return each.text)
			t.equal("Shoot" in said, armed, "%s: Shoot in the pause menu, of %s" % [where, said])
			t.ok(not "Throw the line" in said, "%s: nothing here to hook" % where)
			Game.resume()
		Game.world.flight.erase("crossbow")
	await finish()


## R lies beside E and D. In flight a tap does nothing, holding it fills a ring, and letting go early leaves no trace.
func test_start_again_is_held(check: Check) -> void:
	await begin(check)
	for hands: Array in [["key", InputEventKey.new()], ["gamepad", InputEventJoypadButton.new()]]:
		var press: InputEvent = hands[1]
		if press is InputEventKey:
			press.physical_keycode = KEY_R
			press.keycode = KEY_R
		else:
			press.button_index = JOY_BUTTON_BACK
		await fly_high()
		var starts := [0]
		var count := func(_flight: String, _seed: int) -> void: starts[0] += 1
		Events.flight_started.connect(count)
		var hold := func(down: bool) -> void:
			var event := press.duplicate() as InputEvent
			event.set(&"pressed", down)
			await send(event)
		var me := Game.world.player
		await hold.call(true)
		await wait(1)
		t.ok(display().parts.has("again"), "%s: the ring shows at once" % hands[0])
		await wait(15)
		for one: String in display().parts:
			t.ok(one == "again" or not display().parts[one].intersects(display().parts["again"]), "%s: the ring covers %s" % [hands[0], one])
		var tick := Game.tick
		await wait(5)
		t.ok(Game.tick > tick, "%s: the game goes on" % hands[0])
		await hold.call(false)
		await wait(1)
		t.ok(not display().parts.has("again") and Game.world.player == me and starts[0] == 0, "%s: let go early, nothing" % hands[0])
		await hold.call(true)
		await wait(80)
		t.equal(starts[0], 1, "%s: held, one restart and no second" % hands[0])
		await hold.call(false)
		Events.kite_fell.emit(Game.world.player, "check")
		await wait(3)
		t.equal(Game.phase, Game.DOWN, "%s: fallen" % hands[0])
		await hold.call(true)
		t.equal([starts[0], Game.phase], [2, Game.FLYING], "%s: after a fall one press is enough" % hands[0])
		await wait(80)
		t.equal(starts[0], 2, "%s: and holding on is no second" % hands[0])
		await hold.call(false)
		Events.flight_started.disconnect(count)
	await finish()


class Astray:
	extends Node
	var way := Vector3.INF


## Who goes astray sees where to turn: an arrow on that side, a mark over the place once it is in view.
func test_the_way_back(check: Check) -> void:
	await begin(check)
	await fly_high()
	var me := Game.world.player
	var before := Game.world.runner
	var guide := Astray.new()
	Game.world.runner = guide
	await wait(3)
	t.ok(not display().parts.has("way"), "all is well: nothing")
	var middle := display().size * 0.5
	for each: Array in [["left behind", Vector3(-300, 0, 400), -1], ["right behind", Vector3(300, 0, 400), 1], ["left", Vector3(-600, 0, -100), -1], ["right", Vector3(600, 0, -100), 1]]:
		guide.way = me.global_transform * each[1]
		await wait(3)
		var box: Rect2 = display().parts.get("way", Rect2())
		t.ok(box.has_area() and signf(box.get_center().x - middle.x) == each[2] and absf(box.get_center().x - middle.x) > middle.x * 0.7, "%s: the arrow is at %s" % [each[0], box])
	var sides := {}
	for i: int in 10:
		guide.way = me.global_transform * Vector3(0.5 if i % 2 else -0.5, 0, 500)
		await wait(2)
		sides[signf(display().parts["way"].get_center().x - middle.x)] = true
	t.equal(sides.size(), 1, "straight behind it does not jump from side to side")
	guide.way = me.global_transform * Vector3(60, 40, -400)
	await wait(3)
	var camera := me.get_viewport().get_camera_3d()
	t.ok(display().parts["way"].get_center().distance_to(camera.unproject_position(guide.way)) < 90.0, "in view the mark stands over it")
	Events.goal_changed.emit("[slip] Red pennant, whistle, then slip aside.")
	guide.way = me.global_transform * Vector3(-300, -300, 400)
	await wait(4)
	for one: String in display().parts:
		t.ok(one == "way" or not display().parts[one].intersects(display().parts["way"]), "it does not cover %s" % one)
	Game.world.runner = before
	guide.free()
	await finish()


## "Got you. Again?" is said in the tick of the fall, while his attack still runs.
func test_words_after_a_fall(check: Check) -> void:
	await begin(check)
	use_own_words()
	for each: Array in [["bolt", "Kite down"], ["cloud_sea", "Lost in the white"]]:
		await fly_high()
		var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, 80]})
		Events.attack_warned.emit(rival, Game.world.player)
		await wait(3)
		Events.kite_fell.emit(Game.world.player, each[0])
		Events.line_spoken.emit("barnaby", "plain")
		await wait(4)
		await wait(1)
		t.equal(Game.phase, Game.DOWN, "%s: fallen" % each[0])
		t.ok(display().air_line.visible and display().parts.has("banner") and not display().parts["banner"].intersects(display().parts["talk"]), "%s: his words stand beside the banner: %s, %s" % [each[0], display().air_line.visible, display().parts])
		t.equal(display()._down_words(), each[1], "%s: the banner" % each[0])
		await wait(80)
		t.ok(display().air_line.visible, "%s: long enough to read" % each[0])
		await wait(80)
		t.equal(Game.phase, Game.FLYING, "%s: and on" % each[0])
	await finish()


## The steps of the warm-up: large, for the device in use, and they stay until they are done.
func test_the_three_steps(check: Check) -> void:
	await begin(check)
	await fly_high()
	var before := Game.world.runner
	var teacher := Teacher.new()
	Game.world.runner = teacher
	var card := display().lesson
	await wait(3)
	t.ok(not card.visible, "no step, no card")
	Events.goal_changed.emit("a1_f1_goal_dive")
	teacher.lesson = {"move": "dive", "goal": "a1_f1_goal_dive", "hint": "a1_f1_hint_dive", "share": 0.0}
	await wait(3)
	t.ok(card.visible and not display().parts.has("goal"), "the step shows, and its goal not twice")
	teacher.lesson["share"] = 0.7
	await wait(40)
	teacher.lesson["share"] = 0.0
	Game.world.put(Game.world.player, {"position": [0, Game.world.sea_level + 280, 0]})
	await wait(3)
	t.ok(card.visible and card._share == 0.0, "put back at the start of the step: the bar is empty at once")
	t.ok(not display().parts.has("banner"), "and no banner, because it was no fall")
	await wait(600)
	t.ok(card.visible, "it stays, however long that takes")
	teacher.lesson["share"] = 0.5
	await wait(40)
	t.near(card._share, 0.5, 0.01, "the bar follows")
	t.ok(not card.is_done(), "half is not done")
	teacher.lesson["share"] = 1.0
	await wait(3)
	t.ok(card.visible and card.is_done(), "done says so")
	var tall := card.size.y
	teacher.lesson = {"move": "climb", "goal": "a1_f1_goal_climb", "hint": "a1_f1_hint_climb", "share": 0.0, "gained": 0.0}
	await wait(2)
	t.ok(card._share < 0.1 and card.size.y >= tall, "the next one begins empty")
	teacher.lesson = {}
	await wait(3)
	t.ok(not card.visible, "and after the last it goes")

	for round: bool in [false, true]:
		t.equal(UiLesson.way("dive", round), Vector2.UP if round else Vector2.DOWN, "dive, turned round %s" % round)
		t.equal(UiLesson.way("climb", round), Vector2.DOWN if round else Vector2.UP, "climb, turned round %s" % round)
	t.equal(UiLesson.way("circle", true), Vector2.LEFT, "a circle is the same for both")
	await stick(JOY_AXIS_RIGHT_Y, 0.9)
	t.equal(UiLesson.device(), "stick", "gamepad")
	await stick(JOY_AXIS_RIGHT_Y, 0.0)
	await key(KEY_F9)
	var pilot: Variant = Game.world.player.get(&"pilot")
	if pilot is Object and &"device" in pilot:
		pilot.set(&"device", &"mouse")
		t.equal(UiLesson.device(), "mouse", "mouse")
		pilot.set(&"device", &"keys")
		t.equal(UiLesson.device(), "keys", "arrow keys")
	Game.world.runner = before
	teacher.free()
	await finish()


## What a kite and its model say, put there by hand.
class Slow:
	extends Node3D
	var speed := 34.0
	var velocity := Vector3.ZERO
	var model := FlightModel.new()

	func flags() -> Array[String]:
		return []


## The true flight model, tick by tick: what the hand does, and what is said about it.
func test_the_steady_climb_is_no_fault(check: Check) -> void:
	await begin(check)
	await fly_high()
	var me := Game.world.player
	var kite := Slow.new()
	Game.world.add_child(kite)
	Game.world.player = kite
	var signs := display().air_sign
	# Name, speed and nose at the start, seconds, the hand at each second, a slip up every tick from then on, what is said.
	for each: Array in [
			["up held from level flight", 34.0, 0.0, 60.0, func(_at: float) -> Vector2: return Vector2(0, 1), false, []],
			["up held out of a dive", 52.0, -0.6, 60.0, func(_at: float) -> Vector2: return Vector2(0, 1), false, []],
			["up held half", 34.0, 0.0, 60.0, func(_at: float) -> Vector2: return Vector2(0, 0.5), false, []],
			["a half turn with up held", 34.0, 0.0, 60.0, func(_at: float) -> Vector2: return Vector2(0.5, 1), false, []],
			["a slow descent, then up", 20.0, -0.15, 30.0, func(at: float) -> Vector2: return Vector2(0, 0) if at < 4.0 else Vector2(0, 1), false, []],
			["a full turn with up held", 34.0, 0.0, 60.0, func(_at: float) -> Vector2: return Vector2(1, 1), false, ["turn"]],
			["slips up while slow", 20.0, 0.1, 20.0, func(_at: float) -> Vector2: return Vector2(0, 1), true, ["ease"]]]:
		signs.clear()
		Game.world.flight["order"] = 1
		kite.model = FlightModel.new(Vector3(0, 900, 0), 0.0, each[2], each[1])
		var said: Array[String] = []
		var stalled := false
		var late := 0.0
		for i: int in int(each[3] * 60.0):
			var input := KiteInput.new()
			input.steer = each[4].call(i / 60.0)
			if each[5]:
				input.slip = Vector2(0, 1)
			kite.model.step(input, Air.new(), 1.0 / 60.0)
			kite.speed = kite.model.speed
			kite.velocity = kite.model.velocity
			kite.global_transform = Transform3D(kite.model.basis, Vector3(0, 900, 0))
			if FlightModel.STALLED in kite.model.happened:
				Events.kite_stalled.emit(kite)
				if not stalled:
					stalled = true
					signs.place(Vector2.ZERO, false, 1.0 / 60.0)
					t.equal(signs.what, "ease", "%s: said at once in the stall" % each[0])
			await t.ticks(1)
			signs.place(Vector2.ZERO, false, 1.0 / 60.0)
			if signs.what != "" and not signs.what in said:
				said.append(signs.what)
				late = i / 60.0
		t.equal(said, each[6], "%s: at %.1f s, ends with %.1f m/s, climbs %.1f" % [each[0], late, kite.model.speed, kite.model.velocity.y])
		t.equal(stalled, each[5], "%s: stall" % each[0])
	# The same through the player's own pilot, with each device held or pushed up for 60 s.
	for device: String in ["mouse", "keys", "gamepad"]:
		signs.clear()
		var pilot := PlayerPilot.new()
		pilot.device = PlayerPilot.KEYS if device == "keys" else PlayerPilot.STICK
		kite.model = FlightModel.new(Vector3(0, 900, 0), 0.0, 0.0, 34.0)
		var said := ""
		for i: int in 60 * 60:
			var input := KiteInput.new()
			var mouse := device == "mouse"
			input.steer = pilot.steer(Vector2.ZERO if mouse else Vector2(0, 1), Vector2(0, -12) if mouse else Vector2.ZERO, kite.model, 1.0 / 60.0)
			kite.model.step(input, Air.new(), 1.0 / 60.0)
			kite.speed = kite.model.speed
			kite.velocity = kite.model.velocity
			kite.global_transform = Transform3D(kite.model.basis, Vector3(0, 900, 0))
			await t.ticks(1)
			signs.place(Vector2.ZERO, false, 1.0 / 60.0)
			said += signs.what
		t.equal(said, "", "%s, 60 s of up: nothing is said" % device)
		t.near(kite.model.velocity.y, 2.9, 0.3, "%s: it is the steady climb" % device)
		pilot.free()
	Game.world.player = me
	kite.free()
	await finish()


## The speed display warns while speed is being lost with the nose up, more the slower she is, and rests in the steady
## climb. The sentence comes only to one who pulls up and loses height all the same, in the first three flights.
func test_speed_running_out(check: Check) -> void:
	await begin(check)
	await fly_high()
	var me := Game.world.player
	var before := Game.world.runner
	var teacher := Teacher.new()
	var kite := Slow.new()
	Game.world.add_child(kite)
	kite.global_position = Vector3(0, 900, 0)
	Game.world.player = kite
	Game.world.runner = teacher
	var signs := display().air_sign
	var fly := func(nose: float, from: float, to: float, ticks: int, hand: Vector2, climbs: float) -> void:
		kite.rotation.x = nose
		kite.model.steer = hand
		kite.velocity.y = climbs
		for i: int in ticks:
			kite.speed = lerpf(from, to, (i + 1.0) / ticks)
			await t.ticks(1)
		await t.tree.process_frame
	var up := Vector2(0.0, 1.0)
	Game.world.flight["order"] = 1
	await fly.call(0.3, 34.0, 27.0, 60, up, 8.0)
	t.near(signs.slowing, 0.0, 0.01, "above 26 m/s nothing")
	await fly.call(0.3, 27.0, 24.5, 30, up, 7.0)
	var weak := signs.slowing
	await fly.call(0.3, 24.5, 21.5, 30, up, 5.0)
	t.ok(weak > 0.2 and signs.slowing > weak + 0.2, "it grows: %s, then %s" % [weak, signs.slowing])
	await fly.call(0.15, 20.0, 20.0, 200, up, 2.9)
	t.near(signs.slowing, 0.0, 0.01, "in the steady climb it rests")
	t.equal(signs.what, "", "and nothing is said")
	await fly.call(-0.3, 26.0, 21.0, 40, Vector2.ZERO, -6.0)
	t.near(signs.slowing, 0.0, 0.01, "nose down: nothing")
	await fly.call(-0.1, 21.0, 21.0, 100, Vector2.ZERO, -3.0)
	t.equal(signs.what, "", "who does not pull up needs no sentence")
	await fly.call(-0.1, 18.0, 18.0, 40, up, -3.0)
	t.equal(signs.what, "", "a moment of it is no fault")
	await fly.call(-0.1, 18.0, 18.0, 50, up, -3.0)
	t.equal(signs.what, "ease", "he pulls up and loses height: why")
	t.equal(signs.lines().size(), 2, "a sentence on each line")
	await fly.call(0.15, 20.0, 20.0, 40, up, 2.9)
	t.equal(signs.what, "ease", "it can be read")
	await fly.call(0.15, 20.0, 20.0, 60, up, 2.9)
	t.equal(signs.what, "", "he climbs again: it goes")
	await fly.call(-0.1, 18.0, 18.0, 120, up, -3.0)
	t.equal(signs.what, "", "not again within 20 s")
	signs.clear()
	await fly.call(-0.1, 18.0, 18.0, 90, Vector2(0.8, 0.9), -3.0)
	t.equal(signs.what, "turn", "in a hard turn the turn is the reason")
	t.equal(signs.lines()[0], UiText.of("turn_less"), "its words")
	teacher.lesson = {"move": "climb", "goal": "a1_f1_goal_climb", "hint": "a1_f1_hint_climb", "share": 0.4, "gained": 23.0}
	await fly.call(-0.1, 18.0, 18.0, 3, up, -3.0)
	t.equal(signs.what, "", "a lesson's card comes: the sentence goes at once")
	signs.clear()
	Events.kite_stalled.emit(kite)
	await fly.call(-0.1, 14.0, 14.0, 90, up, -3.0)
	t.equal(signs.what, "", "and none comes while it stands")
	teacher.lesson = {}
	await fly.call(0.0, 34.0, 34.0, 20, Vector2.ZERO, 0.0)
	Events.kite_stalled.emit(kite)
	await fly.call(0.0, 14.0, 14.0, 3, Vector2.ZERO, -1.0)
	t.equal(signs.what, "ease", "a stall: at once")
	signs.clear()
	Game.world.flight["order"] = 4
	Events.kite_stalled.emit(kite)
	await fly.call(-0.1, 18.0, 18.0, 90, up, -3.0)
	t.equal(signs.what, "", "from flight 4 on he knows")
	Game.world.runner = before
	teacher.free()
	for each: Array in [[10.0, 1.0], [-10.0, -1.0]]:
		kite.velocity.y = each[0]
		await wait(60)
		t.near(signs.climbing, each[0], 0.5, "height won or lost: %s" % each[0])
	Game.world.player = me
	kite.free()
	await finish()


class Wind:
	extends Node
	var lift := 0.0

	func sample_air(_at: Vector3, out: Air) -> void:
		out.lift = lift


## Moving air is named in every flight, never in red, and a whistle comes first.
func test_moving_air_has_a_sign(check: Check) -> void:
	await begin(check)
	await fly_high()
	var before := Air.source
	var wind := Wind.new()
	Air.source = wind
	Game.world.flight["order"] = 9
	var signs := display().air_sign
	for each: Array in [[-1.9, "", ""], [-6.0, "sink", "sinking_air"], [0.0, "", ""], [8.0, "rise", "rising_air"]]:
		wind.lift = each[0]
		await wait(80)
		t.equal(signs.what, each[1], "lift %s" % each[0])
		if each[1] != "":
			t.equal(signs.lines()[0], UiText.of(each[2]), "its word")
	await wait(260)
	t.ok(signs.visible and signs.lines().is_empty(), "after a while in rising air the arrow is enough")
	wind.lift = -6.0
	await wait(400)
	t.equal(signs.lines().size(), 1, "sinking air keeps its word")
	var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, 100]})
	Events.attack_warned.emit(rival, Game.world.player)
	await wait(3)
	t.ok(not signs.visible, "the whistle comes first")
	Events.attack_ended.emit(rival)
	await wait(3)
	t.ok(signs.visible, "then it is back")
	Air.source = before
	wind.free()
	await finish()


## Portraits are ready when the flight begins: loading one in the air stops the picture.
func test_heads_are_ready_before_the_flight(check: Check) -> void:
	await begin(check)
	UiFaces.forget()
	var faces := UiFaces.new()
	Game.start_flight("the_letter", 1)
	var whom := UiAirLine.speakers()
	for who: String in ["tam", "barnaby", "pasco", "jory"]:
		t.ok(who in whom, "%s speaks in flight 1" % who)
	var ready := UiFaces._heads.size()
	t.equal(ready, whom.filter(func(who: String) -> bool: return faces.has(who)).size(), "a head for each of %s" % [whom])
	await wait(3)
	for who: String in whom:
		display().air_line.clear()
		display().air_line.say(who, "Ready.")
		await wait(3)
	t.equal(UiFaces._heads.size(), ready, "and none is made later")
	t.equal(UiFaces._pictures.size(), 0, "nor is a large portrait loaded in flight: %s" % [UiFaces._pictures.keys()])
	await finish()


## The name at a bell keeps off Tam and her wings, wherever it rings.
func test_the_name_at_a_bell_keeps_off_the_kite(check: Check) -> void:
	await begin(check)
	Options.put("sound_signs", true)
	await fly_high()
	var me := Game.world.player
	var rival := Game.world.add_kite(&"barnaby", null, {})
	rival.set_physics_process(false)
	for away: Vector3 in [Vector3(0, -1, -30), Vector3(1.5, 0.5, -60), Vector3(-2, -2, -40), Vector3(0, -20, -90), Vector3(3, 1, -20)]:
		await _hold_all({rival: away}, 2)
		display()._rings.clear()
		Events.bell_rung.emit(rival, rival.global_position)
		await _hold_all({rival: away}, 25)
		await display().draw
		var own := display()._own.duplicate()
		await t.tree.process_frame
		var word := Rect2()
		for part: String in display().parts:
			if part.begins_with("sky"):
				word = display().parts[part]
		t.ok(word.has_area(), "%s: his name shows" % away)
		for box: Rect2 in own:
			t.ok(not word.intersects(box), "%s: %s covers her at %s" % [away, word, box])
	await finish()


## The numbers and the hurt wing have no other place, so they thin out while Tam or anybody else is behind one, and only then.
func test_the_numbers_thin_out(check: Check) -> void:
	await begin(check)
	Options.put("text_size", 1.5)
	Options.apply(t.tree)
	await fly_high()
	var me := Game.world.player
	Game.world.flight["crossbow"] = true
	me.set(&"hull", Rules.num("player_kite.hull") * 0.5)
	var plates: Array[Control] = [display().numbers, display().wing_sign]
	var rival := Game.world.add_kite(&"barnaby", null, {})
	rival.set_physics_process(false)
	await _hold_all({rival: Vector3(0, 5, -80)}, 40)
	t.equal([plates[0].modulate.a, plates[1].modulate.a], [1.0, 1.0], "nobody behind them: whole")
	for i: int in 2:
		var plate: Control = plates[i]
		for tick: int in 40:
			var camera := me.get_viewport().get_camera_3d()
			rival.global_position = camera.project_position(plate.get_rect().get_center() + Vector2(0.0, (0.3 if i == 0 else -0.3) * plate.size.y), 60.0)
			await t.ticks(1)
		await t.tree.process_frame
		t.near(plate.modulate.a, UiDisplay.THIN, 0.01, "plate %d: thin while he is behind it" % i)
		t.equal(plates[1 - i].modulate.a, 1.0, "plate %d: the other one stays" % i)
		await _hold_all({rival: Vector3(0, 5, -80)}, 60)
		t.equal(plate.modulate.a, 1.0, "plate %d: whole again" % i)
	Game.world.remove_kite(rival)
	# A hard turn with a slip, largest text: never whole for long while she is behind it.
	var hold := Hard.new()
	me.set(&"pilot", hold)
	var worst := 0
	var met := 0
	for side: float in [-1.0, 1.0]:
		hold.side = side
		var whole := [0, 0]
		for tick: int in 240:
			await t.ticks(1)
			await display().draw
			for i: int in 2:
				var over: bool = display()._own.any(plates[i].get_rect().intersects)
				met += int(over)
				whole[i] = whole[i] + 1 if over and plates[i].modulate.a > 0.5 else 0
				worst = maxi(worst, whole[i])
			await t.tree.process_frame
	t.ok(met > 0, "she does get behind a plate in a hard slip")
	t.ok(worst <= 8, "a plate covered her for %d pictures" % worst)
	await finish()


class Hard:
	extends RefCounted
	var side := 1.0

	func think(_kite: Node3D, _delta: float) -> KiteInput:
		var input := KiteInput.new()
		input.steer = Vector2(side, 0.3)
		input.slip = Vector2(side, 0.0)
		return input


## Whoever rings and then falls takes his name and rings with him. In cloud a bell tells only where it was struck.
func test_the_rings_stay_with_a_kite_in_sight(check: Check) -> void:
	await begin(check)
	Options.put("sound_signs", true)
	await fly_high()
	var me := Game.world.player
	var rival := Game.world.add_kite(&"barnaby", null, {})
	rival.set_physics_process(false)
	for hidden: bool in [false, true]:
		await _hold_all({rival: Vector3(-20, 0, -60)}, 5)
		display()._rings.clear()
		var struck := rival.global_position
		Events.bell_rung.emit(rival, struck)
		await _hold_all({rival: Vector3(-20, 0, -60)}, 15)
		await _hold_all({rival: Vector3(25, 0, -60)}, 3)
		# Only now: whoever is put somewhere starts outside the cloud.
		rival.set_physics_process(false)
		rival.set(&"_in_cloud", hidden)
		await t.tree.process_frame
		await display().draw
		var camera := me.get_viewport().get_camera_3d()
		var now := camera.unproject_position(rival.get_global_transform_interpolated().origin)
		var then := camera.unproject_position(struck)
		await t.tree.process_frame
		var word := Rect2()
		for part: String in display().parts:
			if part.begins_with("sky"):
				word = display().parts[part]
		t.ok(word.has_area(), "his name shows")
		var nearer := word.get_center().distance_to(now) < word.get_center().distance_to(then)
		t.equal(nearer, not hidden, "%s: name at %s, he at %s, the bell at %s" % ["in cloud" if hidden else "in sight", word.get_center(), now, then])
	await finish()


## With a bell or a person on the line a slip does nothing: the warning says so by asking for none, in every setting.
func test_no_slip_is_asked_of_a_heavy_kite(check: Check) -> void:
	await begin(check)
	for help: String in ["learning", "always", "never"]:
		Options.put("help_slip", help)
		await fly_high()
		var me := Game.world.player
		var mirror := display().mirror
		mirror._dodges = 0
		me.set_physics_process(false)
		var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, 100]})
		rival.set_physics_process(false)
		Events.attack_warned.emit(rival, me)
		# In one attack, as the load changes in flight, and once more after a fall has taken it off.
		for load_name: StringName in [FlightModel.NOTHING, FlightModel.LIGHT, FlightModel.HEAVY, FlightModel.NOTHING, FlightModel.HEAVY]:
			me.weight = load_name
			await wait(3)
			_shows_warning(help != "never" and load_name != FlightModel.HEAVY, "%s, load '%s'" % [help, load_name])
		Game.world.put(me, {"position": [0, 900, 0]})
		me.set_physics_process(false)
		await wait(3)
		_shows_warning(help != "never", "%s, put back without a load" % help)
		me.weight = FlightModel.HEAVY
		await wait(3)
		_shows_warning(false, "%s, loaded again" % help)
		Events.attack_ended.emit(rival)
		Game.world.remove_kite(rival)
	await finish()


func _shows_warning(asks: bool, where: String) -> void:
	var sign := display().slip_sign
	t.ok(display().mirror.in_danger() and display().parts.has("warning") and sign.is_on(), "%s: the red stroke is there" % where)
	t.equal(sign._button.visible, asks, "%s: the slip button" % where)
	t.equal(sign.says(), "slip" if asks else "whistle", "%s: the word" % where)


## The red stroke comes from where he comes from and keeps that place, whatever Tam does, until the attack has ended.
## Word and button are whole on the screen, and off Tam, her wings, the numbers, the wing and the mirror.
func test_the_red_stroke_has_a_place(check: Check) -> void:
	await begin(check)
	var window := t.tree.root.size
	Options.put("mirror", "picture")
	for screen_size: Vector2i in [Vector2i(1280, 720), Vector2i(1280, 800), Vector2i(1024, 768), Vector2i(2560, 1080)]:
		t.tree.root.size = screen_size
		for text_size: float in [1.0, 1.25, 1.5]:
			Options.put("text_size", text_size)
			Options.apply(t.tree)
			await fly_high()
			var me := Game.world.player
			Game.world.flight["crossbow"] = true
			me.set(&"hull", Rules.num("player_kite.hull") * 0.5)
			var rival := Game.world.add_kite(&"rival", null, {})
			rival.set_physics_process(false)
			var sign := display().slip_sign
			for each: Array in [["behind right", Vector3(30, 0, 80)], ["behind left", Vector3(-30, 0, 80)], ["below", Vector3(3, 2, 80)], ["ahead right", Vector3(12, 5, -90)], ["ahead left", Vector3(-12, 5, -90)]]:
				for help: String in ["always", "never"]:
					Options.put("help_slip", help)
					var where := "%s, text %s, %s, help %s" % [screen_size, text_size, each[0], help]
					await _hold_all({rival: each[1]}, 5)
					Events.attack_warned.emit(rival, me)
					await _hold_all({rival: each[1]}, 12)
					t.equal(sign._way, each[0], "%s: from there" % where)
					t.ok(Rect2(Vector2.ZERO, sign.size).has_point(sign._stroke.position), "%s: the paint hangs from a point on the screen, or it is not drawn" % where)
					_nothing_covered(where, ["warning", "speed", "kite"])
					var box: Rect2 = display().parts.get("warning", Rect2())
					for own: Rect2 in display()._own:
						t.ok(not box.intersects(own), "%s: %s covers her at %s" % [where, box, own])
					if each[0] == "below":
						t.ok(display().numbers.reach() <= sign._stroke.position.x - sign._stroke.box.size.y * 0.5 * UiSlipSign.CLOSED, "%s: the numbers' paint is not covered" % where)
					var other: Vector3 = each[1] * Vector3(-1, 1, -1)
					await _hold_all({rival: other}, 5)
					t.ok(sign._way == each[0] and display().parts["warning"].position.distance_to(box.position) < 1.0, "%s: it keeps its place while he passes" % where)
					Events.attack_ended.emit(rival)
					await _hold_all({rival: other}, GONE)
					t.ok(not sign.is_on() and not display().parts.has("warning"), "%s: gone with the attack" % where)
	t.tree.root.size = window
	await finish()


## With "Less motion" paint is there or not, and with the mirror off the stroke and its word still warn.
func test_paint_comes_and_goes(check: Check) -> void:
	await begin(check)
	await fly_high()
	var stroke := UiStroke.make("red_1", "red")
	t.tree.root.add_child(stroke)
	stroke.want(true, 1.0 / 60.0)
	t.ok(stroke._shown > 0.0 and stroke._shown < 0.5 and stroke.words() == 0.0, "it paints itself on, and the words wait for it")
	for i: int in 12:
		stroke.want(true, 1.0 / 60.0)
	t.equal([stroke._shown, stroke.words()], [1.0, 1.0], "whole in a fifth of a second")
	for i: int in 12:
		stroke.want(false, 1.0 / 60.0)
	t.ok(not stroke.is_on() and not stroke.visible, "and wiped away as quickly")
	Options.put("reduce_motion", true)
	stroke.want(true, 1.0 / 60.0)
	t.equal([stroke._shown, stroke.words()], [1.0, 1.0], "less motion: there at once")
	stroke.want(false, 1.0 / 60.0)
	t.ok(not stroke.is_on(), "less motion: gone at once")
	stroke.free()
	Options.put("reduce_motion", false)
	Options.put("mirror", "off")
	var rival := Game.world.add_kite(&"rival", null, {"position": [0, 900, 100]})
	await wait(70)
	Events.attack_warned.emit(rival, Game.world.player)
	await wait(12)
	t.ok(display().parts.has("warning") and display().slip_sign.is_on(), "the mirror is off: the stroke warns")
	await finish()


## Whoever leaves flight 1 in the middle of a step finds no card of it at the start of another flight.
func test_a_step_goes_with_its_flight(check: Check) -> void:
	await begin(check)
	for leave: Callable in [Game.restart, Game.to_harbour, Game.to_title]:
		await fly_high()
		var teacher := Teacher.new()
		Game.world.runner = teacher
		teacher.lesson = {"move": "dive", "goal": "a1_f1_goal_dive", "hint": "a1_f1_hint_dive", "share": 0.4}
		await wait(3)
		var card := display().lesson
		t.ok(card.visible, "the step shows")
		leave.call()
		t.ok(not card.visible and card.now.is_empty(), "%s takes the card away at once" % leave.get_method())
		teacher.free()
		await wait(3)
	await finish()
